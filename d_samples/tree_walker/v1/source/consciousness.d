// ॐ श्री गणेशाय नमः \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 17th December, 2026

// @design
// the AST is mere read-only matter
// we dont execute within AST
// as a result, we construct a separate `Consciousness` class (one may call it 'Environment' too)
// where the actual execution happens
// ++ this file contains THAT execution environment

module consciousness;

import soul;

import std.sumtype : match;
import std.format : format;

// @design
// @execution_flow
// before execution, we strip out strings
// allocate unique hashmaps for each scope
// and replace names with `size_t` indices
// this is the 'Purification' process
// the `purifier` methods are in `purify.d`

// @data_struct
// @program_flow
// we use associative arrays indexed by `size_t` for values
// we store each scopes' values in its own array
// we push a scope whenever a new scope is entered into
// and pop the scope whenever whenever it ends
alias Scope = Element[size_t];

class Consciousness {
  const ConsBlock* ast;
  Scope[] scopes;

  // @initialize
  this(const ConsBlock* purifiedProgram) {
    this.ast = purifiedProgram;
    this.scopes.length = 0;
  }

  // @helper
  // @reset
  void empty() {
    this.scopes.length = 0;
  }

  // +++ GETTERS & SETTERS +++ \\
  // helpful during execution
  
  void define(size_t index, Element value) {
    (this.scopes[$ - 1])[index] = value;
  }

  void set(size_t index, Element newValue) {
    foreach_reverse(consScope; this.scopes) {
      if (index in consScope) {
        consScope[index] = newValue;
        return;
      }
    }
    throw new Exception(format("Undeclared variable index: %d!\n", index));
  }
  
  Element get(size_t index) {
    foreach_reverse(consScope; this.scopes) {
      if (index in consScope) {
        return consScope[index];
      }
    }
    throw new Exception(format("Undeclared variable index: %d!\n", index));
  }

  // +++ EXECUTION METHODS +++ \\
  
  Element executeExpression(const ConsExpression* expr) {
    return (*expr).match!(
      (const Element element) {
        return element;
      },
      (const ConsUnExpression consUnExpr) {
        const UnaryOperator op = consUnExpr.op;
        const Element value = executeExpression(consUnExpr.value);
        return value.match!(
          (bool val) {
            switch (op) {
              case UnaryOperator.Not: return Element(bool(!val));
              default: throw new Exception(format("Invalid unary operator for boolean value: %s!\n", op));
            }
          },      
          (long val) {
            switch (op) {
              case UnaryOperator.Negate: return Element(long(-val));
              default: throw new Exception(format("Invalid unary operator for long value: %s!\n", op));
            }
          },
        );
      },
      (const ConsBinExpression consBinExpr) {
        const Element lhsElement = executeExpression(consBinExpr.lhs);
        const BinaryOperator op = consBinExpr.op;
        const Element rhsElement = executeExpression(consBinExpr.rhs);
        return match!((lhsVal, rhsVal) {
          // << @design: enforce strict type checking >> \\
          // << no implicit bool to long conversions >> \\
          static if (is(typeof(lhsVal) == const(bool)) && is(typeof(rhsVal) == const(bool))) {
              switch (op) {
                case BinaryOperator.And: return Element(bool(lhsVal && rhsVal));
                case BinaryOperator.Or:  return Element(bool(lhsVal || rhsVal));
                case BinaryOperator.Xor: return Element(bool(lhsVal ^ rhsVal));
                default: throw new Exception(format("Invalid operator for booleans: %s!\n", op));
              }
          } static if (is(typeof(lhsVal) == const(long)) && is(typeof(rhsVal) == const(long))) {
            final switch (op) {
              // << arithmetic >> \\
              case BinaryOperator.Add: return Element(long(lhsVal + rhsVal));
              case BinaryOperator.Sub: return Element(lhsVal - rhsVal);
              case BinaryOperator.Mul: return Element(lhsVal *  rhsVal);
              case BinaryOperator.Div: return Element(lhsVal / rhsVal);
              case BinaryOperator.Rem: return Element(lhsVal % rhsVal);
              // << comparison >> \\
              case BinaryOperator.Eq: return Element(bool(lhsVal == rhsVal));
              case BinaryOperator.Ne: return Element(lhsVal != rhsVal);
              case BinaryOperator.Gt: return Element(lhsVal > rhsVal);
              case BinaryOperator.Lt: return Element(lhsVal < rhsVal);
              case BinaryOperator.Ge: return Element(lhsVal >= rhsVal);
              case BinaryOperator.Le: return Element(lhsVal <= rhsVal);
              // << binary >> \\
              case BinaryOperator.And: return Element(long(lhsVal & rhsVal));
              case BinaryOperator.Or:  return Element(long(lhsVal | rhsVal));
              case BinaryOperator.Xor: return Element(long(lhsVal ^ rhsVal));
            }
          } else {
            throw new Exception(format("Incompatible types for binary expression: %s, %s!\n", lhsElement, rhsElement));
            return Element.init;
          }
        })(lhsElement, rhsElement);
      },
      (const ConsVarAccess varAccess) {
        return this.get(varAccess.index);
      },
    );
  }
  
