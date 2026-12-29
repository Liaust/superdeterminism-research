# Exact rational approximate model: continuum lift and smoothing

Historical analytic derivation, reproduced with source attribution. The replay reads the final exact matrix directly; it does not regenerate any floating optimization or repair. The full model is the stated convolution with the explicit normalized smooth bump.

## 1. Finite matrix and exact repair

Let N=128, h=π/N, and p=(p_ij) be an N×N positive rational matrix. Indices are cyclic. Require

Σ_j p_ij = Σ_i p_ij = 1;      Σ_i p_(i,i+k)=1 for every k;

p_ij=p_ji=p_(i+N/2,j+N/2).

The supplied `../inputs/source-kernel.json` contains integer numerators with common denominator 16,384,000,000,000,000. All these identities and strict positivity were checked in exact integer arithmetic. The original finite LP supplied a candidate, not a proof. Before certification its matrix was symmetrized, mixed with 10^−8 of the uniform matrix and rounded on a 10^−12 lattice. If q is the rounded integer matrix, with row sums R_i, column sums C_j, cyclic-diagonal sums T_k and total S, the repaired numerators are

N²q_ij − N(R_i−K) − N(C_j−K) − N(T_(j−i)−K) + 2(S−NK),   K=10^12.

Their common denominator is KN². Summing this expression over any row, column or cyclic diagonal gives KN². Symmetry and the half-period shift survive. Positivity is checked directly; no assertion that an arbitrary repair preserves positivity is needed.

The LP objective minimizes one-step TV sensitivity, subject to finite target probabilities, pairwise marginals and exchange symmetry. N=8,16,32,64,128 gave respective objectives approximately 0.352,0.470,0.500,0.511,0.516. These are finite-grid optima reported by the floating-point solver, not continuum lower bounds. In particular, the initially suggestive value below 1/2 at N=32 does not persist on refinement.

## 2. Lift to the continuum

On the half-open grid cells I_i=[ih,(i+1)h), define

f(u,v)=p_ij/h for u∈I_i, v∈I_j,       ρ_ab(c)=f(a−c,b−c).

Covariance is immediate. Exchange symmetry follows from p_ij=p_ji. For δ=b−a=kh+t h, 0≤t<1, the diagonal c-integration intersects two neighboring matrix diagonals in lengths (1−t)h and th. Thus

∫ρ_ab(c)dc=(1−t)Σ_i p_(i,i+k)+tΣ_i p_(i,i+k+1)=1.

Integrating over b at fixed a,c gives Σ_j p_ij=1, and similarly for a. Pairwise independence therefore holds **exactly at continuum settings**, not merely at sampled angles. The half-period symmetry makes the density invariant under c→c+π/2 while both outputs flip, giving zero means exactly.

Because N is divisible by four, response thresholds lie on grid boundaries in the u,v coordinates. If s_i=sign cos(2(i+1/2)h), set E_k=Σ_i s_i s_(i+k)p_(i,i+k). The actual continuum correlator is precisely

E(δ)=(1−t)E_k+tE_(k+1).

This identity was independently checked by a second code path that integrates actual cell intersections at random continuous settings; it does not reuse the LP's constraint evaluation.

If e_grid=max_k|E_k−cos(2kh)|, the linear interpolation error for cos(2δ), whose second derivative has magnitude at most 4, gives

sup_δ|E(δ)−cos(2δ)| ≤ e_grid+h²/2.

Since the means are zero, the full four-outcome TV error is one half of this correlator error: ε_raw≤e_grid/2+h²/4.

## 3. Continuum resource bounds

Let S=max_k Σ_i |p_(i+1,i+k)−p_(i,i+k)|. Moving a alone causes the vertical cell boundaries to move through the hidden-angle circle. Away from the finitely many coincidences with horizontal boundaries, the TV speed is one of these diagonal jump sums divided by 2h. At a coincidence the two one-sided bounds suffice. Splitting any path into intervals between coincidences, and using L1 continuity at the endpoints, proves

L≤S/(2h).

Exchange symmetry gives the same bound for b. A shortest coordinate path on the setting torus gives the stated d1 bound. This is a setting-space TV statement; the raw histogram has jumps as a pointwise function of c.

At grid settings, all densities share the same hidden-bin partition. Their exact TV diameter is D_grid=(1/2)max_(k,l,s) Σ_i|p_(i,i+k)−p_(i+s,i+s+l)|. The certificate enumerates these finite possibilities in integer arithmetic. Rounding each setting coordinate to its nearest grid point moves each setting pair by at most h in d1. Applying the Lipschitz bound twice yields

