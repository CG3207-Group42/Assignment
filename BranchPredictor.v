`timescale 1ns / 1ps

// PC-indexed branch history table; each entry is a two-bit saturating counter.
// 00/01 predict not taken, 10/11 predict taken. Aliasing only affects accuracy.
module BranchPredictor #(
    parameter INDEX_BITS = 4
)(
    input CLK,
    input RESET,
    input [31:0] PC_F,
    output PredictTaken_F,
    input Update_E,
    input [31:0] PC_E,
    input Taken_E
);
    reg [1:0] BHT [0:(1 << INDEX_BITS)-1];
    wire [INDEX_BITS-1:0] read_index = PC_F[INDEX_BITS+1:2];
    wire [INDEX_BITS-1:0] write_index = PC_E[INDEX_BITS+1:2];
    integer i;

    assign PredictTaken_F = BHT[read_index][1];

    always @(posedge CLK) begin
        if (RESET) begin
            for (i = 0; i < (1 << INDEX_BITS); i = i + 1)
                BHT[i] <= 2'b01; // Weakly not taken.
        end
        else if (Update_E) begin
            if (Taken_E) begin
                if (BHT[write_index] != 2'b11)
                    BHT[write_index] <= BHT[write_index] + 2'b01;
            end
            else if (BHT[write_index] != 2'b00)
                BHT[write_index] <= BHT[write_index] - 2'b01;
        end
    end
endmodule
