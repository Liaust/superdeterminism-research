# What changes if the two filters retain conditional Malus transmission?

## Scope of the test

Use the parallel linear polarization state in ’t Hooft, arXiv:1405.1548v3 (3.12).
Each reduced state is half the identity. Code transmission as +1 and reflection
as −1, with a binary record on every trial. Equation (3.13) requires product
mean cos 2(b−a), hence disagreement D* = sin²(b−a). The angle difference
π/8 is one of the separations in (3.16). Use radians throughout.

Hold fixed the conditional law in (3.25), w(c) = |sin(4c−2a−2b)|/2
on 0 ≤ c < π. At each pair a,b require, for w-almost every c,

    P(A=+1 | a,b,c) = p = cos²(c−a)
    P(B=+1 | a,b,c) = q = cos²(c−b).

This is a test of a possible reading of §5.7.7. The passage refers back
to (3.26) but does not state the conditioning of the filter ensemble.
No independence of filters, setting-independent source, detector selection
or common random variable across setting pairs is assumed. Arbitrary finer
states average to a binary joint table at fixed a,b,c. Feasibility below is
at the level of such tables. It says nothing about realizing a local dynamics.

## Exact range

Let t=2c−a−b, s=|sin(b−a)| and k=|cos(b−a)|. Then
w(c) dc = |sin(2t)| dt/4 over a full period of length 2π.
Each quadrant has mass 1/4. Folding onto one quadrant gives density
2 sin(t) cos(t), so both |sin t| and |cos t| separately have CDF y²
on [0,1] and mean 2/3. The shift c → c+π/2 modulo π preserves w and
complements p and q. Both singles therefore average to 1/2.

Write h for the conditional probability of ++. Nonnegative cells h, p−h,
q−h, 1−p−q+h require and suffice for max(0,p+q−1) ≤ h ≤ min(p,q).
This is binary positivity as in Branciard et al. (10–11), applied before
averaging. Thus the conditional disagreement p+q−2h lies between

    |p−q| = s |sin t|    and    1−|p+q−1| = 1−k |cos t|.

A uniform U on [0,1] gives the first endpoint by accepting at U<p and
U<q. Using 1−U<q on the second arm instead gives the other endpoint.
Mix the two couplings with a constant fraction at fixed settings to fill
the interval. Integration yields the sharp bounds

    2s/3 ≤ D ≤ 1−2k/3,      4k/3−1 ≤ E(AB) ≤ 1−4s/3.

No averaging with a common distribution across settings, as in (13) of
Branciard et al., is involved. For each such D the unique averaged table
in order (++,+−,−+,−−) is (1−D,D,D,1−D)/2. Consequently the distance
in total variation to the target is |D−s²|. The target is attainable iff
s² ≥ 2s/3 and k² ≥ 2k/3. This includes coincident and orthogonal axes
and s,k ≥ 2/3, including π/4. For 0<s<2/3 the target lies below the
interval. For 0<k<2/3 it lies above. Thus failure around π/8 persists
on an open set even if (3.26) fixes conditional laws only almost everywhere
and says nothing about a particular null pair.

## How much calibration would have to change at π/8?

Here s=√(2−√2)/2. The minimum D is 0.2551222882… compared with
0.1464466094… required. Put G=2s/3−s². Each diagonal cell falls short
by at least G/2. With the same w let p',q' be arbitrary replacement pass
probabilities given the triple. Any coupling reaching the target must obey

    s² ≥ E|p'−q'| ≥ 2s/3 − E(|p'−p|+|q'−q|).

The lower bound G on the summed mean absolute change is sharp. The
following construction also minimizes the largest essential absolute
error on either arm. If this uniform error is at most e, then

    D ≥ E[(s|sin t|−2e)₊]
      = ∫ from 2e/s to 1 of (sy−2e) 2y dy
      = 2s/3−2e+8e³/(3s²)                         (0 ≤ e ≤ s/2).

The right side decreases strictly from 2s/3 to zero. Set it equal to s².
The unique root e is about 0.05593083. Move p and q towards each other
by min(e,|p−q|/2) each, then use a common threshold. These are valid
probabilities, the shift by π/2 still complements both, and disagreement
attains the bound. The removed difference has mean G, so each arm incurs
mean absolute error G/2. These costs concern probabilities conditional
on hidden c. The construction permits dependence on the other setting in
the changed marginals. It gives no mechanism, directly measurable error
floor for a stand-alone filter, or proof of consistency across preparations.

## Controls and interpretation

* The original response (3.19) uses the sign of each cosine of twice the
  relative angle. Their product is sign(cos 2t + cos 2(b−a)) except at
  null ties. Since cos 2t = 1−2 sin²t is uniform on [−1,1], D=s².
  The same shift complements both signs, giving the full table. This
  control violates the added conditional calibration.
* For Di Lorenzo (6–10) take n(x)=(cos 2x,sin 2x,0), use settings
  n(a),n(b), and reverse the second outcome. Then u=−v=n(c) has
  four equally weighted choices ±n(a), ±n(b), counting multiplicity.
  Both conditional means equal the desired cosines. Their product
  equals cos 2(b−a) at every atom. Factorization and the paired signs
  give the exact target. This changes w and shows why excluding Malus
  responses for all setting-dependent ensembles would be erroneous.
* Conditional independence with the original w would give only
  E(AB)=cos 2(b−a)/2 by the cosine product formula. The bound above
  addresses the much stronger rival of arbitrary residual correlations.

The filter states sampled at fixed a,c can change when b is also specified.
A single-photon calibration alone does not impose the two displayed
conditional equalities. ’t Hooft 2107.14191v1 (4.6) n.4 explicitly allows
model dependence. The field option in 2103.04335v3 PDF p.13 even questions
a pre-existing photon polarization. This test constrains combining two
specific prescriptions. It does not refute CAI or superdeterminism.
