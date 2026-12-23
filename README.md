# 16-bit RISC Processor

A 16-bit, single-cycle, Harvard-architecture RISC processor written in VHDL, with an FPGA top level that lets you step through a program one instruction at a time and inspect the CPU on a 4-digit seven-segment display.

## Features

- 16-bit datapath and fixed-width 16-bit instructions
- Single-cycle execution with separate instruction and data memories
- 8 registers (`R0` is hardwired to zero, `R7` is the link register for `JAL`)
- ALSU with add, subtract, logic, set-less-than and logical shifts
- `Z N V C` status flags
- Hardwired control unit with branches, jumps, subroutine calls and halt
- Single-step debugging with debounced push buttons

| Resource | Size |
|---|---|
| Instruction memory (ROM) | 64 × 16 bits |
| Data memory (RAM) | 64 × 16 bits, word-addressed |
| Register file | 8 × 16 bits |
| Program counter | 8 bits (the low 6 address the ROM) |

## Instruction set

### Formats

| Type | [15:12] | [11:9] | [8:6] | [5:3] | [2:0] |
|---|---|---|---|---|---|
| R | `0000` | Rs | Rt | Rd | funct |
| I | opcode | Rs | Rt | imm[5:3] | imm[2:0] |
| J | opcode | addr[11:9] | addr[8:6] | addr[5:3] | addr[2:0] |
| JR | `1100` | Rs | 000 | 000 | 000 |

### R-type

| funct | Instruction | Operation |
|---|---|---|
| `000` | `ADD Rd, Rs, Rt` | Rd = Rs + Rt |
| `001` | `SUB Rd, Rs, Rt` | Rd = Rs − Rt |
| `010` | `AND Rd, Rs, Rt` | Rd = Rs AND Rt |
| `011` | `OR  Rd, Rs, Rt` | Rd = Rs OR Rt |
| `100` | `XOR Rd, Rs, Rt` | Rd = Rs XOR Rt |
| `101` | `SLT Rd, Rs, Rt` | Rd = 1 if Rs < Rt (signed), else 0 |
| `110` | `SLL Rd, Rs, Rt` | Rd = Rs << Rt[3:0] |
| `111` | `SRL Rd, Rs, Rt` | Rd = Rs >> Rt[3:0] (logical) |

### I-type, J-type and control

| Opcode | Instruction | Operation |
|---|---|---|
| `0001` | `ADDI Rt, Rs, imm` | Rt = Rs + sext(imm) |
| `0010` | `ANDI Rt, Rs, imm` | Rt = Rs AND zext(imm) |
| `0011` | `ORI  Rt, Rs, imm` | Rt = Rs OR zext(imm) |
| `0100` | `LD   Rt, imm(Rs)` | Rt = DMEM[Rs + sext(imm)] |
| `0101` | `ST   Rt, imm(Rs)` | DMEM[Rs + sext(imm)] = Rt |
| `0110` | `BEQ  Rs, Rt, off` | if Rs = Rt, PC = PC + 1 + off |
| `0111` | `BNE  Rs, Rt, off` | if Rs ≠ Rt, PC = PC + 1 + off |
| `1000` | `BLT  Rs, Rt, off` | if Rs < Rt (signed), PC = PC + 1 + off |
| `1010` | `JMP  addr` | PC = addr[7:0] |
| `1011` | `JAL  addr` | R7 = PC + 1, PC = addr[7:0] |
| `1100` | `JR   Rs` | PC = Rs[7:0] |
| `1111` | `HLT` | Stop execution |

Opcodes `1001`, `1101` and `1110` are unused and act as no-operations.

The 6-bit immediate ranges from −32 to 31 when sign-extended and from 0 to 63 when zero-extended.

## Project structure

