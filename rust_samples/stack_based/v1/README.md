<div align="center">

## FVM Rust Stack V1

### *Push · Pop · Compute · Branch · Locals · Benchmarked against native Rust*

<br/>

![Language](https://img.shields.io/badge/language-Rust-orange?style=for-the-badge&logo=rust&logoColor=white)
![Dependencies](https://img.shields.io/badge/dependencies-zero-success?style=for-the-badge)
![Model](https://img.shields.io/badge/model-stack--based-blueviolet?style=for-the-badge)
![Status](https://img.shields.io/badge/status-experimental-yellow?style=for-the-badge)

<br/>

*ॐ श्री गणेशाय नम · ।। ॐ नमः शिवाय ।।*

</div>

---

## ✨ What is this?

This is a small **stack-based virtual machine** written in pure Rust with **no external crates**. Programs are a list of `Bytecode` instructions. Operands are pushed onto a value stack, operations pop their inputs and push results, and named-by-index local variables hold values between operations.

It is the seventh VM in this Rust series (first in Rust stack series) of learning experiments, and this time the design question is different: **how much does a stack machine cost compared to native code?** The benchmarks in `tests.rs` run the same workloads natively in Rust and on the VM, check that the answers match, and report the slowdown.

What the machine has:

- **A value stack** of signed 64-bit integers (`i64`)
- **Sixteen preallocated local slots**, growing on demand when a higher index is stored
- **Five arithmetic operations** (`Add`, `Sub`, `Mul`, `Div`, `Rem`), each popping two values and pushing one
- **Six comparisons** (`Eq`, `Ne`, `Gt`, `Lt`, `Ge`, `Le`) that push `1` or `0`
- **Unconditional and conditional jumps** on the top of the stack
- **`Exit`** to halt

> 🧭 The bytecode is a plain Rust `enum`, so every instruction is typed, exhaustively matched, and easy to read. It is a natural target for a future compiler.

---

## 🏗️ Architecture

```
┌──────────────────────────────────────────────────────────────┐
│                             VM                               │
│                                                              │
│   ┌──────────────────────────────┐   ┌──────────────────┐    │
│   │       Value stack            │   │   Locals          │   │
│   │       Vec<i64>               │   │   Vec<i64>        │   │
│   │                              │   │   16 at start,    │   │
│   │   top ──▶ [ 7 ]              │   │   grows on store  │   │
│   │           [ 3 ]              │   └──────────────────┘    │
│   │           [ … ]              │                           │
│   └──────────────────────────────┘   ┌──────────────────┐    │
│                                      │  Program counter  │   │
│                                      │  pc : usize       │   │
│                                      └──────────────────┘    │
│                                      ┌──────────────────┐    │
│                                      │  State            │   │
│                                      │  is_running       │   │
│                                      └──────────────────┘    │
└──────────────────────────────────────────────────────────────┘
```

### Execution loop

```mermaid
flowchart LR
    A[Read bytecode at pc] --> B[Run bytecode.execute]
    B --> C{Did it change pc?}
    C -- No --> D[pc += 1]
    C -- Yes --> E[Keep the new pc]
    D --> F{is_running and pc < len?}
    E --> F
    F -- Yes --> A
    F -- No --> G[Halt]
```

Jumps write to `pc` directly, so the loop only advances `pc` when an instruction did not jump. Execution stops on `Exit`, or when `pc` runs past the end of the program.

---

## 📁 Project layout

| File | Role |
|------|------|
| `bytecode.rs` | **The instruction set.** The `Bytecode` enum, its `execute` method, and the `Program` type alias. |
| `vm.rs` | **The machine.** Defines `VM` (stack, locals, program counter, state), `execute_program`, and `reset`. |
| `tests.rs` | **Benchmarks.** Hand-assembled programs for addition and Fibonacci, each checked against native Rust. |
| `main.rs` | **Entry point.** Runs the benchmark suite. |

---

## 🚀 Getting started

### Prerequisites

- Rust **1.66+** (for `std::hint::black_box`)

The tests suite runs four benchmarks:

| Benchmark | What it computes | Runs |
|-----------|------------------|------|
| Addition, `max = 100` | Sum of `1..=100` | 100 |
| Addition, `max = 1000` | Sum of `1..=1000` | 1000 |
| Fibonacci, `index = 10` | `F(10)` | 100 |
| Fibonacci, `index = 25` | `F(25)` | 100 |

Each benchmark asserts that the VM's answer matches the Rust answer, then prints the average time for each side and the **gap** (how many times slower the VM is).

---

## 🧠 Example: summing `1..=N`

This is the addition benchmark from `tests.rs`, written as bytecode:

```text
 0  Push(0)          ┐
 1  StoreLocal(0)    │  sum = 0
 2  Push(N)          │
 3  StoreLocal(1)    ┘  n = N

 4  GetLocal(1)      ┐  loop:
 5  JumpIfFalse(15)  ┘  if n == 0, exit

 6  GetLocal(0)      ┐
 7  GetLocal(1)      │  sum = sum + n
 8  Add              │
 9  StoreLocal(0)    ┘

10  GetLocal(1)      ┐
11  Push(1)          │  n = n - 1
12  Sub              │
13  StoreLocal(1)    ┘  (fall through to Jump)

14  Jump(4)          ◀── loop back

15  GetLocal(0)       ◀── exit: push the result
```

In the benchmark, the exit target is patched after the loop body is emitted, so the placeholder `JumpIfFalse(0)` becomes the real exit address. The final `GetLocal(0)` then pushes the result for the harness to read.

---

## 📜 Instruction set

Binary operations pop `rhs` from the top of the stack, then `lhs` from below it, and push `lhs op rhs`. Comparisons follow the same order and push `1` for true or `0` for false.

### Stack

| Bytecode | Operation |
|----------|-----------|
| `Push(i64)` | Push a constant |

### Arithmetic

| Bytecode | Stack effect | Operation |
|----------|--------------|-----------|
| `Add` | `lhs rhs → lhs + rhs` | Addition |
| `Sub` | `lhs rhs → lhs - rhs` | Subtraction |
| `Mul` | `lhs rhs → lhs * rhs` | Multiplication |
| `Div` | `lhs rhs → lhs / rhs` | Integer division |
| `Rem` | `lhs rhs → lhs % rhs` | Remainder |

### Comparisons

| Bytecode | Pushes `1` when |
|----------|-----------------|
| `Eq` | `lhs == rhs` |
| `Ne` | `lhs != rhs` |
| `Gt` | `lhs > rhs` |
| `Lt` | `lhs < rhs` |
| `Ge` | `lhs >= rhs` |
| `Le` | `lhs <= rhs` |

### Jumps

| Bytecode | Stack effect | Taken when |
|----------|--------------|------------|
| `Jump(addr)` | none | always |
| `JumpIfTrue(addr)` | pops `cond` | `cond == 1` |
| `JumpIfFalse(addr)` | pops `cond` | `cond == 0` |

### Locals

| Bytecode | Operation |
|----------|-----------|
| `StoreLocal(i)` | Pop a value into `local[i]`, growing the locals if `i` is past the end |
| `GetLocal(i)` | Push a copy of `local[i]` |

### Control

| Bytecode | Operation |
|----------|-----------|
| `Exit` | Halt the machine |

---

## 🧪 Benchmarks

Each benchmark runs the VM program many times, calling `reset()` between runs, and averages the timings.

Sample release benchmarks from my device's Termux (Redmi 15 5G):

```
++ Addition Benchmark ++
== Max: 100 | Runs: 100 ==
Total sum:          5050
Native Rust time:   91ns
VM time:            3389ns
Gap (VM / Rust):    37.24x

++ Addition Benchmark ++
== Max: 1000 | Runs: 1000 ==
Total sum:          500500
Native Rust time:   889ns
VM time:            33728ns
Gap (VM / Rust):    37.94x

== Fibonacci Index: 10 | Times: 100 ==
Fib(10) =            55
Rust average time:   5ns.
VM average time:     535ns.
Gap (VM / Rust):     107.00x.

== Fibonacci Index: 25 | Times: 100 ==
Fib(25) =            75025
Rust average time:   14ns.
VM average time:     1398ns.
Gap (VM / Rust):     99.86x.
```

> 📊 Timings depend on your CPU, compiler version, and power settings. Run `cargo run --release` on your own machine.

**Read the gap with care.** The VM timer wraps `reset()` as well as execution. `reset()` clears the stack and zeroes the locals on every run, and the Rust baseline has no equivalent cost. For small workloads, the gap therefore overstates the pure interpretation overhead.

---

## ⚠️ Known limitations

This is an **experimental learning project**, and several gaps are known:

- **Fibonacci is wrong for `index` 0 and 1.** The VM's loop checks `i + 1 > index` before running, so for `index` below 2 it returns `1`, while the Rust `fib` returns `index`. The benchmarks only use 10 and 25, so they do not hit this case.
- **Stack underflow panics.** Operations use `unwrap()` on `pop()`, so an empty stack crashes the machine rather than raising a fault.
- **Unchecked local reads.** `GetLocal` indexes directly, so reading a slot that was never stored panics.
- **Division by zero panics**, as does `Rem` by zero.
- **Unchecked integer arithmetic.** `i64` operations wrap silently in release builds and panic in debug builds.
- **Booleans are integers.** Comparisons push `1` or `0`, and jumps accept only exactly `1` or `0`, so any other value on the stack will not behave as a boolean.
- **Unused `sp` field.** `VM` declares `sp`, but the stack is a `Vec` and nothing uses the field.
- **No function calls.** There is no call or return, so functions must be written inline.
- **Timing includes setup.** The VM benchmark includes `reset()` in its timed region, as described above.
- **Hand-assembled programs.** Programs are built with `push` calls and patched jump addresses. There is no assembler or parser.

## 🙏 Philosophy

Everything here is built from primitives. There are no borrowed frameworks and no external crates. The aim is to see exactly what a stack machine costs, and why, by building one.

---

<div align="center">

*Push, compute, pop, repeat.*

> ।। ॐ नमः शिवाय ।। 
</div>
