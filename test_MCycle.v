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

    // MCycleOp: 2'b10 = signed division, 2'b11 = unsigned division.
    task run_division_test ;
        input [1:0] op ;
        input [3:0] dividend ;
        input [3:0] divisor ;
        input [3:0] expected_quotient ;
        input [3:0] expected_remainder ;
        input [127:0] test_name ;
        integer cycles ;
        begin
            @(negedge CLK) ;
            MCycleOp = op ;
            Operand1 = dividend ;
            Operand2 = divisor ;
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

            // Division completes on the accepting edge's following state
            // update. Allow a bounded wait for Busy to fall.
            cycles = 0 ;
            while ((Busy === 1'b1) && (cycles < 4)) begin
                @(posedge CLK) ;
                #1 ;
                cycles = cycles + 1 ;
            end
            #1 ;

            if (Busy !== 1'b0) begin
                $display("FAIL: %0s: Busy did not clear", test_name) ;
                failures = failures + 1 ;
            end
            if (Result1 !== expected_quotient) begin
                $display("FAIL: %0s: quotient got %h, expected %h",
                         test_name, Result1, expected_quotient) ;
                failures = failures + 1 ;
            end
            if (Result2 !== expected_remainder) begin
                $display("FAIL: %0s: remainder got %h, expected %h",
                         test_name, Result2, expected_remainder) ;
                failures = failures + 1 ;
            end

            @(negedge CLK) ;
        end
    endtask

    initial begin
        // RESET is active high in MCycle's sequential initialization logic.
        repeat (2) @(posedge CLK) ;
        RESET = 1'b0 ;

        // Signed division: positive, negative, exact, and non-exact cases.
        run_division_test(2'b10, 4'd7,  4'd2,  4'd3,  4'd1, "signed 7 / 2") ;
        run_division_test(2'b10, -4'sd7, 4'd2, -4'sd3, -4'sd1, "signed -7 / 2") ;
        run_division_test(2'b10, 4'd7, -4'sd2, -4'sd3, 4'd1, "signed 7 / -2") ;
        run_division_test(2'b10, -4'sd7, -4'sd2, 4'd3, -4'sd1, "signed -7 / -2") ;
        run_division_test(2'b10, -4'sd8, 4'd2, -4'sd4, 4'd0, "signed minimum / 2") ;
        run_division_test(2'b10, -4'sd8, -4'sd1, -4'sd8, 4'd0, "signed minimum / -1") ;
        run_division_test(2'b10, 4'd7,  4'd8,  4'd0,  4'd7, "signed dividend smaller") ;
        run_division_test(2'b10, 4'd0, -4'sd3, 4'd0, 4'd0, "signed zero dividend") ;

        // Unsigned division: maximum value, exact, remainder, and small dividend.
        run_division_test(2'b11, 4'hf, 4'd1, 4'hf, 4'd0, "unsigned maximum / 1") ;
        run_division_test(2'b11, 4'hf, 4'd2, 4'd7, 4'd1, "unsigned 15 / 2") ;
        run_division_test(2'b11, 4'd8,  4'hf, 4'd0, 4'd8, "unsigned dividend smaller") ;
        run_division_test(2'b11, 4'd0,  4'd3, 4'd0, 4'd0, "unsigned zero dividend") ;
        run_division_test(2'b11, 4'hf, 4'hf, 4'd1, 4'd0, "unsigned equal operands") ;

        // RISC-V division-by-zero behavior for both operation types.
        run_division_test(2'b10, 4'd7,  4'd0, 4'hf, 4'd7, "signed divide by zero") ;
        run_division_test(2'b11, 4'hf, 4'd0, 4'hf, 4'hf, "unsigned divide by zero") ;
        run_division_test(2'b10, -4'sd8, 4'd0, 4'hf, 4'h8, "signed minimum divide by zero") ;

        if (failures == 0)
            $display("PASS: %0d division tests completed", tests_run) ;
        else
            $display("FAIL: %0d failures in %0d division tests", failures, tests_run) ;

        $finish ;
    end

endmodule
