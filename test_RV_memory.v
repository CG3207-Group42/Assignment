`timescale 1ns / 1ps

// Standalone pipeline test with asynchronous instruction/data reads and
// byte-enabled synchronous writes, matching the RV memory interface.
// Run test_RV_memory with RV.v and its component modules as simulation sources.
module test_RV_memory;
    localparam [31:0] NOP = 32'h00000013;
    localparam BASE = 128;
    localparam [31:0] SOURCE2 = 32'h89abcdef;
    localparam [31:0] SOURCE3 = 32'h000005c3;

    reg CLK = 0;
    reg RESET = 1;
    wire [31:0] PC, ALUResult, WriteData_out;
    wire MemRead;
    wire [3:0] MemWrite_out;
    reg [31:0] imem [0:511];
    reg [7:0] dmem [0:255];
    reg [7:0] reference_mem [0:255];
    wire [31:0] Instr = PC < 2048 ? imem[PC[10:2]] : NOP;
    wire [7:0] word_address = {ALUResult[7:2], 2'b00};
    wire [31:0] ReadData_in = {dmem[word_address+3], dmem[word_address+2],
                              dmem[word_address+1], dmem[word_address]};

    reg [31:0] expected_load [0:255];
    reg [31:0] expected_load_address [0:255];
    reg [31:0] expected_store_address [0:255];
    reg [31:0] expected_store_data [0:255];
    reg [3:0] expected_store_mask [0:255];
    integer program_length = 0;
    integer load_count = 0, store_count = 0;
    integer loads_read = 0, loads_written = 0, stores_written = 0;
    integer stall_cycles = 0;
    integer i, lane, word_index, byte_index, cycles;
    reg checking = 1;
    reg [7:0] saved_byte;

    RV #(.PC_INIT(0)) dut (
        .CLK(CLK), .RESET(RESET), .BPEnable(1'b1),
        .Instr(Instr), .ReadData_in(ReadData_in),
        .MemRead(MemRead), .MemWrite_out(MemWrite_out), .PC(PC),
        .ALUResult(ALUResult), .WriteData_out(WriteData_out)
    );

    always #5 CLK = ~CLK;

    task emit;
        input [31:0] instruction;
        begin
            imem[program_length] = instruction;
            program_length = program_length + 1;
        end
    endtask

    task nops;
        begin
            // Keep these memory-size checks independent of forwarding timing.
            // Unpadded dependencies are covered by test_RV_branch_hazards.
            emit(NOP); emit(NOP); emit(NOP);
        end
    endtask

    task load;
        input [2:0] size;
        input integer offset;
        reg [11:0] immediate;
        reg [31:0] value;
        integer address;
        begin
            immediate = offset;
            address = BASE + offset;
            // Build the reference from individual bytes, independent of the
            // DUT's word selection and shifting implementation.
            case (size)
                3'b000: value = {{24{reference_mem[address][7]}}, reference_mem[address]};
                3'b100: value = {24'b0, reference_mem[address]};
                3'b001: value = {{16{reference_mem[address+1][7]}},
                                reference_mem[address+1], reference_mem[address]};
                3'b101: value = {16'b0, reference_mem[address+1], reference_mem[address]};
                default: value = {reference_mem[address+3], reference_mem[address+2],
                                  reference_mem[address+1], reference_mem[address]};
            endcase
            expected_load[load_count] = value;
            expected_load_address[load_count] = address;
            load_count = load_count + 1;
            emit({immediate, 5'd1, size, 5'd10, 7'b0000011});
        end
    endtask

    task store;
        input [2:0] size;
        input integer offset;
        input [4:0] source;
        reg [11:0] immediate;
        reg [31:0] value, bus_data;
        reg [3:0] mask;
        integer address, count, b;
        begin
            immediate = offset;
            address = BASE + offset;
            case (source)
                5'd2: value = SOURCE2;
                5'd3: value = SOURCE3;
                default: value = 0;
            endcase
            count = 1 << size;
            mask = 0;
            bus_data = 0;
            for (b = 0; b < count; b = b + 1) begin
                reference_mem[address+b] = value[b*8 +: 8];
                mask[(address % 4)+b] = 1;
                bus_data[((address % 4)+b)*8 +: 8] = value[b*8 +: 8];
            end
            expected_store_address[store_count] = address;
            expected_store_data[store_count] = bus_data;
            expected_store_mask[store_count] = mask;
            store_count = store_count + 1;
            emit({immediate[11:5], source, 5'd1, size, immediate[4:0], 7'b0100011});
        end
    endtask

    always @(posedge CLK) begin
        if (RESET) begin
            if (MemRead !== 0 || MemWrite_out !== 0 || dut.WE_W !== 0)
                $fatal(1, "Memory or register write enabled during reset");
        end
        else begin
            if (checking) begin
                if (dut.Stall_E)
                    stall_cycles = stall_cycles + 1;
                if (MemRead) begin
                    if (loads_read >= load_count ||
                        ALUResult !== expected_load_address[loads_read])
                        $fatal(1, "Load %0d: unexpected address %h", loads_read, ALUResult);
                    loads_read = loads_read + 1;
                end
                if (dut.WE_W && dut.rd_W == 10) begin
                    if (loads_written >= load_count ||
                        dut.WD_W !== expected_load[loads_written])
                        $fatal(1, "Load %0d: got %h, expected %h", loads_written,
                               dut.WD_W, expected_load[loads_written]);
                    loads_written = loads_written + 1;
                end
                if (MemWrite_out != 0) begin
                    if (stores_written >= store_count ||
                        ALUResult !== expected_store_address[stores_written] ||
                        MemWrite_out !== expected_store_mask[stores_written])
                        $fatal(1, "Store %0d: unexpected address %h / mask %b",
                               stores_written, ALUResult, MemWrite_out);
                    for (lane = 0; lane < 4; lane = lane + 1)
                        if (MemWrite_out[lane] &&
                            WriteData_out[lane*8 +: 8] !== expected_store_data[stores_written][lane*8 +: 8])
                            $fatal(1, "Store %0d: incorrect byte lane %0d", stores_written, lane);
                    stores_written = stores_written + 1;
                end
            end
            for (byte_index = 0; byte_index < 4; byte_index = byte_index + 1)
                if (MemWrite_out[byte_index])
                    dmem[word_address+byte_index] <= WriteData_out[byte_index*8 +: 8];
        end
    end

    task assert_reset;
        begin
            RESET = 1;
            #1;
            if (MemRead !== 0 || MemWrite_out !== 0 || dut.WE_W !== 0)
                $fatal(1, "Reset failed to suppress pending memory/register access");
            repeat (2) @(negedge CLK);
        end
    endtask

    initial begin
        for (i = 0; i < 512; i = i + 1)
            imem[i] = NOP;
        for (i = 0; i < 256; i = i + 1)
            dmem[i] = i ^ 8'ha5;
        // Includes zero, sign boundaries, positive values and all ones in
        // every byte lane and both halfword positions across these words.
        {dmem[131], dmem[130], dmem[129], dmem[128]} = 32'h7fff8000;
        {dmem[135], dmem[134], dmem[133], dmem[132]} = 32'hff7f0080;
        {dmem[139], dmem[138], dmem[137], dmem[136]} = 32'h8000ffff;
        {dmem[143], dmem[142], dmem[141], dmem[140]} = 32'h00017fff;
        for (i = 0; i < 256; i = i + 1)
            reference_mem[i] = dmem[i];

        emit(32'h08000093); // addi x1, x0, 128
        emit(32'h89abd137); // lui x2, 0x89abd
        emit(32'h5c300193); // addi x3, x0, 0x5c3
        nops;
        emit(32'hdef10113); // addi x2, x2, -529 -> 0x89abcdef
        nops;

        // Back-to-back loads with changing size, sign and byte offset.
        for (word_index = 0; word_index < 4; word_index = word_index + 1) begin
            for (i = 0; i < 4; i = i + 1) begin
                load(3'b000, word_index*4+i);
                load(3'b100, word_index*4+i);
            end
            load(3'b001, word_index*4);
            load(3'b101, word_index*4);
            load(3'b001, word_index*4+2);
            load(3'b101, word_index*4+2);
            load(3'b010, word_index*4);
        end

        // Reading the whole word after each partial store also checks that
        // bytes outside the enabled lanes retain their previous values.
        for (i = 0; i < 4; i = i + 1) begin
            store(3'b000, 32+i, 5'd2);
            load(3'b010, 32);
            load(3'b000, 32+i);
            load(3'b100, 32+i);
        end
        store(3'b001, 36, 5'd2);
        load(3'b010, 36);
        load(3'b001, 36);
        load(3'b101, 36);
        store(3'b001, 38, 5'd3);
        load(3'b010, 36);
        load(3'b001, 38);
        load(3'b101, 38);
        store(3'b010, 40, 5'd2);
        load(3'b010, 40);
        store(3'b010, 44, 5'd0);
        load(3'b010, 44);

        // Signed I/S immediates and consecutive stores of different sizes.
        store(3'b000, -63, 5'd3);
        store(3'b001, -62, 5'd2);
        store(3'b010, -60, 5'd3);
        load(3'b000, -63);
        load(3'b100, -63);
        load(3'b001, -62);
        load(3'b101, -62);
        load(3'b010, -60);

        // Older memory operations must drain while E stalls; younger ones
        // must retain their size/data and execute exactly once afterwards.
        load(3'b000, 1);
        emit({7'b0000001, 5'd3, 5'd3, 3'b000, 5'd11, 7'b0110011}); // mul x11,x3,x3
        store(3'b001, 50, 5'd2);
        load(3'b101, 50);
        store(3'b000, 49, 5'd3);
        emit({7'b0000001, 5'd3, 5'd3, 3'b000, 5'd11, 7'b0110011});
        load(3'b001, 50);
        load(3'b010, 48);

        repeat (3) @(negedge CLK);
        RESET = 0;
        cycles = 0;
        while ((PC < program_length*4 || loads_written < load_count ||
                stores_written < store_count) && cycles < 1000) begin
            @(negedge CLK);
            cycles = cycles + 1;
        end
        repeat (6) @(negedge CLK);
        if (cycles >= 1000 || loads_read != load_count || loads_written != load_count ||
            stores_written != store_count || stall_cycles == 0)
            $fatal(1, "Incomplete execution: reads=%0d loads=%0d/%0d stores=%0d/%0d stalls=%0d",
                   loads_read, loads_written, load_count, stores_written, store_count, stall_cycles);
        if (dut.RegFile1.RegBank[10] !== expected_load[load_count-1] ||
            dut.RegFile1.RegBank[11] !== SOURCE3*SOURCE3)
            $fatal(1, "Incorrect final load/multiply register value");
        for (i = 0; i < 256; i = i + 1)
            if (dmem[i] !== reference_mem[i])
                $fatal(1, "Memory byte %0d: got %h, expected %h", i, dmem[i], reference_mem[i]);

        // Assert reset with an active store, then with an active load.
        checking = 0;
        assert_reset;
        for (i = 0; i < 512; i = i + 1)
            imem[i] = NOP;
        imem[0] = 32'h00000023; // sb x0, 0(x0)
        saved_byte = dmem[0];
        RESET = 0;
        wait (MemWrite_out == 4'b0001);
        @(negedge CLK);
        assert_reset;
        if (dmem[0] !== saved_byte)
            $fatal(1, "Store committed despite reset");
        imem[0] = 32'h00000503; // lb x10, 0(x0)
        RESET = 0;
        wait (MemRead == 1);
        @(negedge CLK);
        assert_reset;
        if (dut.RegFile1.RegBank[10] !== expected_load[load_count-1])
            $fatal(1, "Load committed despite reset");

        $display("PASS: %0d loads, %0d stores, all byte/halfword lanes, signed/unsigned extension, negative offsets, %0d stall cycles, and reset",
                 load_count, store_count, stall_cycles);
        $finish;
    end

    initial begin
        #20000;
        $fatal(1, "Simulation timeout");
    end
endmodule
