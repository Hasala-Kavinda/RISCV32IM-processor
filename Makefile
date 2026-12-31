IVERILOG     = iverilog -Wall -Irtl # iverilog compiler command
VVP          = vvp 
GTKWAVE      = gtkwave

# RISCV toolchain
RISCV_PREFIX = riscv64-unknown-elf-
AS           = $(RISCV_PREFIX)as
LD           = $(RISCV_PREFIX)ld
OBJCOPY      = $(RISCV_PREFIX)objcopy
OBJDUMP      = $(RISCV_PREFIX)objdump

RTL_SRCS     = $(wildcard rtl/*.v rtl/core/*.v rtl/control/*.v rtl/pipeline/*.v)
TB_SRC       = tb/TestBench.v

SIM_DIR      = sim
WAVE_DIR     = sim/waves
OUT          = $(SIM_DIR)/cpu.vvp
VCD          = $(WAVE_DIR)/cpu.vcd

# Default program
PROG         ?= add_test
HEX_FILE     = tests/hex/$(PROG).hex

.PHONY: all compile run wave bin dis clean

all: run

$(WAVE_DIR):
	mkdir -p $(WAVE_DIR)

# Assemble tests/asm/<name>.s to tests/hex/<name>.hex
tests/hex/%.hex: tests/asm/%.s
	@mkdir -p tests/hex $(SIM_DIR)
	$(AS) -march=rv32i -mabi=ilp32 $< -o $(SIM_DIR)/$*.o
	$(LD) -m elf32lriscv -Ttext=0x0 $(SIM_DIR)/$*.o -o $(SIM_DIR)/$*.elf
	$(OBJCOPY) -O binary $(SIM_DIR)/$*.elf $(SIM_DIR)/$*.bin
	hexdump -v -e '1/4 "%08x\n"' $(SIM_DIR)/$*.bin > $@

compile: $(WAVE_DIR) $(RTL_SRCS) $(TB_SRC)
	$(IVERILOG) -o $(OUT) $(RTL_SRCS) $(TB_SRC)

run: compile $(HEX_FILE)
	$(VVP) $(OUT) +PROG=$(HEX_FILE)

wave: $(VCD)
	$(GTKWAVE) $(VCD) &

bin: $(HEX_FILE)
	@echo "PC   | HEX      | funct7 _ rs2 _ rs1 _ f3_ rd  _ opcode"
	@echo "-----+----------+--------------------------------------"
	@python3 -c 'import sys; \
	[print(f"0x{i*4:02x} | {w.strip()} | {b[:7]}_{b[7:12]}_{b[12:17]}_{b[17:20]}_{b[20:25]}_{b[25:]}") \
	 for i, w in enumerate(open(sys.argv[1])) if w.strip() for b in [f"{int(w,16):032b}"]]' $(HEX_FILE)

dis: $(HEX_FILE)
	$(OBJDUMP) -d $(SIM_DIR)/$(PROG).elf

clean:
	rm -rf $(SIM_DIR)/*.vvp $(SIM_DIR)/*.o $(SIM_DIR)/*.elf $(SIM_DIR)/*.bin $(WAVE_DIR)/*.vcd tests/hex/*.hex