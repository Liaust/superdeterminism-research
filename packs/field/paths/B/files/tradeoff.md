# Which device correlations can a preparation avoid?

## Scope and answer

Use the model of A2, second test only. All six bits R=(A0,A1,B0,B1), I=(i,j) are jointly uniform. The selected setting is s=(Ai,Bj). The source law q depends on the record. For every record require the entire ideal optical table at that s. TV is half L1. Define

    D = mean TV(q, E[q | R])
    U = mean TV(q, E[q | s,I]).

The first comparison averages selectors while keeping raw outputs. The second averages the unused outputs while keeping the selected settings and selectors. U=0 implements S14 (11) for this source. Equality across selectors given s, their (12), is a separate constraint. These are statistical comparisons of preparations, with no reset operation presumed physically available.

Use S1 (3.19,25) on a=(0,π/4), b=(π/8,−π/8). Only the law pooled at fixed s is required to equal W_s. This leaves extra device correlations open. Requiring W_s at every record would fix U=0 and D=D0 outright. Define

    p=(2−√2)/4, r=1/4−p, t=1/2−p, m=(1−p)/3, D0=3r/2.
    T(j)=(1+j√2−√(j²+(1+j)²))/2
    F(z)=z/2 + (z−T(8/3))₊/4 + (z−T(14/3))₊/8 + (z−T(6))₊/8.

For U≤u the minimum D is D0−z/4, using the largest z in [0,p] with F(z)≤u. The table gives the vertices. Straight segments join them. After the last vertex the minimum is constant.

| U | D |
|---:|---:|
| 0 | 0.1553300859 |
| 0.0593531659 | 0.1256535030 |
| 0.0673577080 | 0.1229853222 |
| 0.0704109364 | 0.1221129713 |
| 0.0839890873 | 0.1187184335 |

Keeping just the pooled sign sectors or their overall matching parity statistic gives F(z)=z/2 instead. For example, an eight-sector preparation can have D=0.1187184335 and U=p/2=0.0732233047 (rounded). At that U budget any preparation of the full density needs D≥0.1214098792. Thus a sector construction meeting both budgets cannot be lifted with the same budgets. A 32-state refinement recovers the full continuous bound. This distinguishes models that give exactly the same data in every Bell table. Neither cost is determined by those tables.

## Reduction applicable to all feasible preparations

The four sign products lose against (−1)^(xy) at just one setting L. Directly between consecutive zeros of (3.19) the labels in order from c=0 are 11,01,00,10, repeated. A half-turn of the doubled angle reverses both signs. With w equal to four times the absolute displacement from sector center, let

    l=sin(w)/2, g=cos(w)/2, h=g−l, 0≤w≤π/4.

Each label has four half sectors, each with dc=dw/4. The pooled densities on labels relative to s, ordered as s, two neighbors and diagonal, are (l,g,g,l) by (3.25). Integrals over w are p,t,t,p. All record laws have densities since their positive-weight mixtures have densities. Ignore null endpoints. The same proof below works with sums and nonnegative bin masses in place of densities.

Project to (L,w). This can only decrease either TV by the triangle inequality. Retain the loss condition P(L=s | R,I)=p. Conversely one can restore the ideal cells by spreading each label equally over the four copies, including the two global signs. This preserves both costs and the pooled W. The projected optimization is therefore exact.

Average over swapping generator indices and toggling the corresponding selector at each wing, complementing either wing's two raw bits with the corresponding bit of L, and interchanging wings with the coordinates of L. The loss condition, pooled profiles and averaging blocks are preserved. TV of a difference of linear maps is convex, hence neither cost increases. No physical symmetry of individual preparations is assumed. The averaged rows according to zero, one or two wings with differing outputs are

    O = (l−2B−H, a, a, l−x)
    J = (l+B, b, c, l+v)
    K = (l+H, e, e, l+y).

Here c inside a row denotes a density, distinct from the original angle. In J the first neighbor is selectable. The weights given s,I are 1/4,1/2,1/4 with both orientations of J equally likely. Pooling gives x=2v+y and a+b+c+e=4g. Row integrals are one. B,H integrate to zero by the ideal loss probabilities. All columns are nonnegative. Put X=∫x≤p.

