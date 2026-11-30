// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 26th November, 2026

module tests.testsclang;

import std.file : read;
import std.stdio;

import vm;
import isa.isaexecution : BinaryProgram;

BinaryProgram loadBinWords(string path) {
  auto raw = cast(const ubyte[]) read(path);
  BinaryProgram words;
  size_t paddedLen = ((raw.length + 3) / 4) * 4;
  words.reserve(paddedLen / 4);

  // << padding for 4-byte alignment >> \\
  for (size_t i = 0; i < paddedLen; i += 4) {
    const ubyte b0 = (i + 0 < raw.length) ? raw[i + 0] : 0;
    const ubyte b1 = (i + 1 < raw.length) ? raw[i + 1] : 0;
    const ubyte b2 = (i + 2 < raw.length) ? raw[i + 2] : 0;
    const ubyte b3 = (i + 3 < raw.length) ? raw[i + 3] : 0;
    uint word = cast(uint) b0
              | (cast(uint) b1 << 8)
              | (cast(uint) b2 << 16)
              | (cast(uint) b3 << 24);
    words ~= word;
  }
  return words;
}

/*
 ➜  tests clang --target=riscv32-unknown-elf -march=rv32i -mabi=ilp32 -O0 -ffreestanding -fno-pic -S add_test.c -o add_test.s
cat add_test.s

        .attribute      4, 16
        .attribute      5, "rv32i2p1"
        .file   "add_test.c"
        .text
        .globl  add_test                        # -- Begin function add_test
        .p2align        2
        .type   add_test,@function
add_test:                               # @add_test
# %bb.0:
        addi    sp, sp, -32
        sw      ra, 28(sp)                      # 4-byte Folded Spill
        sw      s0, 24(sp)                      # 4-byte Folded Spill
        addi    s0, sp, 32
        sw      a0, -12(s0)
        sw      a1, -16(s0)
        lw      a0, -12(s0)
        lw      a1, -16(s0)
        add     a0, a0, a1
        sw      a0, -20(s0)
        lw      a0, -20(s0)
        addi    a0, a0, -5
        sw      a0, -24(s0)
        #APP
        ebreak
        #NO_APP
        lw      a0, -24(s0)
        lw      ra, 28(sp)                      # 4-byte Folded Reload
        lw      s0, 24(sp)                      # 4-byte Folded Reload
        addi    sp, sp, 32
        ret
.Lfunc_end0:
        .size   add_test, .Lfunc_end0-add_test

      # -- End function
        .ident  "clang version 21.1.8"
        .section        ".note.GNU-stack","",@progbits
        .addrsig
➜  tests ls
add_test.c  add_test.s  testsbasic.d
➜  tests clang --target=riscv32-unknown-elf -march=rv32i -mabi=ilp32 -O0 -ffreestanding -fno-pic -c add_test.c -o add_test.o
llvm-objcopy -O binary -j .text add_test.o add_test.bin

➜  tests ls
add_test.bin  add_test.s
add_test.c    testsbasic.d
add_test.o
➜  tests od -tx4 -An add_test.bin

 fe010113 00112e23 00812c23 02010413
 fea42a23 feb42823 ff442503 ff042583
 00b50533 fea42623 fec42503 ffb50513
 fea42423 00100073 fe842503 01c12083
 01812403 02010113 00008067
 */
void testClangAddTest() {
  auto program = loadBinWords("./source/tests/addtestc/add_test.bin");

  // instantiate VM of 16 MB, give 2 MB to stack
  auto myVM = VM(16 * 1024 * 1024, 2 * 1024 * 1024);
  myVM.reset();

  // Pass arguments: add_test(20, 15) -> sum = 35, diff = 30
  myVM.registers.writeX(10, 20); // a0 = x10
  myVM.registers.writeX(11, 15); // a1 = x11

  myVM.executeProgram(program);

  // s0 (x8) is frame pointer; local `diff` was stored at -24(s0)
  const size_t s0 = cast(size_t) myVM.registers.readX(8);
  const size_t diffAddr = s0 - 24;
  const int result = cast(int)(
    cast(uint) myVM.mem[diffAddr]
    | (cast(uint) myVM.mem[diffAddr + 1] << 8)
    | (cast(uint) myVM.mem[diffAddr + 2] << 16)
    | (cast(uint) myVM.mem[diffAddr + 3] << 24)
  );

  writeln("C Clang add test:");
  writeln("Diff at -24(s0) = ", result);
  writeln("Expected output: 30.\n");
  assert(result == 30, "VMFailure: unexpected result from clang add_test.bin!\n");
}

