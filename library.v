
`timescale 1ns/1ps
`define tpd 1
`include "constants.h"

/********************  ALU module *********************/
module ALU #(parameter N = 32) (
    output reg [N-1:0] out,
    output             zero,
    input      [N-1:0] inA,
    input      [N-1:0] inB,
    input      [3:0]   ALUControl
);

  // Code goes here 
  always @(*)begin
      case (ALUControl)
          `ALU_AND: out = inA & inB; /*bitwise and*/
          `ALU_OR : out = inA | inB; /*bitwise or*/
          `ALU_ADD: out = inA + inB; /*add*/
          `ALU_SUB: out = inA - inB; /*sub*/
          `ALU_SLT: out = ($signed(inA) < $signed(inB)) ? 1:0; /*set on less than*/
          `ALU_XOR: out= inA ^ inB;/*bitwise xor*/
          `ALU_ShLeftLog: out = inA << inB[4:0]; //sll, slli
          `ALU_ShRightLog: out = inA >> inB[4:0]; //srl, srli
          `ALU_ShRightAr: out = $signed(inA) >>> inB[4:0]; //sra, srai
          default: out = 32'd2026; /*base, dont care*/
      endcase
  end
  assign zero = (out == 0);


endmodule

/********************  Register File module *********************/
// Writes happen on the negedge of clock.

module RegFile #(parameter N = 32) (
    input         clock,
    input         reset,
    input  [4:0]  raA,
    input  [4:0]  raB,
    input  [4:0]  wa,
    input         wen,
    input  [N-1:0] wd,
    output [N-1:0] rdA,
    output [N-1:0] rdB
);

  // Code goes here 
    integer i;
    reg [31:0] data [N-1:0];

    assign rdA = ((wen == 1'b1) && (raA == wa) && (wa != 0)) ? wd :data[raA]; /*giving the value of an address*/
    assign rdB = ((wen == 1'b1) && (raB == wa) && (wa != 0)) ? wd :data[raB];

    always @(posedge clock or negedge reset)begin 
        if(reset == 1'b0)begin
            for(i=0; i< 32; i = i+1)begin
                data[i] <= 32'b0;
            end
        end
        else if((wen == 1'b1) && (wa != 5'b0))begin
        data[wa] <= wd;
        end
    end

endmodule



/********************  Memory module *********************/
// 1024-word memory, 32 bits per word.
// Byte addressing.
// Read : ren = 1, wen = 0, address addr, output dout.
// Write: wen = 1, ren = 0, address addr, input din.
// Writes happen on the negedge of clock.
//

module Memory (
    input         clock,
    input         ren,
    input         wen,
    input  [31:0] addr,
    input  [31:0] din,
    output [31:0] dout
);

  // Code goes here 
  reg [31:0] data [0:1023];
  wire [9:0] word_addr = addr[11:2];

assign  dout =  (ren == 1'b1) && (wen == 1'b0) ? data[word_addr] : 32'bx ; //read memory

always @(negedge clock)begin //to check if i have to change to posedge from negedge
    if(ren == 1'b0 && wen == 1'b1)begin //write memory

        data[word_addr] <= din; 
    end

end
endmodule


/********************  Immediate Generator *********************/
// It covers all formats : I, S, SB, U, UJ 

module ImmediateGenerator #(parameter N = 32) (
    output reg [N-1:0] immediate,
    input [31:0]       instr
);

wire [6:0] opcode = instr[6:0];
wire [2:0] funct3 = instr[14:12];

// Code goes here 

always @(*)begin
    case (opcode)
        `R_format: immediate = 1'b0;
        `I_format_ALU: immediate = $signed(instr[31:20]); //-I-Format
        `I_format_Loads: immediate =  $signed(instr[31:20]); //-I-Format
        `I_format_Jalr  : immediate = $signed(instr[31:20]); //-I-Format
        `S_format: immediate = $signed({instr[31:25],  instr[11:7]});  //-S-Format
        `SB_format  : immediate = $signed({instr[31], instr[7], instr[30:25], instr[11:8], 1'b0}); //-SB-Format
        `UJ_format : immediate = $signed({instr[31], instr[19:12], instr[20], instr[30:21],1'b0}); //UJ-format
        default: immediate = 1'b0;
    endcase
end
endmodule