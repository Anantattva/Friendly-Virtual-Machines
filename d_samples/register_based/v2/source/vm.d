// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 25th November, 2026

module vm;

import std.stdio;
import std.format;
import std.exception;

import isa.isadecoder : decode;
import isa.isaexecution : BinaryProgram, execute;

struct State {
  bool isRunning = false;
}

struct Registers {
  uint[32]  x = 0;       // integer registers
  float[32] f = 0.0;     // float registers

  // ++ read functions ++ \\
  uint readX(size_t index) {
    assert(index < 32, format("\nVMError::OutOfBoundsError: Invalid index %s found at `readX`.\n", index));
    return x[index];
  }

  float readF(size_t index) {
    assert(index < 32, format("\nVMError::OutOfBoundsError: Invalid index %s found at `readF`.\n", index));
    return f[index];
  }

  // ++ write functions ++ \\
  void writeX(size_t index, const uint newValue) {
    assert(index < 32, format("\nVMError::OutOfBoundsError: Invalid index %s found at `writeX`.\n", index));
    if (index == 0) return;  // writes to x0 are discarded
    x[index] = newValue;
  }

  void writeF(size_t index, const float newValue) {
    assert(index < 32, format("\nVMError::OutOfBoundsError: Invalid index %s found at `writeF`.\n", index));
    f[index] = newValue;
  }
}

struct VM {
  State state;
  Registers registers;
  ubyte[] mem;               // memory
  size_t pc = 0;             // program_counter
  size_t stackEnd = 0;       // also heap end
  size_t heapStart = 0;

  this(size_t memSize, size_t stackSize) {
    mem = new ubyte[memSize];
    assert(memSize > stackSize, "\nVMError::VMInstantiationError::MemoryError: requested stack size exceeds memory size.\n");
    stackEnd = memSize - stackSize;
    registers.writeX(2, cast(uint) memSize); // sp/stack_pointer/rx2 = stack_start/memory_end
  }

  void loadProgramIntoMemory(ref const BinaryProgram program) @nogc nothrow {
    // << check & resolve program size >> \\
    const size_t neededSize = 4 * program.length;
    assert(neededSize <= mem.length, "\nVMError::MemoryError: program size exceeded memory capacity!\n");
    // << load into memory bytes >> \\
    foreach(i, inst; program) {
      mem[4 * i]     = cast(ubyte)(inst & 0xFF);
      mem[4 * i + 1] = cast(ubyte)((inst >> 8) & 0xFF);
      mem[4 * i + 2] = cast(ubyte)((inst >> 16) & 0xFF);
      mem[4 * i + 3] = cast(ubyte)((inst >> 24) & 0xFF);
    }
    heapStart = neededSize;
  }

  uint fetchInst() {
    assert(pc + 4 <= mem.length, "\nVMError::OutOfBoundsError: pc exceeded memory size!\n");
    return cast(uint) mem[pc]
      | (cast(uint) mem[pc + 1] << 8)
      | (cast(uint) mem[pc + 2] << 16)
      | (cast(uint) mem[pc + 3] << 24);
  }

  void executeProgram(ref const BinaryProgram program) {
    state.isRunning = true;
    loadProgramIntoMemory(program);
    while (state.isRunning && pc + 4 <= 4 * program.length) {
      auto decoded = decode(fetchInst());
      execute(decoded, this);
    }
  }

  void reset() {
    state.isRunning = false;
    registers.x[] = 0;
    registers.f[] = 0.0;
    mem[] = 0;
    pc = 0;
    registers.writeX(2, cast(uint) mem.length);
  }
}