/*

➜  loopsumc clang --target=riscv32-unknown-elf -march=rv32i -mabi=ilp32 -O0 -ffreestanding -fno-pic -S loop_sum.c -o loop_sum.s                 cat loop_sum.s                      clang --target=riscv32-unknown-elf -march=rv32i -mabi=ilp32 -O0 -ffreestanding -fno-pic -c loop_sum.c -o loop_sum.o
llvm-objcopy -O binary -j .text loop_sum.o loop_sum.bin                 od -tx4 -An loop_sum.bin
        .attribute      4, 16
        .attribute      5, "rv32i2p1"
    .file   "loop_sum.c"                .text
        .globl  loop_sum                        # -- Begin function loop_sum
        .p2align        2
        .type   loop_sum,@function
loop_sum:                               # @loop_sum                     # %bb.0:                                    addi    sp, sp, -32                 sw      ra, 28(sp)                      # 4-byte Folded Spill           sw      s0, 24(sp)                      # 4-byte Folded Spill
        addi    s0, sp, 32
        sw      a0, -12(s0)                 li      a0, 0                       sw      a0, -16(s0)
        li      a0, 1                       sw      a0, -20(s0)                 j       .LBB0_1
.LBB0_1:                                # =>This Inner Loop Header: Depth=1
        lw      a1, -20(s0)
        lw      a0, -12(s0)                 blt     a0, a1, .LBB0_4             j       .LBB0_2
.LBB0_2:                                #   in Loop: Header=BB0_1 Depth=1
        lw      a1, -20(s0)
        lw      a0, -16(s0)
        add     a0, a0, a1
        sw      a0, -16(s0)
        j       .LBB0_3
.LBB0_3:                                #   in Loop: Header=BB0_1 Depth=1
        lw      a0, -20(s0)
        addi    a0, a0, 1
        sw      a0, -20(s0)
        j       .LBB0_1
.LBB0_4:
        #APP
        ebreak
        #NO_APP
        lw      a0, -16(s0)                 lw      ra, 28(sp)                      # 4-byte Folded Reload          lw      s0, 24(sp)                      # 4-byte Folded Reload          addi    sp, sp, 32
        ret
.Lfunc_end0:
        .size   loop_sum, .Lfunc_end0-loop_sum

    # -- End function
        .ident  "clang version 21.1.8"
        .section        ".note.GNU-stack","",@progbits                          .addrsig                     fe010113 00112e23 00812c23 02010413 fea42a23 00000513 fea42823 00100513
 fea42623 0040006f fec42583 ff442503
 02b54663 0040006f fec42583 ff042503
 00b50533 fea42823 0040006f fec42503 00150513 fea42623 fd1ff06f 00100073 ff042503 01c12083 01812403 02010113 00008067
➜  loopsumc ls
loop_sum.bin  loop_sum.o            loop_sum.c    loop_sum.s  

*/
void testClangLoopSumTest() {
  auto program = loadBinWords("./source/tests/loopsumc/loop_sum.bin");

  // instantiate VM of 16 MB, give 2 MB to stack
  auto myVM = VM(16 * 1024 * 1024, 2 * 1024 * 1024);
  myVM.reset();

  // Pass arguments: loop_sum(20) = 210
  myVM.registers.writeX(10, 20); // a0 = x10

  myVM.executeProgram(program);

  // s0 (x8) is frame pointer; local `total` was stored at -16(s0)
  const size_t s0 = cast(size_t) myVM.registers.readX(8) - 16;
  const uint result = (
    cast(uint) myVM.mem[s0]
    | (cast(uint) myVM.mem[s0 + 1] << 8)
    | (cast(uint) myVM.mem[s0 + 2] << 16)
    | (cast(uint) myVM.mem[s0 + 3] << 24)
  );

  writeln("C Clang loop sum test:");
  writeln("Sum(20) at -16(s0) = ", result);
  writeln("Expected output: 210.\n");
  assert(result == 210, "VMFailure: unexpected result from clang loop_sum.bin!\n");
}

