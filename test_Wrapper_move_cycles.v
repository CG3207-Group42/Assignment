`timescale 1ns / 1ps

// Run with Wrapper.v, processor components and AA_IROM_G/AA_DMEM_G.mem.
// Stub only OLED drawing so real input debounce and move logic run quickly.
module test_Wrapper_move_cycles;
    reg CLK = 0, RESET = 1;
    reg [15:0] DIP = 0;
    reg [2:0] PB = 0;
    wire [31:0] display;
    integer i, run, cycles, render_entries = 0;
    integer starts = 0, measurements = 0, clears = 0;
    reg timing = 0, pending_display = 0, wrap_seeded = 0;
    reg [31:0] render_pc, start_cycle, expected_cycles, held_display;
    reg [31:0] measured [0:1];

    Wrapper dut (
        .DIP(DIP), .PB(PB), .SEVENSEGHEX(display), .UART_TX_ready(1'b1),
        .UART_RX(8'b0), .UART_RX_valid(1'b0), .ACCEL_Data(32'b0),
        .ACCEL_DReady(1'b0), .RESET(RESET), .CLK(CLK)
    );
    always #5 CLK = ~CLK;

    // Seed the third response near wrap before its start timestamp is read.
    always @(negedge CLK) begin
        if (!RESET && measurements == 2 && !wrap_seeded &&
            dut.Instr === 32'h0a04ab03) begin // lw s6,160(s1)
            dut.cycle_count = 32'hfffffff0;
            wrap_seeded = 1;
        end
    end

    always @(posedge CLK) begin
        if (!RESET) begin
            if (timing && dut.RV1.PC_E == render_pc)
                $fatal(1, "OLED rendering was included in the timed interval");
            if (dut.MemRead && dut.ALUResult == 32'hffff00a0) begin
                if (dut.RV1.rd_M == 22) begin // s6 receives start timestamp.
                    if (timing || pending_display)
                        $fatal(1, "A new measurement started before the last completed");
                    start_cycle = dut.cycle_count;
                    timing = 1;
                    starts = starts + 1;
                end
                else if (dut.RV1.rd_M == 5) begin // t0 receives end timestamp.
                    if (!timing)
                        $fatal(1, "End timestamp without an accepted human move");
                    expected_cycles = dut.cycle_count - start_cycle;
                    if (expected_cycles == 0 || expected_cycles > 10000)
                        $fatal(1, "Invalid response interval %0d", expected_cycles);
                    if (measurements == 2 &&
                        (!wrap_seeded || dut.cycle_count >= start_cycle))
                        $fatal(1, "Counter did not wrap during the third response");
                    timing = 0;
                    pending_display = 1;
                end
            end
            if (dut.MemWrite && dut.dec_SEVENSEG) begin
                if (dut.MemWrite_out !== 4'b1111)
                    $fatal(1, "Response count was not written as a full word");
                if (dut.WriteData_out == 0) begin
                    if (timing || pending_display)
                        $fatal(1, "Display cleared during an active measurement");
                    clears = clears + 1;
                    #1;
                    if (display !== 0)
                        $fatal(1, "Display did not clear for new game/move");
                end
                else begin
                    if (!pending_display || dut.WriteData_out !== expected_cycles)
                        $fatal(1, "Displayed %0d cycles, expected %0d",
                               dut.WriteData_out, expected_cycles);
                    pending_display = 0;
                    measurements = measurements + 1;
                    if (measurements == 1)
                        measured[run] = expected_cycles;
                    #1;
                    if (display !== expected_cycles)
                        $fatal(1, "Seven-segment register did not retain the count");
                end
            end
        end
    end

    task select_square;
        input integer square;
        begin
            DIP[8:0] = 9'b1 << square;
            cycles = 0;
            while (dut.DMEM[4] !== square && cycles < 15000) begin
                @(negedge CLK);
                cycles = cycles + 1;
            end
            if (cycles >= 15000)
                $fatal(1, "Square %0d was not selected", square);
        end
    endtask

    task confirm_move;
        input integer expected_measurements;
        input integer expected_moves;
        begin
            PB = 3'b010;
            cycles = 0;
            while (measurements < expected_measurements && cycles < 25000) begin
                @(negedge CLK);
                cycles = cycles + 1;
            end
            if (cycles >= 25000 || dut.DMEM[0][23:16] !== expected_moves)
                $fatal(1, "AI failed to reply: measurements=%0d, moves=%0d",
                       measurements, dut.DMEM[0][23:16]);
        end
    endtask

    initial begin
        #1;
        // Find render's unique stack-frame prologue instead of fixing its PC.
        for (i = 0; i < 2048; i = i + 1) begin
            if (dut.IROM[i] === 32'hfe010113) begin // addi sp,sp,-32
                render_pc = 32'h00400000 + i*4;
                // Allow JAL's link register to write back before returning.
                dut.IROM[i] = 32'h00000013;
                dut.IROM[i+4] = 32'h00008067; // jalr zero,0(ra)
                render_entries = render_entries + 1;
            end
        end
        if (render_entries != 1)
            $fatal(1, "Expected exactly one render entry, found %0d", render_entries);

        for (run = 0; run < 2; run = run + 1) begin
            RESET = 1;
            DIP = run ? 16'h8001 : 16'h0001;
            PB = 0;
            timing = 0; pending_display = 0; wrap_seeded = 0;
            starts = 0; measurements = 0; clears = 0;
            repeat (3) @(negedge CLK);
            RESET = 0;
            cycles = 0;
            while (clears == 0 && cycles < 1000) begin
                @(negedge CLK);
                cycles = cycles + 1;
            end
            if (cycles >= 1000)
                $fatal(1, "Game did not initialize the display");
            select_square(0);
            if (display !== 0)
                $fatal(1, "Opening move should display zero cycles");
            confirm_move(1, 3);
            if (dut.DMEM[0][15:0] !== 16'h0009)
                $fatal(1, "Unexpected first human/AI moves");

            held_display = display;
            repeat (6000) @(negedge CLK); // Held confirmation must not repeat.
            PB = 0;
            repeat (6000) @(negedge CLK); // Human thinking time.
            PB = 3'b010; // Try occupied square 0: reject without clearing count.
            repeat (6000) @(negedge CLK);
            if (display !== held_display || starts != 1 || measurements != 1)
                $fatal(1, "Waiting, held key or invalid move changed the timing");
            PB = 0;
            repeat (6000) @(negedge CLK);
            select_square(2);
            confirm_move(2, 5);
            if (dut.DMEM[0][15:0] !== 16'h0099)
                $fatal(1, "Unexpected second human/AI moves");

            PB = 0;
            repeat (6000) @(negedge CLK);
            select_square(5);
            confirm_move(3, 7);
            held_display = display;
            repeat (6000) @(negedge CLK);
            if (dut.DMEM[5] !== 2 || display !== held_display || starts != 3)
                $fatal(1, "AI win did not retain its response time");
            PB = 0;
            repeat (6000) @(negedge CLK);
            PB = 3'b001; // Software new game clears the measurement.
            repeat (6000) @(negedge CLK);
            if (display !== 0 || dut.DMEM[0][23:16] !== 1)
                $fatal(1, "New game did not clear the displayed timing");
            $display("PASS: predictor=%0d, three AI response timings, waiting/invalid moves, win, counter wrap and new game", run);
        end
        $display("PASS: same first response measured %0d cycles disabled / %0d enabled",
                 measured[0], measured[1]);
        $finish;
    end

    initial begin
        #5000000;
        $fatal(1, "Simulation timeout");
    end
endmodule
