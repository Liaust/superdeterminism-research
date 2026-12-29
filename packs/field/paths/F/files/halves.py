"""Exploratory midpoint partition with a selector-specific pool control."""
from math import cos, pi, sqrt, fsum
from itertools import product

p = (2-sqrt(2))/4
t = .5-p
k = 11/5
eta = 1/(1+k)
b = eta*(1-eta)
beta = (6*p-2*eta+(1+2*k)*p-1)/((k-1/k)*b)
r = (p-beta*b)/(1-beta)
Z = ((1-beta)*r,beta*b)
W = ((1-beta)*(1-(1+2*k)*r),beta*b)
X = p/2
Y = tuple((2*p-w)/2 for w in W)
U = tuple(2*p-2*X-z for z in Z)
# Even in a single sector each signed half has half the integrated weights.
def mass(s,I,mask,j,half):
    delta = (s[0]^loss[j][0],s[1]^loss[j][1])
    d = sum(delta)
    z,w,y = Z[half],W[half],Y[half]
    if sum(mask)==1:
        return (X,k*X if mask==delta else k*y,y)[d]/2
    # The unique K record for this s,I has first Alice raw bit s[0] xor I[0].
    neighbor = z*k if half==0 or delta[s[0]^I[0]] else z/k
    if sum(mask)==2:
        return (z,neighbor,w)[d]/2
    return (U[half],2*t-k*(X+y)-neighbor,0)[d]/2

pairs = list(product(range(2),repeat=2))
def optical(s,j,i):
    c = (j+(1+2*i)/4)*pi/8
    return tuple(1 if cos(2*(c-axis))>0 else -1
                 for axis in (s[0]*pi/4,(1-2*s[1])*pi/8))
loss = []
for j in range(8):
    for i in range(2):
        L, = [s for s in pairs if (-1)**(s[0]*s[1]) !=
              optical(s,j,i)[0]*optical(s,j,i)[1]]
        if i==0:
            loss.append(L)
        assert L==loss[j]
print('Z W X Y U',Z,W,X,Y,U)
for i in range(2):
    lo = 2*t-k*(X+Y[i])-k*Z[i]
    hi = 2*t-k*(X+Y[i])-(1/k if i else k)*Z[i]
    assert lo>0 and hi<k*lo
    print('O neighbors, worst O ratio',lo,hi,hi/lo)

states = list(product(range(8),range(2)))
rows = {}
errors = []
pools = {(s,I,a):[] for s,I,a in product(pairs,pairs,states)}
for raw in product(range(2),repeat=4):
    mask = (raw[0]^raw[1],raw[2]^raw[3])
    for I in pairs:
        s = raw[I[0]],raw[2+I[1]]
        row = rows[raw,I] = {}
        for j,i in states:
            val = mass(s,I,mask,j,i)
            assert val>=0
            row[j,i] = val
            pools[s,I,(j,i)].append(val/4)
        errors.append(abs(fsum(row.values())-1))
        for A,B in product((-1,1),repeat=2):
            cell = fsum(v for a,v in row.items() if optical(s,*a)==(A,B))
            target = (1+A*B*cos(s[0]*pi/2-(1-2*s[1])*pi/4))/4
            errors.append(abs(cell-target))
    for I,J in product(pairs,repeat=2):
        if sum(x!=y for x,y in zip(I,J))==1:
            for a in states:
                errors.append(max(0,rows[raw,I][a]-k*rows[raw,J][a]))
for (s,I,(j,i)),terms in pools.items():
    assert len(terms)==4
    expected = (p if sum(s+loss[j])%2==0 else t)/4
    errors.append(abs(fsum(terms)-expected))
def gamma(split):
    parts = []
    for A,B in pairs:
        raw = A,1-A,B,1-B
        for j,L in enumerate(loss):
            for indices in ([(0,),(1,)] if split else [(0,1)]):
                weights = [fsum(rows[raw,(L[0]^A^x,L[1]^B^y)][j,i] for i in indices)
                           for x,y in pairs]
                a,b1,b2,d = weights
                parts.append(max(0,b1*b2-a*d)/(16*fsum(weights)))
    return fsum(parts)
assert len(rows)==64 and len(pools)==256 and max(errors)<1e-13
fine, merged = gamma(True),gamma(False)
assert abs(fine-.049027516205)<5e-12 and .05231672<merged<.05231674
print('midpoint: 64 rows, 256 cells, 2048 directed odds, 256 (s,I) pools',max(errors))
print('fine and projected',fine,merged)
