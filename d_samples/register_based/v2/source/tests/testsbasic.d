// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 26th November, 2026

module tests.testsbasic;

import vm;
import isa.isaexecution : BinaryProgram;
import tests.testsclang;

import std.stdio;
import std.exception;

void testBasicAddition() {
  /*
   Run a 4-instruction smoke test, these exact 32-bit RV32I words do x1 = 10, x2 = 25, x3 = x1 + x2 (35), and halt on ebreak:
     0x00A0_0093U — addi x1, x0, 10
     0x0190_8113U — addi x2, x1, 25
     0x0020_81B3U — add x3, x1, x2
     0x0010_0073U — ebreak
   
   (Note: for addi x2, x1, 25, rs1 = 1, imm = 25 (0x19), rd = 2, funct3 = 0, opcode = 0x13 -> (25 << 20) | (1 << 15) | (2 << 7) | 0x13 = 0x0190_8113U.)
   */

  BinaryProgram program = [
    0x00A0_0093U,
    0x0190_8113U,
    0x0020_81B3U,
    0x0010_0073U
  ];

  // instantiate VM of size 16MB, give stack to 2MB
  auto myVM = VM(16 * 1024 * 1024, 2 * 1024 * 1024);
  myVM.reset();
  myVM.executeProgram(program);
  writeln("VM output: ", myVM.registers.readX(3));
  writeln("Expected output: 45\n");
  assert(myVM.registers.readX(3) == 45, "VMFailure: wrong calculation at testsbasic!");
}

void runTestsBasic() {
  testBasicAddition();
  testClangAddTest();
  testClangLoopSumTest();
  testClangSumPrimesTest();
  testClangFibTest();
  testClangPrintTest();
}