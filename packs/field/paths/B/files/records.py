"""Exact integer counts with coefficients in Z[sqrt(2)]."""
from itertools import product
from dataclasses import dataclass
from math import sqrt

@dataclass(frozen=True)
class Q:
    a: int
    b: int
    def __add__(self,y):
        return Q(self.a+y.a,self.b+y.b)
    def __sub__(self,y):
        return Q(self.a-y.a,self.b-y.b)
    def __mul__(self,n):
        return Q(self.a*n,self.b*n)
    def __truediv__(self,n):
        assert self.a%n == self.b%n == 0
        return Q(self.a//n,self.b//n)
    def positive(self):
        a,b = self.a,self.b
        if a*b >= 0:
            return a+b>0
        return (a*a>2*b*b)==(a>0)
    def __abs__(self):
        return self if self.positive() else self*(-1)
    def __str__(self):
        return f"({self.a} + {self.b} sqrt2)/768 = {(self.a+self.b*sqrt(2))/768:.10f}"

Z,U,T = Q(0,0),Q(768,0),Q(0,768)
p,t = (U-T/2)/2,T/4
def avg(vals):
    rows = list(vals)
    return sum(rows,Z)/len(rows)
def tv(a,b):
    return sum((abs(v-w) for v,w in zip(a,b,strict=True)),Z)/2
pairs = list(product(range(2),repeat=2))
records = list(product(range(2),repeat=6))
ks = range(8)
def split(r):
    a,b,c,d,i,j = r
    return ((a,b)[i],(c,d)[j]), ((b,a)[i],(d,c)[j])
def sign(k,angle):
    return 1 if (2*k+1-2*angle)%16 in (1,3,13,15) else -1
def outputs(k,s):
    return sign(k,2*s[0]),sign(k,1-2*s[1])
def loses(k,s):
    a,b = outputs(k,s)
    return a*b*(-1)**(s[0]*s[1]) < 0
loss = {}
for k in ks:
    loss[k], = [s for s in pairs if loses(k,s)]

# Integrate |sin| between each consecutive pi/4 grid point in 4c-2a-2b.
cosine = [U,T/2,Z,T/(-2),U*(-1),T/(-2),Z,T/2]
def W(k,s):
    start = 2*k-2*s[0]-1+2*s[1]
    return sum((abs(cosine[n%8]-cosine[(n+1)%8])
                for n in (start,start+1)),Z)/8

def law(name,r,k):
    s,u = split(r)
    h = sum(x!=y for x,y in zip(s,u))
    z = loss[k]
    parity = (-1)**sum(r[:4])
    if name == 'product':
        return U/8
    if name == 'tables':
        if h == 2:
            return p/2 if z==s else (U-p)/6
        if h == 1:
            return p/2 if z in (s,u) else t/2
    if name == 'pooled+tables' and h < 2:
        if z == s:
            return p/2
        if z == (1-s[0],1-s[1]):
            return Z if h==0 else p*3/4
        if h == 0:
            return (U-p)/4
        if z == u:
            return p/2
        return (t*3-p-(U-p)/2)/2
    if name in ('edge','interior'):
        delta = (p/2)*parity*(1 if k%4 in (0,3) else -1)
        return W(k,s)+delta/(1 if name=='edge' else 2)
    assert name in ('tables','pooled+tables','base')
    return W(k,s)

def table(row,s):
    return tuple(sum((row[k] for k in ks if outputs(k,s)==ab),Z)
                 for ab in product((-1,1),repeat=2))
def audit(name):
    rows = {r:tuple(law(name,r,k) for k in ks) for r in records}
    reset = {r:tuple(avg(rows[r[:4]+ij][k] for ij in pairs) for k in ks)
             for r in records}
    d = avg(tv(rows[r],reset[r]) for r in records)
    tabs,scores,reset_scores = {},{},{}
    gaps = []
    for r,row in rows.items():
        s,u = split(r)
        assert all(w==abs(w) for w in row) and sum(row,Z)==U
        a,b,c,e,i,j = r
        assert row == rows[b,a,c,e,1-i,j] == rows[a,b,e,c,i,1-j]
        if name in ('base','interior','edge'):
            for n in range(4):
                other = r[:n]+(1-r[n],)+r[n+1:]
                for k in ks:
                    assert row[k]+rows[other][k]==W(k,s)+W(k,split(other)[0])
        tab = tabs[r] = table(row,s)
        assert tab[0]==tab[3] and tab[1]==tab[2]
        if name in ('tables','pooled+tables','base'):
            assert tab==table(tuple(W(k,s) for k in ks),s)
        for out,weights in ((scores,row),(reset_scores,reset[r])):
            signed = sum((weights[k]*(-1 if loses(k,s) else 1) for k in ks),Z)
            out[i,j,u] = out.get((i,j,u),Z)+signed
    for s in pairs:
        group = [r for r in records if split(r)[0]==s]
        assert len(group)==16
        if name not in ('tables','product'):
            for k in ks:
                assert avg(rows[r][k] for r in group)==W(k,s)
        distances = {tv(tabs[r],tabs[q]) for r,q in product(group,repeat=2)}
        gaps.append(next(iter(distances-{Z}),Z))
        assert distances=={Z,gaps[-1]}
    assert len(set(gaps))==1 and len(scores)==16
    assert set(scores.values())=={U*2 if name=='product' else T*2}
    if name in ('edge','interior','base'):
        assert gaps[0]=={'edge':p*2,'interior':p,'base':Z}[name]
        assert d==(T-U)*3/8
        assert avg(reset_scores.values())==U*2+(T-U)/2
    if name=='tables':
        assert d==(U/4-p)/4
    if name=='pooled+tables':
        assert d==U*3/8-p*7/4
    print(name,'gap',gaps[0],'D',d,'S',avg(scores.values()),
          'reset S',avg(reset_scores.values()),'positive atoms',
          sum(w.positive() for row in rows.values() for w in row))
    if name=='edge':
        for s in pairs:
            print('setting',s,'P(loss) by unused 00,01,10,11',
                  [str(sum((rows[s[0],u,s[1],v,0,0][k] for k in ks
                            if loses(k,s)),Z)) for u,v in pairs])

# Local row gates. A common phase cycles copy / erase / transport.
def gate(row,direction):
    k,r,l,b = row
    return k,r,(l+direction*k)%8,(b+direction*k)%8
def step(rows,phase):
    if phase==2:
        return rows[1:]+rows[:1],0
    return tuple(gate(w,1-2*phase) for w in rows),phase+1

if not __debug__:
    raise RuntimeError('Assertions required')
print('unique losing settings',list(loss.values()))
for k,r,l,b in product(ks,records,ks,ks):
    row = (k,r,l,b)
    assert gate(gate(row,1),-1)==row
    if l==b==0:
        _,_,left,right = gate(row,1)
        s,_ = split(r)
        assert (sign(left,2*s[0]),sign(right,1-2*s[1]))==outputs(k,s)
atoms = [(k,r,0,0) for k in ks for r in records]
for ring in product(atoms,repeat=2):
    state = ring,0
    for _ in range(3):
        state = step(*state)
    assert state==(ring[::-1],0)
print('inverse 32768, blank two-row transports 262144')
for case in ('base','interior','edge','product','tables','pooled+tables'):
    audit(case)

