`timescale 1ns / 1ps

// Run with RV.v, BranchPredictor.v and the existing processor components.
module test_RV_branch_prediction;
    localparam [31:0] NOP = 32'h00000013;
    reg CLK = 0;
    reg RESET = 1;
    reg BPEnable = 1;
    reg [31:0] imem [0:127];
    wire [31:0] PC, ALUResult, WriteData_out;
    wire [31:0] Instr = PC < 512 ? imem[PC[8:2]] : NOP;
    wire MemRead;
    wire [3:0] MemWrite_out;
    integer i, cycles, phase = 0;
    integer run, enabled_cycles, disabled_cycles, expected_loop_misses;
    integer branches = 0, loop_branches = 0, loop_misses = 0;
    integer jumps = 0, multiplies = 0, stalls = 0, done = 0;
    reg [31:0] held_pc, held_instr;
    reg held_prediction;

    RV #(.PC_INIT(0)) dut (
        .CLK(CLK), .RESET(RESET), .BPEnable(BPEnable),
        .Instr(Instr), .ReadData_in(32'b0),
        .MemRead(MemRead), .MemWrite_out(MemWrite_out), .PC(PC),
        .ALUResult(ALUResult), .WriteData_out(WriteData_out)
    );

    // Independent table stimulus checks saturation, aliasing and update gating.
    reg table_reset = 1, update = 0, taken = 0;
    reg [31:0] lookup_pc = 0, update_pc = 0;
    wire prediction;
    BranchPredictor predictor (
        .CLK(CLK), .RESET(table_reset), .PC_F(lookup_pc),
        .PredictTaken_F(prediction), .Update_E(update),
        .PC_E(update_pc), .Taken_E(taken)
    );

    always #5 CLK = ~CLK;

    task train;
        input outcome;
        input expected_prediction;
        begin
            @(negedge CLK);
            update = 1;
            taken = outcome;
            @(posedge CLK);
            #1;
            if (prediction !== expected_prediction)
                $fatal(1, "Incorrect BHT prediction after outcome %b", outcome);
            @(negedge CLK);
            update = 0;
        end
    endtask

    function [31:0] branch;
        input [2:0] condition;
        input [4:0] rs1, rs2;
        input integer offset;
        reg [12:0] imm;
        begin
            imm = offset;
            branch = {imm[12], imm[10:5], rs2, rs1, condition,
                      imm[4:1], imm[11], 7'b1100011};
        end
    endfunction

    always @(posedge CLK) begin
        if (!RESET && (MemWrite_out !== 0 || MemRead !== 0))
            $fatal(1, "Wrong-path memory access escaped the flush");
        if (!RESET && phase == 1) begin
            if (dut.MCycleStart_E)
                multiplies = multiplies + 1;
            if (dut.Stall_E) begin
                stalls = stalls + 1;
                held_pc = PC;
                held_instr = dut.Instr_D;
                held_prediction = dut.PredictTaken_D;
                #1;
                if (PC !== held_pc || dut.Instr_D !== held_instr ||
                    dut.PredictTaken_D !== held_prediction)
                    $fatal(1, "Fetch/decode or prediction changed during a stall");
            end
            else begin
                if (dut.PCS_E == 2'b01) begin
                    branches = branches + 1;
                    if (dut.PC_E == 48) begin
                        loop_branches = loop_branches + 1;
                        if (dut.Redirect_E)
                            loop_misses = loop_misses + 1;
                        // T,T,T,T,N: two misses enabled, four disabled.
                        if (dut.Redirect_E !== (BPEnable ?
                            (loop_branches == 1 || loop_branches == 5) : (loop_branches < 5)))
                            $fatal(1, "Unexpected loop prediction at iteration %0d", loop_branches);
                    end
                    if (dut.PC_E == 128 || dut.PC_E == 192)
                        $fatal(1, "Wrong-path branch reached execute");
                end
                if (dut.PCS_E[1])
                    jumps = jumps + 1;
            end
            if (dut.WE_W && dut.rd_W == 21)
                done = done + 1;
        end
    end

    initial begin
        for (i = 0; i < 128; i = i + 1)
            imem[i] = NOP;

        repeat (2) @(negedge CLK);
        table_reset = 0;
        if (prediction !== 0)
            $fatal(1, "BHT should start not taken");
        // PCs separated by 64 bytes deliberately share an entry.
        lookup_pc = 32'h1000;
        update_pc = 32'h1040;
        train(1, 1); // 01 -> 10
        repeat (5) train(1, 1); // Saturate at 11.
        train(0, 1); // 11 -> 10
        train(0, 0); // 10 -> 01
        repeat (5) train(0, 0); // Saturate at 00.
        train(1, 0); // 00 -> 01
        train(1, 1); // 01 -> 10
        taken = 0;
        repeat (3) @(negedge CLK); // Update disabled: retain the prediction.
        if (prediction !== 1)
            $fatal(1, "BHT changed while updates were disabled");
        lookup_pc = 4;
        #1;
        if (prediction !== 0)
            $fatal(1, "Training changed an unrelated entry");
        @(negedge CLK);
        table_reset = 1;
        update = 1;
        taken = 1; // Reset must take priority over training.
        repeat (2) @(negedge CLK);
        update = 0;
        for (i = 0; i < 16; i = i + 1) begin
            lookup_pc = i*4;
            #1;
            if (prediction !== 0)
                $fatal(1, "Reset did not clear BHT entry %0d", i);
        end

        imem[0] = 32'h00500093; // addi x1,x0,5
        imem[1] = 32'h00000a13; // addi x20,x0,0 (wrong-path sentinel)
        imem[2] = 32'h0c900293; // addi x5,x0,201 (odd JALR target)
        imem[3] = 32'hfff00213; // addi x4,x0,-1
        imem[4] = 32'h00100313; // addi x6,x0,1
        // Spaced baseline; test_RV_branch_hazards checks unpadded dependencies.
        imem[8] = 32'hfff08093; // addi x1,x1,-1
        imem[11] = 32'h026301b3; // mul x3,x6,x6; branch waits in D
        imem[12] = branch(3'b001, 1, 0, -16); // bne x1,x0,loop
        imem[13] = branch(3'b000, 0, 0, 28); // beq x0,x0,index20
        imem[14] = 32'h00602023; // Wrong-path sw x6,0(x0).
        imem[15] = 32'h06300a13; // Wrong-path addi x20,x0,99.

        // All six branch conditions, including signed versus unsigned.
        imem[20] = branch(3'b001, 0, 0, 16); // Not taken.
        imem[21] = branch(3'b000, 4, 6, 12); // Not taken.
        imem[22] = branch(3'b100, 6, 4, 8);  // Not taken.
        imem[23] = branch(3'b101, 4, 6, 4);  // Not taken.
        imem[24] = branch(3'b110, 4, 6, 16); // Not taken.
        imem[25] = branch(3'b111, 6, 4, 12); // Not taken.
        imem[26] = branch(3'b100, 4, 6, 16); // Taken.
        imem[27] = 32'h00602023;
        imem[28] = 32'h06300a13;
        imem[30] = branch(3'b101, 6, 4, 16); // Taken.
        imem[31] = 32'h02630a33; // Wrong-path mul x20,x6,x6.
        imem[32] = branch(3'b000, 0, 0, 0); // Wrong-path branch must not train.
        imem[34] = branch(3'b110, 6, 4, 16); // Taken.
        imem[35] = 32'h00602023;
        imem[36] = 32'h06300a13;
        imem[38] = branch(3'b111, 4, 6, 16); // Taken.
        imem[39] = 32'h00602023;
        imem[40] = 32'h06300a13;
        imem[42] = 32'h010003ef; // jal x7,+16
        imem[43] = 32'h00602023;
        imem[44] = 32'h06300a13;
        imem[46] = 32'h00028467; // jalr x8,0(x5): 201 & ~1 = 200
        imem[47] = 32'h00602023;
        imem[48] = branch(3'b000, 0, 0, 0);
        imem[50] = 32'h07b00a93; // addi x21,x0,123

        // Run identical instructions with prediction enabled and disabled.
        for (run = 0; run < 2; run = run + 1) begin
            @(negedge CLK);
            RESET = 1;
            BPEnable = (run == 0);
            expected_loop_misses = BPEnable ? 2 : 4;
            branches = 0; loop_branches = 0; loop_misses = 0;
            jumps = 0; multiplies = 0; stalls = 0; done = 0;
            phase = 1;
            repeat (2) @(negedge CLK);
            RESET = 0;
            cycles = 0;
            while (done == 0 && cycles < 500) begin
                @(negedge CLK);
                cycles = cycles + 1;
            end
            repeat (6) @(negedge CLK);
            if (done != 1 || branches != 16 || loop_branches != 5 ||
                loop_misses != expected_loop_misses || jumps != 2 || multiplies != 5 || stalls == 0)
                $fatal(1, "Unexpected execution: enable=%b done=%0d branches=%0d loop=%0d misses=%0d jumps=%0d mul=%0d stalls=%0d",
                       BPEnable, done, branches, loop_branches, loop_misses, jumps, multiplies, stalls);
            if (dut.RegFile1.RegBank[1] !== 0 || dut.RegFile1.RegBank[3] !== 1 ||
                dut.RegFile1.RegBank[20] !== 0 || dut.RegFile1.RegBank[21] !== 123 ||
                dut.RegFile1.RegBank[7] !== 172 || dut.RegFile1.RegBank[8] !== 188)
                $fatal(1, "Incorrect final register values or jump links");
            if (dut.BranchPredictor1.BHT[0] !== 2'b01)
                $fatal(1, "Wrong-path branch trained the BHT");
            if (BPEnable)
                enabled_cycles = cycles;
            else begin
                disabled_cycles = cycles;
                for (i = 0; i < 16; i = i + 1)
                    if (dut.BranchPredictor1.BHT[i] !== 2'b01)
                        $fatal(1, "Disabled predictor trained entry %0d", i);
            end
        end
        if (disabled_cycles <= enabled_cycles)
            $fatal(1, "Prediction did not reduce execution time");

        // A predicted self-loop puts branches in F, D and E simultaneously.
        RESET = 1;
        BPEnable = 1;
        phase = 2;
        for (i = 0; i < 128; i = i + 1)
            imem[i] = NOP;
        imem[0] = branch(3'b000, 0, 0, 0);
        imem[1] = 32'h00602023; // Wrong-path store when prediction is disabled.
        imem[2] = 32'h06300a13;
        repeat (2) @(negedge CLK);
        for (i = 0; i < 16; i = i + 1)
            if (dut.BranchPredictor1.BHT[i] !== 2'b01)
                $fatal(1, "CPU reset did not clear BHT entry %0d", i);
        RESET = 0;
        repeat (20) @(negedge CLK);
        if (PC !== 0 || dut.PCS_E !== 2'b01 || dut.PredictTaken_E !== 1 ||
            dut.Redirect_E !== 0 || dut.BranchPredictor1.BHT[0] !== 2'b11)
            $fatal(1, "Back-to-back predicted branches did not converge");

        // Disable with a taken prediction already in E: it must still resolve
        // using that prediction. Later branches use sequential fetch instead.
        BPEnable = 0;
        #1;
        if (dut.PredictTaken_F !== 0 || dut.PredictTaken_E !== 1 || dut.Redirect_E !== 0)
            $fatal(1, "Disabling changed an in-flight prediction");
        repeat (20) @(negedge CLK);
        while (!(dut.PCS_E == 2'b01 && dut.PredictTaken_E == 0))
            @(negedge CLK);
        if (dut.Redirect_E !== 1)
            $fatal(1, "Disabled predictor failed to redirect a taken branch");
        // Enabling must not cancel recovery for a branch fetched while off.
        BPEnable = 1;
        #1;
        if (dut.PredictTaken_E !== 0 || dut.Redirect_E !== 1)
            $fatal(1, "Enabling cancelled recovery for an in-flight branch");
        repeat (20) @(negedge CLK);
        if (PC !== 0 || dut.PredictTaken_E !== 1 || dut.Redirect_E !== 0 ||
            dut.RegFile1.RegBank[20] !== 0)
            $fatal(1, "Runtime toggle corrupted execution or lost branch history");

        RESET = 1;
        repeat (2) @(negedge CLK);
        if (dut.BranchPredictor1.BHT[0] !== 2'b01 ||
            dut.PredictTaken_D !== 0 || dut.PredictTaken_E !== 0)
            $fatal(1, "Reset failed with a branch in flight");

        // Toggle while a predicted branch is held in D behind a multiply.
        phase = 3;
        imem[0] = 32'h026301b3; // mul x3,x6,x6
        imem[1] = branch(3'b000, 0, 0, -4);
        imem[2] = 32'h00602023;
        imem[3] = 32'h06300a13;
        RESET = 0;
        while (!(dut.Stall_E && dut.PredictTaken_D))
            @(negedge CLK);
        held_pc = PC;
        held_prediction = dut.PredictTaken_D;
        BPEnable = 0;
        repeat (3) begin
            @(negedge CLK);
            if (PC !== held_pc || dut.PredictTaken_D !== held_prediction || !dut.Stall_E)
                $fatal(1, "Runtime toggle changed a stalled prediction");
        end
        BPEnable = 1;
        repeat (40) @(negedge CLK);
        if (dut.RegFile1.RegBank[20] !== 0)
            $fatal(1, "Wrong-path write escaped after a stalled toggle");

        $display("PASS: BHT and branch/jump regressions in both modes, runtime toggles in flight and during stalls; enabled=%0d cycles, disabled=%0d cycles", enabled_cycles, disabled_cycles);
        $finish;
    end

    initial begin
        #20000;
        $fatal(1, "Simulation timeout");
    end
endmodule
