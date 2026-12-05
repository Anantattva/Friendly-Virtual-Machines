// ॐ श्री गणेशाय नम \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 3rd December, 2026

use crate::design::{ FunctionData, Value, BinaryOperation, Expression, Statement, Flow, Error };

use std::collections::HashMap;
use std::rc::Rc;

pub struct Environment<'life> {
  pub scopes: Vec<HashMap<&'life str, Value<'life>>>,
}

impl<'life> Environment<'life> {
  pub fn new() -> Self {
    Self {
      scopes: vec![HashMap::new()],
    }
  }

  #[inline(always)]
  pub fn push_scope(&mut self) {
    self.scopes.push(HashMap::new());
  }

  #[inline(always)]
  pub fn pop_scope(&mut self) {
    self.scopes.pop();
  }

  pub fn define(&mut self, name: &'life str, val: Value<'life>) {
    if let Some(top) = self.scopes.last_mut() {
      top.insert(name, val);
    }
  }

  pub fn set(&mut self, name: &str, val: Value<'life>) -> Result<(), Error> {
    for scope in self.scopes.iter_mut().rev() {
      if let Some(slot) = scope.get_mut(name) {
        *slot = val;
        return Ok(());
      }
    }
    Err(Error::UndefinedError(format!("Undefined Value name: {}!", name)))
  }

  #[inline(always)]
  pub fn get(&self, name: &str) -> Result<Value<'life>, Error> {
    for scope in self.scopes.iter().rev() {
      if let Some(found) = scope.get(name) {
        return Ok(found.clone());
      }
    }
    Err(Error::UndefinedError(format!("Undefined variable name: {}!", name)))
  }
}

// ++ EXECUTION FUNCTIONS ++

// @helper_function
// handles expression execution
// also matches types at runtime 😞😞
// though a fast AST should validate types first & execute later freely
// @aim we might try those in next versions & designs

pub fn execute_expression<'life>(expr: &Expression<'life>, env: &mut Environment<'life>) -> Result<Value<'life>, Error> {
  match expr {
    Expression::Int(i) => Ok(Value::Int(*i)),
    Expression::Float(f) => Ok(Value::Float(*f)),
    Expression::Bool(b) => Ok(Value::Bool(*b)),
    Expression::Var(name) => env.get(name),
    Expression::Binary { left, right, operation } => {
      let l = execute_expression(left, env)?;
      let r = execute_expression(right, env)?;
      match (&l, &r, operation) {
        // ++ INTEGERS ++ \\
        // << arithmetic >> \\
        (Value::Int(a), Value::Int(b), BinaryOperation::Add) => Ok(Value::Int(a + b)),
        (Value::Int(a), Value::Int(b), BinaryOperation::Sub) => Ok(Value::Int(a - b)),
        (Value::Int(a), Value::Int(b), BinaryOperation::Mul) => Ok(Value::Int(a * b)),
        (Value::Int(a), Value::Int(b), BinaryOperation::Div) => Ok(Value::Int(a / b)),
        (Value::Int(a), Value::Int(b), BinaryOperation::Rem) => Ok(Value::Int(a % b)),

        // << comparisons >> \\
        (Value::Int(a), Value::Int(b), BinaryOperation::Eq) => Ok(Value::Bool(a == b)),
        (Value::Int(a), Value::Int(b), BinaryOperation::Ne) => Ok(Value::Bool(a != b)),
        (Value::Int(a), Value::Int(b), BinaryOperation::Gt) => Ok(Value::Bool(a > b)),
        (Value::Int(a), Value::Int(b), BinaryOperation::Lt) => Ok(Value::Bool(a < b)),
        (Value::Int(a), Value::Int(b), BinaryOperation::Ge) => Ok(Value::Bool(a >= b)),
        (Value::Int(a), Value::Int(b), BinaryOperation::Le) => Ok(Value::Bool(a <= b)),

        // ++ FLOATS ++ \\
        // << arithmetic >> \\
        (Value::Float(a), Value::Float(b), BinaryOperation::Add) => Ok(Value::Float(a + b)),
        (Value::Float(a), Value::Float(b), BinaryOperation::Sub) => Ok(Value::Float(a - b)),
        (Value::Float(a), Value::Float(b), BinaryOperation::Mul) => Ok(Value::Float(a * b)),
        (Value::Float(a), Value::Float(b), BinaryOperation::Div) => Ok(Value::Float(a / b)),
        (Value::Float(a), Value::Float(b), BinaryOperation::Rem) => Ok(Value::Float(a % b)),

        // << comparisons >> \\
        (Value::Float(a), Value::Float(b), BinaryOperation::Eq) => Ok(Value::Bool(a == b)),
        (Value::Float(a), Value::Float(b), BinaryOperation::Ne) => Ok(Value::Bool(a != b)),
        (Value::Float(a), Value::Float(b), BinaryOperation::Gt) => Ok(Value::Bool(a > b)),
        (Value::Float(a), Value::Float(b), BinaryOperation::Lt) => Ok(Value::Bool(a < b)),
        (Value::Float(a), Value::Float(b), BinaryOperation::Ge) => Ok(Value::Bool(a >= b)),
        (Value::Float(a), Value::Float(b), BinaryOperation::Le) => Ok(Value::Bool(a <= b)),
        
        _ => Err(Error::InvalidOperandsError(format!("Invalid operands for binary operation: {:?}, {:?}, {:?}!", l, r, operation))),
      }
    },
    Expression::FunctionCall { name, inputs } => {
      Ok(call_function(name, inputs, env)?)
    },
  }
}

