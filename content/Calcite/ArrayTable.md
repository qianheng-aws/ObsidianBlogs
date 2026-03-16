 #schema
 Implementation of table that reads rows from column stores, one per column.  
Column store formats are chosen based on the type and distribution of the  values in the column; see {@link Representation} and  
 {@link RepresentationType}.

It use guava Supplier to create a supplier for  providing table content. Inner the supplier implementation, a ColumnLoader is created to load values from column-stored source table
