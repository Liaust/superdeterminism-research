"""Separate sparse-row plus rational objective route. No repair/Arb/solver import."""
from pathlib import Path
from fractions import Fraction as F
import argparse
import json


def sparse_rows(n):
    size=n*n;vi=3*size;pairs=[(i,j)for i in range(n)for j in range(i)]
    p_start=vi+1+len(pairs);nv=p_start+n;pair_columns={p:vi+1+k for k,p in enumerate(pairs)}
    idx=lambda i,j:(i%n)*n+j%n
    sign=lambda i:1 if i%(2*n)<n//2 or i%(2*n)>=3*n//2 else -1
    def add(row,key,value):row[key]=row.get(key,0)+value
    equal=[];upper=[]
    for k in range(n):
        normal={};target={}
        for i in range(n):
            a=idx(i,i+k);b=idx(i+k+1,i)
            add(normal,a,1);add(normal,b,1)
            add(target,a,sign(i)*sign(i+k));add(target,b,sign(i)*sign(i+k+1))
        equal.extend([normal,target])
    for i in range(n):
        row={}
        for j in range(n):add(row,idx(i,j),1);add(row,idx(j,i),1)
        equal.append(row)
    for i in range(n):
        for j in range(n):
            a=idx(i,j);b=idx(n-1-j,n-1-i)
            if a<b:equal.append({a:1,b:-1})
    for i in range(n):
        for j in range(n):
            a=idx(i,j)
            for offset,b in [(size,idx(i+1,j)),(2*size,idx(i,j+1))]:
                for s in (-1,1):upper.append({b:s,a:-s,offset+a:-1})
    for k in range(n):
        row={vi:-1}
        for i in range(n):add(row,size+idx(i,i+k),1);add(row,2*size+idx(i+k+1,i),1)
        upper.append(row)
    for i,j in pairs:
        for s in (-1,1):upper.append({idx(i,j):s,idx(j,i):-s,pair_columns[(i,j)]:-1})
    upper.append({vi:-293*n,**{col:1000 for col in pair_columns.values()}})
    assert len(upper)==4*size+n+n*(n-1)+1
    for k in range(n):
        row={vi:-586,p_start+k:1000,p_start+(k+1)%n:-1000}
        # Ordered cells directly, unlike the repair's inverse pair-offset formula.
        for i in range(n):
            j=(i+k)%n
            if i!=j:add(row,pair_columns[(max(i,j),min(i,j))],1000)
        upper.append(row)
    for k in range(n):upper.append({vi:-586,p_start+k:1000})
    return equal,upper


def rational_objective(n,y,den):
    def atan_bounds(q,count=80):
        value=sum((F((-1)**k,(2*k+1)*q**(2*k+1))for k in range(count)),F(0))
        remainder=F(1,(2*count+1)*q**(2*count+1))
        return (value,value+remainder)if count%2==0 else(value-remainder,value)
    lo5,hi5=atan_bounds(5);lo239,hi239=atan_bounds(239)
    pi_lo=16*lo5-4*hi239;pi_hi=16*hi5-4*lo239
    scale=10**50
    floor=lambda x:x.numerator//x.denominator
    ceil=lambda x:-((-x.numerator)//x.denominator)
    pil=floor(pi_lo*scale);pih=ceil(pi_hi*scale)
    assert 3*scale<pil<pih<22*scale//7
    def sine_interval(k):
        xl=k*pil//n;xh=(k*pih+n-1)//n
        x2l=xl*xl//scale;x2h=(xh*xh+scale-1)//scale
        term_lo=xl;term_hi=xh;lo=hi=0
        for j in range(64):
            if j%2==0:lo+=term_lo;hi+=term_hi
            else:lo-=term_hi;hi-=term_lo
            divisor=scale*(2*j+2)*(2*j+3)
            term_lo=term_lo*x2l//divisor
            term_hi=(term_hi*x2h+divisor-1)//divisor
        # The remaining sine tail is bounded by the next positive magnitude;
        # all remaining term ratios are below1 for0<=x<=pi.
        return lo-term_hi,hi+term_hi
    sine=[sine_interval(k)for k in range(n+1)]
    constant=sum(y[2*k]for k in range(n))+sum(y[2*n:3*n]);bl=bh=0
    for k in range(n):
        lo=sine[k+1][0]-sine[k][1];hi=sine[k+1][1]-sine[k][0];c=y[2*k+1]
        bl+=c*(lo if c>=0 else hi);bh+=c*(hi if c>=0 else lo)
    def multiply(a,b):
        products=[a[0]*b[0],a[0]*b[1],a[1]*b[0],a[1]*b[1]]
        return min(products),max(products)
    invpi=(F(scale,pih),F(scale,pil))
    target=multiply((F(bl,scale),F(bh,scale)),invpi)
    inner=(F(constant)+n*target[0],F(constant)+n*target[1])
    outer=multiply(inner,invpi)
    lo=n*outer[0]/den;hi=n*outer[1]/den
    eps=F(2*n*sum(abs(y[2*k+1])for k in range(n)),den)*invpi[1]
    reflected=[y[2*n+i]+y[3*n-1-i]for i in range(n)]
    eta=F(n*n*(max(reflected)-min(reflected)),2*den)*invpi[1]
    return lo,hi,eps,eta,{'pi_integer_bracket':[str(pil),str(pih)],'scale':str(scale),
                         'machin_terms':80,'sine_terms':64}


if __name__ == '__main__':
    import hashlib,time
    p=argparse.ArgumentParser();p.add_argument('--certificate',required=True);p.add_argument('--out',required=True);args=p.parse_args()
    start=time.monotonic();path=Path(args.certificate);d=json.loads(path.read_text())
    assert d['schema']=='path-a-triangle-all-band-dual-v1' and d['n']==128
    n=d['n'];den=d['denominator'];y=d['y'];z=d['z']
    assert type(den) is int and den>0 and len(y)==8512 and len(z)==82177
    assert all(type(a) is int for a in y+z) and max(z)<=0
    equal,upper=sparse_rows(n)
    assert len(equal)==len(y) and len(upper)==len(z)
    cols=[0]*57409
    for rows,multipliers in ((equal,y),(upper,z)):
        for row,mult in zip(rows,multipliers):
            for col,value in row.items():cols[col]+=mult*value
    vi=3*n*n
    assert max(cols[:vi]+cols[vi+1:])<=0 and cols[vi]<=den
    lo,hi,eps,eta,arithmetic=rational_objective(n,y,den)
    assert lo>F(20629979199,40000000000)
    out={'status':'PASS','columns_checked':len(cols),'rational_L_lower':str(lo),'rational_L_upper':str(hi),
         'strict_rational_lower':'20629979199/40000000000','max_nonobjective_column':max(cols[:vi]+cols[vi+1:]),
         'objective_minus_denominator':cols[vi]-den,'certificate_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),
         'arithmetic':arithmetic,'seconds':time.monotonic()-start,
         'scope':'Every full integer column and rational objective; analytic continuum correspondence is a written premise.'}
    with Path(args.out).open('x') as f:json.dump(out,f,indent=2)
    print(json.dumps({k:v for k,v in out.items() if not k.startswith('rational_L')}))