void testClangSumPrimesTest() {
  // 1 = true / 0 = false
  int is_prime(int num) {
    if (num <= 1) {
      return 0;
    } else if (num <= 3) {
      return 1;
    } else {
      int limit = num / 2;
      for (int k = 2; k <= limit; k++) {
        if (num % k == 0) {
          return 0;
        }
      }
      return 1;
    }
  }

  int sum_primes(int index) {
    int sum = 0;
    int counter = 0;
    int candidate = 2;
    while (counter < index) {
      while (!is_prime(candidate)) {
        candidate++;
      }
      sum += candidate;
      candidate++;
      counter++;
    }
    return sum;
  }
  auto program = loadBinWords("./source/tests/sumprimesc/sum_primes.bin");

  // instantiate VM of 16 MB, give 2 MB to stack
  auto myVM = VM(16 * 1024 * 1024, 2 * 1024 * 1024);
  myVM.reset();

  // Pass arguments: sum_primes(10)
  myVM.registers.writeX(10, 10); // a0 = x10

  myVM.executeProgram(program);

  // s0 (x8) is frame pointer; local `total` was stored at -16(s0)
  const size_t s0 = cast(size_t) myVM.registers.readX(8) - 16;
  const uint result = (
    cast(uint) myVM.mem[s0]
    | (cast(uint) myVM.mem[s0 + 1] << 8)
    | (cast(uint) myVM.mem[s0 + 2] << 16)
    | (cast(uint) myVM.mem[s0 + 3] << 24)
  );

  writeln("C Clang primes sum test:");
  writeln("SumPrimes(10) at -16(s0) = ", result);
  writefln("Expected output: %d.\n", sum_primes(10));
  assert(result == sum_primes(10), "VMFailure: unexpected result from clang sum_primes.bin!\n");
}

/*

clang --target=riscv32-unknown-elf -march=rv32i -mabi=ilp32 -O0 -ffreestanding -fno-pic -ffunction-sections -nostdlib -Wl,-T,linker.ld fib.c -o fib.elf
llvm-objcopy -O binary -j .text fib.elf fib.bin

*/
void testClangFibTest() {
  int fib(int i) {
    if (i <= 1) {
      return i;
    } else {
      return fib(i - 1) + fib(i - 2);
    }
  }
  
  auto program = loadBinWords("./source/tests/fibc/fib.bin");

  // instantiate VM of 16 MB, give 2 MB to stack
  auto myVM = VM(16 * 1024 * 1024, 2 * 1024 * 1024);
  myVM.reset();

  // Pass arguments: fib(15)
  myVM.registers.writeX(10, 15); // a0 = x10

  myVM.executeProgram(program);

  // s0 (x8) is frame pointer; local `total` was stored at -16(s0)
  const size_t s0 = cast(size_t) myVM.registers.readX(8) - 16;
  const uint result = (
    cast(uint) myVM.mem[s0]
    | (cast(uint) myVM.mem[s0 + 1] << 8)
    | (cast(uint) myVM.mem[s0 + 2] << 16)
    | (cast(uint) myVM.mem[s0 + 3] << 24)
  );

  writeln("C Clang fibonacci test:");
  writeln("Fib(15) at -16(s0) = ", result);
  writefln("Expected output: %d.\n", fib(15));
  assert(result == fib(15), "VMFailure: unexpected result from clang sum_primes.bin!\n");
}

void testClangPrintTest() { 
  auto program = loadBinWords("./source/tests/printc/hello.bin");

  // instantiate VM of 16 MB, give 2 MB to stack
  auto myVM = VM(16 * 1024 * 1024, 2 * 1024 * 1024);
  myVM.reset();
  myVM.executeProgram(program);  
}
