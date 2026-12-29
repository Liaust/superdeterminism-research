# Which source variable is in the covariance?

At k = 11/5 the E:A6 cap 1/20 fails for eight sectors. It can hold when a finer atom is used in the conditioning. In fact there is a lower bound common to all the resolutions considered here, attained for two of them. The distinction matters when replacing a simulator's source by a smaller alphabet.

| Source atoms and conditioning, always also given raw R | Result |
|---|---|
| Eight original sign sectors | γ > 0.050869728639550 |
| Sector plus band membership as supplied | minimum γ ≈ 0.049027516208 |
| Sector plus left or right half | same minimum, even with selector-specific pools |
| Either witness above, bins summed before conditioning | γ ≈ 0.052316728676 |
| E's original radial threshold, or exact angle | odds and pools alone impossible with the record tables |

The first bound need not be tight. The two middle constructions have identical K weights up to renaming the bins. They do not model a continuum inside each bin.

## What was supplied

The outside AI reviewer suggested the sector exclusion and the angular band. A second AI reviewer transcribed the former in inputs/eight.md. I use its winning-cell pairing and separable bound, and the band, row construction and K mixture suggested in inputs/finer.txt. The text in finer.txt also gives a weaker scalar estimate without a proof of its universal application. The stronger sector certificate below implies its claimed exclusion (about 0.05044) without relying on that calculation. These were unverified leads, not independent reviews of this result. The supporting inequality below, the midpoint control and the checks in this path are my own work on those leads. No imported code ran.

The direct specification is E:A5–6 and B:A2 [S2]. The library maps W9 v3 §3.6.1 (3.19,25) to the signs and angle law [S1, K1–2]. Its PDF and private anchors are unavailable here. I use the local mathematical problem only. The AI notes [S3] are identified at the end.

## Experiment and normalization

