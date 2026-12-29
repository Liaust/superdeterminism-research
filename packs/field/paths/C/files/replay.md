# Reproduce C1–C3

Read angles.md in order using S1, S2 and S7 for the ensemble and S3
for the stronger conditioning comparison. Verify the four regions of
the indicator inequality and add the two disjoint lower bounds. To
test the equivalence in C3, condition on a,b and apply the optional
half-period permutation before the fixed offset. The calculation
uses only the specified angle law. No paper data files are inputs.

From files/ run `python3 -I check.py` with assertions enabled.
Tested with CPython 3.13.15, standard library only, one thread and no
randomness. T1 uses 48 regular and 29 offset angles, each crossed
with the same set. Expect 5929 pairs per projection, pair and new
transmission errors below 1e-12 and an original-sign error above 0.49.
The code omits subintervals shorter than 1e-14 radians and avoids the
relabeling assertion at sine ties within 1e-12. The second primitive of
the absolute sine independently integrates the four unfolded rectangles.
Expect intersection 0.057668885622 and lower bound 0.017366913898
within 1e-12, with the unrounded lower bound matching the closed form
within 1e-13. Floating tests back the exact derivation in T2. They
cannot check the continuum by themselves. See review-notes.md for scope.
