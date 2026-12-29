"""Finite witness check using antiderivatives and direct sums over 32 states."""
from math import atan, pi, sin, cos, sqrt
from itertools import product
p=(2-sqrt(2))/4
t=.5-p
gaps=(8/3,14/3,6)
bounds=[0]+[atan(x/(1+x)) for x in gaps]+[pi/4]
low=[(cos(a)-cos(b))/2 for a,b in zip(bounds,bounds[1:])]
high=[(sin(b)-sin(a))/2 for a,b in zip(bounds,bounds[1:])]
scores=[sum(min(a,j*(b-a)) for a,b in zip(low,high)) for j in gaps]
assert max(abs(c-(1+j*sqrt(2)-sqrt(j*j+(j+1)**2))/2) for j,c in zip(gaps,scores))<1e-14

def witness(j):
    rows=[]
    for l,g in zip(low,high):
        h=g-l
        x=min(l,j*h) if j else l
        y=min(x/4,2*h/3,max(0,3*h-x/2))
        v=(x-y)/2
        M=max(0,v-h)
        rows.append([l,g,x,y,v,M,min(M,h),min(max(0,M-h),h)])
    # Fill deficits in bin order instead of proportional interpolation.
    for index,target in [(6,sum(a[4]+a[5] for a in rows)),(7,sum(a[3]/2 for a in rows))]:
        missing=target-sum(a[index] for a in rows)
        assert missing>=-1e-14
        for a in rows:
            room=a[1]-a[0]-(1.5*a[3] if index==7 else 0)-a[index]
            delta=min(room,missing)
            a[index]+=delta
            missing-=delta
        assert abs(missing)<1e-14
    tables=[]
    for l,g,x,y,v,M,B,C in rows:
        a=g+B+C-M
        tables.append([[l,a,a,l-x],[l,g-B,g+M,l+v],[l,g+M,g-B,l+v],[l,g-C,g-C,l+y]])
    return tables

def cost(tables):
    q={}
    labels=[3,1,0,2]*2
    for i,j,x,y,u,v in product(range(2),repeat=6):
        s=2*x+y
        raw=((u,x) if i else (x,u))+((v,y) if j else (y,v))
        mask=2*(x^u)+(y^v)
        law=[table[mask][L^s]/2 for table in tables for L in labels]
        assert min(law)>-1e-14 and abs(sum(law)-1)<1e-14
        assert abs(sum(z for k,z in enumerate(law) if labels[k%8]==s)-p)<1e-14
        q[(raw,i,j,s)]=law
    D=U=0
    for (R,i,j,s),law in q.items():
        group=[row for (r,ii,jj,ss),row in q.items() if r==R]
        for k,z in enumerate(law):
            pooled=(low if (labels[k%8]^s) in (0,3) else high)[k//8]/2
            check=sum(row[k] for (r,ii,jj,ss),row in q.items() if (ii,jj,ss)==(i,j,s))/4
            assert abs(check-pooled)<1e-14
            D+=abs(4*z-sum(row[k] for row in group))/512
            U+=abs(z-pooled)/128
    return D,U

# 0 is the unmodified W law, None is the fully optimized endpoint.
for j in [0,*gaps,None]:
    tables=witness(j) if j!=0 else [[[a,b,b,a] for _ in range(4)] for a,b in zip(low,high)]
    D,U=cost(tables)
    z=p if j is None else sum(min(a,j*(b-a)) for a,b in zip(low,high))
    need=z/2+sum(max(0,z-c)*w for c,w in zip(scores,(.25,.125,.125)))
    print('32 states',j,'D %.12f U %.12f'%(D,U))
    assert abs(D-1.5*(.25-p)+z/4)<1e-12 and abs(U-need)<1e-12
