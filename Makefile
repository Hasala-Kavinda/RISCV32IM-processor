IVERILOG = iverilog -Wall -Irtl
VVP      = vvp
GTKWAVE  = gtkwave

RTL_SRCS = $(wildcard rtl/*.v rtl/core/*.v rtl/control/*.v rtl/pipeline/*.v)
TB_SRC   = tb/TestBench.v

SIM_DIR  = sim
WAVE_DIR = sim/waves
OUT      = $(SIM_DIR)/cpu.vvp
VCD      = $(WAVE_DIR)/cpu.vcd

.PHONY: all compile run wave clean

all: run

$(WAVE_DIR):
	mkdir -p $(WAVE_DIR)

compile: $(WAVE_DIR) $(RTL_SRCS) $(TB_SRC)
	$(IVERILOG) -o $(OUT) $(RTL_SRCS) $(TB_SRC)

run: compile
	$(VVP) $(OUT)

wave: $(VCD)
	$(GTKWAVE) $(VCD) &

clean:
	rm -rf $(SIM_DIR)/*.vvp $(WAVE_DIR)/*.vcd