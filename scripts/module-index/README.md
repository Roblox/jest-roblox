# Build the indexed Studio test place

This prototype runs against the repository's default Rojo project. Build the
scanner once with CMake, a C++17 compiler and a checkout of Luau. Use the same
Luau version as the host when possible. The scanner uses only the AST library.

```sh
cmake -S scripts/module-index -B target/index -DLUAU_SOURCE=/path/to/luau
cmake --build target/index --config Release --target module-index
```

From the repository root with Wally dependencies installed, run these commands
with Python 3.10 or newer and Rojo on PATH. For Visual Studio generators the
executable is normally `target/index/Release/module-index.exe`.

```sh
python -B scripts/module-index/test_index.py target/index/module-index
python -B scripts/module-index/build.py target/index/module-index test.rbxl
```

Open the resulting place with Studio's RunScript task and run
`scripts/module-index/smoke.luau`. The script checks that two runtimes compile
one wrapper, keep independent imports and pass the JestRuntime tests.

The builder reads the files in the Rojo sourcemap and generates a temporary
project beside the original. It adds a folder of JSON buckets under
`ReplicatedStorage.Packages.JestRuntime`. Each key identifies the exact source
by SHA-256. Each value contains one-based UTF-8 byte positions of function
bodies and the names of globals assigned by the module. The builder leaves
source files and the original project untouched.

The scanner omits unsupported or invalid modules. Studio uses fresh copies for
missing or invalid entries and for writes that would shadow an inherited
global. A module changed after the build misses the old entry. Rebuild the
place to index the changed source. Only use indexes generated from trusted
sources. The index describes executable code and the digest checks freshness,
not the authority of the builder.

This prototype targets normal test isolation. Code that inspects raw function
environments through an external callback can still see the same environment
across evaluations. See the runtime README for limits.
