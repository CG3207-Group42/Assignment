`timescale 1ns / 1ps
/*
----------------------------------------------------------------------------------
-- Company: NUS	
-- Engineer: (c) Rajesh Panicker  
-- 
-- Create Date: 09/22/2020 06:49:10 PM
-- Module Name: Decoder
-- Project Name: CG3207 Project
-- Target Devices: Nexys 4 / Basys 3
-- Tool Versions: Vivado 2019.2
-- Description: RISC-V Processor Decoder Module
-- 
-- Dependencies: NIL
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: Interface and implementation can be modified.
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

    module Decoder(
    input [6:0] Opcode ,
    input [2:0] Funct3 ,
    input [6:0] Funct7 ,
    output [1:0] PCS,		// 00 for non-control, 01 for conditional branch, 10 for jal, 11 for jalr
    output RegWrite,		// Asserted by instructions which write to the register file, including jal and jalr
    output MemWrite,		// Asserted only by store (sw)
    output MemtoReg,		// Asserted only by load (lw)
    output [1:0] ALUSrcA, 	// Selects rs1, zero (lui), or PC (auipc and jumps)
    output [1:0] ALUSrcB,		// Asserted by all instructions which use an immediate (load, store, lui, auipc, DPImm). Needs to be expanded to a 2-bit signal to support link functionality for jal, jalr. Change wire width in RV.v as well
    output reg [2:0] ImmSrc, 	// 000 for U, 010 for UJ, 011 for I, 110 for S, 111 for SB.
    output reg [3:0] ALUControl,// 0000 for add, 0001 for sub, 1110 for and, 1100 for or, 0010 for sll, 1010 for srl, 1011 for sra, 0001 for branch, 0000 for all others.
    					// Note that the most significant 3 bits are Funct3 for all DP instrns. LSB is the same as Funct[5] for DPReg type and DPImm_shifts. For other DPImms, Funct[5] is 0.
    					// It is the same as sub for branches, and add for all others not mentioned in the line above.
    output reg IsMCycle,
    output reg [1:0] MCycleOp,
    output reg MCycleRemHigh
    ); 
// Change wire to reg if assigned inside a procedural (always) block. However, where it is easy enough, use assign instead of always.
// A 2-1 multiplexing can be done easily using an assign with a ternary operator
// For multiplexing with number of inputs > 2, a case construct within an always block is a natural fit. DO NOT to use nested ternary assignment operator as it hampers the readability of your code.
    
	// params for opcode
	localparam DP = 7'b0110011;
	localparam DPIMM = 7'b0010011;
	localparam LUI = 7'b0110111;
	localparam AUIPC = 7'b0010111;
	localparam LOAD = 7'b0000011;
	localparam STORE = 7'b0100011;
	localparam BRANCH = 7'b1100011;
	localparam JAL = 7'b1101111;
	localparam JALR = 7'b1100111;
	
	// params for ImmSrc
	localparam U = 3'b000;
	localparam J = 3'b010;
	localparam I = 3'b011;
	localparam S = 3'b110;
	localparam B = 3'b111;
	
	reg writeToReg = 1'b0; // controls RegWrite
	reg store = 1'b0; // controls MemWrite
	reg load = 1'b0; // controls MemToReg
	reg [1:0] jump = 2'b0; // controls PCS
	reg [1:0] srcA = 2'b00; // controls ALUSrcA
	reg [1:0] srcB = 2'b11; // controls ALUSrcB
	
	assign RegWrite = writeToReg;
	assign MemWrite = store;
	assign MemtoReg = load;
	assign PCS = jump;
	assign ALUSrcA = srcA;
	assign ALUSrcB = srcB;
	
	always @ (*) begin
	    // set default values
	    ImmSrc <= 3'bXXX;
	    ALUControl <= 4'b0;
	    jump <= 2'b0;
	    srcA <= 2'b00;
	    srcB <= 2'b11;
	    writeToReg <= 1'b0;
	    store <= 1'b0;
	    load <= 1'b0;
	    
	    IsMCycle <= 1'b0;
	    MCycleOp <= 2'b00;
	    MCycleRemHigh <= 1'b0;
	    
	    case (Opcode)
            DP: begin
                if (Funct7[0]) begin // M extension
                    IsMCycle <= 1'b1;
                    writeToReg <= 1'b1;
                    
	                case (Funct3)
	                3'b000: // mul
                        MCycleOp <= 2'b00;
                        
	                3'b001: begin // mulh
                        MCycleOp <= 2'b00;
                        MCycleRemHigh <= 1'b1;
	                end
	                
	                3'b011: begin // mulhu
                        MCycleOp <= 2'b01;
                        MCycleRemHigh <= 1'b1;
	                end
	                
	                3'b100: // div
                        MCycleOp <= 2'b10;
                        
	                3'b101: // divu
                        MCycleOp <= 2'b11;
                        
                    3'b110: begin // rem
                        MCycleOp <= 2'b10;
                        MCycleRemHigh <= 1'b1;
                    end
                    
                    3'b111: begin // remu
                        MCycleOp <= 2'b11;
                        MCycleRemHigh <= 1'b1;
                    end
	                endcase
	                
	            end else begin // non-M instructions
	                writeToReg <= 1'b1;
                    ALUControl[3:1] <= Funct3; // 3 MSB of Funct3 = ALUC for DP
                    ALUControl[0] <= Funct7[5]; // LSB is Funct7[5] for DP
	                srcB <= 2'b00;
	            end
	        end
	           
	        DPIMM: begin
	            writeToReg <= 1'b1;
	            ALUControl[3:1] <= Funct3;
	            ALUControl[0] <= (Funct3 == 3'b101) ? Funct7[5] : 0;
	            ImmSrc <= I;
            end
	       
	        LUI: begin
	            writeToReg <= 1'b1;
	            srcA <= 2'b01;
	            ImmSrc <= U;
            end
	           
	        AUIPC: begin
	            writeToReg <= 1'b1;
	            srcA <= 2'b11;
	            ImmSrc <= U;
	        end
	           
	        LOAD: begin
	            writeToReg <= 1'b1;
	            load <= 1'b1;
	            ImmSrc <= I;
	        end
	           
	        STORE: begin
	            writeToReg <= 1'b0;
	            load <= 1'b0;
	            store <= 1'b1;
	            ImmSrc <= S;
	        end
	           
	        BRANCH: begin
	            jump <= 2'b01;
	            writeToReg <= 1'b0;
	            load <= 1'b0;
	            srcB <= 2'b00;
	            ImmSrc <= B;
	            ALUControl <= 4'b0001;
	        end
	           
	        JAL: begin
	            writeToReg <= 1'b1;
	            jump <= 2'b10;
	            srcA <= 2'b11;
	            srcB <= 2'b01;
	            ImmSrc <= J;
	        end
	           
	        JALR: begin
	            writeToReg <= 1'b1;
	            jump <= 2'b11;
	            srcA <= 2'b11;
	            srcB <= 2'b01;
	            ImmSrc <= I;
	        end
	    endcase
	end
	    
endmodule