  void executeStatement(const ConsStatement* stmt) {
    (*stmt).match!(
      (const ConsVarDeclaration consVarDec) {
        this.define(consVarDec.index, executeExpression(consVarDec.value));
      },
      (const ConsVarReassignment consVarReassign) {
        this.set(consVarReassign.index, executeExpression(consVarReassign.newValue));
      },
      (const ConsWhile consWhile) {
        // << push scope >> \\
        this.scopes.length++;
        while (executeExpression(consWhile.loopCondition) == Element(bool(true))) {
          this.executeBlock(consWhile.loopBody);
        }
        // << pop scope: garbage cleanup >> \\
        this.scopes.length--;
      },
      (const ConsIf consIf) {
        // << push scope >> \\
        this.scopes.length++;
        if (executeExpression(consIf.ifClause) == Element(bool(true))) {
          this.executeBlock(consIf.ifBranch);
        }
        // << pop scope: garbage cleanup >> \\
        this.scopes.length--;
      },
      (const ConsIfElse consIfElse) {
        // << push scope >> \\
        this.scopes.length++;
        if (executeExpression(consIfElse.ifClause) == Element(bool(true))) {
          this.executeBlock(consIfElse.ifBranch);
        } else {
          this.executeBlock(consIfElse.elseBranch);
        }
        // << pop scope: garbage cleanup >> \\
        this.scopes.length--;
      },
    );
  }
  
  void executeBlock(const ConsBlock* block) {
    foreach(stmt; (*block)) {
      this.executeStatement(&stmt);
    }
  }

  void execute() {
    // << push scope >> \\
    // << dont clear away the global scope >> \\
    // << SO THAT WE CAN READ FINAL VALUES AFTER EXECUTION >> \\
    this.scopes.length++;
    this.executeBlock(this.ast);
  }
}

/**
 * @execution
 * @thinking
 * @program_flow
 * 
 * so whenever we encounter a new scope
 * we push a new Scope to Consciousness.scopes
 * and whenever the scope ends, the current Scope is popped out
 * 
 * any scope/closure walks backwards to find the variable being accessed
 * if variable already in scope - good
 * otherwise, keep walking backwards into outer scopes (one after other) to access its value
 * 
 * @question
 * so how to handle this scoping rule???
 * and assign each value its dedicated index key without overlap
 * 
 * ++++++++++
 * 
 * consider:
 * let sum = 0;
 * for (let k = 1 <= 10; k++) {
 *   let dumb = k * 2;
 *   sum += k;
 * }
 * for (let k = 1; k <= 100; k++) {
 *   sum *= k;
 * }
 * 
 * should assign:
 *    sum: 0    (counter base)
 *    k : 1     (counter++)
 *    dumb: 2   (counter++)
 *    k: 1      (counter - 2 + 1)
 * 
 * though both loops use k, we can assign both the same index, cuz the two belong to different scopes
 * when the first for loop ends, that `k` & `dumb` are already dissolved (counter decrement)
 * so we can comfortably reuse its index
 * 
 * so a possible pathway could be to keep updating the counter whenever a new name is encountered
 * if name alias in a new scope, update the counter still
 * when an inner scope ends, simply decrement the counter by the number of names/declarations found within it
 * 
 * @observation
 * @insight
 * this works almost like an implicit stack machine
 * the principle is simple:
 *   - start with counter 0 at base scope
 *   - keep updating whenever a new declaration in encountered
 *   - if walking a new scope, track how many declaration did this one create
 *   - when the scope ends, decrement counter by that tracker count
 *   - CLASSIC LAST-IN-FIRST-OUT MECHANISM
 * 
 * now we need to figure out how to track scopes & scope ends
 */