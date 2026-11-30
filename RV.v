`timescale 1ns / 1ps
/*
----------------------------------------------------------------------------------
-- Company: NUS	
-- Engineer: (c) Rajesh Panicker  
-- 
-- Create Date: 09/22/2020 06:49:10 PM
-- Module Name: RV
-- Project Name: CG3207 Project
-- Target Devices: Nexys 4 / Basys 3
-- Tool Versions: Vivado 2019.2
-- Description: RISC-V Processor Module
-- 
-- Dependencies: NIL
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: The interface SHOULD NOT be modified (except making output reg) unless you modify Wrapper.v/vhd too. 
                        The implementation can be modified.
-- 
----------------------------------------------------------------------------------

----------------------------------------------------------------------------------
--	License terms :
--	You are free to use this code as long as you
--		(i) DO NOT post it on any public repository;
--		(ii) use it only for educational purposes;
--		(iii) accept the responsibility to ensure that your implementation does not violate anyone's intellectual property.
--		(iv) accept that the program is provided "as is" without warranty of any kind or assurance regarding its suitability for any particular purpose;
--		(v) send an email to rajesh<dot>panicker<at>ieee.org briefly mentioning its use (except when used for the course CG3207 at the National University of Singapore);
--		(vi) retain this notice in this file as well as any files derived from this.
----------------------------------------------------------------------------------
*/

// Change wire to reg if assigned inside a procedural (always) block. However, where it is easy enough, use assign instead of always.
// A 2-1 multiplexing can be done easily using an assign with a ternary operator
// For multiplexing with number of inputs > 2, a case construct within an always block is a natural fit. DO NOT to use nested ternary assignment operator as it hampers the readability of your code.


module RV #(
    parameter PC_INIT = 32'h00400000
)(
    input CLK,
    input RESET,
    //input Interrupt,      // for optional future use.
    input [31:0] Instr,
    input [31:0] ReadData_in,       // Name mangled to support lb/lbu/lh/lhu
    output MemRead,
    output reg [3:0] MemWrite_out,	// Column-wise write enable for sb/sh/sw. Each column is a byte.
    output [31:0] PC,
    output [31:0] ALUResult,
    output reg [31:0] WriteData_out,	// Byte-lane-aligned data for sb/sh/sw
    input BPEnable                // Synchronous runtime enable; 0 uses sequential fetch.
);
    

    // RV Signals
    wire [31:0] Instr_F;
    reg [31:0] ALUResult_M = 0;
    reg [2:0] SizeSel_M = 0;
    reg [31:0] ReadData_M;
    wire [31:0] ShiftedReadData_M;
    reg [31:0] WriteData_M = 0;
    reg MemWrite_M = 0;

    // The signals that are commented out (except CLK) will need to be
    // uncommented and attached a stage suffix for pipelining, except if
    // the connection is within the same stage.

    // RegFile signals
    //wire CLK;
    wire WE_W;
    wire [4:0] rs1_D;
    wire [4:0] rs2_D;
    reg [4:0] rd_W = 0;
    wire [31:0] WD_W;
    wire [31:0] R15;
    wire [31:0] RD1_D;
    wire [31:0] RD2_D;

    // Extend Module signals
    wire [2:0] ImmSrc_D;
    wire [24:0] InstrImm_D;
    wire [31:0] ExtImm_D;

    // Decoder signals
    wire [6:0] Opcode_D;
    wire [2:0] Funct3_D;
    wire [6:0] Funct7_D;
    wire [1:0] PCS_D;
    wire RegWrite_D;
    wire MemWrite_D;
    wire MemtoReg_D;
    wire [1:0] ALUSrcA_D;
    wire [1:0] ALUSrcB_D;
    //wire [2:0] ImmSrc_D;
    wire [3:0] ALUControl_D;

    // PC_Logic signals
    reg [1:0] PCS_E = 0;
    reg [2:0] Funct3_E = 0;
    //wire [2:0] ALUFlags_E;
    wire [1:0] PCSrc_E;

    // ALU signals
    reg [31:0] Src_A_E;
    reg [31:0] Src_B_E;
    reg [3:0] ALUControl_E = 0;
    wire [31:0] ALUResult_E;
    wire [2:0] ALUFlags_E;

    // ProgramCounter signals
    //wire CLK;
    //wire RESET
    wire WE_PC_F;
    reg [31:0] PC_IN_F;
    wire [31:0] PC_F;

    // Other internal signals.
    wire [31:0] Result_W;
    wire [31:0] ExecResult_E;
    // Stall_E is the existing multiply/divide hold; kept separate from
    // the slide hazard unit's one-cycle load-use stall.
    wire Stall_E;
    reg [4:0] rs1_E = 0, rs2_E = 0, rs2_M = 0;
    wire Stall_F, Stall_D, Flush_D, Flush_E;
    wire Forward1_D, Forward2_D, Forward_M;
    wire [1:0] ForwardA_E, ForwardB_E;
    wire [31:0] RD1Bypass_D, RD2Bypass_D;
    reg [31:0] ForwardRD1_E, ForwardRD2_E;
    wire [31:0] StoreData_M;
    wire Redirect_E;

    // Prediction follows its instruction through stalls, bubbles and flushes.
    wire BHTTaken_F;
    wire PredictTaken_F;
    wire [31:0] BranchImm_F;
    reg PredictTaken_D = 0;
    reg PredictTaken_E = 0;
    wire BranchTaken_E;

    // M extension signals
    wire IsMCycle_D;
    wire [1:0] MCycleOp_D;
    wire MCycleRemHigh_D;
    reg IsMCycle_E = 0;
    reg [1:0] MCycleOp_E = 0;
    reg MCycleRemHigh_E = 0;
    wire [31:0] MCycleResult1_E;
    wire [31:0] MCycleResult2_E;
    wire MCycleBusy_E;
    wire MCycleStart_E;
    reg MCycleIssued_E = 0;
    wire [31:0] MCycleResult_E;

    // pipeline registers for stage boundary
    reg [31:0] Instr_D = 0;
    reg [31:0] PC_D = 0;
    reg [31:0] PC_E = 0;
    reg [31:0] RD1_E = 0;
    reg [31:0] RD2_E = 0;
    reg [31:0] ExtImm_E = 0;
    wire [4:0] rd_D;
    reg [4:0] rd_E = 0;
    reg [4:0] rd_M = 0;
    reg [1:0] ALUSrcA_E = 0;
    reg [1:0] ALUSrcB_E = 0;
    reg RegWrite_E = 0;
    reg RegWrite_M = 0;
    reg RegWrite_W = 0;
    reg MemWrite_E = 0;
    reg MemtoReg_E = 0;
    reg MemtoReg_M = 0;
    reg MemtoReg_W = 0;
    reg [31:0] ALUResult_W = 0;
    reg [31:0] ReadData_W = 0;

    // split instruction for decoding
    assign Opcode_D = Instr_D[6:0];
    assign Funct3_D = Instr_D[14:12];
    assign Funct7_D = Instr_D[31:25];
    assign rs1_D = Instr_D[19:15];
    assign rs2_D = Instr_D[24:20];
    assign rd_D = Instr_D[11:7];
    assign InstrImm_D = Instr_D[31:7];
    assign WE_W = RegWrite_W && !RESET;
    assign WD_W = Result_W;
    assign WE_PC_F = !Stall_E && (!Stall_F || Redirect_E);

    // W->D forwarding (slide 35): keep same-edge RF writes and D/E capture.
    assign RD1Bypass_D = Forward1_D ? Result_W : RD1_D;
    assign RD2Bypass_D = Forward2_D ? Result_W : RD2_D;

    // Forward before the ALU source muxes so branches, stores, JALR and
    // multiply/divide use the same corrected register operands.
    always @(*) begin
        case (ForwardA_E)
            2'b10: ForwardRD1_E = ALUResult_M;
            2'b01: ForwardRD1_E = Result_W;
            default: ForwardRD1_E = RD1_E;
        endcase
        case (ForwardB_E)
            2'b10: ForwardRD2_E = ALUResult_M;
            2'b01: ForwardRD2_E = Result_W;
            default: ForwardRD2_E = RD2_E;
        endcase
    end

    // W->M store-data forwarding (slide 25), before byte-lane alignment.
    assign StoreData_M = Forward_M ? Result_W : WriteData_M;

    HazardUnit HazardUnit1 (
        .rs1_D(rs1_D), .rs2_D(rs2_D),
        .rs1_E(rs1_E), .rs2_E(rs2_E), .rd_E(rd_E),
        .rs2_M(rs2_M), .rd_M(rd_M), .rd_W(rd_W),
        .MemtoReg_E(MemtoReg_E), .Redirect_E(Redirect_E),
        .RegWrite_M(RegWrite_M), .MemWrite_M(MemWrite_M),
        .RegWrite_W(RegWrite_W), .MemtoReg_W(MemtoReg_W),
        .Stall_F(Stall_F), .Stall_D(Stall_D), .Flush_D(Flush_D),
        .Forward1_D(Forward1_D), .Forward2_D(Forward2_D),
        .Flush_E(Flush_E), .ForwardA_E(ForwardA_E),
        .ForwardB_E(ForwardB_E), .Forward_M(Forward_M)
    );

    // map ports to pipeline stages
    assign Instr_F = Instr;
    assign PC = PC_F;
    assign ALUResult = ALUResult_M;
    assign MemRead = MemtoReg_M && !RESET;
    assign Result_W = MemtoReg_W ? ReadData_W : ALUResult_W;

    // Memory returns the containing little-endian word. Select the addressed
    // byte/halfword before extending it for writeback. Halfword and word
    // accesses must be naturally aligned; cross-word accesses are not split.
    assign ShiftedReadData_M = ReadData_in >> {ALUResult_M[1:0], 3'b000};
    always @(*) begin
        case (SizeSel_M)
            3'b000: ReadData_M = {{24{ShiftedReadData_M[7]}}, ShiftedReadData_M[7:0]};   // lb
            3'b001: ReadData_M = {{16{ShiftedReadData_M[15]}}, ShiftedReadData_M[15:0]}; // lh
            3'b010: ReadData_M = ReadData_in;                                         // lw
            3'b100: ReadData_M = {24'b0, ShiftedReadData_M[7:0]};                      // lbu
            3'b101: ReadData_M = {16'b0, ShiftedReadData_M[15:0]};                     // lhu
            default: ReadData_M = 32'b0;
        endcase
    end

    // Shift the low byte/halfword of rs2 into the enabled memory lanes.
    always @(*) begin
        MemWrite_out = 4'b0000;
        WriteData_out = 32'b0;
        if (MemWrite_M && !RESET) begin
            case (SizeSel_M)
                3'b000: begin // sb
                    MemWrite_out = 4'b0001 << ALUResult_M[1:0];
                    WriteData_out = {24'b0, StoreData_M[7:0]} << {ALUResult_M[1:0], 3'b000};
                end
                3'b001: begin // sh
                    MemWrite_out = 4'b0011 << ALUResult_M[1:0];
                    WriteData_out = {16'b0, StoreData_M[15:0]} << {ALUResult_M[1:0], 3'b000};
                end
                3'b010: begin // sw
                    MemWrite_out = 4'b1111;
                    WriteData_out = StoreData_M;
                end
                default: begin
                    MemWrite_out = 4'b0000;
                    WriteData_out = 32'b0;
                end
            endcase
        end
    end

    always @(*) begin
        case (ALUSrcA_E)
            2'b01: Src_A_E = 32'b0;
            2'b11: Src_A_E = PC_E;
            default: Src_A_E = ForwardRD1_E;
        endcase
        case (ALUSrcB_E)
            2'b00: Src_B_E = ForwardRD2_E;
            2'b01: Src_B_E = 32'd4;
            default: Src_B_E = ExtImm_E;
        endcase
    end

    assign BranchImm_F = {{19{Instr_F[31]}}, Instr_F[31], Instr_F[7],
                          Instr_F[30:25], Instr_F[11:8], 1'b0};
    assign PredictTaken_F = BPEnable && (Instr_F[6:0] == 7'b1100011) && BHTTaken_F;
    assign BranchTaken_E = (PCSrc_E == 2'b01);
    // Resolve using the saved prediction even if BPEnable changes in flight.
    // JAL/JALR remain resolved in E. Only incorrect branch predictions flush.
    assign Redirect_E = !RESET && !Stall_E && (PCS_E[1] ||
                        ((PCS_E == 2'b01) && (PredictTaken_E != BranchTaken_E)));

    always @(*) begin
        if (Redirect_E) begin
            case (PCSrc_E)
                2'b01: PC_IN_F = PC_E + ExtImm_E;
                2'b10: PC_IN_F = (ForwardRD1_E + ExtImm_E) & 32'hffff_fffe;
                default: PC_IN_F = PC_E + 32'd4; // Predicted taken, actually not taken.
            endcase
        end
        else
            PC_IN_F = PredictTaken_F ? PC_F + BranchImm_F : PC_F + 32'd4;
    end

    BranchPredictor BranchPredictor1(
        .CLK(CLK), .RESET(RESET), .PC_F(PC_F), .PredictTaken_F(BHTTaken_F),
        .Update_E(BPEnable && (PCS_E == 2'b01) && !Stall_E && !RESET),
        .PC_E(PC_E), .Taken_E(BranchTaken_E)
    );

    // Instantiate RegFile
    RegFile RegFile1(
                    CLK,
                    WE_W,
                    rs1_D,
                    rs2_D,
                    rd_W,
                    WD_W,
                    RD1_D,
                    RD2_D
                );

    // Instantiate Extend Module
    Extend Extend1(
                    ImmSrc_D,
                    InstrImm_D,
                    ExtImm_D
                );

    // Instantiate Decoder
    Decoder Decoder1(
                    Opcode_D,
                    Funct3_D,
                    Funct7_D,
                    PCS_D,
                    RegWrite_D,
                    MemWrite_D,
                    MemtoReg_D,
                    ALUSrcA_D,
                    ALUSrcB_D,
                    ImmSrc_D,
                    ALUControl_D,
                    IsMCycle_D,
                    MCycleOp_D,
                    MCycleRemHigh_D
                );

    // Instantiate PC_Logic
    PC_Logic PC_Logic1(
                    PCS_E,
                    Funct3_E,
                    ALUFlags_E,
                    PCSrc_E
                );

    // Instantiate ALU
    ALU ALU1(
                    Src_A_E,
                    Src_B_E,
                    ALUControl_E,
                    ALUResult_E,
                    ALUFlags_E
                );

    // Instantiate ProgramCounter
    ProgramCounter #(.PC_INIT(PC_INIT)) ProgramCounter1(
                    CLK,
                    RESET,
                    WE_PC_F,
                    PC_IN_F,
                    PC_F
                );

    // Instantiate MCycle
    MCycle #(.width(32)) MCycle1(
                    CLK,
                    RESET,
                    MCycleStart_E,
                    MCycleOp_E,
                    ForwardRD1_E,
                    ForwardRD2_E,
                    MCycleResult1_E,
                    MCycleResult2_E,
                    MCycleBusy_E
                );

    assign MCycleStart_E = IsMCycle_E && !MCycleIssued_E && !RESET;
    assign Stall_E = IsMCycle_E && (!MCycleIssued_E || MCycleBusy_E);
    assign MCycleResult_E = MCycleRemHigh_E
                         ? MCycleResult2_E : MCycleResult1_E;
    assign ExecResult_E = IsMCycle_E ? MCycleResult_E : ALUResult_E;

    always @(posedge CLK) begin
        if (RESET)
            MCycleIssued_E <= 1'b0;
        else if (!Stall_E)
            MCycleIssued_E <= 1'b0;
        else if (MCycleStart_E)
            MCycleIssued_E <= 1'b1;
    end

    // handle pipeline boundaries
    
    // F to D
    always @(posedge CLK) begin
        if (RESET || (Flush_D && !Stall_E)) begin
            PC_D    <= 0;
            Instr_D <= 32'h00000013; // canonical ADDI x0,x0,0 NOP
            PredictTaken_D <= 0;
        end
        else if (!Stall_E && !Stall_D) begin
            PC_D    <= PC_F;
            Instr_D <= Instr_F;
            PredictTaken_D <= PredictTaken_F;
        end
    end

    // D to E
    always @(posedge CLK) begin
        if (RESET || (Flush_E && !Stall_E)) begin
            PC_E            <= 0;
            PredictTaken_E  <= 0;
            RD1_E           <= 0;
            RD2_E           <= 0;
            rs1_E           <= 0;
            rs2_E           <= 0;
            ExtImm_E        <= 0;
            rd_E            <= 0;
            Funct3_E        <= 0;
            PCS_E           <= 0;
            ALUSrcA_E       <= 0;
            ALUSrcB_E       <= 0;
            ALUControl_E    <= 0;
            RegWrite_E      <= 0;
            MemWrite_E      <= 0;
            MemtoReg_E      <= 0;
            IsMCycle_E      <= 0;
            MCycleOp_E      <= 0;
            MCycleRemHigh_E <= 0;
        end
        else if (!Stall_E) begin
            PC_E            <= PC_D;
            PredictTaken_E  <= PredictTaken_D;
            RD1_E           <= RD1Bypass_D;
            RD2_E           <= RD2Bypass_D;
            rs1_E           <= rs1_D;
            rs2_E           <= rs2_D;
            ExtImm_E        <= ExtImm_D;
            rd_E            <= rd_D;
            Funct3_E        <= Funct3_D;
            PCS_E           <= PCS_D;
            ALUSrcA_E       <= ALUSrcA_D;
            ALUSrcB_E       <= ALUSrcB_D;
            ALUControl_E    <= ALUControl_D;
            RegWrite_E      <= RegWrite_D;
            MemWrite_E      <= MemWrite_D;
            MemtoReg_E      <= MemtoReg_D;
            IsMCycle_E      <= IsMCycle_D;
            MCycleOp_E      <= MCycleOp_D;
            MCycleRemHigh_E <= MCycleRemHigh_D;
        end
        else begin
            // F/D/E are held for MCycle, but older M/W stages drain. Retain
            // corrected operands before a forwarding producer leaves W.
            RD1_E <= ForwardRD1_E;
            RD2_E <= ForwardRD2_E;
        end
    end

    // E to M
    always @(posedge CLK) begin
        // Bubble M while E waits; older instructions can drain through W.
        if (RESET || Stall_E) begin
            ALUResult_M <= 0;
            SizeSel_M   <= 0;
            WriteData_M <= 0;
            rs2_M       <= 0;
            rd_M        <= 0;
            RegWrite_M  <= 0;
            MemWrite_M  <= 0;
            MemtoReg_M  <= 0;
        end
        else begin
            ALUResult_M <= ExecResult_E;
            SizeSel_M   <= Funct3_E;
            WriteData_M <= ForwardRD2_E;
            rs2_M       <= rs2_E;
            rd_M        <= rd_E;
            RegWrite_M  <= RegWrite_E;
            MemWrite_M  <= MemWrite_E;
            MemtoReg_M  <= MemtoReg_E;
        end
    end

    // M to W
    always @(posedge CLK) begin
        if (RESET) begin
            ALUResult_W <= 0;
            ReadData_W  <= 0;
            rd_W        <= 0;
            RegWrite_W  <= 0;
            MemtoReg_W  <= 0;
        end
        else begin
            ALUResult_W <= ALUResult_M;
            ReadData_W  <= ReadData_M;
            rd_W        <= rd_M;
            RegWrite_W  <= RegWrite_M;
            MemtoReg_W  <= MemtoReg_M;
        end
    end
endmodule
