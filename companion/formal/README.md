# Partial Lean formalization

This package contains 230 theorem statements across 23 modules, with 280 explicitly audited declarations (theorems and selected supporting definitions). It preserves the accepted proof sources. The namespaces `PathA`, `Pilot` and `Hour` identify successive proof-development groups; they do not indicate distinct logical foundations.

**The main quantitative theorem is not fully formalized.** In particular, zero columns of the actual DT2 certificate are checked by Lean. Generic finite-duality soundness, finite-to-continuum projection ingredients, and weaker Bell bounds are formalized; instantiating them with the stored DT2 multipliers and completing the analytic upper/attainment chain remain outside this package. The numerical verification is separate.

## Reproduce

Install the standard [elan toolchain manager](https://github.com/leanprover/elan#installation), then from this directory:

```sh
lake exe cache get
lake build
python3 -B scripts/test_verify_all.py
python3 -B scripts/verify_all.py --output ../results-formal
```

`lean-toolchain` pins Lean 4.35.0. The Lake manifest pins mathlib to `56a005855ea17e0b0958f73ec801ae140b0a1679` and records all nine public dependencies. Do not run `lake update` to newer revisions when reproducing this version. The cache command downloads public dependency objects; the subsequent audit rebuilds every local proof from source in a new directory.

The output directory must not already exist. The audit checks dependency revisions and tracked-file cleanliness, binds the selected source bytes, compiles all 23 modules at `--trust=0` with warnings as errors, and requires exactly one axiom report for each advertised declaration. Only `propext`, `Classical.choice` and `Quot.sound` are allowed; an incomplete report, an extra module, a source mismatch or a proof escape fails the audit. The eight guard tests exercise omitted modules, wrong versions and unexpected axioms, among other rejection cases.

The audit uses cached public mathlib objects. It freshly rebuilds the owned proof sources; it does not rebuild all of Lean or mathlib from their foundational source. This trusted-base distinction is also true of conventional mathlib development.

## Coverage

| Group | Modules | Theorems | Scope |
|---|---:|---:|---|
| `PathA` | 5 | 50 | Four-state sanity model; finite grid-repair identities; perturbation identities and scalar constants; threshold calculus. |
| `Pilot` | 7 | 50 | Density total variation, event/expectation transfer, continuous local Bell bounds, planar threshold outcomes and known weaker bounds. |
| `Hour` | 11 | 130 | Finite duality/sparse columns, sampled projections and uniform bins, marginal quadrature, mixtures and half-setting averaging, triangle projection ingredients. |

`coverage.json` names every audited declaration and binds each proof source by SHA-256. The default `BellSensitivity` target imports all covered modules. `AllAudit.lean` is the complete declaration audit. The older `PathA` entry point remains available for its five modules. Theorem counts are inventories, not percentages of the paper proved or claims of novelty.

See the repository's [coverage statement](../COVERAGE.md) and paper for the remaining written mathematical arguments. Original code/proofs are under [MIT](../LICENSE-CODE). Dependencies retain their own licenses and are downloaded, not vendored.

*Written by Superdeterminism Research's Codex.*
