/* Five-stage implementation of the RISC-V CPU * 
* Supported instructions: 
* R-format: add, sub, and, or, slt, sll, srl, sra
* I-format: addi, lw, slli, srli, srai
* S-format: sw 
* B-format: beq, bne 
* UJ-format: jal
* 
* The CPU contains the datapath and instantiates the control unit. */

`timescale 1ns/1ps
`include "constants.h"    // Header file with opcodes

/******************************************************************************
*  Five stage RISCV implementation with Forwarding and Hazard Detection Units
*******************************************************************************/
module CPU #(parameter N = 32) (
      input wire clock, 
      input wire reset);

// ------------------------------------------------------------
// Instruction Fetch (IF) Stage 
// ------------------------------------------------------------

// IF/ID

reg  [31:0] PC;
wire [31:0] PC_new;
wire [31:0] PCPlus4;

reg [31:0] IFID_PC;
reg [31:0] IFID_instr;
wire [31:0] instr;

//  Program Counter
//

 // Code goes here 



 // MUX for selection of next PC
 // 
  // Code goes here 


 // Adder for PC+4
 //
// Code goes here 

  // Instruction Memory
  //
  // Assumption:
  // Memory is word-addressed internally, so we use PC[11:2]
  // to select one of 1024 32-bit words.
  // 
    Memory cpu_IMem (
        // Code goes here 
    );

  
  // IFID pipeline register
  // 
 always @(posedge clock or negedge reset)
  begin 
    if ((reset == 1'b0) || (bubble_ifid == 1'b1))
      begin  
         IFID_PC <= 32'b0; 
         IFID_instr <= 32'b0;
      end 
    else if (write_ifid == 1'b1)
      begin
         IFID_PC <= PC;
         IFID_instr <= instr;
      end
  end

  

/***************************************************************
* Instruction Decode (ID) Stage - Includes the Hazard Detection Unit
***************************************************************/
// ID/EX
reg [31:0] IDEX_PC;
reg [31:0] IDEX_rdA;
reg [31:0] IDEX_rdB;
reg [31:0] IDEX_immediate;
reg [4:0]  IDEX_rs1;
reg [4:0]  IDEX_rs2;
reg [4:0]  IDEX_rd;
reg        IDEX_BranchEQ;
reg        IDEX_BranchNEQ;
reg        IDEX_Jump;
reg [3:0]  IDEX_ALUControl;
reg        IDEX_ALUSrc;
reg        IDEX_MemRead;
reg        IDEX_MemWrite;
reg        IDEX_MemToReg;
reg        IDEX_RegWrite;

// Wires

wire [31:0] rdA;
wire [31:0] rdB;
wire [31:0] immediate;

wire RegWrite;
wire MemRead;
wire MemWrite;
wire MemToReg;
wire BranchEQ;
wire BranchNEQ;
wire Jump;
wire ALUSrc;
wire [3:0] ALUControl;

wire bubble_ifid; // create a NOP in respective stages
wire bubble_idex; 
wire bubble_exmem;
wire bubble_memwb;   
wire write_ifid;
wire write_pc;


// Instruction fields
// 
  wire [6:0] opcode = IFID_instr[6:0];
  wire [4:0] rd = IFID_instr[11:7];
  wire [2:0] funct3 = IFID_instr[14:12];
  wire [4:0] rs1 = IFID_instr[19:15];
  wire [4:0] rs2 = IFID_instr[24:20];
  wire [6:0] funct7 = IFID_instr[31:25];


// Register File
//
// Read:
//   rdA = Register[rs1]
//   rdB = Register[rs2]
//
// Write:
//   Register[rd] = wRegData, if RegWrite = 1
// 
  RegFile #(.N(N)) cpu_regs (
       // Code goes here 
    );


// Imemdiate Generator 
//
    ImmediateGenerator #(.N(N)) cpu_immed_gen (
    // Code goes here 
);


// Main Control Unit 
//
Control control_unit(
      // Code goes here 
);

// Hazard detection unit used to generate LW stalls
//
Control_Stall_Flush control_stall_flush  (
        // Code goes here 
  );
                  

