<div align="center">

## 🌿 FVM D Tree Walker V1 🌿

> *ॐ श्री गणेशाय नमः*  ||  *ॐ नमः शिवाय*

</div>

This is the first tree walker based interpreter of the FVM series written in D. It's a gradual improvement over [FVM Rust Tree Walker V1](../../../rust_samples/tree_walker/v1).

### 🍁 Features
- **String Resolution Pass:** The Rust version would simply store values as string-value pairs in a hashmap — this was painfully slow. This version runs a string resolution pass first to replace all strings with unique `size_t` indices. As a result, this interpreter is nearly 7 times faster than Rust implementation.
- **Hand-Crafted Debugger:** D's in-built debugger doesnt provide pretty-view or clean indentations. Also, it prints pointee addresses instead of underlying data. As a result, we hand-wrote gorgeous debuggers for all of our AST types & nodes — with effortlessly customizability & extensibility.

### 🦚 Design
- **Soul & Consciousness:** The AST nodes are divided into 2 classes: `Soul` & `Consciousness`. Souls are the primitive nodes with strings for identifiers & names. We run string resolution pass on these Soul nodes to produce Consciousness nodes that contain no strings.
- **Simplicity:** This implementation is kept simple. As a result it doesnt have functions as first-class or even function calls as in the Rust version. This version only features `long`, `bool`, arithmetic, comparison, while, if & if-else.
- **LIFO Evaluation Mechanism:** The evaluation mechanism is mostly same as Rust version. AST nodes are mere read-only. Evaluation happens in a dedicated environment which is stored in class `Consciousness`. Every new scope pushes it's own scope onto the environment's hashmaps (associative arrays) and pops it whenever scope ends.
