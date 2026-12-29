"""One fixed optical model, no external inputs. Run with argument frontier or odds."""
from math import atan, cos, sin, sqrt, pi, fsum
from itertools import product
from sys import argv

tol = 1e-12
p = (2-sqrt(2))/4
t = 0.5-p
cuts = (8/3, 14/3, 6)
angles = [atan(j/(1+j)) for j in cuts]
axes = [(i*pi/8, j*pi/8) for i in [0,2] for j in [1,-1]]
def signs(c,s):
    return tuple(1 if cos(2*(c-a))>0 else -1 for a in axes[s])

# Compute the single loss from the four physical responses.
loss = []
for k in range(8):
    bad = []
    for s in range(4):
        a,b = signs((2*k+1)*pi/16,s)
        if a*b != (-1 if s==3 else 1):
            bad.append(s)
    assert len(bad)==1
    loss.append(bad[0])
assert loss==[3,1,0,2]*2

R = list(product((0,1), repeat=4))
records = [(r,i,j) for r in R for i,j in product((0,1),repeat=2)]
def selected(r,i,j):
    return 2*r[i]+r[j+2]
def flip(rec,wing):
    r,i,j = rec
    return (r,1-i,j) if wing==0 else (r,i,1-j)
def group(rec):
    return (selected(*rec),*rec[1:])
def pattern(rec):
    return selected(*rec)^selected(rec[0],1-rec[1],1-rec[2])
def mass(L,rec,rows):
    # Rows are ordered loss, selectable neighbor for J, other neighbor, diagonal.
    m = pattern(rec)
    d = L^selected(*rec)
    return rows[m.bit_count()][0 if d==0 else 3 if d==3 else 1 if d==m else 2]

def bins(interior):
    return [((cos(a)-cos(b))/2,(sin(b)-sin(a))/2)
            for a,b in zip([0]+interior,interior+[pi/4])]

