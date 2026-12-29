"""Adverse control for a specific mechanism, independent of optics.py."""
from fractions import Fraction as F
from math import sqrt
p=(2-sqrt(2))/4
assert 1414213**2 < 2*10**12 < 1414214**2
upper=F(146447,10**6)  # p < upper
for k in (F(11,5),F(9,4)):
    margin=(2+k)/(1+k)-(6+k)*upper
    assert margin>F(98,1000)
    print('k',k,'minimum excess above 4p >',margin,'=',float(margin))

def forward(q,k):
    # q indexed by two selector bits, the first is most significant.
    return [sum(x*k**(2-(i^j).bit_count()) for i,x in enumerate(q))/(k+1)**2
            for j in range(4)]

for k in (2.2,2.25,5.):
    # Verify the inverse row identity on each of the four latent point masses.
    for i in range(4):
        u=forward([int(i==j) for j in range(4)],k)
        assert abs(k*k*u[0]-k*(u[1]+u[2])+u[3]-(k-1)**2*(i==0))<1e-12
    # Conditional source law depending on selected parity only, before flips.
    eta=1/(1+k)
    rho=2*eta*(1-eta)
    low=(p-rho/2)/(1-2*rho)
    high=.5-low
    print('k',k,'pre-flip low, high for W sectors',low,high)
    if k==5:
        assert min(low,high)>0
        # Both, either or neither wing changes its selected output on a flip.
        for mask in range(4):
            parity=[(mask&i).bit_count()%2 for i in range(4)]
            for label in (0,1):
                start=[(low,high)[h^label] for h in parity] if mask==3 else None
                if mask in (1,2):
                    b=(p-eta/2)/(1-2*eta)
                    assert 0<b<.5
                    start=[(b,.5-b)[h^label] for h in parity]
                if not mask:
                    start=[(p,.5-p)[label]]*4
                target=[(p,.5-p)[h^label] for h in parity]
                assert max(abs(v-w) for v,w in zip(forward(start,k),target))<1e-12
        print('positive relaxed sector control passed for all four variation masks')
