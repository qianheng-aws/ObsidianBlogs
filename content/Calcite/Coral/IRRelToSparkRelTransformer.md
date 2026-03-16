#Coral
  
This class applies series of transformations to make a IR RelNode compatible with Spark. It uses Calcite's RelShuttle and RexShuttle to traverse the RelNode Plan.
During traversal it identifies and transforms UDFs. 
1. Identify UDF if it is defined in [[TransportableUDFMap]] and adds it to a List<SparkUDFInfo>
2. Rewrites UDF name in the RelNode plan  for example: com.linkedin.dali.udf.date.hive.EpochToEpochMilliseconds -> epochToEpochMilliseconds

Use `transform` to get an instance of [[SparkRelInfo]] which contains the Spark RelNode and SparkUDFInfoList.