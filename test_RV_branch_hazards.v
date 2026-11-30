`timescale 1ns / 1ps

// No software NOPs: exercise BHT recovery together with the merged hazards.
module test_RV_branch_hazards;
    localparam [31:0] NOP = 32'h00000013;
    reg CLK = 0, RESET = 1, BPEnable = 0;
    reg [31:0] imem [0:63];
    reg [31:0] dmem [0:15];
    wire [31:0] PC, ALUResult, WriteData;
    wire [31:0] Instr = PC < 256 ? imem[PC[7:2]] : NOP;
    wire [31:0] ReadData = dmem[ALUResult[5:2]];
    wire MemRead;
    wire [3:0] MemWrite;
    integer i, lane, run, cycles, stores = 0, loads = 0, branches = 0;
    integer loop_branches = 0, loop_misses = 0, load_stalls = 0;
    integer starts = 0, done = 0, held_taken = 0;
    integer enabled_cycles, disabled_cycles;
    reg [31:0] held_pc, held_instr;
    reg held_d, held_e, mcycle_hold;

    RV #(.PC_INIT(0)) dut (
        .CLK(CLK), .RESET(RESET), .BPEnable(BPEnable), .Instr(Instr),
        .ReadData_in(ReadData), .PC(PC), .ALUResult(ALUResult),
        .MemRead(MemRead), .MemWrite_out(MemWrite), .WriteData_out(WriteData)
    );
    always #5 CLK = ~CLK;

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
        if (!RESET) begin
            if (MemRead)
                loads = loads + 1;
            if (MemWrite != 0) begin
                if (MemWrite !== 4'b1111)
                    $fatal(1, "Unexpected partial store");
                case (stores)
                    0: if (ALUResult !== 0 || WriteData !== 12)
                           $fatal(1, "ALU-to-store forwarding failed");
                    1,2,3,4: if (ALUResult !== 8 || WriteData !== 4-stores)
                           $fatal(1, "Loop store %0d corrupted: %h / %h", stores, ALUResult, WriteData);
                    5: if (ALUResult !== 12 || WriteData !== 12)
                           $fatal(1, "Load-to-store forwarding failed");
                    default: $fatal(1, "Wrong-path store committed");
                endcase
                stores = stores + 1;
                for (lane = 0; lane < 4; lane = lane + 1)
                    if (MemWrite[lane])
                        dmem[ALUResult[5:2]][lane*8 +: 8] <= WriteData[lane*8 +: 8];
            end
            if (dut.Stall_D && !dut.Stall_E)
                load_stalls = load_stalls + 1;
            if (dut.MCycleStart_E)
                starts = starts + 1;
            if (dut.PCS_E == 2'b01 && !dut.Stall_E) begin
                branches = branches + 1;
                if (dut.PC_E == 48) begin
                    loop_branches = loop_branches + 1;
                    if (dut.Redirect_E)
                        loop_misses = loop_misses + 1;
                end
                if (dut.PredictTaken_E == dut.BranchTaken_E &&
                    (dut.Redirect_E || dut.Flush_D || dut.Flush_E))
                    $fatal(1, "Correct prediction incorrectly flushed the pipeline");
            end
            if (dut.WE_W && dut.rd_W == 20) begin
                if (dut.WD_W !== 123)
                    $fatal(1, "Wrong-path register write committed");
                done = done + 1;
            end
        end
    end

    always @(posedge CLK) begin
        if (!RESET && (dut.Stall_D || dut.Stall_E)) begin
            held_pc = PC;
            held_instr = dut.Instr_D;
            held_d = dut.PredictTaken_D;
            held_e = dut.PredictTaken_E;
            mcycle_hold = dut.Stall_E;
            if (dut.Stall_D && held_d)
                held_taken = held_taken + 1;
            #1;
            if (PC !== held_pc || dut.Instr_D !== held_instr || dut.PredictTaken_D !== held_d)
                $fatal(1, "Stall did not preserve fetched instruction and prediction");
            if (mcycle_hold && dut.PredictTaken_E !== held_e)
                $fatal(1, "MCycle stall changed the execute prediction");
            if (!mcycle_hold && (dut.PredictTaken_E !== 0 || dut.PCS_E !== 0))
                $fatal(1, "Load-use bubble retained a stale branch prediction");
        end
    end

    initial begin
        for (i = 0; i < 64; i = i + 1)
            imem[i] = NOP;
        imem[0] = 32'h00500093; // addi x1,x0,5
        imem[1] = 32'h00700113; // addi x2,x0,7
        imem[2] = 32'h002081b3; // add x3,x1,x2: both M/W operands
        imem[3] = 32'h00302023; // sw x3,0(x0)
        imem[4] = 32'h00002203; // lw x4,0(x0)
        imem[5] = branch(3'b000, 4, 3, 12); // load -> taken branch
        imem[6] = 32'h00002223; // Wrong-path store.
        imem[7] = 32'h06300a13; // Wrong-path register write.
        imem[8] = 32'h00400293; // addi x5,x0,4
        imem[9] = 32'hfff28293; // loop: addi x5,x5,-1
        imem[10] = 32'h00502423; // sw x5,8(x0)
        imem[11] = 32'h00802303; // lw x6,8(x0)
        imem[12] = branch(3'b001, 6, 0, -12); // prediction held during load stall
        imem[13] = 32'h00002383; // lw x7,0(x0)
        imem[14] = 32'h00702623; // sw x7,12(x0): load -> store
        imem[15] = 32'h00900413; // addi x8,x0,9
        imem[16] = 32'h028384b3; // mul x9,x7,x8: forwarded operand at start
        imem[17] = branch(3'b000, 9, 3, 12); // multiply -> not-taken branch
        imem[18] = 32'h0284c533; // div x10,x9,x8: retain forwarded x9 across stall
        imem[19] = branch(3'b000, 10, 3, 12); // divide -> taken branch
        imem[20] = 32'h00002823;
        imem[21] = 32'h06300a13;
        imem[22] = 32'h06500593; // addi x11,x0,101
        imem[23] = 32'h00058667; // jalr x12,0(x11), clear low bit -> index25
        imem[24] = 32'h00002a23;
        imem[25] = 32'h00c006ef; // jal x13,+12 -> index28
        imem[26] = 32'h00002c23;
        imem[27] = 32'h06300a13;
        imem[28] = 32'h07b00a13; // addi x20,x0,123 (completion)

        for (run = 0; run < 2; run = run + 1) begin
            RESET = 1;
            BPEnable = run;
            stores = 0; loads = 0; branches = 0; loop_branches = 0;
            loop_misses = 0; load_stalls = 0; starts = 0; done = 0; held_taken = 0;
            for (i = 0; i < 16; i = i + 1)
                dmem[i] = 0;
            repeat (3) @(negedge CLK);
            RESET = 0;
            cycles = 0;
            while (done == 0 && cycles < 500) begin
                @(negedge CLK);
                cycles = cycles + 1;
            end
            repeat (6) @(negedge CLK);
            if (done != 1 || stores != 6 || loads != 6 || branches != 7 ||
                loop_branches != 4 || loop_misses != (BPEnable ? 2 : 3) ||
                load_stalls < 6 || starts != 2 || (BPEnable && held_taken == 0))
                $fatal(1, "Incomplete hazard coverage: mode=%b done=%0d stores=%0d loads=%0d branches=%0d loop=%0d misses=%0d stalls=%0d starts=%0d held=%0d",
                       BPEnable, done, stores, loads, branches, loop_branches, loop_misses, load_stalls, starts, held_taken);
            if (dut.RegFile1.RegBank[3] !== 12 || dut.RegFile1.RegBank[5] !== 0 ||
                dut.RegFile1.RegBank[9] !== 108 || dut.RegFile1.RegBank[10] !== 12 ||
                dut.RegFile1.RegBank[12] !== 96 || dut.RegFile1.RegBank[13] !== 104)
                $fatal(1, "Forwarding, branch recovery or jump link corrupted registers");
            if (BPEnable) enabled_cycles = cycles;
            else disabled_cycles = cycles;
            $display("PASS: predictor=%b, no NOPs, %0d load stalls, load-to-branch predictions, ALU/store/MCycle/JALR forwarding and wrong-path suppression", BPEnable, load_stalls);
        end
        if (enabled_cycles >= disabled_cycles)
            $fatal(1, "Learned predictions did not save cycles");
        $display("PASS: dependent instruction program took %0d cycles disabled / %0d enabled", disabled_cycles, enabled_cycles);
        $finish;
    end

    initial begin
        #20000;
        $fatal(1, "Simulation timeout");
    end
endmodule