```
.
├── src/
│   ├── isa_pkg.vhd        # Opcodes, funct codes and instruction encoders
│   ├── risc16_top.vhd     # FPGA top level: buttons, display modes
│   ├── risc16_cpu.vhd     # CPU datapath
│   ├── control_unit.vhd   # Instruction decoder and next-PC selection
│   ├── alsu.vhd           # Arithmetic, logic and shift unit
│   ├── shifter.vhd        # Logical left/right shifter
│   ├── regfile.vhd        # Register file
│   ├── imem.vhd           # Instruction ROM (holds the program)
│   ├── dmem.vhd           # Data RAM
│   ├── debounce.vhd       # Button debouncer (20 ms)
│   └── seven_seg.vhd      # Multiplexed display driver
├── constraints/
│   └── risc16_top.sdc     # Timing constraints (50 MHz clock)
├── simulation/qsim/       # Quartus simulation files
├── cpu.qpf                # Quartus project
└── cpu.qsf                # Device settings and pin assignments
```

## Getting started

### Requirements

- Intel/Altera Quartus (the project was last saved with 25.1std Lite)
- A board with a Cyclone IV E `EP4CE6E22C8`, a 50 MHz clock, 4 push buttons and a 4-digit multiplexed seven-segment display

### Build and program

1. Clone the repository:
   ```bash
   git clone https://github.com/Fares-alnajjar/16-bit_RISC_Processor.git
   ```
2. Open `cpu.qpf` in Quartus.
3. Check the pin assignments against your board (see below).
4. Run **Processing → Start Compilation**.
5. Open **Tools → Programmer** and load the `.sof` file from `output_files/`.

### Pin assignments

| Signal | Pins (index 0 upward) |
|---|---|
| `CLK_50` | 23 |
| `btn[0..3]` | 88, 89, 90, 91 |
| `seg[0..6]` (segments a–g) | 128, 121, 125, 129, 132, 126, 124 |
| `dig[0..3]` | 133, 135, 136, 137 |

Buttons, segments and digit selects are active-low by default. For other hardware, change the `BTN_ACTIVE_LOW`, `SEG_ACTIVE_LOW` and `DIG_ACTIVE_LOW` generics.

## Using the board

| Button | Action |
|---|---|
| `btn[0]` | Execute one instruction |
| `btn[1]` | Show the program counter |
| `btn[2]` | Show a register; press again to cycle `R1` to `R7` |
| `btn[3]` | Show the flags |
| `btn[0]` + `btn[3]` | Reset |

| Mode | Display (left to right) |
|---|---|
| Program counter | `P` `C`, then the PC in hex |
| Register | `r`, register number, then the **low byte** of the register in hex |
| Flags | `Z` `N` `V` `C`, each shown as 0 or 1 |

Reset clears the PC, registers and flags. Data memory keeps its contents.

## Demo program

The program in `src/imem.vhd` exercises most of the instruction set:

1. Sums 4 + 3 + 2 + 1 in a loop.
2. Stores the result to data memory and loads it back.
3. Calls a subroutine that doubles the value, then returns.
4. Runs logic, shift and compare operations.
5. Branches over the subroutine to `HLT`.

It halts after 26 presses of `btn[0]`, with these results:

| Item | Value (hex) |
|---|---|
| PC | `11` |
| R1 | `0001` |
| R2 | `000A` |
| R3 | `0014` |
| R4 | `0015` |
| R5 | `0010` |
| R6 | `0004` |
| R7 | `0008` |
| Flags (ZNVC) | `0101` |

### Writing your own program

Edit the `Rom` constant in `src/imem.vhd` using the helper functions from `isa_pkg`, then recompile:

```vhdl
0      => enc_i(OP_ADDI, 0, 1, 7),   -- R1 = 7
1      => enc_i(OP_ADDI, 0, 2, 3),   -- R2 = 3
2      => enc_r(1, 2, 3, F_SUB),     -- R3 = R1 - R2
3      => OP_HLT & x"000",
others => (others => '0')
```

The argument order differs from assembly order:

- `enc_r(rs, rt, rd, funct)`
- `enc_i(opcode, rs, rt, imm)`
- `enc_j(opcode, addr)`
- `enc_jr(rs)`

`enc_i` accepts immediates from −32 to 31 only, including for `ANDI` and `ORI`.

## Design notes

- The flags register updates after every executed instruction except `HLT`, not only after arithmetic. Read the flags right after the instruction you care about.
- `C` is the carry out for addition and the borrow for subtraction. `C` and `V` are 0 for logic and shift operations.
- Branches use the flags from their own comparison, not the stored flags.
