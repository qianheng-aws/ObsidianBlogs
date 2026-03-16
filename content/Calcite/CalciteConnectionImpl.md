`CalciteConnectionImpl` 是 Calcite 中实现 JDBC Connection 接口的核心类之一。它充当了 Calcite 与外部客户端应用程序之间的桥梁,提供了查询执行、元数据获取、事务控制等功能。

`CalciteConnectionImpl` 的主要职责包括:

1. **解析和验证 SQL 查询**
   通过 `CalcitePrepareImpl` 将 SQL 查询字符串解析为关系代数表达式([[RelNode]]),并进行类型检查和语义验证。

2. **生成查询执行计划**
   使用查询优化器(如 [[VolcanoPlanner]])基于解析后的 RelNode 生成高效的查询执行计划。

3. **执行查询**
   调用执行引擎(如 [[EnumerableInterpretable]])执行优化后的查询计划,并返回查询结果。

4. **管理数据源连接**
   维护与底层数据源(如 JDBC 数据库)的连接,转发对应的 DDL/DML 操作。

5. **获取元数据信息**
   提供获取数据库、表、列等元数据信息的接口,支持跨数据源的统一元数据视图。

6. **事务控制**
   支持事务的开启、提交、回滚等操作,确保查询执行的原子性。

7. **会话管理**
   维护与当前连接相关的会话状态,如设置参数、临时表等。

8. **资源管理**
   负责连接、语句、结果集等资源的生命周期管理和释放。

`CalciteConnectionImpl` 是 Calcite 与外部应用程序交互的主要入口点,它将 SQL 查询请求转换为内部可执行的关系代数表达式,并协调各个内部组件(解析器、优化器、执行器等)完成查询处理。同时,它还提供了元数据访问、事务控制等必要的功能,确保了 Calcite 作为统一查询层的正常运行。

## API
- executeQuery ->  execute raw query and return Enumerator
- createStatement -> create [[CalciteStatement]]
- 