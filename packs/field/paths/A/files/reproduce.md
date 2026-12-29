# Reproduce C1 and C2

Use the path A files directory. CPython 3.13.15, standard library only,
one thread, assertions enabled, no random draws, network or input files.
Sources S1–S6 give the physical conventions, S8 and comparison.md the
limits of the prior-work check. The derivation is in bounds.md.

1. Reconstruct p, q and w from S1 and the added conditional assumption in
   bounds.md motivated by S2. Verify the four cells against S3 and average
   the two endpoints. Check the original signs and the changed distribution
   in S4 by hand. For C2 integrate the clipped difference and check that
   the shifted probabilities still have fair singles.
2. Run `python3 -I check.py` from this directory. The script integrates in
   c directly, with no folding of the distribution. Compare the output
   with result-R01a6f95a1010.txt. Expect identical printed enclosures and
   exit zero. The minimum disagreement must exceed the target by >0.108
   even using the grid alone. The sharp gap lies in [0.1086756788,
   0.1086756789] and the uniform root in [0.0559308299,0.0559308301].
   Only the algebra tests attainability and the atomic control.

The grid uses N=16384 equal cells on [0,π]. For j=2i+1, 2c=jπ/N at
the midpoint. Weight w is |cos((2j−3N/4)π/N)|/2. Half-angle recursion
on a power-of-two grid terminates at known cosines. Integer square root
rounded down and incremented for the upper end encloses each step.
The code verifies width ≤10^−15 before dividing by two for the grid
inputs. The absolute value and each disagreement endpoint change by
at most the sum of input errors. The resulting integrated rounding error
is below 10^−12. Signs are separated from zero at midpoints and all
sign jumps lie on edges. π is bracketed by the alternating arctangent
series in Machin's identity.

Inside each cell w has Lipschitz constant 2 and supremum 1/2. The
disagreement functions have Lipschitz constant at most 2 because each
pass probability has constant 1. Thus the product constant is at most 3
for all integrands used. Integrating distance to the midpoint gives
3π²/(4N) as an absolute error bound on each integral. The final bisection
uses opposite outward bounds on positive and negative terms after
multiplication by 3s². All interval comparisons use rational arithmetic.
