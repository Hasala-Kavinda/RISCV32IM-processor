# RISCV32IM-processor

A modular **5-stage pipelined RISC-V processor** written in **Verilog**, targeting the full **RV32IM** instruction set architecture (32-bit Base Integer ISA + Integer Multiplication and Division extension).

---

## Introduction

**RISCV32IM-processor** is a from scratch hardware implementation of a 32-bit, single issue, in order RISC-V CPU designed for an Advanced Computer Architecture project. The project builds the processor incrementally starting from a verified single cycle baseline and evolving stage-by-stage into a hazard safe 5-stage pipeline supporting the complete **RV32I** base integer instruction set and the **M** (multiply/divide) standard extension.

### Key Architectural Features

- **5-Stage Classic Pipeline:** `IF` (Instruction Fetch) → `ID` (Instruction Decode) → `EX` (Execute) → `MEM` (Memory Access) → `WB` (Write-Back), separated by 4 pipeline registers (`IF/ID`, `ID/EX`, `EX/MEM`, `MEM/WB`).
- **Harvard Memory Separation:** Independent `InstructionMemory` and `DataMemory` modules eliminate structural hazards between instruction fetch and data access.
- **Data Hazard Resolution:** Full `EX/MEM` and `MEM/WB` ALU forwarding (with `EX/MEM` priority), store-data forwarding, internal `WB`-to-`ID` register file bypass, and a `HazardDetectionUnit` for 1-cycle load-use stalls.
- **Control Hazard Resolution:** Predict-not-taken branch/jump handling with pipeline flushing on taken control transfers (with flush-over-stall priority).
- **RV32M Hardware Support:** Dedicated multi-cycle `MulDiv` unit operating in parallel with the ALU in the `EX` stage, integrated via a pipeline-wide `ex_stall` signal.
- **Automated Verification Workflow:** One-command `.s` → `.hex` assembly, simulation, bit-field inspection, disassembly, and waveform viewing via `Makefile`.

### Target Instruction Set (Full RV32IM)

| Extension | Category | Format | Instructions |
| :--- | :--- | :--- | :--- |
| **RV32I** | Register-Register ALU | R-type | `add`, `sub`, `sll`, `slt`, `sltu`, `xor`, `srl`, `sra`, `or`, `and` |
| **RV32I** | Register-Immediate ALU | I-type | `addi`, `slti`, `sltiu`, `xori`, `ori`, `andi`, `slli`, `srli`, `srai` |
| **RV32I** | Upper Immediates | U-type | `lui`, `auipc` |
| **RV32I** | Loads | I-type | `lb`, `lh`, `lw`, `lbu`, `lhu` |
| **RV32I** | Stores | S-type | `sb`, `sh`, `sw` |
| **RV32I** | Conditional Branches | B-type | `beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu` |
| **RV32I** | Unconditional Jumps | J / I-type | `jal`, `jalr` |
| **RV32M** | Integer Multiplication | R-type | `mul`, `mulh`, `mulhsu`, `mulhu` |
| **RV32M** | Integer Division & Remainder | R-type | `div`, `divu`, `rem`, `remu` |

---

## Project Structure

```text
RISCV32IM-processor/
├── rtl/                          # Verilog RTL source
│   ├── CPUTopModule.v            # Top-level processor wiring
│   ├── riscv_defs.vh             # Shared opcodes, funct3/funct7, and ALU codes
│   ├── core/                     # Datapath building blocks
│   │   ├── ProgramCounter.v
│   │   ├── InstructionMemory.v   # NOP initialized IMem with +PROG= dynamic loading
│   │   ├── RegisterFile.v        # 32x32-bit register file (x0 hardwired to 0)
│   │   ├── ImmGen.v              # Sign-extended immediate generator (I, S, B, U, J)
│   │   ├── ALU.v                 # 32-bit arithmetic, logic, shift, and compare unit
│   │   ├── MulDivUnit.v          # Parallel multi-cycle RV32M multiply/divide unit
│   │   ├── BranchCondition.v     # Signed/unsigned branch comparator
│   │   └── DataMemory.v          # Byte/halfword/word-accessible data memory
│   ├── control/                  # Decode, forwarding, and hazard control
│   │   ├── ControlUnit.v
│   │   ├── ALUController.v
│   │   ├── ForwardingUnit.v
│   │   └── HazardDetectionUnit.v
│   └── pipeline/                 # Pipeline registers
│       ├── IF_ID.v
│       ├── ID_EX.v
│       ├── EX_MEM.v
│       └── MEM_WB.v
│
├── tb/                           # Non-synthesizable simulation testbenches
│   └── TestBench.v               # Top-level testbench with VCD dump & register trace
│
├── tests/
│   ├── asm/                      # RISC-V assembly test programs (.s)
│   │   └── add_test.s
│   └── hex/                      # Auto-generated machine code (.hex, git-ignored)
│
├── sim/                          # Generated simulation artifacts (git-ignored)
│   └── waves/                    # Waveform dumps (.vcd)
│
├── Makefile                      # Automated assemble, compile, simulate, and inspect
├── .gitignore
└── README.md
```

