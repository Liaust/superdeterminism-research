# What changes when the simulator forgets one bit?

In this photon simulator, one bit records which half of an angular sector contains the source angle. Both halves produce the same optical signs. Dropping that bit leaves every predicted photon probability unchanged, yet raises a conditional covariance cost from **0.04903 to 0.05232**, above a proposed limit of 0.05.

[Leonardo Miranda's original preprint](companion/paper/main.pdf) studies sensitivity under a dependence budget in planar Bell models. Paths A through F here belong to a separate [Pet Theory programme](packs/field/programme.json) on Gerard ’t Hooft's Cellular Automaton Interpretation. AI investigators and reviewers produced the record. All 13 claims remain provisional. Scientific priority and physical relevance remain open.

[Read the report](packs/field/report.pdf) · [Browse the evidence offline](packs/field/index.html) · [Explore the source map offline](packs/field/library.html) · [Open the handoff](packs/field/pack.json)

## How the question changed

The [source map](packs/field/library.json) links ’t Hooft's [optical signs and angular density](https://arxiv.org/pdf/1405.1548v3#page=42) (§3.6.1, equations 3.19 and 3.25) to the model. [Sen and Valentini](https://arxiv.org/pdf/2003.12195v5#page=2) discuss multiple setting devices and selectors in §II. The numerical caps below are additional assumptions.

- [A](packs/field/paths/A/files/bounds.md) finds an obstruction when both filters obey Malus's law given both settings and the source angle. [C](packs/field/paths/C/files/angles.md) finds a solution after averaging over the distant setting.
- [B](packs/field/paths/B/files/derivation.md) records two raw bits and one selector per wing. Its [second study](packs/field/paths/B/files/tradeoff.md) measures the effect of angular compression on dependence. [D](packs/field/paths/D/files/composition.md) tests how many independent sources can share two setting bits.
- A new investigator forked those five reviewed units. [E](packs/field/paths/E/files/bounds.md) replaced B's total variation budgets with a conditional odds cap of 11/5. Eight sectors worked and one 16-state partition failed. [E's final note](packs/field/paths/E/files/dependence.md) asked whether eight sectors can also meet a covariance cap of 0.05.
- A second fork addressed that question in [F](packs/field/paths/F/research.json). [AI reviewers suggested](packs/field/paths/F/files/derivation.md#what-was-supplied) a sector argument and an angular band. F adds a common lower bound and a midpoint construction. The pack preserves the input hashes and omits the private notes and source PDFs.

## What F claims

Each of 64 equally likely records must yield all four ideal outcome probabilities. At fixed raw bits, flipping either selector changes each hidden state's weight by at most a factor of 11/5. Shared zeros are allowed. Pooling records with the same settings must recover each state's angular mass.

Each sign sector has one losing setting pair in the Bell game. Let X and Y indicate whether each wing's selected bit matches its losing bit. Compute their covariance C given the raw bits and hidden state. [The cost γ](packs/field/paths/F/files/derivation.md#experiment-and-normalization) averages max(0, −C) where both selectors can change settings. Merging states introduces a covariance between their conditional means.

| Hidden information used for conditioning | Provisional result |
| --- | --- |
| [Eight sign sectors](packs/field/paths/F/files/derivation.md#eight-sectors) | γ > 0.050869728639550. The exact minimum is open. |
| [Two equal halves per sector](packs/field/paths/F/files/derivation.md#equal-contiguous-halves) | γ ≈ 0.049027516208 attains the bound across feasible refinements. Pooling still works at fixed selectors. |
| [Band membership within each sector](packs/field/paths/F/files/derivation.md#supplied-band) | Same cost. This witness fails 64 of the 256 stronger pool checks. |
| Either construction, after summing each pair of hidden states within every record | γ ≈ 0.052316728676. Recompute the conditional probabilities after the sum. |
| [E's radial cut or the exact angle](packs/field/paths/F/files/derivation.md#why-es-split-still-fails) | Already excluded by the odds, pools and outcome requirements. |

## Check the result

Use a trusted [Pet Theory checkout at 3c2d462](https://github.com/Liaust/pet-theory/tree/3c2d4628a4a700a786f2127971f65a06483bafcd) beside this repository. Start in that checkout. Verification displays evidence without running research scripts.

```sh
pack=../superdeterminism-research/packs/field
python3 -m pet_theory verify "$pack" --trace F:C2
python3 -m pet_theory verify "$pack" --receipts
```

Inspect [verify.py](packs/field/paths/F/files/verify.py), [halves.py](packs/field/paths/F/files/halves.py) and the [replay guide](packs/field/paths/F/files/replay.md) first. Use an isolated copy with assertions enabled. Both scripts use only the standard library.

```sh
(
  cd "$pack/paths/F/files" || exit 1
  python3 -I -S verify.py || exit 1
  python3 -I -S halves.py
)
```

Compare the [band output](packs/field/paths/F/files/result-R857157d22dcf.txt) and [midpoint output](packs/field/paths/F/files/result-R669040ae99af.txt). The midpoint check covers 64 rows, 256 outcome cells, 2,048 directed odds comparisons and 256 pools. Floating-point results may differ in the last digits. The universal bounds require the [sector argument](packs/field/paths/F/files/derivation.md#eight-sectors) and the [pointwise inequality](packs/field/paths/F/files/derivation.md#a-lower-bound-with-arbitrary-within-sector-resolution).

The [original handoff](packs/field/SHA256SUMS) is unchanged. Of 19 tests, 12 have recorded runs. A fresh copy on CPython 3.13.15 reproduced every recorded exit code and output, including [B's failed numerical check and its replacement](packs/field/paths/B/files/device-replay.md).

## Continue independently

From the same Pet Theory checkout, choose a new destination outside this repository.

```sh
python3 -m pet_theory fork "$pack" ../field-check \
  "Can the midpoint contrast be recovered using exact arithmetic?" --limit 1
python3 -m pet_theory resume ../field-check
python3 -m pet_theory onboard ../field-check
```

The fork inherits seven reviewed units and no permissions. The [historical access note](packs/field/paths/E/files/origin.md) predates this release.

For a challenge, build the midpoint table independently in ℚ(√2). Check the same weights before and after merging. One violated constraint defeats that witness. A valid eight-sector table with γ ≤ 0.05 would refute F:C1.

For a physical test, specify a preparation mechanism first. Which source register does it select, and does it imply either cap? The observed photon probabilities alone cannot decide.
