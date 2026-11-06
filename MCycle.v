`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: NUS
// Engineer: Shahzor Ahmad, Rajesh C Panicker
// 
// Create Date: 27.09.2016 10:59:44
// Design Name: 
// Module Name: MCycle
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////
/* 
----------------------------------------------------------------------------------
--	(c) Shahzor Ahmad, Rajesh C Panicker
--	License terms :
--	You are free to use this code as long as you
--		(i) DO NOT post it on any public repository;
--		(ii) use it only for educational purposes;
--		(iii) accept the responsibility to ensure that your implementation does not violate any intellectual property of ARM Holdings or other entities.
--		(iv) accept that the program is provided "as is" without warranty of any kind or assurance regarding its suitability for any particular purpose;
--		(v) send an email to rajesh.panicker@ieee.org briefly mentioning its use (except when used for the course CG3207 at the National University of Singapore);
--		(vi) retain this notice in this file or any files derived from this.
----------------------------------------------------------------------------------
*/

module MCycle
    #(parameter width = 4)
    (
        input CLK,
        input RESET,
        input Start,
        input [1:0] MCycleOp,
        input [width-1:0] Operand1,
        input [width-1:0] Operand2,
        output reg [width-1:0] Result1,
        output reg [width-1:0] Result2,
        output reg Busy
    );

    // Preserve the supplied encoding: 00/01 low-word multiplication,
    // 10 signed division, 11 unsigned division. No high-word multiply.
    localparam [2:0] IDLE       = 3'd0;
    localparam [2:0] PREPARE    = 3'd1;
    localparam [2:0] MULTIPLY   = 3'd2;
    localparam [2:0] DIV_SUB    = 3'd3;
    localparam [2:0] DIV_COMMIT = 3'd4;
    localparam [2:0] FINISH     = 3'd5;
    localparam COUNT_BITS = (width > 1) ? $clog2(width) : 1;
    localparam [COUNT_BITS-1:0] LAST_COUNT = width - 1;

    reg [2:0] state = IDLE;
    reg [COUNT_BITS-1:0] count = 0;
    reg [1:0] operation = 0;
    reg [width-1:0] raw_op1 = 0;
    reg [width-1:0] raw_op2 = 0;
    reg [width-1:0] shifted_op1 = 0;
    reg [width-1:0] shifted_op2 = 0;
    reg [width-1:0] temp_sum = 0;
    reg [width-1:0] quotient = 0;
    reg [width-1:0] remainder = 0;
    reg [width-1:0] divisor = 0;
    reg quotient_neg = 0;
    reg remainder_neg = 0;
    reg [width:0] trial_difference = 0;
    reg [width-1:0] trial_remainder = 0;

    wire SignedDivide = operation[1] && !operation[0];
    wire [width:0] ShiftedRemainder =
        ({1'b0, remainder} << 1) |
        {{width{1'b0}}, quotient[width-1]};
    wire [width:0] Difference =
        ShiftedRemainder - {1'b0, divisor};

    initial begin
        Result1 = 0;
        Result2 = 0;
    end

    // Like the supplied unit, Busy asserts immediately on Start. It stays
    // asserted until FINISH has registered both results. RV's existing
    // MCycleIssued_E logic prevents duplicate acceptance of an instruction.
    always @(*) begin
        Busy = 1'b0;
        if (!RESET)
            Busy = (state != IDLE) || Start;
    end

    // Every phase consumes only values captured on an earlier edge.
    // No input-to-magnitude-to-division chain crosses a single clock period.
    always @(posedge CLK) begin
        if (RESET) begin
            state <= IDLE;
            count <= 0;
            operation <= 0;
            raw_op1 <= 0;
            raw_op2 <= 0;
            shifted_op1 <= 0;
            shifted_op2 <= 0;
            temp_sum <= 0;
            quotient <= 0;
            remainder <= 0;
            divisor <= 0;
            quotient_neg <= 0;
            remainder_neg <= 0;
            trial_difference <= 0;
            trial_remainder <= 0;
            Result1 <= 0;
            Result2 <= 0;
        end
        else begin
            case (state)
                IDLE: begin
                    if (Start) begin
                        raw_op1 <= Operand1;
                        raw_op2 <= Operand2;
                        operation <= MCycleOp;
                        state <= PREPARE;
                    end
                end

                PREPARE: begin
                    count <= 0;
                    remainder <= 0;
                    temp_sum <= 0;
                    quotient_neg <= SignedDivide &&
                        (raw_op1[width-1] ^ raw_op2[width-1]) &&
                        (raw_op2 != 0);
                    remainder_neg <= SignedDivide && raw_op1[width-1];
                    if (operation[1]) begin
                        quotient <= (SignedDivide && raw_op1[width-1])
                                  ? -raw_op1 : raw_op1;
                        divisor <= (SignedDivide && raw_op2[width-1])
                                 ? -raw_op2 : raw_op2;
                        state <= DIV_SUB;
                    end
                    else begin
                        shifted_op1 <= raw_op1;
                        shifted_op2 <= raw_op2;
                        state <= MULTIPLY;
                    end
                end

                MULTIPLY: begin
                    // Low product is the same for signed/unsigned bit patterns.
                    if (shifted_op2[0])
                        temp_sum <= temp_sum + shifted_op1;
                    shifted_op1 <= shifted_op1 << 1;
                    shifted_op2 <= shifted_op2 >> 1;
                    if (count == LAST_COUNT)
                        state <= FINISH;
                    else
                        count <= count + 1'b1;
                end

                DIV_SUB: begin
                    // One extended subtract replaces compare-then-subtract.
                    // Register its value/borrow before using them as a mux select.
                    trial_difference <= Difference;
                    trial_remainder <= ShiftedRemainder[width-1:0];
                    quotient <= quotient << 1;
                    state <= DIV_COMMIT;
                end

                DIV_COMMIT: begin
                    if (!trial_difference[width]) begin
                        remainder <= trial_difference[width-1:0];
                        quotient <= quotient | {{(width-1){1'b0}}, 1'b1};
                    end
                    else
                        remainder <= trial_remainder;
                    if (count == LAST_COUNT)
                        state <= FINISH;
                    else begin
                        count <= count + 1'b1;
                        state <= DIV_SUB;
                    end
                end

                FINISH: begin
                    // Separate from the final arithmetic iteration. Quotient
                    // sign correction is suppressed for division by zero.
                    if (operation[1]) begin
                        Result1 <= quotient_neg ? -quotient : quotient;
                        Result2 <= remainder_neg ? -remainder : remainder;
                    end
                    else begin
                        Result1 <= temp_sum;
                        Result2 <= 0;
                    end
                    state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
