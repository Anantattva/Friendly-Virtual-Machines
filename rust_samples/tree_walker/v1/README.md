<div align="center">

## 🌳 FVM Rust Tree Walker V1

### *Typed AST · Lexical-style scopes · Reference-counted functions · Benchmarked against native Rust*

<br/>

![Language](https://img.shields.io/badge/language-Rust-orange?style=for-the-badge&logo=rust&logoColor=white)
![Dependencies](https://img.shields.io/badge/dependencies-zero-success?style=for-the-badge)
![Execution](https://img.shields.io/badge/execution-tree--walking-blueviolet?style=for-the-badge)
![Status](https://img.shields.io/badge/status-experimental-yellow?style=for-the-badge)

<br/>

*ॐ श्री गणेशाय नम · ।। ॐ नमः शिवाय ।।*

</div>

---

## ✨ What is this?

This is a **tree-walking interpreter** for a small dynamically typed language, written in pure Rust with **no external crates**. Programs are trees of `Statement` and `Expression` values, and the interpreter evaluates them recursively. It supports integers (i64), floats(f64), booleans, a void value called `Shunya`, variables, `if`/`else`, `while` loops, `print`, and functions with `return`.

It's the fourth stage of a progression of Rust experiments. The earlier projects were register VMs, a pure-pointer VM & a stack VM — all benchmarked against native code. This one asks a different question: **what does a direct AST interpreter cost compared to the same algorithm compiled to native Rust?** Each benchmark in `tests.rs` runs one workload both ways, checks the results, and reports the gap.

What the language has:

- **Values:** `Int(i64)`, `Float(f64)`, `Bool`, `Shunya`, `Function`
- **Binary operations:** `+ - * / %` and `== != > < >= <=` on matching numeric types
- **Statements:** `let`, assignment, `if`, `if`/`else`, `while`, `print`, `return`, function declaration, and function call
- **Scoping:** a stack of block scopes, with a new scope for every block and every loop iteration
- **Functions:** first-class values stored in variables, shared through `Rc`

> 🧭 There is **no lexer or parser yet**. The AST is constructed by hand in `tests.rs`. That makes the interpreter easy to study on its own, and it's the next thing to build.

---

## 🏗️ Architecture

The code is split into three layers, each with a single job:

```
┌───────────────────────────────────────────────────────────────┐
│  tests.rs   benchmarks: build ASTs by hand, time them,         │
│             compare against native Rust                        │
├───────────────────────────────────────────────────────────────┤
│  walker.rs  the evaluator: Environment, execute_statement,     │
│             execute_expression, execute_block, call_function   │
├───────────────────────────────────────────────────────────────┤
│  design.rs  the data: Value, Expression, Statement, Flow,      │
│             BinaryOperation, FunctionData, Error               │
└───────────────────────────────────────────────────────────────┘
```

The dependency only goes one way. `walker.rs` imports from `design.rs`, and `tests.rs` imports from both. Nothing in `design.rs` knows how it will be executed, which makes the AST reusable if you later add a compiler or a different backend.

### Evaluation flow

```mermaid
flowchart TD
    S[execute_block] --> P[push_scope]
    P --> L{next statement}
    L --> ST[execute_statement]
    ST -->|Let / Assign| EX[execute_expression]
    ST -->|If / While| COND[is_truthy of execute_expression]
    ST -->|Return| RET[Flow::Return]
    ST -->|FunctionCall| CF[call_function]
    EX -->|Var| GET[Environment::get]
    EX -->|FunctionCall| CF
    CF --> ARGS[evaluate arguments in caller scope]
    ARGS --> PS[push_scope and bind parameters]
    PS --> EB[execute_block on body]
    EB --> PO[pop_scope]
    COND --> L
    RET --> PP[pop_scope and propagate]
    L -->|done| PP2[pop_scope]
```

Control flow never uses Rust panics or exceptions. Every function returns `Result<_, Error>`, and early exits such as `return` travel as `Flow::Return` values.

---

## 📁 Project layout

| File | Role |
|------|------|
| `design.rs` | **Data types.** `Value`, `Expression`, `Statement`, `BinaryOperation`, `FunctionData`, `Flow`, and `Error`. |
| `walker.rs` | **The evaluator.** `Environment`, plus the four execution functions and `is_truthy`. |
| `tests.rs` | **Benchmarks.** Hand-built ASTs for factorial, addition, Collatz, and Fibonacci, each checked against a native Rust version. |
| `main.rs` | **Entry point.** Declares the three modules and calls `run_tests()`. |

---

## 🚀 Getting started

### Prerequisites

- Rust **1.66+** (for `std::hint::black_box`)

### Build and run

```bash
cargo run --release
```

> ⚠️ Benchmark with `--release`. Debug builds add overhead to both sides, and integer overflow panics in debug mode but wraps in release.

The suite runs four workloads, each with `times = 10`:

| Workload | Parameters | What it computes |
|----------|------------|------------------|
| Factorial | `5`, `12` | `n!` with a `while` loop |
| Addition | `100`, `1000` | `1 + 2 + … + n` with a `while` loop |
| Collatz | `101`, `1000` | Steps for the Collatz sequence to reach 1 |
| Fibonacci | `5`, `10` | `fib(n)` by naive recursion through `FunctionCall` |

---

## 🧠 Example: the addition program

This is the addition benchmark from `tests.rs`, expressed as an AST:

```rust
let program = vec![
    Statement::Let { name: "temp", value: Expression::Int(num) },
    Statement::Let { name: "sum",  value: Expression::Int(0) },
    Statement::While {
        condition: Expression::Binary {
            left:  Box::new(Expression::Var("temp")),
            right: Box::new(Expression::Int(0)),
            operation: BinaryOperation::Gt,
        },
        body: vec![
            Statement::Assign {
                name: "sum",
                value: Expression::Binary {
                    left:  Box::new(Expression::Var("sum")),
                    right: Box::new(Expression::Var("temp")),
                    operation: BinaryOperation::Add,
                },
            },
            Statement::Assign {
                name: "temp",
                value: Expression::Binary {
                    left:  Box::new(Expression::Var("temp")),
                    right: Box::new(Expression::Int(1)),
                    operation: BinaryOperation::Sub,
                },
            },
        ],
    },
];
```

The equivalent source-level program would be:

```text
let temp = num;
let sum = 0;
while temp > 0 {
    sum = sum + temp;
    temp = temp - 1;
}
```

---

## 🧩 Design

### The value model

```rust
pub enum Value<'life> {
    Int(i64),
    Float(f64),
    Bool(bool),
    Shunya,                          // void / nothing
    Function(Rc<FunctionData<'life>>),
}
```

- **Typed at runtime.** Every operation checks the tags of its operands. `Int + Float` is an `InvalidOperandsError`, not an implicit conversion.
- **`Shunya`** is the value of a function that returns nothing, and of a bare `return;`. Its name is the Sanskrit word for zero or empty.
- **Truthiness:** `false`, `Int(0)`, `Float(0.0)`, and `Shunya` are falsy. Everything else is truthy, including functions.

### The AST

```rust
pub enum Expression<'life> {
    Int(i64), Float(f64), Bool(bool),
    Var(&'life str),
    Binary { left: Box<Expression<'life>>, right: Box<Expression<'life>>, operation: BinaryOperation },
    FunctionCall { name: &'life str, inputs: Vec<Expression<'life>> },
}
```

- **Names are borrowed.** Identifiers are `&'life str` slices, not `String`s. The lifetime `'life` ties every name to the source data that owns it, so the interpreter never allocates when it reads a variable name. Rustc checks that no name outlives its owner.
- **`Box` for recursion.** `Binary` contains two expressions, so it stores them behind `Box` to give the enum a fixed size.
- **Operations are data.** `BinaryOperation` is a `Copy` enum, so passing it around costs nothing.

### Statements and control flow

```rust
pub enum Flow<'life> {
    Continue,
    Return(Value<'life>),
}
```

Each statement returns `Result<Flow, Error>`. `Continue` means keep going. `Return` carries a value up through every enclosing `while`, `if`, and block until `call_function` catches it. This keeps `return` out of the error path. `Err` is reserved for real errors.

### Scopes

`Environment` holds a `Vec` of `HashMap<&str, Value>`:

```rust
pub struct Environment<'life> {
    pub scopes: Vec<HashMap<&'life str, Value<'life>>>,
}
```

- **`define`** inserts into the innermost scope. This is how `let` and parameter binding work.
- **`set`** searches from the innermost scope outward, and updates the first match. This is how assignment reaches a variable declared in an enclosing block.
- **`get`** searches the same way, and returns a clone of the value.
- **Every block gets a scope.** `execute_block` pushes one on entry and pops it on every exit path, including `return` and errors.

---

## ⚡ Optimizations

Some of these choices were made for speed, and some for simplicity. Each one has a cost.

### 1. Reference-counted function bodies

```rust
pub struct FunctionData<'life> {
    pub arguments: &'life [&'life str],
    pub body: Vec<Statement<'life>>,
}
// stored as Value::Function(Rc<FunctionData>)
```

Calling a function means looking it up, which clones the `Value`. If `Value::Function` held the body directly, every lookup would deep-copy the entire tree. Wrapping it in `Rc` makes the clone a reference-count increment, so a call costs the same no matter how large the function is.
> On internal testings, this single optimization gave a 3x gain.

### 2. Borrowed identifiers

Names are `&str` slices into the AST, not `String`s. Declaring a variable, looking it up, or binding a parameter never allocates for the name. The only allocations are the `HashMap` entries themselves.

### 3. Inlined scope and lookup helpers

`push_scope`, `pop_scope`, and `get` are marked `#[inline(always)]`, because they run on every block and every variable read.

### 4. Arguments evaluated before the callee's scope exists

`call_function` evaluates every argument in the caller's scope, collects the results, and only then pushes the callee's scope. This gives left-to-right evaluation and keeps argument expressions from seeing parameter names.

### 5. Result-based control flow

`Flow::Return` is an ordinary value, not an unwinding mechanism. The interpreter never uses `panic!` or `catch_unwind`, so `return` costs one enum match at each level.

---

## 🧪 Benchmarks

Each benchmark runs the same algorithm twice:

1. **Rust baseline.** A native function with `black_box` on its inputs and operations, so the compiler can't fold the work away.
2. **AST interpreter.** The hand-built program, executed through `execute_block` against a shared `Environment`.

Each run prints the results from both sides and the gap. Release benchmarks from android Termux (Redmi 15 5G, Snapdragon 6S Gen 3):

```
++ Factorial Test ++
++ Number: 5 | Times: 10 ++
Rust Result:        120
AST Result:         Ok(Continue)
Rust Average Time:  31ns
AST Average Time:   6130ns
Gap (AST / Rust):   197.74x

++ Factorial Test ++
++ Number: 12 | Times: 10 ++
Rust Result:        479001600
AST Result:         Ok(Continue)
Rust Average Time:  52ns
AST Average Time:   3953ns
Gap (AST / Rust):   76.02x

++ Addition Test ++
++ Number: 100 | Times: 10 ++
Rust Result:        5050
AST Result:         Ok(Continue)
Rust Average Time:  125ns
AST Average Time:   30666ns
Gap (AST / Rust):   245.33x

++ Addition Test ++
++ Number: 1000 | Times: 10 ++
Rust Result:        500500
AST Result:         Ok(Continue)
Rust Average Time:  880ns
AST Average Time:   336447ns
Gap (AST / Rust):   382.33x

++ Collatz Test ++
++ Number: 1000 | Times: 10 ++
Rust Result:        111
AST Result:         Ok(Continue)
Rust Average Time:  349ns
AST Average Time:   48651ns
Gap (AST / Rust):   139.40x

++ Collatz Test ++
++ Number: 101 | Times: 10 ++
Rust Result:        25
AST Result:         Ok(Continue)
Rust Average Time:  104ns
AST Average Time:   11046ns
Gap (AST / Rust):   106.21x

++ Fibonacci Test ++
++ Number: 5 | Times: 10 ++
Rust Result:        5
AST Result:         Ok(Continue)
Rust Average Time:  57ns
AST Average Time:   18567ns
Gap (AST / Rust):   325.74x

++ Fibonacci Test ++
++ Number: 10 | Times: 10 ++
Rust Result:        55
AST Result:         Ok(Continue)
Rust Average Time:  348ns
AST Average Time:   116380ns
Gap (AST / Rust):   334.43x
```

> 📊 Timings depend on your CPU, compiler version, and power settings. Run `cargo run --release` on your own machine.

**Read the numbers carefully:**

- **The AST result is `Ok(Continue)`, not the answer.** The benchmark programs compute values into variables, and the final statement does not return them, so `execute_block` reports only that it finished normally. The `Rust Result` line holds the real answer. Use `Print` or `return` if you want the interpreter's output.
- **The AST timing is slightly inflated.** The timer starts before the first warm-up run, and the loop then executes `times` more runs. Dividing by `times` therefore counts one extra execution, roughly `(times + 1) / times` times the true cost. With `times = 10` that's about 10% too high.
- **Allocation is part of the cost.** Each block and loop iteration allocates a `HashMap`, and the AST is walked from the root on every run. The gap reflects the design, not just instruction overhead.

---

## ⚠️ Known limitations

This is an **experimental learning project**, and several problems are known. Few are even deliberate to serve minimalism & learning purpose.

- **Functions use dynamic scope.** `call_function` pushes the callee's scope on top of the caller's, so `get` searches the caller's variables too. In this program, `g` returns `1` instead of raising an error:

  ```text
  fn f() { return y; }
  fn g() { let y = 1; return f(); }
  g();
  ```

  Lexical scope would require each function to capture its defining environment, which is the closure problem below.
- **Integer division and remainder by zero panic.** `a / b` and `a % b` on `i64` panic when `b` is zero, instead of returning an `Error`. Overflow on `+`, `-`, and `*` panics in debug builds and wraps in release builds.
- **`Value::Function` prints its whole body.** `print` uses `Debug` formatting, and `FunctionData` derives it, so printing a function dumps its entire AST.
- **Declaring a function copies its body.** `FunctionDeclaration` calls `body.clone()`, so every execution of a declaration deep-copies the statements. Calls are cheap, but declarations are not.
- **`is_truthy` returns a `Result` it never fails with.** The `Result` should be dropped from its signature.
- **Errors carry no location.** `Error` holds only a message, so you can't tell which line or expression caused a failure.
- **No closures.** A function can't capture the variables around it, which follows from the dynamic-scope limitation above.
- **No lexer or parser. (deliberate)** Programs are built by hand as nested `Box`ed enums.
- **Missing language features: (deliberate)** strings, arrays, `for`, `break`, `continue`, and any notion of constants or mutability.

---

## 🙏 Philosophy

Everything here is built from primitives. There are no parser generators, no libraries, and no runtime beyond the standard library. The goal is to understand what an interpreter actually does at each step, and what it costs, by building one.

---

<div align="center">

*Walk the tree, bind the names, return the value.*

> ।। ॐ नमः शिवाय ।। 
</div>
