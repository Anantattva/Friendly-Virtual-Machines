// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 28th November, 2026

module isa.ecallhandlers;

import std.stdio : write, stdout;
import vm : VM;

// NOTE:
// this file contains ecalls id
// and also dedicated functiona for each id

// @usage @design
// isa.isaexecution wires up these into a final switch statement

immutable enum LinuxEcallsID : uint {
  sysWrite = 64,   // 0x40
  sysExit  = 93    // 0x5D
}

void ecallSysWrite(ref VM vm) {
  // << get arguments >> \\
  const uint fd = vm.registers.readX(10);
  const uint ptr = vm.registers.readX(11);
  const uint len = vm.registers.readX(12);

  // 1 = stdout | 2 = stderr
  if (fd == 1 || fd == 2) {
    assert(cast(ulong) ptr + len <= vm.mem.length, "\nVMError::EcallError::MemoryError: sysWrite out of bounds!\n");
    write(cast(const(char)[]) vm.mem[ptr .. ptr + len]);
    stdout.flush();
    vm.registers.writeX(10, len); // sysWrite returns with length of string written out ON SUCCESS; otherwise -1 ON FAILURE
  }
}

void ecallSysExit(ref VM vm) @nogc pure nothrow {
  vm.state.isRunning = false;
}