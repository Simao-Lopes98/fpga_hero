# FPGA to HERO
A progressive Verilog learning repository for FPGA development on the **Lattice iCE40HX1K** using the **ICEStick Evaluation Board**. The long-term goal is to eventually create a soft RISC-V core.

## Contents

- [Getting Started](#getting-started)
- [Documentation & Resources](#documentation--resources)
- [Challenges](#challenges)
- [Material](#material)
- [When stuck](#when-stuck)
- [Testbench cheatsheet](#testbench-cheatsheet)

---

## Getting Started

### APIO - Build & Synthesis Tool

Using APIO to build, synthesize, test, and upload designs.

#### Installation
Follow [Getting Started](https://fpgawars.github.io/apio/docs/installing-apio-cli/#install-using-a-file-bundle_2)

#### Basic Commands
```bash
apio create -b icestick    # Initialize new project
apio build                 # Synthesize design
apio sim                   # Run simulation
apio upload                # Program FPGA board
apio                       # View full help
```

### WSL Configuration

If using WSL, configure USB passthrough:
https://learn.microsoft.com/en-us/windows/wsl/connect-usb

---

## Documentation & Resources
- **docs/icestickusermanual.md** - ICEStick user manual (converted from PDF)
- **docs/iCE40LPHXFamilyDataSheet.md** - FPGA datasheet (converted from PDF)
- **docs/riscv-spec-20191213.md** - RISC-V Unprivileged spec (converted from PDF)
- **old_lessons/** - Earlier lessons (LED blink up to the first soft RISC-V core)

![Icestick Pinout](docs/icestick_pinnout.png)

### References

- [Introduction to FPGA YouTube Series](https://www.youtube.com/watch?v=lLg1AgA2Xoo&list=PLEBQazB0HUyT1WmMONxRZn9NmQ_9CIKhb)

---

## Challenges

15 small challenges to go from "I copied a soft core" to "I designed a soft core".
Challenges 1–5 are a catch-up on Verilog; 6–15 build towards an RV32I CPU of my own.

Target: **ICEStick (iCE40HX1K)**, 12 MHz clock, 5 LEDs, UART over the FTDI USB chip.

### Rules (for every challenge)

1. **Draw first.** Block diagram / state diagram on paper before any Verilog.
2. **Testbench first, and self-checking.** The testbench compares against a reference
   model and prints `PASS` / `FAIL` itself — no eyeballing `$display` output.
3. **Write `NOTES.md`.** The decisions I made, the alternatives, and why.
4. **No tutorials.** Specs, datasheets and references only (see [Material](#material)).

Suggested layout:

```
fpga_hero/
├── 00_debounce/          # challenge 1
│   ├── debounce.v
│   ├── top.v
│   ├── top_tb.v
│   └── NOTES.md
├── 01_.../               # challenge 2, and so on
├── docs/
└── old_lessons/
```

### Progress

| #  | Challenge                          | Part     | Status |
|----|------------------------------------|----------|--------|
| 1  | Button press counter               | Catch-up | [ ]    |
| 2  | Blocking vs non-blocking puzzle    | Catch-up | [ ]    |
| 3  | Parameterised counter              | Catch-up | [ ]    |
| 4  | Sequence detector FSM              | Catch-up | [ ]    |
| 5  | Block RAM and a memory walker      | Catch-up | [ ]    |
| 6  | Fix the softcore                   | CPU      | [ ]    |
| 7  | Register file                      | CPU      | [ ]    |
| 8  | Immediate generator                | CPU      | [ ]    |
| 9  | ALU with one adder                 | CPU      | [ ]    |
| 10 | UART transmitter                   | CPU      | [ ]    |
| 11 | My own 8-bit CPU                   | CPU      | [ ]    |
| 12 | Hand-built barrel shifter          | CPU      | [ ]    |
| 13 | UART receiver                      | CPU      | [ ]    |
| 14 | Memory-mapped bus                  | CPU      | [ ]    |
| 15 | RV32I from a blank file            | CPU      | [ ]    |

---

### Part 1 — Catching up

#### 1. Button press counter - Done ✅

Send a raw button input through a 2-flip-flop synchroniser, debounce it, and generate
a single-cycle pulse on each press. Count the presses on the 5 LEDs.

- **Refreshes:** sequential logic, metastability, edge detection, testbench tasks.
- **Think about:** a real debounce window is a few ms (tens of thousands of cycles at
  12 MHz). How do I keep simulation fast without changing the design's logic?
- **Done when:** a testbench task `press(bounce_cycles)` simulates bouncy presses at
  random times, and the count matches the number of presses exactly.

#### 2. Blocking vs non-blocking puzzle - Done ✅

- **(a)** Write a 3-stage shift register 4 ways: blocking / non-blocking × statements
  in forward / reverse order. *Predict before simulating* which ones are really
  3 stages. Check in simulation and in Yosys (`synth_ice40`, `stat`, count flip-flops).
- **(b)** Write an `always @(*)` block that accidentally infers a latch. Find the
  warning in the Yosys log, then fix it in two different ways.
- **Refreshes:** the semantics behind the softcore's reset bug.
- **Done when:** predictions match reality, and I can explain each case in one sentence.

#### 3. Parameterised counter - Done ✅

`WIDTH` parameter, up/down, enable, synchronous load, synchronous reset.

- **Decision:** which input wins when several are active at once? Document it.
- **Done when:** 10,000 cycles of random inputs match a behavioural model, for both
  `WIDTH=4` and `WIDTH=32`.

#### 4. Sequence detector FSM (finite state machine)

Detect `1011` in a serial bit stream, overlapping matches allowed. Build both a Moore
and a Mealy version; draw both state diagrams first.

- **Decision:** how many states does each need, and why is the output timing different?
- **Done when:** both pass over 100,000 random bits against a model that shifts the
  bits into a 4-bit register and compares.

#### 5. Block RAM and a memory walker

256 × 16-bit RAM that Yosys maps into an EBR (embedded block RAM), initialised with
`$readmemh`. An FSM reads every word and outputs their sum, with a `done` flag.

- **Decision:** the read takes one cycle to arrive — how does the FSM handle that?
  (Same latency the CPU's instruction fetch has to deal with.)
- **Done when:** the sum matches a value the testbench calculates itself, and `stat`
  shows `SB_RAM40_4K` instead of thousands of LUTs (look-up tables).

---

### Part 2 — Towards the CPU

#### 6. Fix the softcore

In `old_lessons/13_softcore_riscv`:

- [ ] FSM never leaves `WAIT_INSTR_STATE`
- [ ] `PC` (program counter) has no initial value, and reset is overridden by the `case`
- [ ] Register-file init loop — how many registers does it actually zero?
- [ ] `processor`'s `x1` output — what drives it?
- [ ] `clk_sec_pre` port list, and `` `define BENCH `` hard-coded in `soc.v`
- [ ] `reg` used on signals driven by module outputs in `soc.v`

**Done when:** the testbench itself checks x1 = `0xFFFFFFFF` at `EBREAK`, and a
mid-program reset works.

#### 7. Register file

32 × 32 bits, 2 read ports, 1 write port, x0 always reads 0.

- **Decision:** synchronous or asynchronous read? An iCE40 EBR has 1 read port — how
  do I get 2? What does each option cost?
- **Done when:** 10,000 random operations match an array model, and I've compared
  LUT / EBR use for both designs.

#### 8. Immediate generator

32-bit instruction in → sign-extended I/S/B/U/J immediate out. Built from the spec's
encoding figures, **without opening the old `processor.v`**.

- **Done when:** 20 instructions hand-encoded on paper pass, including negative
  offsets and the most extreme values.

#### 9. ALU (arithmetic logic unit) with one adder

All 10 RV32I ALU operations, with **one** 33-bit adder shared by ADD, SUB, SLT, SLTU.

- **Hint:** `a < b` is the sign / carry of `a - b`. Why 33 bits?
- **Done when:** 1,000 random vectors per operation pass, and it uses fewer LUTs than
  the naive version (measure both).

#### 10. UART (universal asynchronous receiver-transmitter) transmitter

115200 baud, 8N1 (8 data bits, no parity, 1 stop bit), from 12 MHz.

- **Decision:** 12 MHz isn't divisible by 115200. Calculate the baud-rate error % and
  decide whether it's acceptable.
- **Done when:** the testbench decodes the serial line back into bytes, and a terminal
  (`screen /dev/ttyUSB1 115200`) shows `Hello` after reset.

#### 11. My own 8-bit CPU

Invent an accumulator ISA (instruction set architecture): ~8 instructions (load, store,
add, sub, and, jump, jump-if-zero, halt) and my own encoding. Draw the datapath and
the FSM before writing code — which states does each instruction need?

- **Done when:** it sums 1..10 and stores the result in memory, checked by the testbench.
- *The most important challenge in the list: every decision is mine.*

#### 12. Hand-built barrel shifter

5 stages of 2:1 multiplexers. No `<<`, `>>` or `>>>`.

- **Stretch:** do left shifts with the same right shifter by reversing the bits in and out.
- **Done when:** it matches the shift operators for all 32 shift amounts × random data,
  and I've compared LUT counts.

#### 13. UART receiver

Sample in the middle of each bit; reject a glitch that looks like a start bit.

- **Done when:** the board echoes what I type and shows the low 5 bits of each byte on
  the LEDs.

#### 14. Memory-mapped bus

My own bus (address, write data, read data, write enable, valid, ready).

| Address  | Device       |
|----------|--------------|
| `0x0000` | RAM          |
| `0x1000` | LED register |
| `0x1004` | UART         |

- **Decision:** how does a slow device (the UART) make the master wait?
- **Done when:** a testbench "fake CPU" (tasks that issue bus reads and writes) writes
  to the UART and reads back RAM correctly.

#### 15. RV32I from a blank file

Rebuild the processor from my blocks 7, 8, 9, 12 and 14. Then add all loads and
stores (LB / LH / LW / LBU / LHU / SB / SH / SW) myself, with byte enables and alignment.

- **Done when:** a program I wrote prints `Hello` over my UART through my bus.
- **Bonus:** 2-stage pipeline (fetch | execute) with branch flush and a cycle counter;
  report CPI (cycles per instruction) before and after.

---

## Material

### ✅ Use any time

- **In `docs/`:** RISC-V Unprivileged spec, iCE40 datasheet, ICEStick user manual.
- **Lattice:** *Memory Usage Guide for iCE40 Devices*, *iCE40 Technology Library*
  (`SB_RAM40_4K`: ports, widths, read latency).
- **Clifford Cummings' SNUG (Synopsys Users Group) papers:** *Nonblocking Assignments
  in Verilog Synthesis, Coding Styles That Kill!*, plus his FSM and clock-domain-crossing
  papers.
- **A Verilog quick reference** (e.g. Sutherland's *Verilog HDL Quick Reference Guide*).
- **Tools:**
  - `yosys` → `show` (see the circuit my code became), `stat` (LUT / FF / RAM counts)
  - `apio lint` / `verilator --lint-only -Wall` (widths, latches, undriven signals)
  - Icarus Verilog + GTKWave

### 📖 Concepts only — close it before coding

- Harris & Harris, *Digital Design and Computer Architecture: RISC-V Edition*
- Patterson & Hennessy, *Computer Organization and Design: RISC-V Edition*
- Patterson & Waterman, *The RISC-V Reader*

### 🔁 Catch-up practice

- **HDLBits:** small browser exercises with automatic checking — good alongside 1–5.

### ❌ Avoid during a challenge (fine to read *after* finishing)

- Step-by-step "build a RISC-V / UART" tutorials (including Bruno Levy's)
- Open-source cores (PicoRV32, SERV, FemtoRV) and UART IP cores
- My old `processor.v` (for challenges 8 and 15)

---

## When stuck

1. Try for 30 minutes and sketch the problem on paper.
2. Look it up in a reference (spec, datasheet, textbook chapter).
3. Ask for a **hint or a question**, not code.

## Testbench cheatsheet

```verilog
`timescale 1ns / 1ps            // same line at the top of EVERY .v file

localparam real CLK_PERIOD_NS = 1000.0 / 12.0;   // 12 MHz → 83.333 ns
always #(CLK_PERIOD_NS/2) clk = ~clk;

initial $timeformat(-9, 3, " ns", 10);           // %t prints in ns

// Think in cycles, not nanoseconds
repeat (10) @(posedge clk);
```
