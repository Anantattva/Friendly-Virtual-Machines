// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 9th December, 2026

module isa;

import os : OS;
import ecallhandlers;

import std.stdio;
import std.format : format;
import std.bitmanip : nativeToLittleEndian, littleEndianToNative;

// ++ THIS FILE CONTAINS THE ""INSTRUCTION SET ARCHITECTURE"" FOR OUR BYTECODE VM

enum InstructionOpcode : ubyte {
  Ebreak = 0x00,
  Ecall  = 0x01,
  Movi   = 0x02,
  Movr   = 0x03,
  Cmpr   = 0x04,
  Beq    = 0x05,
  Bne    = 0x06,
  Bgt    = 0x07,
  Blt    = 0x08,
  Bge    = 0x09,
  Ble    = 0x0A,
  Add    = 0x0B,
  Sub    = 0x0C,
  Mul    = 0x0D,
  Div    = 0x0E,
  Rem    = 0x0F,
  Str    = 0x10,
  Ldr    = 0x11,
  Strb   = 0x12,
  Ldrb   = 0x13,
}

enum RegisterMnemonics : ubyte {
  zr  = 0x00,
  ra  = 0x01,
  sp  = 0x02,
  gp  = 0x03,
  tp  = 0x04,
  fp  = 0x05,

  t0  = 0x06,
  t1  = 0x07,
  t2  = 0x08,
  t3  = 0x09,
  t4  = 0x0A,
  t5  = 0x0B,
  t6  = 0x0C,

  a0  = 0x0D,
  a1  = 0x0E,
  a2  = 0x0F,
  a3  = 0x10,
  a4  = 0x11,
  a5  = 0x12,
  a6  = 0x13,
  a7  = 0x14,

  s0  = 0x15,
  s1  = 0x16,
  s2  = 0x17,
  s3  = 0x18,
  s4  = 0x19,
  s5  = 0x1A,
  s6  = 0x1B,
  s7  = 0x1C,
  s8  = 0x1D,
  s9  = 0x1E,
  s10 = 0x1F,
}

// @design
// @execution_style
// ++ Function Pointer Dispatch Table ++ \\
// ++ O(1) time ++ \\
alias instFnPtr = void function(OS);
immutable instFnPtr[] dispatchTable = [
  &ebreak,
  &ecall,
  &movi,
  &movr,
  &cmpr,
  &beq,
  &bne,
  &bgt,
  &blt,
  &bge,
  &ble,
  &add,
  &sub,
  &mul,
  &div,
  &rem,
  &str,
  &ldr,
  &strb,
  &ldrb
];

void executeViaFunctionPointerDispatchTable(OS os) {          
  const size_t opcode = cast(size_t) os.ram[os.pc];          
  dispatchTable[opcode](os);
}

// @design
// @execution_style
// ++ Switch Table ++ \\
// ++ O(1) time ++ \\
void executeViaSwitchTable(OS os) {
  const ubyte opcode = os.ram[os.pc];
  final switch (opcode) {
    case InstructionOpcode.Ebreak: ebreak(os); break;
    case InstructionOpcode.Ecall:  ecall(os);  break;
    case InstructionOpcode.Movi:   movi(os);   break;
    case InstructionOpcode.Movr:   movr(os);   break;
    case InstructionOpcode.Cmpr:   cmpr(os);   break;
    case InstructionOpcode.Beq:    beq(os);    break;
    case InstructionOpcode.Bne:    bne(os);    break;
    case InstructionOpcode.Bgt:    bgt(os);    break;
    case InstructionOpcode.Blt:    blt(os);    break;
    case InstructionOpcode.Bge:    bge(os);    break;
    case InstructionOpcode.Ble:    ble(os);    break;
    case InstructionOpcode.Add:    add(os);    break;
    case InstructionOpcode.Sub:    sub(os);    break;
    case InstructionOpcode.Mul:    mul(os);    break;
    case InstructionOpcode.Div:    div(os);    break;
    case InstructionOpcode.Rem:    rem(os);    break;
    case InstructionOpcode.Str:    str(os);    break;
    case InstructionOpcode.Ldr:    ldr(os);    break;
    case InstructionOpcode.Strb:   strb(os);   break;
    case InstructionOpcode.Ldrb:   ldrb(os);   break;
  }
}

// ++ 0x00 Instruction: ebreak ++ \\
// ++ halts environment execution ++ \\
// ++ structure: [ opcode | unused | unused | unused ] ++ \\
void ebreak(OS os) {
  os.state.isRunning = false;
}

