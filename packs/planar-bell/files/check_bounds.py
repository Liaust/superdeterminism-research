"""Recombine published enclosures with exact arithmetic. No grid or interval replay."""

from fractions import Fraction as Q


if not __debug__:
    raise SystemExit("Assertions required. Run without -O or -OO.")

# Main paper, Theorem 2.1 and Proposition 3.1. D is half the L1 diameter.
tight, loose = Q(87, 400), Q(8, 25)
intercept, slope = Q(227079, 250000), Q(809343, 500000)
lower = intercept - slope * tight
assert lower == Q(111250359, 200000000) == Q("0.556251795")

# Section 3.1. A point satisfying the stated scalar sufficient conditions
# violates the continuum bound. Squaring is valid since 1+3D is positive.
trial = Q(1111, 2000)
assert (1 + 3*tight)**2 >= 2 and trial >= Q(1, 2)
assert lower - trial == Q("0.000751795")
print("Direct quartet envelopes: witness point violates the affine bound by 0.000751795")

# Appendix B.1 and Proposition B.2. The grid maxima and derivative bounds
# are certified inputs to this calculation. Include both derivative seams.
pi_hi = Q(22, 7)
Cg = Q(5033804159169249, 2048000000000000)
L_small = Cg + 800*pi_hi/(4*8192) + 400*pi_hi/(2*8192)
assert L_small == Q(37436629114184743, 14336000000000000) < Q("2.612")
A2 = Q(86249894988707, 10**12)
B2 = Q(240656276164943, 10**12)
Dg = Q(27583962918171, 128000000000000)
D_small = Dg + ((A2 + Q(1, 2))/4 + (B2 + 1)/8) * (pi_hi/512)**2
assert D_small == Q(5586445577531817581, 25690112000000000000) < tight
print(f"Tight witness: D <= {D_small} < {tight}, L <= {L_small} < 2.612")

# Appendix B.4, eqs. (51), (55) and (56). Use the combined correction
# bound in (55). Its separately rounded inputs need not recover it.
raw = Q(540687418803, 10**12)
correction = Q(1747306197461, 500000000000000)
upper = raw + correction
assert upper == Q(272091015598961, 500000000000000) == Q("0.544182031197922")

# Appendix B.5, eqs. (57) through (59). The printed upper is conservative.
D_source = Q(414610843241984, 16384000000000000) + Q(583408695949, 2000000000000)
assert D_source == Q(10144325938391, 32000000000000)
D_repaired = Q(63944565642991, 200000000000000)
assert D_source + 18*Q(1507, 10**7) < D_repaired < loose
print(f"Repaired witness: D < {D_repaired} < {loose}, L <= {upper}")

gap = lower - upper
assert gap == Q(6034881901039, 500000000000000) == Q("0.012069763802078") > 0
print("Separation: 0.556251795 - 0.544182031197922 = 0.012069763802078")

# Historical comparison using the earlier certified upper at cap 1/3.
# This checks the arithmetic only. That construction is outside the pack.
old_upper = Q(11415498282874963172457, 20552089600000000000000)
assert Q("0.0008095745") < lower - old_upper < gap
print(f"Earlier separation at 1/3: {lower - old_upper}")

# Supplement, sections 3 and 4. A global optimizer has L <= upper, so
# the affine constraint also gives a necessary diameter for any optimizer.
assert Q(515749479975570, 10**15) > Q("0.515749479975")
pi_tight = Q(1570796326794897, 500000000000000)
onset_floor = (intercept - upper) / slope
assert onset_floor == Q(182066984401039, 809343000000000) > Q("0.2249")
assert pi_tight * upper / 4 < Q("0.4274")
print(f"Plateau: {onset_floor} <= least cap <= 0.4274, exact onset unknown")
