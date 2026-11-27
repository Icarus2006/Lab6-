`timescale 1ns/1ps
`include "constants.h"

/********************* Control Module *****************/
module Control (
      output reg RegWrite,  
      output reg MemRead,
      output reg MemWrite,
      output reg MemToReg,
      output reg BranchEQ,
      output reg BranchNEQ,
      output reg Jump,
      output reg ALUSrc,
      output reg [3:0] ALUControl,  

      input [6:0] opcode, 
      input [2:0] funct3,    
      input [6:0] funct7
);

// Code goes here 

endmodule


/**************** Check for Bypass Detection in EX pipe stage  *********/
 module Control_Bypass_EX(output reg [1:0] bypassA,
                           output reg [1:0] bypassB,
                           input [4:0] idex_rs1,
                           input [4:0] idex_rs2,
                           input [4:0] exmem_rd,
                           input [4:0] memwb_rd,
                           input       exmem_regwrite,
                           input       memwb_regwrite
);

// Code goes here 

endmodule              
                       

/**************** Produce Stalls and Flushes in the pipeline  *********
* These include the following stalls/flushes:
*              (a) Stalls due to LW data hazards
*              (b) Flushes due to Conditional Branches that are Taken
*              (c) Flushes due to the unconditional JAL instruction 
***********************************************************************/
 module Control_Stall_Flush(
           output reg bubble_ifid, 
           output reg bubble_idex,
           output reg bubble_exmem,
           output reg bubble_memwb, 
           output reg write_ifid,
           output reg write_pc,
           input [4:0] ifid_rs1,
           input [4:0] ifid_rs2,
           input [4:0] idex_rd,
           input idex_memread, 
           input PCSrc,
           input Jump
);           

  // Code goes here 
      
endmodule             


        