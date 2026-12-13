<div align="center">

## 🗻 FVM D Registers V3 🗻
![Architecture](https://img.shields.io/badge/Architecture-RISCV_Inspired-purple?style=for-the-badge&logo=riscv)
![Karma](https://img.shields.io/badge/Karma-Learning-01D0AD?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Experimental-hotpink?style=for-the-badge)

> *ॐ श्री गणेशाय नमः* | *ॐ नमः शिवाय*

</div>

### 🌿 What is this?

The third exhibit in our D register based samples of FVM series.
Moving beyond basic arithmetic & comparisons - this version aims to display how i/o, miniature virtual operating system, heap management & kernel calls look like at interpreter level.

### 🍁 Killer Features
- **Function Pointer Dispatch Table:** True *O(1)* complexity. Since D doesn't support GCC style computed gotos, this is the next fastest alternative for maximum interpreter throughput.
- **I/O Ecalls:** The OS & VM supports 4 environmental or system calls — for heap allocation, free memory, output & input.
- **C-Style Heap Management:** The OS provides a `malloc` style `awakeSpace` ecall with ID `0x01` that takes the `requestedSpace` as argument, scans the available heap, tracks & allocates chunks and returns back with the start pointer to the chunk. Likewise, it has `free` style `emptySpace` ecall with ID `0x02` that takes the start pointer as argument, scans the internal `occupiedSpace` data structure and cleans the chunk if the pointer is valid (or else crash with error message - catching pointer invalidation & double-free bugs explicitly).
- **Hardwired Backtrace Debugs:** D language provides `debug` idiom where the following line or block is compiled only during debug builds and omitted during release builds. It helps provide clear diagnostics & trace back the execution path at every call site to hunt the bug or runtime error.

### 🛰 Virtual Operating System
The virtual system talks to our `virtual OS` that orchestrates the memory management unit, registers, program loading & execution.
> *The virtual OS is the soul of this project actually and also provides the mechanism for gorgeous `ecalls` design.*

### 🧩 VM Architecture
The virtual machines uses a risc-style design with fixed length instructions & features about 20 instructions.
- **32-Bit Width:** Each instruction is strictly 4 bytes wide.
- **No Decoding:** Unlike the [Rust Registers V1](../../../rust_samples/register_based/v1) that combines bytes into one u32 - adding runtime decoding overhead. This VM takes in raw precoded bytes as program — loads them into `RAM` memory and executes directly via the `PC` program counter direction.
- **3 Flags:** It has 3 flags for decisions & branching (very simple, not ARM-like complex) — `equalFlag`, `greaterThanFlag` & `lessThanFlag`.
- **Calling Convention:** It features 32 registers of 64-bit size that obeys the following calling convention (very riscv like, but not exact):
  - **x0:** zero register
  - **x1:** return address
  - **x2:** stack pointer
  - **x3:** global pointer
  - **x4:** thread pointer
  - **x5:** frame pointer
  - **x6 - x12 (t0 - t6):** temporaries
  - **x13 - x20 (a0 - a7):** function arguments & return values
  - **x21 - x31 (s0 - s10):** saved values
 
### 🚟 Project Structure
```
v3
- dub.sdl
- source
  - main.d           // entry point
  - os.d             // virtual os
  - isa.d            // bytecode commands
  - ecallhandlers.d  // individual ecalls
  - test.d           // tests with benchmarks
```

> *Check each file for detailed comments & notes on design choices.*

### 🚀 Test & Benchmarks
You can run this directly with dub as follows:
```bash
# for debug mode (beware, dumps every call site backtrace metadata)
dub run
# or for release mode (clean)
dun run -b release
```

Benchmarks from Termux Android look like (Redmi 15 5G, Snapdragon 6S Gen 3):
```bash
++ Running Our OS's First Test Suite ++
++ AwakeSpace | SysWrite Test ++
Hello World!
Hello World!
++ Benchmarks ++
Native D Time:  1900ns
OS Time:        45700ns
Gap (OS / D):   24.052632x

++ AwakeSpace | SysWrite Test ++
This is FVM's D Virtual OS!
This is FVM's D Virtual OS!
++ Benchmarks ++
Native D Time:  1800ns
OS Time:        39600ns
Gap (OS / D):   22.000000x

++ AwakeSpace | SysWrite | Free Test ++
This text you see will be printed & freed immediately!
This text you see will be printed & freed immediately!
++ Benchmarks ++
Native D Time:  2400ns
OS Time:        33900ns
Gap (OS / D):   14.125000x

++ AwakeSpace | SysWrite | SysRead | EmptySpace Test ++
Please enter your name:
Karan
Hello Karan
Please enter your name:
Karan
Hello Karan
++ Benchmarks ++
Native D Time:  914772900ns
OS Time:        1315501000ns
Gap (OS / D):   1.438063x
```

### 🌅 Philosophy
<div align="center">

Made with primitives with zero dependencies. Meant to serve one's programming journey, elevate skills & systems building intuition.
  
> *।। ॐ नमः शिवाय ।।*

</div>
