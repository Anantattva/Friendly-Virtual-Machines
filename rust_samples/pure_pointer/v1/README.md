<div align="center">

## FVM Rust Pure Pointer V1

### *Typed memory slots · Pointer-style IR · No registers · Benchmarked against native Rust*

<br/>

![Language](https://img.shields.io/badge/language-Rust-orange?style=for-the-badge&logo=rust&logoColor=white)
![Dependencies](https://img.shields.io/badge/dependencies-zero-success?style=for-the-badge)
![Model](https://img.shields.io/badge/model-memory--to--memory-blueviolet?style=for-the-badge)
![Status](https://img.shields.io/badge/status-experimental-yellow?style=for-the-badge)

<br/>

*।। ॐ नमः शिवाय ।।*

</div>

---

## ✨ What is this?

This is a small **virtual machine with no registers**, written in pure Rust with **no external crates**. Every value lives in memory. Instructions read and write memory slots directly, so the machine never has to shuffle values through a register file first.

The project is an experiment in one design question: **what does it cost to skip registers entirely?** It is the sixth VM in a series of learning experiments, and each benchmark in `tests.rs` compares the machine against the same work done natively in Rust.

What the machine has:

- **Two typed memory banks**, one of `u64` and one of `f64`, each of fixed size and addressed by slot index
- **Typed values** (`Value::U64` / `Value::F64`) for immediates, so a literal always matches the slot it lands in
- **Five operations** (`Add`, `Sub`, `Mul`, `Div`, `Rem`), each in immediate and slot–slot form
- **Six conditional branches** (`Eq`, `Ne`, `Gt`, `Lt`, `Ge`, `Le`) on either an immediate or a slot
- **Unconditional jumps** and an `Exit` command

> 🧭 The IR is intentionally small and explicit. Every command names its operands and their types, which makes it a clear target for a future compiler frontend.

---

## 🏗️ Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│                               CPU                                │
│                                                                  │
│   ┌──────────────────────────────┐   ┌───────────────────────┐   │
│   │            Memory            │   │         State         │   │
│   │                              │   │                       │   │
│   │   u64 : Vec<u64>  [slot 0…]  │   │   is_running : bool   │   │
│   │   f64 : Vec<f64>  [slot 0…]  │   └───────────────────────┘   │
│   │                              │                               │
│   │   Two independent banks.     │   ┌───────────────────────┐   │
│   │   Slot 3 in u64 is not       │   │    Program counter    │   │
│   │   slot 3 in f64.             │   │    pc : usize         │   │
│   └──────────────────────────────┘   └───────────────────────┘   │
└──────────────────────────────────────────────────────────────────┘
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

Jumps write to `pc` directly, so the loop only advances `pc` when a command did not jump. Execution stops on `Exit`, or when `pc` runs past the end of the program.

---

## 📁 Project layout

| File | Role |
|------|------|
| `ir.rs` | **The IR.** The `IR` enum, plus the `Value`, `TypeTag`, `Operation`, and `Condition` types it uses. Each variant knows how to `execute` itself against the CPU. |
| `cpu.rs` | **The CPU.** Defines `Memory` (the two typed banks), `State`, and the `CPU` struct, and runs the fetch–execute loop. |
| `tests.rs` | **Benchmarks.** Runs two workloads natively and on the VM, asserts the results match, and reports the slowdown. |
| `main.rs` | **Entry point.** Runs the benchmark suite. |

---

## 🚀 Getting started

### Prerequisites

- Rust **1.66+** (for `std::hint::black_box`)

The suite runs six benchmarks:

| Benchmark | What it computes | Runs |
|-----------|------------------|------|
| Addition, `max = 100` | Sum of `1..=100` | 100 |
| Addition, `max = 100` | Sum of `1..=100` | 1000 |
| Addition, `max = 1000` | Sum of `1..=1000` | 1000 |
| Fibonacci, `index = 3` | `F(3)` | 10 |
| Fibonacci, `index = 10` | `F(10)` | 100 |
| Fibonacci, `index = 25` | `F(25)` | 1000 |

Each benchmark asserts that the VM's answer matches the Rust answer, then prints the average time for each side and the **gap** (how many times slower the VM is).

---

## 🧠 Example: summing `1..=N`

This is the addition benchmark from `tests.rs`, written as IR:

```rust
let program: Program = vec![
    IR::Movv { ptrd: 0, val: Value::U64(0) },                 // slot 0 = sum = 0
    IR::Movv { ptrd: 1, val: Value::U64(0) },                 // slot 1 = i   = 0

    IR::Calcv { ptrd: 1, ptrm: 1, val: Value::U64(1), op: Operation::Add }, // loop: i += 1
    IR::Calcp { ptrd: 0, ptrm: 0, ptrn: 1, dtype: TypeTag::U64, op: Operation::Add }, //  sum += i

    IR::Bcv { ta: 2, ptrm: 1, val: Value::U64(max), cd: Condition::Ne },  // if i != max, loop
    IR::Exit,
];
```

The same loop as pseudocode:

```text
sum = 0
i   = 0
loop:
    i   = i + 1
    sum = sum + i
    if i != N goto loop
halt
```

---

## 📜 Instruction set

All commands are variants of `IR`. The `ptr*` fields are **slot indices** into the memory bank selected by the command's type.

### Moves

| Command | Fields | Operation |
|---------|--------|-----------|
| `Movv` | `ptrd`, `val: Value` | `mem[ptrd] ← val` |
| `Movp` | `ptrd`, `ptrm`, `dtype: TypeTag` | `mem[ptrd] ← mem[ptrm]` |

### Arithmetic

| Command | Fields | Operation |
|---------|--------|-----------|
| `Calcv` | `ptrd`, `ptrm`, `val: Value`, `op` | `mem[ptrd] ← mem[ptrm]  op  val` |
| `Calcp` | `ptrd`, `ptrm`, `ptrn`, `dtype`, `op` | `mem[ptrd] ← mem[ptrm]  op  mem[ptrn]` |

`op` is one of `Operation::Add`, `Sub`, `Mul`, `Div`, or `Rem`. `dtype` and `Value` decide which bank is read and written.

### Branches

| Command | Fields | Taken when |
|---------|--------|------------|
| `B` | `ta` | always |
| `Bcv` | `ta`, `ptrm`, `val: Value`, `cd` | `mem[ptrm]  cd  val` holds |
| `Bcp` | `ta`, `ptrm`, `ptrn`, `dtype`, `cd` | `mem[ptrm]  cd  mem[ptrn]` holds |

`cd` is one of `Condition::Eq`, `Ne`, `Gt`, `Lt`, `Ge`, or `Le`. Comparisons use the native ordering of the chosen type, so `u64` comparisons are unsigned and `f64` comparisons follow IEEE rules.

### Control

| Command | Operation |
|---------|-----------|
| `Exit` | Halt the machine |

---

## 🧪 Benchmarks

Each benchmark checks two things. The VM must produce the same answer as Rust (enforced by `assert_eq!`), and the timings show what interpretation costs.

Sample release benchmarks from my Termux (Redmi 15 5G):

```
++ Addition Benchmark ++
== Max: 100 | Runs: 100 ==
Total sum:          5050
Native Rust time:   88ns
VM time:            1120ns
Gap (VM / Rust):    12.73x

++ Addition Benchmark ++
== Max: 100 | Runs: 1000 ==
Total sum:          5050
Native Rust time:   86ns
VM time:            1131ns
Gap (VM / Rust):    13.15x

++ Addition Benchmark ++
== Max: 1000 | Runs: 1000 ==
Total sum:          500500
Native Rust time:   868ns
VM time:            10172ns
Gap (VM / Rust):    11.72x

== Fibonacci Index: 3 | Times: 10 ==
Fib(3) = 2
Rust average time: 5ns.
VM average time: 317ns.
Gap (VM / Rust): 63.4x.

== Fibonacci Index: 10 | Times: 100 ==
Fib(10) = 55
Rust average time: 5ns.
VM average time: 292ns.
Gap (VM / Rust): 58.4x.

== Fibonacci Index: 25 | Times: 1000 ==
Fib(25) = 75025
Rust average time: 13ns.
VM average time: 586ns.
Gap (VM / Rust): 45.076923x.
```

> 📊 Timings depend on your CPU, compiler version, and power settings. Run `cargo run --release` on your own machine.

**Read the gap with care.** The VM timer wraps `reset()` as well as execution, so each VM run includes zeroing both memory banks. The Rust baseline has no matching setup cost. The reported gap therefore overstates the pure interpretation overhead for small workloads.

---

## ⚠️ Known limitations

This is an **experimental learning project**, and some of its gaps are deliberate:

- **Two separate banks.** Slot `3` in the `u64` bank and slot `3` in the `f64` bank are different values. Programs must keep track of which bank each slot belongs to.
- **Fixed memory size.** Both banks are allocated once at construction. Any out-of-range slot index panics.
- **No control flow beyond jumps.** There is no call or return, so functions must be written inline.
- **Unchecked integer arithmetic.** Plain `+`, `-`, and `*` wrap silently in release builds and panic in debug builds. For example, `F(94)` is the first Fibonacci number that overflows `u64`.
- **Integer division by zero panics.** Float `Div` and `Rem` by zero follow IEEE rules and produce infinity or NaN instead.
- **Timing includes setup.** As described above, the VM benchmark includes `reset()` in its timed region.
- **Hand-written programs.** Programs are `vec![...]` literals. There is no assembler or parser.

---

## 🙏 Philosophy

Everything here is built from primitives. There are no borrowed frameworks and no external crates. The aim is to see exactly what a register-less design costs, and why, by building it.

---

<div align="center">

*Memory in, memory out, one command at a time.*

> ।। ॐ नमः शिवाय ।। 
</div>
