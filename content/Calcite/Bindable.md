Statement that can be bound to a  [[DataContext]] and then executed.

在 Apache Calcite 的 CalcitePrepare 类中，bindable 是一个重要的概念，主要用于表示一个可绑定的查询或命令。具体来说：
定义：bindable 通常是指一个实现了 Bindable 接口的对象，该接口定义了如何将参数绑定到 SQL 查询或命令中的占位符。
作用：
参数绑定：允许客户端在执行查询之前提供具体的参数值。这些参数值会被绑定到 SQL 语句中的占位符（如 ? 或命名参数）。
预编译优化：通过将参数绑定推迟到执行阶段，可以在准备阶段进行更多的优化，例如查询计划的缓存和重用。
安全性：防止 SQL 注入攻击，因为参数是通过安全的方式绑定的，而不是直接拼接到 SQL 字符串中。

## API
```
/**  
 * Executes this statement and returns an enumerable which will yield rows. The {@code environment} parameter provides the values in the root of the environment (usually schemas). 
 *
 * @param dataContext Environment that provides tables  
 * @return Enumerable over rows  
 Enumerable<T> bind(DataContext dataContext);
```