def audit(pairs,tables,odds=None):
    assert len(pairs)==len(tables)
    # Atom index is bin, sector. Each L has two opposite copies.
    laws = {r:[mass(L,r,row)/2 for row in tables for L in loss] for r in records}
    err = 0.
    D,U = [],[]
    maximum = 1
    for r,q in laws.items():
        s = selected(*r)
        err = max(err,-min(q),abs(fsum(q)-1))
        cells = {(a,b):0. for a,b in product((-1,1),repeat=2)}
        for n,val in enumerate(q):
            cells[signs((2*(n%8)+1)*pi/16,s)] += val
        for (a,b),v in cells.items():
            err = max(err,abs(v-(1+a*b*cos(2*(axes[s][0]-axes[s][1])))/4))
        for key,dst in [(lambda x:x[0],D),(group,U)]:
            block = [laws[h] for h in records if key(h)==key(r)]
            assert len(block)==4
            dst.append(fsum(abs(v-fsum(col)/4) for v,col in zip(q,zip(*block)))/2)
        if odds is not None:
            for wing in [0,1]:
                for v,w in zip(q,laws[flip(r,wing)]):
                    err = max(err,v-odds*w)
                    if w>tol:
                        maximum=max(maximum,v/w)
                    else:
                        assert v<=tol
    for s in range(4):
        block = [q for r,q in laws.items() if selected(*r)==s]
        assert len(block)==16
        for n,col in enumerate(zip(*block)):
            want = pairs[n//8][(loss[n%8]^s).bit_count()%2]/2
            err=max(err,abs(fsum(col)/16-want))
    assert err<tol,err
    return fsum(D)/64,fsum(U)/64,err,maximum

def frontier():
    # Integrate linear pieces by their positive basis coefficients, no midpoints.
    rays = [(0,1),(8,11),(14,17),(6,7),(1,1)]
    pairs = bins(angles)
    def det(v,w):
        return v[0]*w[1]-v[1]*w[0]
    pieces = []
    for v,w,z in zip(rays,rays[1:],pairs):
        pieces.append([(a*l,a*g) for (l,g),a in
                       [(v,det(z,w)/det(v,w)),(w,det(v,z)/det(v,w))]])
    assert min(min(v) for pair in pieces for v in pair)>=0
    base = 1.5*(0.25-p)
    caps = [sum(min(l,j*(g-l)) for l,g in pairs) for j in cuts]
    for j,c in zip(cuts,caps):
        assert abs(c-(1+j*sqrt(2)-sqrt(j*j+(j+1)**2))/2)<tol
    ref = [(0.155330085890,0.),(.125653502963,.059353165854),
           (.122985322237,.067357708033),(.122112971272,.070410936410),
           (.118718433538,.083989087344)]
    last = []
    for n,z in enumerate([0]+caps+[p]):
        # Endpoint profiles on rays. Allocate residual reductions preferentially
        # on rays with low l/g, by a bounded quadratic fraction of free room.
        atoms = []
        for pair in pieces:
            for l,g in pair:
                h = g-l
                x = l if n==4 else min(l,([0]+list(cuts))[n]*h)
                y = min(x/4,2*h/3,max(0,3*h-x/2))
                v = (x-y)/2
                m = max(0,v-h)
                atoms.append((l,g,h,x,y,v,m))
        def fill(lo,hi,goal):
            room = [b-a for a,b in zip(lo,hi)]
            f = (goal-fsum(lo))/fsum(room)
            assert -tol<=f<=1+tol and min(room)>-tol
            mean = fsum(d*a[0]/a[1] for d,a in zip(room,atoms))/fsum(room)
            return [b+d*(f+f*(1-f)*(mean-a[0]/a[1])) for b,d,a in zip(lo,room,atoms)]
        B = fill([min(a[6],a[2]) for a in atoms],[a[2] for a in atoms],
                 fsum(a[5]+a[6] for a in atoms))
        E = fill([min(max(0,a[6]-a[2]),a[2]) for a in atoms],
                 [a[2]-1.5*a[4] for a in atoms],fsum(a[4]/2 for a in atoms))
        rows = []
        for (l,g,h,x,y,v,m),b,e in zip(atoms,B,E):
            a = g+b+e-m
            assert min(a,l-x,g-b-l,g+m-l-v,2*(h-e)-3*y)>-tol
            assert abs(max(0,g-a)-max(0,m-2*h))<tol
            rows.append(((l,a,a,l-x),(l,g-b,g+m,l+v),(l,g-e,g-e,l+y)))
        tables = [[[sum(x) for x in zip(*r)] for r in zip(*rows[i:i+2])]
                  for i in range(0,len(rows),2)]
        D,U,err,_ = audit(pairs,tables)
        need = z/2+sum(w*max(0,z-c) for w,c in zip([.25,.125,.125],caps))
        err = max(err,abs(D-base+z/4),abs(U-need))
        assert err<tol and max(abs(D-ref[n][0]),abs(U-ref[n][1]))<1.5e-12
        print('vertex',n,'D %.14f U %.14f residual %.3g'%(D,U,err))
        last.append((D,U))
    # Interpolate between independently calculated vertices.
    (d,u),(floor,end) = last[-2:]
    assert u<p/2<end
    full = d+(floor-d)*(p/2-u)/(end-u)
    assert abs(full-.1214098792)<5.1e-11
    print('U=p/2 %.14f full D %.14f gap %.14f'%(p/2,full,full-floor))

a = (1-p)/4
ks = (1-9*p+sqrt((9*p-1)**2-8*p*(7*p-3)))/(4*p)
kf = (1-a*a)/(2*a)
def build(k,l,g,u):
    # Split the low mass l into u and v. Constant records absorb g-ku.
    m = (t-a/2)/k
    v = l-u
    f = 1-(1+2*k)*p
    A = p*v/(p-m)
    Z = p*u/m
    W = Z+(f-p)*v/(p-m)
    X,Y = (4*l-A-Z)/2,(4*l-W)/2
    b,e = k*X,k*Z
    c = 4*k*u-b-e
    return ((A,4*(g-k*u),4*(g-k*u),0),(X,b,c,Y),(Z,e,e,W))

def odds_test():
    # The flip on flexible records is a bijection reversing parity at fixed L.
    flex = [r for r in records if pattern(r)]
    perm = {r:flip(r,0 if r[0][0]!=r[0][1] else 1) for r in flex}
    assert len(flex)==48 and all(perm[h]==r and
           (selected(*r)^selected(*h)) in (1,2) for r,h in perm.items())
    print('sector lower root %.14f full lower root %.14f'%(ks,kf))
    for k in (ks,11/5,kf):
        L,G = bins([atan(1/k)])[0]
        excess = 2*(G-k*L)-a
        assert abs(excess-(sqrt(1+k*k)-k-a))<tol
        diag = 2/(1+k)+1-(7+2*k)*p
        if k==ks:
            assert abs(diag)<tol
        if k==kf:
            assert abs(excess)<tol
        else:
            assert excess>tol
        print('k %.14f diagonal excess %.14f window excess %.14f TV tolerance %.14f'
              %(k,diag,excess,excess/(1+k)))
        # Check cone generators analytically sufficient for the entire w interval.
        for v in [0,k-1]:
            O,J,K = build(k,1+v,k,1)
            assert min(O+J+K)>-tol
            x,b,c,y=J
            z,e,_,w=K
            for i,j in [(x,b),(y,c),(z,e),(w,e)]:
                assert max(i-k*j,j-k*i)<tol
            print('  v/u %.10f X %.10f Y %.10f c/Y %.10f e/W %.10f'%(v,x,y,c/y,e/w))
        for title,edges in [('8',[]),('32',angles),('16',[atan(1/kf)])]:
            pairs=bins(edges)
            if title=='16' and k!=kf:
                # The fixed limiting window suffices to exclude these cases.
                l,g=pairs[0]
                assert 2*(g-k*l)>a+tol
                print('  16 excluded by fixed window, excess %.14f'%(2*(g-k*l)-a))
                continue
            tables=[]
            for n,(l,g) in enumerate(pairs):
                u=(g-(a/2 if n==0 else 0))/k
                assert l/k-tol<=u<=l+tol
                tables.append(build(k,l,g,u))
            D,U,err,ratio=audit(pairs,tables,k)
            print('  %s states max odds %.13f residual %.3g D %.12f U %.12f'
                  %(title,ratio,err,D,U))
            if title=='8':
                assert abs(D-(3/8-7*p/4))<tol and U>=p/2-tol
                if k==11/5:
                    assert abs(U-p/2)<tol
        if k==kf:
            # Fine partition with the exact switch as an edge, no fit.
            pairs=bins(sorted([pi*i/256 for i in range(1,64)]+[atan(1/k)]))
            tables=[build(k,l,g,min(l,g/k)) for l,g in pairs]
            print('  520 states (full witness projected) D U residual odds',audit(pairs,tables,k))
        if k==11/5:
            # Strictly positive control. Move 0.01 into O diagonal, adjust J.
            O,J,K=build(k,p,t,(t-a/2)/k)
            O=(p,O[1]-.005,O[2]-.005,.01)
            J=(p,J[1],J[2]+.005,J[3]-.005)
            assert min(O+J+K)>0
            print('  positive sector control D U residual odds',audit([(p,t)],[(O,J,K)],k))

if argv[1:]==['frontier']:
    frontier()
elif argv[1:]==['odds']:
    odds_test()
else:
    raise SystemExit('choose frontier or odds')
