// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 26th November, 2026

// NOTE
// this file is dedicated to decoding instructions & formats

module isa.isadecoder;

import std.sumtype;
import isa.isaspecs;

// Dedicated structs for each FMT type
struct RFields {
  ubyte rd;      // bits 7 - 11
  ubyte funct3;  // bits 12 - 14
  ubyte rs1;     // bits 15 - 19
  ubyte rs2;     // bits 20 - 25
  ubyte funct7;  // bits 26 - 31
}

struct IFields {
  ubyte rd;      // bits 7 - 11
  ubyte funct3;  // bits 12 - 14
  ubyte rs1;     // bits 15 - 19
  int imm;       // bits 20 - 31
}

struct SFields {
  ubyte funct3;
  ubyte rs1;
  ubyte rs2;
  int imm;
}

struct BFields {
  ubyte funct3;
  ubyte rs1;
  ubyte rs2;
  int imm; // Already shifted left by 1 and sign-extended
}

struct UFields {
  ubyte rd;  // bits 7 - 11
  int imm;   // Bits [31:12] shifted/placed cleanly, sign-extended
}

struct JFields {
  ubyte rd;  // bits 7 - 11
  int imm;   // Already shifted left by 1 and sign-extended
}

// helper function
private int signExtension(uint val, uint bits) @nogc nothrow pure {
  assert(bits >= 1 && bits <= 32);
  if (bits == 32) return cast(int) val;
  const uint mask = (1U << bits) - 1;
  val &= mask;
  const uint signBit = 1U << (bits - 1);
  if (val & signBit) val |= ~mask;
  return cast(int) val;
}

// Dedicated functions for decoding each FMT type
RFields decodeR(uint inst) @nogc nothrow pure {
  return RFields(
    cast(ubyte)((inst >> 7)  & 0x1F),
    cast(ubyte)((inst >> 12) & 0x7),
    cast(ubyte)((inst >> 15) & 0x1F),
    cast(ubyte)((inst >> 20) & 0x1F),
    cast(ubyte)((inst >> 25) & 0x7F)
  );
}

IFields decodeI(uint inst) @nogc nothrow pure {
  return IFields(
    cast(ubyte)((inst >> 7)  & 0x1F),
    cast(ubyte)((inst >> 12) & 0x7),
    cast(ubyte)((inst >> 15) & 0x1F),
    signExtension((inst >> 20) & 0xFFF, 12)
  );
}

SFields decodeS(uint inst) @nogc nothrow pure {
  uint imm11_5 = (inst >> 25) & 0x7F;
  uint imm4_0  = (inst >> 7)  & 0x1F;
  return SFields(
    cast(ubyte)((inst >> 12) & 0x7),
    cast(ubyte)((inst >> 15) & 0x1F),
    cast(ubyte)((inst >> 20) & 0x1F),
    signExtension((imm11_5 << 5) | imm4_0, 12)
  );
}

BFields decodeB(uint inst) @nogc nothrow pure {
  uint b12   = (inst >> 31) & 0x1;
  uint b10_5 = (inst >> 25) & 0x3F;
  uint b4_1  = (inst >> 8)  & 0xF;
  uint b11   = (inst >> 7)  & 0x1;
  return BFields(
    cast(ubyte)((inst >> 12) & 0x7),
    cast(ubyte)((inst >> 15) & 0x1F),
    cast(ubyte)((inst >> 20) & 0x1F),
    signExtension((b12 << 12) | (b11 << 11) | (b10_5 << 5) | (b4_1 << 1), 13)
  );
}

UFields decodeU(uint inst) @nogc nothrow pure {
  return UFields(
    cast(ubyte)((inst >> 7) & 0x1F),
    signExtension(inst & 0xFFFF_F000U, 32)
  );
}

JFields decodeJ(uint inst) @nogc nothrow pure {
  uint j20  = (inst >> 31) & 0x1;
  uint j10_1  = (inst >> 21) & 0x3FF;
  uint j11  = (inst >> 20) & 0x1;
  uint j19_12 = (inst >> 12) & 0xFF;
  return JFields(
    cast(ubyte)((inst >> 7) & 0x1F),
    signExtension((j20 << 20) | (j19_12 << 12) | (j11 << 11) | (j10_1 << 1), 21)
  );
}

// unified decoder functions
alias InstPayload = SumType!(RFields, IFields, SFields, BFields, UFields, JFields);

// struct for decoded instruction - carries more metadata - will be handy when VM executes program
struct DecodedInst {
  bool valid = false;
  Mnemonic mnemonic = Mnemonic.add;
  FMT fmt = FMT.R;
  InstPayload payload;
}

private bool matchesSpec(ref const InstSpec spec, uint opcode, uint funct3, uint funct7) @nogc nothrow pure {
  if (spec.opcode != opcode) return false;
  if (spec.funct3 >= 0 && cast(uint) spec.funct3 != funct3) return false;
  if (spec.funct7 >= 0 && cast(uint) spec.funct7 != funct7) return false;
  return true;
}

DecodedInst decode(uint inst) @nogc nothrow pure {
  uint opcode = inst & 0x7F;
  uint funct3 = (inst >> 12) & 0x7;
  uint funct7 = (inst >> 25) & 0x7F;

  foreach (ref spec; rv32iSpecs) {
    if (!matchesSpec(spec, opcode, funct3, funct7)) continue;

    InstPayload payload;
    final switch (spec.fmt) {
      case FMT.R: payload = InstPayload(decodeR(inst)); break;
      case FMT.I: payload = InstPayload(decodeI(inst)); break;
      case FMT.S: payload = InstPayload(decodeS(inst)); break;
      case FMT.B: payload = InstPayload(decodeB(inst)); break;
      case FMT.U: payload = InstPayload(decodeU(inst)); break;
      case FMT.J: payload = InstPayload(decodeJ(inst)); break;
    }

    Mnemonic m = spec.mnemonic;
    if (opcode == OpcodeCategories.system && funct3 == 0x0) {
      auto iFields = decodeI(inst);
      if (iFields.imm == 0) m = Mnemonic.ecall;
      else if (iFields.imm == 1) m = Mnemonic.ebreak;
      else return DecodedInst.init;
    }

    return DecodedInst(true, m, spec.fmt, payload);
  }

  return DecodedInst.init;
}
