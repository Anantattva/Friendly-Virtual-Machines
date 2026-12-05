// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 3rd December, 2026

use crate::design::{ BinaryOperation, Expression, Statement };
use crate::walker::{ Environment, execute_block };

use std::time::Instant;
use std::hint::black_box;

pub fn factorial_test(num: i64, times: u128) {
  // << Rust Baseline >> \\
  fn fact(n: i64) -> i64 {
    let mut temp = n;
    let mut prod: i64 = 1;
    while temp > 1 {
      prod *= black_box(temp);
      temp -= 1;
    }
    prod
  }

  let rust_start = Instant::now();
  let mut rust_fact: i64 = 0;
  for _ in 0..times {
    rust_fact = black_box(fact(num));
  }
  let rust_time = rust_start.elapsed().as_nanos() / times;

  // << AST Tree Walker Benchmark >> \\
  // Computes n!:
  // let n = num;
  // let acc = 1;
  // while 0 < n {
  //   acc = acc * n;
  //   n = n - 1;
  // }
  // print acc;
  let program = vec![
    Statement::Let {
      name: "n",
      value: Expression::Int(num),
    },
    Statement::Let {
      name: "acc",
      value: Expression::Int(1),
    },
    Statement::While {
      condition: Expression::Binary {
        left: Box::new(Expression::Int(0)),
        right: Box::new(Expression::Var("n")),
        operation: BinaryOperation::Lt,
      },
      body: vec![
        Statement::Assign {
          name: "acc",
          value: Expression::Binary {
            left: Box::new(Expression::Var("acc")),
            right: Box::new(Expression::Var("n")),
            operation: BinaryOperation::Mul,
          },
        },
        Statement::Assign {
          name: "n",
          value: Expression::Binary {
            left: Box::new(Expression::Var("n")),
            right: Box::new(Expression::Int(1)),
            operation: BinaryOperation::Sub,
          },
        },
      ],
    },
    // Statement::Print(Expression::Var("acc")),
  ];

  let mut env = Environment::new();
  let ast_start = Instant::now();
  let mut ast_output = execute_block(&program, &mut env);
  for _ in 0..times {
    ast_output = execute_block(&program, &mut env);
  }
  let ast_time = ast_start.elapsed().as_nanos() / times;
  let gap = (ast_time as f64) / (rust_time as f64);
  
  println!("++ Factorial Test ++");
  println!("++ Number: {} | Times: {} ++", num, times);
  println!("Rust Result:        {}", rust_fact);
  println!("AST Result:         {:?}", ast_output);
  println!("Rust Average Time:  {}ns", rust_time);
  println!("AST Average Time:   {}ns", ast_time);
  println!("Gap (AST / Rust):   {:.2}x\n", gap);
}

pub fn addition_test(num: i64, times: u128) {
  // << Rust Baseline >> \\
  fn sum(n: i64) -> i64 {
    let mut temp = n;
    let mut sum: i64 = 0;
    while temp > 0 {
      sum += black_box(temp);
      temp -= black_box(1);
    }
    sum
  }

  let rust_start = Instant::now();
  let mut rust_sum: i64 = 0;
  for _ in 0..times {
    rust_sum = black_box(sum(num));
  }
  let rust_time = rust_start.elapsed().as_nanos() / times;

  // << AST Tree Walker Benchmark >> \\
  let program = vec![
    Statement::Let {
      name: "temp",
      value: Expression::Int(num),
    },
    Statement::Let {
      name: "sum",
      value: Expression::Int(0),
    },
    Statement::While {
      condition: Expression::Binary {
        left: Box::new(Expression::Var("temp")),
        right: Box::new(Expression::Int(0)),
        operation: BinaryOperation::Gt,
      },
      body: vec![
        Statement::Assign {
          name: "sum",
          value: Expression::Binary {
            left: Box::new(Expression::Var("sum")),
            right: Box::new(Expression::Var("temp")),
            operation: BinaryOperation::Add,
          },
        },
        Statement::Assign {
          name: "temp",
          value: Expression::Binary {
            left: Box::new(Expression::Var("temp")),
            right: Box::new(Expression::Int(1)),
            operation: BinaryOperation::Sub,
          },
        },
      ],
    },
    // Statement::Print(Expression::Var("sum")),
  ];
  
  let mut env = Environment::new();
  let ast_start = Instant::now();
  let mut ast_output = execute_block(&program, &mut env);
  for _ in 0..times {
    ast_output = execute_block(&program, &mut env);
  }
  let ast_time = ast_start.elapsed().as_nanos() / times;
  let gap = (ast_time as f64) / (rust_time as f64);
  
  println!("++ Addition Test ++");
  println!("++ Number: {} | Times: {} ++", num, times);
  println!("Rust Result:        {}", rust_sum);
  println!("AST Result:         {:?}", ast_output);
  println!("Rust Average Time:  {}ns", rust_time);
  println!("AST Average Time:   {}ns", ast_time);
  println!("Gap (AST / Rust):   {:.2}x\n", gap);
}

