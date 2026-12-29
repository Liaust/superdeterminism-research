# A dependence–sensitivity trade-off in planar Bell models

Leonardo Miranda · Preprint v1.0.0 · 31 October 2026

[Read the paper](paper/main.pdf) · [Technical supplement](paper/extended-results.pdf) · [Verification scope](COVERAGE.md) · [Citation](CITATION.cff)

How much must the distribution of a hidden angle change as the measurement
settings change? For the planar Bell models studied here, tightening the
dependence budget from 0.32 to 0.2175 raises the minimum sensitivity.

Dependence measures the largest total variation distance between conditional
distributions. Sensitivity measures how fast those distributions can change
per radian of movement in the settings.

| Dependence budget | Bound on the minimum sensitivity per radian |
| --- | --- |
| 0.2175 | At least 0.556251795 |
| 0.32 | At most 0.544182031197922 |

Both minima are finite and attained. The exact frontier remains open.
The result assumes a hidden circle, angular threshold responses, a uniform
product setting prior and independence of the hidden angle from each setting
separately. It gives no experimental test of superdeterminism.

The [supplement](paper/extended-results.pdf) covers the all-band certificate,
bounds on the uncapped optimum and a sufficient cap for reaching that optimum.

## Reproduce the numerical results

Start at the root of `Liaust/superdeterminism-research`. The first command
takes you to `companion/`. This is the starting directory for the Lean and
PDF instructions below. The original paper and verification guide refer to
this directory as the repository root.

```sh
cd companion
python3.13 -m venv .venv
.venv/bin/python -m pip install -r verification/requirements.txt
.venv/bin/python -I -B verification/verify.py --out results-numerical
.venv/bin/python -I -B verification/tests/test_lower_adapters.py --bundle verification --out results-controls
```

With the pinned dependencies installed, both checks run offline. Use fresh
output directories for each run. Keep assertions enabled. Both `-O` and
`-OO` disable them.

Look for `all_current_certificate_checks_passed` in
`results-numerical/SUMMARY.json`. The [six stages](verification/README.md)
check 14,305 DT2 columns and 57,409 all-band columns, then verify the two
witnesses. The certified lower bound on the gap is
`6034881901039/500000000000000`. The [controls](verification/tests/test_lower_adapters.py)
accept four valid cases and reject nine corrupt ones.

All five [mathematical inputs](verification/inputs/) are included.
The [positivity note](verification/methods/weighted-positivity.md) mentions
an earlier working document, `REASSESSMENT.md`. [Appendix B.3](paper/appendices/witnesses.tex)
gives the repair definitions. The verifier runs without that working document.

## Audit the Lean proofs

**Lean covers selected lemmas.** The main comparison still relies on written
analytic arguments and numerical certificates. Python checks the concrete
DT2 columns. Lean checks none of those columns. See the [coverage table](COVERAGE.md)
for the remaining proof obligations.

Install [elan](https://github.com/leanprover/elan) and Git. The first run
downloads Lean and the pinned public dependencies. Keep the [Lake manifest](formal/lake-manifest.json)
unchanged.

```sh
cd formal
lake exe cache get
lake build
python3 -B scripts/test_verify_all.py
python3 -B scripts/verify_all.py --output ../results-formal
```

The [audit](formal/README.md) rebuilds 23 local modules with Lean 4.35.0 at
trust level zero. It checks 280 declarations, including 230 theorems, against
an allowlist of three axioms. The public mathlib objects remain trusted.
From `companion/`, check `success` in `results-formal/result.json`.
Choose a new output directory for subsequent runs.

## Rebuild the PDFs

The PDFs are ready to read offline. To rebuild both in a separate directory,
use TeX Live with pdfLaTeX, BibTeX, AMS packages, Palatino, Math Pazo,
Latin Modern and microtype. Choose a fresh destination before copying.

```sh
cp -R paper results-paper
make -B -C results-paper
```

The outputs are `results-paper/main.pdf` and `results-paper/extended-results.pdf`.
TeX versions and metadata can change PDF bytes. The [vector figure](paper/figures/tradeoff.pdf)
is included. Its optional [generation script](paper/figures/make_tradeoff.py)
uses `matplotlib==3.10.7`.

## Source and attribution

This copy preserves the paper, supplement, sources, verification package,
Lean package, coverage statement and licenses from
`Liaust/bell-dependence-sensitivity` at tag `v1.0.0`, commit
`eefe3f45098011e35e809473ce8a15322e7b4a3d`. The PDF links still point to
that historical location. This guide and the [citation links](CITATION.cff)
reflect the new location. The original GitHub Actions workflow is omitted.
The [companion manifest](MANIFEST.json) records those changes and hashes
the files here. The [verification manifest](verification/MANIFEST.json)
is unchanged.

Leonardo Miranda directed the research. OpenAI Codex and delegated AI
agents contributed to exploration, proof development, literature comparison,
programming, verification, drafting and internal review. The paper gives the
full disclosure. The original release reports no external peer review.

The [MIT license](LICENSE-CODE) covers original code, Lean proofs and
machine-readable mathematical inputs. [CC BY 4.0](LICENSE-TEXT) covers the
paper, figures and explanatory text. Dependencies retain their own licenses.
