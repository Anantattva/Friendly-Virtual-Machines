// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 8th December, 2026

module os;

import isa : dispatchTable, executeViaSwitchTable;

import std.stdio;
import std.exception : enforce;
import std.format : format;
import std.algorithm : remove;

// ++ OUR VIRTUAL OPERATING SYSTEM IS HERE

/*
 * ++ Calling Convention ++
 * Our Virtual OS/CPU uses a similar calling convention as RISC-V ( though not exact ):
 *   - x0 (zr):   zero register;    reads zero; writes are discarded;
 *   - x1 (ra):   return address;
 *   - x2 (sp):   stack pointer;
 *   - x3 (gp):   global pointer;
 *   - x4 (tp):   thread pointer;
 *   - x5 (fp):   frame pointer;
 * 
 *   ++ temporaries
 *   - x6 .. x12 (t0 .. t6)
 * 
 *   ++ function arguments/return values
 *   - x13 .. x20 (a0 .. a7)
 * 
 *   ++ saved
 *   - x21 .. x31 (s0 .. s10)
 * 
 */

class OS {
  ubyte[] ram;             // random access memory
  size_t pc = 0;           // program counter
  ulong[32] registers;     // 32 64-bit registers
  size_t stackLimit;       // stack pointer should NOT fall below this boundary; or we get a stack overflow
  size_t heapStart = 0;    // heap memory should NOT exist before this - its reserved for program code ONLY
  State state;
  
  // this vector represents the slots of heap memory that are occupied
  // we scan this for our custom malloc/realloc/free
  AllocatedMemory[] occupiedSpace;

  // this enum holds the Variant for execution engine
  // we support two engines:
  //   ++ Function Pointer Dispatch Table
  //   ++ Switch Table
  // Both take O(1) time
  // FINALLY LETS FIND WHICH IS FASTER BY ACTUAL TESTING
  enum ExecutionEngine {
    FunctionPointerDispatchTable,
    SwitchTable,
  }
  
  this(size_t memorySize, size_t stackSize) {
    // << initialize empty memory slots >> \\
    this.ram.length = memorySize;
    this.ram[] = 0;

    // << initialize pc & sp >> \\
    this.registers[] = 0;
    this.registers[2] = cast(ulong) memorySize; // stack pointer defaults to memory end

    // << initialize stack limit >> \\
    // @convention
    // we require heap/free memory to be atleast 35 times greater than stack
    enforce(36 * stackSize <= memorySize, "OSError::InitializationError: Stack limit convention violated! Please ensure 36 * stackSize < memorySize!\n");
    this.stackLimit = memorySize - stackSize;
    this.occupiedSpace.length = 0;
    debug {
      writeln("OS successfully awakened!");
      writeln("RAM Size: ", this.ram.length);
      writeln("Registers: ", this.registers);
    }
  }

  // ++ READ/WRITE METHODS ++ \\
  
  ulong read(size_t index) {
    enforce(index < 31, format("OSError::InvalidReadIndexError: Invalid index %d caught at read!\n", index));
    // << x0 reads zero >> \\
    if (index == 0) {
      return 0;
    } else {
      return this.registers[index];
    }
  }

  void write(size_t index, ulong newValue) {
    enforce(index < 31, format("OSError::InvalidWriteIndexError: Invalid index %d caught at write!\n", index));
    // << writes to x0 are discarded >> \\
    if (index == 0) {
      return;
    } else {
      this.registers[index] = newValue;
    }
  }

  // ++ PROGRAM/EXECUTION METHODS ++ \\
  
  void loadProgramIntoMemory(ubyte[] program) {
    // @convention
    // we require program size too, to be atleast 36 times smaller than total memory as a good margin of safety
    enforce(36 * program.length <= this.ram.length, "OSError::OversizedProgram: Program size violated the memory convention, ensure 36 * program.length <= ram.length!\n");
    foreach (i, programByte; program) {
      this.ram[i] = programByte;
    }
    this.heapStart = program.length;
    debug {
      writeln("Program loaded! Size: ", program.length);
    }
  }