Write R = (A0,A1,B0,B1), I = (i,j), s = (Ai,Bj). All 64 records have weight 1/64. A row is a probability law q on atoms given R,I. At fixed R, for each atom and each flip of one selector require q ≤ k q_flipped in both directions. Common zeros are allowed. The pool is the average of the 16 rows giving s. It must equal the bin integrals of

    W_s(c) = |sin(4c−2a−2b')|/2,   0 ≤ c < π,

with a = 0 or π/4, b' = π/8 or −π/8 in bit order. No further conditioning on I enters this pool. Each individual row must give probability (1+AB cos(2a−2b'))/4 to outcomes A,B = ±1 from the signs of cos 2(c−a), cos 2(c−b'). Null boundaries may be assigned consistently. No TV constraints are added.

Put p = (2−√2)/4, t = 1/2−p. A loss means AB differs from (−1) raised to the product of the setting bits. The two losing cells each have mass p/2 and the winning cells each (1−p)/2. Evaluating between the sign zeros gives the unique losing setting L on successive π/8 sectors starting at 0 as 11,01,00,10, repeated with both signs reversed. For any s the two sectors at distance 0 from s give the two individual losing cells. Each winning cell has one sector from each of the other three labels, at distances 1,1,2. Here and below distance counts differing bits. T1 checks these incidences with integer angles.

With w = 4|c−sector center|, W_s is sin(w)/2 at distances 0,2 and cos(w)/2 at distance 1. For a fixed label there are two signs and two sides, each with Jacobian 1/4. The label masses at distances 0,1,1,2 are (p,t,t,p) by integration on [0,π/4]. A single sector gets half.

Let O,J,K mean zero, one or two wings with different raw options. Their weights given s are 1/4,1/2,1/4. The two J orientations are equally frequent. For fixed K raw R and source atom order the four rows by loss, two neighbors and diagonal. Divide by the column sum to get posterior probabilities (P,U,V,D). For indicators of matching the two bits of L the means are x=P+U, y=P+V in suitable order. The cost is

    γ = E[(xy−P)₊ | K] = E[(UV−PD)₊ | K].

The expectation weights each column by its sum divided by four for that R, then averages over four K raw records. Skip empty columns. This is the negative part for the specified match indicators. Complementing just one indicator would reverse the covariance sign.

In J the neighbor obtained by varying the active wing has total mass at most kp by flipping to a loss. The other neighbor has mass at most k times the paired row's diagonal. Since the flip permutes J rows, normalization implies mean J diagonal ≥ e−p where n=1+k, e=1/n. Thus the pool's diagonal p and nonnegative O diagonal imply

    E[D | K] ≤ d* = 6p−2e,    E[P | K] = p.
    Q = 2nP−x−y = (1+2k)P+D−1 ≥ 0,
    E[Q | K] ≤ δ = (1+2k)p+d*−1.

Indeed U,V ≤ kP. These arguments use no averaging of posteriors before taking their cost. E:T3–4 already exclude independent late flips and product posteriors. Their bound near 0.03489 and the example near 0.07317 straddle 0.05.

## Eight sectors

Use local constants B=1/p, M=B−1−2k, A=k²−M, a=A/k. In each K column the unnormalized entries in units of p/2 are (1,u,v,w') since each losing cell fixes a single sector. Put X=k−u, Y=k−v, Z=w'−M. The deficits X,Y are nonnegative. Every winning cell totals B−1 in these units. Its diagonal excess Z is exactly the sum of the two deficits from its neighbor sectors. Each deficit occurs once across the eight winning cells for that raw record. Thus Z≥0. Reverse odds give u,v≥w'/k≥M/k, so X,Y≤a. The uniform column average obeys

    p mean(w') = E[D | K],   mean(X+Y) = mean(Z) ≤ d*/p−M = δ/p.

With S=1+u+v+w', weighting the posterior back gives γ=p mean(F₊), where

    F=(uv−w')/S=(1+u)(1+v)/S−1.

The following separation keeps all columns through the nonlinear step. The mixed derivative in X,Y is [(1+u)(1+v)+(u+w')(v+w')]/S³. On Y=0 the derivative in X,Z is n(k+w'−u−1)/S³, nonnegative because M>1. Interchanging X,Y gives the third derivative pair on X=0. Integrate first on the X,Y rectangle at fixed Z, then on the two coordinate faces from zero. This yields

    F₊ ≥ F ≥ A/B + g(X)+g(Y)+h(Z),
    g(s)=(A−ks)/(B−s)−A/B,   h(s)=(A−s)/(B+s)−A/B.

Since h is convex and h(0)=0, h(u+v)≥h(u)+h(v) for nonnegative u,v. Pairing in the winning cells therefore bounds mean h(Z) below by mean of h(X)+h(Y). For 0<s≤a,

    [g(s)+h(s)]/s = −(kB−A)/[B(B−s)] − (A+B)/[B(B+s)].

This decreases since kB−A exceeds A+B by n(M−1)>0. Its value at a is −[k+n²/(B+a)]/B. Using the upper limit on mean(X+Y) with this negative slope proves

    γ ≥ p² [A−(k+n²/(B+a))δ/p].

T1 puts the right side strictly between 0.050869728639550 and 0.050869728639551 by exact comparisons in Q(√2). The bound holds also if a refined preparation is scored after summing into sectors. Summation preserves linear odds, pools and cells. It need not preserve γ.

## A lower bound with arbitrary within-sector resolution

The loss of the individual column anchor after a split is real. Here is a different bound using only the posterior constraints and diagonal budget. Write H=1−e, b=eH, q₀=(k−1/k)b=H−e and set

    β=δ/q₀,   r=(p−βb)/(1−β),   m=2n²r−1,
    λ=(mb−n²r²)/q₀.

Numerically β≈0.118644, r≈0.13723934, m≈1.81066, λ≈0.52305. T1 verifies 0<β<1, e²<r<b, e<λ<H and nλ<m<2nλ−1 exactly. I claim pointwise

    xy−P + λQ ≥ mP−n²r².                                      (1)

The adjacent inequalities bound each match marginal in [e,H] by summing paired probabilities. Also x,y≤nP. At fixed P minimize the left side over the *larger* square [e,z]², z=min(nP,H). It is affine separately in each coordinate, so a corner suffices. At (e,e) increasing one coordinate can only decrease the expression since e<λ. Check the two remaining types.

* For P≤b at (z,z) the difference from the right side is n²(P−r)². At (e,z) it is λ(nP−e)−mP+n²r². This decreases to zero at b since nb=H and λq₀=mb−n²r².
* For P≥b the corners are fixed. At b the preceding bounds hold. Each difference now has positive slope 2nλ−1−m.

Thus (1) holds even before clipping. Taking expectations gives

    γ ≥ mp−n²r²−λδ = (1−β)(n²r²−r) ∈ (0.04902751620, 0.04902751621).

Equality is suggested by two posterior types with masses 1−β and β,

    (r,kr,kr,1−(1+2k)r),     (b,kb,b/k,b) or its neighbor swap.

Their Q values are 0 and q₀. The second type is a product with means H,e in either order. The first has means nr,nr. The weights solve the two mean equations exactly. Realizing these posteriors still requires all the other rows and angular pools.

## Two realizations

In each sector let bins 0,1 have integrated pooled label masses l_i for matching parity and g_i otherwise, summed over the two sign copies. Thus Σl=p, Σg=t. In every construction below use **half** of the indicated label entry for the atom in each sign copy. At fixed s read the entry indexed by L relative to s. Define the K entries by

    Z=((1−β)r, βb),    W=((1−β)[1−(1+2k)r], βb).
    K_i=(Z_i, N_i(first), N_i(second), W_i).

In bin 0 both N are kZ₀. In bin 1 give kZ₁ to the neighbor differing on Alice if her first raw bit is 0, Bob otherwise. Give Z₁/k to the other. The orientation is fixed at fixed K raw R. It is balanced given s. Flips exchange loss or diagonal with a neighbor. The bin 0 ratio check is Z₀≤W₀≤k²Z₀ (values about 0.1210 and 0.2282), and bin 1 has W₁=Z₁. Over the four selections the column sums per label are 1−β,β. Summing over signs and labels with the prior 1/4 gives precisely the two posterior weights above. Hence (1) is tight and there is no clipping loss. Merging first gives posterior

    (p, kp, kZ₀+Z₁/k, d*) up to swapping neighbors,

with cost kp(kZ₀+Z₁/k)−p d* ≈ 0.052316728676. The mixture changes both conditional means. Computing the covariance after mixing includes their between-bin covariance.

Complete the rows as follows, suppressing i. Choose X with ΣX=p. Use the selectable neighbor first in J.

    Y=(4l−W)/2,   U₀'=4l−2X−Z,
    J=(X,kX,kY,Y),   O=(U₀', o(first), o(second), 0),
    o(j)=4g−k(X+Y)−Nref(j).

Here U₀' denotes the O loss in the current bin. Nref is specified separately below. The two J orientations and the K and O rows sum to four times the desired pool when Nref matches the corresponding K contribution, averaged as appropriate. J flips exchange X with kX and Y with kY, or change nothing. Since ΣW=d*, ΣY=e−p, each J row normalizes. K normalizes by construction. The total of the two O neighbors is independent of orientation, so the pool yields O normalization too. All losses sum to p per row. Each label has two opposite copies. Equal sign copies split that loss and the complementary win equally between their respective cells. This checks all four probabilities even for unequal neighbors.

### Supplied band

Let u=0.94, v=u−2βb. Bin 1 means v≤cos(w)≤u, or approximately 0.348166≤w≤0.475595. Bin 0 is its complement. Each sector has two atoms, both unions of angular pieces. This gives

    l₁=(u−v)/2=βb,   g₁=(√(1−v²)−√(1−u²))/2,
    l₀=p−l₁,         g₀=t−g₁.

Take X=l=Z and Nref the average of the two K neighbors in that bin. O is unchanged by a selector flip. T1 brackets g₁ in (0.0575,0.059) by squaring and verifies the entire array at both endpoints. All feasibility constraints here are affine in g₁ and K is constant. A separate direct integral on the original c intervals checks all pools. This recovers the supplied proposal with β equal to one minus its theta. At fixed s,I there is only one K raw record, so replacing its asymmetric neighbors by their average in O fails that stronger pool in bin 1. The setting-only pool required by E holds.

### Equal contiguous halves

Use bin 0 below the sector midpoint and bin 1 above. Reflection gives l_i=p/2, g_i=t/2. Keep the same K rows, set X_i=p/2, and use as Nref the K neighbor for this very s,I. Its orientation uses the first raw Alice bit of that K record, equal to the selected Alice bit XOR i_A, where i_A is Alice's selector. Pooling now works separately for each s,I over the four equally likely variation masks. This implies E's pool even after the stronger control.

To check the margins, substitution with 1.41421356237<√2<1.41421356238 gives

| bin | Z | W | Y | O loss | range enclosing both O neighbors |
|---|---|---|---|---|---|
| 0 | (.1209,.1211) | (.2281,.2283) | (.0323,.0324) | (.0254,.0256) | (.208,.210) |
| 1 | (.0254,.0256) | (.0254,.0256) | (.1336,.1338) | (.1209,.1211) | (.195,.241) |

At fixed O raw record the selected s is constant. A flip can only swap the O neighbors within a bin. Even .241/.195 < k. The zero diagonal is shared. T2 checks the full array directly. Thus neither disconnected atoms nor the weaker pooling rule are essential to the reversal. Equal contiguous halves also distinguish a side of the midpoint which the absolute displacement w forgets.

## Why E's split still fails

Write c₀=(1−p)/4. On all flexible records flip the first selector with varying raw outputs. This involution exchanges opposite and matching parity at fixed atom, with ratio at most k. In any window made of whole atoms the unconditional opposite mass minus k times matching mass is therefore at most the O nonloss budget c₀. In a central window w≤z the pool makes this difference sin z−k(1−cos z). At E's z=atan(1/kF), kF=(1−c₀²)/(2c₀), tan(z/2)=c₀. The excess over budget is

    2c₀(1−kc₀)/(1+c₀²)−c₀ > 0.00317504.

This excludes E's 16 states, any refinement retaining that cut, and the exact law before imposing γ. The cut runs through the supplied band (v<cos z<u) and through each signed half. Neither feasible partition can form that window. The folded radial split and either feasible split have the same number of atoms but impose different angular information.

## Scope and provenance

The comparison decides whether a check using only the sign sector certifies the cost for a hidden simulator that conditions on a richer register. It does not. Requiring the sector-conditioned cost at every resolution excludes every lift. Conversely passing the refined cost does not recover the exact angle law. The local reversible register construction of B:A2 can transport these row weights by copying, undoing and cyclic shifting iid rows with an equal mixture of the three phases. It supplies no reason to choose those weights, this odds limit, this cost, or which hidden register constitutes the physical source. The Bell tables are identical. Nothing here determines a physical preparation rule, a measured covariance or a general cellular automaton prediction.

The local library search for “covariance” returned no work. “measurement depend” located W49 by title. W33 and W46 are related by the B review's cost comparisons. No original PDFs were available for checking equivalence. B:C3 uses total variations, and E:T2 is about odds alone. Neither gives contraction of the present cost. No outside search, priority inference or independent validation.

Local SHA-256 fingerprints for the supplied evidence (the first three match baseline and the live paths)

    E:A6 dependence.md  be7472487819b2898386db0deebe425d34e94ade2b586964382e914648e1194b
    E:A5 bounds.md      fc34dea5465522b8e8cc99452ce2a62a5f123d8824d13593049ae139b7e2e243
    B:A2 derivation.md  2aa207115646c4ac45de5289b0d45e6ca745bc5e59eaee95843d05b52792b42f
    inputs/README.md    125518939528619cc327beb2412d67111e2dc9528f4aa9884dec1633277283bc
    inputs/eight.md     ac6068abd128cdd863a6325bfe30425de6d50015e6a706e70ed8f9487431b334
    inputs/finer.txt    21c2c934488a36c2eda3493e9aeae1c67baff2ff39d02cf7b1b64731ea098374
