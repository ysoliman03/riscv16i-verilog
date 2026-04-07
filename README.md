# RISC-V 16i Processor

A 16-bit RISC-V processor implementation in Verilog, designed for low-power embedded systems. This project reduces the standard 32-bit instruction width to 16 bits, resulting in smaller code sizes and increased energy efficiency.

## Architecture Overview

The processor operates on a **fetch-decode-execute** cycle and supports 8 general-purpose 16-bit registers (R0–R7). Instructions are 16 bits wide with a 3-bit opcode in the most significant bits.

```
Instruction Format:
[15:13] Opcode
[12:10] rA (destination / first register)
[9:7]   rB (second register)
[6:0]   Immediate value  OR  [2:0] rC (third register for R-type)
```

## Supported Instructions

| Opcode | Mnemonic | Operation                  | Description                          |
|--------|----------|----------------------------|--------------------------------------|
| `000`  | ADD      | rA = reg[rC] + reg[rB]     | Signed addition (R-type)             |
| `001`  | ADDI     | rA = reg[rB] + imm         | Add immediate                        |
| `010`  | SUBI     | rA = reg[rB] - imm         | Subtract immediate                   |
| `011`  | BEQ      | if (reg[rA] == reg[rB]) PC += imm | Branch if equal               |
| `100`  | JALR     | rA = PC+1; PC = reg[rB] + imm    | Jump and link register        |
| `101`  | LUI      | rA = imm << 6              | Load upper immediate                 |
| `110`  | SW       | mem[reg[rA] + imm] = reg[rB] | Store word to memory              |
| `111`  | LW       | rA = mem[reg[rB] + imm]    | Load word from memory                |

## Project Structure

```
riscv16i/
├── RegisterFile.v      # 8 x 16-bit register file
├── DataMemory.v        # 256 x 16-bit data memory
├── ALU.v               # Arithmetic Logic Unit (ADD, SUB, LUI)
├── ProgramCounter.v    # 16-bit program counter with reset
├── CU.v                # Control Unit (instruction decoder)
├── ROM.v               # 32-word instruction memory (loads ins.hex)
├── CPU.v               # Top module connecting all components
├── proc.v              # Include wrapper for all modules
├── ins.hex             # Fibonacci program in hexadecimal
├── Fibonacci_tb.v      # Fibonacci sequence testbench
└── CPU_tb.v            # Incremental testing testbench
```

## Module Details

### RegisterFile
Eight 16-bit registers with two asynchronous read ports and one synchronous write port. Read operations are combinational; writes occur on the rising clock edge when `reg_write` is asserted.

### DataMemory
256-entry memory array (16 bits per word). Addressed by the lower 8 bits of the address bus. Supports synchronous writes and asynchronous reads controlled by `mem_write` and `mem_read` signals.

### ALU
Performs three operations selected by a 3-bit control signal: addition (`000`), subtraction (`001`), and load-upper-immediate shift (`101`). All operations use signed 16-bit arithmetic.

### ProgramCounter
Holds the current instruction address. Resets to 0 on the `reset` signal; otherwise updates to `next_pc` on each clock edge. Uses asynchronous reset.

### Control Unit (CU)
Decodes the 3-bit opcode from `instruction[15:13]` and generates all control signals: register addresses (rA, rB, rC), immediate value, ALU operation select, memory read/write enables, and branch/jump flags.

### ROM
Stores up to 32 instructions loaded from `ins.hex` at initialization using `$readmemh`. Fetches one instruction per clock cycle based on `pc[4:0]`.

### CPU (Top Module)
Connects all modules and implements the datapath logic including sign extension, memory address calculation, JALR target computation, and next-PC selection (sequential / branch / jump).

## Getting Started

### Prerequisites

- [Icarus Verilog](http://iverilog.icarus.com/) for simulation
- [GTKWave](http://gtkwave.sourceforge.net/) for waveform viewing (optional)

### Compile and Run

```bash
# Compile the Fibonacci testbench
iverilog -o sim Fibonacci_tb.v

# Run the simulation
vvp sim

# View the waveform (optional)
gtkwave fibonacci.vcd
```

For the incremental testbench:

```bash
iverilog -o sim_cpu CPU_tb.v
vvp sim_cpu
gtkwave cpu_test.vcd
```

### Writing Custom Programs

1. Write your instructions in binary using the instruction format above.
2. Convert to hexadecimal (one instruction per line, 4 hex digits).
3. Save as `ins.hex` in the project directory.
4. The ROM supports up to 32 instructions.

## Fibonacci Example

The included `ins.hex` runs a Fibonacci sequence generator:

```
0503    # ADD R1, R2, R3    → R1 = R2 + R3
0C02    # ADD R3, R0, R2    → R3 = R2 (copy via R0=0)
0801    # ADD R2, R0, R1    → R2 = R1 (copy via R0=0)
607C    # BEQ R0, R0, -4   → Branch back to start (always taken)
```

With initial values R2=1 and R3=1, the sequence produces: **2, 3, 5, 8, 13, 21, 34, 55, 89, ...**

## FPGA Implementation

The design has been synthesized and implemented on a Xilinx FPGA using Vivado. Key results:

- **Maximum frequency:** 269.3 MHz (WNS = 6.287 ns with 10 ns target clock)
- **LUT utilization:** 42 / 303,600 (0.01%)
- **Flip-flops:** 26 / 607,200 (0.004%)
- **IO blocks:** 50 / 600 (8.33%)
- **Timing:** All constraints met (TNS = 0.000 ns)


*Hardware Design Language — TU Munich, Heilbronn, Germany*