## Lower bound for continuous W

Use positive parts throughout. Compare the event that L and s have equal parity before and after averaging over selectors at fixed R. Its actual probability is 2p. Its averaged probability is 1/2 for J and K, and integrates to 2p−X for O. The signed difference gives D0−X/4. Retain some of the slack of TV over this event. Define

    Rb=(l+B−b)₊, Rc=(l+v−c)₊,
    Q=(3y−H−2(e−l))₊, V=(3H−y−2(e−l))₊,
    E=2(Rb+Rc)+(Q+V)/4.

Then 4D≥4D0−X+∫E. Indeed a J selector swap exchanges loss with b and diagonal with c. Its distance from the average is half the sum of those two absolute differences. For K the reset is the mean of four columns. The actual excess above this mean on either matching column adds Q/4 or V/4 to the signed bound. O costs zero.

For U sum positive deviations from the pooled profile, weighted 1,2,1 for 4U. The diagonal contributes at least X from J,K. The O neighbors contribute X plus twice the integral of (g−a)₊ by row normalization. Thus

    4U ≥ 2X + ∫G,
    G = P + 2[(g−a)₊+(c−g)₊+(e−g)₊],
    P = (−2B−H)₊+2B₊+H₊.

P is also the sum of negative parts of the loss deviations since they sum to zero. The following three inequalities are pointwise.

    x−8h/3   ≤ G + 2Rc + Q/3
    3x/2−5h  ≤ G + Rb + 3Rc + Q/2
    2x−8h    ≤ G + 2Rb + 4Rc + (3Q+V)/4.

To verify, use b≥l+B−Rb, c≥l+v−Rc and 2(e−l)≥3y−H−Q. For the first line bound 2v with c and y with e, using P≥H/3. For the second, expand 2(c−g)+(g−a)=b+3c+e−5g and use P≥−B+H/2. This last inequality follows by averaging P≥−2B and P≥H. For the third, expand 2(c−g)+2(g−a)=2b+4c+2e−8g. Use 2(e−l)≥2y−(3Q+V)/4 by weighting the two K bounds 3 to 1, and P≥−2B. Replacing signed terms by positive parts only increases the right sides.

Put d=x−E. Each displayed error is ≤(2+slope)E for slope 1, 3/2 or 2 respectively. Therefore 4U is at least the integral of

    2d + max(0, d−8h/3, 3d/2−5h, 2d−8h).

The maximum equals the sum of (d−jh)₊ with coefficients 1,1/2,1/2 for j=8/3,14/3,6. Since d≤l and ∫d≥z=4(D0−D), each such integral is at least (z−∫min(l,jh))₊. Splitting at tan(w)=j/(1+j) gives ∫min(l,jh)=T(j). This proves U≥F(z) and z≤p for the symmetric law, hence for any original law with D≤D0 by monotonicity. For larger D the baseline already dominates.

## Attainment

It suffices to attain the knots and endpoints, since convex mixing cannot increase either cost above the linear interpolation, and the bound excludes improvement. The following construction works also between knots. For parameter j≥0 take x=min(l,jh), with x=l for infinity. Use B=H=0 and set

    y=min(x/4,2h/3,(3h−x/2)₊), v=(x−y)/2, M=(v−h)₊,
    b=g−b', c=g+M, e=g−e', a=g+b'+e'−M.

Start b' at min(M,h), e' at min((M−h)₊,h). Increase each by a constant fraction of its remaining room up to h and h−3y/2 respectively so that ∫b'=∫(v+M) and ∫e'=∫y/2. This normalizes J and K and hence O. For b' the target is between the initial integral and ∫h since v+M≤x≤l and p<t−p. For e' the upper limit suffices since 2∫y≤p/2<t−p. The starting e' is zero through x=14h/3. Above this point it equals h−3y/2. For j>14/3 its integral is at most ∫_{l>14h/3}h <0.00329, whereas ∫y/2≥∫_{l≤8h/3}l/8 >0.01195. Both follow by the same angular split used for T. Thus both fractions exist.

