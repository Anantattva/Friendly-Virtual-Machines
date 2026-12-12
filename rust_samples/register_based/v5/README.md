<div align="center">
  
## 🌠 FVM Rust Registers V5 🌠

![Rust](https://img.shields.io/badge/Language-Rust-orange?style=for-the-badge&logo=rust)
![Bytecode](https://img.shields.io/badge/Bytecode-ADTs-red?style=for-the-badge)
![Karma](https://img.shields.io/badge/Karma-Learning-Purple?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Experimental-00B0FF?style=for-the-badge)
</div>

### ✨ What is this?

This is the fifth sample in our series of [Rust Register-based VMs](../). Like all previous 4, it is too inspired from ARM64 architecture, but differs deeply from first 3 designs and borrows & builds upon the [V4](../v4) design heavily.

### 💫 The Design
- **No Flags:** Just like V4, it has no flags and comparison instructions. Instead it compares & branches directly.
- **Unified Arithmetic & Branching:** The first 3 implementations had separate instructor for each arithmetic operation & branching operation. The design too, like V4, has 2 `Calci/Calcr` instruction for arithmetic with `op` enum indicating what operation to perform (one does register-to-immediate, the other register-to-register). Likewise, there's just 2 `bi/br` instruction with `cd` enum indicating what comparison to perform.
- **Two-Pass Assembler:** Just like V3, it features a two-pass assembler with label resolution.
- **Idiomatic Error Handling:** The assembler in V3 would simply panic at any error caught. The assembler here uses `Result<Ok, Err>` to handle error gracefully without crashing the entire thread at once!
- **Algebraic Data Types for Bytecode:** Like [V3](../v3) & [V4](../v4), this version too used enums & algebraic data types for bytecode design. It prevents us from writing raw hex codes or get stuck on immediate value capacities limits like [V1](../v1) did.

### 🚁 The ISA
The *Instruction Set Architecture* of this version features 28 instructions. It also features 32 `v registers` for f64 types and usual 32 `x registers` for u64 types. It also has instructions for shifting values back-forth from `x to v` & `v to x`.
