# Reproduce D, claim C1

Use the path files directory, Python 3.13.15, standard library only, and one numerical thread. No random seed, installs or remote data. The formulas and settings are in composition.md [A2]. Run

    python3 -I compose.py

Compare to result-R838db3a4eff4.txt. Require normalization and cell errors below 1e−12 and nonnegative probabilities. There are 64 and 256 conditional output cells. The gaps should be 0.078427124746, 0.015563483298 and 0.044772103279 within 1e−12. Divide the last by two for the three-source TV bound. The two-source test integrates ten bins per sector over both reflections. Each sector has a constant sign pair for each setting. The script integrates absolute sine on each half separately. To check the diagonal bin rule use the density of the maximum of two uniforms within the bin. It is linear, and the two rank orderings have equal weights.

For the proof check the sign zeros and posterior from [S1,S5] against A2, sum over both other parities at fixed ranks for the pair, and count the matched bits and flips for the triple. Repeat the signed-uniform integral in comparison.md [A3]. For the error budget use the cost range, not twice the range, with TV defined as half L1. The finite run checks the implementations and point estimates. Continuous feasibility requires the analytic construction. The prior comparison contains an unpinned public mathematical reference requiring later library registration.
