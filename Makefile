CC = iverilog
FLAGS = -Wall -Winfloop
EXE = lab6.out
SRCS = control.v library.v cpu.v testbench_v2.v

run:
	$(CC) $(FLAGS) -o $(EXE) $(SRCS)
	vvp $(EXE)
	gtkwave tb_dumpfile.vcd waveform.gtkw

clean:
	rm -rf $(EXE)
