"""Reconstruct selected exact input identities from Appendix B of the paper."""

from fractions import Fraction as Q
import hashlib
import json
from pathlib import Path


if not __debug__:
    raise SystemExit("Assertions required. Run without -O or -OO.")

# B.1. The 100 perturbations in the null-potential basis vanish at thresholds
# before differentiation. Lemma B.1 proves this for arbitrary coefficients.
model = json.loads(Path("witness-second.json").read_text())
assert model["base_coefficients"] == ["pi^2/6-469/250", "2/25", "-3/100", "7/500"]
# Compare the rational part of sum (-1)^k b_k = 2 - pi^2/6.
assert Q(469, 250) + Q(2, 25) + Q(3, 100) + Q(7, 500) == 2
terms = model["coefficients_rational"]
assert len(terms) == 100
coefficients = {(k, l): Q(b) for k, l, b in terms}
assert set(coefficients) == {(k, l) for k in range(1, 11) for l in range(1, 11)}
print("Small-diameter input: base cancellation and all 100 rational coefficient positions")

# B.3. Work with integer numerators throughout.
raw = Path("source-kernel.json").read_bytes()
source = json.loads(raw)
binding = json.loads(Path("folded-source-binding.json").read_text())
assert hashlib.sha256(raw).hexdigest() == binding["source_sha256"]
p, den = source["numerators"], source["denominator"]
assert source["N"] == binding["source_N"] == 128 and den == 16384000000000000
assert len(p) == 128 and all(len(row) == 128 for row in p)
assert all(type(x) is int and x > 0 for row in p for x in row)
for i in range(128):
    assert sum(p[i]) == sum(row[i] for row in p) == den
    assert sum(p[j][(j + i) % 128] for j in range(128)) == den
    for j in range(128):
        assert p[i][j] == p[j][i] == p[(i+64) % 128][(j+64) % 128]
print("Histogram: positive, 128 rows, columns and cyclic diagonals normalized, both symmetries")


def folded(i, j):
    i += 32
    j += 32
    return 128 * sum(
        p[(i+a) % 128][(j+b) % 128] + p[(-i-1+a) % 128][(-j-1+b) % 128]
        for a in (0, 64) for b in (0, 64)
    )


height_den = 8 * den
assert binding["folded_n"] == 64 and height_den == binding["folded_height_denominator"]
B = [[folded(i, j) for j in range(64)] for i in range(64)]
assert Q(min(map(min, B)), height_den) == Q(binding["minimum_folded_height_rational"])
for i in range(64):
    assert sum(B[i]) == sum(row[i] for row in B) == 64 * height_den
    assert sum(B[j][(i+j) % 64] for j in range(64)) == 64 * height_den
    for j in range(64):
        assert B[i][j] == B[j][i] == B[63-i][63-j]
nodes = [
    Q(sum(B[i][(i+k) % 64] * (1 if i+k < 64 else -1) for i in range(64)),
      64 * height_den)
    for k in range(65)
]
assert nodes == [Q(x, binding["correlator_denominator"]) for x in binding["correlator_numerators"]]
assert nodes[0] == 1 and nodes[-1] == -1
assert all(nodes[k] == -nodes[64-k] for k in range(65))
assert all(a > b for a, b in zip(nodes, nodes[1:]))
# The source is not exact. At the first midpoint, a rational interpolated
# value cannot equal cos(pi/128). Check strict separation by six double-angle steps.
midpoint = (nodes[0] + nodes[1]) / 2
x = midpoint
for _ in range(6):
    x = 2*x*x - 1
assert x != 0  # cos(64*pi/128) = 0.
print("Folded input: 65 matching nodes, normalized slices, reflection and exchange")
print("Unrepaired source misses the cosine target at pi/128 in doubled coordinates")
