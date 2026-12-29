"""Exact scalar profile reduction and Arb cover. No source read on import."""
from fractions import Fraction as Q
from math import factorial
import hashlib,json
from flint import arb,ctx

def ball(q):
    q=Q(q);return arb(q.numerator)/q.denominator

def unit_box(index,total):
    assert total>0 and total&(total-1)==0
    power=total.bit_length()-1
    return arb((2*index+1,-power-1),(1,-power-1))

def up12(x):
    assert x.is_finite()
    n=int((x*10**12).upper().ceil().unique_fmpz())
    assert ball(Q(n,10**12))>=x.upper()
    return n

def sinc_small(v):
    # Uniform entire-function remainder; actual |v|<=pi/128, synthetic <=pi/8.
    assert abs(v)<1
    value=sum(((-1)**j)*v**(2*j)/factorial(2*j+1)for j in range(9))
    remainder=abs(v)**18/factorial(19)
    return value+arb(0,remainder.upper())

def ratio(y,k,E):
    n=len(E)-1;pi=arb.pi()
    if k==n-1:
        u=(1-y)*pi;gamma=ball(n*(1+E[-2]))/pi
        assert gamma>0
        return u*sinc_small(u/2)**2/(2*gamma)
    den=ball(1+E[k])+(n*y-k)*ball(E[k+1]-E[k])
    assert den>0,('nonpositive denominator',k,str(den))
    return (1+(pi*y).cos())/den

def exact_components(B):
    n=len(B);assert n>=4 and n&(n-1)==0
    assert all(len(row)==n and min(row)>0 for row in B)
    assert all(sum(row)==n for row in B)
    assert all(sum(B[i][j]for i in range(n))==n for j in range(n))
    assert all(sum(B[i][(i+k)%n]for i in range(n))==n for k in range(n))
    assert all(B[i][j]==B[j][i]==B[-i-1][-j-1]for i in range(n)for j in range(n))
    E=[sum((1 if i+k<n else -1)*B[i][(i+k)%n]for i in range(n))/n for k in range(n+1)]
    assert E[0]==1 and E[-1]==-1 and all(E[n-k]==-E[k]for k in range(n+1))
    assert all(E[k]>E[k+1]for k in range(n))
    assert n*(1-E[1])==2*B[-1][0]
    components=[]
    for k in range(n):
        U=sum((abs(B[i][i+k]-B[i-1][i+k])for i in range(1,n-k)),Q(0))
        V=sum((abs(B[i][i+k-n]-B[i-1][i+k-n])for i in range(n-k,n)),Q(0))
        components.append((U,V,B[0][k],B[-1][k]))
    return E,components

def profile_box(y,k,E,components):
    n=len(E)-1;pi=arb.pi();W=ratio(y,k,E);Z=ratio(1-y,n-1-k,E)
    slope=ball(n*(E[k+1]-E[k]))/pi;sine=(pi*y).sin()
    bulk=(abs(sine+slope*W)+abs(sine+slope*Z))/2
    U,V,p,q=map(ball,components[k])
    jump=(U*W+V*Z+abs(p*W-q*Z))/pi
    return bulk+jump,bulk,jump

def reconstruct_actual(source_bytes,metadata):
    raw=json.loads(source_bytes);N=raw['N'];den=raw['denominator'];p=raw['numerators']
    assert N==128 and den==16384000000000000
    assert hashlib.sha256(source_bytes).hexdigest()==metadata['source_sha256']
    assert all(sum(row)==den for row in p)
    assert all(sum(p[i][j]for i in range(N))==den for j in range(N))
    assert all(sum(p[i][(i+k)%N]for i in range(N))==den for k in range(N))
    averaged=[[sum(p[(i+a*64)%N][(j+b*64)%N]+p[(-i-1+a*64)%N][(-j-1+b*64)%N]
                  for a in (0,1)for b in (0,1))for j in range(N)]for i in range(N)]
    d=8*den;nums=[[N*averaged[i+32][j+32]for j in range(64)]for i in range(64)]
    assert d==metadata['folded_height_denominator']
    assert hashlib.sha256(json.dumps(nums,separators=(',',':')).encode()).hexdigest()==metadata['folded_height_numerators_sha256']
    B=[[Q(x,d)for x in row]for row in nums];E,components=exact_components(B)
    assert E==[Q(x,metadata['correlator_denominator'])for x in metadata['correlator_numerators']]
    assert min(map(min,B))==Q(metadata['minimum_folded_height_rational'])
    return B,E,components

def cover(E,components,subdivisions):
    n=len(E)-1;total=n*subdivisions;bounds=[];cellmax=[]
    assert total&(total-1)==0
    for k in range(n):
        one=[]
        for j in range(subdivisions):
            index=k*subdivisions+j
            value,_,_=profile_box(unit_box(index,total),k,E,components)
            one.append(up12(value))
        bounds.extend(one);cellmax.append(max(one))
    return {'denominator':10**12,'upper_numerator':max(bounds),'per_box_upper_numerators':bounds,
            'per_source_cell_upper_numerators':cellmax,'covered_closed_boxes':total,
            'subdivisions_per_source_cell':subdivisions,'arb_precision_bits':ctx.prec}