  void executeProgram(ubyte[] program, ExecutionEngine style) {
    debug writeln("Execution Style: ", style);
    loadProgramIntoMemory(program);
    this.pc = 0;
    size_t opcode = 0;
    size_t oldPC = this.pc;
    this.state.isRunning = true;
    while (this.state.isRunning && this.pc < program.length) {
      // @important
      // NEVER forget to track oldPC
      // bug caused by this took 2 hours to track, trace & find
      oldPC = this.pc;
      // << check style >> \\
      final switch (style) {      
        case this.ExecutionEngine.FunctionPointerDispatchTable:
          // << get opcode -> get function pointer -> pass os reference & execute >> \\
          opcode = cast(size_t) this.ram[this.pc];
          dispatchTable[opcode](this);
          break;
        case this.ExecutionEngine.SwitchTable:
          executeViaSwitchTable(this);
          break;
      }
      // << @design update PC only if instruction didnt change it >> \\
      // << @safety this ensure we never incur "i forgot to update pc" bugs >> \\
      // << also provides a cleaner codebase >> \\
      if (oldPC == this.pc) {
        this.pc += 4;
      }
    }
    debug {
      // @debug @design
      // helpful to see memory leaks & unfreed garbage heap
      writeln("Occupied heap state after execution: ", this.occupiedSpace);
      writeln("Program executed successfully!");
    }
  }

  // ++ MEMORY METHODS ++ \\
  // ++ HELPS IN SCANNING, ALLOCATION & DEALLOCATION ++ \\
  
  // @helper_method
  // @scanner
  
  // scans linearly for free space
  // returns the start pointer to the free chunk
  // similar to a simple & dumb bump allocator
  // takes O(1) time
  size_t scanFreeSpace(size_t requestedSpace) {
    // @design
    // @compiler_tips
    // @clean_codebase
    // line/block annotated with `debug` or `debug {}` compiles only in debug mode
    // compiler omits these in release mode
    debug writeln("OS.scanFreeSpace was called: ", requestedSpace);
    const auto len = this.occupiedSpace.length;
    size_t foundValue = 0;
    if (len == 0) {
      // << base case: start if empty >> \\
      foundValue = this.heapStart;
    } else {
      // << next case: check if space between heapStart & first occupied >> \\
      const auto occ0 = this.occupiedSpace[0];
      const auto diff0 = occ0.pointerStart - this.heapStart;
      if (diff0 > requestedSpace) {
        foundValue = this.heapStart;
      }

      // << final case: allocate & append at end >> \\
      const auto occFinal = this.occupiedSpace[$ - 1];
      const auto diffFinal = this.stackLimit - occFinal.pointerEnd;
      enforce(diffFinal > requestedSpace, "OSError::OutOfMemoryError: Heap overfull! Empty of free memory!\n");
      foundValue = occFinal.pointerEnd;
    }
    debug writeln("OS.scanFreeSpace search successful: ", foundValue);
    return foundValue;
  }

  // @allocator
  void allocate(size_t start, size_t space) {
    debug writeln("OS.allocate was called: ", start, ", ", space);
    const auto newSpace = new AllocatedMemory(start, start + space);
    this.occupiedSpace ~= *newSpace;
  }

  // @deallocator
  // @design
  // runs a simple matching loop to validate that reference pointer points to a valid occupied heap chunk
  // takes O(n) time
  void deallocate(size_t refPointer) {
    debug writeln("OS.deallocate was called: ", refPointer);
    bool isValidRef = false;
    size_t target = 0;
    foreach(i, occ; this.occupiedSpace) {
      if (occ.pointerStart == refPointer) {
        isValidRef = true;
        target = i;
        break;
      }
    }
    // @design
    // the OS deliberately crashes when trying to free a pointer that doesnt point to any valid memory
    // catches explicitly associated undefined behaviours & double-free bugs
    enforce(isValidRef == true, "OSError::InvalidDeallocationError: Tried to free an already free memory!\n");
    // @note
    // .remove doesnt mutate the vector at place
    // instead it removes the specified elements by index & returns the new vector
    // so we explicitly reassign back to old pointer
    this.occupiedSpace = this.occupiedSpace.remove(target);
  }

  // @helper_method
  // resets OS back to default/initial state
  void reset() {
    this.ram[] = 0;
    this.pc = 0;
    this.registers[] = 0;
    this.registers[2] = this.ram.length;
    this.heapStart = 0;
    this.state.reset();
  }
}

// @helper
// contains flags/bools representing OS/CPU/Execution state
struct State {
  bool isRunning = false;
  bool equalFlag = false;
  bool greaterThanFlag = false;
  bool lessThanFlag = false;

  // @helper_method
  // resets back State to default/initial state
  void reset() {
    this.isRunning = false;
    this.equalFlag = false;
    this.greaterThanFlag = false;
    this.lessThanFlag = false;
  }
}

// @helper
// @data_struct
// we use a vector of this struct to track heap memory allocated by the program
struct AllocatedMemory {
  size_t pointerStart;
  size_t pointerEnd;
}
