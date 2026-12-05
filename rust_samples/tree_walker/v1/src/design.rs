// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 3rd December, 2026

use std::rc::Rc;

#[derive(Debug, Clone, PartialEq)]
pub struct FunctionData<'life> {
  pub arguments: &'life [&'life str],
  pub body: Vec<Statement<'life>>,
}

// @design @optimization
// We wrap Function in Rc, so that
// so that whenever our walker needs FunctionData
// or calls function - it DOES NOT deep clone the entire inner data itself
// only the Rc count bumps up
// - making tree walking & function calls much faster

#[derive(Debug, Clone, PartialEq)]
pub enum Value<'life> {
  Int(i64),
  Float(f64),
  Bool(bool),
  Shunya,     // Hindi/Sanskrit for 'Void/Empty/Zero/Nothing'
  Function(Rc<FunctionData<'life>>),
}

#[derive(Debug, Copy, Clone, PartialEq)]
pub enum BinaryOperation {
  // ++ arithmetic
  Add,
  Sub,
  Mul,
  Div,
  Rem,

  // ++ comparison
  Eq,
  Ne,
  Gt,
  Lt,
  Ge,
  Le,
}

// @design
// we pass reference to strings &str to everything that is not `Let`
// as a result, we need explicit lifetime annotations
// so that rustc can prove no reference outlives its owner

// @optimization
// prevents new heap allocation for every assignment or operation

#[derive(Debug, Clone, PartialEq)]
pub enum Expression<'life> {
  Int(i64),
  Float(f64),
  Bool(bool),
  Var(&'life str),
  Binary {
    left: Box<Expression<'life>>,
    right: Box<Expression<'life>>,
    operation: BinaryOperation,
  },
  FunctionCall {
    name: &'life str,
    inputs: Vec<Expression<'life>>,
  },
}

// @design
// to keep learning simple,
// const & immutability is avoided for now

#[derive(Debug, Clone, PartialEq)]
pub enum Statement<'life> {
  Let { name: &'life str, value: Expression<'life> },
  Assign { name: &'life str, value: Expression<'life> },
  If {
    condition: Expression<'life>,
    then_branch: Vec<Statement<'life>>,
  },
  IfElse {
    condition: Expression<'life>,
    then_branch: Vec<Statement<'life>>,
    else_branch: Vec<Statement<'life>>,
  },
  While {
    condition: Expression<'life>,
    body: Vec<Statement<'life>>,
  },
  Print(Expression<'life>),
  Return(Option<Expression<'life>>),
  FunctionDeclaration {
    name: &'life str,
    arguments: &'life [&'life str],
    body: Vec<Statement<'life>>,
  },
  FunctionCall {
    name: &'life str,
    inputs: Vec<Expression<'life>>,
  },
}

// @design
// Flow enum helps us to navigate early exits
// and returns within a Function

#[derive(Debug, Clone, PartialEq)]
pub enum Flow<'life> {
  Continue,
  Return(Value<'life>),
}

#[derive(Debug, Clone, PartialEq)]
pub enum Error {
  UndefinedError(String),
  InvalidOperandsError(String),
  InvalidFunctionInputsError(String),
}
