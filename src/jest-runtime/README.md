# jest-runtime

Upstream: https://github.com/facebook/jest/tree/v27.4.7/packages/jest-runtime

---

### :pencil2: Notes

### Automatic module reuse in Studio

Build the [indexed test place](../../scripts/module-index/README.md) to prepare
module metadata. The runner has no reuse setting. At first import it looks up
the module's source digest, then compiles an eligible wrapper once per runner.
Each evaluation gets its own Jest require, timer bindings, mocks and variables.
The cache holds compiled functions only. A missing index or source mismatch
uses fresh ModuleScripts. Call `runner:cleanup()` when the run settles.

Studio requires permission to read and write ModuleScript source. Direct uses
of environment reflection take the fresh-copy path. Code outside a module
can still inspect its callbacks and observe the shared raw environment. The
loader cannot isolate untrusted code. Pure callbacks may compare differently
because reused code captures a new value for each evaluation.
