#calcite #project
https://github.com/apache/calcite
https://calcite.apache.org/

Apache top-level project

Query planning framework used in many projects and products

Also works standalone: embedded federated query engine with SQL/JDBC front end.

![[Pasted image 20250110105232.png]]
- Core: Operator expressions(relational algebra[[RelNode]]) and planner(based on Volcano/Cascades)
- External: Data storage, algorithms and catalog; Federation via [[Adapter]]
- Optional: SQL parser, JDBC & ODBC drivers
- Extensible: Planner rewrite rules, statistics, cost mod
Concept:
[[SqlNode]]
[[RelNode]]
