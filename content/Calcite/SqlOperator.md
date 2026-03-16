#calcite #basic
is a type of node in a SQL parse tree (it is NOT a  node in a SQL parse tree). It includes functions, operators such as '=', and syntactic constructs such as 'case' statements. Operators may represent query-level expressions (e.g. {@link [[SqlSelectOperator]]} or row-level expressions (e.g. {@link org.apache.calcite.sql.fun.[[SqlBetweenOperator]]}.

API
- createCall produces [[SqlCall]]
- 