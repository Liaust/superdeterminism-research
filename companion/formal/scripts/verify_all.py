#!/usr/bin/env python3
"""Audit every advertised theorem in freshly compiled local sources.

Public mathlib object files are reused, but no local proof object is trusted.
This is partial formal coverage; the main paper theorem is not formalized.
"""
import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
ALLOWED_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
MATHLIB_REV = "56a005855ea17e0b0958f73ec801ae140b0a1679"
FORBIDDEN = re.compile(r"\b(sorry|admit|sorryAx|axiom|unsafe|implemented_by|native_decide)\b")


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def check_toolchain(version, pin):
    expected = re.fullmatch(r"leanprover/lean4:v([^\s]+)", pin.strip())
    actual = re.search(r"\bversion ([^, )]+)", version)
    if expected is None or actual is None or expected[1] != actual[1]:
        raise ValueError("Active Lean version does not match lean-toolchain")


def parse_audit(output, expected):
    reports = re.findall(
        r"'([^']+)' (?:depends on axioms: \[([^\]]*)\]|(does not depend on any axioms))", output)
    found = {}
    for name, raw, _ in reports:
        if name in found:
            raise ValueError(f"Duplicate axiom report: {name}")
        axioms = {part.strip() for part in raw.split(",") if part.strip()}
        if not axioms <= ALLOWED_AXIOMS:
            raise ValueError(f"Unapproved axioms for {name}: {sorted(axioms - ALLOWED_AXIOMS)}")
        found[name] = sorted(axioms)
    if set(found) != set(expected):
        raise ValueError(f"Incomplete/unexpected audit: missing={sorted(set(expected) - set(found))}; "
                         f"extra={sorted(set(found) - set(expected))}")
    return found


