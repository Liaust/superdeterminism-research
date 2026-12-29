# Numerical certificate replay

These selected mathematical inputs and checkers accompany the paper. They do not require an optimizer, an external dataset, or the research workspace. Python integers and rational arithmetic check finite certificates; Arb ball arithmetic encloses transcendental functions and continuum bounds. The paper supplies the analytic correspondence and compactness arguments.

From the repository root, using Python 3.13:

```sh
python3.13 -m venv .venv
.venv/bin/python -m pip install -r verification/requirements.txt
.venv/bin/python -I -B verification/verify.py --out results-numerical
```

The output directory must not already exist. Assertions are essential: do not use Python's `-O` or `-OO`. The tested Python patch release is recorded in `.python-version`; NumPy and python-flint versions are pinned. A complete replay is normally on the order of minutes, using one numerical-library thread. The positivity and diameter enumeration are the longest stages.

| Stage | Input and checked claim |
|---|---|
| `dt2` | `inputs/dt2-dual.json`: every one of 14,305 integer columns, required multiplier signs, full cut list, and rational objective enclosure. |
| `all-band` | `inputs/all-band-dual.json`: all 57,409 columns and the auxiliary universal lower bound. |
| `source` | `inputs/source-kernel.json`: exact matrix identities, all finite setting-pair diameter comparisons, and source-lift error/resource bounds. |
| `repair` | Source plus `inputs/folded-source-binding.json`: freshly evaluated raw-kernel and marginal enclosures, positivity, repaired diameter and sensitivity. |
| `small-D` | `inputs/witness-second.json`: complete positivity/Hessian cover, sensitivity and diameter grids for the low-dependence witness. |
| `small-D-refined` | Same witness: Fourier/Arb derivative bounds and the sharper second-order diameter correction. |

`SUMMARY.json` gives exact rational conclusions. In particular, it checks

```
F(87/400) >= 111250359/200000000
          > 272091015598961/500000000000000 >= F(8/25)
```

as a numerical consequence of the paper's analytic hypotheses and bridges. It checks both cap feasibility bounds and the strict gap `6034881901039/500000000000000`. This executable is not a complete formal proof of the displayed continuum theorem.

`MANIFEST.json` hashes this verification package, including the five selected mathematical input files. Historical hashes within those inputs are identifiers, not files that the computation reads. `expected/` stores comparison values: each interval enclosure is recomputed, and retained results are not used as mathematical premises. `methods/` explains the algorithms; the paper appendices contain the full theorem arguments.

The worker guard records Python file opens and rejects undeclared Python reads and network/process calls. It is not an operating-system sandbox: native libraries, the Python runtime and generic system runtime locations remain trusted. An optional `--deny-private-probe /absolute/path/to/file` checks rejection of a file outside the allowed bundle/runtime/output roots.

Focused certificate controls (four valid inputs and nine deliberately corrupt inputs):

```sh
.venv/bin/python -I -B verification/tests/test_lower_adapters.py \
  --bundle verification --out results-controls
```

See [formal coverage](../COVERAGE.md) for the separate Lean boundary. Source code is under [MIT](../LICENSE-CODE); this explanation and the method notes are under [CC BY 4.0](../LICENSE-TEXT).

*Written by Superdeterminism Research's Codex.*
