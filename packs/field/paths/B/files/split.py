"""Direct optical checks of the proposed selector versus unused-output frontier."""
from math import atan, cos, sin, sqrt, pi, fsum
from itertools import product
from collections import defaultdict

p = (2-sqrt(2))/4
r = .25-p
t = .5-p
m = (1-p)/3
knots = (8/3, 14/3, 6)
def cap(j):
    return (1+j*sqrt(2)-sqrt(j*j+(j+1)**2))/2
def required(z):
    return z/2 + sum(max(0,z-cap(j))*v for j,v in zip(knots,(.25,.125,.125)))

# Index settings, labels and differing-wing masks as 2*x+y.
records = []
for a,b,c,d,i,j in product(range(2),repeat=6):
    raw = a,b,c,d
    s = 2*raw[i]+raw[2+j]
    records.append((raw,(i,j),s,2*(a^b)+(c^d)))
def groups(f):
    g = defaultdict(list)
    for k,row in enumerate(records):
        g[f(*row)].append(k)
    return list(g.values())
by_raw = groups(lambda R,I,s,v:R)
by_chosen = groups(lambda R,I,s,v:(s,I))
by_s = sorted(groups(lambda R,I,s,v:s),key=lambda ids:records[ids[0]][2])
def distance(q,blocks):
    total = 0.
    for block in blocks:
        avg = sum(q[i] for i in block)/len(block)
        total += sum(abs(q[i]-avg) for i in block)
    return total/128

def check(name,grid,targetD,targetU,law,tol):
    # grid yields angle, dc-weighted rows O,J,H and pooled mass by setting.
    cells = [[0.]*4 for _ in records]
    D = U = err = 0.
    for angle,rows,expected in grid:
        sign = [int(cos(2*(angle-a))>0) for a in (0,pi/4,pi/8,-pi/8)]
        out = [2*sign[x]+sign[2+y] for x,y in product(range(2),repeat=2)]
        losses = [s for s,o in enumerate(out) if ((o in (1,2)) != (s==3))]
        assert len(losses)==1
        L = losses[0]
        q = []
        for k,(_,_,s,v) in enumerate(records):
            row = rows[v.bit_count()]
            col = 0 if L==s else 3 if L==3-s else 1 if (L^s)==v else 2
            val = row[col]
            assert val>=-1e-14
            q.append(val)
            cells[k][out[s]] += val
        D += distance(q,by_raw)
        U += distance(q,by_chosen)
        for s,ids in enumerate(by_s):
            want = expected[s] if law else expected[L^s]
            err = max(err,abs(sum(q[i] for i in ids)/16-want))
    for k,(_,_,s,_) in enumerate(records):
        for o,v in enumerate(cells[k]):
            want = (p if ((o in (1,2)) != (s==3)) else 1-p)/2
            err = max(err,abs(v-want))
    err = max(err,abs(D-targetD),abs(U-targetU))
    print('%-16s D %.10f U %.10f max_error %.3g'%(name,D,U,err))
    assert err<tol

def discrete(rows,pool):
    for k in range(8):
        yield (k+.5)*pi/8,[[v/2 for v in row] for row in rows],[v/2 for v in pool]

def finite():
    for frac in (0,.5,1):
        x = p*frac
        O = (p,t+x/2,t+x/2,p-x)
        J = (p,t-x/4,t-x/4,p+x/2)
        H = (p,t,t,p)
        check('parity '+str(frac),discrete((O,J,H),H),1.5*r-x/4,x/2,False,1e-12)
        z = (m-p)*frac/2
        O = (p,m+z,m+z,m-2*z)
        J = (p,m-2*z,m+z,m+z)
        H = (p,m,m,m)
        check('Table I '+str(frac),discrete((O,J,H),H),7*r/12-z/2,1.5*z,False,1e-12)
        z = r*frac/2
        T,P = m-2*z/3,m+4*z/3
        O = (p,T,T,P)
        J = (p,T-2*z,P,P)
        check('free '+str(frac),discrete((O,J,O),O),7*r/12-2*z/3,z,False,1e-12)

def optical(j):
    # Split the absolute trigonometric profiles at each change of branch.
    # Integrals of sin and cos equal midpoint values times 2 sin(width/2).
    cuts = sorted({0.,pi/4,*(atan(a/(1+a)) for a in knots+(j,) if a is not None)})
    segments = [((a+b)/2,2*sin((b-a)/2)) for a,b in zip(cuts,cuts[1:])]
    samples = []
    for w,weight in segments:
        l,g = weight*sin(w)/2,weight*cos(w)/2
        h = g-l
        x = min(l,j*h) if j is not None else l
        y = min(x/4,max(0,3*h-x/2),2*h/3)
        v = (x-y)/2
        M = max(0,v-h)
        B = min(M,h)
        C = min(M-B,h)
        samples.append((l,g,x,y,v,M,B,C,h,h-1.5*y))
    def mix(num,den):
        a,b = fsum(num(*s) for s in samples),fsum(den(*s) for s in samples)
        assert 0<=a<=b and b>0
        return a/b
    alpha = mix(lambda l,g,x,y,v,M,B,C,h,H:v+M-B,lambda l,g,x,y,v,M,B,C,h,H:h-B)
    beta = mix(lambda l,g,x,y,v,M,B,C,h,H:y/2-C,lambda l,g,x,y,v,M,B,C,h,H:H-C)
    for k in range(8):
        for idx,(mid,weight) in enumerate(segments):
            for side in (-1,1):
                angle = (k+.5)*pi/8+side*mid/4
                l,g,x,y,v,M,B,C,h,H = samples[idx]
                B += alpha*(h-B)
                C += beta*(H-C)
                a = g+B+C-M
                rows = ((l,a,a,l-x),(l,g-B,g+M,l+v),(l,g-C,g-C,l+y))
                w = [abs(sin(4*angle-2*A-2*D))*weight/8 for A in (0,pi/4) for D in (pi/8,-pi/8)]
                yield angle,[[val/4 for val in row] for row in rows],w


finite()
for j in (0,8/3,3,14/3,5,6,9,None):
    z = p if j is None else cap(j)
    check('angle '+str(j)[:9],optical(j),1.5*r-z/4,required(z),True,1e-12)
print('coarse endpoint U %.10f continuous endpoint U %.10f'%(p/2,required(p)))