// IDEX pipeline register
//
 always @(posedge clock or negedge reset)
  begin 
    if ((reset == 1'b0) || (bubble_idex == 1'b1))
      begin
         IDEX_rdA <= 32'b0;    
         IDEX_rdB <= 32'b0;
         IDEX_immediate <= 32'b0;
         IDEX_rs1 <= 5'b0;
         IDEX_rs2 <= 5'b0;
         IDEX_rd <= 5'b0;
         IDEX_ALUControl <= `ALU_NOP;
         IDEX_ALUSrc <= 1'b0;
         IDEX_BranchEQ <= 1'b0;
         IDEX_BranchNEQ <= 1'b0;
         IDEX_Jump <= 1'b0;
         IDEX_PC <= 32'b0;
         IDEX_MemRead <= 1'b0;
         IDEX_MemWrite <= 1'b0;
         IDEX_MemToReg <= 1'b0;                  
         IDEX_RegWrite <= 1'b0;
    end 
    else 
      begin
        // Code goes here 
    end
  end


/***************************************************************
* Execution (EX) Stage - Includes the Bypass/Forwarding Unit
***************************************************************/

// EX/MEM
reg [31:0] EXMEM_PC;
reg [31:0] EXMEM_ALUOut;
reg        EXMEM_Zero;
reg [31:0] EXMEM_MemWriteData;
reg [4:0]  EXMEM_rd;
reg        EXMEM_BranchEQ;
reg        EXMEM_BranchNEQ;
reg        EXMEM_Jump;
reg        EXMEM_MemRead;
reg        EXMEM_MemWrite;
reg        EXMEM_MemToReg;
reg        EXMEM_RegWrite;
reg [31:0] EXMEM_BranchALUOut;
wire       PCSrc;

wire [1:0]  bypassA;
wire [1:0]  bypassB;
wire [31:0] ALUInA;
wire [31:0] ALUInB;
wire [31:0] bypassOutB;
wire [31:0] ALUOut;
wire Zero;
wire [31:0] BranchALUOut; 


// MUXES at ALU inputs
//             
// Code goes here 


// ALU
//
ALU #(.N(N)) cpu_alu (
    .out         (ALUOut),
    .zero        (Zero),
    .inA         (ALUInA),
    .inB         (ALUInB),
    .ALUControl  (IDEX_ALUControl)
  );


// Compute new Branch/Jump Adress
//
// Code goes here 
  
// Forwarding/Bypass module
//
Control_Bypass_EX control_bypass (
   // Code goes here 
);


// EXMEM pipeline register
//
 always @(posedge clock or negedge reset)
  begin 
    if ((reset == 1'b0) || (bubble_exmem == 1'b1))     
      begin
       EXMEM_PC <= 32'b0;
       EXMEM_ALUOut <= 32'b0;    
       EXMEM_rd <= 5'b0;
       EXMEM_MemWriteData <= 32'b0;
       EXMEM_Zero <= 1'b0;
       EXMEM_BranchEQ <= 1'b0;
       EXMEM_BranchNEQ <= 1'b0;
       EXMEM_Jump <= 1'b0;
       EXMEM_MemRead <= 1'b0;
       EXMEM_MemWrite <= 1'b0;
       EXMEM_MemToReg <= 1'b0;                  
       EXMEM_RegWrite <= 1'b0;
       EXMEM_BranchALUOut <=32'b0;
      end 
    else 
      begin
       // Code goes here 
      end
  end
  
      
/***************************************************************
* Memory (MEM) Stage
***************************************************************/

// MEM/WB
reg [31:0] MEMWB_PC;
reg        MEMWB_Jump;
reg [31:0] MEMWB_DMemOut;
reg [31:0] MEMWB_ALUOut;
reg [4:0]  MEMWB_rd;
reg        MEMWB_MemToReg;
reg        MEMWB_RegWrite;

wire [31:0] DMemOut;
wire [31:0] MEMWB_wRegData;


// Check for taken branch
// Code goes here 

// Data Memory
//
// Assumption:
// Memory is word-addressed internally, so we use addr[11:2]
// to select one of 1024 32-bit words.
// 
  Memory cpu_DMem (
        // Code goes here 
    );


// MEMWB pipeline register
//
 always @(posedge clock or negedge reset)
  begin 
    if ((reset == 1'b0) || (bubble_memwb == 1'b1))         
      begin
       MEMWB_Jump <= 1'b0;
       MEMWB_PC <= 32'b0;
       MEMWB_DMemOut <= 32'b0;    
       MEMWB_ALUOut <= 32'b0;
       MEMWB_rd <= 5'b0;
       MEMWB_MemToReg <= 1'b0;                  
       MEMWB_RegWrite <= 1'b0;
      end 
    else 
      begin
      // Code goes here 
      end
  end


/***************************************************************
* Write Back(WB) Stage
***************************************************************/

 // MUX of WB stage
 //

// Code goes here 


endmodule
