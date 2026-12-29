"""Replay two v1.0.0 finite dual certificates and test corrupt copies."""

from fractions import Fraction as Q
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile


def replay(label, checker, certificate, columns, work):
    def run(source, dest):
        return subprocess.run(
            [sys.executable, "-I", "-B", checker, "--certificate", str(source),
             "--out", str(dest)],
            text=True, capture_output=True,
        )

    data = Path(certificate).read_bytes()
    target = work / f"{label}.json"
    success = run(certificate, target)
    success.check_returncode()
    result = json.loads(target.read_text())
    assert result["status"] == "PASS" and result["columns_checked"] == columns
    assert result["certificate_sha256"] == hashlib.sha256(data).hexdigest()
    assert result["max_nonobjective_column"] <= 0
    if label == "DT2":
        assert result["v_minus_denominator"] <= 0
        assert Q(result["rational_affine_intercept_lower"]) >= Q("0.908316")
        assert 0 < Q(result["rational_D_penalty_upper"]) <= Q("1.618686")
        print("DT2: 14305 columns, L + 1.618686 D >= 0.908316")
    else:
        assert result["objective_minus_denominator"] <= 0
        assert Q(result["rational_L_lower"]) > Q("0.515749479975")
        print("All-band: 57409 columns, L > 0.515749479975")

    # Violate an inequality sign, then invalidate a column without a sign change.
    for field, value in (("z", 1), ("y", 10**30)):
        broken = json.loads(data)
        broken[field][0] = value
        mutated = work / f"{label}-{field}.json"
        mutated.write_text(json.dumps(broken))
        output = work / f"invalid-{label}-{field}.json"
        failure = run(mutated, output)
        assert failure.returncode != 0 and not output.exists()
        assert "AssertionError" in failure.stderr
    print(f"{label}: rejected a positive inequality multiplier and a damaged equality multiplier")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions required. Run without -O or -OO.")
    with tempfile.TemporaryDirectory(dir=".") as scratch:
        replay("DT2", "check_dt2.py", "dt2-dual.json", 14305, Path(scratch))
        replay("All-band", "check_all_band.py", "all-band-dual.json", 57409, Path(scratch))
