`timescale 1ns / 1ps
// Processor regression with asynchronous instruction/data reads and byte writes.
// Compile with RV.v, Decoder.v, Extend.v, RegFile.v, ALU.v, Shifter.v,
// PC_Logic.v, ProgramCounter.v and MCycle.v; select test_RV_pipeline as top.
module test_RV_pipeline;
    reg CLK = 0, RESET = 1;
    wire [31:0] PC, ALUResult, WriteData_out;
    wire MemRead;
    wire [3:0] MemWrite_out;
    reg [31:0] Instr, ReadData_in;
    reg [31:0] imem [0:1023];
    reg [7:0] dmem [0:1023], reference_mem [0:1023];
    reg [31:0] reference_regs [0:31];
    reg expected_read [0:1023];
    reg [31:0] expected_address [0:1023], expected_data [0:1023];
    reg [3:0] expected_mask [0:1023];
    reg [4:0] expected_rd [0:4095];
    reg [31:0] expected_result [0:4095];
    integer program_size, expected_transactions, transactions, cycles;
    integer expected_writes, writes, completed_phases = 0;
    integer i, byte_index, memory_base, sample, lane;
    reg [31:0] byte_pattern;
    reg checking = 0;

    RV #(.PC_INIT(32'b0)) dut (
        .CLK(CLK), .RESET(RESET), .Instr(Instr), .ReadData_in(ReadData_in),
        .MemRead(MemRead), .MemWrite_out(MemWrite_out), .PC(PC),
        .ALUResult(ALUResult), .WriteData_out(WriteData_out)
    );
    always #5 CLK = ~CLK;

    always @(*) begin
        Instr = 32'h00000013;
        if (PC[31:2] < 1024) Instr = imem[PC[11:2]];
        ReadData_in = 0;
        memory_base = 0;
        if (ALUResult < 1024) begin
            memory_base = {ALUResult[9:2], 2'b00};
            ReadData_in = {dmem[memory_base+3], dmem[memory_base+2],
                           dmem[memory_base+1], dmem[memory_base]};
        end
    end

    task fail;
        input [8*100-1:0] reason;
        begin
            $display("FAIL phase=%0d cycle=%0d PC=%h memory=%0d write=%0d: %0s",
                     completed_phases, cycles, PC, transactions, writes, reason);
            $fatal(1);
            $finish; // Also stop simulators that do not terminate on $fatal.
        end
    endtask

    // Every architectural write and memory access is checked in program order.
    // This catches wrong-path effects and repeated accesses during stalls.
    always @(posedge CLK) begin
        if (RESET) begin
            if (MemRead !== 0 || MemWrite_out !== 0) fail("memory access during reset");
            if (dut.RegFile1.WE !== 0) fail("register write enabled during reset");
        end else begin
            if (checking) begin
                cycles = cycles + 1;
                // First 31 instructions independently initialize x1 through x31.
                if (cycles < 5 && dut.RegFile1.WE && dut.RegFile1.rd != 0)
                    fail("writeback before pipeline filled");
                if (cycles >= 5 && cycles <= 35)
                    if (dut.RegFile1.WE !== 1 || dut.RegFile1.rd !== cycles-4)
                        fail("five-stage latency or consecutive-write throughput incorrect");
                if (dut.RegFile1.WE && dut.RegFile1.rd != 0) begin
                    if (writes >= expected_writes) fail("unexpected register write");
                    if (dut.RegFile1.rd !== expected_rd[writes] || dut.RegFile1.WD !== expected_result[writes]) begin
                        $display("write got x%0d=%h expected x%0d=%h", dut.RegFile1.rd, dut.RegFile1.WD,
                                 expected_rd[writes], expected_result[writes]);
                        fail("register write order or result mismatch");
                    end
                    writes = writes + 1;
                end
                if (MemRead === 1 || MemWrite_out !== 0) begin
                    if (transactions >= expected_transactions) fail("unexpected or duplicated memory access");
                    if (MemRead !== expected_read[transactions] || MemWrite_out !== expected_mask[transactions] ||
                        ALUResult !== expected_address[transactions]) begin
                        $display("memory got read=%b mask=%b address=%h expected read=%b mask=%b address=%h",
                                 MemRead, MemWrite_out, ALUResult, expected_read[transactions],
                                 expected_mask[transactions], expected_address[transactions]);
                        fail("memory operation or address mismatch");
                    end
                    for (byte_index = 0; byte_index < 4; byte_index = byte_index + 1)
                        if (MemWrite_out[byte_index] && WriteData_out[8*byte_index +: 8] !== expected_data[transactions][8*byte_index +: 8])
                            fail("store data mismatch");
                    transactions = transactions + 1;
                end
                if (cycles > 5000) fail("program did not complete");
            end
            if (MemWrite_out !== 0 && ALUResult >= 1024) fail("store outside test memory");
            for (byte_index = 0; byte_index < 4; byte_index = byte_index + 1)
                if (MemWrite_out[byte_index])
                    dmem[{ALUResult[9:2], 2'b00} + byte_index] <= WriteData_out[8*byte_index +: 8];
        end
    end

    function [31:0] itype;
        input [6:0] opcode;
        input [2:0] funct3;
        input [4:0] rd, rs1;
        input [11:0] imm;
        itype = {imm, rs1, funct3, rd, opcode};
    endfunction
    function [31:0] rtype;
        input [6:0] funct7;
        input [2:0] funct3;
        input [4:0] rd, rs1, rs2;
        rtype = {funct7, rs2, rs1, funct3, rd, 7'h33};
    endfunction
    function [31:0] stype;
        input [2:0] funct3;
        input [4:0] rs2, rs1;
        input [11:0] imm;
        stype = {imm[11:5], rs2, rs1, funct3, imm[4:0], 7'h23};
    endfunction
    function [31:0] btype;
        input [2:0] funct3;
        input [4:0] rs1, rs2;
        input [12:0] imm;
        btype = {imm[12], imm[10:5], rs2, rs1, funct3, imm[4:1], imm[11], 7'h63};
    endfunction
    function [31:0] jtype;
        input [4:0] rd;
        input [20:0] imm;
        jtype = {imm[20], imm[10:1], imm[11], imm[19:12], rd, 7'h6f};
    endfunction
    task emit;
        input [31:0] instruction;
        begin imem[program_size] = instruction; program_size = program_size + 1; end
    endtask
    task constant_reg;
        input [4:0] rd;
        input [31:0] value;
        reg [31:0] rounded;
        begin
            rounded = value + 32'h800;
            emit({rounded[31:12], rd, 7'h37});
            emit(itype(7'h13, 0, rd, rd, value[11:0]));
        end
    endtask
    task clear_program;
        begin
            program_size = 0;
            for (i = 0; i < 1024; i = i + 1) begin
                imem[i] = 32'h00000013;
                dmem[i] = 8'ha5;
                reference_mem[i] = 8'ha5;
            end
            for (i = 0; i < 32; i = i + 1) reference_regs[i] = 0;
            for (i = 1; i < 32; i = i + 1) emit(itype(7'h13, 0, i, 0, 0));
        end
    endtask

    // A sequential ISA interpreter supplies expected architectural results.
    // It uses no processor datapath, forwarding, stall, or flush signals.
    task reference_run;
        integer rpc, next_pc, steps, rd, rs1, rs2, address, nbytes, n;
        reg [31:0] instruction, a, b, imm, result;
        reg [2:0] funct3;
        reg write_reg, take_branch, finished;
        begin
            rpc = 0; steps = 0; expected_transactions = 0; expected_writes = 0; finished = 0;
            while (!finished && steps < 4000) begin
                instruction = imem[rpc/4]; next_pc = rpc + 4;
                rd = instruction[11:7]; rs1 = instruction[19:15]; rs2 = instruction[24:20];
                funct3 = instruction[14:12]; a = reference_regs[rs1]; b = reference_regs[rs2];
                imm = {{20{instruction[31]}}, instruction[31:20]};
                result = 0; write_reg = 1; take_branch = 0;
                case (instruction[6:0])
                    7'h37: result = {instruction[31:12], 12'b0};
                    7'h17: result = rpc + {instruction[31:12], 12'b0};
                    7'h13: case (funct3)
                        0: result = a + imm;
                        1: result = a << instruction[24:20];
                        2: result = $signed(a) < $signed(imm);
                        3: result = a < imm;
                        4: result = a ^ imm;
                        5: if (instruction[30]) result = $signed(a) >>> instruction[24:20];
                           else result = a >> instruction[24:20];
                        6: result = a | imm;
                        7: result = a & imm;
                    endcase
                    7'h33: begin
                        if (instruction[31:25] == 1) begin
                            case (funct3)
                                0: result = a * b;
                                4: if (b == 0) result = 32'hffffffff;
                                   else if (a == 32'h80000000 && b == 32'hffffffff) result = a;
                                   else result = $signed(a) / $signed(b);
                                5: result = b == 0 ? 32'hffffffff : a / b;
                                6: if (b == 0) result = a;
                                   else if (a == 32'h80000000 && b == 32'hffffffff) result = 0;
                                   else result = $signed(a) % $signed(b);
                                7: result = b == 0 ? a : a % b;
                                default: fail("unsupported reference M operation");
                            endcase
                        end else case (funct3)
                            0: result = instruction[30] ? a - b : a + b;
                            1: result = a << b[4:0];
                            2: result = $signed(a) < $signed(b);
                            3: result = a < b;
                            4: result = a ^ b;
                            5: if (instruction[30]) result = $signed(a) >>> b[4:0];
                               else result = a >> b[4:0];
                            6: result = a | b;
                            7: result = a & b;
                        endcase
                    end
                    7'h03, 7'h23: begin
                        if (instruction[6:0] == 7'h23)
                            imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
                        address = a + imm; nbytes = 1 << funct3[1:0];
                        if (address < 0 || address+nbytes > 1024) fail("reference memory address out of range");
                        expected_read[expected_transactions] = instruction[6:0] == 7'h03;
                        expected_address[expected_transactions] = address;
                        expected_mask[expected_transactions] = 0;
                        expected_data[expected_transactions] = 0;
                        if (instruction[6:0] == 7'h03) begin
                            for (n = 0; n < nbytes; n = n + 1) result[8*n +: 8] = reference_mem[address+n];
                            if (funct3 == 0 && result[7]) result = result | 32'hffffff00;
                            if (funct3 == 1 && result[15]) result = result | 32'hffff0000;
                        end else begin
                            write_reg = 0;
                            for (n = 0; n < nbytes; n = n + 1) begin
                                reference_mem[address+n] = b[8*n +: 8];
                                expected_mask[expected_transactions][address%4+n] = 1;
                                expected_data[expected_transactions][8*(address%4+n) +: 8] = b[8*n +: 8];
                            end
                        end
                        expected_transactions = expected_transactions + 1;
                    end
                    7'h63: begin
                        write_reg = 0;
                        imm = {{19{instruction[31]}}, instruction[31], instruction[7], instruction[30:25], instruction[11:8], 1'b0};
                        case (funct3)
                            0: take_branch = a == b;
                            1: take_branch = a != b;
                            4: take_branch = $signed(a) < $signed(b);
                            5: take_branch = $signed(a) >= $signed(b);
                            6: take_branch = a < b;
                            7: take_branch = a >= b;
                        endcase
                        if (take_branch) next_pc = rpc + imm;
                    end
                    7'h6f: begin
                        imm = {{11{instruction[31]}}, instruction[31], instruction[19:12], instruction[20], instruction[30:21], 1'b0};
                        result = rpc + 4; next_pc = rpc + imm;
                        if (rd == 0 && imm == 0) finished = 1;
                    end
                    7'h67: begin result = rpc + 4; next_pc = (a + imm) & 32'hfffffffe; end
                    default: fail("unsupported reference instruction");
                endcase
                if (write_reg && rd != 0) begin
                    reference_regs[rd] = result;
                    expected_rd[expected_writes] = rd;
                    expected_result[expected_writes] = result;
                    expected_writes = expected_writes + 1;
                end
                rpc = next_pc; steps = steps + 1;
            end
            if (!finished) fail("reference program did not terminate");
        end
    endtask

    task run_and_check;
        begin
            reference_run;
            transactions = 0; writes = 0; cycles = 0; checking = 1;
            @(negedge CLK); RESET = 0;
            wait (transactions == expected_transactions && writes == expected_writes);
            repeat (12) @(posedge CLK);
            #1;
            for (i = 1; i < 32; i = i + 1)
                if (dut.RegFile1.RegBank[i] !== reference_regs[i]) fail("final register mismatch");
            for (i = 0; i < 1024; i = i + 1)
                if (dmem[i] !== reference_mem[i]) fail("final memory mismatch");
            completed_phases = completed_phases + 1;
            $display("PASS phase %0d: %0d cycles, %0d register writes, %0d memory transactions; all registers/memory matched",
                     completed_phases, cycles, writes, transactions);
            checking = 0;
            @(negedge CLK); RESET = 1;
            repeat (2) @(posedge CLK);
            @(negedge CLK);
        end
    endtask

    initial begin
        cycles = 0; transactions = 0; writes = 0;
        clear_program;
        emit(itype(7'h13,0,1,0,12'h100));
        // E dependencies, both forwarding sources, and W-to-D same-edge bypass.
        emit(itype(7'h13,0,2,0,7));
        emit(itype(7'h13,0,3,2,5));
        emit(rtype(0,0,4,3,2));
        emit(itype(7'h13,0,5,4,-4));
        emit(stype(2,5,1,0));
        emit(itype(7'h03,2,6,1,0));
        emit(rtype(0,0,7,6,5));
        emit(itype(7'h13,0,8,0,99));
        emit(itype(7'h13,0,9,0,1));
        emit(itype(7'h13,0,10,0,2));
        emit(rtype(0,0,11,8,9));
        emit(itype(7'h13,0,12,0,1));
        emit(itype(7'h13,0,12,12,1));
        emit(itype(7'h13,0,12,12,1));
        emit(rtype(0,0,13,12,12));
        emit(itype(7'h13,0,14,0,-128));
        emit(itype(7'h13,5,15,14,12'h403));
        emit(itype(7'h13,0,16,0,4));
        emit(rtype(7'h20,5,17,14,16));
        constant_reg(14,32'h80ff7f01);
        emit(stype(2,14,1,4));
        // All byte lanes, both aligned halfwords, sign/zero extension and stores.
        for (sample = 0; sample < 4; sample = sample + 1) begin
            emit(itype(7'h03,0,15,1,4+sample));
            emit(itype(7'h13,0,16,15,1));
            emit(itype(7'h03,4,17,1,4+sample));
            emit(stype(0,17,1,8+sample));
        end
        for (sample = 0; sample < 4; sample = sample + 2) begin
            emit(itype(7'h03,1,18,1,4+sample));
            emit(itype(7'h03,5,19,1,4+sample));
            emit(stype(1,18,1,12+sample));
        end
        // Move zero, positive and negative byte values through every byte lane.
        byte_pattern = 32'h807fff00;
        for (sample = 0; sample < 4; sample = sample + 1) begin
            constant_reg(14,byte_pattern);
            emit(stype(2,14,1,36));
            for (lane = 0; lane < 4; lane = lane + 1) begin
                emit(itype(7'h03,0,15,1,36+lane));
                emit(itype(7'h03,4,17,1,36+lane));
            end
            byte_pattern = {byte_pattern[23:0],byte_pattern[31:24]};
        end
        // Halfword sign boundary in both halves, with negative memory offsets.
        emit(itype(7'h13,0,23,1,48));
        for (sample = 0; sample < 2; sample = sample + 1) begin
            if (sample == 0) constant_reg(14,32'h80007fff);
            else constant_reg(14,32'h7fff8000);
            emit(stype(2,14,23,-8));
            emit(itype(7'h03,1,18,23,-8));
            emit(itype(7'h03,5,19,23,-8));
            emit(itype(7'h03,1,18,23,-6));
            emit(itype(7'h03,5,19,23,-6));
        end
        emit(stype(0,15,23,-7));
        emit(itype(7'h03,0,15,23,-7));
        emit(itype(7'h03,4,17,23,-7));
        emit(stype(1,19,23,-4));
        emit(itype(7'h03,1,18,23,-4));
        emit(itype(7'h03,5,19,23,-4));
        emit(itype(7'h03,2,20,1,4));
        emit(stype(2,20,1,16));
        emit(itype(7'h13,0,23,1,16));
        emit(stype(2,20,23,0));
        emit(itype(7'h03,2,24,23,0));
        emit(itype(7'h13,0,25,1,32));
        emit(stype(2,25,1,20));
        emit(itype(7'h03,2,25,1,20));
        emit(stype(2,20,25,0));
        emit(itype(7'h03,2,26,25,0));
        // Branch from a load; kill wrong-path memory accesses and M operations.
        emit(btype(0,26,20,12));
        emit(stype(2,2,1,48));
        emit(itype(7'h13,0,28,0,777));
        emit(btype(1,26,20,12));
        emit(itype(7'h13,0,28,0,1));
        emit(32'h00000013);
        emit(itype(7'h13,0,2,0,-1));
        emit(itype(7'h13,0,3,0,1));
        emit(btype(4,2,3,12));
        emit(itype(7'h03,2,27,1,48));
        emit(rtype(1,0,27,2,3));
        emit(btype(5,2,3,8));
        emit(itype(7'h13,0,28,28,1));
        emit(btype(6,3,2,12));
        emit(stype(2,2,1,48));
        emit(stype(2,2,1,52));
        emit(btype(7,2,3,12));
        emit(stype(2,2,1,48));
        emit(stype(2,2,1,52));
        emit(jtype(27,12));
        emit(stype(2,2,1,52));
        emit(itype(7'h13,0,28,0,888));
        emit(itype(7'h13,0,28,27,4));
        emit(itype(7'h13,0,29,0,(program_size+4)*4+1));
        emit(itype(7'h67,0,30,29,0));
        emit(stype(2,2,1,52));
        emit(itype(7'h03,2,28,1,48));
        emit(itype(7'h13,0,31,30,4));
        emit(itype(7'h13,0,29,0,(program_size+6)*4));
        emit(stype(2,29,1,24));
        emit(itype(7'h03,2,29,1,24));
        emit(itype(7'h67,0,30,29,0));
        emit(stype(2,2,1,52));
        emit(itype(7'h03,2,28,1,48));
        emit(itype(7'h13,0,31,30,4));
        emit(itype(7'h13,0,0,0,123));
        // Consecutive M instructions, older M/W draining, and dependent operands.
        emit(itype(7'h13,0,2,0,-37));
        emit(itype(7'h13,0,3,0,5));
        emit(stype(2,3,1,28));
        emit(rtype(1,0,4,2,3));
        emit(rtype(1,4,5,4,3));
        emit(rtype(1,6,6,4,3));
        emit(rtype(0,0,7,5,6));
        emit(rtype(1,5,8,4,3));
        emit(rtype(1,7,9,4,3));
        emit(itype(7'h03,2,12,1,28));
        emit(rtype(1,0,13,2,3));
        emit(rtype(0,0,14,12,13));
        emit(itype(7'h03,2,15,1,0));
        emit(rtype(1,0,16,15,3));
        emit(rtype(1,0,17,16,3));
        emit(rtype(1,4,18,17,15));
        emit(itype(7'h13,0,19,18,1));
        emit(itype(7'h13,0,20,0,0));
        emit(rtype(1,4,21,2,20));
        emit(rtype(1,6,22,2,20));
        constant_reg(23,32'h80000000);
        emit(itype(7'h13,0,24,0,-1));
        emit(rtype(1,4,25,23,24));
        emit(rtype(1,6,26,23,24));
        emit(rtype(1,0,0,2,3));
        emit({20'b0,5'd28,7'h17});
        emit(itype(7'h13,0,28,28,4));
        emit(itype(7'h13,0,29,0,6));
        emit(itype(7'h13,0,29,29,-1));
        emit(btype(1,29,0,-4));
        for (sample = 0; sample < 64; sample = sample + 1) begin
            emit(itype(7'h13,0,2+sample%12,2+(sample+11)%12,sample-32));
            emit(rtype(0,4,2+(sample+1)%12,2+sample%12,2+(sample+2)%12));
            emit(stype(2,2+(sample+1)%12,1,64+4*(sample%8)));
            emit(itype(7'h03,2,2+(sample+3)%12,1,64+4*(sample%8)));
        end
        emit(itype(7'h13,0,31,0,123));
        emit(stype(2,31,0,12'h3fc));
        emit(jtype(0,0));
        repeat (2) @(posedge CLK);
        run_and_check;

        // Cancel a pending store and the simultaneous older W-stage write.
        clear_program;
        emit(itype(7'h13,0,1,0,12'h100));
        emit(itype(7'h13,0,2,0,88));
        emit(stype(2,2,1,0));
        emit(jtype(0,0));
        @(negedge CLK); RESET = 0;
        wait (MemWrite_out !== 0);
        @(negedge CLK); RESET = 1;
        repeat (2) @(posedge CLK);
        #1;
        if (dmem[256] !== 8'ha5) fail("reset failed to cancel pending store");
        if (dut.RegFile1.RegBank[2] !== 0) fail("reset failed to cancel pending register write");
        @(negedge CLK);
        clear_program;
        emit(itype(7'h13,0,1,0,91));
        emit(stype(2,1,0,12'h3fc));
        emit(jtype(0,0));
        run_and_check;

        // Reset multiply in progress, then run a new multiply with new operands.
        clear_program;
        emit(itype(7'h13,0,1,0,12));
        emit(itype(7'h13,0,2,0,7));
        emit(rtype(1,0,3,1,2));
        emit(jtype(0,0));
        @(negedge CLK); RESET = 0;
        wait (dut.MCycle1.Busy === 1);
        repeat (3) @(negedge CLK);
        RESET = 1;
        repeat (2) @(posedge CLK);
        @(negedge CLK);
        clear_program;
        emit(itype(7'h13,0,1,0,9));
        emit(itype(7'h13,0,2,0,5));
        emit(rtype(1,0,3,1,2));
        emit(stype(2,3,0,12'h3fc));
        emit(jtype(0,0));
        run_and_check;
        $display("PASS: all pipeline regressions completed (%0d phases)", completed_phases);
        $finish;
    end

    initial begin
        #200000;
        fail("global timeout");
    end
endmodule
