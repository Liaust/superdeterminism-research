# Evidence used locally

The only research input is dossier.zip, 803010 bytes, SHA-256 c2143bac8d00696e995d2841b736e4c490a683b07d4f130097c2b4abb0eecf7c.
Pack ec52862f11034a1ea50283e5eeb153f5, manifest SHA-256 fd8965b403d0f2b5f1423f6bffe2bb8f7125c90290265c50d9cccda9175453f6.
B notebook SHA-256 e43fa93b10295753f94a8a493c6d2ce7a879ed70273df390cb77551f6b2b236d matches the fork's parent. See paths/B/research.json, C3 and T3–6. Paths below are relative to paths/B/files. Digests are SHA-256.

* A2 derivation.md, Experiment and scope, A local reversible realization, A control using independent selectors. 2aa207115646c4ac45de5289b0d45e6ca745bc5e59eaee95843d05b52792b42f
* A7 tradeoff.md, Scope and answer through Finite reversible realization. 821c0d3bb2d8aa06f1318e467656514e8a40c263c1fa00cf2bb5782093c43a72
* A9 device-review.md, Checks and adverse evidence and final section. A10 device-replay.md steps 2–4.
* B:S1 locates W9 v3 §3.6.1 (3.19,25) and B:S4 p.22 (2.4–5). B:S14 discusses W30 (11–12). Use the mathematical specification in A2 and A7. Source PDFs are absent. No claim to have checked those texts or current literature.
* B:T4 A6 split.py and B:T5 A8 refine.py were inspected end to end. Only math, itertools and collections, fixed finite loops, no file access in scripts, assertions and printing only. Fresh local copies on CPython 3.13.15 with -I -S, CPU 10 s and address space 128 MiB each, stdout byte equal to Re8bb6d3d8218 and R0ff02d251bd9 respectively. Digests appear in the baseline receipts. No failed pilot rerun. B:T6 is a paper calculation without receipt.

E uses original code and constants from the specified model. No input files are read by that code. All tests are by the same investigator. The archived work has no stated reuse license. Keep local.
