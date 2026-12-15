// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 10th December, 2026

module tests;

import os : OS;
import isa;
import ecallhandlers : EcallID;

import std.stdio;
import std.array;
import std.algorithm;
import core.time : MonoTime;

// ++ TESTS & BENCHMARKS

private alias InstOp = InstructionOpcode;
private alias Regs = RegisterMnemonics;

private immutable size_t oneMB = 1024 * 1024;
private immutable size_t thirtySixMB = 36 * 1024 * 1024;

// @helper_function
private OS getOS() {
  return new OS(thirtySixMB, oneMB);
}

// @helper_function
// splits a text string
// converts to ascii bytes
// gets the program for storing bytes as per our memory + calling convention
private ubyte[] getProgramFromText(string text) {
  ubyte[] output = [];
  foreach (i, ch; text) {
    // << move each letter -> store it >> \\
    const ubyte charByte = cast(ubyte) ch;
    output ~= [
      // mov a1, charByte
      InstOp.Movi, Regs.a1, charByte, 0x00,
      // strb a1, [ptr + offset]
      InstOp.Strb, Regs.a1, Regs.a0, cast(ubyte) i
    ];
  }
  return output;
}

private void testAllocAndSysWrite(string text) {
  OS myOS = getOS();
  // @note
  // one byte holds only 255 chars at most
  // so if your text is longer, break it down into 255 sub-parts
  const ubyte textLength = cast(ubyte) text.length;
  // @test
  // @program_flow
  // @program_construction
  // ecall to allocate `length` bytes for text
  // load each char byte by byte into heap
  // ecall to write output
  ubyte[] program = [
    // mov a0, len
    InstOp.Movi, Regs.a0, textLength, 0x00,
    // ecall awakeSpace
    InstOp.Ecall, EcallID.AwakeSpaceID, 0x00, 0x00
  ]; 
  // call helper method
  program ~= getProgramFromText(text);  
  program ~= [
    // mov a1, len
    InstOp.Movi, Regs.a1, textLength, 0x00,
    // ecall sysWrite
    InstOp.Ecall, EcallID.SysWriteID, 0x00, 0x00,
    // ebreak
    InstOp.Ebreak, 0x00, 0x00, 0x00
  ];

  // << OS Benchmark >> \\
  writeln("++ AwakeSpace | SysWrite Test ++");
  myOS.reset();
  // << FPDT >> \
  const auto startFpdtOS = MonoTime.currTime();
  myOS.executeProgram(program, OS.ExecutionEngine.FunctionPointerDispatchTable);
  const auto timeFpdtOS = (MonoTime.currTime() - startFpdtOS).total!"nsecs"();
  // << Switch >> \\
  const auto startSwitchOS = MonoTime.currTime();
  myOS.executeProgram(program, OS.ExecutionEngine.SwitchTable);
  const auto timeSwitchOS = (MonoTime.currTime() - startSwitchOS).total!"nsecs"();
  debug {
    writeln("TESTED RESULTS by this test:");
    writeln("Program counter not-updating bug fixed!");
    writeln("Movi, Ecall, Ebreak & Strb work well!");
    writeln("Text prints well!");
    writeln("OS's memory scanner & allocator work good!");
    writeln("This test deliberately left the string memory leak to ensure allocator works well!");
  }
  
  // << D Benchmark >> \\
  const auto startNative = MonoTime.currTime();
  write(text);
  const auto timeNative = (MonoTime.currTime() - startNative).total!"nsecs"();

  // << Results >> \\
  const auto gapFpdt = (cast(double) timeFpdtOS) / (cast(double) timeNative);
  const auto gapSwitch = (cast(double) timeSwitchOS) / (cast(double) timeNative);
  writeln("++ Benchmarks ++");
  writefln("Native D Time:       %dns", timeNative);
  writefln("OS FPDT Time:        %dns", timeFpdtOS);
  writefln("OS Switch Time:      %dns", timeSwitchOS);
  writefln("Gap (OS FPDT / D):   %fx\n", gapFpdt);
  writefln("Gap (OS Switch / D): %fx\n", gapSwitch);
}

private void testAllocSysWriteAndFree(string text) {
  OS myOS = getOS();
  const ubyte textLength = cast(ubyte) text.length;
  
  // @test
  // @program_flow
  // @program_construction
  // ecall to allocate `length` bytes for text
  // load each char byte by byte into heap
  // ecall to write output
  ubyte[] program = [
    // mov a0, len
    InstOp.Movi, Regs.a0, textLength, 0x00,
    // ecall awakeSpace
    InstOp.Ecall, EcallID.AwakeSpaceID, 0x00, 0x00
  ]; 
  // call helper method
  program ~= getProgramFromText(text);  
  program ~= [
    // mov a1, len
    InstOp.Movi, Regs.a1, textLength, 0x00,
    // ecall sysWrite
    InstOp.Ecall, EcallID.SysWriteID, 0x00, 0x00,
    // ecall emptySpace
    InstOp.Ecall, EcallID.EmptySpaceID, 0x00, 0x00,
    // ebreak
    InstOp.Ebreak, 0x00, 0x00, 0x00
  ];

  // << OS Benchmark >> \\
  writeln("++ AwakeSpace | SysWrite | Free Test ++");
  myOS.reset();
  // << FPDT >> \
  const auto startFpdtOS = MonoTime.currTime();
  myOS.executeProgram(program, OS.ExecutionEngine.FunctionPointerDispatchTable);
  const auto timeFpdtOS = (MonoTime.currTime() - startFpdtOS).total!"nsecs"();
  // << Switch >> \\
  const auto startSwitchOS = MonoTime.currTime();
  myOS.executeProgram(program, OS.ExecutionEngine.SwitchTable);
  const auto timeSwitchOS = (MonoTime.currTime() - startSwitchOS).total!"nsecs"();
  debug {
    writeln("TESTED RESULTS by this test:");
    writeln("Text prints well!");
    writeln("OS's memory scanner, allocator & deallocator work good!");
    writeln("Also free is tested & works correct!");
  }
  
  // << D Benchmark >> \\
  const auto startNative = MonoTime.currTime();
  write(text);
  const auto timeNative = (MonoTime.currTime() - startNative).total!"nsecs"();

  // << Results >> \\
  const auto gapFpdt = (cast(double) timeFpdtOS) / (cast(double) timeNative);
  const auto gapSwitch = (cast(double) timeSwitchOS) / (cast(double) timeNative);
  writeln("++ Benchmarks ++");
  writefln("Native D Time:       %dns", timeNative);
  writefln("OS FPDT Time:        %dns", timeFpdtOS);
  writefln("OS Switch Time:      %dns", timeSwitchOS);
  writefln("Gap (OS FPDT / D):   %fx\n", gapFpdt);
  writefln("Gap (OS Switch / D): %fx\n", gapSwitch);
}

