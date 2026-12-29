# A finite validated cover of the actual marginal defect

This method concerns only the fixed candidate from the frozen reassessment and the reviewed positivity shortcut. It does not bound its total sensitivity. The previous numerical screen suggests M near 0.000638, whereas the sufficient positivity threshold is greater than 0.003748392. Those samples motivate the finite work below but supply no enclosure.

## Normalization and cover

Put x=t/pi, y=s/pi, b_i=i/64 and f_ij=F0 on source cell (i,j). Let e(x)=E(pi x), with the exact rational nodal values, and

    kbar(x)=(1+cos(pi x))/(1+e(x)), 0<=x<=1,
    g(z)=kbar(|z|)-1,   p(z)=integral_0^z g(w)dw.

Use ordinary absolute difference in the square, not circular distance. The actual row normalization sum_i f_ij=64 gives, within source column j,

    a_j(y)=sum_i f_ij [p(b_(i+1)-y)-p(b_i-y)],
    d a_j/dy=sum_i f_ij [g(b_i-y)-g(b_(i+1)-y)].                 (1)

No pi factor appears in these normalized formulas. The scalar g is continuous, including its removable endpoint; thus a_j is C1 on its closed one-sided column even though g' can jump. Formula (1) does not erase the jump when j changes.

For a normalized subinterval J=[l,r] lying in column j, interval evaluation of the derivative in (1) gives a bound B_J. If V_l,V_r bound the absolute endpoint values with this same column's weights, then

    sup_J |a_j| <= max(V_l,V_r)+B_J (r-l)/2.                    (2)

Every point is within (r-l)/2 of an endpoint. At a source boundary compute both traces separately. The maximum of (2) over all intervals therefore bounds the essential supremum and all one-sided traces. Bounds on two-dimensional densities or Fubini exceptions are unnecessary.

For less interval dependency, telescope the derivative exactly as sum_(i=0)^64 c_i g(b_i-y), where c_0=f_0j, c_64=-f_63j and c_i=f_ij-f_(i-1)j. The coefficients sum to zero. This is the same derivative, not a different normalization.

## Scalar integration with explicit error

Choose a marginal mesh N=4096, divisible by64, and a primitive mesh T=16384, divisible by N. All required arguments of p are cached primitive nodes; g ranges for the derivative cover are cached marginal-mesh intervals. Arguments crossing zero are reflected using even g and odd p. The grids align with every scalar e knot. A source-column endpoint is always handled twice with its two different source columns.

On scalar cells 0,...,62 write d(x)=1+e(x)>0 and n(x)=1+cos(pi x). The derivatives are ordinary derivatives in x. With constant b=d',

    kbar'''' = n''''/d -4b n'''/d^2 +12b^2 n''/d^3
               -24b^3 n'/d^4 +24b^4 n/d^5.                    (3)

All terms admit direct outward Arb evaluation on a closed mesh panel. Every denominator there has a strictly positive rational lower endpoint. A Simpson panel of width h encloses its integral by its outward weighted endpoint/midpoint sum plus/minus h^5 sup|kbar''''|/2880. The constant subtraction in g is integrated exactly. Piecewise fourth derivatives suffice because no panel crosses a scalar knot.

The final scalar cell uses w=1-x, d(x)=d0 w with exact d0=64(1+e(63/64))>0. Evaluate and integrate the convergent polynomial expansion

    kbar(1-w)=sum_(m=1)^6 (-1)^(m+1) pi^(2m) w^(2m-1)/((2m)! d0)
               + remainder,
    |remainder| <= pi^14 w^13/(14! d0), 0<=w<=1/64.             (4)

The alternating-series terms decrease on this interval, since pi/64<1. This includes w=0 exactly and avoids zero-denominator interval arithmetic. Integrate the polynomial exactly on each final-cell panel and bound the remainder by panel width times its uniform bound. Use the same expansion for the scalar range cache. No differentiated remainder estimate is required on that cell.

Add panel balls to form p at every node; preserve all rounding and truncation radii. Endpoint evaluation of (1) uses exact rational f_ij converted outward to Arb. If every primitive radius were at most eta, its contribution to any endpoint a radius would be at most128 eta, because sum f_ij=64. The actual implementation carries each ball directly, so this is an audit bound rather than a hidden tolerance assumption. The derivative cover independently carries its scalar-range radii.

## Finite work and acceptance

One prospective actual pass uses 16,384 scalar integral panels, 4,096 scalar range panels, 4,160 one-sided marginal-node evaluations and 4,096 derivative-cover sums of at most65 terms. There is no physical-angle/sensitivity grid and no optimizer. At 192-bit Arb precision this is a modest scalar calculation; the runtime limit remains a hard gate, not a promise.

The output must include the full64-column rational source identities, exact65 correlator nodes, all4,096 interval bounds, primitive-radius maximum, maximum derivative cover, maximum endpoint enclosure and the final rational upper bound on M. Pass only if that outward rational upper bound is <=3748392/10^9 and every source/hash/resource gate passes. Failure or timeout is retained without retry or mesh enlargement. A failed sufficient bound is inconclusive about positivity; it does not reject H.

## Ancillary norms from the same cover

Let M_J denote the local bound in (2), and B_J its normalized derivative bound. Then

    mean|a| <= sum_J M_J/N,
    TV(a) <= sum_J B_J/N + sum_(source seams) |a(right)-a(left)|.

Include the periodic source seam. The derivative scale pi cancels its integration scale for total variation. Both one-sided seam values use their actual different column weights. No derivative of a distribution is treated as an ordinary derivative across those jumps.

To bound the physical primitive A(s)=integral_0^s a, propagate signed trapezoid integrals for a in y. A B_J-Lipschitz function on a panel of width h has trapezoid error at most B_J h^2/4: integration by parts gives the kernel x-h/2, whose absolute integral is h^2/4. Multiply the accumulated integral balls by pi to recover A(pi*y). On each panel, the primitive's derivative in y is pi*a, so its absolute value is at most the larger absolute endpoint enclosure plus pi*M_J/(2N). Averaging these panel bounds gives mean|A|. This uses the actual signed primitive prefixes and preserves A(0)=0, rather than replacing them by accumulated absolute values.

The same arrays thus supply M, mean|a|, mean|A| and full TV(a) without any additional mesh. The independently derived sufficient correction-cost bound is

    L(C) <= 4 mean|A| + 4 mean|a| + (2/pi)TV(a).

This quantity can later be combined with a separate valid bound on the reweighted kernel G. It is not a sensitivity bound for G or H by itself. Prospective useful targets M<=0.0008 and TV(a)<=0.004 guide interpretation only; no code assumes them or adapts its mesh to force them.

The independent positivity theorem gives H>=0 and a strict weighted margin only if its stated M gate passes. No claim about competitive total L, full continuum optimality or novelty follows from this preparation. Separate review of the implementation and actual arithmetic receipt is required before promotion.

*Written by Superdeterminism Research's Codex*
