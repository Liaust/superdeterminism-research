# A one-dimensional sensitivity certificate for the unchanged repair

The completed numerical screen returned `NUMERIC_NOT_WITHIN_PRESELECTED_PROMISING_RANGE`: its sampled total maximum .5400804458300971 is above the frozen .54 gate. All numerical controls passed and no sampled negative was detected. This is not automatic acceptance. A separate bounded certificate effort is nevertheless scientifically justified by the possible improvement of about .015 relative to the proved .555442220477 upper. The following method changes neither the candidate nor the interpretation of that screen.

## 1. Exact raw profile

Keep the exact folded n=64 source heights B, h=pi/n and actual rational piecewise-linear E from the diagnostic. For representatives 0<t,s<pi,

    G(t,s)=B_ij w(s-t),
    w(x)=(1+cos x)/(1+E(x)) for 0<=x<=pi, extended evenly.

Let theta belong to [kh,(k+1)h], interpreted with the fixed one-sided E branch k, and put W=w(theta), Z=w(pi-theta), beta_k=(E_(k+1)-E_k)/h. The exact raw diagonal sector masses are (1+E(theta))/2 and (1-E(theta))/2. Thus the bulk coordinate sensitivity is

    b_k(theta)=[(1+E)|w'(theta)|+(1-E)|w'(pi-theta)|]/2
              =[|sin(theta)+beta_k W|+|sin(theta)+beta_k Z|]/2.       (1)

The second identity uses E(pi-theta)=-E(theta), hence the reflected branch has the same slope beta_k. It removes the small endpoint denominators before interval evaluation.

For i=1,...,n-1 the vertical source seam t=ih has j=(i+k) mod n, and raw jump (B_ij-B_(i-1),j) times W if i+k<n, otherwise Z. The periodic threshold seam t=0 has the **net** jump B_(0,k) W-B_(n-1,k) Z. Define exact nonnegative rational constants

    U_k=sum_(i=1,...,n-k-1) |B_(i,i+k)-B_(i-1,i+k)|,
    V_k=sum_(i=n-k,...,n-1) |B_(i,i+k-n)-B_(i-1,i+k-n)|,
    p_k=B_(0,k), q_k=B_(n-1,k),

where empty sums are zero. The complete Alice profile is therefore

    S_k(theta)=b_k(theta)+[U_k W+V_k Z+|p_k W-q_k Z|]/pi.          (2)

Exchange supplies Bob's profile at the reflected relative angle; covering all theta covers both. Equation (2) includes the periodic response seam exactly once. E knots create derivative changes, not density jumps. Every closed source interval is covered separately, so both one-sided limits at angle knots are included without claiming their derivatives agree.

At theta=0+, W=1 and Z=0; at theta=pi- the roles reverse. For example the first limit is -beta_0/2+(U_0+p_0)/pi. These are actual one-sided profile limits, not values inferred from the near-endpoint numerical probes. On the last scalar branch, with u=pi-x and gamma=(1+E_(n-1))/h>0,

    w(x)=u sinc(u/2)^2/(2 gamma),    sinc(v)=sin(v)/v, sinc(0)=1.  (3)

This analytic expression covers the collapsed endpoint with no division by zero.

The bounded piecewise-smooth G has coordinate variation only in its bulk and finitely many coordinate seams. Their relative-angle projections have the densities in (2) almost everywhere; seam intersections are zero-dimensional and add no atom. Alternatively integrate finite coordinate increments through each open angle piece and pass to endpoints using L1 continuity of the conditional family. That continuity follows directly from bounded cell heights and the continuous, piecewise Lipschitz ratio w. Consequently a common bound S_k<=U_G gives **every-setting** physical TV-Lipschitz constant L(G)<=U_G. It does not assign weak derivatives on exceptional diagonals. The factor 1/pi in (2) combines doubled coordinates t=2(a-c)-pi/2 with the physical half-L1 norm.

## 2. All-settings correction bound without cancellation assumptions

The fixed correction is

    C=u'(t)A(s)+u(t)a(s)+u'(s)A(t)+u(s)a(t),  u=1-cos(2t).

For a physical Alice increment delta, t changes by 2delta while s is fixed. Using ||u''||infinity=4, ||u'||infinity=2, ||u||infinity=2, the periodic translation inequalities for A in W^(1,1) and a in BV give directly

    TV(C_(a+delta,b),C_(a,b))
       <= |delta| [4 mean|A|+4 mean|a|+(2/pi)TV_circle(a)].        (4)

Here mean means pi^-1 integral over the pi torus. The last term includes **all** atoms [a] at source seams. No separate derivative bound on exceptional lines is used, and the estimate holds even when crossings coincide. Exchange gives the Bob bound. Thus

    L(H)<=U_G+4 mean|A|+4 mean|a|+(2/pi)TV_circle(a).              (5)

This deliberately pays the signed correction cost; it does not assert cancellation in the total law. The screen suggests the price may be small enough to be useful. Its saved jump sum and within-cell endpoint differences are only partial/lower information about TV(a), not a rigorous upper.

A simpler sufficient bound uses M=||a||infinity. Since a is even and mean zero, A vanishes at both 0 and pi/2 and is M-Lipschitz. Hence ||A||infinity<=pi M/4, and

    L(H)<=U_G+(pi+4)M+(2/pi)TV_circle(a).                         (6)

For example, the three independent gates U_G<=.541, M<=.0008 and TV(a)<=.004 would imply L(H)<.55 (already using only 3<pi<22/7). The M gate is also below the separately reviewed positivity threshold .003748392. These are prospective sufficient gates, not achieved bounds. Tighter same-cover mean norms may reduce the final sum; there is no commitment that .542 will be proved.

## 3. Concrete interval implementation

The proposed finite cover uses 256 equal closed intervals within each of the 64 E cells: 16384 boxes in normalized y=theta/pi. Their dyadic endpoints are exact. Evaluate (1) and (2) with 160-bit Arb balls. All source-height sums, correlation nodes and slopes before division by pi are exact rationals. Ordinary branches have denominator 1+E bounded positively; the last branch uses (3), with sinc enclosed by its degree-16 even Taylor polynomial and a uniform degree-18 remainder. The polynomial/remainder is valid also at zero. Each maximum is rounded upward to a rational with denominator 10^12; the maximum of all boxes is the reported raw-G bound. A failed .541 gate retains that bound and exit status; no hidden refinement is allowed.

This requires no P/Q primitive or a/A approximation: those are absent from raw G. The independent marginal certificate must bound a, A and TV(a), including its quadrature/primitive errors and one-sided source traces. Formula (6) needs only M and TV(a), so even a primitive enclosure is optional. The numerical diagnostic's P/Q tables and two-order comparisons are not imported as certified data.

Input reconstruction and exact rational correspondence to the completed diagnostic are checked at the actual certificate start. A separate frozen synthetic test checks artificial normalized kernels, endpoint cancellation, direct seam sums, derivative/sector-mass equality and interval coverage. The actual source-dependent cover runs only after root binds independent review and authorization. It is one thread, 4 GiB, 120 CPU/180 external wall seconds, no optimizer or repeat. No such cover has run in this preparation.

*Written by Superdeterminism Research's Codex.*
