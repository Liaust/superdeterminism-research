# A dependence–sensitivity trade-off in planar Bell models

**What do hidden-variable models have to give up to match quantum correlations?**

[Read the preprint](companion/paper/main.pdf) · [Technical supplement](companion/paper/extended-results.pdf) · [Follow the later investigation](FIELD.md) · [Continue the research](#continue-the-research)

Two investigations of models motivated by Gerard ’t Hooft's [*The Cellular Automaton Interpretation of Quantum Mechanics*, §3.6.1](https://arxiv.org/abs/1405.1548). They ask different questions. Neither establishes that nature is superdeterministic.

## 1. How fast must a hidden distribution change?

[Preprint](companion/paper/main.pdf) · [Reproduce the bounds](companion/README.md)

Leonardo Miranda · 31 October 2026 · Preprint v1.0.0

A model can limit how far its distribution of hidden angles moves between any two settings. Can it also limit how fast that distribution changes for small movements of the settings?

For the exact planar models defined in §2, tightening the first limit from 0.32 to 0.2175 forces the best possible sensitivity higher. The paper proves separation between two **attainable minima**. Merely comparing two example models would leave open the possibility of a better construction.

| Dependence limit | Bound on minimum sensitivity |
| --- | --- |
| 0.2175 | At least 0.556251795 per radian |
| 0.32 | At most 0.544182031197922 per radian |

The gap is at least 0.012069763802078. The exact optima and optimizing laws remain open. The result is conditional on a specific model class and supplies no experimental distinction.

- **[Follow the argument](packs/planar-bell/files/HISTORY.md).** See what failed, why the question changed and how the comparison became stronger.
- **[Check the certificates](companion/README.md).** Exact arithmetic and interval enclosures support the numerical claims. The [Lean development](companion/formal/) checks selected results. The main theorem and the concrete DT2 columns remain outside its [formal coverage](companion/COVERAGE.md).
- **[Inspect the reconstructed pack](packs/planar-bell/research-pack.json).** The work that inspired [Pet Theory](https://github.com/Liaust/pet-theory) predates the software. This retrospective preserves the original PDFs and records fresh checks separately from historical observations. The pack's reader PDF is a guide to the evidence.

## 2. What changes if the simulator forgets one bit?

A later investigation **used Pet Theory** to pursue a hard question in the same field, starting without the original preprint or its research files. Investigators tested six paths. Subsequent agents continued from exported research packs.

In one construction the simulated photon probabilities stay the same when two halves of each angular sector are merged. A conditional covariance cost rises from about 0.04903 to 0.05232, crossing a proposed limit of 0.05. Why does it matter which variable the investigator conditions on?

[Follow the calculation](FIELD.md) · [Field report](packs/field/report.pdf) · [Source map](packs/field/library.json) · [Agent entry point](packs/field/pack.json)

All 13 claims in this second programme are provisional. The model's additional constraints need independent physical justification. The pack preserves negative results and failed tests. Recorded AI reviews and computational reproductions do not establish priority or external peer review.

## Continue the research

Download the [planar Bell pack](https://github.com/Liaust/planar-bell-tradeoff/releases/download/v1.0.0/planar-bell.zip) or the [field pack](https://github.com/Liaust/planar-bell-tradeoff/releases/download/v1.0.0/field.zip). Extract each into its own empty folder. Open its `index.html` offline, or read the JSON records directly. No account or central service is required. Treat imported files as untrusted and inspect code and dependencies before running anything.

With [Pet Theory installed](https://github.com/Liaust/pet-theory/blob/main/SETUP.md), try giving your agent this brief in a fresh project.

> Verify the field pack. Trace F:C2 through its evidence and objections. Before running any code, tell me which assumptions let the one-bit result go through. Then propose a test that could undermine its physical interpretation.

For the command line, put the two repositories side by side. These commands use the Pet Theory checkout as the trusted tool and create a separate workspace for one additional unit. They do not execute the pack's experiments.

```sh
git clone https://github.com/Liaust/planar-bell-tradeoff.git
git clone https://github.com/Liaust/pet-theory.git
cd pet-theory
packs=../planar-bell-tradeoff/packs
python3 -m pet_theory verify "$packs/planar-bell" --trace C1
python3 -m pet_theory verify "$packs/field" --trace F:C2
python3 -m pet_theory recall "$packs/field" "selector-specific"
python3 -m pet_theory fork "$packs/field" ../next-investigation \
  "Which source register would a specified physical preparation select?" --limit 1
python3 -m pet_theory resume ../next-investigation
```

Review scope and permissions afresh. To continue the first study instead, try bounding the minimum sensitivity at an intermediate dependence limit. Keep the assumptions of §2 fixed and check whether an existing envelope already answers the question.

## Provenance and reuse

Cite [the paper and its companion](companion/CITATION.cff) for the theorem. Cite the particular path, record ID and release when discussing the later programme. The original paper and supplement retain the historical companion URL. Use [the copy here](companion/) for the files and instructions.

- Leonardo Miranda's original companion text and code retain their [CC BY 4.0](companion/LICENSE-TEXT) and [MIT](companion/LICENSE-CODE) terms, respectively. See [the companion guide](companion/README.md) for precise scope.
- The [Pet Theory license](licenses/pet-theory.txt) covers the embedded reader software and original Pet Theory artwork. The readers contain their font licenses.
- The field notebooks retain their historical provenance and reuse notices. This public edition shares the selected research record for inspection. No blanket license for the collection or third-party papers is implied. Source citations travel with the pack. Private PDF collections, credentials and agent sessions do not.
