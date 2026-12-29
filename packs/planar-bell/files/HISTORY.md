# How the question changed

This retrospective draws on the October 2026 Path A research notes and the
[version 1.0.0 preprint](main.pdf). Dates mark the records consulted. The
first investigation preceded Pet Theory. Its internal criticism involved AI
agents and shared inputs. The Pet Theory timeline records this reconstruction
and the three new checks only.

Sections below distinguish the original paper from earlier results reported
in the notes. Those exploratory calculations and review records are outside
this pack. The [replay guide](REPLAY.md) identifies which parts a reader can
check here. None of the early numerical results is a premise of the final
theorem.

## 27 October · A broad conjecture fails

Does matching a Bell correlation require irregular probability weights?
For a scalar x between −1 and 1, use four hidden states (u,v) with u,v equal
to ±1. Output the stored signs locally. Assign each state probability

    p_x(u,v) = (1 − u v x) / 4.

Each weight is affine and nonnegative. Summing over either sign gives 1/2.
Two states have product +1 and two have product −1, so the expected product
is −x. Each of the four probabilities changes by |x−y|/4 in absolute value.
The total variation distance is therefore |x−y|/2.

That counterexample removes an unrestricted irregularity requirement.
The scalar calculation leaves open the angular problem. A hidden pair of
stored outputs and a single hidden angle with fixed threshold responses are
different representations. The [preprint, pp. 3–4](main.pdf#page=3), fixes
the latter and measures changes between physical settings in radians.

## 29 October · Two witnesses cannot establish an optimum

The book example discussed on [p. 2](main.pdf#page=2) centers the hidden law
at the midpoint of the settings. The investigation kept independence from
each setting separately and relaxed the midpoint restriction. The notes
report an exact alternative with D below 0.362 and L below 0.775, beating
the midpoint-only lower bounds of √2−1 and 1 in that comparison. The book
did not claim optimality.

Another comparison gave a different pattern. One exact construction had
D below 1/4 but L above 1.844. A second had D above 0.308 but L below 0.618.
This ranks two models in opposite orders. A third might still be best on
both measures. The question became whether a lower bound applying to
**every** model at the tighter cap could exceed the cost of **one** model
at the looser cap.

The early checks also exposed a numerical error. Passing exact ratios
through binary floating point gave intervals that missed the intended
values. Those enclosures were rejected. The final lower certificates use
integer columns and outward rational bounds for the objective. See
[Appendix A.4](main.pdf#page=18) and the [supplement, p. 4](extended-results.pdf#page=4).

## 30 October · A tighter estimate made the first comparison possible

The small-diameter construction stayed fixed. The previous diameter
estimate was below 1/4 but did not establish the tighter 87/400 cap.
A sharper estimate retained the derivative jumps and the corners created
by absolute values. It added a second-order error allowance to a complete
512-point grid. This brought the certified upper below 0.217456.
[Proposition B.2, pp. 23–25](main.pdf#page=23) gives the argument.
The [coefficient array](witness-second.json) identifies the witness.

The notes record an earlier exact witness with D below 1/3 and sensitivity
at most 11415498282874963172457 / 20552089600000000000000. Subtracting
that upper from 0.556251795 gave a guaranteed gap above 0.0008095745.
T3 checks that subtraction. The earlier witness certificate is outside
this pack.

## 30 October · Why the better upper needed two repairs

Correcting a correlation by adding a signed function can destroy
positivity. In the notes, a proposed midpoint correction gave a negative
density on a neighborhood even when the target error was arbitrarily
small. That ruled out a shortcut. It left open a construction whose
positivity could be checked separately.

The final construction starts with a histogram whose marginal identities
are exact. Its interpolated correlation misses the cosine target. T2 checks
this at one offset. Reweighting the response sectors fixes their masses
but can spoil the hidden marginals. A second correction restores those
marginals while preserving sector integrals. The proof checks positivity
and counts jumps of the moving density as well as changes inside cells.
See [Appendices B.3–B.5, pp. 25–30](main.pdf#page=25).

This witness already fits the cap 0.32. Its sensitivity upper gives a
guaranteed gap of 0.012069763802078. The change concerns the **proved
bound** and the **cap**. Neither comparison measures the true gap exactly.

A later attempt in the notes reduced a lower bound based on nearly
coincident settings. The modified law had sensitivity above 0.56578451609,
exceeding the old upper of 0.544182031197922. Both fit the cap 0.46.
Improving a single limiting profile can make the worst profile worse.
This is a reported counterexample to a design shortcut. The variant and
its proof are outside the pack.

## 31 October · Narrowing the claims

Internal checks corrected an account of the triangle marginals. They
are exact integrals over cells, so no sampled marginal quadrature error
enters that step. The final account appears on
[pp. 5 and 15](main.pdf#page=15). Another revision limited the claim of
strict decrease. Convexity, continuity and the gap give a decreasing
interval, leaving its endpoint open. See [p. 9](main.pdf#page=9).

The paper credits earlier work on dependence, transport with prescribed
marginals and Lipschitz probability kernels. Its proposed contribution is
the particular finite comparison in the stated class. A source comparison
can miss equivalent results. Priority and external peer review remain open.
