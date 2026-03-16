`EnumerableInterpretable` 是 Calcite 中用于解释执行关系代数表达式(RelNode)的一个执行引擎。它属于 Calcite 的解释执行器(Interpreter)组件。

`EnumerableInterpretable` 的主要作用是:

1. **执行关系代数表达式**
   `EnumerableInterpretable` 可以解释执行任意 RelNode 表达式,包括各种投影(Project)、过滤(Filter)、连接(Join)、聚合(Aggregate)等操作。它通过遍历 RelNode 树,对每个节点执行相应的关系代数操作,从而计算出最终结果。

2. **支持多种执行模式**
   `EnumerableInterpretable` 支持多种执行模式,包括:
   - 内存模式(Memory Mode): 将所有中间结果存储在内存中,适合小数据量查询。
   - 迭代模式(Iterated Mode): 通过迭代器的方式逐行计算,避免内存过大。
   - 向量化模式(Vectorized Mode): 基于向量化执行,支持 SIMD 指令集加速。

3. **可扩展性**
   `EnumerableInterpretable` 具有良好的可扩展性。开发者可以为自定义的 RelNode 操作符实现相应的解释执行逻辑,从而扩展 `EnumerableInterpretable` 的功能。

4. **查询测试**
   `EnumerableInterpretable` 常被用于查询测试和验证。由于它是一个解释执行器,执行过程相对直观,有利于调试和验证查询的正确性。

5. **查询优化反馈**
   `EnumerableInterpretable` 可以为查询优化器提供执行时的反馈信息,如中间结果的基数、数据分布等,有助于优化器选择更优的执行计划。

总的来说,`EnumerableInterpretable` 作为 Calcite 的解释执行引擎,为查询执行、查询测试、优化反馈等提供了重要支持。它是 Calcite 查询处理架构中一个不可或缺的组件。


## API
- toBindable: transform [[RelNode]] tree to [[Bindable]]
- getBindable: transform [[ClassDeclaration]] to [[Bindable]]