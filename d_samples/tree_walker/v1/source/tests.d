// ॐ श्री गणेशाय नमः \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 19th December, 2026

module tests;

import soul;
import purify : Purifier;
import debugger : Debugger;
import consciousness : Consciousness;

import std.stdio : writeln, writefln;
import core.time : MonoTime;
import core.volatile : volatileLoad;

// @helper
// GC-allocates array on heap
// returns the pointer
// @note
// `.dup` prevents painful dangling pointer bugs
Block* newBlock(Statement[] stmts...) {
  return [stmts.dup].ptr;
}

void runAdditionTest(long max, ulong times) {
  // << D BASELINE >> \\
  const auto s0 = MonoTime.currTime();
  long sum = 0;
  foreach(_; 0 .. times) {
    sum = 0;
    foreach(i; 1 .. max + 1) {
      ulong using = cast(ulong) i;
      sum += cast(long) volatileLoad(&using);
    }
  }
  const auto t0 = (MonoTime.currTime - s0).total!"nsecs" / times;

  // << AST BENCHMARK >> \\
  /**
   * sample source code:
   * 
   * let sum = 0;
   * let counter = 1;
   * while (counter <= max) {
   *   sum = sum + counter;
   *   counter = counter + 1;
   * }
   * 
   */
  const Block* program = newBlock([
    Statement(VariableDeclaration("sum", new Expression(Element(long(0))))),
    Statement(VariableDeclaration("counter", new Expression(Element(long(1))))),
    Statement(While(
      new Expression(BinaryExpression(
        new Expression(VariableAccess("counter")),
        BinaryOperator.Le,
        new Expression(Element(long(max)))
      )),
      newBlock([
        Statement(VariableReassignment(
          "sum",
          new Expression(BinaryExpression(
            new Expression(VariableAccess("sum")),
            BinaryOperator.Add,
            new Expression(VariableAccess("counter"))
          ))
        )),
        Statement(VariableReassignment(
          "counter",
          new Expression(BinaryExpression(
            new Expression(VariableAccess("counter")),
            BinaryOperator.Add,
            new Expression(Element(long(1)))
          ))
        ))
      ])
    ))
  ]);
  
  auto purifier = new Purifier(program);
  auto debugger = new Debugger();
  debug writeln("Hand-crafted debugger:\n", debugger.debugBlock(program));
  const ConsBlock* purifiedProgram = purifier.purifyProgram();
  debug writeln("Hand-crafted debugger:\n", debugger.debugConsBlock(purifiedProgram));
  auto cons = new Consciousness(purifiedProgram);

  const auto s1 = MonoTime.currTime();
  foreach (_; 0 .. times) {
    cons.empty();
    cons.execute();
  }
  const auto t1 = (MonoTime.currTime() - s1).total!"nsecs" / times;
  
  // << RESULTS >> \\
  const double gap = cast(double) t1 / cast(double) t0;
  writeln("++ Addition Test ++");
  writefln("++ Max: %d | Times: %d ++", max, times);
  writeln("D Sum:    ", sum);
  writeln("AST Sum:  ", cons.get(0));
  writefln("D Average Time:   %dns", t0);
  writefln("AST Average Time: %dns", t1);
  writefln("Gap (AST / D):    %fx\n", gap);
}

void runFactorialTest(long number, ulong times) {
  // << D BASELINE >> \\
  const auto s0 = MonoTime.currTime();
  long product = 1;
  foreach(_; 0 .. times) {
    product = 1;
    foreach(i; 1 .. number + 1) {
      ulong using = cast(ulong) i;
      product *= cast(long) volatileLoad(&using);
    }
  }
  const auto t0 = (MonoTime.currTime - s0).total!"nsecs" / times;

  // << AST BENCHMARK >> \\
  /**
   * sample source code:
   * 
   * let product = 1;
   * let counter = 1;
   * while (counter <= number) {
   *   product = product * counter;
   *   counter = counter + 1;
   * }
   * 
   */
  const Block* program = newBlock([
    Statement(VariableDeclaration("product", new Expression(Element(long(1))))),
    Statement(VariableDeclaration("counter", new Expression(Element(long(1))))),
    Statement(While(
      new Expression(BinaryExpression(
        new Expression(VariableAccess("counter")),
        BinaryOperator.Le,
        new Expression(Element(long(number)))
      )),
      newBlock([
        Statement(VariableReassignment(
          "product",
          new Expression(BinaryExpression(
            new Expression(VariableAccess("product")),
            BinaryOperator.Mul,
            new Expression(VariableAccess("counter"))
          ))
        )),
        Statement(VariableReassignment(
          "counter",
          new Expression(BinaryExpression(
            new Expression(VariableAccess("counter")),
            BinaryOperator.Add,
            new Expression(Element(long(1)))
          ))
        ))
      ])
    ))
  ]);
  
  auto purifier = new Purifier(program);
  auto debugger = new Debugger();
  debug writeln("Hand-crafted debugger:\n", debugger.debugBlock(program));
  const ConsBlock* purifiedProgram = purifier.purifyProgram();
  debug writeln("Hand-crafted debugger:\n", debugger.debugConsBlock(purifiedProgram));
  auto cons = new Consciousness(purifiedProgram);

  const auto s1 = MonoTime.currTime();
  foreach (_; 0 .. times) {
    cons.empty();
    cons.execute();
  }
  const auto t1 = (MonoTime.currTime() - s1).total!"nsecs" / times;
  
  // << RESULTS >> \\
  const double gap = cast(double) t1 / cast(double) t0;
  writeln("++ Factorial Test ++");
  writefln("++ Number: %d | Times: %d ++", number, times);
  writeln("D Factorial:    ", product);
  writeln("AST Factorial:  ", cons.get(0));
  writefln("D Average Time:   %dns", t0);
  writefln("AST Average Time: %dns", t1);
  writefln("Gap (AST / D):    %fx\n", gap);
}
  
