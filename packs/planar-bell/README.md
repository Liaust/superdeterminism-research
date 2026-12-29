# The cost of tightening a Bell model’s dependence budget

Can tightening the dependence budget force a higher minimum sensitivity in the planar Bell model?

[Open reader](index.html) · [Manifest](research-pack.json) · [Paper](paper.pdf)

## Pick up the investigation

Read the abstract, claims and limits in research-pack.json. Follow each evidence ID
to a test, source locator or file. Check SHA256SUMS against a trusted copy.
Checksums detect file changes. They cannot establish authorship or scientific validity.
Inspect code before execution. Work in a separate, isolated copy and keep the original
pack intact. Commands below are historical evidence. Review their inputs and any
dependencies, permissions or costs first.

From a trusted Pet Theory checkout, use `python3 -m pet_theory verify PACK --trace ID`.
Replace PACK with this folder and ID with a claim or test. Check which guide applies.
Recorded runs staged only the listed input artifacts under files/. A receipt
for comparing saved outputs leaves their generation to be checked separately.

- C1 · [Reproduction guide A4](files/REPLAY.md)

- T1 • `python3 -I -B check_duals.py` (supported) · [Recorded output](files/result-R2f14bf3f779b.txt)
- T2 • `python3 -I -B check_sources.py` (supported) · [Recorded output](files/result-Rdeb6a0bcbb40.txt)
- T3 • `python3 -I -B check_bounds.py` (supported) · [Recorded output](files/result-R6ea2afa9da30.txt)
- T4 • `Read HISTORY.md alongside main.pdf, pp. 2 and 7–10.` (observed) · No execution receipt

Compare the outputs with the recorded results. Publish the exact question, baseline
manifest digest, change, result and caveats in your own folder. No service is required.

## Try to prove us wrong

- At cap 0.225, does the same affine certificate still separate the optimum from the upper at 0.32? What stronger bound would be needed?
- Can a model with sensitivity below 0.54 survive full checks of positivity, both marginals, every outcome sector and all moving jumps?
- Which dependence cap first permits an uncapped optimizer? Is the optimizing law unique?

## Reuse

Leonardo Miranda, 2026. Papers and explanatory text are CC BY 4.0. Code and mathematical inputs are MIT. See files/LICENSE-TEXT and files/LICENSE-CODE. See files/LICENSE-READER for the Apache 2.0 license of the embedded Pet Theory reader. Font licenses appear in index.html. OpenAI Codex prepared this retrospective and the new checks.
