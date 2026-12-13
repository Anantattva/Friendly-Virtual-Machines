// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 9th December, 2026

/*
 * ++ THE LEARNING AIM ++
 * This experimental VM is intended to learn Assembly, Assembler & Bytecode Interpreters more deeply.
 * 
 * ++ THE MODEL ++
 * The primary idea is to build a RISC-style VM that simulates a virtual OS/CPU.
 *   - It aims to use a flat stream of `ubyte[]` array as its program.
 *   - It doesnt go through the 'decode' phase and executes the precoded program directly via the 'Program Counter' 'PC'.
 *   
 * ++ THE DESIGN ++
 * This version visions to move beyond basic arithmetic, branching & recursions.
 * Instead, also provide:
 *   - ecalls
 *   - text handling
 *   - stack frames
 *   - heap management
 * 
 * Each instruction is 4 byte or 32 bits long. (classic RISC design)
 * Uses 32 64-bit registers
 * Implements 20 instructions
 * Implements 4 ecalls or syscalls:
 *   - awakeSpace (malloc)    0x01
 *   - emptySpace (free)      0x02
 *   - sysWrite   (printf)    0x04
 *   - sysRead    (scanf)     0x05
 * 
 * ++ ALL TESTS PASSED & WORK BEAUTIFULLY ++
 */

module main;

import tests : runTests;

void main() {
  runTests();
}