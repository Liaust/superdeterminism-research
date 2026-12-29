"""Validated one-dimensional marginal cover; no file or candidate loading."""
from fractions import Fraction as Q
from math import factorial
from flint import arb, ctx


def ball(q):
    q = Q(q)
    return arb(q.numerator) / q.denominator


def interval(lo, hi):
    lo, hi = Q(lo), Q(hi)
    assert lo <= hi
    return ball((lo + hi) / 2) + arb(0, 1) * ball((hi - lo) / 2)


def pad(value, error):
    assert error >= 0
    return value + arb(0, 1) * error


def magnitude(value):
    assert value.is_finite()
    return abs(value).upper()


def maximum(values):
    return max(values, default=arb(0))


def outward(value, scale=10**15):
    value = value.upper()
    q = Q(int((value * scale).ceil().unique_fmpz()), scale)
    assert ball(q) >= value
    return str(q)


class SectorKernel:
    """Dimensionless kbar, with final affine-zero cell expanded analytically."""
    def __init__(self, nodes):
        self.nodes = tuple(map(Q, nodes))
        self.n = len(self.nodes) - 1
        assert self.n >= 4
        assert self.nodes[0] == 1 and self.nodes[-1] == -1
        assert all(self.nodes[i] > self.nodes[i+1] for i in range(self.n))
        self.slopes = [self.n * (self.nodes[i+1] - self.nodes[i])
                       for i in range(self.n)]
        self.d0 = self.n * (1 + self.nodes[-2])
        assert self.d0 > 0
        self.pi = arb.pi()
        self.coefficients = [((-1)**(m+1)) * self.pi**(2*m)
                             / (factorial(2*m) * ball(self.d0))
                             for m in range(1, 7)]
        self.remainder_coefficient = self.pi**14 / (factorial(14) * ball(self.d0))
        assert self.pi / self.n < 1

    def last_value(self, x):
        w = 1 - x
        value = sum((c * w**(2*m-1)
                     for m, c in enumerate(self.coefficients, 1)), arb(0))
        error = self.remainder_coefficient * magnitude(w)**13
        return pad(value, error)

    def value(self, x, cell):
        if cell == self.n - 1:
            return self.last_value(x)
        d = 1 + ball(self.nodes[cell]) + ball(self.slopes[cell]) * (x - ball(Q(cell, self.n)))
        assert d > 0
        return (1 + (self.pi * x).cos()) / d

    def fourth_bound(self, x, cell):
        assert cell < self.n - 1
        b = ball(self.slopes[cell])
        d = 1 + ball(self.nodes[cell]) + b * (x - ball(Q(cell, self.n)))
        assert d > 0
        angle = self.pi * x
        n0 = 1 + angle.cos()
        n1 = -self.pi * angle.sin()
        n2 = -self.pi**2 * angle.cos()
        n3 = self.pi**3 * angle.sin()
        n4 = self.pi**4 * angle.cos()
        return magnitude(n4/d - 4*b*n3/d**2 + 12*b*b*n2/d**3
                         - 24*b**3*n1/d**4 + 24*b**4*n0/d**5)

    def integrate(self, lo, hi, cell):
        """Outward integral of kbar-1 on one panel contained in scalar cell."""
        lo, hi = Q(lo), Q(hi)
        assert Q(cell, self.n) <= lo <= hi <= Q(cell+1, self.n)
        width = ball(hi-lo)
        if cell == self.n - 1:
            wl, wh = ball(1-hi), ball(1-lo)
            integral = sum((c * (wh**(2*m)-wl**(2*m)) / (2*m)
                            for m, c in enumerate(self.coefficients, 1)), arb(0))
            error = width * self.remainder_coefficient * wh**13
            return pad(integral - width, error)
        midpoint = ball((lo+hi)/2)
        simpson = width * (self.value(ball(lo), cell)
                           + 4*self.value(midpoint, cell)
                           + self.value(ball(hi), cell)) / 6
        error = width**5 * self.fourth_bound(interval(lo, hi), cell) / 2880
        return pad(simpson-width, error)

    def range_g(self, lo, hi, cell):
        return self.value(interval(lo, hi), cell) - 1


