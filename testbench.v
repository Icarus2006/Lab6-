// Define top-level testbench
// ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
// Top level has no inputs or outputs
// It only needs to instantiate CPU, Drive the inputs to CPU (clock, reset)
// and monitor the outputs. This is what all testbenches do.


`timescale 1ns/1ps
`define CLOCK_PERIOD 10

/******** This is the CPU testbench module *******/
module cpu_tb();

    integer i;
    integer f;

    reg clock;
    reg reset;
    wire [8*25:1] stringvar;

    localparam N = 32;

    // ------------------------------------------------------------
    // Instantiate CPU
    // ------------------------------------------------------------
    CPU cpu0 (
        .clock (clock),
        .reset (reset)
    );

    // ------------------------------------------------------------
    // Clock generation
    // ------------------------------------------------------------
    initial begin
        clock = 1'b0;
        forever #(`CLOCK_PERIOD / 2) clock <= ~clock;
    end


    // ------------------------------------------------------------
    // Load instruction memory
    // ------------------------------------------------------------
    initial begin
        $readmemh("program_v1.hex", cpu0.cpu_IMem.data);
    end


    // ------------------------------------------------------------
    // Waveform dump
    // ------------------------------------------------------------
    initial begin
        $dumpfile("tb_dumpfile.vcd");
        $dumpvars(0, cpu_tb);

      for (i = 0; i < 32; i = i + 1) begin
          $dumpvars(1, cpu0.cpu_regs.data[i]);
          $dumpvars(1, cpu0.cpu_IMem.data[i]);
          $dumpvars(1, cpu0.cpu_DMem.data[i]);
      end
    end


    // ------------------------------------------------------------
    // Register initialization: x_i = i
    //
    // This should be done AFTER reset is released, because reset may clear
    // the register file.
    // ------------------------------------------------------------
    task init_registers;
     begin
        for (i = 0; i < 32; i = i + 1) begin
            cpu0.cpu_regs.data[i] = i;
        end

        // RISC-V x0 must always be zero.
        cpu0.cpu_regs.data[0] = 32'b0;
     end
    endtask


    // ------------------------------------------------------------
    // Print registers
    // ------------------------------------------------------------
    task print_registers;
      begin
         $display("\nFinal register values:");
         $display("----------------------");

         for (i = 0; i < 32; i = i + 1) begin
            $display("x%0d = %0d = 0x%08h",
                 i,
                 cpu0.cpu_regs.data[i],
                 cpu0.cpu_regs.data[i]);
         end
      end
    endtask

    // ------------------------------------------------------------
    //  Initialization, Input Generation and Result Checking   
    //------------------------------------------------------------
initial begin
    f = $fopen("output.txt", "w");

    reset = 1'b0;

    // Keep reset active for a few cycles
    #(4.25 * `CLOCK_PERIOD);

    reset = 1'b1;
    #1;

    // Initialize registers: x[i] = i
    init_registers();

    // Run long enough for all instructions to execute
    // and for the pipeline to drain.
    repeat (120) @(posedge clock);

    $fwrite(f, "\nFinal register checks:\n");
    $fwrite(f, "----------------------\n");

    $fwrite(f, "x1  = 0x%08h : %s\n", cpu0.cpu_regs.data[1],
             (cpu0.cpu_regs.data[1]  == 32'h0000002c) ? "PASS" : "FAIL");

    $fwrite(f, "x5  = 0x%08h : %s\n", cpu0.cpu_regs.data[5],
             (cpu0.cpu_regs.data[5]  == 32'h00000000) ? "PASS" : "FAIL");

    $fwrite(f, "x6  = 0x%08h : %s\n", cpu0.cpu_regs.data[6],
             (cpu0.cpu_regs.data[6]  == 32'h00000006) ? "PASS" : "FAIL");

    $fwrite(f, "x7  = 0x%08h : %s\n", cpu0.cpu_regs.data[7],
             (cpu0.cpu_regs.data[7]  == 32'h00000001) ? "PASS" : "FAIL");

    $fwrite(f, "x8  = 0x%08h : %s\n", cpu0.cpu_regs.data[8],
             (cpu0.cpu_regs.data[8]  == 32'h00000006) ? "PASS" : "FAIL");

    $fwrite(f, "x9  = 0x%08h : %s\n", cpu0.cpu_regs.data[9],
             (cpu0.cpu_regs.data[9]  == 32'h00000007) ? "PASS" : "FAIL");

    $fwrite(f, "x10 = 0x%08h : %s\n", cpu0.cpu_regs.data[10],
             (cpu0.cpu_regs.data[10] == 32'h00000005) ? "PASS" : "FAIL");

    // x11 should remain its initial value.
    // If the wrong-path addi x11, x0, 123 executes, flushing is wrong.
    $fwrite(f, "x11 = 0x%08h : %s\n", cpu0.cpu_regs.data[11],
             (cpu0.cpu_regs.data[11] == 32'h0000000b) ? "PASS" : "FAIL");

    $fwrite(f, "x12 = 0x%08h : %s\n", cpu0.cpu_regs.data[12],
             (cpu0.cpu_regs.data[12] == 32'h00000005) ? "PASS" : "FAIL");

    $fwrite(f, "\nFinal data memory checks:\n");
    $fwrite(f, "-------------------------\n");

    $fwrite(f, "DMem[0] = 0x%08h : %s\n", cpu0.cpu_DMem.data[0],
             (cpu0.cpu_DMem.data[0] == 32'h00000006) ? "PASS" : "FAIL");

    $fwrite(f, "DMem[1] = 0x%08h : %s\n", cpu0.cpu_DMem.data[1],
             (cpu0.cpu_DMem.data[1] == 32'h00000005) ? "PASS" : "FAIL");

    $fwrite(f, "\nTest completed.\n");

    $fclose(f);
    $finish;
end

endmodule