// @design
// handles truthiness checks
// returns false for Zero-Numbers/False/Shunya
// true for everything else

pub fn is_truthy(val: &Value) -> bool {
  match val {
    Value::Bool(b) => *b,
    Value::Int(n) => *n != 0,
    Value::Float(f) => *f != 0.0,
    Value::Shunya => false,
    Value::Function { .. } => true,
  }
}

// @core
// this is the most primary exection function
// all others depend on this

pub fn execute_statement<'life>(stmt: &Statement<'life>, env: &mut Environment<'life>) -> Result<Flow<'life>, Error> {
  match stmt {
    Statement::Let { name, value } => {
      let v = execute_expression(value, env)?;
      env.define(name, v);
      Ok(Flow::Continue)
    },
    Statement::Assign { name, value } => {
      let v = execute_expression(value, env)?;
      env.set(name, v)?;
      Ok(Flow::Continue)
    },
    Statement::If { condition, then_branch } => {
      let is_true = is_truthy(&execute_expression(condition, env)?);
      if is_true {
        return execute_block(then_branch, env);
      }
      Ok(Flow::Continue)
    },
    Statement::IfElse { condition, then_branch, else_branch } => {
      let is_true = is_truthy(&execute_expression(condition, env)?);
      if is_true {
        return execute_block(then_branch, env);
      } else {
        return execute_block(else_branch, env);
      }
    },
    Statement::While { condition, body } => {
      while is_truthy(&execute_expression(condition, env)?) {
        match execute_block(body, env)? {
          Flow::Continue => {},
          Flow::Return(ret) => return Ok(Flow::Return(ret)),
        }
      }
      Ok(Flow::Continue)
    },
    Statement::Print(expr) => {
      let v = execute_expression(expr, env)?;
      println!("{:?}", v);
      Ok(Flow::Continue)
    },
    Statement::Return(expr_opt) => {
      let val = match expr_opt {
        Some(expr) => execute_expression(expr, env)?,
        None => Value::Shunya,
      };
      Ok(Flow::Return(val))
    },
    Statement::FunctionDeclaration { name, arguments, body } => {
      let func_val = Value::Function(Rc::new(FunctionData {
        arguments: arguments.clone(),
        body: body.clone(),
      }));
      env.define(name, func_val);
      Ok(Flow::Continue)
    },
    Statement::FunctionCall { name, inputs } => {
      let _ = call_function(name, inputs, env)?;
      Ok(Flow::Continue)
    },
  }
}

// @design
// push/pop for each scopes acts as natural allocation/deallocation
// without relying on a GC to clean up later

// @tradeoff
// though this costs a lot of performance
// every new loop iteration allocates its own scope on heap
// instead of simply reusing existing scope

pub fn execute_block<'life>(stmts: &[Statement<'life>], env: &mut Environment<'life>) -> Result<Flow<'life>, Error> {
  env.push_scope();
  for stmt in stmts {
    match execute_statement(stmt, env) {
      Ok(Flow::Continue) => {},
      Ok(Flow::Return(ret)) => {
        env.pop_scope();
        return Ok(Flow::Return(ret));
      },
      Err(error) => {
        env.pop_scope();
        return Err(error);
      },
    }
  }
  env.pop_scope();
  Ok(Flow::Continue)
}

// @helper_function
// handles function calls
pub fn call_function<'life>(name: &str, inputs: &[Expression<'life>], env: &mut Environment<'life>) -> Result<Value<'life>, Error> {
  // << get function >> \\
  let func = env.get(name)?;

  // << check if exists >> \\
  let func_data = match func {
    Value::Function(data) => data,
    _ => return Err(Error::UndefinedError(format!("'{}' is not a function!", name))),
  };

  // << check inputs length >> \\
  let inputs_length = inputs.len();
  let params_length = func_data.arguments.len();
  if inputs_length != params_length {
    // << @safety: clean up a failed function's scope >> \\
    env.pop_scope();
    return Err(Error::InvalidFunctionInputsError(format!("Expected {} inputs, got {}!", params_length, inputs_length)));
  }

  // << evaluate arguments in caller's scope BEFORE pushing to function's scope >> \\
  let evaluated_args = inputs
    .iter()
    .map(|arg_expr| execute_expression(arg_expr, env))
    .collect::<Vec<_>>();

  // << NOW push scope >> \\
  env.push_scope();
  for (param_name, arg_val) in func_data.arguments.iter().zip(evaluated_args.into_iter()) {
    // << @safety: clean up a failed function's scope >> \\
    if let Err(_) = arg_val {
      env.pop_scope();
    }
    env.define(param_name, arg_val?);
  }

  let flow_result = execute_block(&func_data.body, env);
  let output_result = match flow_result {
    Ok(Flow::Return(val)) => Ok(val),
    Ok(Flow::Continue) => Ok(Value::Shunya),
    Err(error) => Err(error),
  };

  // << NOW pop scope & return result >> \\
  env.pop_scope();
  output_result
}
