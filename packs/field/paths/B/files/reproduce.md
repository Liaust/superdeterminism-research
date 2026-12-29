# Reproduce B, unit 3

For C1 and C2 read derivation.md and checks.md. Within the files directory run the following in a foreground shell with Python 3.13.15 (tested), standard library only. There are no seeds, downloads, external inputs or adjustable tolerances.

    OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1 python3 -I records.py

Assertions must be enabled. The script derives the sign table at sector midpoints and integrates W on grid subintervals by absolute cosine differences. It checks all inverses for one row, all two-row blank transports, all 64 records, and exact integer coefficients of 1 and √2 in units of 1/768. Decimals are for display only. For each of the six laws compare the printed values with the receipt. In order, the same-setting TV maxima must be 0, p, 2p, 0, 0, 0 with p=(2−√2)/4. The last two D values must be (√2−1)/16 and (7√2−8)/16. Product CHSH is 2. All other unreset scores are 2√2. Check the reset score for the first three laws against 2+(√2−1)/2.

For T2 invert the check by grouping angles according to which one of four settings loses. Integrate the centered minimum and maximum on each such set. Verify parity cancellation and the three variation rows in derivation.md, then average the loss or parity event under a selector reset. This step establishes the lower bounds and continuum lift by hand. The finite code checks attaining examples and does not prove optimality. Check the prior equivalence against S12 Table I using p and the shared sign randomization.