void runCollatzTest(long number, ulong times) {
  // << D BASELINE >> \\
  long collatzSteps(long num) {
    long temp = num;
    long steps = 0;
    while (temp != 1) {
      ulong using = cast(ulong) temp;
      if (temp % 2 == 0) {
        temp = cast(long) volatileLoad(&using) / 2;
      } else {
        temp = 3 * cast(long) volatileLoad(&using) + 1;
      }
      steps++;
    }
    return steps;
  }
  
  const auto s0 = MonoTime.currTime();
  long steps = 0;
  foreach(_; 0 .. times) {
    steps = collatzSteps(number);
  }
  const auto t0 = (MonoTime.currTime - s0).total!"nsecs" / times;

  // << AST BENCHMARK >> \\
  /**
   * sample source code:
   * 
   * let temp = number;
   * let steps = 0;
   * while (temp != 1) {
   *   if (temp % 2 == 0) {
   *     temp = temp / 2;
   *   } else {
   *     temp = 3 * temp;
   *     temp = temp + 1;
   *   }
   *   steps = steps + 1;
   * }
   * 
   */
  const Block* program = newBlock([
    Statement(VariableDeclaration("temp", new Expression(Element(long(number))))),
    Statement(VariableDeclaration("steps", new Expression(Element(long(0))))),
    Statement(While(
      new Expression(BinaryExpression(
        new Expression(VariableAccess("temp")),
        BinaryOperator.Ne,
        new Expression(Element(long(1)))
      )),
      newBlock([
        // if temp % 2 == 0
        Statement(IfElse(
          new Expression(BinaryExpression(
            new Expression(BinaryExpression(
              new Expression(VariableAccess("temp")),
              BinaryOperator.Rem,
              new Expression(Element(long(2)))
            )),
            BinaryOperator.Eq,
            new Expression(Element(long(0)))
          )),
          newBlock([
            Statement(VariableReassignment(
              "temp",
              new Expression(BinaryExpression(
                new Expression(VariableAccess("temp")),
                BinaryOperator.Div,
                new Expression(Element(long(2)))
              ))
            ))
          ]),
          newBlock([
            Statement(VariableReassignment(
              "temp",
              new Expression(BinaryExpression(
                new Expression(Element(long(3))),
                BinaryOperator.Mul,
                new Expression(VariableAccess("temp"))
              ))
            )),
            Statement(VariableReassignment(
              "temp",
              new Expression(BinaryExpression(
                new Expression(VariableAccess("temp")),
                BinaryOperator.Add,
                new Expression(Element(long(1)))
              ))
            ))
          ])        
        )),
        Statement(VariableReassignment(
          "steps",
          new Expression(BinaryExpression(
            new Expression(VariableAccess("steps")),
            BinaryOperator.Add,
            new Expression(Element(long(1)))
          ))
        ))
      ])
    ))
  ]);
  
  auto purifier = new Purifier(program);
  auto debugger = new Debugger();
  debug writeln("Hand-crafted debugger:\n", debugger.debugBlock(program));
  const ConsBlock* purifiedProgram = purifier.purifyProgram();
  debug writeln("Hand-crafted debugger:\n", debugger.debugConsBlock(purifiedProgram));
  auto cons = new Consciousness(purifiedProgram);

  const auto s1 = MonoTime.currTime();
  foreach (_; 0 .. times) {
    cons.empty();
    cons.execute();
  }
  const auto t1 = (MonoTime.currTime() - s1).total!"nsecs" / times;
  
  // << RESULTS >> \\
  const double gap = cast(double) t1 / cast(double) t0;
  writeln("++ Collatz Test ++");
  writefln("++ Number: %d | Times: %d ++", number, times);
  writeln("D Steps:    ", steps);
  writeln("AST Steps:  ", cons.get(1));
  writefln("D Average Time:   %dns", t0);
  writefln("AST Average Time: %dns", t1);
  writefln("Gap (AST / D):    %fx\n", gap);
}

void runTests() {
  runAdditionTest(10, 100);
  runAdditionTest(100, 100);
  runAdditionTest(1000, 100);
  
  runFactorialTest(5, 100);
  runFactorialTest(10, 100);
  runFactorialTest(20, 100);
  
  runCollatzTest(7, 1);
  runCollatzTest(55, 100);
  runCollatzTest(1019, 100);
}