All columns are nonnegative, including a≥g−l/2. J has b≥l and c≥l+v. In K the larger matching column l+y is at most the four-column mean since 2(e−l)≥3y, and each neighbor is at least the mean. Hence the signed parity bound is exact. The only extra positive contributions to 4U above 2X are twice M and twice (g−a)₊. When M>2h both reductions are at their limits h, otherwise they cover M. Thus (g−a)₊=(M−2h)₊. In the successive ranges of x/h split at 8/3,14/3,6, the sum 2M+2(M−2h)₊ is respectively 0, x−8h/3, 3x/2−5h, 2x−8h. Endpoints follow by continuity. Since x=min(l,jh), each integrated hinge attains its bound. This proves equality and verifies the absence of TV cancellation inside the integration pieces in A6. All profiles there are linear combinations of sine and cosine.

## Finite reversible realization and the coarse rival

For each of the eight sign sectors split by the same three thresholds l/h=8/3,14/3,6. A bin can combine reflected halves within a sector. Keep the sign sector and this four-valued index, giving 32 states. Replace l,g by their masses in each bin summed across copies of one L, and integrate the witnesses. Each bin is entirely on one side of each threshold, so the sum of the minima equals the integral of the minima for all three j. The lower bound survives unchanged. Projection contracts both costs, so the projected witnesses attain it. This proves sufficiency without claiming minimality. In the reversible strip of A2 use registers modulo 32 instead of 8, copy and subtract the full index, and apply the signs using only the sector. The three-step shift still permutes rows and preserves the phase-averaged ensemble. The index represents a partition of one angle. The construction imposes the correlated weights initially.

For sectors alone use a single mass pair l=p,g=t. Every threshold exceeds p/(t−p), leaving only z/2. Even just P(parity match)=2p forces the same averaged label masses after the symmetry reduction. Attain the bound for 0≤x≤p by

    O=(p,t+x/2,t+x/2,p−x)
    J=(p,t−x/4,t−x/4,p+x/2)
    K=(p,t,t,p).

The loss and diagonal in J are at most the neighboring masses, so D=D0−x/4, U=x/2. This control can also use any common normalized paired shape within each label if only parity is required. It does not generally recover the pooled angle density.

## Two controls without the W constraint

Use label masses, loss p, and symmetric pool (p,T,T,Pd), 2T+Pd=1−p. Write J=(p,b,c,d). The conditional selector distance for J is

    D1=(|p−b|+|d−c|)/2=max(|t−c|,|t−d|).

K costs at least r because its selector average is uniform. Thus D≥r/4+D1/2. Equivalently, on the quarter of R with both wings varying, S13 (12) gives r/4 after weighting and using the selector mean as reference. Only the inequality's algebra is used. There is no postselection premise here.

With tables alone, U≥|T−b|/2 and U≥|T−c|/2 from the two J rows. Thus D1≥max(0,(T−p)/2−U,t−T−2U). Minimizing over T yields D≥max(r/4,7r/12−2U/3). Take z=min(u,r/2), T=m−2z/3, Pd=m+4z/3, O=K=(p,T,T,Pd), J=(p,T−2z,Pd,Pd). This gives U=z and equality.

For the S12 Table I pool T=Pd=m put A=m−b, E'=d−m, so c=m+A−E'. The O and K diagonal deviations sum to −2E'. Consequently 4U≥2|E'|+|A|+|A−E'|+|E'|≥2(|A|+|E'|). Improvement of 4D over its baseline 7r/3 is at most A−|A−2E'|≤min(A,2E')≤4U/3. The sharp answer is max(r/4,7r/12−u/3). Use z=min(2u/3,(m−p)/2), O=(p,m+z,m+z,m−2z), J=(p,m−2z,m+z,m+z), K=(p,m,m,m). Here U=3z/2. Both controls lift by equal sign splitting and common shapes. The S12 match concerns the pooled loss label with the common flip only.

The same Bell score and even the same complete outcome tables therefore permit different preparation bounds. Models with a changing response, different records, or no definite photon angle need a separate analysis.