pub fn collatz_test(num: i64, times: u128) {
  // << Rust Baseline >> \\
  fn collatz(n: i64) -> i64 {
    let mut temp = n;
    let mut steps: i64 = 0;
    while temp != 1 {
      match temp % 2 {
        0 => temp /= black_box(2),
        _ => temp = black_box(3) * black_box(temp) + black_box(1),
      }
      steps += black_box(1);
    }
    steps
  }

  let rust_start = Instant::now();
  let mut rust_steps: i64 = 0;
  for _ in 0..times {
    rust_steps = black_box(collatz(num));
  }
  let rust_time = rust_start.elapsed().as_nanos() / times;

  // << AST Tree Walker Benchmark >> \\
  let program = vec![
    Statement::Let {
      name: "temp",
      value: Expression::Int(num),
    },
    Statement::Let {
      name: "steps",
      value: Expression::Int(0),
    },
    Statement::While {
      condition: Expression::Binary {
        left: Box::new(Expression::Var("temp")),
        right: Box::new(Expression::Int(1)),
        operation: BinaryOperation::Ne,
      },
      body: vec![
        Statement::IfElse {
          condition: Expression::Binary {
            left: Box::new(Expression::Binary {
              left: Box::new(Expression::Var("temp")),
              right: Box::new(Expression::Int(2)),
              operation: BinaryOperation::Rem,
            }),
            right: Box::new(Expression::Int(0)),
            operation: BinaryOperation::Eq,
          },
          then_branch: vec![
            Statement::Assign {
              name: "temp",
              value: Expression::Binary {
                left: Box::new(Expression::Var("temp")),
                right: Box::new(Expression::Int(2)),
                operation: BinaryOperation::Div,
              },
            },
          ],
          else_branch: vec![
            Statement::Assign {
              name: "temp",
              value: Expression::Binary {
                left: Box::new(Expression::Binary {
                  left: Box::new(Expression::Var("temp")),
                  right: Box::new(Expression::Int(3)),
                  operation: BinaryOperation::Mul,
                }),
                right: Box::new(Expression::Int(1)),
                operation: BinaryOperation::Add,
              },
            },
          ],
        },
        Statement::Assign {
          name: "steps",
          value: Expression::Binary {
            left: Box::new(Expression::Var("steps")),
            right: Box::new(Expression::Int(1)),
            operation: BinaryOperation::Add,
          }
        },
      ],
    },
    // Statement::Print(Expression::Var("steps")),
  ];
  
  let mut env = Environment::new();
  let ast_start = Instant::now();
  let mut ast_output = execute_block(&program, &mut env);
  for _ in 0..times {
    ast_output = execute_block(&program, &mut env);
  }
  let ast_time = ast_start.elapsed().as_nanos() / times;
  let gap = (ast_time as f64) / (rust_time as f64);
  
  println!("++ Collatz Test ++");
  println!("++ Number: {} | Times: {} ++", num, times);
  println!("Rust Result:        {}", rust_steps);
  println!("AST Result:         {:?}", ast_output);
  println!("Rust Average Time:  {}ns", rust_time);
  println!("AST Average Time:   {}ns", ast_time);
  println!("Gap (AST / Rust):   {:.2}x\n", gap);
}

pub fn fibonacci_test(num: i64, times: u128) {
  // << Rust Baseline >> \\
  fn fib(n: i64) -> i64 {
    match n <= 1{
      true => black_box(n),
      _ => black_box(fib(n - 1)) + black_box(fib(n - 2)),
    }
  }

  let rust_start = Instant::now();
  let mut rust_fib: i64 = 0;
  for _ in 0..times {
    rust_fib = black_box(fib(num));
  }
  let rust_time = rust_start.elapsed().as_nanos() / times;

  // << AST Tree Walker Benchmark >> \\
  let program = vec![
    Statement::FunctionDeclaration {
      name: "fib",
      arguments: &["n"],
      body: vec![
        Statement::IfElse {
          condition: Expression::Binary {
            left: Box::new(Expression::Var("n")),
            right: Box::new(Expression::Int(1)),
            operation: BinaryOperation::Le,
          },
          then_branch: vec![
            Statement::Return(Some(Expression::Var("n"))),
          ],
          else_branch: vec![
            Statement::Return(Some(Expression::Binary {
              left: Box::new(Expression::FunctionCall {
                name: "fib",
                inputs: vec![
                  Expression::Binary {
                    left: Box::new(Expression::Var("n")),
                    right: Box::new(Expression::Int(1)),
                    operation: BinaryOperation::Sub,
                  }
                ],
              }),
              right: Box::new(Expression::FunctionCall {
                name: "fib",
                inputs: vec![
                  Expression::Binary {
                    left: Box::new(Expression::Var("n")),
                    right: Box::new(Expression::Int(2)),
                    operation: BinaryOperation::Sub,
                  }
                ],
              }),
              operation: BinaryOperation::Add,
            })),
          ],
        }
      ],
    },
    Statement::Let {
      name: "output",
      value: Expression::FunctionCall {
        name: "fib",
        inputs: vec![
          Expression::Int(num),
        ],
      },
    },
    // Statement::Print(Expression::Var("output")),
  ];
  
  let mut env = Environment::new();
  let ast_start = Instant::now();
  let mut ast_output = execute_block(&program, &mut env);
  for _ in 0..times {
    ast_output = execute_block(&program, &mut env);
  }
  let ast_time = ast_start.elapsed().as_nanos() / times;
  let gap = (ast_time as f64) / (rust_time as f64);
  
  println!("++ Fibonacci Test ++");
  println!("++ Number: {} | Times: {} ++", num, times);
  println!("Rust Result:        {}", rust_fib);
  println!("AST Result:         {:?}", ast_output);
  println!("Rust Average Time:  {}ns", rust_time);
  println!("AST Average Time:   {}ns", ast_time);
  println!("Gap (AST / Rust):   {:.2}x\n", gap);
}

pub fn run_tests() {
  factorial_test(5, 10);
  factorial_test(12, 10);
  
  addition_test(100, 10);
  addition_test(1000, 10);
  
  collatz_test(1000, 10);
  collatz_test(101, 10);
  
  fibonacci_test(5, 10);
  fibonacci_test(10, 10);
}