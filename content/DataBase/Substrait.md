---
publish: true
---

https://substrait.io/

Substrait is a format for describing compute operations on structured data. It is designed for **interoperability across different languages and systems**.

## Benefits

- Avoids every system needing to create a communication method between every other system – each system merely supports ingesting and producing Substrait and it instantly becomes a part of the greater ecosystem.
- Makes every part of the system upgradable. There’s a new query engine that’s ten times faster? Just plug it in!
- Enables heterogeneous environments – run on a cluster of an unknown set of execution engines!
- The text version of the Substrait plan allows you to quickly see how a plan functions without needing a visualizer (although there are Substrait visualizers as well!).


### Example Use Cases
- Communicate a compute plan between a SQL parser and an execution engine (e.g. [[Calcite]] SQL parsing to [[Apache Arrow]] C++ compute kernel)