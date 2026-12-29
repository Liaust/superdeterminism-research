# Reproduce the planar Bell checks

Read [Theorem 2.1](main.pdf#page=4) and the [history](HISTORY.md).
The [supplement](extended-results.pdf) treats the uncapped problem.
Both PDFs are unchanged copies of Leonardo Miranda’s version 1.0.0.
Their original repository links are archival. The local copies work offline.

## Check the pack

From a trusted Pet Theory checkout, replace PACK with the unpacked pack
directory. Use a new destination outside it for the fork.

```sh
python3 -m pet_theory verify PACK --trace C1
python3 -m pet_theory verify PACK --receipts
python3 -m pet_theory fork PACK bell-followup "Does the same proof work at a cap of 0.225?"
```

These commands check files and create a separate study. They do not execute
the research code. Inspect the scripts and inputs before running them.
Compare the manifest digest with a copy you trust.

## Repeat the three calculations

Use a fresh, writable copy of the fork’s files directory. These tests use
Python 3.13 and its standard library. The recorded interpreter was 3.13.15.
There is no network access or randomness in the calculations. Keep assertions
enabled. The first script runs the two bundled certificate checkers in child
processes and creates temporary files within the working directory.

```sh
cd bell-followup/files
python3 -I -B check_duals.py
python3 -I -B check_sources.py
python3 -I -B check_bounds.py
```

Compare stdout byte for byte with the three recorded outputs linked in the
pack README. Each command must exit zero. The output filenames are also in
the receipts. These checks are independent of one another.

| Test | Expected evidence | Boundary |
| --- | --- | --- |
| T1 | All 14,305 DT2 columns and 57,409 all-band columns pass. Each checker rejects a bad sign and a damaged equality multiplier. | Reuses the two original verifiers. The continuum projection uses Appendix A and supplement §§1–3. |
| T2 | Source rows, columns, diagonal sums, symmetries and 65 folded nodes agree. The unrepaired histogram misses the target at π/128. | Checks selected exact input identities. Positivity of the final densities still needs the proof and interval computations. |
| T3 | Both caps hold. The rational bounds differ by 0.012069763802078. The sufficient plateau cap is 0.4274. | Starts with the printed enclosures. No new interval cover, optimizer search or proof of attainment. |

**T1.** The inputs are [dt2-dual.json](dt2-dual.json) and
[all-band-dual.json](all-band-dual.json). The checkers reconstruct the
finite rows. Their rational objectives use 80 arctangent terms and 64 sine
terms. The wrapper prints deterministic summaries and discards temporary
timings. The DT2 checker also evaluates the historical cap 11/50. Use its
affine inequality for the paper’s cap 87/400.

**T2.** [The coefficient file](witness-second.json) carries exploratory
sample values. Only the exact coefficients enter the definition of the
small-diameter model. T2 checks the base cancellation and coefficient
positions. It reconstructs the folded histogram from
[source-kernel.json](source-kernel.json) and compares the nodes with
[folded-source-binding.json](folded-source-binding.json). Use the matrix
and the piecewise constant construction of Appendix B.3. An earlier
smoothing suggestion in the input metadata plays no part here.

At the first cell midpoint the source correlation is the average of its
first two nodes. If this were cos(π/128), six applications of x ↦ 2x²−1
would give cos(π/2) = 0. The exact rational calculation gives a nonzero
value. This tests the starting histogram before either repair.

**T3.** Match each rational constant in [check_bounds.py](check_bounds.py)
to the equations cited in its comments. The arithmetic takes the small
witness grid bounds and the repaired witness estimates as inputs. Use the
combined correction bound in equation (55). The individually rounded
components in (54) need not recover it. The earlier comparison at cap 1/3
comes from the [historical reconstruction](HISTORY.md) alone.

## Check the remaining premises

For a complete numerical replay, use the separate version 1.0.0 companion
in the research repository. Its verification directory holds the six-stage
recipe, pinned dependencies, interval checkers and negative controls.
Its formal directory holds the separate Lean audit. Neither is required
for the three checks above. Neither supplies a full Lean proof.
The paper’s Appendices A, B and C give the written correspondence,
construction and compactness arguments.

A useful fork adjusts the **tight** cap while keeping the witness at 0.32
fixed. Before drawing conclusions, check feasibility and the strict sign
of the gap. If the certificate stops separating the bounds, that alone
cannot identify a flat region. Preserve the earlier files and record the
changed cap and any new evidence under fresh IDs.

## Credits and reuse

Leonardo Miranda initiated and directed the original study. The
[preprint, p. 11](main.pdf#page=11) describes substantive AI contributions.
OpenAI Codex prepared this retrospective, wrapper, source check and
arithmetic check. The two lower verifiers, five mathematical inputs and
two PDFs retain their original bytes. See [MIT](LICENSE-CODE) for code and
mathematical inputs and [CC BY 4.0](LICENSE-TEXT) for prose and papers.
