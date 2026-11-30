// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 25th November, 2026

module isa.isaspecs;

enum FMT : ubyte {
  R,
  I,
  S,
  B,
  J,
  U
}

enum OpcodeCategories : ubyte {
  opImm  = 0b0010011, // 0x13
  load   = 0b0000011, // 0x03
  store  = 0b0100011, // 0x23
  op     = 0b0110011, // 0x33
  branch = 0b1100011, // 0x63
  jalr   = 0b1100111, // 0x67
  jal    = 0b1101111, // 0x6F
  lui    = 0b0110111, // 0x37
  auipc  = 0b0010111, // 0x17
  system = 0b1110011, // 0x73
}

// Unique identity per instruction (safe in final switch)
enum Mnemonic : ubyte {
  // ++ RV32 I Base Integer Instructions ++
  add, sub, xor, or, and, sll, srl, sra, slt, sltu,
  addi, xori, ori, andi, slli, srli, srai, slti, sltiu,
  lb, lh, lw, lbu, lhu,
  sb, sh, sw,
  beq, bne, blt, bge, bltu, bgeu,
  jal, jalr,
  lui, auipc,
  ecall, ebreak
}

struct InstSpec {
  Mnemonic mnemonic;
  FMT fmt;
  ubyte opcode;
  byte funct3; // -1 if N/A (U/J)
  byte funct7; // -1 if N/A
}

static immutable InstSpec[] rv32iSpecs = [
  // ++ RV32I Base Integer Instructions ++
  InstSpec(Mnemonic.add,  FMT.R, OpcodeCategories.op,   0x0, 0x00),
  InstSpec(Mnemonic.sub,  FMT.R, OpcodeCategories.op,   0x0, 0x20),
  InstSpec(Mnemonic.xor,  FMT.R, OpcodeCategories.op,   0x4, 0x00),
  InstSpec(Mnemonic.or,   FMT.R, OpcodeCategories.op,   0x6, 0x00),
  InstSpec(Mnemonic.and,  FMT.R, OpcodeCategories.op,   0x7, 0x00),
  InstSpec(Mnemonic.sll,  FMT.R, OpcodeCategories.op,   0x1, 0x00),
  InstSpec(Mnemonic.srl,  FMT.R, OpcodeCategories.op,   0x5, 0x00),
  InstSpec(Mnemonic.sra,  FMT.R, OpcodeCategories.op,   0x5, 0x20),
  InstSpec(Mnemonic.slt,  FMT.R, OpcodeCategories.op,   0x2, 0x00),
  InstSpec(Mnemonic.sltu, FMT.R, OpcodeCategories.op,   0x3, 0x00),

  InstSpec(Mnemonic.addi,   FMT.I, OpcodeCategories.opImm,  0x0, -1),
  InstSpec(Mnemonic.xori,   FMT.I, OpcodeCategories.opImm,  0x4, -1),
  InstSpec(Mnemonic.ori,    FMT.I, OpcodeCategories.opImm,  0x6, -1),
  InstSpec(Mnemonic.andi,   FMT.I, OpcodeCategories.opImm,  0x7, -1),
  InstSpec(Mnemonic.slli,   FMT.I, OpcodeCategories.opImm,  0x1, 0x00),
  InstSpec(Mnemonic.srli,   FMT.I, OpcodeCategories.opImm,  0x5, 0x00),
  InstSpec(Mnemonic.srai,   FMT.I, OpcodeCategories.opImm,  0x5, 0x20),
  InstSpec(Mnemonic.slti,   FMT.I, OpcodeCategories.opImm,  0x2, -1),
  InstSpec(Mnemonic.sltiu,  FMT.I, OpcodeCategories.opImm,  0x3, -1),

  InstSpec(Mnemonic.lb,   FMT.I, OpcodeCategories.load,   0x0, -1),
  InstSpec(Mnemonic.lh,   FMT.I, OpcodeCategories.load,   0x1, -1),
  InstSpec(Mnemonic.lw,   FMT.I, OpcodeCategories.load,   0x2, -1),
  InstSpec(Mnemonic.lbu,  FMT.I, OpcodeCategories.load,   0x4, -1),
  InstSpec(Mnemonic.lhu,  FMT.I, OpcodeCategories.load,   0x5, -1),

  InstSpec(Mnemonic.sb,   FMT.S, OpcodeCategories.store,  0x0, -1),
  InstSpec(Mnemonic.sh,   FMT.S, OpcodeCategories.store,  0x1, -1),
  InstSpec(Mnemonic.sw,   FMT.S, OpcodeCategories.store,  0x2, -1),

  InstSpec(Mnemonic.beq,  FMT.B, OpcodeCategories.branch, 0x0, -1),
  InstSpec(Mnemonic.bne,  FMT.B, OpcodeCategories.branch, 0x1, -1),
  InstSpec(Mnemonic.blt,  FMT.B, OpcodeCategories.branch, 0x4, -1),
  InstSpec(Mnemonic.bge,  FMT.B, OpcodeCategories.branch, 0x5, -1),
  InstSpec(Mnemonic.bltu, FMT.B, OpcodeCategories.branch, 0x6, -1),
  InstSpec(Mnemonic.bgeu, FMT.B, OpcodeCategories.branch, 0x7, -1),

  InstSpec(Mnemonic.jal,   FMT.J, OpcodeCategories.jal,  -1,  -1),
  InstSpec(Mnemonic.jalr,  FMT.I, OpcodeCategories.jalr,   0x0, -1),

  InstSpec(Mnemonic.lui,    FMT.U, OpcodeCategories.lui,  -1,  -1),
  InstSpec(Mnemonic.auipc,  FMT.U, OpcodeCategories.auipc,  -1,  -1),

  InstSpec(Mnemonic.ecall,  FMT.I, OpcodeCategories.system, 0x0, -1),
  InstSpec(Mnemonic.ebreak, FMT.I, OpcodeCategories.system, 0x0, -1),
];