// ++ 0x01 Instruction: ecall ++ \\
// ++ traps an environment call ++ \\
// ++ structure: [ opcode | ecallID | unused | unused ] ++ \\
void ecall(OS os) {
  const ubyte ecallID = os.ram[os.pc + 1];
  debug writeln("Ecall was called: ", ecallID);
  switch (ecallID) {
    case EcallID.AwakeSpaceID: awakeSpace(os); return;
    case EcallID.EmptySpaceID: emptySpace(os); return;
    case EcallID.SysWriteID:   sysWrite(os);   return;
    case EcallID.SysReadID:    sysRead(os);    return;
    default: throw new Error(format("OSError::InvalidEcallIDError: %d is not a valid ecall ID!\n", ecallID));
  }
}

// ++ 0x02 Instruction: movi ++ \\
// ++ moves a u16 immediate into target register ++ \\
// ++ structure: [ opcode | tr | imm[0-7] | imm[8-15] ] ++ \\
// ++ uses little-endian encoding ++ \\
void movi(OS os) {
  debug writeln("Movi was called!");
  const ulong value = (cast(ulong) os.ram[os.pc + 2]) | (cast(ulong) os.ram[os.pc + 3] << 8);
  const size_t targetRegisterIndex = cast(size_t) os.ram[os.pc + 1];
  os.write(targetRegisterIndex, value);
}

// ++ 0x03 Instruction: movr ++ \\
// ++ moves the source register value into target register ++ \\
// ++ structure: [ opcode | tr | sr | unused ] ++ \\
void movr(OS os) {
  debug writeln("Movr was called!");
  const size_t targetRegisterIndex = cast(size_t) os.ram[os.pc + 1];
  const size_t sourceRegisterIndex = cast(size_t) os.ram[os.pc + 2];
  const ulong sourceRegisterValue = os.read(sourceRegisterIndex);
  os.write(targetRegisterIndex, sourceRegisterValue);
}

// +++++ REGISTER-TO-REGISTER INSTRUCTIONS +++++ \\

// @note
// @design
// our earlier intent was to NOT use compare & flags
// just compare & branch directly in one Instruction
// !! THE FLAW !!
// this would limit our branches & program sizes to mere U8::MAX = 255
// !! THE FIX !!
// we instead used compare + branch
// this expands branch & program size limit to U24::MAX = 2^24 - 1 = 1,67,77,215

// ++ 0x04 Instruction: cmpr ++ \\
// ++ compares 2 registers & sets flags ++ \\
// ++ structure: [ opcode | sr1 | sr2 | unused ] ++ \\
// ++ uses little-endian encoding ++ \\
void cmpr(OS os) {
  // << read values >> \\
  debug writeln("Cmpr was called!");
  const ulong rs1Value = os.read(cast(size_t) os.ram[os.pc + 1]);
  const ulong rs2Value = os.read(cast(size_t) os.ram[os.pc + 2]);
  // << clear first >> \\
  os.state.equalFlag = false;
  os.state.greaterThanFlag = false;
  os.state.lessThanFlag = false;
  // << now compare & set >> \\
  if (rs2Value == rs1Value) {
    os.state.equalFlag = true;
  } else if (rs2Value > rs1Value) {
    os.state.greaterThanFlag = true;
  } else {
    os.state.lessThanFlag = true;
  }
}

// ++ 0x05 Instruction: beq ++ \\
// ++ compares 2 registers & branches to targetAddress if equal ++ \\
// ++ structure: [ opcode | ta[0-7] | ta[8-15] | ta[16-23] ] ++ \\
void beq(OS os) {
  debug writeln("Beq was called!");
  const size_t targetAddress = (cast(size_t) os.ram[os.pc + 1]) | (cast(size_t) os.ram[os.pc + 2] << 8) | (cast(size_t) os.ram[os.pc + 3] << 16);
  if (os.state.equalFlag) {
    os.pc = targetAddress;
  }
}

// ++ 0x06 Instruction: bne ++ \\
// ++ compares 2 registers & branches to targetAddress if NOT equal ++ \\
// ++ structure: [ opcode | ta[0-7] | ta[8-15] | ta[16-23] ] ++ \\
void bne(OS os) {
  debug writeln("Bne was called!");
  const size_t targetAddress = (cast(size_t) os.ram[os.pc + 1]) | (cast(size_t) os.ram[os.pc + 2] << 8) | (cast(size_t) os.ram[os.pc + 3] << 16);
  if (!os.state.equalFlag) {
    os.pc = targetAddress;
  }
}

