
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

endmodule