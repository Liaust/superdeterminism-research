"""Certified fixed-pair check. Integers and rationals only, including the grid."""
from fractions import Fraction as F
from functools import cache
from math import isqrt

N = 16384
M = 10**30
Q = 2*M

def atan_bounds(d):
    # Alternating series at 1/d. Twenty terms end with a negative term.
    low = sum(F((-1)**i, (2*i+1)*d**(2*i+1)) for i in range(20))
    return low, low + F(1, 41*d**41)

a, b = atan_bounds(5)
c, d = atan_bounds(239)
pi_lo, pi_hi = 16*a-4*d, 16*b-4*c
assert 3 < pi_lo < pi_hi < 4
assert N & (N-1) == 0

@cache
def cos_bounds(j):
    # Enclose M cos(j*pi/N), reflecting to [0,pi/2] before half-angle.
    j %= 2*N
    if j > N:
        return cos_bounds(2*N-j)
    if 2*j > N:
        l, h = cos_bounds(N-j)
        return -h, -l
    if j == 0:
        return M, M
    if 2*j == N:
        return 0, 0
    l, h = cos_bounds(2*j)
    return isqrt(M*(M+l)//2), isqrt(M*(M+h)//2)+1

def cos_grid(j):
    l, h = cos_bounds(j)
    assert h-l <= 10**15
    return l

def display(label, l, h, places=10):
    # Outward rounding on [0,infinity).
    assert 0 <= l <= h
    scale = 10**places
    def fmt(x):
        return f"{x//scale}.{x%scale:0{places}d}"
    print(label, fmt(l*scale//1), fmt(-((-h*scale)//1)))

# Midpoint c=(2i+1)*pi/(2N). Inputs are Q times probabilities or density.
names = ['mass','A pass','B pass','min D','max D','sign D','sign A','sign B']
sums = [0]*len(names)
for i in range(N):
    j = 2*i+1
    w = abs(cos_grid(2*j-3*N//4))  # |sin(4c-pi/4)|/2
    p, q = M+cos_grid(j), M+cos_grid(j-N//4)
    assert 0 <= p <= Q and 0 <= q <= Q and w <= M
    assert min(abs(p-M),abs(q-M)) > 10**15
    both_high, both_low = min(p,q), max(0,p+q-Q)
    lo, hi = p+q-2*both_high, p+q-2*both_low
    assert 0 <= lo <= hi <= Q
    u, v = Q*int(p>M), Q*int(q>M)
    for k, f in enumerate([Q,p,q,lo,hi,abs(u-v),u,v]):
        sums[k] += w*f

# Lipschitz constant <=3 per cell, sign changes occur at cell edges.
# Each grid input error <= 5e-16. Allow 1e-12 total arithmetic error.
err = 3*pi_hi**2/(4*N) + F(1,10**12)
bounds = {}
for key, value in zip(names,sums):
    factor = F(value,N*Q**2)
    bounds[key] = pi_lo*factor-err, pi_hi*factor+err
    display(key,*bounds[key])

# Cross-check against radicals, independently of numerical integration.
sl, sh = (F(x,M) for x in cos_bounds(3*N//8))
kl, kh = (F(x,M) for x in cos_bounds(N//8))
assert 0 < sl <= sh < kl <= kh < 1
t0, t1 = sl**2, sh**2
g0, g1 = 2*sl/3-t1, 2*sh/3-t0
display('target D',t0,t1)
display('sharp min D',2*sl/3,2*sh/3)
display('sharp max D',1-2*kh/3,1-2*kl/3)
display('TV / summed mean cost',g0,g1)
display('grid lower gap enclosure',bounds['min D'][0]-t1,bounds['min D'][1]-t0)
assert bounds['min D'][0]-t1 > F(108,1000)
for name, l, h in [('mass',1,1),('min D',2*sl/3,2*sh/3),
                   ('max D',1-2*kh/3,1-2*kl/3),('sign D',t0,t1)] + [
                   (key,F(1,2),F(1,2)) for key in ['A pass','B pass','sign A','sign B']]:
    assert bounds[name][0] <= l <= h <= bounds[name][1]

# Solve 2s^3 - 6 e s^2 + 8 e^3 - 3s^4 = 0 by bracketing.
l, h = F(0), sl/2
def residual(e,x,y):
    return 2*x**3-6*e*y**2+8*e**3-3*y**4
assert residual(l,sl,sh)>0 and residual(h,sh,sl)<0
for _ in range(36):
    e = (l+h)/2
    if residual(e,sl,sh)>0:
        l = e
    else:
        assert residual(e,sh,sl)<0
        h = e
display('uniform per-arm cost',l,h)
