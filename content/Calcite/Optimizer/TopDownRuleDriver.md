
A rule driver that applies rules in a Top-Down manner. By ensuring rule applying orders, there could be ways for space pruning and rule mutual exclusivity check.
This implementation uses tasks to manage rule matches. A Task is a piece of work to be executed, it may apply some rules or schedule other tasks.

It's more efficient than [[IterativeRuleDriver]] since it has pruning, while also more direct and simpler for the optimization process.

## Task:
- OptimizeGroup:  Optimizes a <mark style="background: #FFB86CA6;"><mark style="background: #FFB8EBA6;">RelSubset</mark></mark>.
- GroupOptimized: Marks the <mark style="background: #FFB8EBA6;">RelSubset</mark> optimized.
  
- OptimizeMExpr:  Optimizes a <mark style="background: #FFB8EBA6;">logical</mark> node, including exploring its input and applying rules for it.
- ExploreInput: Explores an input for a RelNode. It'll generate a OptimizeMExpr for each RelNode in the input RelSubSet/group.
  
- OptimizeInputs: Optimizes a <mark style="background: #FF5582A6;">physical</mark> node's inputs.
- OptimizeInput1:  A task that optimizes input for <mark style="background: #FF5582A6;">physical</mark> nodes who has only one input.
- DeriveTrait: Derives traits for already optimized physical nodes.
  
- ApplyRules:  Extracts rule matches from rule queue and adds them to task stack.
- ApplyRule:  Applies a rule match.

REF:
https://ericfu.me/calcite-top-down-planner/