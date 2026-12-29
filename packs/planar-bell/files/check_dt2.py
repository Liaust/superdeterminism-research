"""Second route: literal integer rows and rational objective; no Arb/repair imports."""
from pathlib import Path
from fractions import Fraction as F
import hashlib,json,time


def verify(path, output):
    start=time.monotonic();d=json.loads(path.read_text());n=d['n'];den=d['denominator']
    y,z,w=d['y'],d['z'],d['w'];cuts=d['cuts'];size=n*n;vi=3*size
    assert type(n) is int and n == 64
    assert type(den) is int and den > 0
    assert len(y) == 2208 and len(z) == 20481 and len(w) == len(cuts)
    assert len(cuts) == 271
    for cut in cuts:
        assert set(cut) == {'k', 'l', 'm', 'subset'}
        assert all(type(cut[k]) is int and 0 <= cut[k] < n for k in ('k','l','m'))
        assert all(type(i) is int and 0 <= i < n for i in cut['subset'])
        assert len(set(cut['subset'])) == len(cut['subset'])
    pairs=[(i,j) for i in range(n) for j in range(i)]
    assert all(type(a) is int for a in y+z+w) and max(z+w)<=0 and den>0
    cols=[0]*(vi+1+len(pairs))
    idx=lambda i,j:(i%n)*n+j%n
    def sig(i):return 1 if i%(2*n)<n//2 or i%(2*n)>=3*n//2 else -1
    def add(mult,terms):
        for j,a in terms:cols[j]+=mult*a
    # Normalization and target strip rows, independently reconstructed.
    for k in range(n):
        for i in range(n):
            a,b=idx(i,i+k),idx(i+k+1,i)
            add(y[2*k],[(a,1),(b,1)])
            add(y[2*k+1],[(a,sig(i)*sig(i+k)),(b,sig(i)*sig(i+k+1))])
    for i in range(n):
        for j in range(n):add(y[2*n+i],[(idx(i,j),1),(idx(j,i),1)])
    cursor=3*n
    for i in range(n):
        for j in range(n):
            a,b=idx(i,j),idx(n-1-j,n-1-i)
            if a<b:add(y[cursor],[(a,1),(b,-1)]);cursor+=1
    assert cursor==len(y)
    cursor=0
    for i in range(n):
        for j in range(n):
            a=idx(i,j)
            for auxiliary,b in ((size+a,idx(i+1,j)),(2*size+a,idx(i,j+1))):
                for sign in (-1,1):
                    add(z[cursor],[(b,sign),(a,-sign),(auxiliary,-1)]);cursor+=1
    for k in range(n):
        terms=[(vi,-1)]
        for i in range(n):terms.extend([(size+idx(i,i+k),1),(2*size+idx(i+k+1,i),1)])
        add(z[cursor],terms);cursor+=1
    for order,(i,j) in enumerate(pairs):
        for sign in (-1,1):
            add(z[cursor],[(idx(i,j),sign),(idx(j,i),-sign),(vi+1+order,-1)]);cursor+=1
    add(z[cursor],[(vi,-293*n)]+[(vi+1+k,1000) for k in range(len(pairs))]);cursor+=1
    assert cursor==len(z) and len(cuts)==len(w)
    for cut,mult in zip(cuts,w):
        k,l,m=cut['k'],cut['l'],cut['m']
        for i in cut['subset']:
            j=i+m
            add(mult,[(idx(i,i+k),1),(idx(i+k+1,i),1),
                      (idx(j,j+l),-1),(idx(j+l+1,j),-1)])
    assert max(cols[:vi]+cols[vi+1:])<=0 and cols[vi]<=den

    def atan_bounds(q,count=80):
        value=sum((F((-1)**k,(2*k+1)*q**(2*k+1)) for k in range(count)),F(0))
        remainder=F(1,(2*count+1)*q**(2*count+1))
        return value,value+remainder
    # Verify the rational tangent identity and its positive small-angle branch.
    tan2=lambda x:2*x/(1-x*x)
    t4=tan2(tan2(F(1,5)));assert (t4-F(1,239))/(1+t4*F(1,239))==1
    al,ah=atan_bounds(5);bl,bh=atan_bounds(239)
    assert 0<4*al-bh<4*ah-bl<F(1)
    plo,phi=16*al-4*bh,16*ah-4*bl
    scale=10**40
    floor=lambda x:x.numerator//x.denominator
    ceil=lambda x:-((-x.numerator)//x.denominator)
    pil,pih=floor(plo*scale),ceil(phi*scale)
    assert 3*scale<pil<pih<22*scale//7
    def sine(k):
        xl=k*pil//n;xh=(k*pih+n-1)//n
        x2l=xl*xl//scale;x2h=(xh*xh+scale-1)//scale
        tl,th=xl,xh;lo=hi=0
        for j in range(64):
            if j%2:lo-=th;hi-=tl
            else:lo+=tl;hi+=th
            divisor=scale*(2*j+2)*(2*j+3)
            tl=tl*x2l//divisor;th=(th*x2h+divisor-1)//divisor
        return lo-th,hi+th
    sins=[sine(k) for k in range(n+1)];sl=sh=0
    for k in range(n):
        lo=sins[k+1][0]-sins[k][1];hi=sins[k+1][1]-sins[k][0];co=y[2*k+1]
        sl+=co*(lo if co>=0 else hi);sh+=co*(hi if co>=0 else lo)
    def mul(a,b):
        vals=[a[0]*b[0],a[0]*b[1],a[1]*b[0],a[1]*b[1]]
        return min(vals),max(vals)
    invpi=(F(scale,pih),F(scale,pil));trig=mul((F(sl,scale),F(sh,scale)),invpi)
    constant=F(sum(y[2*k] for k in range(n))+sum(y[2*n:3*n]))
    def objective(cap):
        inner=(constant+cap*sum(w)+n*trig[0],constant+cap*sum(w)+n*trig[1])
        lo,hi=mul(inner,invpi);return n*lo/den,n*hi/den
    lower,upper=objective(F(11,50));intercept=objective(F(0))
    penalty=(F(-n*sum(w),den)*invpi[0],F(-n*sum(w),den)*invpi[1])
    assert intercept[0] >= F(227079,250000)
    assert 0 < penalty[0] <= penalty[1] <= F(809343,500000)
    assert F(227079,250000)-F(809343,500000)*F(87,400)==F(111250359,200000000)
    strict=floor(lower*10000);assert lower>F(strict,10000)
    out={'status':'PASS','columns_checked':len(cols),
         'max_nonobjective_column':max(cols[:vi]+cols[vi+1:]),'v_minus_denominator':cols[vi]-den,
         'rational_L_at_source_cap_lower':str(lower),'rational_L_at_source_cap_upper':str(upper),
         'display_L_at_source_cap_lower':float(lower),'strict_rational_lower':str(F(strict,10000)),
         'rational_affine_intercept_lower':str(intercept[0]),'rational_affine_intercept_upper':str(intercept[1]),
         'rational_D_penalty_lower':str(penalty[0]),'rational_D_penalty_upper':str(penalty[1]),
         'display_affine_intercept':float(intercept[0]),'display_D_penalty_upper':float(penalty[1]),
         'pi_integer_bracket':[str(pil),str(pih)],'scale':str(scale),'Machin_terms':80,'sine_terms':64,
         'certificate_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),
         'checker_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
         'seconds':time.monotonic()-start,
         'qualification':'Separate same-worker literal-row and rational arithmetic route; independent scientific review remains distinct.'}
    with output.open('x') as stream:json.dump(out,stream,indent=2);stream.write('\n')
    return out

if __name__ == "__main__":
    import argparse
    p=argparse.ArgumentParser();p.add_argument("--certificate",required=True);p.add_argument("--out",required=True);a=p.parse_args()
    print(json.dumps(verify(Path(a.certificate),Path(a.out)),sort_keys=True))
