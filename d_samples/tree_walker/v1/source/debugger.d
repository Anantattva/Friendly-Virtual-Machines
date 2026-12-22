// ॐ श्री गणेशाय नमः \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 20th December, 2026

/**
 * @design 
 * 
 * this file contains the `Debugger` class
 * and methods for debugging our structs & types
 * 
 * D's standard debugger prints address & pointers instead of underlying data
 * also provides no indentations
 * 
 * here we implement those gorgeously
 * 
 * @mental_model
 * 
 * the design of the debugger is simple
 * it runs classic recursive parser-like functions on structs
 * until it hits base case like `Element`
 * 
 * ++ SINGLE SOURCE OF TRUTH PATTERN ++
 * 
 * the `Debugger.indentIndex` keeps increment as long as we are walking within inner nests
 * then starts decrementing as we move out
 * 
 * current implementation uses 2 spaces per indent margin
 * u may change `Debugger.indent` string to change it
 * 
 * we call `Debugger.getIndent()` function to get the indent margin within our current block/node
 * 
 * as a result, u only need to change one line to format whole AST neatly, instead of each function
 * 
 * ++ FUNCTIONS DESIGN ++
 * 
 * each function call means we are nesting within a new scope
 * as a result, each function increments `Debugger.indentIndex`
 * and decrements it as the functions ends
 * ++ this effortlessly handles nesting indents
 * 
 * each function follows a clean template:
 *   indentIndex++
 *   string inner = innerNodeDebugFunctionCall()
 *   string output = getIndent() ~ "NodeName(\n"
 *     ~ inner ~ "\n"
 *     ~ getIndent() ~ ")"
 *   indentIndex--
 *   return output
 * 
 * `Block` & `ConsBlock` use [] brackets
 * 
 * excepts base cases like: `Element`, `UnaryOperator` & `BinaryOperator`
 * all leave newlines & indents for inner nodes
 * 
 * all methods are functional, dont mutate data, hence annotated with 'const'
 * they simply return the debugged string
 */

module debugger;

import soul;

import std.sumtype : match;
import std.algorithm.iteration : map;
import std.array : array, join, replicate;
import std.conv : to;

class Debugger {
  // 2 whitespaces, adjust if u want 3 or 4
  string indent = "  ";
  
  // start indents at -1 for a reason, dont change,
  // it allows use to handle painful `Block` cases neatly without chaos - as `Block` may or may not need indents
  long indentIndex = -1;  
  
  // +++ DEBUGGER +++ \\

  // ++ debugger methods ++

  // @helper
  string getIndent() {
    return this.indent.replicate(this.indentIndex);
  }

  // @helper
  string debugElement(const Element element) {
    // @design: increment indentIndex whenever entering a new scope debug >> \\
    // @design: decrement indentIndex whenever exiting the current scope's debug >> \\
    // << CLASSIC STACK PUSH-POP MECHANISM >> \\
    this.indentIndex++;
    string elementInner = element.match!(
      (const bool val) {
        string inner = "bool(" ~ val.to!string() ~ ")";
        return inner;
      },
      (const long val) {
        string inner = "long(" ~ val.to!string() ~ ")"; 
        return inner;
      },
    );
    string output = this.getIndent() ~ "Element(" ~ elementInner ~ ")";
    this.indentIndex--;
    return output;
  }

  // @helper
  string debugUnaryOperator(const UnaryOperator op) {
    // << debug outer >> \\
    this.indentIndex++;
    // << debug inner >> \\
    string inner = op.to!string();
    string output = this.getIndent() ~ "UnaryOperator(" ~ inner ~ ")";
    this.indentIndex--;
    return output;
  }

  // @helper
  string debugBinaryOperator(const BinaryOperator op) {
    // << debug outer >> \\
    this.indentIndex++;
    // << debug inner >> \\
    string inner = op.to!string();
    string output = this.getIndent() ~ "BinaryOperator(" ~ inner ~ ")";
    this.indentIndex--;
    return output;
  }

  // ++ for pretty printing a "Soul AST" ++
  
