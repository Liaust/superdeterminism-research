"""Finite calculation for F. Exact Q(sqrt(2)) except the separate angular check."""
from fractions import Fraction
from math import pi, sin, cos, acos, sqrt
from collections import defaultdict

class Q:
    def __init__(self, a, b=0):
        self.a, self.b = Fraction(a), Fraction(b)
    def __add__(self, v):
        v = embed(v)
        return Q(self.a+v.a, self.b+v.b)
    __radd__ = __add__
    def __neg__(self):
        return Q(-self.a, -self.b)
    def __sub__(self, v):
        return self + (-v)
    def __rsub__(self, v):
        return v + (-self)
    def __mul__(self, v):
        v = embed(v)
        return Q(self.a*v.a+2*self.b*v.b, self.a*v.b+self.b*v.a)
    __rmul__ = __mul__
    def __truediv__(self, v):
        v = embed(v)
        n = v.a*v.a-2*v.b*v.b
        return self * Q(v.a/n, -v.b/n)
    def __rtruediv__(self, v):
        return embed(v)/self
    def __eq__(self, v):
        d = self-v
        return d.a == d.b == 0
    def __lt__(self, v):
        d = self-v
        if d.b < 0:
            return d.a < 0 or d.a*d.a < 2*d.b*d.b
        return d.a < 0 and d.a*d.a > 2*d.b*d.b
    def __gt__(self, v):
        return embed(v) < self
    def __float__(self):
        return float(self.a)+sqrt(2)*float(self.b)
def embed(v):
    return v if isinstance(v,Q) else Q(v)
def between(name, v, lo, hi):
    assert Q(lo) < v < Q(hi), (name, float(v))
    print(name, 'in', (lo, hi))

p = Q('0.5','-0.25')
k = Q('2.2')
n = k+1
e = 1/n
h = 1-e
b = e*h
D = 6*p-2*e
slack = D+(1+2*k)*p-1
B = 1/p
M = B-1-2*k
A = k*k-M
a = A/k
assert 1 < M < k*k and 0 < slack
bound = p*p*(A-(k+n*n/(B+a))*slack/p)
between('sector certificate', bound, '.050869728639550', '.050869728639551')
# Pick posterior mixture by the diagonal and loss equations.
mix = slack/(k*b-b/k)
r = (p-mix*b)/(1-mix)
slope = 2*n*n*r-1
price = (slope*b-n*n*r*r)/(k*b-b/k)
assert e < price < h and n*price < slope and slope+1 < 2*n*price
assert e*e < r < b and 0 < mix < 1
floor = slope*p-n*n*r*r-price*slack
assert floor == (1-mix)*(n*n*r*r-r)
between('fine floor', floor, '.04902751620', '.04902751621')
print('B weight, r, slope, price', *map(float, (mix,r,slope,price)))

# Bin 1 has cos(w) between v and u. Bound sin(w) by squaring endpoints.
u = Q('.94')
v = u-2*b*mix
assert Q(0,'0.5') < v < u < 1
def sin_bounds(c, lo, hi):
    l, z = Q(lo), Q(hi)
    assert 0 < l < z and l*l < 1-c*c < z*z
    return l,z
lu,hu = sin_bounds(u,'.341','.342')
lv,hv = sin_bounds(v,'.457','.459')
glo,ghi = (lv-hu)/2,(hv-lu)/2
print('cos lower edge, g_B bracket', *map(float, (v,glo,ghi)))
# Window excess, x=tan(w/2), excess = 2x(1-kx)/(1+x^2) - cap.
cap = (1-p)/4
assert 2*cap/(1-cap*cap) < 1/k
excess = (2*cap*(1-k*cap))/(1+cap*cap)-cap
between('E fixed cut excess',excess,'.00317504','.00317505')
assert v < (1-cap*cap)/(1+cap*cap) < u

# Axis offsets in pi/16. Encode the setting by x + 2y.
def axes(s):
    return 4*(s&1), 2-4*(s>>1)
def signs(s,j):
    return tuple(1 if (2*j+1-axis+4)%16 < 8 else -1 for axis in axes(s))
def loses(s,out):
    return out[0]*out[1] != (1 if s!=3 else -1)
labels = []
for j in range(8):
    bad, = [s for s in range(4) if loses(s,signs(s,j))]
    labels.append(bad)
for s in range(4):
    groups = defaultdict(list)
    for j,L in enumerate(labels):
        groups[signs(s,j)].append((L^s).bit_count())
    assert len(groups) == 4
    for cell, ds in groups.items():
        assert sorted(ds) == ([0] if loses(s,cell) else [1,1,2])
