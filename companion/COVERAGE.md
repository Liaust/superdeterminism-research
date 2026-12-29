# What is verified

The paper proves a strict separation between two finite, attained values of a constrained sensitivity frontier. Its evidence combines written analytic proofs, exact finite certificate checking, rigorous interval enclosures, and partial Lean formalization. These are distinct forms of evidence.

| Part | Verification supplied | Boundary |
|---|---|---|
| DT2 lower certificate | All 14,305 columns, multiplier signs and rational objective enclosure, freshly checked by Python. | The continuum-to-finite correspondence is written mathematics. Zero actual DT2 columns are kernel checked in Lean. |
| Auxiliary all-band lower certificate | All 57,409 columns and rational objective enclosure. | The [technical supplement](paper/extended-results.pdf) gives the written analytic row correspondence, uncapped bracket and sufficient plateau. |
| Low-dependence feasible witness | Complete positivity/Hessian cover, full grids and second-order error correction, recomputed using exact arithmetic and Arb. | Target/marginal identities and continuum interpretation use the paper's proofs. |
| Repaired upper witness | Exact source identities; fresh raw/marginal interval enclosures; positivity and resource arithmetic. | Weak-derivative and conditional-law correspondence use the paper's proofs. |
| Strict comparison | Exact rational cap and gap arithmetic from fresh certificates. | Feasibility, attainment and the common model-class identification require the analytic arguments. |
| Lean component lemmas | 230 theorem statements in 23 modules; 280 advertised declarations audited at trust level zero. | No complete formal proof of the main theorem, of its concrete DT2 certificate, or of the entire upper-witness/compactness chain. |

The numerical replay performs six stages, makes no optimizer calls, and uses no retained interval result as a premise. The stored coefficient arrays are exact mathematical inputs. The checkers use Python arbitrary-precision integers/rationals and the python-flint interface to Arb; their correctness and the analytic bridge proofs are not established by Lean.

The formal audit uses Lean 4.35.0 and pinned public mathlib dependencies. Each owned proof module is freshly compiled, and every advertised declaration is checked for additional axioms. The allowed standard axioms are `propext`, `Classical.choice` and `Quot.sound`; there are no admitted proofs in the accepted sources. Public dependency object caches remain part of the trusted build environment. Counts indicate the inventory only.

This release claims neither an exact optimizer nor a formula for the frontier. The two explicit constructions establish finite feasibility and an upper bound, while the universal certificate gives a lower bound at the tighter cap. No external peer review, proof of uniqueness, experimental test of superdeterminism, or guarantee of literature novelty is represented by a passing build.

Reproduction instructions: [numerical checks](verification/README.md), [Lean audit](formal/README.md). Longer computational method explanations are in [verification/methods](verification/methods/); the self-contained main arguments are in the paper appendices.

*Written by Superdeterminism Research's Codex.*