D≤D_grid+2Lh≤D_grid+S.

The numerical values reported below are rounded displays of exact rational upper bounds, not solver tolerances substituted for proofs.

## 4. Smooth the density without sacrificing the constraints

Let η_r be any normalized, nonnegative, even C∞ periodic mollifier supported within angular distance r=10^−7 of zero. One explicit choice is a normalized exp[−1/(1−(s/r)²)] for |s|<r, extended by zero and periodically. Define

ρ^sm_ab(c)=∬η_r(s)η_r(t) ρ_(a+s,b+t)(c) ds dt.

This is convolution of f in both coordinates. It is C∞ and strictly positive, with normalization, exchange/covariance and both pairwise-independence constraints retained. Convexity and translation invariance give D_sm≤D and L_sm≤L. At fixed a,b,

TV(ρ^sm_ab,ρ_ab)≤L E(|s|+|t|)≤2Lr.

Applying the deterministic response map at those fixed settings cannot increase TV. Consequently ε_sm≤e_grid/2+h²/4+2Lr. The smoothing is part of the mathematical construction; no claim is made that a numerical convolution was sampled or that its Fisher cost is small. Compactness and strict positivity ensure a finite smooth Fisher matrix, but it may be very large at this narrow smoothing scale.

## 5. Exact numerical certificate

`../code/check_approximate.py` checks the repaired matrix, all finite pair distances and all adjacent jump sums in exact arithmetic. It encloses π using the alternating arctangent series and Machin's identity. Rational Taylor remainders then enclose all required cosines; sine bounds certify the midpoint comparison below. The certificate gives:

| Quantity | Certified upper bound, displayed rounded |
|---|---:|
| L | 0.515526290324 |
| D_grid | 0.291704347975 |
| D over all continuum settings | 0.317010185575 |
| Maximum grid correlator discrepancy | 2.103915×10^−9 |
| Full probability TV error after smoothing | 0.000150702369 |

The strict rational tests establish the simpler declared triple (0.32,0.516,0.000151). Independent geometric readback over 128 random continuous settings found normalization/marginal/interpolation discrepancies below 10^−15 and confirmed the sensitivity bound. Those samples are implementation checks, not the basis for a continuum supremum claim.

## 6. Robust lower bounds for the midpoint-only class

A well-defined midpoint density on settings modulo π requires F to be π/2-periodic; normalize ∫_0^πF=1. Its marginals vanish, and it automatically has the required pairwise independence. No smoothness assumption is added to the lower bound: if L is infinite there is nothing to prove.

First symmetrize F under x→−x and x→x+π/4. Reflection leaves the correlation unchanged. The shift maps E_F(δ) to −E_F(π/2−δ), so it preserves the error bound against cos(2δ). Averaging preserves positivity/normalization and cannot increase D or L. We may therefore prove lower bounds for an even π/4-periodic F and transfer them to the original F.

Write P_−(δ) for the disagreement probability. For 0≤δ≤π/2,

P_−(δ)=4∫_0^(δ/2)F(x)dx,       |P_−(δ)−sin²δ|≤ε.

The TV-Lipschitz constant of a midpoint family is one quarter of the total variation of F on the length-π circle. This is the standard L1 translation characterization of BV. An even π/4-periodic density has total variation at least eight times its essential oscillation, hence L≥2 ess-osc(F).

For any 0<w<π/4, the average of F on [0,w/2] is at most (sin²w+ε)/(2w). The average on [π/8−w/2,π/8+w/2] is at least (sin 2w−2ε)/(4w). Essential oscillation is at least the difference of these averages. Therefore

L ≥ [sin(2w)−2sin²w−4ε]/(2w).

Taking w=1/50 and ε=151/10^6 gives L≥0.964636021190...>0.964. At ε=0, letting w↓0 recovers L≥1, attained by the book density. This also explains why the midpoint-only ansatz can look much more costly than the broader pairwise-independent class.

For dependence, let T consist of the four arcs of radius π/16 around the zeros kπ/4. Its F-mass is 2P_−(π/8). A translation by π/8 interchanges T and its complement, so the TV distance between those two translated hidden distributions is at least

1−4P_−(π/8) ≥ 1−4(sin²(π/8)+ε)=√2−1−4ε.

These translations are realized by changing both settings together by π/8. This proves the stated D lower bound. At the declared ε it is greater than 0.4135; the positive construction's upper bound is below 0.32.

