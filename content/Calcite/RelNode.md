#calcite #basic

## Method
/**  
 * Receives notification that this expression is about to be registered. The * implementation of this method must at least register all child * expressions. * * @param planner Planner that plans this relational node  
 * @return Relational expression that should be used by the planner  
 RelNode onRegister(RelOptPlanner planner);