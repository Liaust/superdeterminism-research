"""Finite-volume check from the optical signs and absolute sine density."""
from itertools import product
from math import asin, acos, cos, pi, prod, sqrt
from collections import defaultdict

p = (2-sqrt(2))/4
S = list(product(range(2), repeat=2))
cells = list(product((-1,1), repeat=2))
a,b = [0,pi/4],[pi/8,-pi/8]
def parity(s):
    return sum(s)%2
def signs(k,s):
    c = (k+.5)*pi/8
    return tuple(1 if cos(2*(c-z))>0 else -1 for z in (a[s[0]],b[s[1]]))
def loss(k):
    z, = [s for s in S if prod(signs(k,s)) != (-1)**prod(s)]
    return z
def optical_mass(k,j,m,s):
    # Split the sector into reflected halves. No interior sine zeros in either.
    center=(k+.5)*pi/8
    phase=2*(a[s[0]]+b[s[1]])
    shifts=[(acos(u/sqrt(2))-pi/4)/4 for u in (j/m,(j+1)/m)]
    return sum(abs(cos(4*(center+v*shifts[0])-phase)
                   -cos(4*(center+v*shifts[1])-phase))/8 for v in [-1,1])

def kernel(labels,js,m,s):
    matches=[z[0] for z in labels if parity(z)==parity(s)]
    k=len(matches)
    if len(labels)==3:
        q3=4*p**3
        q2=6*p**2-12*p**3
        y=[1-4*q3,1-4*q2/3,4*q2/3,4*q3][k]
        bias=5/12
    else:
        lo,hi=max(js)/m,(max(js)+1)/m
        # Integrate f(max) for this rectangle. For equal bins
        # use triangular rank density 2*(r-lo)/(hi-lo)^2.
        integral=asin(hi/sqrt(2))-asin(lo/sqrt(2))
        if js[0]==js[1]:
            f=2*m*m*(sqrt(2-lo*lo)-sqrt(2-hi*hi)-lo*integral)
            win=.5
        else:
            f=m*integral
            win=float(parity(labels[js.index(max(js))])==parity(s))
        y=(1+f*(1-2*win))/2 if k==1 else (1+f*(1-k))/2
        # Joint bit mass above baseline is minus 1/4 of both-match parity mass
        bias=.5-(1-f)/(8*y) if k==1 else .5
    if k==1:
        bit=bias if s[0]==matches[0] else 1-bias
    else:
        count=matches.count(s[0])
        bit=.5 if 2*count==k else float(2*count>k)
    return y*bit

def verify(n,m):
    bins=list(product(range(8),range(m)))
    one=defaultdict(float)
    outcomes=defaultdict(float)
    weight=len(bins)**(-n)
    err=0.
    for block in product(bins,repeat=n):
        labels=[loss(k) for k,j in block]
        weights=[kernel(labels,[j for k,j in block],m,s) for s in S]
        assert min(weights)>=0 and max(weights)<=1
        err=max(err,abs(sum(weights)-1))
        for s,z in zip(S,weights):
            for i,item in enumerate(block):
                one[s,i,item]+=4*weight*z
            outcomes[s,tuple(signs(k,s) for k,j in block)]+=4*weight*z
    for s in S:
        for i in range(n):
            for k,j in bins:
                err=max(err,abs(one[s,i,(k,j)]-optical_mass(k,j,m,s)))
        for row in product(cells,repeat=n):
            ideal=prod((1+prod(pair)*cos(2*(a[s[0]]-b[s[1]])))/4 for pair in row)
            err=max(err,abs(outcomes[s,row]-ideal))
    print("sources",n,"bins per sector",m,"joint outcome cells",4*4**n,"max error",format(err,'.3g'))
    assert err<1e-12

def witness(m,levels,expected):
    # levels in ascending r. Compute errors against s from the original law.
    n=3 if m>1 else 4
    costs=defaultdict(float)
    errors=0.
    for k,j in product(range(8),range(m)):
        for s in S:
            w=optical_mass(k,j,m,s)/4
            vote=(-1)**(1-parity(loss(k)))*levels[j]
            costs[vote]+=w
            if vote*(-1)**parity(s)<0:
                errors+=w*abs(vote)
    def cost(row):
        return min(sum(max(0,v) for v in row),sum(max(0,-v) for v in row))
    forced=sum(cost(row)*prod(costs[v] for v in row) for row in product(costs,repeat=n))
    gap=forced-n*errors
    print("levels",levels,"forced",format(forced,'.12f'),"allowed",format(n*errors,'.12f'),
          "gap",format(gap,'.12f'),"TV bound",format(gap/(max(levels)*(n//2)),'.12f'))
    assert abs(gap-expected)<1e-12 and gap>0

verify(2,10)
verify(3,1)
witness(1,[1],(4*(sqrt(2)-1)-1.5)/2)
witness(2,[0,1],(24*sqrt(7)-63)/32)
# Independent arithmetic by adding two separate thresholds then the extra cancellation.
def excess(q):
    return 3*(sqrt(1+2*q-q*q)-1-q+q*q-q**3/2)
witness(10,[0]*3+[1]*4+[2]*3,(excess(.7)+excess(.3)+1.5*.4**2*.3)/2)