---

## Prerequisites & Toolchain Setup

### Required Tools

- **Icarus Verilog (`iverilog` / `vvp`)** - Verilog-2001 compiler and simulator
- **GTKWave** - Waveform viewer for `.vcd` files
- **RISC-V GNU Toolchain (`riscv64-unknown-elf-*` or `riscv64-elf-*`)** - Assembles `.s` files to RV32IM machine code (`-march=rv32im -mabi=ilp32`)
- **GNU Make & Python 3** - Build automation and binary bit-field formatting

### Optional Recommended Tools

- **Verilator** - Static RTL linting (`verilator --lint-only`)
- **RARS** - Visual RV32IM simulator used as a golden reference model to verify register/memory states step-by-step

---

### Linux

Install all core tools via `apt`:

```bash
sudo apt update
sudo apt install -y iverilog gtkwave verilator make git python3 gcc-riscv64-unknown-elf
```

Verify the installation:

```bash
iverilog -V | head -n 1
gtkwave --version | head -n 1
riscv64-unknown-elf-as --version | head -n 1
```

*(Optional) Install RARS:*

```bash
sudo apt install -y default-jre
wget -O rars.jar https://github.com/TheThirdOne/rars/releases/download/v1.6/rars1_6.jar
java -jar rars.jar &
```

---

### Windows (WSL2 - Recommended)

Native Windows paths and GNU Make/binutils often cause friction with open-source EDA tools. Using **WSL2 (Ubuntu)** provides a native Linux toolchain with GUI support for GTKWave.

1. Open **PowerShell as Administrator** and install WSL2 with Ubuntu:

   ```powershell
   wsl --install -d Ubuntu
   ```

   Restart your machine if prompted, then complete the Ubuntu username/password setup.
2. Inside the **Ubuntu (WSL2)** terminal, install the toolchain:

   ```bash
   sudo apt update
   sudo apt install -y iverilog gtkwave verilator make git python3 gcc-riscv64-unknown-elf
   ```

3. In **VS Code**, install the **WSL** extension (`ms-vscode-remote.remote-wsl`) and open the project folder directly inside WSL.

---

### macOS (Homebrew)

