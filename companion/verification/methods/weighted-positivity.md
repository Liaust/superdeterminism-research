# A one-dimensional sufficient gate for the fixed sector repair

Use exactly F0,F1,E,a,A,u,C,H from the frozen REASSESSMENT.md. In particular t,s are threshold coordinates modulo pi, the source is the prescribed eight-term symmetry average, E is its actual rational piecewise-linear correlator, and u(s)=1-cos2s. No candidate or gauge is changed here. Put

    d(s)=dist_(pi)(s,0),   r(t,s)=d(t)+d(s),
    m0=ess inf F0>0,       M=ess sup |a|.

The sufficient positivity condition derived below is

    M <= m0/(2pi+4).

Strict inequality gives a positive weighted margin. The actual M is not evaluated in this unit, so this is not a claim that the candidate is nonnegative. It can replace a two-dimensional positivity cover if a separate one-dimensional enclosure proves the condition.

## 1. A scalar slope assumption that can be checked exactly

The folded nodal spacing is Delta=pi/64. Suppose the actual nodal values satisfy

    E_k-E_(k+1) <=1/16,    k=0,...,63.

Then on every interpolation interval E'>=-4/pi. Since E(0)=1, integration gives

    1-E(w) <=4w/pi,        0<=w<=pi.

Only w<=pi/2 needs this estimate. Positivity and normalization of F0 also give -1<=E<=1; strict positive source height gives1-E(w)>0 for every0<w<=pi because the disagreement arc has positive length. The exact source check verifies the nodal condition; it does not replace the rational nodes by ideal cosine values.

Define the sector scaling as a function of that sector's angular width:

    R(w)=(1-cos w)/(1-E(w)),       0<w<=pi.

Then R(w)>=w/pi globally. For0<w<=pi/2, concavity of sine on[0,pi/4] gives1-cos w=2sin²(w/2)>=4w²/pi², while the preceding denominator bound is4w/pi. Forpi/2<=w<=pi, use1-E(w)<=2 and1-cos w>=2w/pi. The latter follows because1-cos w-2w/pi is concave on[pi/2,pi] and zero at both endpoints.

The collapsed limit at w=0 is legitimate. On the first interval1-E(w)=d0 w with d0=64(1-E_1)/pi>0, so R(w)=w/(2d0)+O(w³). Set R(0)=0 for the empty sector. At w=pi, E(pi)=-1 and R(pi)=1. The opposite collapsed endpoint is the same case by E(pi-w)=-E(w).

## 2. Sector geometry gives a global weighted source margin

Choose representatives0<=t,s<pi and theta in[0,pi]. Along a diagonal s=t+theta modulo pi:

- Agreement is0<t<pi-theta, with sector width w=pi-theta. Here s=t+theta and r<=t+(pi-s)=pi-theta=w.
- Disagreement ispi-theta<t<pi, with width w=theta. Here s=t+theta-pi and r<=(pi-t)+s=theta=w.

The first scaling ratio is(1+cos theta)/(1+E(theta))=R(pi-theta), and the second is R(theta), using the actual source's antireflection identity. Hence every open sector satisfies

    F1=F0 R(w) >= m0 w/pi >= (m0/pi)r.

Equivalently, in the chosen square w=pi-|t-s| and r<=w; this expression must be interpreted through the cut rather than as a continuous function across a response axis. Both one-sided axis traces obey the same lower bound because their sector widths are each at least r. Source grid seams cause no difficulty: every adjacent constant height is at least m0.

At theta=0 or pi the occupied sector has width pi and ratio1. The collapsed sector has no interior and its limiting corner has r=0. Thus the inequality remains valid for all conditional laws, including collapsed settings. Values assigned on the finite response/grid boundaries do not affect those laws. This argument never assumes joint continuity at the double-threshold corner.

We have proved the quantitative margin

    F1(t,s) >= kappa r(t,s),      kappa=m0/pi.

## 3. A sharper correction bound using the primitive's second zero

Because a is pi-periodic, even and mean zero, its integral over[0,pi/2] is zero. Thus A(0)=A(pi/2)=0, not just A(0)=0. Its periodic odd extension has the same two zeros per period. For x=d(s) in[0,pi/2] put

    b(x)=min(x,pi/2-x).

The M-Lipschitz primitive therefore satisfies |A(s)|<=M b(d(s)). This is stronger than |A(s)|<=M d(s). Using |u'|<=2 and u(s)=2sin²(d(s)), the fixed correction satisfies

    |C(t,s)|/M <= f(d(t))+f(d(s)),
    f(x)=2b(x)+2sin²x.

For0<=x<=pi/4, convexity of sin²x gives its chord bound sin²x<=2x/pi, so f(x)<=(2+4/pi)x. Forpi/4<=x<=pi/2, the derivative of u is at most2 and u(pi/4)=1, giving

    u(x)<=1+2(x-pi/4),
    f(x)<=1+pi/2 <=(2+4/pi)x.

Consequently the uniform weighted estimate is

    |C(t,s)| <= (2+4/pi) M r(t,s).

This improves the simpler4Mr estimate while using only the same M and the candidate's exact even/mean-zero structure. The coefficient is sharp for this class of scalar information: take a(s)=M sign(cos2s), which is even, periodic and mean zero. As t=s approaches pi/4 from below, A(t) approaches M pi/4, u'(t) approaches2 and u(t) approaches1. Therefore |C|/(Mr) tends2+4/pi. This scalar example is not asserted to be the actual marginal defect of the source candidate.

## 4. Positivity consequence and exact quantifiers

Combining the two bounds gives

    H=F1-C >= [m0/pi-(2+4/pi)M] r.

Thus M<=m0/(2pi+4) proves nonnegativity; strict inequality proves a positive linear weighted margin away from r=0. This threshold is larger than the original m0/(4pi) threshold by a factor2pi/(pi+2). No assumption about the sign of a or C is needed.

Essential bounds suffice. The primitive A is continuous and has the stated Lipschitz bound; a may have jumps. Choosing its bounded representative changes no conditional law. For every fixed setting difference, t and s each traverse the coordinate circle with nonzero speed, so the pullback of any one-dimensional exceptional null set in a remains null on that conditional diagonal. The source-cell and response-boundary exceptions are finite intersections with such a diagonal; coincident settings do not create an exceptional full diagonal. Hence this proves nonnegativity for every setting pair almost everywhere in the hidden coordinate, rather than only for almost every setting pair by a Fubini argument.

For the actual piecewise source, existing one-sided traces satisfy the same estimates. The two forced-axis traces are therefore included in this sufficient gate; they are not ignored as values on a null boundary. At the sole point where r=0, any nonnegative representative value may be used without changing the law.

## 5. What remains open

The planned exact source check verifies m0, the physical-to-folded indexing, the actual nodal drops, the positive first endpoint slope and outward rational constants from the retained pi bracket. It does not calculate a,A,F1,H or their sensitivity. In particular, a numerical sample of |a| is not a certified M. A later one-dimensional enclosure must include every source-cell seam and one-sided trace before applying this theorem.

Failure of the sufficient M threshold would be inconclusive: the actual source minimum and independent absolute-value estimates can be conservative, and F1 and C may have favorable signs/correlation. It would not prove that H is negative. Passing the gate addresses positivity only; exact law identities and, separately, actual total sensitivity remain the other candidate obligations. No optimizer, new candidate, smoothing or mixture is introduced here.

*Written by Superdeterminism Research's Codex*
