<div align="center">

## 🗻 FVM D Registers V3 🗻
*The First VM of the FVM Series with Dual Execution Style Support*

![Architecture](https://img.shields.io/badge/Architecture-RISCV_Inspired-purple?style=for-the-badge&logo=riscv)
![Karma](https://img.shields.io/badge/Karma-Learning-01D0AD?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Experimental-hotpink?style=for-the-badge)

> *ॐ श्री गणेशाय नमः* | *ॐ नमः शिवाय*

</div>

### 🌿 What is this?

The third exhibit in our D register based samples of FVM series.
Moving beyond basic arithmetic & comparisons - this version aims to display how i/o, miniature virtual operating system, heap management & kernel calls look like at interpreter level.

> Provides 2 execution engines:
> - Function Pointer Dispatch Table
> - Switch Table

### 🍁 Killer Features
- **Dual Engine Support:** Both yield *O(1)* time. Since D doesn't support GCC style computed gotos, these 2 are the next fastest alternative for maximum interpreter throughput.
- **Debate Ended:** One can know & test which among the 2 are faster.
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
Hello World!                        Hello World!
Hello World!                        ++ Benchmarks ++                    Native D Time:       1300ns
OS FPDT Time:        30900ns
OS Switch Time:      4900ns
Gap (OS FPDT / D):   23.769231x                                         Gap (OS Switch / D): 3.769231x      
++ AwakeSpace | SysWrite Test ++
This is FVM's D Virtual OS!
This is FVM's D Virtual OS!         This is FVM's D Virtual OS!         ++ Benchmarks ++                    Native D Time:       1300ns
OS FPDT Time:        26700ns        OS Switch Time:      4500ns
Gap (OS FPDT / D):   20.538462x     
Gap (OS Switch / D): 3.461538x

++ AwakeSpace | SysWrite | Free Test ++
This text you see will be printed & freed immediately!
This text you see will be printed & freed immediately!
This text you see will be printed & freed immediately!
++ Benchmarks ++
Native D Time:       1100ns
OS FPDT Time:        35000ns
OS Switch Time:      4800ns
Gap (OS FPDT / D):   31.818182x
                                    Gap (OS Switch / D): 4.363636x                                          ++ AwakeSpace | SysWrite | SysRead | EmptySpace Test ++
Please enter your name:
Karan
Hello Karan
Please enter your name:
Karan
Hello Karan
Please enter your name:
Karan
Hello Karan
++ Benchmarks ++
Native D Time:       788118300ns
OS FPDT Time:        1227439100ns
OS Switch Time:      920747200ns
Gap (OS FPDT / D):   1.557430x

Gap (OS Switch / D): 1.168286x
```

### 🌅 Philosophy
<div align="center">

Made with fundamentals & zero dependencies. Meant to serve one's programming journey, elevate skills & systems building intuition.
  
> *।। ॐ नमः शिवाय ।।*

</div>
