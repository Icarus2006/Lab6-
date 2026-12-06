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
      output reg BranchLt,
      output reg Jump,
      output reg ALUSrc,
      output reg [3:0] ALUControl,
      
      input [6:0] opcode, 
      input [2:0] funct3,    
      input [6:0] funct7
);

// Code goes here 
always @(*) begin

    case (opcode)
`R_format: begin
        
            ALUSrc = 1'b0;
            MemRead = 1'b0;
            MemWrite = 1'b0;
            BranchEQ = 1'b0;
            BranchNEQ = 1'b0;
            BranchLt = 1'b0;
            MemToReg = 1'b0;
            Jump = 1'b0;
            if({funct7,funct3} == 10'b0000000_111)begin
                ALUControl = `ALU_AND;
                RegWrite = 1'b1;
            end
            else if({funct7,funct3} == 10'b0000000_110)begin
                ALUControl = `ALU_OR;
                RegWrite = 1'b1;
            end
            else if({funct7,funct3} == 10'b0000000_000)begin
                ALUControl = `ALU_ADD;
                RegWrite = 1'b1;
            end
            else if({funct7,funct3} == 10'b0100000_000)begin
                ALUControl = `ALU_SUB;
                RegWrite = 1'b1;
            end
            else if({funct7,funct3} == 10'b0000000_010)begin
                ALUControl = `ALU_SLT;
                RegWrite = 1'b1;
            end
            else if({funct7,funct3} == 10'b0000000_100)begin
                ALUControl = `ALU_XOR;
                RegWrite = 1'b1;
            end
            else if({funct7,funct3} == 10'b0000000_001) begin//sll
                ALUControl = `ALU_ShLeftLog;
                RegWrite = 1'b1;
            end
            else if({funct7,funct3} == 10'b0000000_101)begin//srl
                ALUControl = `ALU_ShRightLog;
                RegWrite = 1'b1;
            end
            else if({funct7,funct3} == 10'b0100000_101)begin //sra
                ALUControl = `ALU_ShRightAr;
                RegWrite = 1'b1;
            end
            else begin
                ALUControl = `ALU_NOP;
                RegWrite = 1'b0;
            end
        end
        `I_format_ALU: begin
            RegWrite = 1'b1;
            ALUSrc = 1'b1;
            MemRead = 1'b0;
            MemWrite = 1'b0;
            BranchEQ = 1'b0;
            BranchNEQ = 1'b0;
            BranchLt = 1'b0;
            MemToReg = 1'b0;
            Jump = 1'b0;

            if(funct3 == 3'b000)begin//addi
                ALUControl = `ALU_ADD;
            end
            else if({funct7,funct3} == 10'b0000000_001)begin//slli
                ALUControl = `ALU_ShLeftLog;
            end
            else if({funct7,funct3} == 10'b0000000_101)begin//srli
                ALUControl = `ALU_ShRightLog;
            end
            else if({funct7,funct3} == 10'b0100000_101)begin //srai
                ALUControl = `ALU_ShRightAr;
            end
            else begin
                ALUControl = `ALU_NOP;
                RegWrite = 1'b0;
            end
        end
        `I_format_Loads: begin
            RegWrite = 1'b1;
            ALUSrc = 1'b1;
            MemRead = 1'b1;
            MemWrite = 1'b0;
            MemToReg = 1'b1;
            BranchEQ = 1'b0;
            BranchNEQ = 1'b0;
            BranchLt = 1'b0;
            Jump = 1'b0;
            if(funct3 == 3'b010)begin
                ALUControl = `ALU_ADD;
            end
            else begin
                ALUControl = `ALU_NOP;
                RegWrite = 1'b0;
                MemRead = 1'b0;  
            end
        end
        `S_format: begin
            RegWrite = 1'b0;
            ALUSrc = 1'b1;
            MemRead = 1'b0;
            MemWrite = 1'b1;
            MemToReg = 1'b0;
            BranchEQ = 1'b0;
            BranchNEQ = 1'b0;
            BranchLt = 1'b0;
            Jump =1'b0;
            if(funct3 == 3'b010)begin
                ALUControl = `ALU_ADD;
            end
            else begin
                ALUControl = `ALU_NOP;
                MemWrite = 1'b0; 
            end
        end
        `SB_format:begin
          RegWrite = 1'b0;
          ALUSrc = 1'b0;
          MemRead = 1'b0;
          MemWrite = 1'b0;
          MemToReg = 1'bx; //den me noiazei den grafw apotelesma
          if(funct3 == 3'b000)begin //beq
            BranchLt = 1'b0;
            BranchEQ = 1'b1;
            BranchNEQ = 1'b0;
            Jump = 1'b0;
            ALUControl = `ALU_SUB;
          end
          else if(funct3 == 3'b001)begin //bne
            BranchLt = 1'b0;
            BranchEQ = 1'b0;
            BranchNEQ = 1'b1;
            Jump = 1'b0;
            ALUControl = `ALU_SUB;
          end
          else if(funct3 == 3'b100)begin
            BranchEQ = 1'b0;
            BranchNEQ = 1'b0;
            Jump = 1'b0;
            BranchLt = 1'b1;
            ALUControl = `ALU_SLT; 
          end
          else begin
            BranchEQ = 1'b0;
            BranchNEQ = 1'b0;
            Jump = 1'b0;
            BranchLt =1'b0;
            ALUControl = `ALU_NOP;
          end
          end
         `UJ_format:begin //jal
          RegWrite = 1'b1;
          ALUSrc = 1'b1;
          MemRead = 1'b0;
          MemWrite = 1'b0;
          MemToReg = 1'b0;
          BranchEQ = 1'b0;
          BranchNEQ = 1'b0;
          BranchLt = 1'b0;
          Jump = 1'b1;
          ALUControl = `ALU_NOP;       
          end
        default: begin      
            RegWrite = 1'b0; 
            MemRead = 1'b0;
            MemWrite = 1'b0;
            MemToReg = 1'b0;
            BranchEQ = 1'b0;
            BranchNEQ = 1'b0;
            BranchLt = 1'b0;
            Jump =1'b0;
            ALUSrc = 1'b0;
            ALUControl = `ALU_NOP;
        end
 
    endcase
end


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
always @(*) begin
        if((idex_rs1 == exmem_rd) && (exmem_regwrite == 1) && (exmem_rd != 0))begin
            bypassA = 2'b01;
        end
        else if((idex_rs1 == memwb_rd) && (memwb_regwrite == 1) && (memwb_rd != 0))begin
            bypassA = 2'b10;
        end
        else begin 
            bypassA = 2'b00;
        end

        if((idex_rs2 == exmem_rd) && (exmem_regwrite == 1) && (exmem_rd != 0))begin
            bypassB = 2'b01;
        end
        else if((idex_rs2 == memwb_rd) && (memwb_regwrite == 1) && (memwb_rd != 0))begin
            bypassB = 2'b10;
        end
        else begin
            bypassB = 2'b00;
        end   
    end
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
always @(*) begin
  if (PCSrc == 1'b1)begin
          write_pc = 1'b1;
          write_ifid = 1'b0;
          bubble_ifid = 1'b1;
          bubble_idex = 1'b1;
          bubble_exmem = 1'b1;
          bubble_memwb = 1'b0;
        end        
        else if((idex_rd != 0) && (idex_memread == 1)
        && ((ifid_rs1 == idex_rd) || (ifid_rs2 == idex_rd)))begin
            write_pc = 1'b0; //freezing the pc
            write_ifid = 1'b0; //and the ifid pipe
            bubble_ifid = 1'b0;
            bubble_idex = 1'b1;
            bubble_exmem = 1'b0;
            bubble_memwb = 1'b0;
        end
        else begin
            write_pc = 1'b1; //base (not a dependency)
            write_ifid = 1'b1;
            bubble_ifid = 1'b0;
            bubble_idex = 1'b0;
            bubble_exmem = 1'b0;
            bubble_memwb = 1'b0;
        end
end
      
endmodule             


        