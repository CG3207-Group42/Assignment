`timescale 1ns / 1ps

module test_MCycle;

    reg CLK = 1'b0 ;
    reg RESET = 1'b1 ;
    reg Start = 1'b0 ;
    reg [1:0] MCycleOp = 2'b11 ;
    reg [3:0] Operand1 = 4'b0 ;
    reg [3:0] Operand2 = 4'b0 ;

    wire [3:0] Result1 ;
    wire [3:0] Result2 ;
    wire Busy ;

    integer failures = 0 ;
    integer tests_run = 0 ;
    integer op, a, b ;
    integer signed_a, signed_b ;
    integer reference_result, reference_remainder ;

    MCycle dut(
        CLK,
        RESET,
        Start,
        MCycleOp,
        Operand1,
        Operand2,
        Result1,
        Result2,
        Busy
    ) ;

    always #5 CLK = ~CLK ;

    // MCycleOp: signed/unsigned multiplication = 00/01, division = 10/11.
    task run_test ;
        input [1:0] op ;
        input [3:0] operand1 ;
        input [3:0] operand2 ;
        input [3:0] expected_result1 ;
        input [3:0] expected_result2 ;
        input [8*48-1:0] test_name ;
        integer cycles, expected_cycles ;
        begin
            @(negedge CLK) ;
            MCycleOp = op ;
            Operand1 = operand1 ;
            Operand2 = operand2 ;
            Start = 1'b1 ;
            #1 ;

            tests_run = tests_run + 1 ;
            if (Busy !== 1'b1) begin
                $display("FAIL: %0s: Busy was not asserted after Start", test_name) ;
                failures = failures + 1 ;
            end

            // Keep Start asserted through the accepting edge. Release it
            // immediately afterwards so it cannot restart when returning to
            // IDLE.
            @(posedge CLK) ;
            #1 ;
            Start = 1'b0 ;

            // Four-bit unit: accept + prepare + iterations + finish.
            // Division registers subtract and commit in separate clocks.
            expected_cycles = op[1] ? (2*4 + 3) : (4 + 3) ;
            cycles = 1 ;
            while ((Busy === 1'b1) && (cycles <= expected_cycles)) begin
                @(posedge CLK) ;
                #1 ;
                cycles = cycles + 1 ;
            end
            #1 ;

            if (Busy !== 1'b0) begin
                $display("FAIL: %0s: Busy did not clear", test_name) ;
                failures = failures + 1 ;
            end
            if (cycles != expected_cycles) begin
                $display("FAIL: %0s: op=%b operands=%h,%h took %0d clocks, expected %0d",
                         test_name, op, operand1, operand2, cycles, expected_cycles) ;
                failures = failures + 1 ;
            end
            if (Result1 !== expected_result1) begin
                $display("FAIL: %0s: op=%b operands=%h,%h Result1 got %h, expected %h",
                         test_name, op, operand1, operand2, Result1, expected_result1) ;
                failures = failures + 1 ;
            end
            if (Result2 !== expected_result2) begin
                $display("FAIL: %0s: op=%b operands=%h,%h Result2 got %h, expected %h",
                         test_name, op, operand1, operand2, Result2, expected_result2) ;
                failures = failures + 1 ;
            end

            @(negedge CLK) ;
        end
    endtask

    initial begin
        // RESET is active high in MCycle's sequential initialization logic.
        repeat (2) @(posedge CLK) ;
        @(negedge CLK) ; // Avoid racing the DUT's sequential reset logic.
        RESET = 1'b0 ;

        // Low product only; Result2 is zero for both multiplication modes.
        run_test(2'b00, 4'd7, 4'd3, 4'd5, 4'd0, "signed 7 * 3 low bits") ;
        run_test(2'b00, -4'sd7, 4'd3, 4'hb, 4'd0, "signed -7 * 3 low bits") ;
        run_test(2'b00, -4'sd8, -4'sd1, 4'h8, 4'd0, "signed minimum * -1 low bits") ;
        run_test(2'b01, 4'hf, 4'hf, 4'd1, 4'd0, "unsigned 15 * 15 low bits") ;

        // Signed division: positive, negative, exact, and non-exact cases.
        run_test(2'b10, 4'd7,  4'd2,  4'd3,  4'd1, "signed 7 / 2") ;
        run_test(2'b10, -4'sd7, 4'd2, -4'sd3, -4'sd1, "signed -7 / 2") ;
        run_test(2'b10, 4'd7, -4'sd2, -4'sd3, 4'd1, "signed 7 / -2") ;
        run_test(2'b10, -4'sd7, -4'sd2, 4'd3, -4'sd1, "signed -7 / -2") ;
        run_test(2'b10, -4'sd8, 4'd2, -4'sd4, 4'd0, "signed minimum / 2") ;
        run_test(2'b10, -4'sd8, -4'sd1, -4'sd8, 4'd0, "signed minimum / -1") ;
        run_test(2'b10, 4'd7,  4'd8,  4'd0,  4'd7, "signed dividend smaller") ;
        run_test(2'b10, 4'd0, -4'sd3, 4'd0, 4'd0, "signed zero dividend") ;

        // Unsigned division: maximum value, exact, remainder, and small dividend.
        run_test(2'b11, 4'hf, 4'd1, 4'hf, 4'd0, "unsigned maximum / 1") ;
        run_test(2'b11, 4'hf, 4'd2, 4'd7, 4'd1, "unsigned 15 / 2") ;
        run_test(2'b11, 4'd8,  4'hf, 4'd0, 4'd8, "unsigned dividend smaller") ;
        run_test(2'b11, 4'd0,  4'd3, 4'd0, 4'd0, "unsigned zero dividend") ;
        run_test(2'b11, 4'hf, 4'hf, 4'd1, 4'd0, "unsigned equal operands") ;

        // RISC-V division-by-zero behavior for both operation types.
        run_test(2'b10, 4'd7,  4'd0, 4'hf, 4'd7, "signed divide by zero") ;
        run_test(2'b11, 4'hf, 4'd0, 4'hf, 4'hf, "unsigned divide by zero") ;
        run_test(2'b10, -4'sd8, 4'd0, 4'hf, 4'h8, "signed minimum divide by zero") ;

        if (failures == 0)
            $display("PASS: %0d tests completed (division and multiplication)", tests_run) ;
        else
            $fatal(1, "FAIL: %0d failures in %0d tests", failures, tests_run) ;

        $finish ;
    end

endmodule
