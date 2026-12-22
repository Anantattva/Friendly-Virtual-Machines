// ॐ श्री गणेशाय नमः \\
// ।। ॐ नमः शिवाय ।। \\
// @date_start 16th December, 2026

// @core
// @design
// this files contains definitions of the
// structs, enums and algebraic data types
// for the nodes of our AST
// ++ the execution methods are in `karma.d` file

module soul;

import std.sumtype : SumType;

/**
 * @mental_model
 * @thinking_flow
 * 
 * to get the most basic AST nodes right
 * we only need 4 simple ingredients:
 *   - values / elements / primitive types our AST can conceive
 *   - operators / base operation types our AST can percieve
 *   - expression & statement
 *       - a line can only be 2 things: either it does something (expression) OR it declares something (statement)
 *       - everything else is a just a combinatorial variation of these
 * 
 * below are defined all the 4 fundamentals we need, with a dedicated section for each
 * 
 * ++ also separate types are defined (empty of strings) for usage in execution
 */

///// ================== \\\\\
///// +++++ VALUES +++++ \\\\\
///// ================== \\\\\

// @value
// for simplicity, have long only for now
// use sumtypes so that more can be added later
alias Element = SumType!(long, bool);

///// ===================== \\\\\
///// +++++ OPERATORS +++++ \\\\\
///// ===================== \\\\\

// @operator
enum UnaryOperator {
  // arithmetic
  Negate,
  // boolean
  Not,
}

// @operator
enum BinaryOperator {
  // arithmetic
  Add,
  Sub,
  Mul,
  Div,
  Rem,

  // comparison
  Eq,
  Ne,
  Gt,
  Lt,
  Ge,
  Le,

  // binary/boolean
  And,
  Or,
  Xor,
}

///// ======================= \\\\\
///// +++++ EXPRESSIONS +++++ \\\\\
///// ======================= \\\\\

// @expression
alias Expression = SumType!(Element, UnaryExpression, BinaryExpression, VariableAccess);

// @expression
struct UnaryExpression {
  UnaryOperator op;
  Expression* value;
}

// @expression
struct BinaryExpression {
  Expression* lhs;
  BinaryOperator op;
  Expression* rhs;
}

// @expression
struct VariableAccess {
  string name;
}

///// ====================== \\\\\
///// +++++ STATEMENTS +++++ \\\\\
///// ====================== \\\\\

// @statement
alias Statement = SumType!(VariableDeclaration, VariableReassignment, While, If, IfElse);

// @statement
// for simplicity, have no constants for now
struct VariableDeclaration {
  string name;
  Expression* value;
}

// @statement
struct VariableReassignment {
  string name;
  Expression* newValue;
}

// @block
// dynamic array of statements
alias Block = Statement[];

// @statement
struct While {
  Expression* loopCondition;
  Block* loopBody;
}

// @statement
struct If {
  Expression* ifClause;
  Block* ifBranch;
}

// @statement
struct IfElse {
  Expression* ifClause;
  Block* ifBranch;
  Block* elseBranch;
}

///// ================================== \\\\\
///// +++++ CONSCIOUSNESS STRUCTS +++++ \\\\\\
///// ================================== \\\\\

// @design
// @optimization
// in AST, all names are strings
// however, before execution, we strip out all strings
// ++ instead replace them with `size_t` indices
// this provides much greater performance by eliminating painful string lookup overheads
// ++ for clarity in names, the consciousness versions are prefixed with 'Cons'

// @note
// @invariants
// value & operators dont change
// both AST & consciousness use same (since they dont involve strings already)

// @expression
// consciousness expression
alias ConsExpression = SumType!(Element, ConsUnExpression, ConsBinExpression, ConsVarAccess);

// @expression
// consciousness unary expression
struct ConsUnExpression {
  UnaryOperator op;
  ConsExpression* value;
}

// @expression
// consciousness binary expression
struct ConsBinExpression {
  ConsExpression* lhs;
  BinaryOperator op;
  ConsExpression* rhs;
}

// @expression
// consciousness variable access
struct ConsVarAccess {
  size_t index;
}

// @statement
// consciousness variable declaration
struct ConsVarDeclaration {
  size_t index;
  ConsExpression* value;
}

// @statement
// consciousness variable reassignment
struct ConsVarReassignment {
  size_t index;
  ConsExpression* newValue;
}

// @statement
// consciousness statement
alias ConsStatement = SumType!(ConsVarDeclaration, ConsVarReassignment, ConsWhile, ConsIf, ConsIfElse);

// @block
// dynamic array of consciousness statements
alias ConsBlock = ConsStatement[];

// @statement
// consciousness while loop
struct ConsWhile {
  ConsExpression* loopCondition;
  ConsBlock* loopBody;
}

// @statement
// consciousness if
struct ConsIf {
  ConsExpression* ifClause;
  ConsBlock* ifBranch;
}

// @statement
// consciousness if-else
struct ConsIfElse {
  ConsExpression* ifClause;
  ConsBlock* ifBranch;
  ConsBlock* elseBranch;
}