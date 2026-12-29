# Reproduce C3

Use the path files directory, Python 3.13.15 as recorded, standard library only. No seeds, downloads or external data. Limit numerical threads to one. The source definitions are in S1, S2, S12–14 and the proof is A7.

1. For the historical pilot only, python3 -I frontier.py is expected to stop at the j=9 assertion. Compare R4218f39bae41. The fixed grid missed the stated tolerance. This pilot is unnecessary for the final computation.
2. Run python3 -I split.py. Check nine finite controls and eight continuous laws against Re8bb6d3d8218. Tolerance 1e-12. The last line should have 0.0732233047 and 0.0839890873. None denotes infinity. To check the integration, w runs from 0 to π/4. The integral of either sine or cosine over an interval is its midpoint value times twice the sine of the half width. Check the signs of both TV comparisons using the attainment section of A7.
3. Run python3 -I refine.py. Compare R0ff02d251bd9. Require the five D,U pairs in A7 within 1e-12 using the unrounded formulas. Bin checks use 1e-14. The label ordering follows A7. The two sectors per label differ by a global reversal and have equal mass.
4. For the lower bound follow A7. Verify the three supporting inequalities with no assumption that x or y is positive for arbitrary preparations. For each of the three cut values check that min(l,jh) chooses one fixed branch per bin. This establishes that aggregation leaves all three integrals unchanged. Verify the controls separately. No finite grid search establishes optimality.
