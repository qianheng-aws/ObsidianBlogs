 Rule that is parameterized via a configuration.

1. `RelRule`将最终取代[[RelOptRule]]作为定义优化规则的类。新的规则类应该继承`RelRule`而不是`RelOptRule`。
    
2. 如果规则是[[ConverterRule]]的子类,并且不需要额外的属性,只需在类中创建一个`public static final Config DEFAULT_CONFIG`常量即可。
    
3. 如果规则不是`ConverterRule`的子类,需要创建一个内部`interface Config extends RelRule.Config`,并使用`@Value.Immutable`注解。如果内部类嵌套层次较深,可以使用`@Value.Enclosing`注解来避免生成的类名冲突。
    
4. 在`Config`接口中,为每个配置属性创建一对getter和setter方法。
    
5. 在`Config`接口中,创建一个`DEFAULT`常量,表示该规则的默认配置。
    
6. 不要在规则类中创建`INSTANCE`常量。相反,在一个单独的持有者类中创建规则的命名实例,通常命名为`XxxRules`。该实例基于`Config.DEFAULT`或`DEFAULT_CONFIG`创建。
    
    

总的来说,这些准则旨在为`RelRule`的定义提供一种统一的模式,使用Immutables注解处理器自动生成配置类,并在单独的持有者类中创建规则实例,以避免循环加载等问题。