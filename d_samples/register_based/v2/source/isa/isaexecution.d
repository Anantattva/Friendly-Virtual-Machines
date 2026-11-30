// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 26th November, 2026

module isa.isaexecution;

import std.sumtype;

import vm;
import isa.isaspecs;
import isa.isadecoder;
import isa.ecallhandlers;

alias BinaryProgram = uint[];

// the unified execution function
// executes directly on decoded instructions
void execute(ref const DecodedInst inst, ref VM vm) {
  assert(inst.valid, "\nVMError::ExecutionError: Attempted to execute an invalid DecodedInst!\n!\n");

  final switch (inst.mnemonic) {
    // ++ RV32I ++
    // R-type arithmetic, logic, shifts, comparisons
    case Mnemonic.add:
      inst.payload.match!((ref const RFields f) => add(f, vm), (_) { assert(false, "VMError::DecodingError: Expected RFields for add!\n"); });
      break;
    case Mnemonic.sub:
      inst.payload.match!((ref const RFields f) => sub(f, vm), (_) { assert(false, "VMError::DecodingError: Expected RFields for sub!\n"); });
      break;
    case Mnemonic.xor:
      inst.payload.match!((ref const RFields f) => xor(f, vm), (_) { assert(false, "VMError::DecodingError: Expected RFields for xor!\n"); });
      break;
    case Mnemonic.or:
      inst.payload.match!((ref const RFields f) => or(f, vm), (_) { assert(false, "VMError::DecodingError: Expected RFields for or!\n"); });
      break;
    case Mnemonic.and:
      inst.payload.match!((ref const RFields f) => and(f, vm), (_) { assert(false, "VMError::DecodingError: Expected RFields for and!\n"); });
      break;
    case Mnemonic.sll:
      inst.payload.match!((ref const RFields f) => sll(f, vm), (_) { assert(false, "VMError::DecodingError: Expected RFields for sll!\n"); });
      break;
    case Mnemonic.srl:
      inst.payload.match!((ref const RFields f) => srl(f, vm), (_) { assert(false, "VMError::DecodingError: Expected RFields for srl!\n"); });
      break;
    case Mnemonic.sra:
      inst.payload.match!((ref const RFields f) => sra(f, vm), (_) { assert(false, "VMError::DecodingError: Expected RFields for sra!\n"); });
      break;
    case Mnemonic.slt:
      inst.payload.match!((ref const RFields f) => slt(f, vm), (_) { assert(false, "VMError::DecodingError: Expected RFields for slt!\n"); });
      break;
    case Mnemonic.sltu:
      inst.payload.match!((ref const RFields f) => sltu(f, vm), (_) { assert(false, "VMError::DecodingError: Expected RFields for sltu!\n"); });
      break;

    // I-type ALU immediates & shifts
    case Mnemonic.addi:
      inst.payload.match!((ref const IFields f) => addi(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for addi!\n"); });
      break;
    case Mnemonic.xori:
      inst.payload.match!((ref const IFields f) => xori(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for xori!\n"); });
      break;
    case Mnemonic.ori:
      inst.payload.match!((ref const IFields f) => ori(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for ori!\n"); });
      break;
    case Mnemonic.andi:
      inst.payload.match!((ref const IFields f) => andi(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for andi!\n"); });
      break;
    case Mnemonic.slli:
      inst.payload.match!((ref const IFields f) => slli(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for slli!\n"); });
      break;
    case Mnemonic.srli:
      inst.payload.match!((ref const IFields f) => srli(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for srli!\n"); });
      break;
    case Mnemonic.srai:
      inst.payload.match!((ref const IFields f) => srai(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for srai!\n"); });
      break;
    case Mnemonic.slti:
      inst.payload.match!((ref const IFields f) => slti(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for slti!\n"); });
      break;
    case Mnemonic.sltiu:
      inst.payload.match!((ref const IFields f) => sltiu(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for sltiu!\n"); });
      break;

    // I-type loads
    case Mnemonic.lb:
      inst.payload.match!((ref const IFields f) => lb(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for lb!\n"); });
      break;
    case Mnemonic.lh:
      inst.payload.match!((ref const IFields f) => lh(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for lh!\n"); });
      break;
    case Mnemonic.lw:
      inst.payload.match!((ref const IFields f) => lw(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for lw!\n"); });
      break;
    case Mnemonic.lbu:
      inst.payload.match!((ref const IFields f) => lbu(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for lbu!\n"); });
      break;
    case Mnemonic.lhu:
      inst.payload.match!((ref const IFields f) => lhu(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for lhu!\n"); });
      break;

    // S-type stores
    case Mnemonic.sb:
      inst.payload.match!((ref const SFields f) => sb(f, vm), (_) { assert(false, "VMError::DecodingError: Expected SFields for sb!\n"); });
      break;
    case Mnemonic.sh:
      inst.payload.match!((ref const SFields f) => sh(f, vm), (_) { assert(false, "VMError::DecodingError: Expected SFields for sh!\n"); });
      break;
    case Mnemonic.sw:
      inst.payload.match!((ref const SFields f) => sw(f, vm), (_) { assert(false, "VMError::DecodingError: Expected SFields for sw!\n"); });
      break;

    // B-type branches
    case Mnemonic.beq:
      inst.payload.match!((ref const BFields f) => beq(f, vm), (_) { assert(false, "VMError::DecodingError: Expected BFields for beq!\n"); });
      break;
    case Mnemonic.bne:
      inst.payload.match!((ref const BFields f) => bne(f, vm), (_) { assert(false, "VMError::DecodingError: Expected BFields for bne!\n"); });
      break;
    case Mnemonic.blt:
      inst.payload.match!((ref const BFields f) => blt(f, vm), (_) { assert(false, "VMError::DecodingError: Expected BFields for blt!\n"); });
      break;
    case Mnemonic.bge:
      inst.payload.match!((ref const BFields f) => bge(f, vm), (_) { assert(false, "VMError::DecodingError: Expected BFields for bge!\n"); });
      break;
    case Mnemonic.bltu:
      inst.payload.match!((ref const BFields f) => bltu(f, vm), (_) { assert(false, "VMError::DecodingError: Expected BFields for bltu!\n"); });
      break;
    case Mnemonic.bgeu:
      inst.payload.match!((ref const BFields f) => bgeu(f, vm), (_) { assert(false, "VMError::DecodingError: Expected BFields for bgeu!\n"); });
      break;

    // Jumps & upper immediates
    case Mnemonic.jal:
      inst.payload.match!((ref const JFields f) => jal(f, vm), (_) { assert(false, "VMError::DecodingError: Expected JFields for jal!\n"); });
      break;
    case Mnemonic.jalr:
      inst.payload.match!((ref const IFields f) => jalr(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for jalr!\n"); });
      break;
    case Mnemonic.lui:
      inst.payload.match!((ref const UFields f) => lui(f, vm), (_) { assert(false, "VMError::DecodingError: Expected UFields for lui!\n"); });
      break;
    case Mnemonic.auipc:
      inst.payload.match!((ref const UFields f) => auipc(f, vm), (_) { assert(false, "VMError::DecodingError: Expected UFields for auipc!\n"); });
      break;

    // System instructions
    case Mnemonic.ecall:
      inst.payload.match!((ref const IFields f) => ecall(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for ecall!\n"); });
      break;
    case Mnemonic.ebreak:
      inst.payload.match!((ref const IFields f) => ebreak(f, vm), (_) { assert(false, "VMError::DecodingError: Expected IFields for ebreak!\n"); });
      break;    
  }
}

// ++ RV32I Base Integer Instructions ++

// individual instruction functions

// I - format instructions
// instruction add
void add(ref const RFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  uint rhs = vm.registers.readX(inst.rs2);
  vm.registers.writeX(inst.rd, lhs + rhs);
  vm.pc += 4;
}

// instruction sub
void sub(ref const RFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  uint rhs = vm.registers.readX(inst.rs2);
  vm.registers.writeX(inst.rd, lhs - rhs);
  vm.pc += 4;
}

// instruction xor
void xor(ref const RFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  uint rhs = vm.registers.readX(inst.rs2);
  vm.registers.writeX(inst.rd, lhs ^ rhs);
  vm.pc += 4;
}

// instruction or
void or(ref const RFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  uint rhs = vm.registers.readX(inst.rs2);
  vm.registers.writeX(inst.rd, lhs | rhs);
  vm.pc += 4;
}

// instruction and
void and(ref const RFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  uint rhs = vm.registers.readX(inst.rs2);
  vm.registers.writeX(inst.rd, lhs & rhs);
  vm.pc += 4;
}

// instructions sll
void sll(ref const RFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  uint shamt = cast(uint)(vm.registers.readX(inst.rs2) & 0x1F);
  vm.registers.writeX(inst.rd, lhs << shamt);
  vm.pc += 4;
}

// instruction srl
void srl(ref const RFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  uint shamt = cast(uint)(vm.registers.readX(inst.rs2) & 0x1F);
  vm.registers.writeX(inst.rd, lhs >>> shamt);
  vm.pc += 4;
}

// instruction sra
void sra(ref const RFields inst, ref VM vm) {
  int lhs = cast(int) vm.registers.readX(inst.rs1);
  uint shamt = cast(uint)(vm.registers.readX(inst.rs2) & 0x1F);
  vm.registers.writeX(inst.rd, cast(uint)(lhs >> shamt));
  vm.pc += 4;
}

// instruction slt
void slt(ref const RFields inst, ref VM vm) {
  int lhs = cast(int) vm.registers.readX(inst.rs1);
  int rhs = cast(int) vm.registers.readX(inst.rs2);
  vm.registers.writeX(inst.rd, (lhs < rhs) ? 1U : 0U);
  vm.pc += 4;
}

// instruction sltu
void sltu(ref const RFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  uint rhs = vm.registers.readX(inst.rs2);
  vm.registers.writeX(inst.rd, (lhs < rhs) ? 1U : 0U);
  vm.pc += 4;
}

// instruction addi
void addi(ref const IFields inst, ref VM vm) {
  int lhs = cast(int) vm.registers.readX(inst.rs1);
  vm.registers.writeX(inst.rd, cast(uint)(lhs + inst.imm));
  vm.pc += 4;
}

// instruction xori
void xori(ref const IFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  vm.registers.writeX(inst.rd, lhs ^ cast(uint) inst.imm);
  vm.pc += 4;
}

// instruction ori
void ori(ref const IFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  vm.registers.writeX(inst.rd, lhs | cast(uint) inst.imm);
  vm.pc += 4;
}

// instruction andi
void andi(ref const IFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  vm.registers.writeX(inst.rd, lhs & cast(uint) inst.imm);
  vm.pc += 4;
}

// instruction slli
void slli(ref const IFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  uint shamt = cast(uint)(inst.imm & 0x1F);
  vm.registers.writeX(inst.rd, lhs << shamt);
  vm.pc += 4;
}

// instruction srli
void srli(ref const IFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  uint shamt = cast(uint)(inst.imm & 0x1F);
  vm.registers.writeX(inst.rd, lhs >>> shamt);
  vm.pc += 4;
}

// instruction srai
void srai(ref const IFields inst, ref VM vm) {
  int lhs = cast(int) vm.registers.readX(inst.rs1);
  uint shamt = cast(uint)(inst.imm & 0x1F);
  vm.registers.writeX(inst.rd, cast(uint)(lhs >> shamt));
  vm.pc += 4;
}

// instruction slti
void slti(ref const IFields inst, ref VM vm) {
  int lhs = cast(int) vm.registers.readX(inst.rs1);
  vm.registers.writeX(inst.rd, (lhs < inst.imm) ? 1U : 0U);
  vm.pc += 4;
}

// instruction sltiu
void sltiu(ref const IFields inst, ref VM vm) {
  uint lhs = vm.registers.readX(inst.rs1);
  vm.registers.writeX(inst.rd, (lhs < cast(uint) inst.imm) ? 1U : 0U);
  vm.pc += 4;
}

// load instructions

// helper function
// calculates & validates address
private size_t calcAddr(size_t base, int imm) {
  int addr = cast(int) base + imm;
  assert(addr >= 0, "Negative memory address in VM!!\n");
  return cast(size_t) addr;
}

// instruction lb
void lb(ref const IFields inst, ref VM vm) {
  size_t addr = calcAddr(vm.registers.readX(inst.rs1), inst.imm);
  assert(addr + 1 <= vm.mem.length, "Memory read out of bounds (lb)!\n");
  byte val = cast(byte) vm.mem[addr];
  vm.registers.writeX(inst.rd, cast(uint) cast(int) val);
  vm.pc += 4;
}

// instruction lbu
void lbu(ref const IFields inst, ref VM vm) {
  size_t addr = calcAddr(vm.registers.readX(inst.rs1), inst.imm);
  assert(addr + 1 <= vm.mem.length, "Memory read out of bounds (lbu)!\n");
  vm.registers.writeX(inst.rd, cast(uint) vm.mem[addr]);
  vm.pc += 4;
}

// instruction lh
void lh(ref const IFields inst, ref VM vm) {
  size_t addr = calcAddr(vm.registers.readX(inst.rs1), inst.imm);
  assert(addr + 2 <= vm.mem.length, "Memory read out of bounds (lh)!\n");
  ushort half = cast(ushort)(vm.mem[addr] | (cast(ushort) vm.mem[addr + 1] << 8));
  vm.registers.writeX(inst.rd, cast(uint) cast(int) cast(short) half);
  vm.pc += 4;
}

// instruction lhu
void lhu(ref const IFields inst, ref VM vm) {
  size_t addr = calcAddr(vm.registers.readX(inst.rs1), inst.imm);
  assert(addr + 2 <= vm.mem.length, "Memory read out of bounds (lhu)!\n");
  ushort half = cast(ushort)(vm.mem[addr] | (cast(ushort) vm.mem[addr + 1] << 8));
  vm.registers.writeX(inst.rd, cast(uint) half);
  vm.pc += 4;
}

// instruction lw
void lw(ref const IFields inst, ref VM vm) {
  size_t addr = calcAddr(vm.registers.readX(inst.rs1), inst.imm);
  assert(addr + 4 <= vm.mem.length, "Memory read out of bounds (lw)!\n");
  uint word = cast(uint) vm.mem[addr]
            | (cast(uint) vm.mem[addr + 1] << 8)
            | (cast(uint) vm.mem[addr + 2] << 16)
            | (cast(uint) vm.mem[addr + 3] << 24);
  vm.registers.writeX(inst.rd, cast(uint) cast(int) word);
  vm.pc += 4;
}

// store instructions

// instruction sb
void sb(ref const SFields inst, ref VM vm) {
  size_t addr = calcAddr(vm.registers.readX(inst.rs1), inst.imm);
  assert(addr + 1 <= vm.mem.length, "Memory write out of bounds (sb)!\n");
  ubyte val = cast(ubyte)(vm.registers.readX(inst.rs2) & 0xFF);
  vm.mem[addr] = val;
  vm.pc += 4;
}

// instruction sh
void sh(ref const SFields inst, ref VM vm) {
  size_t addr = calcAddr(vm.registers.readX(inst.rs1), inst.imm);
  assert(addr + 2 <= vm.mem.length, "Memory write out of bounds (sh)!\n");
  uint val = vm.registers.readX(inst.rs2);
  vm.mem[addr]     = cast(ubyte)(val & 0xFF);
  vm.mem[addr + 1] = cast(ubyte)((val >> 8) & 0xFF);
  vm.pc += 4;
}

// instruction s2
void sw(ref const SFields inst, ref VM vm) {
  size_t addr = calcAddr(vm.registers.readX(inst.rs1), inst.imm);
  assert(addr + 4 <= vm.mem.length, "Memory write out of bounds (sw)!\n");
  uint val = vm.registers.readX(inst.rs2);
  vm.mem[addr]     = cast(ubyte)(val & 0xFF);
  vm.mem[addr + 1] = cast(ubyte)((val >> 8) & 0xFF);
  vm.mem[addr + 2] = cast(ubyte)((val >> 16) & 0xFF);
  vm.mem[addr + 3] = cast(ubyte)((val >> 24) & 0xFF);
  vm.pc += 4;
}

// branching instructions

// helper function
// validates & applies branch
private void applyBranch(ref const BFields inst, ref VM vm, bool taken) {
  if (taken) {
    int nextPc = cast(int) vm.pc + inst.imm;
    assert(nextPc >= 0, "Branch target PC is negative!!\n");
    vm.pc = cast(size_t) nextPc;
  } else {
    vm.pc += 4;
  }
}

// instruction beq
void beq(ref const BFields inst, ref VM vm) {
  applyBranch(inst, vm, vm.registers.readX(inst.rs1) == vm.registers.readX(inst.rs2));
}

// instruction bne
void bne(ref const BFields inst, ref VM vm) {
  applyBranch(inst, vm, vm.registers.readX(inst.rs1) != vm.registers.readX(inst.rs2));
}

// instruction blt
void blt(ref const BFields inst, ref VM vm) {
  int a = cast(int) vm.registers.readX(inst.rs1);
  int b = cast(int) vm.registers.readX(inst.rs2);
  applyBranch(inst, vm, a < b);
}

// instruction bge
void bge(ref const BFields inst, ref VM vm) {
  int a = cast(int) vm.registers.readX(inst.rs1);
  int b = cast(int) vm.registers.readX(inst.rs2);
  applyBranch(inst, vm, a >= b);
}

// instruction bltu
void bltu(ref const BFields inst, ref VM vm) {
  applyBranch(inst, vm, vm.registers.readX(inst.rs1) < vm.registers.readX(inst.rs2));
}

// instruction bgeu
void bgeu(ref const BFields inst, ref VM vm) {
  applyBranch(inst, vm, vm.registers.readX(inst.rs1) >= vm.registers.readX(inst.rs2));
}

// jumping instructions

// instruction jal
void jal(ref const JFields inst, ref VM vm) {
  uint retAddr = cast(uint)(vm.pc + 4);
  int target = cast(int) vm.pc + inst.imm;
  assert(target >= 0, "JAL target PC is negative!\n");
  vm.registers.writeX(inst.rd, retAddr);
  vm.pc = cast(size_t) target;
}

// instruction jalr
void jalr(ref const IFields inst, ref VM vm) {
  const uint retAddr = cast(uint)(vm.pc + 4);
  const int rawTarget = cast(int) vm.registers.readX(inst.rs1) + inst.imm;
  assert(rawTarget >= 0, "JALR target PC is negative!\n");
  const uint target = (cast(uint) rawTarget) & ~1U;
  vm.registers.writeX(inst.rd, retAddr);
  vm.pc = cast(size_t) target;
}

// instruction lui
void lui(ref const UFields inst, ref VM vm) {
  vm.registers.writeX(inst.rd, cast(uint) inst.imm);
  vm.pc += 4;
}

// instruction auipc
void auipc(ref const UFields inst, ref VM vm) {
  const int target = cast(int) vm.pc + inst.imm;
  assert(target >= 0, "AUIPC target PC is negative!\n");
  vm.registers.writeX(inst.rd, cast(uint) target);
  vm.pc += 4;
}

// instruction ecall
void ecall(ref const IFields inst, ref VM vm) {
  const uint ecallID = vm.registers.readX(17);
  switch (ecallID) {
    case LinuxEcallsID.sysWrite:
      ecallSysWrite(vm);
      break;
    case LinuxEcallsID.sysExit:
      ecallSysExit(vm);
      break;
    default:
      assert(false, "VMError::EcallError::InvalidEcallIDError: Unsupported syscall ID!\n");
  }
  vm.pc += 4;
}

// instruction ebreak - just exit/halt
void ebreak(ref const IFields inst, ref VM vm) {
  vm.state.isRunning = false;
  vm.pc += 4;
}