def scalar_cache(kernel, marginal_mesh, primitive_mesh):
    n, N, T = kernel.n, marginal_mesh, primitive_mesh
    assert N % n == 0 and T % N == 0
    primitives = [arb(0)]
    for r in range(T):
        primitives.append(primitives[-1] + kernel.integrate(Q(r,T), Q(r+1,T), r*n//T))
    ranges = [kernel.range_g(Q(r,N), Q(r+1,N), r*n//N) for r in range(N)]
    for v in primitives + ranges:
        assert v.is_finite()
    return primitives, ranges


def marginal_cover(heights, primitives, ranges, N, T):
    """Every source column and both endpoint traces; normalized derivatives."""
    n = len(heights)
    assert n and all(len(row) == n for row in heights)
    assert N % n == 0 and T % N == 0
    heights = [[Q(v) for v in row] for row in heights]
    assert all(v >= 0 for row in heights for v in row)
    assert all(sum(heights[i][j] for i in range(n)) == n for j in range(n))
    stride = N//n
    ratio = T//N
    f = [[ball(heights[i][j]) for i in range(n)] for j in range(n)]
    c = [[ball(heights[0][j])]
         + [ball(heights[i][j]-heights[i-1][j]) for i in range(1,n)]
         + [-ball(heights[-1][j])] for j in range(n)]

    def p(index):
        return primitives[index*ratio] if index >= 0 else -primitives[-index*ratio]

    def a_node(j, r):
        return sum((f[j][i] * (p((i+1)*stride-r)-p(i*stride-r))
                    for i in range(n)), arb(0))

    def derivative(j, r):
        ans = arb(0)
        for i in range(n+1):
            lo, hi = i*stride-r-1, i*stride-r
            assert lo >= 0 or hi <= 0
            index = lo if lo >= 0 else -hi
            ans += c[j][i] * ranges[index]
        return ans

    columns = []
    for j in range(n):
        columns.append([a_node(j, r) for r in range(j*stride, (j+1)*stride+1)])
    cell_bounds, primitive_prefix = [], [arb(0)]
    endpoint_max = maximum(magnitude(v) for row in columns for v in row)
    bulk_tv = arb(0)
    mean_a = arb(0)
    mean_A = arb(0)
    pi = arb.pi()
    for j in range(n):
        for local in range(stride):
            r = j*stride+local
            left, right = columns[j][local:local+2]
            d = derivative(j,r)
            B = magnitude(d)
            m = (maximum([magnitude(left),magnitude(right)])+B/(2*N)).upper()
            # Signed integral in normalized y, with the Lipschitz Peano error.
            integral = pad((left+right)/(2*N), B/(4*N*N))
            nxt = primitive_prefix[-1]+integral
            A_bound = (pi*(maximum([magnitude(primitive_prefix[-1]),magnitude(nxt)])
                           +m/(2*N))).upper()
            primitive_prefix.append(nxt)
            bulk_tv += B/N
            mean_a += m/N
            mean_A += A_bound/N
            cell_bounds.append({'j':j,'r':r,'M':m,'B':B,'A':A_bound,'derivative':d})
    jump_balls = [columns[j][0]-columns[(j-1)%n][-1] for j in range(n)]
    jump_tv = sum((magnitude(v) for v in jump_balls),arb(0))
    tv = bulk_tv+jump_tv
    M = maximum(v['M'] for v in cell_bounds)
    correction = 4*mean_A+4*mean_a+2*tv/pi
    return {'M':M,'mean_abs_a':mean_a,'mean_abs_A':mean_A,'bulk_TV_a':bulk_tv,
            'jump_TV_a':jump_tv,'TV_a':tv,'C_cost':correction,
            'maximum_endpoint_abs_a':endpoint_max,
            'maximum_derivative_cover':maximum(v['B'] for v in cell_bounds),
            'maximum_primitive_radius':maximum((v.upper()-v.lower())/2 for v in primitives),
            'columns':columns,'cells':cell_bounds,'jump_balls':jump_balls,
            'signed_a_primitive_prefix':primitive_prefix}
