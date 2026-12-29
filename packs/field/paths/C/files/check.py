"""Cross-check the continuum derivation in the original optical coordinates."""
from math import sin, cos, pi, floor, fsum

def sign(z):
    return 1 if z >= 0 else -1

def read(a,b,c):
    x,y = 2*(a-c),2*(b-c)
    f = sign(sin(x))*sign(sin(y))*sign(sin(4*c-2*a-2*b))*(-1)
    cp = c + pi/4 + (pi/2 if f < 0 else 0)
    actual = f*sign(sin(x)), f*sign(sin(y))
    if min(abs(sin(x)),abs(sin(y))) > 1e-12:
        assert actual == (sign(cos(2*(a-cp))),sign(cos(2*(b-cp))))
    assert abs(abs(sin(4*cp-2*a-2*b))-abs(sin(4*c-2*a-2*b))) < 2e-14
    return actual, (sign(cos(x)), sign(cos(y)))

def integrate(values,slot):
    # Fixed pairs are uniform, so remaining conditional density is |sin|/2.
    # Split at every sign change. In each piece evaluate outputs at midpoint.
    a,b,c = values
    if slot == 2:
        slope, base, origins = 4, -2*(a+b), (a,b)
    else:
        slope, base, origins = -2, 4*c-2*values[1-slot], (c,)
    points = [0,pi]
    points.extend(v+k*pi/4 for v in origins for k in range(-5,6))
    points.extend((k*pi-base)/slope for k in range(-6,7))
    cut = sorted(p for p in points if 0 <= p <= pi)
    cells = [{(s,t):0.0 for s in (-1,1) for t in (-1,1)} for _ in range(2)]
    for l,h in zip(cut,cut[1:]):
        if h-l < 1e-14:
            continue
        mass = abs(cos(slope*l+base)-cos(slope*h+base))/(2*abs(slope))
        angles = list(values)
        angles[slot] = (l+h)/2
        for table,outcome in zip(cells,read(*angles)):
            table[outcome] += mass
    for table in cells:
        assert abs(sum(table.values())-1) < 1e-12
    return cells

def second(t):
    # Second primitive of |sin t|, values and first derivative matched at n*pi.
    n = floor(t/pi)
    r = t-n*pi
    return pi*n*n + (2*n+1)*r - sin(r)

def rect(a,b,c,d):
    return (second(b+d)-second(b+c)-second(a+d)+second(a+c))/(8*pi)

angles = [pi*k/48 for k in range(48)] + [pi*(k+.31)/29 for k in range(29)]
pair_error = pooled_error = old_error = 0.0
for a in angles:
    for b in angles:
        for table in integrate((a,b,0),2):
            for (s,t),p in table.items():
                pair_error = max(pair_error, abs(p-(1+s*t*cos(2*(a-b)))/4))
        for slot in (0,1):
            # Here b is the fixed polarization and a the local setting.
            pair = (0,a,b) if slot==0 else (a,0,b)
            for i,table in enumerate(integrate(pair,slot)):
                p = sum(val for key,val in table.items() if key[1-slot]==1)
                err = abs(p-cos(a-b)**2)
                if i==0:
                    pooled_error = max(pooled_error,err)
                else:
                    old_error = max(old_error,err)
assert pair_error < 1e-12 and pooled_error < 1e-12 and old_error > .49
print('pairs per projection',len(angles)**2)
print('max cell error both products %.3g, pooled transmission error %.3g' %
      (pair_error,pooled_error))
print('original signs max pooled transmission error %.6f' % old_error)

# Unfolded x,y in [0,2*pi]. Direct area integral over four rectangles.
t = pi/3
tail = [(t,pi-t),(pi+t,2*pi-t)]
assert abs(rect(0,2*pi,0,2*pi)-1) < 1e-13
both = fsum(rect(a,b,c,d) for a,b in tail for c,d in tail)
def flip(l,h):
    return ((h-l)-(sin(h)-sin(l)))/pi
gap = flip(t,pi/2)-flip(0,t)-both
assert abs(2*gap - (3*3**.5-2-pi)/pi) < 1e-13 and 2*gap > .017
print('tail intersection %.12f, one-way deficit %.12f, mismatch floor %.12f' %
      (both,gap,2*gap))
