CC = iverilog
FLAGS = -Wall -Winfloop
EXE = 5stagesPipeline.out
SRCS = control.v library.v cpu.v testbench.v

run:
	$(CC) $(FLAGS) -o $(EXE) $(SRCS)
	vvp $(EXE)	
	@sed -e "s/PASS/\x1b[1;32mPASS\x1b[0m/" -e "s/FAIL/\x1b[1;31mFAIL\x1b[0m/" output.txt                  
	@printf "\033[1mPASS: %s   FAIL: %s\033[0m\n" $$(grep -c PASS output.txt) $$(grep -c FAIL output.txt) 

		@printf "\033[1;32m 1. gtkwave (default)\033[0m\n"
	@printf "\033[1;36m 2. surfer\033[0m\n"
	@read choice; \
	echo "You chose $$choice" ;\
	case "$$choice" in \
		2|surfer) \
		if [ -f tb_dumpfile.surf.ron ]; then\
		surfer -s tb_dumpfile.surf.ron tb_dumpfile.vcd; \
		else\
		surfer tb_dumpfile.vcd; \
		fi ;;\
	*) \
		if [ -f waveform.gtkw ]; then\
		gtkwave tb_dumpfile.vcd waveform.gtkw; \
		else\
		gtkwave tb_dumpfile.vcd; \
		fi ;;\
	esac

clean:
	rm -rf $(EXE)