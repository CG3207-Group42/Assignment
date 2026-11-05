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
    input [31:0] Instr,            // F: instruction at PC
    input [31:0] ReadData_in,      // M: word containing the addressed byte
    output MemRead,               // M: memory read enable
    output [3:0] MemWrite_out,     // M: one write enable per byte lane
    output [31:0] PC,              // F: instruction address
    output [31:0] ALUResult,       // M: data address
    output [31:0] WriteData_out    // M: store data aligned to the byte lanes
);
    // Memory interface: combinational reads and rising-edge byte-enabled writes.
    // F: fetch. Keep the external interface compatible with Wrapper.
    wire [31:0] InstrF, PCF, PCPlus4F;
    reg [31:0] PC_IN_F;
    wire WE_PC_F, StallF;

    // D: decode and register reads.
    reg [31:0] InstrD, PCD;
    wire [6:0] OpcodeD, Funct7D;
    wire [2:0] Funct3D, ImmSrcD;
    wire [24:0] InstrImmD;
    wire [4:0] rs1D, rs2D, rdD;
    wire [31:0] RD1D, RD2D, ExtImmD, RD1BypassD, RD2BypassD;
    wire [1:0] PCSD, ALUSrcAD, ALUSrcBD, MCycleOpD;
    wire [3:0] ALUControlD;
    wire RegWriteD, MemWriteD, MemtoRegD, IsMCycleD, MCycleRemHighD;
    wire UsesRs1D, UsesRs2D, LoadStallD, StallD, FlushD;

    // E: execute, branch resolution and multicycle operations.
    reg [31:0] PCE, RD1E, RD2E, ExtImmE;
    reg [4:0] rs1E, rs2E, rdE;
    reg [2:0] Funct3E;
    reg [1:0] PCSE, ALUSrcAE, ALUSrcBE, MCycleOpE;
    reg [3:0] ALUControlE;
    reg RegWriteE, MemWriteE, MemtoRegE, IsMCycleE, MCycleRemHighE;
    reg [31:0] Forward1E, Forward2E, Src_A_E, Src_B_E;
    wire [31:0] ALUResultE, WriteDataE, ResultE, PC_OffsetE;
    wire [2:0] ALUFlagsE;
    wire [1:0] PCSrcE;
    wire RedirectE, StallE, FlushE;
    wire [31:0] MCycleResult1E, MCycleResult2E, MCycleResultE;
    wire MCycleBusyE, MCycleStartE;
    reg MCycleIssuedE;

    // M: memory access and byte/halfword selection.
    reg [31:0] ALUResultM, WriteDataM;
    reg [4:0] rdM;
    reg [2:0] SizeSelM;
    reg RegWriteM, MemWriteM, MemtoRegM;
    wire [31:0] ReadData_inM, ReadDataShiftedM, WriteData_outM;
    reg [31:0] ReadDataM;
    reg [3:0] WriteMaskM;
    wire [3:0] MemWrite_outM;
    wire MemReadM;

    // W: register writeback.
    reg [31:0] ALUResultW, ReadDataW;
    reg [4:0] rdW;
    reg RegWriteW, MemtoRegW;
    wire [31:0] ResultW;
    wire WE_W;

    assign InstrF = Instr;
    assign PC = PCF;
    assign PCPlus4F = PCF + 32'd4;
    assign WE_PC_F = !StallF || RedirectE;

    assign OpcodeD = InstrD[6:0];
    assign Funct3D = InstrD[14:12];
    assign Funct7D = InstrD[31:25];
    assign rs1D = InstrD[19:15];
    assign rs2D = InstrD[24:20];
    assign rdD = InstrD[11:7];
    assign InstrImmD = InstrD[31:7];

    // Bypass W to D when a read and a write share the same clock edge.
    assign RD1BypassD = (RegWriteW && rdW != 0 && rdW == rs1D) ? ResultW : RD1D;
    assign RD2BypassD = (RegWriteW && rdW != 0 && rdW == rs2D) ? ResultW : RD2D;
    assign UsesRs1D = (OpcodeD == 7'b0110011) || (OpcodeD == 7'b0010011) ||
                      (OpcodeD == 7'b0000011) || (OpcodeD == 7'b0100011) ||
                      (OpcodeD == 7'b1100011) || (OpcodeD == 7'b1100111);
    assign UsesRs2D = (OpcodeD == 7'b0110011) || (OpcodeD == 7'b0100011) ||
                      (OpcodeD == 7'b1100011);
    assign LoadStallD = MemtoRegE && rdE != 0 &&
                       ((UsesRs1D && rs1D == rdE) || (UsesRs2D && rs2D == rdE));
    assign StallE = IsMCycleE && (!MCycleIssuedE || MCycleBusyE);
    assign StallD = LoadStallD || StallE;
    assign StallF = StallD;
    assign RedirectE = (PCSrcE != 2'b00) && !StallE;
    assign FlushD = RedirectE;
    assign FlushE = LoadStallD || RedirectE;

    // Forward the newest available result before selecting ALU operands.
    // Forward2E is also the store data and the second MCycle operand.
    always @(*) begin
        Forward1E = RD1E;
        Forward2E = RD2E;
        if (RegWriteW && rdW != 0) begin
            if (rdW == rs1E) Forward1E = ResultW;
            if (rdW == rs2E) Forward2E = ResultW;
        end
        if (RegWriteM && !MemtoRegM && rdM != 0) begin
            if (rdM == rs1E) Forward1E = ALUResultM;
            if (rdM == rs2E) Forward2E = ALUResultM;
        end
        case (ALUSrcAE)
            2'b01: Src_A_E = 32'b0;
            2'b11: Src_A_E = PCE;
            default: Src_A_E = Forward1E;
        endcase
        case (ALUSrcBE)
            2'b00: Src_B_E = Forward2E;
            2'b01: Src_B_E = 32'd4;
            default: Src_B_E = ExtImmE;
        endcase
    end

    assign WriteDataE = Forward2E;
    assign PC_OffsetE = PCE + ExtImmE;
    assign MCycleStartE = IsMCycleE && !MCycleIssuedE && !RESET;
    assign MCycleResultE = MCycleRemHighE ? MCycleResult2E : MCycleResult1E;
    assign ResultE = IsMCycleE ? MCycleResultE : ALUResultE;
    always @(*) begin
        case (PCSrcE)
            2'b01: PC_IN_F = PC_OffsetE;
            2'b10: PC_IN_F = (Forward1E + ExtImmE) & 32'hffff_fffe;
            default: PC_IN_F = PCPlus4F;
        endcase
    end

    // M uses little-endian byte lanes; halfword/word accesses must be aligned.
    assign ALUResult = ALUResultM;
    assign ReadData_inM = ReadData_in;
    assign ReadDataShiftedM = ReadData_inM >> {ALUResultM[1:0], 3'b000};
    assign WriteData_outM = WriteDataM << {ALUResultM[1:0], 3'b000};
    assign WriteData_out = WriteData_outM;
    assign MemReadM = MemtoRegM && !RESET;
    assign MemRead = MemReadM;
    assign MemWrite_outM = WriteMaskM & {4{MemWriteM && !RESET}};
    assign MemWrite_out = MemWrite_outM;
    always @(*) begin
        case (SizeSelM)
            3'b000: ReadDataM = {{24{ReadDataShiftedM[7]}}, ReadDataShiftedM[7:0]};   // lb
            3'b001: ReadDataM = {{16{ReadDataShiftedM[15]}}, ReadDataShiftedM[15:0]}; // lh
            3'b100: ReadDataM = {24'b0, ReadDataShiftedM[7:0]};                     // lbu
            3'b101: ReadDataM = {16'b0, ReadDataShiftedM[15:0]};                    // lhu
            default: ReadDataM = ReadData_inM;                                    // lw
        endcase
        case (SizeSelM)
            3'b000: WriteMaskM = 4'b0001 << ALUResultM[1:0]; // sb
            3'b001: WriteMaskM = 4'b0011 << ALUResultM[1:0]; // sh
            default: WriteMaskM = 4'b1111;                 // sw
        endcase
    end

    assign ResultW = MemtoRegW ? ReadDataW : ALUResultW;
    assign WE_W = RegWriteW && !RESET;

    // F/D: hold on a dependency; discard both younger instructions on a redirect.
    always @(posedge CLK) begin
        if (RESET || FlushD) begin
            InstrD <= 32'h00000013; // nop
            PCD <= 32'b0;
        end else if (!StallD) begin
            InstrD <= InstrF;
            PCD <= PCF;
        end
    end

    // D/E: a load-use hazard inserts one bubble. MCycle holds E until done.
    always @(posedge CLK) begin
        if (RESET || FlushE) begin
            {RegWriteE, MemWriteE, MemtoRegE, IsMCycleE, MCycleRemHighE} <= 5'b0;
            {PCSE, ALUSrcAE, ALUSrcBE, MCycleOpE, ALUControlE, Funct3E} <= 15'b0;
            {rs1E, rs2E, rdE} <= 15'b0;
            {PCE, RD1E, RD2E, ExtImmE} <= 128'b0;
            MCycleIssuedE <= 1'b0;
        end else if (!StallE) begin
            {RegWriteE, MemWriteE, MemtoRegE} <= {RegWriteD, MemWriteD, MemtoRegD};
            {IsMCycleE, MCycleRemHighE, MCycleOpE} <= {IsMCycleD, MCycleRemHighD, MCycleOpD};
            {PCSE, ALUSrcAE, ALUSrcBE, ALUControlE, Funct3E} <=
                {PCSD, ALUSrcAD, ALUSrcBD, ALUControlD, Funct3D};
            {rs1E, rs2E, rdE} <= {rs1D, rs2D, rdD};
            {PCE, RD1E, RD2E, ExtImmE} <= {PCD, RD1BypassD, RD2BypassD, ExtImmD};
            MCycleIssuedE <= 1'b0;
        end else begin
            // Preserve forwarded operands while older M/W instructions drain.
            RD1E <= Forward1E;
            RD2E <= Forward2E;
            if (MCycleStartE) MCycleIssuedE <= 1'b1;
        end
    end

    // E/M: drain older instructions once while a multicycle instruction waits in E.
    always @(posedge CLK) begin
        if (RESET || StallE) begin
            {RegWriteM, MemWriteM, MemtoRegM} <= 3'b0;
            {ALUResultM, WriteDataM, rdM, SizeSelM} <= 72'b0;
        end else begin
            {RegWriteM, MemWriteM, MemtoRegM} <= {RegWriteE, MemWriteE, MemtoRegE};
            {ALUResultM, WriteDataM, rdM, SizeSelM} <= {ResultE, WriteDataE, rdE, Funct3E};
        end
    end

    // M/W: only W writes the register file.
    always @(posedge CLK) begin
        if (RESET) begin
            {RegWriteW, MemtoRegW} <= 2'b0;
            {ALUResultW, ReadDataW, rdW} <= 69'b0;
        end else begin
            {RegWriteW, MemtoRegW} <= {RegWriteM, MemtoRegM};
            {ALUResultW, ReadDataW, rdW} <= {ALUResultM, ReadDataM, rdM};
        end
    end

    RegFile RegFile1(
                    CLK,
                    WE_W,
                    rs1D,
                    rs2D,
                    rdW,
                    ResultW,
                    RD1D,
                    RD2D
                );

    Extend Extend1(
                    ImmSrcD,
                    InstrImmD,
                    ExtImmD
                );

    Decoder Decoder1(
                    OpcodeD,
                    Funct3D,
                    Funct7D,
                    PCSD,
                    RegWriteD,
                    MemWriteD,
                    MemtoRegD,
                    ALUSrcAD,
                    ALUSrcBD,
                    ImmSrcD,
                    ALUControlD,
                    IsMCycleD,
                    MCycleOpD,
                    MCycleRemHighD
                );

    PC_Logic PC_Logic1(
                    PCSE,
                    Funct3E,
                    ALUFlagsE,
                    PCSrcE
                );

    ALU ALU1(
                    Src_A_E,
                    Src_B_E,
                    ALUControlE,
                    ALUResultE,
                    ALUFlagsE
                );

    ProgramCounter #(.PC_INIT(PC_INIT)) ProgramCounter1(
                    CLK,
                    RESET,
                    WE_PC_F,
                    PC_IN_F,
                    PCF
                );

    MCycle #(.width(32)) MCycle1(
                    CLK,
                    RESET,
                    MCycleStartE,
                    MCycleOpE,
                    Forward1E,
                    Forward2E,
                    MCycleResult1E,
                    MCycleResult2E,
                    MCycleBusyE
                );
endmodule
