# Local replay of E:C1 and E:C2

Read A1 for provenance and A2 for design. B's archived baseline checks are in B:A10 steps 2–4. Keep T3 on B as a historical failure. The later T3 here belongs to E only. E:A5 contains the proof. E:A6 resolves the conditional independence question raised at the end of A5 and gives the current open test.

For the new arithmetic inspect optics.py and noise.py, copy just those two ordinary files to a fresh empty directory, and use CPython 3.13.15 there. Only math, itertools, sys.argv and fractions are used from the standard library. No data files, randomness, network, installation or author scripts are needed. Leave assertions on. Each command runs separately.

    python3 -I -S optics.py frontier
    python3 -I -S optics.py odds
    python3 -I -S noise.py

Compare stdout with result-R6644d57648ff.txt, result-R9ed028b8be3d.txt and result-R00e6a681a38a.txt respectively. The same host should match bytes. Across math libraries compare to 1e-12 absolute plus rounding of printed values. Negative zero at the limiting root is rounding. Expect five vertices, a D gap 0.00269144566014, an odds interval from 2.10991166171450 inclusive to 2.23645157668346 exclusive, and a window excess 0.00322084707060 at 2.2. The independent flip control excludes 2.2 but admits sectors at 5. Check the necessity arguments by hand in A5 and A6. Finite calculations alone cannot exclude continuum alternatives. The tests are solo self-review. No original PDFs or scholarly priority check.