Install [Homebrew](https://brew.sh/) if you do not already have it, then install the simulation and RISC-V tools:

```bash
brew install icarus-verilog verilator make python3
brew install --cask gtkwave
brew install riscv64-elf-binutils riscv64-elf-gcc
```

> **macOS Toolchain Prefix Note:** Homebrew installs the RISC-V tools with the prefix `riscv64-elf-` rather than `riscv64-unknown-elf-`. Either pass `RISCV_PREFIX=riscv64-elf-` when running `make` (e.g., `make run PROG=add_test RISCV_PREFIX=riscv64-elf-`) or update `RISCV_PREFIX` in the `Makefile`.

---

## Build & Simulation Usage

All compilation, assembly, simulation, and inspection tasks are driven through the `Makefile`. Drop any `.s` assembly test file into `tests/asm/` and pass its base name via `PROG=`.

| Command | Description |
| :--- | :--- |
| `make run` | Assembles, compiles, and simulates the default test (`add_test`). |
| `make run PROG=<name>` | Assembles `tests/asm/<name>.s` → `tests/hex/<name>.hex`, compiles RTL + testbench, and runs `vvp` with `+PROG=`. |
| `make compile` | Compiles `tb/TestBench.v` and all RTL files (`-g2001 -Wall -Irtl`) into `sim/cpu.vvp`. |
| `make wave` | Launches GTKWave with `sim/waves/cpu.vcd` for cycle-by-cycle debugging. |
| `make bin PROG=<name>` | Prints each instruction's PC, hex word, and 32-bit binary split along RISC-V fields (`funct7_rs2_rs1_f3_rd_opcode`). |
| `make dis PROG=<name>` | Displays the disassembled ELF instructions using `objdump -d`. |
| `make clean` | Removes all generated `.vvp`, `.o`, `.elf`, `.bin`, `.vcd`, and `.hex` build artifacts. |

---

## Example Workflow

### 1. Write an Assembly Test Program

Create a new file in `tests/asm/add_test.s`:

```asm
add x3, x1, x2
```

### 2. Assemble, Compile, and Simulate

```bash
make run PROG=add_test
```

### 3. Inspect Machine Code & Disassembly

```bash
make bin PROG=add_test
make dis PROG=add_test
```

Example `make bin` output:

```text
PC   | HEX      | funct7 _ rs2 _ rs1 _ f3_ rd  _ opcode
-----+----------+--------------------------------------
0x00 | 002081b3 | 0000000_00010_00001_000_00011_0110011

```

### 4. Inspect Waveforms in GTKWave

```bash
make wave
```

In GTKWave, expand `TestBench → cpuTopModule` in the SST panel to inspect `pc`, `instruction`, pipeline registers, forwarding selectors, stall/flush signals, and all 32 architectural registers (`x0`–`x31`).

---

## Implementation Workflow

The processor is developed incrementally in verified phases so every datapath, hazard, and ISA extension is isolated and tested before moving to the next layer:

- [x] **Baseline - Toolchain & Single-Cycle `add` Prototype**
  - Modular RTL/testbench folder structure and `.gitignore`.
  - Automated `Makefile` pipeline (`.s` → `.hex` → `iverilog`/`vvp` → GTKWave).
  - Verified `ProgramCounter`, NOP initialized `InstructionMemory` (`+PROG=`), `RegisterFile`, `ALU`, `ControlUnit`, `ALUController`, and `CPUTopModule`.
- [ ] **Phase 1 - Core Single-Cycle Datapath (17 Instruction Subset)**
  - Add `riscv_defs.vh`, `ImmGen`, `DataMemory`, and `BranchCondition`.
  - Expand `ALU`, `ControlUnit`, and `ALUController` to verify core R-type, I-ALU, `lw`/`sw`, and `beq`/`bne`/`blt`/`bge` instructions before pipelining.
- [ ] **Phase 2 - 5-Stage Pipeline Registers**
  - Insert `IF_ID`, `ID_EX`, `EX_MEM`, and `MEM_WB` registers in `rtl/pipeline/`.
  - Add internal `WB`-to-`ID` forwarding in `RegisterFile` for same-cycle write/read.
  - Verify overlapped execution using independent instructions and manual `nop`s.
- [ ] **Phase 3 - Data Hazard Resolution**
  - Implement `ForwardingUnit` (`EX/MEM` and `MEM/WB` bypass muxes for ALU inputs and store data).
  - Implement `HazardDetectionUnit` (1-cycle load-use stall freezing `PC`/`IF_ID` and injecting an `ID_EX` bubble, plus an `ex_stall` hook for multi-cycle `EX` units).
- [ ] **Phase 4 - Control Hazard Resolution**
  - Implement predict-not-taken branch resolution, PC target redirection, and pipeline flushing (`IF_ID`, `ID_EX`, and `EX_MEM` clearing as required) with flush-over-stall priority.
- [ ] **Phase 5 - Complete RV32I ISA**
  - Add shifts (`sll`, `srl`, `sra`, `slli`, `srli`, `srai`), unsigned comparisons (`sltu`, `sltiu`, `bltu`, `bgeu`), upper immediates (`lui`, `auipc`), jumps (`jal`, `jalr` with `PC + 4` write-back), and byte/halfword memory accesses (`lb`, `lh`, `lbu`, `lhu`, `sb`, `sh`).
- [ ] **Phase 6 - RV32M Extension & Full Verification**
  - Decode `opcode == 7'b0110011` and `funct7 == 7'b0000001` for `mul`, `mulh`, `mulhsu`, `mulhu`, `div`, `divu`, `rem`, and `remu`.
  - Integrate the parallel multi-cycle `MulDivUnit` in `EX`, wiring its `busy` flag to `ex_stall` (handling RISC-V divide-by-zero and signed overflow edge cases without hardware traps).
  - Run full verification suites (hazards, loops, function calls, Fibonacci, sorting, and RV32M edge cases) and cross check register/memory dumps against RARS.

---

## References

- David A. Patterson & John L. Hennessy, *Computer Organization and Design: The Hardware/Software Interface (RISC-V Edition)*
- *The RISC-V Instruction Set Manual, Volume I: Unprivileged ISA*
