<div align="center">

### FVM D Registers V2
*A Tiny VM - Capable of executing Clang compiled freestanding, no stdlib binaries*

![Architecture](https://img.shields.io/badge/Architecture-RISCV32I-blue?style=for-the-badge)
![Tested](https://img.shields.io/badge/Tested_With-Clang-hotpink?style=for-the-badge&logo=llvm)
</div>

### 🌅 What is this?
The second exhibit in our [FVM D Registers Series](../) is a RISC-V based virtual machines & bytecode interpreters that strictly obeys the RV32I instruction encoding format. It supports only the 39 core instruction provided by the base RISC-V 32-bit instruction set architecture.

### ⚓ Killer Features
- **Runs LLVM Binaries:** We wrote C code without `stdlib` and compiled with `ffreestanding` mode via Clang/LLVM. This VM could execute those correctly (meaning, it's basically a virtual RISC-V CPU already).
