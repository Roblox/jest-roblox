# jest-runtime

Upstream: https://github.com/facebook/jest/tree/v27.4.7/packages/jest-runtime

---

### :pencil2: Notes

### Reusing compiled modules in Studio

A Studio host can pass `{ factoryPlans = plans }` as the second argument to
`TestRunner.new`. A host that creates its own runtimes can call
`Runtime.new(projectConfig, cache, plans)`. Allocate a separate cache per
run and use the same plans for every runtime sharing that cache. Release the
runner with `runner:cleanup()` after its tests settle, including on failure.

Each key is the lowercase hexadecimal SHA-256 of the exact ModuleScript
source. Its value contains `globals`, the names of globals assigned by the
module, and `positions`, the sorted one-based UTF-8 byte offsets of all runtime
function bodies. Include nested functions and exclude type functions. Omit
sources using environment reflection or the reserved identifier
`__jestEvaluation`. Unknown sources use fresh ModuleScripts.

Only supply analysis from a trusted Luau parser. Each evaluation gets its own
bindings and closures. Repeated calls to a function that returns a pure
callback may produce distinct callbacks even when Luau would ordinarily
share one. Avoid reuse if code depends on that identity optimization.

The raw function environment is shared. Leave plans
unset if callbacks or plugins can inspect or modify that environment.
