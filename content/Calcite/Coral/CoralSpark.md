his is the main API class for Coral-Spark.  

Use `process` to get an instance of  CoralSparkInfo, which contains  
1) [[Spark SQL]]
2) Base [[Table]]
3) [[Spark UDF]] List
4) [[SqlNode]] Representation

This class converts a IR RelNode to a Spark SQL by  
1) Transforming it to a Spark RelNode with Spark details [[IRRelToSparkRelTransformer]]  
2) Constructing a Spark SQL AST by using [[SparkRelToSparkSqlConverter]]
