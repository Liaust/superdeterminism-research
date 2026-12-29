# Which polarization does the filter see?

## Question and conventions

Use the ensemble of S1, with optical angles a,b,c modulo π and density
|sin(4c−2a−2b)|/(2π²) with respect to da db dc. All pairs of angles have
uniform product laws. Keep c as the label for incident polarization. Write
x=2(a−c), y=2(b−c), d=x−y, w=x+y, modulo 2π. Transmission counts as +1.
Ignore ties of measure zero. Neither x nor d is the book's variable x.

Ask for E[A|a,c]=cos x and E[B|b,c]=cos y. These means give the cos²
transmission probabilities of S2 with the distant setting integrated
using its actual conditional law. The transfer to this ensemble is an
assumption. Also require the entire pair table of S7 for fixed a,b.
There is no independence condition on unobserved filter states. In
particular, the two local calibration requirements do not fix either
mean at a given triple a,b,c.

## Exact response

Let s(z)=sgn(sin z), and assign the common binary variable
F=s(x)s(y)s(w). Take A=F s(x), B=F s(y). This specifies one joint
distribution of settings, c and a shared filter variable, with local
readout given those data. It replaces the sign rule of S7.

For fixed a,c the remaining angle y has density |sin(x+y)|/4. Hence

    E[A|a,c] = (1/4) ∫₀²π s(y) sin(x+y) dy = cos x.

Indeed the sine term in y integrates against its sign to 4, the cosine
term to 0. Exchange wings for B. At fixed a,b the density of x is
|sin(2x−d)|/4. Shifting x by π reverses both outputs and preserves the
density, giving balanced means. The variable Z=cos w is uniform on
[−1,1] because w traverses two periods with weight |sin w|.
Consequently

    AB = sgn(cos d − Z)
    P(A=i,B=j | a,b) = (1 + ij cos d)/4,   i,j ∈ {−1,+1}.

An alternative check for 0 ≤ d ≤ π integrates the weight on (0,d) and
its translate by π, where the sine signs differ. Each contributes
(1−cos d)/4. Reflection and periodicity cover the remaining angles.
The original cosine signs give sgn(cos d + Z) for the product, hence
the same table, but their conditional means at fixed local setting and
c are signs. Those fail the proposed calibration on a set of full measure.

The distinction from conditioning on all three angles matters. In that
case Malus would force P(A≠B|a,b,c) ≥ |cos x−cos y|/2 by binary
positivity (S3). At fixed a,b the mean lower bound is
|sin(d/2)| E sqrt((1−Z)/2) = (2/3)|sin(d/2)|. This exceeds the target
sin²(d/2) for 0 < |sin(d/2)| < 2/3. In particular at d=π/4 it is
0.25512229 versus 0.14644661. This recovers the relevant obstruction
from the inputs without using any calculation from the parent path.

## What must change at fixed c?

Let I and J be indicators that the outputs differ from their respective
original cosine signs. They may use arbitrary extra randomness. Write
u=arccos|cos x|, v=arccos|cos y| and L=π/2. The joint density of x,y
is |sin(x+y)|/(8π), from the uniform c and the two angle Jacobians.
Each folded angle corresponds to four preimages. Summing them gives

    p(u,v) = (|sin(u+v)|+|sin(u−v)|)/π
           = (2/π) sin(max(u,v)) cos(min(u,v)).

Both marginals are uniform on [0,L]. Pooled calibration forces
E[I|u]=(1−cos u)/2 and likewise E[J|v]=(1−cos v)/2. This follows by
multiplying the local conditional mean by its original sign before
folding, without assuming any symmetry of the response.

Take U={u≥t}, V={v≥t}. Use event symbols for indicators in products.
The pointwise inequality

    U I − (1−V) J ≤ U V + U (1−V) I (1−J)

holds by checking the four regions. Integrating gives

    P(U, Vᶜ, I=1, J=0) ≥ E[U I] − E[(1−V) J] − P(U,V)
       = (L−2t−1+2 sin t)/π − (π−2t−sin 2t)/π = g(t).

For the last probability integrate twice over t≤v≤u≤L, giving
(4/π)∫ₜᴸ sin u (sin u−sin t) du. The opposite ordering gives the same
bound for a disjoint event. Thus even without requiring a Bell table,

    P(AB ≠ sgn(cos x cos y)) ≥ 2g(π/3) = (3√3−2−π)/π
                                      ≈ 0.017366913898.

The numerator is positive already using √3 > 1.73 and π < 22/7.
The threshold maximizes this family of cuts since the derivative of
2 sin t + sin 2t is 2(cos t + cos 2t). No global sharpness claim.
Any common reversal, even correlated with all three angles, preserves
the product pointwise and so fails. The inequality compares two rules
on the same labeled triples. It is not a bound on observed disagreement
between two Bell histograms.

## Equivalence and physical limitation

Set c′=c+π/4+1{F=−1}π/2 modulo π. The original cosine signs evaluated
at c′ give exactly the constructed outputs. At fixed settings the value
of F is unchanged by c↦c+π/2. The optional shift therefore just permutes
members of each equal-weight pair. The fixed shift by π/4 also preserves
the conditional density. This proves an exact relabeling for the pair
experiment. The same Malus calibration does not follow for c′.

The new bit is fair given a,b. In the integral over w, the integrand for
its mean is proportional to sin w times sgn(cos d−cos w), which changes
sign under reflection of w. Yet E[F|a,c]=s(x) cos x almost everywhere,
and F is deterministic given a,b,c. In particular, treating the bit as
independent filter noise would invalidate the construction. The two
filters could share its value in a joint preparation, without adding a
second angle to the photon. The prescription supplies no dynamics for
preparing that correlation. Computing the bit directly from the settings
at either wing would require remote information.

A change in the distribution of remote settings need not leave this
conditional average invariant. Neither intervention stability nor a
separate experimental identification of c follows. The result gives
a test for a microscopic proposal that fixes the meaning of c. It rules
out keeping the original product on every triple in such a proposal.
Without that identification the observed pair data alone cannot prefer
the construction. S5 and S6 further limit any inference to broader CAI.
