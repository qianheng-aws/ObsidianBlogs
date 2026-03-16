Relation: [[SqlValidator]]

Name-resolution scope. Represents any position in a parse tree than an expression can be, or anything in the parse tree which has columns.
When validating an expression, say "foo"."bar", you first use the resolve method of the scope where the expression is defined to locate "foo". If successful, this returns a namespace describing the type of the resulting object.