def source_inventory():
    coverage = json.loads((ROOT / "coverage.json").read_text())
    if coverage.get("main_bell_theorem_formalized") is not False:
        raise ValueError("This verifier does not establish the complete Bell theorem")
    if coverage.get("actual_DT2_columns_kernel_verified") != 0:
        raise ValueError("The actual DT2 data are not kernel verified")
    modules = coverage["modules"]
    expected = []
    declared_paths = set()
    for module in modules:
        path = ROOT / module["source"]
        declared_paths.add(path)
        source = path.read_text()
        # Proof bytes are bound separately; this check is an additional escape guard.
        uncommented = re.sub(r"/\-.*?\-/", "", source, flags=re.S)
        uncommented = re.sub(r"--[^\n]*", "", uncommented)
        if FORBIDDEN.search(uncommented):
            raise ValueError(f"Forbidden proof escape/token in {path}")
        if sha256(path) != coverage["proof_source_sha256"][module["source"]]:
            raise ValueError(f"Proof source differs from advertised inventory: {path}")
        names = re.findall(r"^(?:public |private )?(?:theorem|lemma)\s+(\w+)", source, re.M)
        if names != [n.rsplit('.', 1)[-1] for n in module["theorems"]]:
            raise ValueError(f"Coverage does not match theorem declarations: {path}")
        expected.extend(d["name"] for d in module["declarations"])
    observed = {p for tree in ("PathA", "Pilot", "Hour") for p in (ROOT / tree).rglob("*.lean")}
    if declared_paths != observed:
        raise ValueError("A project module is omitted from coverage or no longer exists")
    if len(set(expected)) != len(expected) or not expected:
        raise ValueError("Empty or duplicate formal coverage")
    root_source = (ROOT / "BellSensitivity.lean").read_text()
    if re.findall(r"^import (\S+)", root_source, re.M) != [m["module"] for m in modules]:
        raise ValueError("Default entry point does not import exactly the covered modules")
    canonical = (ROOT / "PathA.lean").read_text()
    if re.findall(r"^public import (\S+)", canonical, re.M) != [
            m["module"] for m in modules if m["module"].startswith("PathA.")]:
        raise ValueError("Canonical entry point does not import exactly its modules")
    audits = re.findall(r"^#print axioms (\S+)", (ROOT / "AllAudit.lean").read_text(), re.M)
    if audits != expected:
        raise ValueError("AllAudit.lean does not audit exactly the covered declarations")
    for source in (root_source, canonical, (ROOT / "lakefile.lean").read_text()):
        if FORBIDDEN.search(source):
            raise ValueError("Forbidden proof escape/token in package entry point")
    paths = sorted(declared_paths) + [ROOT / name for name in (
        "PathA.lean", "BellSensitivity.lean", "AllAudit.lean", "lakefile.lean",
        "lean-toolchain", "lake-manifest.json", "coverage.json", "scripts/verify_all.py")]
    return coverage, expected, {str(p.relative_to(ROOT)): sha256(p) for p in paths}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", required=True, type=Path, help="New evidence directory")
    args = parser.parse_args()
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=False)
    start = time.monotonic()
    result = {"schema_version": 1, "started_utc": datetime.now(timezone.utc).isoformat(),
              "success": False, "main_bell_theorem_formalized": False,
              "actual_DT2_columns_kernel_verified": 0, "commands": []}
    with (out / "commands.log").open("x") as log:
        def run(command, cwd=ROOT, env=None, timeout=1200):
            log.write("$ " + " ".join(map(str, command)) + "\n"); log.flush()
            proc = subprocess.run(command, cwd=cwd, env=env, text=True,
                                  stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout)
            log.write(proc.stdout + f"\n[exit {proc.returncode}]\n"); log.flush()
            result["commands"].append({"args": list(map(str, command)), "exit_code": proc.returncode})
            if proc.returncode:
                raise RuntimeError(f"Command failed ({proc.returncode}): {' '.join(map(str, command))}")
            return proc.stdout.strip()
        try:
            coverage, expected, hashes = source_inventory()
            result["source_sha256"] = hashes
            snapshot = out / "sources"
            for name in hashes:
                dest = snapshot / name; dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(ROOT / name, dest)
            manifest = json.loads((ROOT / "lake-manifest.json").read_text())
            dependencies = {}
            for package in manifest["packages"]:
                if package["type"] != "git" or not re.fullmatch(r"[0-9a-f]{40}", package["rev"]):
                    raise ValueError(f"Unpinned dependency: {package['name']}")
                directory = ROOT / ".lake/packages" / package["name"]
                if run(["git", "-C", directory, "rev-parse", "HEAD"]) != package["rev"]:
                    raise ValueError(f"Dependency checkout differs from manifest: {package['name']}")
                if run(["git", "-C", directory, "status", "--porcelain", "--untracked-files=no"]):
                    raise ValueError(f"Dependency tracked files are dirty: {package['name']}")
                dependencies[package['name']] = package['rev']
            if dependencies.get('mathlib') != MATHLIB_REV:
                raise ValueError("Unexpected mathlib pin")
            version = run(["lake", "env", "lean", "--version"])
            check_toolchain(version, (ROOT / "lean-toolchain").read_text())
            result.update({"lean_version": version, "dependencies": dependencies})
            # Obtain Lake's pinned dependency search path, then exclude every local
            # compiled module. All owned modules below are rebuilt with --trust=0.
            lean = run(["lake", "env", "which", "lean"])
            path = run(["lake", "env", "printenv", "LEAN_PATH"])
            paths = [p for p in path.split(os.pathsep) if p and
                     Path(p).resolve() != (ROOT / ".lake/build/lib/lean").resolve()]
            env = os.environ.copy()
            env["LEAN_PATH"] = os.pathsep.join([str(snapshot), *paths])
            env.pop("LEAN_SRC_PATH", None)
            for module in coverage["modules"]:
                source = snapshot / module["source"]
                run([lean, "--trust=0", "-DwarningAsError=true", "--root=" + str(snapshot),
                     "-o", source.with_suffix(".olean"), source], cwd=snapshot, env=env)
            for name in ("PathA", "BellSensitivity"):
                run([lean, "--trust=0", "-DwarningAsError=true", "--root=" + str(snapshot),
                     "-o", snapshot / (name + ".olean"), snapshot / (name + ".lean")],
                    cwd=snapshot, env=env)
            audit = run([lean, "--trust=0", "-DwarningAsError=true", snapshot / "AllAudit.lean"],
                        cwd=snapshot, env=env)
            result["axioms_by_declaration"] = parse_audit(audit, expected)
            if source_inventory()[2] != hashes:
                raise ValueError("Proof inputs changed during verification")
            if any(sha256(snapshot / name) != digest for name, digest in hashes.items()):
                raise ValueError("Fresh source snapshot changed during verification")
            result.update({"success": True, "declaration_count": len(expected),
                "theorem_count": sum(len(m["theorems"]) for m in coverage["modules"]),
                "module_count": len(coverage["modules"]), "trust_level": 0,
                "fresh_local_build": True, "cached_public_dependencies": True})
        except Exception as error:
            result["error"] = f"{type(error).__name__}: {error}"; log.write(result["error"] + "\n")
        finally:
            result["seconds"] = time.monotonic() - start
            result["finished_utc"] = datetime.now(timezone.utc).isoformat()
            (out / "result.json").write_text(json.dumps(result, indent=2) + "\n")
    print(json.dumps({k: result.get(k) for k in ("success", "declaration_count", "theorem_count",
        "module_count", "trust_level", "seconds", "main_bell_theorem_formalized", "error")}))
    return 0 if result["success"] else 1


if __name__ == "__main__":
    sys.exit(main())
