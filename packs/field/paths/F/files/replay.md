# Checking F, unit 7

Final local guide for C1 and C2. Read derivation.md (A3) with the source locators at its end. These are exploratory checks by one investigator. No imported programs or data files are needed. In lab/paths/F/files with CPython 3.13.15, standard library only, no seeds or optimization, run in order

    python3 -I -S verify.py
    python3 -I -S halves.py

T1 uses exact rational pairs a+b√2, comparing signs by squaring only after checking signs. It tests sector incidence, constants, bracketing of g₁, the two affine endpoint tables and the posterior costs. The two endpoints are bounds for a single proposed band. The last check separately integrates on the original angular intervals in floating point. Expect the sector bound in (.050869728639550,.050869728639551), the optimum for the band in (.04902751620,.04902751621), merged cost about .052316729, E cut excess in (.00317504,.00317505), 64 extra pool failures per endpoint and direct angular error below 1e-13. Compare result-R857157d22dcf.txt. An early unregistered scalar pilot lacked a reverse integer comparison and stopped before the first bound. The recorded code includes that operation.

T2 changes the angular split and O,J allocation, enumerates raw bits and scores determinants. Expect normalized rows, all cells, odds and even selector-specific pools with maximum error below 1e-13, fine cost .049027516205 within 5e-12 and merged cost in (.05231672,.05231674). Compare result-R669040ae99af.txt. Printed floats may differ in their last digits.

T3 is the analytic argument. Check the pairing within each K raw record, the three mixed derivative signs, and the corner inequalities in (1). For each witness sum the rows at the pooling level actually claimed and form posteriors both before and after the merge. Numerical enumeration alone proves no universal bound. The investigator knew the supplied leads before either check. No challenge or independent certification is implied.