  string debugExpression(const Expression* expr) {
    this.indentIndex++;
    string inner = (*expr).match!(
      (const Element element) => debugElement(element),
      (const UnaryExpression unExpr) => debugUnaryExpression(unExpr),
      (const BinaryExpression binExpr) => debugBinaryExpression(binExpr),
      (const VariableAccess varAccess) => debugVariableAccess(varAccess),
    );
    string output = this.getIndent() ~ "Expression(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }

  string debugUnaryExpression(const UnaryExpression unExpr) {
    this.indentIndex++;
    string inner = debugUnaryOperator(unExpr.op) ~ ",\n"
      ~ debugExpression(unExpr.value);
    string output = this.getIndent() ~ "UnaryExpression(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }
  
  string debugBinaryExpression(const BinaryExpression binExpr) {
    this.indentIndex++;
    string inner = debugExpression(binExpr.lhs) ~ ",\n"
      ~ debugBinaryOperator(binExpr.op) ~ ",\n"
      ~ debugExpression(binExpr.rhs);
    string output = this.getIndent() ~ "BinaryExpression(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }

  string debugVariableAccess(const VariableAccess varAccess) {
    this.indentIndex++;
    this.indentIndex++;
    string inner = this.getIndent() ~ "\"" ~ varAccess.name ~ "\"";
    this.indentIndex--;
    string output = this.getIndent() ~ "VariableAccess(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }
  
  string debugVariableDeclaration(const VariableDeclaration varDec) {
    this.indentIndex++;
    // << inner name + expression >> \\
    this.indentIndex++;
    string inner = this.getIndent() ~ "\"" ~ varDec.name ~ "\",\n";
    this.indentIndex--;
    inner ~= this.debugExpression(varDec.value);
    // << outer styling + name >> \\
    string output = this.getIndent() ~ "VariableDeclaration(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }
  
  string debugVariableReassignment(const VariableReassignment varReassign) {
    this.indentIndex++;
    // << inner name + expression >> \\
    this.indentIndex++;
    string inner = this.getIndent() ~ "\"" ~ varReassign.name ~ "\",\n";
    this.indentIndex--;
    inner ~= this.debugExpression(varReassign.newValue);
    // << outer styling + name >> \\
    string output = this.getIndent() ~ "VariableReassignment(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }
  
  string debugStatement(const Statement stmt) {
    this.indentIndex++;
    string inner = stmt.match!(
      (const VariableDeclaration varDec) {
        return this.debugVariableDeclaration(varDec);
      },
      (const VariableReassignment varReassign) {
        return this.debugVariableReassignment(varReassign);
      },
      (const While whileStmt) {
        this.indentIndex++;
        string conditionString = this.debugExpression(whileStmt.loopCondition);
        string bodyString = this.debugBlock(whileStmt.loopBody);
        string output = this.getIndent() ~ "While(\n"
          ~ conditionString ~ ",\n"
          ~ bodyString ~ "\n"
          ~ this.getIndent() ~ ")";
        this.indentIndex--;
        return output;
      },
      (const If ifStmt) {
        this.indentIndex++;
        string conditionString = this.debugExpression(ifStmt.ifClause);
        string bodyString = this.debugBlock(ifStmt.ifBranch);
        string output = this.getIndent() ~ "If(\n"
          ~ conditionString ~ ",\n"
          ~ bodyString ~ "\n"
          ~ this.getIndent() ~ ")";
        this.indentIndex--;
        return output;
      },
      (const IfElse ifElseStmt) {
        this.indentIndex++;
        string conditionString = this.debugExpression(ifElseStmt.ifClause);
        string ifBranchString = this.debugBlock(ifElseStmt.ifBranch);
        string elseBranchString = this.debugBlock(ifElseStmt.elseBranch);
        string output = this.getIndent() ~ "IfElse(\n"
          ~ conditionString ~ ",\n"
          ~ ifBranchString ~ "\n"
          ~ elseBranchString ~ "\n"
          ~ this.getIndent() ~ ")";
        this.indentIndex--;
        return output;
      },
    );
    string output = this.getIndent() ~ "Statement(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }

  string debugBlock(const Block* block) {
    this.indentIndex++;
    string inner = (*block)
      .map!((stmt) => debugStatement(stmt))
      .array
      .join(",\n");
    string output = this.getIndent() ~ "Block[\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ "]";
    this.indentIndex--;
    return output;
  }

  // ++ for pretty printing a "Consciousness AST" ++
  
  string debugConsExpression(const ConsExpression* expr) {
    this.indentIndex++;
    string inner = (*expr).match!(
      (const Element element) => debugElement(element),
      (const ConsUnExpression unExpr) => debugConsUnExpression(unExpr),
      (const ConsBinExpression binExpr) => debugConsBinExpression(binExpr),
      (const ConsVarAccess varAccess) => debugConsVarAccess(varAccess),
    );
    string output = this.getIndent() ~ "ConsExpression(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }

  string debugConsUnExpression(const ConsUnExpression unExpr) {
    this.indentIndex++;
    string inner = debugUnaryOperator(unExpr.op) ~ ",\n"
      ~ debugConsExpression(unExpr.value);
    string output = this.getIndent() ~ "ConsUnExpression(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }
  
  string debugConsBinExpression(const ConsBinExpression binExpr) {
    this.indentIndex++;
    string inner = debugConsExpression(binExpr.lhs) ~ ",\n"
      ~ debugBinaryOperator(binExpr.op) ~ ",\n"
      ~ debugConsExpression(binExpr.rhs);
    string output = this.getIndent() ~ "ConsBinExpression(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }

  string debugConsVarAccess(const ConsVarAccess varAccess) {
    this.indentIndex++;
    this.indentIndex++;
    string inner = this.getIndent() ~ varAccess.index.to!string();
    this.indentIndex--;
    string output = this.getIndent() ~ "ConsVarAccess(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }
  
  string debugConsVarDeclaration(const ConsVarDeclaration varDec) {
    this.indentIndex++;
    // << inner name + expression >> \\
    this.indentIndex++;
    string inner = this.getIndent() ~ varDec.index.to!string() ~ ",\n";
    this.indentIndex--;
    inner ~= this.debugConsExpression(varDec.value);
    // << outer styling + name >> \\
    string output = this.getIndent() ~ "ConsVarDeclaration(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }
  
  string debugConsVarReassignment(const ConsVarReassignment varReassign) {
    this.indentIndex++;
    // << inner name + expression >> \\
    this.indentIndex++;
    string inner = this.getIndent() ~ varReassign.index.to!string() ~ ",\n";
    this.indentIndex--;
    inner ~= this.debugConsExpression(varReassign.newValue);
    // << outer styling + name >> \\
    string output = this.getIndent() ~ "ConsVarReassignment(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }
  
  string debugConsStatement(const ConsStatement stmt) {
    this.indentIndex++;
    string inner = stmt.match!(
      (const ConsVarDeclaration varDec) {
        return this.debugConsVarDeclaration(varDec);
      },
      (const ConsVarReassignment varReassign) {
        return this.debugConsVarReassignment(varReassign);
      },
      (const ConsWhile whileStmt) {
        this.indentIndex++;
        string conditionString = this.debugConsExpression(whileStmt.loopCondition);
        string bodyString = this.debugConsBlock(whileStmt.loopBody);
        string output = this.getIndent() ~ "ConsWhile(\n"
          ~ conditionString ~ ",\n"
          ~ bodyString ~ "\n"
          ~ this.getIndent() ~ ")";
        this.indentIndex--;
        return output;
      },
      (const ConsIf ifStmt) {
        this.indentIndex++;
        string conditionString = this.debugConsExpression(ifStmt.ifClause);
        string bodyString = this.debugConsBlock(ifStmt.ifBranch);
        string output = this.getIndent() ~ "ConsIf(\n"
          ~ conditionString ~ ",\n"
          ~ bodyString ~ "\n"
          ~ this.getIndent() ~ ")";
        this.indentIndex--;
        return output;
      },
      (const ConsIfElse ifElseStmt) {
        this.indentIndex++;
        string conditionString = this.debugConsExpression(ifElseStmt.ifClause);
        string ifBranchString = this.debugConsBlock(ifElseStmt.ifBranch);
        string elseBranchString = this.debugConsBlock(ifElseStmt.elseBranch);
        string output = this.getIndent() ~ "ConsIfElse(\n"
          ~ conditionString ~ ",\n"
          ~ ifBranchString ~ "\n"
          ~ elseBranchString ~ "\n"
          ~ this.getIndent() ~ ")";
        this.indentIndex--;
        return output;
      },
    );
    string output = this.getIndent() ~ "ConsStatement(\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ ")";
    this.indentIndex--;
    return output;
  }

  string debugConsBlock(const ConsBlock* block) {
    this.indentIndex++;
    string inner = (*block)
      .map!((stmt) => debugConsStatement(stmt))
      .array
      .join(",\n");
    string output = this.getIndent() ~ "ConsBlock[\n"
      ~ inner ~ "\n"
      ~ this.getIndent() ~ "]";
    this.indentIndex--;
    return output;
  }
}