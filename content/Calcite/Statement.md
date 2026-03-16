#java/sql #linq4j

There is 2 concepts of statement in Calcite

## Statement in Linq4j
stands for expressions in [[linq4j]]

## Statement in [[Avatica]]
extends from [[JDBC]] statement
它实现了 JDBC 的 `Statement` 接口,为 Calcite 提供了与 JDBC 应用程序集成的能力。`AvaticaStatement` 的主要作用是将 JDBC 应用程序发送的 SQL 查询转换为 Calcite 内部的关系代数表达式,并执行这些表达式以获取查询结果。它充当了 JDBC 应用程序与 Calcite 查询引擎之间的桥梁。