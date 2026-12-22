// ॐ श्री गणेशाय नमः \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 18th December, 2026

// this file contains helper methods
// that helps transforms AST before execution

/**
 * the purification process is very simple
 * 
 * gives each unique declaration its unique `size_t` index
 * then produce a new 'Consciousness AST' with strings replaced with indices
 * 
 * obviously, uses recursive parser-like function calls
 * each function handles its own nodes and call other functions for nested nodes
 * 
 * all methods are functional, dont mutate data, hence annotated with 'const'
 * they simply return the purified 'Consciousness Node'.
 */

module purify;

import soul;

import std.stdio : writeln;
import std.sumtype : match;
import std.format : format;
import std.algorithm.iteration : map;
import std.array : array;

// @data
// @helper_struct
// we use this struct to hold indices associated with each unique declaration
// and then produce a new AST with string replaces with `size_t` indices
struct NameIndex {
  string name;
  size_t index;
}

class Purifier {
  const Block* ast;
  size_t counter = 0;
  NameIndex[] indices;
  
  // @initialize
  this(const Block* program) {
    this.ast = program;
  }

  // +++ PURIFICATION METHODS +++ \\

  ConsExpression* purifyExpression(const Expression* expr) {
    return (*expr).match!(
      (const Element element) {
        return new ConsExpression(element);
      },
      (const UnaryExpression unExpr) {
        return new ConsExpression(ConsUnExpression(
          unExpr.op,
          purifyExpression(unExpr.value)
        ));
      },
      (const BinaryExpression binExpr) {
        return new ConsExpression(ConsBinExpression(
          purifyExpression(binExpr.lhs),
          binExpr.op,
          purifyExpression(binExpr.rhs)
        ));
      },
      (const VariableAccess varAccess) {
        return new ConsExpression(ConsVarAccess(getIndexOfName(varAccess.name)));
      },
    );
  }

  ConsStatement* purifyStatement(const Statement* stmt) {
    return (*stmt).match!(
      (const VariableDeclaration varDec) {
        const string name = varDec.name;
        // << update counter whenever a new declaration is found >> \\
        this.counter++;
        if (checkIfUniqueName(name)) {
          this.indices ~= NameIndex(name, this.counter - 1);
          return new ConsStatement(ConsVarDeclaration(this.counter - 1, purifyExpression(varDec.value)));
        } else {
          return new ConsStatement(ConsVarDeclaration(getIndexOfName(name), purifyExpression(varDec.value)));
        }
      },
      (const VariableReassignment varReassign) {
        return new ConsStatement(ConsVarReassignment(
          getIndexOfName(varReassign.name),
          purifyExpression(varReassign.newValue)
        ));
      },
      (const While whileStmt) {
        return new ConsStatement(ConsWhile(
          purifyExpression(whileStmt.loopCondition),
          purifyBlock(whileStmt.loopBody)
        ));
      },
      (const If ifStmt) {
        return new ConsStatement(ConsIf(
          purifyExpression(ifStmt.ifClause),
          purifyBlock(ifStmt.ifBranch)
        ));
      },
      (const IfElse ifElseStmt) {
        return new ConsStatement(ConsIfElse(
          purifyExpression(ifElseStmt.ifClause),
          purifyBlock(ifElseStmt.ifBranch),
          purifyBlock(ifElseStmt.elseBranch)
        ));
      },
    );
  }

  ConsBlock* purifyBlock(const Block* block) {
    return [(*block)
      .map!((ref const stmt) => *purifyStatement(&stmt))
      .array].ptr;
  }

  ConsBlock* purifyProgram() {
    auto output = purifyBlock(this.ast);
    debug writeln("Purifier's internal indices state:\n", this.indices);
    return output;
  }

  // +++ HELPER METHODS +++ \\
  
  bool checkIfUniqueName(const string name) {
    foreach_reverse(nameIndex; this.indices) {
      if (nameIndex.name == name) {
        // << match found -> not unique >> \\
        return false;
      }
    }
    // << match not found -> unique >> \\
    return true;
  }

  size_t getIndexOfName(const string name) {
    foreach_reverse(nameIndex; this.indices) {
      if (nameIndex.name == name) {
        return nameIndex.index;
      }
    }
    throw new Exception(format("Tried to index a unique or unaccounted name: ", name));
  }
}