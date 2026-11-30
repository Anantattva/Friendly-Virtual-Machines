<div align="center">

## FVM Rust Registers V4

### *64-bit registers · Enum-based IR · Call stack · Benchmarked against native Rust*

<br/>

![Language](https://img.shields.io/badge/language-Rust-orange?style=for-the-badge&logo=rust&logoColor=white)
![Dependencies](https://img.shields.io/badge/dependencies-zero-success?style=for-the-badge)
![Layer](https://img.shields.io/badge/layer-IR%20interpreter-blueviolet?style=for-the-badge)
![Status](https://img.shields.io/badge/status-experimental-yellow?style=for-the-badge)

<br/>

*।। ॐ नमः शिवाय ।।*

</div>

---

## ✨ What is this?

This is a small **register-based virtual machine** written in pure Rust with **no external crates**. Programs are not raw bytes. They are a `Vec` of **intermediate representation (IR) commands**, each one a variant of a single Rust enum. The machine executes that list one command at a time.

It is built to answer one question: **how much does interpretation cost compared to native code?** The benchmarks in `tests.rs` measure exactly that, by running the same workload natively and on the VM and reporting the slowdown.

What the machine has:

- **31 general-purpose 64-bit registers** (`x0`–`x30`) plus a hardwired zero register (`xzr`)
- **Five arithmetic operations** (`Add`, `Sub`, `Mul`, `Div`, `Rem`), each in register–immediate and register–register form
- **Six conditional branches** (`==`, `!=`, `>`, `<`, `>=`, `<=`) that compare registers directly
- **Subroutine calls** through a call stack (`Call` / `Return`)
- **Byte-addressable memory** allocated at construction time

> 🧭 The IR is the seam between a future compiler frontend and the machine. It's designed with the intent to act like a High-Level Assembly (HLA). A front end could emit `Vec<IRCommands>` without knowing anything about how the CPU stores its state.

---

## 🏗️ Architecture

```
┌──────────────────────────────────────────────────────────────┐
│                            CPU                               │
│                                                              │
│   ┌────────────────────────┐      ┌──────────────────────┐   │
│   │       Registers        │      │      Call stack      │   │
│   │  x0 … x30  (u64)       │      │   Vec<usize>         │   │
│   │  x31 = xzr (always 0)  │      │   return addresses   │   │
│   └────────────────────────┘      └──────────────────────┘   │
│                                                              │
│   ┌────────────────────────┐      ┌──────────────────────┐   │
│   │    Program counter     │      │        Memory        │   │
│   │    pc : usize          │      │   Vec<u8>, fixed     │   │
│   └────────────────────────┘      └──────────────────────┘   │
│                                                              │
│   ┌────────────────────────┐      ┌──────────────────────┐   │
│   │   State (is_running)   │      │   Flags  (reserved)  │   │
│   └────────────────────────┘      └──────────────────────┘   │
└──────────────────────────────────────────────────────────────┘
```

### Execution loop

```mermaid
flowchart LR
    A[Read IR command at pc] --> B[Run command.execute]
    B --> C{Did it change pc?}
    C -- No --> D[pc += 1]
    C -- Yes --> E[Keep the new pc]
    D --> F{is_running and pc < len?}
    E --> F
    F -- Yes --> A
    F -- No --> G[Halt]
```

Branches, `Call`, and `Return` write to `pc` directly, so the loop only advances `pc` when a command did not jump. Execution stops on `Exit`, or when `pc` runs past the end of the program.

---

## 📁 Project layout

| File | Role |
|------|------|
| `ir.rs` | **The IR.** The `IRCommands` enum, plus the `Operation` and `Condition` enums it uses. Each variant knows how to `execute` itself against a CPU. |
| `cpu_design.rs` | **Hardware state.** `Registers` (with `xzr` handling), `Flags`, and `State`. |
| `cpu.rs` | **The CPU.** Owns registers, memory, the call stack, and the program counter, and runs the fetch–execute loop. |
| `tests.rs` | **Benchmarks.** Runs two workloads natively and on the VM, asserts the results match, and reports the slowdown. |
| `main.rs` | **Entry point.** Runs the benchmark suite. |

---

## 🚀 Getting started

### Prerequisites

- Rust **1.66+** (for `std::hint::black_box`)

The suite runs four benchmarks:

| Benchmark | What it computes | Runs |
|-----------|------------------|------|
| Addition, `N = 100` | Sum of `1..=100` | 100 |
| Addition, `N = 1000` | Sum of `1..=1000` | 1000 |
| Pell, `N = 5` | The 5th Pell number | 100 |
| Pell, `N = 12` | The 12th Pell number | 1000 |

Each one asserts that the VM's answer matches the Rust answer, then prints the average time for each and the **gap** (how many times slower the VM is).

---

## 🧠 Example: summing `1..=N`

This is the addition benchmark from `tests.rs`, written as IR:

```rust
let program: Program = vec![
    IRCommands::MoveImm { rd: 0, imm: 0 },                                  // x0 = sum = 0
    IRCommands::MoveImm { rd: 1, imm: 0 },                                  // x1 = i   = 0
    IRCommands::MoveRegImmOp { rd: 1, rn: 1, imm: 1, op: Operation::Add },  // loop: i += 1
    IRCommands::MoveRegRegOp { rd: 0, rn: 0, rm: 1, op: Operation::Add },   //       sum += i
    IRCommands::BranchRegImm { rn: 1, imm: max, cd: Condition::NotEqual, ta: 2 }, // if i != N, loop
    IRCommands::Exit,
];
```

And the same loop as the pseudocode it represents:

```text
x0 = 0
x1 = 0
loop:
    x1 = x1 + 1
    x0 = x0 + x1
    if x1 != N goto loop
halt
```

---

## 📜 Instruction set

All commands are variants of `IRCommands`. Register indices run from `0` to `31`, where `31` is `xzr`.

### Moves

| Command | Fields | Operation |
|---------|--------|-----------|
| `MoveImm` | `rd`, `imm: u64` | `rd ← imm` |
| `MoveReg` | `rd`, `rn` | `rd ← rn` |

### Arithmetic

Each operation comes in two forms. `MoveRegImmOp` takes an immediate as its second operand, and `MoveRegRegOp` takes a second register.

| Command | Fields | Operation |
|---------|--------|-----------|
| `MoveRegImmOp` | `rd`, `rn`, `imm`, `op` | `rd ← rn  op  imm` |
| `MoveRegRegOp` | `rd`, `rn`, `rm`, `op` | `rd ← rn  op  rm` |

The `op` field is one of `Operation::Add`, `Sub`, `Mul`, `Div`, or `Rem`.

### Branches

Branches compare **full 64-bit register values**, and they are unsigned. The `cd` field is one of the `Condition` variants.

| Command | Fields | Taken when |
|---------|--------|------------|
| `Branch` | `ta` | always |
| `BranchRegImm` | `rn`, `imm`, `cd`, `ta` | `rn  cd  imm` holds |
| `BranchRegReg` | `rn`, `rm`, `cd`, `ta` | `rn  cd  rm` holds |

| `Condition` | Meaning |
|-------------|---------|
| `Equal` | `==` |
| `NotEqual` | `!=` |
| `GreaterThan` | `>` |
| `LessThan` | `<` |
| `GreaterThanOrEqual` | `>=` |
| `LessThanOrEqual` | `<=` |

### Calls

| Command | Fields | Operation |
|---------|--------|-----------|
| `Call` | `sb` | Push `pc + 1` onto the call stack, then jump to `sb` |
| `Return` | | Pop the call stack into `pc` (panics if the stack is empty) |

### Control

| Command | Operation |
|---------|-----------|
| `Exit` | Halt the machine |

---

## 🧪 Benchmarks

`tests.rs` checks two things. First, the VM must compute the same answer as Rust, which is enforced by an `assert_eq!`. Second, it measures the cost of interpretation.

Each benchmark runs the workload many times, resets the VM between runs, and averages the timings.

Sample benchmarks from my device's Termux (Redmi 15 5G):

```
== Sum upto 100 across 100 runs ==
Rust time: 84ns | VM time: 1327ns
Gap VM / Rust: 15x.

== Sum upto 1000 across 1000 runs ==
Rust time: 829ns | VM time: 14148ns
Gap VM / Rust: 17x.

== Pell benchmark for 5 across 100 runs ==
Rust time: 17ns | VM time: 161ns
Gap VM / Rust: 9x.

== Pell benchmark for 12 across 1000 runs ==
Rust time: 88ns | VM time: 341ns
Gap VM / Rust: 3x.
```

> 📊 Timings depend on your CPU, compiler version, and power settings. Run `cargo run --release` on your own machine to get numbers that mean something for you.

---

## ⚠️ Known limitations

This is an **experimental learning project**. Some of the gaps below are deliberate and some are not yet built:

- **No memory instructions.** `CPU` allocates a `Vec<u8>` of memory, but no IR command reads or writes it yet.
- **Flags are unused.** `Flags` exists in `cpu_design.rs`, but no IR command sets it. Branches compare registers directly, so the conditions do not go through the NZCV model.
- **Unsigned comparisons only.** Because registers are `u64` and branches compare them directly, `>` and `<` are unsigned. Signed comparisons would need a separate condition.
- **Unchecked arithmetic.** Plain `+`, `-`, and `*` wrap silently in release builds and panic in debug builds. Use `--release` for benchmarks and be aware of this in debug runs.
- **Division by zero panics.** `Div` and `Rem` panic when the divisor is zero.
- **Benchmark asymmetry in Pell.** The Rust baseline calls `pell(max)` inside a loop of `max` iterations, while the VM runs its program once per run. The Rust side therefore does more work than the VM side, which makes the reported gap smaller than the true interpretation cost. Fixing the baseline is a good next step.
- **Single shared stack.** `Call` and `Return` share one stack with no frames, and the `sp` field is unused.
- **No assembler or parser.** Programs are written by hand as `vec![...]`.

---

## 🙏 Philosophy

Everything here is built from primitives. There are no borrowed frameworks and no external crates. The aim is to see exactly what an interpreter costs, and to understand why, by building the machine itself.

---

<div align="center">

*One enum, one loop, one benchmark at a time.*

> ।। ॐ नमः शिवाय ।। 
</div>