print('sector loss labels (Alice first)', ['%d%d'%(s&1,s>>1) for s in labels])

# Directly integrate the absolute sine on both halves of each actual sector.
cuts = [0,acos(float(u)),acos(float(v)),pi/4]
targets = {}
for s in range(4):
    alpha,beta = [i*pi/16 for i in axes(s)]
    for j in range(8):
        center = (2*j+1)*pi/16
        phase = 4*center-2*(alpha+beta)
        for left,right,i in zip(cuts,cuts[1:],(0,1,0)):
            for direction in (-1,1):
                c = center+direction*(left+right)/8
                assert tuple(1 if cos(2*(c-t))>0 else -1 for t in (alpha,beta)) == signs(s,j)
                value = abs(cos(phase+direction*left)-cos(phase+direction*right))/8
                key = s,j,i
                targets[key] = targets.get(key,0.) + value
gtrue = (sin(cuts[2])-sin(cuts[1]))/2
assert float(glo) < gtrue < float(ghi)
print('w band, g_B', cuts[1], cuts[2], gtrue)

# R represented by initial setting R0 and bit mask m for varying wings.
# Reconstruct non-K rows by solving the diagonal and neighbor pool balances.
def audit(g):
    low = [p-b*mix,b*mix]
    high = [Q('0.5')-p-g,g]
    diagonal = [(1-mix)*(1-(1+2*k)*r),b*mix]
    rows = {}
    for i in range(2):
        l = low[i]
        for R0 in range(4):
            Krow = [l,k*l,k*l,diagonal[i]]
            if i:
                Krow[2-(R0&1)] = l/k
            rows[R0,3,i] = Krow
        Y = (4*l-diagonal[i])/2
        for R0 in range(4):
            for m in (1,2):
                Jrow = [l,k*Y,k*Y,Y]
                Jrow[m] = k*l
                rows[R0,m,i] = Jrow
        for R0 in range(4):
            rows[R0,0,i] = [4*(high[i] if z in (1,2) else l)
                -sum(rows[0,m,i][z] for m in (1,2))
                -sum(rows[t,3,i][z] for t in range(4))/4 for z in range(4)]
    q, pool, strict = {},defaultdict(int),defaultdict(int)
    for R0 in range(4):
        for m in range(4):
            for I in range(4):
                s = R0^(m&I)
                cells = defaultdict(int)
                for j,L in enumerate(labels):
                    for i in range(2):
                        val = rows[R0,m,i][L^s]/2
                        assert not val < 0
                        q[R0,m,I,j,i] = val
                        cells[signs(s,j)] += val
                        pool[s,j,i] += val/16
                        strict[s,I,j,i] += val/4
                assert len(cells)==4 and sum(cells.values())==1
                for out in cells:
                    assert cells[out] == (p if loses(s,out) else 1-p)/2
    for (R0,m,I,j,i),val in q.items():
        for flip in (1,2):
            assert not k*q[R0,m,I^flip,j,i] < val
    assert len(q)==1024 and len(pool)==64 and len(strict)==256
    for (s,j,i),val in pool.items():
        assert val == (high if (s^labels[j]) in (1,2) else low)[i]/2
    mismatch = sum(val!=pool[s,j,i] for (s,I,j,i),val in strict.items())
    assert mismatch > 0
    # Raw conditional indicator means, including the column probability.
    def score(R0,j,bins):
        total = X = Y = XY = 0
        for I in range(4):
            delta = I^R0^labels[j]
            mass = sum(q[R0,3,I,j,i] for i in bins)
            total += mass
            X += mass*int((delta&1)==0)
            Y += mass*int((delta&2)==0)
            XY += mass*int(delta==0)
        assert 0 < total
        neg = (X/total)*(Y/total)-XY/total
        shortage = 2*n*XY/total-(X+Y)/total
        if len(bins)==1:
            assert neg == slope*XY/total-n*n*r*r-price*shortage
        return total*max(neg,Q(0))/16
    def cost(groups):
        return sum(score(R0,j,group) for R0 in range(4) for j in range(8) for group in groups)
    fine = cost([[0],[1]])
    merged = cost([[0,1]])
    assert fine==floor and bound < merged
    print('exact endpoint', float(g), '64 rows, 256 cells, 2048 directed odds, 64 pools OK')
    print('failed extra (s,I) pool entries', mismatch, 'merged gamma', float(merged))
    return pool

left = audit(glo)
right = audit(ghi)
weight = (gtrue-float(glo))/float(ghi-glo)
residual = max(abs(float(left[key])+weight*float(right[key]-left[key])-targets[key]) for key in targets)
assert len(targets)==64 and residual < 1e-13
print('direct angular integral max residual', residual)