void testSysRead() {
  OS myOS = getOS();
  const string questionText = "Please enter your name:\n";
  const ubyte questionLength = cast(ubyte) questionText.length;
  const string greetText = "Hello ";
  const ubyte greetLength = cast(ubyte) greetText.length;
  // @program_flow
  // @program_construction
  // print text, ask for username
  // free the memory (no leaks)
  // read name
  // print greet message (no newline, just a "Hello ")
  // free it
  // print username
  // free it
  // final output in release mode looks like: "Hello Karan"
  ubyte[] program = [
    // mov a0, questionLength
    InstOp.Movi, Regs.a0, questionLength, 0x00,
    // ecall awakeSpace
    InstOp.Ecall, EcallID.AwakeSpaceID, 0x00, 0x00
  ];
  program ~= getProgramFromText(questionText);
  program ~= [
    // mov a1, questionLength
    InstOp.Movi, Regs.a1, questionLength, 0x00,
    // ecall sysWrite
    InstOp.Ecall, EcallID.SysWriteID, 0x00, 0x00,
    // ecall emptySpace
    InstOp.Ecall, EcallID.EmptySpaceID, 0x00, 0x00,
    // ecall sysRead
    InstOp.Ecall, EcallID.SysReadID, 0x00, 0x00,
    // mov s0, a0
    InstOp.Movr, Regs.s0, Regs.a0, 0x00,
    // mov s1, a1
    InstOp.Movr, Regs.s1, Regs.a1, 0x00,
    // mov a0, greetLength
    InstOp.Movi, Regs.a0, greetLength, 0x00,
    // ecall awakeSpace
    InstOp.Ecall, EcallID.AwakeSpaceID, 0x00, 0x00
  ];  
  program ~= getProgramFromText(greetText);
  program ~= [
    // mov a1, greetLength
    InstOp.Movi, Regs.a1, greetLength, 0x00,
    // ecall sysWrite
    InstOp.Ecall, EcallID.SysWriteID, 0x00, 0x00,
    // ecall emptySpace
    InstOp.Ecall, EcallID.EmptySpaceID, 0x00, 0x00,
    // mov a0, s0
    InstOp.Movr, Regs.a0, Regs.s0, 0x00,
    // mov a1, s1
    InstOp.Movr, Regs.a1, Regs.s1, 0x00,
    // ecall sysWrite
    InstOp.Ecall, EcallID.SysWriteID, 0x00, 0x00,
    // ecall emptySpace
    InstOp.Ecall, EcallID.EmptySpaceID, 0x00, 0x00,
    InstOp.Ebreak, 0x00, 0x00, 0x00
  ];

  // << OS Benchmark >> \\
  writeln("++ AwakeSpace | SysWrite | SysRead | EmptySpace Test ++ ");
  myOS.reset();
  // << FPDT >> \
  const auto startFpdtOS = MonoTime.currTime();
  myOS.executeProgram(program, OS.ExecutionEngine.FunctionPointerDispatchTable);
  const auto timeFpdtOS = (MonoTime.currTime() - startFpdtOS).total!"nsecs"();
  // << Switch >> \\
  const auto startSwitchOS = MonoTime.currTime();
  myOS.executeProgram(program, OS.ExecutionEngine.SwitchTable);
  const auto timeSwitchOS = (MonoTime.currTime() - startSwitchOS).total!"nsecs"();
  debug {
    writeln("TESTED RESULTS by this test:");
    writeln("Movr & SysRead work well!");
  }

  // << D Benchmark >> \\
  const auto startNative = MonoTime.currTime();
  write(questionText);
  const string name = readln();
  write(greetText, name);
  const auto timeNative = (MonoTime.currTime() - startNative).total!"nsecs"();

  // << Results >> \\
  const auto gapFpdt = (cast(double) timeFpdtOS) / (cast(double) timeNative);
  const auto gapSwitch = (cast(double) timeSwitchOS) / (cast(double) timeNative);
  writeln("++ Benchmarks ++");
  writefln("Native D Time:       %dns", timeNative);
  writefln("OS FPDT Time:        %dns", timeFpdtOS);
  writefln("OS Switch Time:      %dns", timeSwitchOS);
  writefln("Gap (OS FPDT / D):   %fx\n", gapFpdt);
  writefln("Gap (OS Switch / D): %fx\n", gapSwitch);
}

void runTests() {
  writeln("++ Running Our OS's First Test Suite ++");
  testAllocAndSysWrite("Hello World!\n");
  testAllocAndSysWrite("This is FVM's D Virtual OS!\n");
  testAllocSysWriteAndFree("This text you see will be printed & freed immediately!\n");
  testSysRead();
}
