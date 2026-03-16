A materialized view is a database object that contains the result of a query, similar to a view, but the query result is stored physically on disk rather than being computed on-the-fly. Materialized views are designed to improve query performance by pre-computing and storing the results of complex or frequently executed queries.

Profiling Enhancement:
Sketches([[HyperLogLog]]) + parallelism + information theory(CALCITE-1616)