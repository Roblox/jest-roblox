"""Run with python test_index.py <module-index executable>."""

import json
import sys
from pathlib import Path
from build import analyze, index


def test(scanner):
    nested = 'local s = "é›ª"; function f(x: number) return function() return x end end'.encode()
    sources = [
        nested,
        b"counter += 1; return counter",
        b"local counter = 1; return counter",
        b"return getfenv()",
        b"return setfenv",
        b"return loadstring",
        b"return debug.loadmodule",
        b"return __jestEvaluation",
        b"local =",
    ]
    plans = list(analyze(scanner, sources))
    assert plans[0] == {
        "globals": ["f"],
        "positions": [nested.index(b" return function") + 1, nested.index(b" return x") + 1],
    }
    assert plans[1] == {"globals": ["counter"], "positions": []}
    assert plans[2] == {"globals": [], "positions": []}
    assert plans[3:] == [None] * 6
    model = index(scanner, [nested, nested, b"return getfenv()"])
    values = [json.loads(v["$properties"]["Value"]) for k, v in model.items() if k != "$className"]
    assert len(values) == 1
    assert list(values[0].values()) == [plans[0]]


if __name__ == "__main__":
    test(Path(sys.argv[1]).resolve())
    print("Index checks passed")
