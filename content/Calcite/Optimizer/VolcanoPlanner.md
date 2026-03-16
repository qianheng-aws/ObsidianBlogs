VolcanoPlanner optimizes queries by transforming expressions selectively  according to a dynamic programming algorithm.

## Method
* void register(RelSet set,  RelNode rel)
  Registers a [[RelNode]], which has already been registered, in a new [[RelSet]].

/**  
 * Registers a new expression <code>exp</code> and queues up rule matches.  
 * If <code>set</code> is not null, makes the expression part of that  
 * equivalence set. If an identical expression is already registered, we * don't need to register this one and nor should we queue up rule matches. * * @param rel relational expression to register. Must be either a  
 *         {@link RelSubset}, or an unregistered {@link RelNode}  
 * @param set set that rel belongs to, or <code>null</code>  
 * @return the equivalence-set  
 private RelSubset registerImpl(  
    RelNode rel,  
    @Nullable RelSet set) {

/**  
 * Finds an expression's equivalence set. If the expression is not * registered, returns null. * * @param rel Relational expression  
 * @return Equivalence set that expression belongs to, or null if it is not  
 * registered 
  public @Nullable RelSet getSet(RelNode rel)