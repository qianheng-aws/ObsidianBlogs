#LogReduce 

[[Simple Log Service]]
It supports cluster highly similar logs and extract patterns from the logs, somehow like a material view but I guess it will apply text similarity log parser to generate a new field before materialization.  
[https://www.alibabacloud.com/help/en/sls/user-guide/logreduce](https://www.alibabacloud.com/help/en/sls/user-guide/logreduce)

The above doc does not give concrete implementation of how to find pattern, but another doc implies using text similarity algorithm on the logs. [https://help.aliyun.com/zh/sls/user-guide/algorithms-1](https://help.aliyun.com/zh/sls/user-guide/algorithms-1)