// ++ 0x07 Instruction: bgt ++ \\
// ++ compares 2 registers & branches to targetAddress if greater than ++ \\
// ++ structure: [ opcode | ta[0-7] | ta[8-15] | ta[16-23] ] ++ \\
void bgt(OS os) {
  debug writeln("Bgt was called!");
  const size_t targetAddress = (cast(size_t) os.ram[os.pc + 1]) | (cast(size_t) os.ram[os.pc + 2] << 8) | (cast(size_t) os.ram[os.pc + 3] << 16);
  if (os.state.greaterThanFlag) {
    os.pc = targetAddress;
  }
}

// ++ 0x08 Instruction: blt ++ \\
// ++ compares 2 registers & branches to targetAddress if less than ++ \\
// ++ structure: [ opcode | ta[0-7] | ta[8-15] | ta[16-23] ] ++ \\
void blt(OS os) {
  debug writeln("Blt was called!");
  const size_t targetAddress = (cast(size_t) os.ram[os.pc + 1]) | (cast(size_t) os.ram[os.pc + 2] << 8) | (cast(size_t) os.ram[os.pc + 3] << 16);
  if (os.state.lessThanFlag) {
    os.pc = targetAddress;
  }
}

// ++ 0x09 Instruction: bge ++ \\
// ++ compares 2 registers & branches to targetAddress if greater than or equal ++ \\
// ++ structure: [ opcode | ta[0-7] | ta[8-15] | ta[16-23] ] ++ \\
void bge(OS os) {
  debug writeln("Bge was called!");
  const size_t targetAddress = (cast(size_t) os.ram[os.pc + 1]) | (cast(size_t) os.ram[os.pc + 2] << 8) | (cast(size_t) os.ram[os.pc + 3] << 16);
  if (os.state.greaterThanFlag || os.state.equalFlag) {
    os.pc = targetAddress;
  }
}

// ++ 0x0A Instruction: ble ++ \\
// ++ compares 2 registers & branches to targetAddress if less than or equal ++ \\
// ++ structure: [ opcode | ta[0-7] | ta[8-15] | ta[16-23] ] ++ \\
void ble(OS os) {
  debug writeln("Ble was called!");
  const size_t targetAddress = (cast(size_t) os.ram[os.pc + 1]) | (cast(size_t) os.ram[os.pc + 2] << 8) | (cast(size_t) os.ram[os.pc + 3] << 16);
  if (os.state.equalFlag || os.state.lessThanFlag) {
    os.pc = targetAddress;
  }
}

// ++ 0x0B Instruction: add ++ \\
// ++ adds 2 source registers & stores result into target register ++ \\
// ++ tr = sr1 + sr2 ++ \\
// ++ structure: [ opcode | tr | sr1 | sr2 ] ++ \\
void add(OS os) {
  // << read values >> \\
  debug writeln("Add was called!");
  const size_t tr = cast(size_t) os.ram[os.pc + 1];
  const ulong sr1Value = os.read(cast(size_t) os.ram[os.pc + 2]);
  const ulong sr2Value = os.read(cast(size_t) os.ram[os.pc + 3]);
  // << compute & write >> \\
  const ulong computedValue = sr1Value + sr2Value;
  os.write(tr, computedValue);
}

// ++ 0x0C Instruction: sub ++ \\
// ++ subtracts 2 source registers & stores result into target register ++ \\
// ++ tr = sr1 - sr2 ++ \\
// ++ structure: [ opcode | tr | sr1 | sr2 ] ++ \\
void sub(OS os) {
  // << read values >> \\
  debug writeln("Sub was called!");
  const size_t tr = cast(size_t) os.ram[os.pc + 1];
  const ulong sr1Value = os.read(cast(size_t) os.ram[os.pc + 2]);
  const ulong sr2Value = os.read(cast(size_t) os.ram[os.pc + 3]);
  // << compute & write >> \\
  const ulong computedValue = sr1Value - sr2Value;
  os.write(tr, computedValue);
}

// ++ 0x0D Instruction: mul ++ \\
// ++ multiplies 2 source registers & stores result into target register ++ \\
// ++ tr = sr1 * sr2 ++ \\
// ++ structure: [ opcode | tr | sr1 | sr2 ] ++ \\
void mul(OS os) {
  // << read values >> \\
  debug writeln("Mul was called!");
  const size_t tr = cast(size_t) os.ram[os.pc + 1];
  const ulong sr1Value = os.read(cast(size_t) os.ram[os.pc + 2]);
  const ulong sr2Value = os.read(cast(size_t) os.ram[os.pc + 3]);
  // << compute & write >> \\
  const ulong computedValue = sr1Value * sr2Value;
  os.write(tr, computedValue);
}

