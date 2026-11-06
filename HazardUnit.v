`timescale 1ns / 1ps

// CG3207 Chapter 5: slides 24, 25, 29, 32 and 35.
// This is combinational control logic: it has no clock or stored state.
// PCSrc_E is two bits in the supplied RV, unlike the one-bit slide diagram.
module HazardUnit (
    input [4:0] rs1_D,
    input [4:0] rs2_D,
    input [4:0] rs1_E,
    input [4:0] rs2_E,
    input [4:0] rd_E,
    input [4:0] rs2_M,
    input [4:0] rd_M,
    input [4:0] rd_W,
    input MemtoReg_E,
    input [1:0] PCSrc_E,
    input RegWrite_M,
    input MemWrite_M,
    input RegWrite_W,
    input MemtoReg_W,
    output Stall_F,
    output Stall_D,
    output Flush_D,
    output Forward1_D,
    output Forward2_D,
    output Flush_E,
    output reg [1:0] ForwardA_E,
    output reg [1:0] ForwardB_E,
    output Forward_M
);
    wire lwStall;
    wire Redirect_E;

    // Slide 24: prefer the youngest matching producer, M before W.
    // 00 = registered operand, 01 = Result_W, 10 = ALUResult_M.
    always @(*) begin
        ForwardA_E = 2'b00;
        if (RegWrite_M && (rd_M != 0) && (rs1_E == rd_M))
            ForwardA_E = 2'b10;
        else if (RegWrite_W && (rd_W != 0) && (rs1_E == rd_W))
            ForwardA_E = 2'b01;

        ForwardB_E = 2'b00;
        if (RegWrite_M && (rd_M != 0) && (rs2_E == rd_M))
            ForwardB_E = 2'b10;
        else if (RegWrite_W && (rd_W != 0) && (rs2_E == rd_W))
            ForwardB_E = 2'b01;
    end

    // Slide 35: bypass W to D before capturing the D/E operands.
    assign Forward1_D = RegWrite_W && (rd_W != 0) && (rs1_D == rd_W);
    assign Forward2_D = RegWrite_W && (rd_W != 0) && (rs2_D == rd_W);

    // Slide 25: forward the completed load to store data in M.
    // The RV applies this mux BEFORE byte/halfword lane alignment.
    assign Forward_M = MemWrite_M && MemtoReg_W && RegWrite_W &&
                       (rd_W != 0) && (rs2_M == rd_W);

    // Slide 29's conservative load-use rule, with its suggested x0 guard.
    // It also covers lb/lbu/lh/lhu because MemtoReg_E marks all loads.
    // The slide's optional opcode/store-data exceptions are not implemented:
    // without opcode inputs some immediate bit fields can cause extra stalls.
    assign lwStall = MemtoReg_E && (rd_E != 0) &&
                     ((rs1_D == rd_E) || (rs2_D == rd_E));
    assign Stall_F = lwStall;
    assign Stall_D = lwStall;

    // Slide 32: kill the younger F/D and D/E instructions on a redirect.
    assign Redirect_E = (PCSrc_E != 2'b00);
    assign Flush_D = Redirect_E;
    assign Flush_E = lwStall || Redirect_E;
endmodule
