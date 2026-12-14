<div align="center">

### FVM D Registers V2
*A Tiny VM - Capable of executing Clang compiled freestanding, no stdlib binaries*

![Architecture](https://img.shields.io/badge/Architecture-RISCV32I-blue?style=for-the-badge&logo=risc-v)
![Tested](https://img.shields.io/badge/Tested_With-Clang-hotpink?style=for-the-badge&logo=llvm)
</div>

### 🌅 What is this?
The second exhibit in our [FVM D Registers Series](../) is a RISC-V based virtual machines & bytecode interpreters that strictly obeys the RV32I instruction encoding format. It supports only the 39 core instruction provided by the base RISC-V 32-bit instruction set architecture.

### ⚓ Killer Features
- **Complete Base ISA Support:** It supports all 39 instructions provided by the *RISC-V 32-bit Base Integer* set architecture, with hardware accurate bit-field encoding, extraction & sign-extensions.
- **Runs LLVM Binaries:** We wrote C code without `stdlib` and compiled with `ffreestanding` mode via Clang/LLVM. This VM could execute those correctly (meaning, it's basically a virtual RISC-V CPU already).

### Clang Compilation
We provided the compiled binaries here already. The following is a reference for the compilation commands & flags used:
```bash
clang --target=riscv32-unknown-elf -march=rv32im -mabi=ilp32 -O0 -ffreestanding -fno-pic -ffunction-sections -nostdlib -Wl,-T,linker.ld collatz.c -o collatz.elf
llvm-objcopy -O binary collatz.elf collatz.bin

clang --target=riscv32-unknown-elf -march=rv32i -mabi=ilp32 -O0 -ffreestanding -fno-pic -c add_test.c -o add_test.o
llvm-objcopy -O binary -j .text add_test.o add_test.bin
```
- **Target Flag:** `--target=riscv32-unknown-elf` tells to compile into RISC-V 32-bit ISA; unknown tells assume bare-metal, no OS & libc; elf tells to produce a elf binary.
- **Architecture Flag:** `-march=rv32i` tells to compile into RISC-V32 ISA while `-march=rv32im` tells to compile into RISC-V 32I + M multiply extensions ISA.
- **ABI Flag:** `-mabi=ilp32`sets the standard RV321 calling convention & 32-bit data & pointer sizes.
- **Freestanding Flag:** `-ffreestanding` tells to assume bare-metal / no host OS.
- **No stdlib Flag:** `-nostdlib` tells to assume no underlying C functions or libraries.
- **Linker Flags:** `-ffunction-sections` tells to place each function into its own `.text.<.fn>` section. `-Wl, -T, linker.ld` is used when we want to link a custom helper linker script.
- **Optimization Flag:** `-O0` is just no optimization flag.

> @note:
> Gemini AI was used greatly in implementing & getting these compiler flags correct.

### 🎓 References
The PDF provided here was used as the reference material for writing this VM: [RISCV CARD pdf](https://www.google.com/url?opi=89978449&q=https://www.cs.sfu.ca/~ashriram/Courses/CS295/assets/notebooks/RISCV/RISCV_CARD.pdf&sa=U&ved=2ahUKEwib4vON_9KYAxVQUWwGHRD_A_UQFnoECBQQAQ&usg=AOvVaw3Ku5r9hxurLgrqr0nF7SoF)

### 🏵 Design
- **4 Byte Instructions:** As with any RISC ISA, this too uses uniformly 32-bit sized instructions.
- **D SumTypes:** Utilizes algebraic data types & sumtypes provided by D `std.sumtype` libraries.
- **Unoptimized Design:** Correctness & safety was prioritized for this VM. As a result, it goes through heavy type-checking, bit-field extraction + checking phases during execution.
- **Sign Extension:** Great emphasis was placed on getting right signed-ness of RISC-V architecture.
- **Core 6 Types Implemented:** RISC-V provides 6 formats for encoding instructions: `R, I, S, B, U, J`. And each was carefully handled & implemented as per the reference.

<div align="center">

> Made with dedication & discipline. May our codes be safe, elegant & fast. May our minds be pure & lives happy.

> *।। ॐ नमः शिवाय ।।*

</div>
