// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 9th December, 2026

module ecallhandlers;

import os : OS;
import isa;

import std.exception : enforce;
import std.stdio;

// ++ THIS FILE CONTAINS THE INDIVIDUAL HANDLERS FOR ECALLS
// ++ ISA.ECALL BINDS EACH

enum EcallID : ubyte {
  AwakeSpaceID = 0x01,
  EmptySpaceID = 0x02,
  SysWriteID   = 0x04,
  SysReadID    = 0x05,
}

// ++ 0x01 Ecall : awakeSpace ++ \\
// ++ talks to OS for a chunk of free heap memory ++ \\
// ++ structure: [ a0 = requestedSpace in bytes ] ++ \\
// ++ behaviour: [ writes the returned address into a0 (x13) ] ++ \\
// ++ returns the start pointer of newly allocated memory ++ \\
// ++ basically 'malloc' of our VM ++ \\
void awakeSpace(OS os) {
  const size_t requestedSpace = cast(size_t) os.read(13);
  const size_t startPointer = os.scanFreeSpace(requestedSpace);
  os.allocate(startPointer, requestedSpace);
  os.write(13, cast(ulong) startPointer);
}

// ++ 0x02 Ecall : emptySpace ++ \\
// ++ talks to OS to free a heap chunk referenced by its start pointer ++ \\
// ++ structure: [ a0 = referencePointer ] ++ \\
// ++ crashes if the reference pointer points to an already free memory ++ \\
// ++ basically 'free' of our VM ++ \\
void emptySpace(OS os) {
  const size_t refPointer = cast(size_t) os.read(13);
  os.deallocate(refPointer);
}

// ++ 0x04 Ecall: sysWrite ++ \\
// ++ reads the given length of bytes from start pointer and prints each ++ \\
// ++ structure: [ a0 = startPointer | a1 = length ] ++ \\
void sysWrite(OS os) {
  // << read values >> \\
  const size_t startPointer = cast(size_t) os.read(13);
  const size_t len = cast(size_t) os.read(14);
  const string outputText = cast(string) os.ram[startPointer.. startPointer + len];
  write(outputText);
}

// ++ 0x05 Ecall: sysRead ++ \\
// ++ reads user text input ++ \\
// ++ allocates space & writes those text bytes into memory ++ \\
// ++ structure: [ a0 = returns the startPointer of text bytes | a1 = returns the length of input text ] ++ \\
void sysRead(OS os) {
  // << read input >> \\
  const string userInput = readln();
  const size_t inputLength = userInput.length;
  // << allocate space >> \\
  const size_t startPointer = os.scanFreeSpace(inputLength);
  os.allocate(startPointer, inputLength);
  // << store in ram >> \\
  foreach(i, ch; userInput) {
    os.ram[startPointer + i] = cast(ubyte) ch;
  }
  // << return values to VM >> \\
  os.write(13, cast(ulong) startPointer);
  os.write(14, cast(ulong) inputLength);
}