"""Build a Studio test place with an automatically generated Jest module index."""

import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile


def module_sources(node, root):
    if node["className"] == "ModuleScript":
        for name in node.get("filePaths", []):
            if name.endswith((".lua", ".luau")):
                yield (root / name).read_bytes().replace(b"\r\n", b"\n")
    for child in node.get("children", []):
        yield from module_sources(child, root)


def analyze(scanner, sources):
    data = bytearray()
    for source in sources:
        data.extend(f"{len(source)}\n".encode())
        data.extend(source)
    output = subprocess.run([scanner], input=data, stdout=subprocess.PIPE, check=True)
    for line in output.stdout.decode().splitlines():
        if not line:
            yield None
            continue
        names, offsets = line.split("|")
        yield {"globals": names.split(), "positions": [int(n) for n in offsets.split()]}


def index(scanner, sources):
    unique = {hashlib.sha256(source).hexdigest(): source for source in sources}
    plans = analyze(scanner, unique.values())
    groups = {}
    for digest, plan in zip(unique, plans, strict=True):
        if plan is not None:
            groups.setdefault(digest[:2], {})[digest] = plan

    result = {"$className": "Folder"}
    count = 0
    for key, group in groups.items():
        text = json.dumps(group, separators=(",", ":"))
        # Leave oversize buckets on the ordinary fresh-copy path.
        if len(text.encode()) < 200_000:
            result[key] = {"$className": "StringValue", "$properties": {"Value": text}}
            count += len(group)
    print(f"Indexed {count} of {len(unique)} distinct module sources")
    return result


def build(project, scanner, output):
    root = project.parent
    model = json.loads(project.read_text(encoding="utf-8"))
    runtime = model["tree"]["ReplicatedStorage"]["Packages"]["JestRuntime"]
    if "FactoryIndex" in runtime:
        raise ValueError("JestRuntime already has a FactoryIndex")
    tree = subprocess.check_output(["rojo", "sourcemap", project.name], cwd=root)
    runtime["FactoryIndex"] = index(scanner, module_sources(json.loads(tree), root))
    # Keep Rojo's relative paths intact without modifying the source project.
    with tempfile.NamedTemporaryFile(
        mode="w", dir=root, suffix=".project.json", encoding="utf-8", delete=False
    ) as staging:
        temporary = Path(staging.name)
    try:
        temporary.write_text(json.dumps(model), encoding="utf-8")
        subprocess.run(["rojo", "build", temporary.name, "-o", output], cwd=root, check=True)
    finally:
        temporary.unlink(missing_ok=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scanner", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--project", type=Path, default=Path("default.project.json"))
    args = parser.parse_args()
    build(args.project.resolve(), args.scanner.resolve(), args.output.resolve())
