<div align="center">

## FVM Rust Registers V2

### *Register machine · 31 general-purpose registers · NZCV flags · Benchmarked against native Rust*

<br/>

![Language](https://img.shields.io/badge/language-Rust-orange?style=for-the-badge&logo=rust&logoColor=white)
![Architecture](https://img.shields.io/badge/inspired%20by-ARM64-0091BD?style=for-the-badge&logo=arm&logoColor=white)
![Dependencies](https://img.shields.io/badge/dependencies-zero-success?style=for-the-badge)
![Status](https://img.shields.io/badge/status-experimental-blueviolet?style=for-the-badge)

<br/>

*।। ॐ नमः शिवाय ।।*

</div>

---

## ✨ What is this?

This project is a **from-scratch virtual machine** with its own instruction set, built in pure Rust with **no external crates**. It models the parts of an ARM64 processor that matter most for learning how real CPUs work:

- **31 64-bit general-purpose registers** (`x0`–`x30`) plus a hardwired zero register (`xzr`)
- **Four condition flags** (`N`, `Z`, `C`, `V`) that are set by arithmetic and comparisons
- **Signed and unsigned branching** with ARM-style condition codes
- **Byte-addressable memory** with 64-bit and 8-bit loads and stores
- **Subroutine calls** via a link register (`bl` / `ret`)

Every instruction is a plain Rust type implementing one trait, so the design reads like the spec it implements.

> 📖 The file `isa.rs` is designed to act as the **single source of truth** for the instruction set.

---

## 🏗️ Architecture

```
┌────────────────────────────────────────────────────────────┐
│                           CPU                              │
│                                                            │
│   ┌──────────────────────┐      ┌──────────────────────┐   │
│   │      Registers       │      │        Flags         │   │
│   │  x0 … x30   (u64)    │      │   N   Z   C   V      │   │
│   │  x31 = xzr (always 0)│      └──────────────────────┘   │
│   └──────────────────────┘                                 │
│                                                            │
│   ┌──────────────────────┐      ┌──────────────────────┐   │
│   │   Program Counter    │      │       Memory         │   │
│   │   pc : usize         │      │   Vec<u8>, fixed     │   │
│   └──────────────────────┘      └──────────────────────┘   │
│                                                            │
│   ┌──────────────────────┐                                 │
│   │   State (is_running) │                                 │
│   └──────────────────────┘                                 │
└────────────────────────────────────────────────────────────┘
```

### Execution loop

```mermaid
flowchart LR
    A[Fetch instruction at pc] --> B[Call instruction.execute]
    B --> C{Did it change pc?}
    C -- No --> D[pc += 1]
    C -- Yes --> E[Keep the new pc]
    D --> F{is_running and pc < len?}
    E --> F
    F -- Yes --> A
    F -- No --> G[Halt]
```

Branches and `ret` write directly to `pc`, so the loop only advances `pc` when an instruction did not jump. Execution stops on `exit`, or when `pc` runs past the end of the program.

---

## 📁 Project layout

| File | Role |
|------|------|
| `isa.rs` | **Instruction set.** Every instruction is a struct implementing `InstructionNature`, which exposes its opcode (`hex`), its mnemonic, and its `execute` behaviour. Also defines the `Program` type. |
| `cpu_design.rs` | **Hardware state.** `Registers` (with `xzr` handling), `Flags`, and `State`. |
| `cpu.rs` | **The CPU.** Owns registers, memory, flags, and the program counter, and runs the fetch–execute loop. |
| `tests.rs` | **Benchmarks.** Runs the same workloads natively in Rust and on the VM, then reports the slowdown. |
| `main.rs` | **Entry point.** Runs the benchmark suite. |

---

## 🚀 Getting started

### Prerequisites

- Rust **1.66+** (needed for `std::hint::black_box`)

### Build and run

Run with Cargo as:

```bash
cargo run --release
```

The benchmark suite runs two workloads, each comparing the VM against native Rust:

1. **Heavy addition**: sum `1..=N`, repeated over many runs
2. **Cube addition**: sum `i³` for `i` in `1..=N`, for `N` in `{5, 10, 20, 100}`

Each run prints the result, the average time, and the **gap** (how many times slower the VM is than native code).

---

## 🧠 Example: a program that sums `1..=N`

This is the exact program from `tests.rs`, written as a list of instructions:

```rust
let program: isa::Program = vec![
    Box::new(isa::Movi  { rd: 0, imm: 0 }),      // x0 = sum = 0
    Box::new(isa::Movi  { rd: 1, imm: 0 }),      // x1 = i   = 0
    Box::new(isa::Movi  { rd: 2, imm: max }),    // x2 = N
    Box::new(isa::Addi  { rd: 1, rn: 1, imm: 1 }), // loop: i += 1
    Box::new(isa::Addr  { rd: 0, rn: 0, rm: 1 }),  //       sum += i
    Box::new(isa::Cmpr  { rn: 2, rm: 1 }),       //       compare N with i
    Box::new(isa::Bne   { target_address: 3 }),  //       if i != N, loop
    Box::new(isa::Exit),                         // done
];
```

The equivalent assembly, which is close to what an ARM64 programmer would write:

```asm
        mov  x0, #0        // sum
        mov  x1, #0        // i
        mov  x2, #N        // limit
loop:   add  x1, x1, #1
        add  x0, x0, x1
        cmp  x2, x1
        b.ne loop
        exit
```

---

## 📜 Instruction set

Opcodes are grouped by function. The `hex` value is each instruction's identifier in the ISA table.

### Data movement

| Opcode | Mnemonic | Operation |
|:------:|:--------:|-----------|
| `0x00` | `exit` | Halt the machine |
| `0x01` | `movi` | `rd ← imm` (16-bit immediate) |
| `0x02` | `movr` | `rd ← rn` |

### Arithmetic

Instructions ending in **`s`** also update the flags, as in ARM64.

| Opcode | Mnemonic | Operation | Sets flags |
|:------:|:--------:|-----------|:----------:|
| `0x03` | `addi` | `rd ← rn + imm` | |
| `0x04` | `addr` | `rd ← rn + rm` | |
| `0x05` | `addis` | `rd ← rn + imm` | ✅ |
| `0x06` | `addrs` | `rd ← rn + rm` | ✅ |
| `0x07` | `subi` | `rd ← rn − imm` | |
| `0x08` | `subr` | `rd ← rn − rm` | |
| `0x09` | `subis` | `rd ← rn − imm` | ✅ |
| `0x0A` | `subrs` | `rd ← rn − rm` | ✅ |
| `0x0B` | `muli` | `rd ← rn × imm` | |
| `0x0C` | `mulr` | `rd ← rn × rm` | |
| `0x0D` | `divi` | `rd ← rn ÷ imm` | |
| `0x0E` | `divr` | `rd ← rn ÷ rm` | |

### Compare

| Opcode | Mnemonic | Operation |
|:------:|:--------:|-----------|
| `0x0F` | `cmpi` | Set flags from `rn − imm`, discard result |
| `0x10` | `cmpr` | Set flags from `rn − rm`, discard result |

### Branches

| Opcode | Mnemonic | Taken when | Meaning |
|:------:|:--------:|------------|---------|
| `0x11` | `b` | always | Unconditional jump |
| `0x12` | `bl` | always | Jump, saving return address in `x30` |
| `0x13` | `beq` | `Z` | Equal |
| `0x14` | `bne` | `!Z` | Not equal |
| `0x15` | `bgt` | `!Z ∧ N = V` | Greater than (signed) |
| `0x16` | `blt` | `N ≠ V` | Less than (signed) |
| `0x17` | `bge` | `N = V` | Greater or equal (signed) |
| `0x18` | `ble` | `Z ∨ N ≠ V` | Less or equal (signed) |

### Memory

| Opcode | Mnemonic | Operation |
|:------:|:--------:|-----------|
| `0x19` | `ldr` | `rd ← mem64[rn + imm]` (little-endian) |
| `0x1A` | `str` | `mem64[rn + imm] ← rt` (little-endian) |
| `0x1B` | `ldrb` | `rd ← mem8[rn + imm]` |
| `0x1C` | `strb` | `mem8[rn + imm] ← rt` |

### Control

| Opcode | Mnemonic | Operation |
|:------:|:--------:|-----------|
| `0x1D` | `ret` | `pc ← x30` |

---

## 🚩 Condition flags

| Flag | Name | Set when |
|:----:|------|----------|
| **N** | Negative | The result's top bit is 1 |
| **Z** | Zero | The result is 0 |
| **C** | Carry | Addition carried out, or subtraction did **not** borrow (ARM convention) |
| **V** | Overflow | Signed overflow occurred |

The signed branches (`bgt`, `blt`, `bge`, `ble`) compare `N` and `V`. That is the same mechanism real ARM64 hardware uses, so `−1 < 1` comes out correctly even when the subtraction result has wrapped around.

---

## 🧪 Benchmarks

`tests.rs` measures how far the interpreter lags behind native code. Each workload runs `times` iterations, resets the VM between runs, and reports averages.

Release run on my device looks like (tested with Termux on Redmi 15 5G):

```
Average time for Rust to add upto 100 across 1000 runs: 259ns.
Sum upto 100 by my VM: 5050.
Average time for my VM to add upto 100 across 1000 runs: 1862ns.
Gap between my VM & Rust: 7.1891891891891895x.
Rust cube sum upto 5: 225.
Average Rust time across 1000 runs: 67ns.
VM cube sum upto 5: 225.
Average VM time across 1000 runs: 208ns.
Gap between my VM & Rust: 3.1044776119402986x
Rust cube sum upto 10: 3025.
Average Rust time across 1000 runs: 86ns.
VM cube sum upto 10: 3025.
Average VM time across 1000 runs: 351ns.
Gap between my VM & Rust: 4.0813953488372094x
Rust cube sum upto 20: 44100.
Average Rust time across 1000 runs: 119ns.
VM cube sum upto 20: 44100.
Average VM time across 1000 runs: 639ns.
Gap between my VM & Rust: 5.369747899159663x
Rust cube sum upto 100: 25502500.
Average Rust time across 1000 runs: 407ns.
VM cube sum upto 100: 25502500.
Average VM time across 1000 runs: 2945ns.
Gap between my VM & Rust: 7.235872235872236x
```

> 📊 Timings depend heavily on your CPU, compiler version, and whether you're on battery power. Run `cargo run --release` on your own machine to get numbers that mean something for you.

---

## ⚠️ Known limitations

This is an **experimental learning project**, and the following are deliberately incomplete:

- **No binary encoding.** Instructions are Rust structs, not packed 32-bit words. The `hex()` method gives each opcode a number but nothing decodes it yet.
- **No assembler or parser.** Programs are written by hand as `Box::new(...)` lists.
- **No stack.** The `sp` field exists in `CPU`, but nothing uses it.
- **Simplified addressing.** `ldr`/`str` take an unscaled 8-bit offset, and branch targets are instruction indices, not byte addresses.
- **Limited bounds checking.** Memory accesses rely on Rust's slice bounds checks, which panic rather than raising a machine fault. `ldrb`/`strb` are indexed directly.
- **Panics on division by zero.** `divi` and `divr` panic instead of setting an error state.
- **Immediates are narrow.** Arithmetic immediates are 8-bit, so larger constants must be built up in several steps.

---

## 🙏 Philosophy

Everything here is built from primitives. There are no borrowed frameworks, no external crates, and no hidden magic. The goal is to understand the machine by building it.

---

<div align="center">

*Built to learn how processors really work, one instruction at a time.*

> ।। ॐ नमः शिवाय ।। 
</div>