// ++ 0x0E Instruction: div ++ \\
// ++ divides 2 source registers & stores result into target register ++ \\
// ++ tr = sr1 / sr2 ++ \\
// ++ structure: [ opcode | tr | sr1 | sr2 ] ++ \\
void div(OS os) {
  // << read values >> \\
  debug writeln("Div was called!");
  const size_t tr = cast(size_t) os.ram[os.pc + 1];
  const ulong sr1Value = os.read(cast(size_t) os.ram[os.pc + 2]);
  const ulong sr2Value = os.read(cast(size_t) os.ram[os.pc + 3]);
  // << compute & write >> \\
  const ulong computedValue = sr1Value / sr2Value;
  os.write(tr, computedValue);
}

// ++ 0x0F Instruction: rem ++ \\
// ++ gets remainder from 2 source registers & stores result into target register ++ \\
// ++ tr = sr1 % sr2 ++ \\
// ++ structure: [ opcode | tr | sr1 | sr2 ] ++ \\
void rem(OS os) {
  // << read values >> \\
  debug writeln("Rem was called!");
  const size_t tr = cast(size_t) os.ram[os.pc + 1];
  const ulong sr1Value = os.read(cast(size_t) os.ram[os.pc + 2]);
  const ulong sr2Value = os.read(cast(size_t) os.ram[os.pc + 3]);
  // << compute & write >> \\
  const ulong computedValue = sr1Value % sr2Value;
  os.write(tr, computedValue);
}

// ++ 0x10 Instruction str ++ \\
// ++ stores the source register at target address taken from the target register ++ \\
// ++ structure: [ opcode | sr | target address in tr | imm ] ++ \\
// ++ uses little-endian encoding ++ \\
void str(OS os) {
  // << read values >> \\
  debug writeln("Str was called!");
  const size_t sr  = cast(size_t) os.ram[os.pc + 1];
  const size_t tr  = cast(size_t) os.ram[os.pc + 2];
  const size_t imm = cast(size_t) os.ram[os.pc + 3];
  const size_t ta  = os.read(tr) + imm;
  const ulong sourceValue = os.read(sr);
  const ubyte[8] bytes = nativeToLittleEndian(sourceValue);
  os.ram[ta .. ta + 8] = bytes;
}

// ++ 0x11 Instruction ldr ++ \\
// ++ loads from the address in source register address into target register ++ \\
// ++ structure: [ opcode | tr | source address in sr | imm ] ++ \\
// ++ uses little-endian encoding ++ \\
void ldr(OS os) {
  // << read values >> \\
  debug writeln("Ldr was called!");
  const size_t tr  = cast(size_t) os.ram[os.pc + 1];
  const size_t sr  = cast(size_t) os.ram[os.pc + 2];
  const size_t imm = cast(size_t) os.ram[os.pc + 3];
  const size_t ta  = cast(size_t) os.read(sr) + imm;
  const ubyte[8] bytes = os.ram[ta .. ta + 8];
  const ulong value = littleEndianToNative!ulong(bytes);
  os.write(tr, value);
}

// ++ 0x12 Instruction strb ++ \\
// ++ stores the bytes in source register at target address taken from the target register ++ \\
// ++ structure: [ opcode | sr | target address in tr | imm ] ++ \\
// ++ uses little-endian encoding ++ \\
void strb(OS os) {
  // << read values >> \\
  debug writeln("Strb was called!");
  const size_t sr  = cast(size_t) os.ram[os.pc + 1];
  const size_t tr  = cast(size_t) os.ram[os.pc + 2];
  const size_t imm = cast(size_t) os.ram[os.pc + 3];
  const size_t ta  = cast(size_t) os.read(tr) + imm;
  const ubyte sourceValue = cast(ubyte) os.read(sr);
  os.ram[ta] = sourceValue;
}

// ++ 0x13 Instruction ldrb ++ \\
// ++ loads the bytes in address in source register address into target register ++ \\
// ++ structure: [ opcode | tr | source address in sr | imm ] ++ \\
// ++ uses little-endian encoding ++ \\
void ldrb(OS os) {
  // << read values >> \\
  debug writeln("Ldrb was called!");
  const size_t tr   = cast(size_t) os.ram[os.pc + 1];
  const size_t sr   = cast(size_t) os.ram[os.pc + 2];
  const size_t imm  = cast(size_t) os.ram[os.pc + 3];
  const size_t ta   = cast(size_t) os.read(sr) + imm;
  const ulong value = cast(ulong) os.ram[ta];
  os.write(tr, value);
}
