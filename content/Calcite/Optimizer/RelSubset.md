
 Subset of an equivalence class where all relational expressions have the  same physical properties.  
  
Physical properties are instances of the [[RelTraitSet]], and consist  of traits such as calling convention and collation (sort-order).  
  
 For some traits, a relational expression can have more than one instance.  For example, R can be sorted on both [X] and [Y, Z]. In which case, R would belong to the sub-sets for [X] and [Y, Z]; and also the leading edges [Y] and  [].


## Fields
<b>state</b>
 Physical property state of current subset. Values: 
 0: logical operators, NONE convention is neither DELIVERED nor REQUIRED  
 1: traitSet DELIVERED from child operators or itself  
 2: traitSet REQUIRED from parent operators  
 3: both DELIVERED and REQUIRED 
 

---
在 Apache Calcite 中,`RelSubset` 是一个重要的数据结构,它用于表示一组等价的关系表达式([[RelNode]])。在查询优化过程中,`RelSubset` 扮演着关键的角色。

`RelSubset` 的主要作用如下:

1. **等价类表示**  
    `RelSubset` 将具有相同逻辑语义但不同物理实现的 `RelNode` 组合在一起,形成一个等价类。这些 `RelNode` 在逻辑上是等价的,但在物理执行方面可能有所不同,例如不同的连接算法、不同的连接顺序等。
    
2. **代价评估**  
    `RelSubset` 会为其中包含的每个 `RelNode` 计算代价,并选择代价最低的 `RelNode` 作为该等价类的最佳实现。这个过程称为代价评估,是查询优化的关键步骤之一。
    
3. **规则应用**  
    优化器会在 `RelSubset` 上应用各种优化规则,生成新的等价 `RelNode`。新生成的 `RelNode` 会被添加到对应的 `RelSubset` 中,以便进行进一步的优化和代价评估。
    
4. **子查询优化**  
    `RelSubset` 也用于子查询优化。每个子查询都会被视为一个独立的 `RelSubset`,并在该子查询范围内进行优化。
    
5. **规则剪枝**  
    通过维护 `RelSubset` 的成员关系,优化器可以避免重复应用规则,从而提高优化效率。
    

总的来说,`RelSubset` 是 Calcite 查询优化器的核心数据结构之一,它将等价的关系表达式组织在一起,并为每个等价类选择最优的物理执行计划。通过在 `RelSubset` 上应用各种优化规则,Calcite 可以有效地探索查询执行计划的搜索空间,并找到性能最佳的执行计划。