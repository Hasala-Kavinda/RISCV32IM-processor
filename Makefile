# Compiler and output settings
IVERILOG = iverilog
VVP      = vvp
GTKWAVE  = gtkwave

# Automatically pick up all Verilog files in this folder
SRCS     = $(wildcard *.v)
OUT      = cpu.vvp
VCD      = cpu.vcd

# Default target: compile and run
all: run

compile: $(SRCS)
	$(IVERILOG) -g2005 -o $(OUT) $(SRCS)

run: compile
	$(VVP) $(OUT)

wave: $(VCD)
	$(GTKWAVE) $(VCD) &

clean:
	rm -f $(OUT) $(VCD)

.PHONY: all compile run wave clean