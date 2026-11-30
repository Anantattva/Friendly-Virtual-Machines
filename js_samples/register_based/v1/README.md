<div align="center">

## FVM JS Registers V1

### *31 BigInt registers · NZCV flags · Hand-assembled programs · Benchmarked against plain JS*

<br/>

![Language](https://img.shields.io/badge/language-JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)
![Runtime](https://img.shields.io/badge/runtime-Node.js-339933?style=for-the-badge&logo=node.js&logoColor=white)
![Dependencies](https://img.shields.io/badge/dependencies-zero-success?style=for-the-badge)
![Status](https://img.shields.io/badge/status-experimental-yellow?style=for-the-badge)

<br/>

*।। ॐ नमः शिवाय ।।*

</div>

---

## ✨ What is this?

This is a **register-based virtual machine written in plain JavaScript**, with **no dependencies**. It has 31 general-purpose 64-bit registers, a hardwired zero register, and the four condition flags (`N`, `Z`, `C`, `V`) that ARM64 uses. Programs are arrays of instruction objects, and the CPU executes them one at a time.

It is the JavaScript port of the earlier Rust experiments, and it answers the same question: **how much does interpretation cost compared to running the same logic natively?** Each benchmark in `tests.js` solves a real problem on the VM and in ordinary JavaScript, checks that the answers match, and reports the slowdown.

What the machine has:

- **31 registers** (`x0`–`x30`), stored as `BigUint64Array`, so values are 64-bit unsigned with wrap-around
- **A zero register** (`x31`, also called `xzr`) that always reads as `0` and ignores writes
- **NZCV flags**, set by compare instructions using ARM's subtraction rules
- **Arithmetic** (`Add`, `Sub`, `Mul`, `Div`, `Rem`) in register–immediate and register–register forms
- **Six conditional branches** (`Beq`, `Bne`, `Blt`, `Ble`, `Bgt`, `Bge`), plus the unconditional `B`
- **Byte memory** allocated at construction time (see [Known limitations](#%EF%B8%8F-known-limitations))

> 🧭 Every instruction is a small class with an `execute(cpu)` method and a static `hex()` opcode, so the ISA reads like a spec.

---

## 🏗️ Architecture

```
┌────────────────────────────────────────────────────────────────┐
│                             CPU                                │
│                                                                │
│   ┌────────────────────────────────┐   ┌──────────────────┐    │
│   │         Registers              │   │      Flags       │    │
│   │   x : BigUint64Array(31)       │   │   N  Z  C  V     │    │
│   │   read(31) always returns 0n   │   │   booleans       │    │
│   └────────────────────────────────┘   └──────────────────┘    │
│                                                                │
│   ┌────────────────────────────────┐   ┌──────────────────┐    │
│   │         Memory                 │   │     State        │    │
│   │   Uint8Array(size)             │   │   isRunning      │    │
│   └────────────────────────────────┘   └──────────────────┘    │
│                                                                │
│   pc : number        sp : BigInt → number (see limitations)    │
└────────────────────────────────────────────────────────────────┘
```

### Execution loop

```mermaid
flowchart LR
    A[Read program at pc] --> B[Call instruction.execute]
    B --> C{Did it change pc?}
    C -- No --> D[pc++]
    C -- Yes --> E[Keep the new pc]
    D --> F{isRunning and pc < length?}
    E --> F
    F -- Yes --> A
    F -- No --> G[Halt]
```

Branches write to `pc` directly, so the loop only advances `pc` when an instruction did not jump. Execution stops on `Exit`, or when `pc` runs past the end of the program.

---

## 📁 Project layout

| File | Role |
|------|------|
| `isa.js` | **The instruction set.** One class per instruction, each with `execute(cpu)`, a static `run(cpu, …)` helper, and a static `hex()` opcode. |
| `cpu.js` | **The CPU.** Owns memory, registers, flags, `pc`, `sp`, and state, and runs `executeProgram`. |
| `state.js` | **Hardware state.** `Registers` (with the zero register), `Flags`, and `State`. |
| `tests.js` | **Benchmarks.** Addition, Collatz, and prime-sum workloads, each checked against a plain JavaScript baseline. |
| `source.js` | **Entry point.** Calls `runTests()`. |

---

## 🚀 Getting started

### Prerequisites

- **Node.js 16+** (for `BigInt` and `BigUint64Array`). Tested on Node 22.

### Run it

The files use ES module `import` syntax, so add a `package.json` with `"type": "module"` next to them, then run:

```bash
echo '{ "type": "module" }' > package.json
node source.js
```

> ⏱️ The full suite runs 12 benchmarks. Expect it to take a while, since the larger prime and addition workloads repeat many times.

---

## 🧠 Example: summing `1..=N`

This is the addition benchmark from `tests.js`, written as instructions:

```js
const program = [
  new ISA.Movi(0, 0),    // x0 = sum = 0
  new ISA.Movi(1, max),  // x1 = N
  new ISA.Movi(2, 0),    // x2 = i   = 0

  new ISA.Addi(2, 2, 1), // loop: i += 1
  new ISA.Addr(0, 0, 2), //       sum += i
  new ISA.Cmpr(1, 2),    //       compare N with i
  new ISA.Bne(3),        //       if i != N, loop

  new ISA.Exit(),
];
```

The same loop as pseudocode:

```text
x0 = 0
x1 = N
x2 = 0
loop:
    x2 = x2 + 1
    x0 = x0 + x2
    flags = compare(x1, x2)
    if x1 != x2 goto loop
halt
```

---

## 📜 Instruction set

Opcodes are the values returned by each class's `hex()`. They are metadata only: nothing encodes or decodes them yet.

### Moves and exit

| Instruction | Opcode | Operation |
|-------------|:------:|-----------|
| `Exit` | `0x00` | Halt the machine |
| `Movi(rd, imm)` | `0x01` | `rd ← imm` |
| `Movr(rd, rn)` | `0x02` | `rd ← rn` |

### Arithmetic

| Instruction | Opcode | Operation |
|-------------|:------:|-----------|
| `Addi(rd, rn, imm)` | `0x03` | `rd ← rn + imm` |
| `Addr(rd, rn, rm)` | `0x04` | `rd ← rn + rm` |
| `Subi(rd, rn, imm)` | `0x05` | `rd ← rn − imm` |
| `Subr(rd, rn, rm)` | `0x06` | `rd ← rn − rm` |
| `Muli(rd, rn, imm)` | `0x07` | `rd ← rn × imm` |
| `Mulr(rd, rn, rm)` | `0x08` | `rd ← rn × rm` ⚠️ see known issues |
| `Divi(rd, rn, imm)` | `0x09` | `rd ← rn ÷ imm` |
| `Divr(rd, rn, rm)` | `0x0A` | `rd ← rn ÷ rm` |
| `Remi(rd, rn, imm)` | `0x0B` | `rd ← rn mod imm` |
| `Remr(rd, rn, rm)` | `0x0C` | `rd ← rn mod rm` |

### Compare

Compare instructions compute `a − b`, throw the result away, and set the flags:

| Instruction | Opcode | Compares |
|-------------|:------:|----------|
| `Cmpi(rn, imm)` | `0x0D` | `rn` with `imm` |
| `Cmpr(rn, rm)` | `0x0E` | `rn` with `rm` |

### Branches

| Instruction | Opcode | Taken when |
|-------------|:------:|------------|
| `B(target)` | `0x0F` | always |
| `Beq(target)` | `0x10` | `Z` |
| `Bne(target)` | `0x11` | `!Z` |
| `Blt(target)` | `0x12` | `N ≠ V` (signed less than) |
| `Ble(target)` | `0x13` | `Z` or `N ≠ V` (signed less or equal) |
| `Bgt(target)` | `0x14` | `!Z` and `N = V` (signed greater than) |
| `Bge(target)` | `0x15` | `N = V` (signed greater or equal) |

### Calls ⚠️

| Instruction | Opcode | Intended operation |
|-------------|:------:|--------------------|
| `Bl(target)` | `0x16` | Save the return address in `sp`, then jump |
| `Ret()` | `0x17` | Jump to the address in `sp` |

These two do not work correctly yet. See [Known limitations](#%EF%B8%8F-known-limitations).

---

## 🚩 Flags

`Cmpi` and `Cmpr` follow ARM's subtraction rules:

| Flag | Set when |
|:----:|----------|
| **N** | The difference's top bit is 1 |
| **Z** | The difference is 0 |
| **C** | `a ≥ b` as unsigned values (no borrow) |
| **V** | Signed overflow occurred during the subtraction |

Signed branches compare `N` and `V`, so `Blt` and `Bge` give correct results even when the subtraction wraps. Only the compare instructions update flags. Arithmetic instructions leave them alone.

---

## 🧪 Benchmarks

`tests.js` contains three workloads. Each one checks that the VM's answer matches the JavaScript baseline (using `console.assert`), then reports timings:

| Workload | Parameters run by `runTests()` |
|----------|--------------------------------|
| **Addition** | `max` = 100, 200, 2000, 3500 |
| **Collatz steps** | `num` = 5, 25, 70, 101 |
| **Prime sum** | `index` = 10, 25, 50, 100 (sum of the first N primes) |

Sample benchmarks from my device's Termux (Redmi 15 5G):

**Node**
```
++ || Addition Test || ++
== Max: 100 | Times: 1 ==
Sum: 5050
JS time:         15157ns.
VM time:         917083ns.
Gap (VM / JS):   61x.

++ || Addition Test || ++
== Max: 200 | Times: 100 ==
Sum: 20100
JS time:         6416ns.
VM time:         270440ns.
Gap (VM / JS):   42x.

++ || Addition Test || ++
== Max: 2000 | Times: 100 ==
Sum: 2001000
JS time:         7629ns.
VM time:         522604ns.
Gap (VM / JS):   69x.

++ || Addition Test || ++
== Max: 3500 | Times: 250 ==
Sum: 6126750
JS time:         2786ns.
VM time:         749583ns.
Gap (VM / JS):   269x.

++ || Collatz Test || ++
== Number: 5 | Times: 1 ==
Steps: 5
JS time:         123333ns.
VM time:         417188ns.
Gap (VM / JS):   3x.

++ || Collatz Test || ++
== Number: 25 | Times: 100 ==
Steps: 23
JS time:         1629.69ns.
VM time:         27930.71ns.
Gap (VM / JS):   17x.

++ || Collatz Test || ++
== Number: 70 | Times: 100 ==
Steps: 14
JS time:         97.92ns.
VM time:         10667.7ns.
Gap (VM / JS):   109x.

++ || Collatz Test || ++
== Number: 101 | Times: 250 ==
Steps: 25
JS time:         93.332ns.
VM time:         19257.492ns.
Gap (VM / JS):   206x.

++ || Prime Sum Test || ++
== Index: 10 | Times: 1 ==
Sum: 129
JS time:         277552ns.
VM time:         401979ns.
Gap (VM / JS):   1x.

++ || Prime Sum Test || ++
== Index: 25 | Times: 100 ==
Sum: 1060
JS time:         25147.4ns.
VM time:         361983.28ns.
Gap (VM / JS):   14x.

++ || Prime Sum Test || ++
== Index: 50 | Times: 100 ==
Sum: 5117
JS time:         9757.82ns.
VM time:         1265655.21ns.
Gap (VM / JS):   130x.

++ || Prime Sum Test || ++
== Index: 100 | Times: 250 ==
Sum: 24133
JS time:         40347.084ns.
VM time:         5671841.66ns.
Gap (VM / JS):   141x.
```

**Bun**
```
++ || Addition Test || ++
== Max: 100 | Times: 1 ==
Sum: 5050
JS time:         10990ns.
VM time:         1320157ns.
Gap (VM / JS):   120x.

++ || Addition Test || ++
== Max: 200 | Times: 100 ==
Sum: 20100
JS time:         18646ns.
VM time:         441865ns.
Gap (VM / JS):   24x.

++ || Addition Test || ++
== Max: 2000 | Times: 100 ==
Sum: 2001000
JS time:         9278ns.
VM time:         1055106ns.
Gap (VM / JS):   114x.

++ || Addition Test || ++
== Max: 3500 | Times: 250 ==
Sum: 6126750
JS time:         8853ns.
VM time:         1639676ns.
Gap (VM / JS):   185x.

++ || Collatz Test || ++
== Number: 5 | Times: 1 ==
Steps: 5
JS time:         109219ns.
VM time:         499271ns.
Gap (VM / JS):   5x.

++ || Collatz Test || ++
== Number: 25 | Times: 100 ==
Steps: 23
JS time:         2724.48ns.
VM time:         43248.98ns.
Gap (VM / JS):   16x.

++ || Collatz Test || ++
== Number: 70 | Times: 100 ==
Steps: 14
JS time:         151.04ns.
VM time:         14007.75ns.
Gap (VM / JS):   93x.

++ || Collatz Test || ++
== Number: 101 | Times: 250 ==
Steps: 25
JS time:         427.084ns.
VM time:         21644.184ns.
Gap (VM / JS):   51x.

++ || Prime Sum Test || ++
== Index: 10 | Times: 1 ==
Sum: 129
JS time:         126302ns.
VM time:         229375ns.
Gap (VM / JS):   2x.

++ || Prime Sum Test || ++
== Index: 25 | Times: 100 ==
Sum: 1060
JS time:         16982.29ns.
VM time:         543417.75ns.
Gap (VM / JS):   32x.

++ || Prime Sum Test || ++
== Index: 50 | Times: 100 ==
Sum: 5117
JS time:         10302.09ns.
VM time:         2151832.27ns.
Gap (VM / JS):   209x.

++ || Prime Sum Test || ++
== Index: 100 | Times: 250 ==
Sum: 24133
JS time:         39631.252ns.
VM time:         9808383.116ns.
Gap (VM / JS):   247x.
```

> 📊 **Read the gaps with care.** The runs show extreme variance due to GC pauses, runtime overhead & JIT interferences. Treat any single number as noisy, and run the suite several times before drawing conclusions.

---

## ⚠️ Known limitations

This is an **experimental learning project**, and several problems are known. The first two were confirmed by running the code.

- **`sp` changes type.** The constructor sets it to `BigInt(0)`, `reset()` sets it to the number `0`, and `Bl` stores a number. Mixing the two causes trouble if `sp` is ever used in arithmetic with BigInts.
- **Division by zero throws.** `Divi` and `Divr` raise a `RangeError` when the divisor is zero.
- **Memory is never used.** The `Uint8Array` exists, but no instruction loads or stores to it.
- **Overflow wraps silently.** Register arithmetic wraps at 2⁶⁴ with no warning, while the JavaScript baselines use ordinary numbers and can lose precision on very large sums.
- **Assertions only log.** `console.assert` prints a message on a mismatch but does not stop the run, so check the output for `Assertion failed`.
- **No assembler or parser.** Programs are written as arrays of constructor calls, with jump targets computed by hand.

---

## 🙏 Philosophy

Everything here is built from primitives. There are no libraries, no frameworks, and no hidden runtime tricks beyond the language itself. The aim is to see exactly what a register machine costs, and why, by building one.

---

<div align="center">

*Registers in, flags out, one instruction at a time.*

> ।। ॐ नमः शिवाय ।। 
</div>
