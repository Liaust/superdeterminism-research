# What an angular partition must preserve

## Common experiment

B:A2 and B:A7 specify the model used here. Take four fair independent raw bits R and two fair independent selector bits I, all jointly uniform. The selected bits s=(x,y) choose axes (0,π/4) and (π/8,−π/8). For a source angle modulo π the two outcomes are signs of the cosines of twice the offsets. The pooled source density given s is |sin(4c−2a_x−2b_y)|/2. Every complete record must give the four probabilities (1+AB cos(2a_x−2b_y))/4 for A,B=±1.

Each sector of width π/8 has one losing setting L where the product differs from (−1)^(xy). In order the labels are 11,01,00,10 twice. The second copy reverses both signs. With w four times the absolute distance to sector center, summing four half-sectors per L cancels the Jacobian 1/4. The mass profiles for L=s, the two neighbors and the diagonal (both bits different) are

    (l,g,g,l),   l=sin(w)/2, g=cos(w)/2, 0≤w≤π/4.
    ∫l=p=(2−√2)/4,  ∫g=t=1/2−p.

Thus every record needs loss p. Split labels equally by global sign and reflection to recover the full cells in any construction below. The constant, one-varying and two-varying raw records are called O,J,K. At fixed s their weights are 1/4, 1/2, 1/4. In J put the selectable neighbor first. For finite models use bin masses and require the corresponding pooled integrals. Finite states cannot by themselves encode the exact continuum.

## Check of the archived claim

D compares q(source | R,I) to its mean given R. U compares it to its mean given s,I. Both are mean total variations, TV = half the sum or integral of absolute differences. Positivity gives absolute continuity from the pooled law. Merging copies contracts both distances. Reversing both signs restores the target marginals. Averaging over generator exchanges with selector toggles, simultaneous bit relabelings of settings and L, and wing exchange preserves the projected constraints and cannot raise the costs by convexity. It suffices to bound the averaged rows. This step uses the projected loss condition, since a raw relabeling need not preserve individual optical signs.

Here is my check of the non-numerical lower bound of B:A7. Use its notation locally in this section. The loss perturbations on O,J,K are −2B−H,B,H with zero integrals. Diagonal perturbations are −x,v,y with x=2v+y. The neighbors a,a on O, b,c on J and e,e on K sum as a+b+c+e=4g. Write h=g−l and use a subscript + for positive part. For 4D the signed matching-parity event gives 4D0−∫x, D0=3(1/4−p)/2. Indeed the reset matches on half of J,K and leaves O unchanged. Checking the swapped pairs on J adds 2(Rb+Rc), with Rb=(l+B−b)+ and Rc=(l+v−c)+. On K the two positive matching excesses over the four-column mean add (Q+V)/4 where Q=(3y−H−2(e−l))+ and V=(3H−y−2(e−l))+. Call the total correction E. Hence d=x−E has ∫d≥z=4(D0−D) and d≤l.

For 4U the diagonal positive deviations on J,K give at least ∫x. The O neighbors give ∫x plus twice the negative deviations by row normalization. Keep also all loss excess P and the positive c,e excesses. This gives 4U≥∫(2x+G) with G=P+2[(g−a)++(c−g)++(e−g)+]. The doubled plus signs here mean positive part followed by addition. I checked the three supporting lines by expanding the following signed lower estimates for G.

| Signed estimate | After using the row bounds, at least |
|---|---|
| H/3 + 2(c−g) + 2(e−g)/3 | x−8h/3−2Rc−Q/3 |
| −B+H/2 + b+3c+e−5g | 3x/2−5h−Rb−3Rc−Q/2 |
| −2B + 2b+4c+2e−8g | 2x−8h−2Rb−4Rc−(3Q+V)/4 |

P bounds H and −2B separately because total loss perturbation vanishes pointwise across the four patterns. The last row uses 3Q+V≥8y−8(e−l). For a slope m in this table the subtractions cost at most (2+m)E. Taking the maximum including zero therefore gives the integrand lower bound 2d plus three hinges (d−jh)+ with coefficients 1,1/2,1/2 at j=8/3,14/3,6. Each integrated hinge is at least max(0,z−T_j), since min(d,jh)≤min(l,jh). Splitting at tan w=j/(1+j) gives T_j=(1+j√2−√(j²+(1+j)²))/2. Thus

    U ≥ z/2 + (z−T_1)₊/4 + (z−T_2)₊/8 + (z−T_3)₊/8,   z≤p

where subscripts now index the three cuts in order. With sectors only all three capacities equal p.

For attainment E:T1 uses B:A7's witness structure with a different allocation of available neighbor mass. On each interval the profile is a positive linear combination of its boundary directions. The code integrates those coefficients by two determinants, assigns row masses on each direction and checks all cells, pools and costs after summation. The same coefficients before integration lift the construction. At the two ends of each interval the J neighbors dominate their swapped partners and the K neighbors dominate the mean. For U the only possible change of sign of the O neighbor deviation occurs at the last cut, as checked by the positive-part equality in the code. All other deviations have fixed sign. Linear interpolation inside the cones thus incurs no hidden TV cancellation. Mixing the five witnesses fills the segments by convexity and the matching lower bound. This tests the central frontier only, without adopting every control or literature comparison in B.

The last supporting line is D+U/4 ≥ 0.12140987919837+p/8 (rounded). At the coarse endpoint, upward budget errors δD+δU/4 below 0.00269144566014 preserve exclusion with the other premises exact. If both costs are perturbed by replacing a law with another at mean conditional TV τ, each changes by at most 2τ by contraction of conditional averaging. This gives a sufficient τ below 0.00107657 for comparing costs to an exact-law candidate. It does not repair errors in model constraints.

## New restriction on preparation

Fix k≥1. For each raw record and either single selector flip require q_I ≤ k q_flip as measures in both directions. By uniform device records this bounds each bit's conditional odds given the source, raw bits and other selector. Both weights may vanish together. This restricts preparation before choosing a TV budget. For instance a conditional ensemble with weights exp(−βE) and allowed selector configurations closed under flips satisfies it if β times the maximum absolute single-flip energy change is at most log k. The inequality survives summing out extra states when the same flip pairs them. No such temperature, energy function, locality of that function or numerical cap is established in the archive. Our sharp results allow general correlated weights subject to the inequalities.

This assumption also limits D. Given source and R, posterior weights on the four selector values have adjacent ratios bounded by k. For one vertex the other weights are at least 1/k, 1/k, 1/k² times its weight, giving an upper probability k²/(1+k)² and similarly a lower 1/(1+k)². A two-vertex set pairs across its complement by adjacent edges and has mass at most k/(1+k). Maximizing excess over uniform on subsets gives D≤k²/(1+k)²−1/4 (the singleton bound dominates both other bounds). This follows by averaging posterior TV, equivalent by Bayes to D. At 2.2 this loose ceiling is 0.22265625. The angular test below uses more of the restriction.

## Two necessary bounds without symmetry assumptions

**Diagonal.** In J the selectable neighbor has mass at most kp by flipping to its loss record. The unselectable neighbor has mass at most k times the diagonal of the paired record. Averaging gives mean J diagonal ≥1/(1+k)−p. In K both neighbors are at most kp, giving diagonal ≥1−(1+2k)p. O diagonal is nonnegative. Pooled diagonal p therefore requires

    1+2/(1+k) ≤ (7+2k)p.

Its equality root kS is 2.10991166171450. This holds even after discarding all position information within sectors.

**Angular window.** Let H and M be the unconditional probabilities in the same w window of opposite and matching parity of L and s. On flexible records flip the first selector whose raw pair varies. This is a fixed-point-free involution at fixed R and source, exchanging the two parity events and preserving the window. Thus H_flex≤k M_flex. The remaining records have weight 1/4 and opposite parity never loses, so H_O≤a=(1−p)/4 including this weight. Even allowing every such nonloss in the window requires H−kM≤a. From the pooled law the most stringent window is 0≤w<atan(1/k), giving

    H−kM = 2∫(g−kl)₊ = √(1+k²)−k ≤ a.
    k ≥ kF = (1−a²)/(2a) = 2.23645157668346.

At k=11/5 the excess is 0.00322084707060. If the mean TV of the pooled laws from target is ε and mean O loss falls by at most δ, exclusion survives for (1+k)ε+δ/4 below that excess, with uniform records, fixed signs and odds held exact. The window statistic ranges from −k to 1. This explains the factor 1+k. With δ=0, ε below 0.00100651 suffices. The single fixed split at atan(1/kF) already excludes every k<kF by strict monotonicity in k at that window. It gives 16 states, two per sector.

## Attainment and the partition reversal

The following construction is for kS on eight sectors or B's 32 states, and kF on the full law. It works also for the finite controls in E:T2. Set m=(t−a/2)/k and f=1−(1+2k)p. Choose u with ∫u=m, l/k≤u≤l and ku≤g. Write v=l−u. For the full law at kF use u=min(l,g/k). The window equality gives the required integral. For sectors use u=m. For B's four bins in each sector take u=(g−a/2)/k in the first bin and g/k elsewhere, using bin masses. The first pair is ((1−11/√185)/2,4/√185), so l≤g−a/2≤kS l. Later bins have g/l≤11/8. This verifies the required ranges. Use rows in order loss, neighbor, neighbor, diagonal.

    A=p v/(p−m),  Z=p u/m,  W=Z+(f−p)v/(p−m)
    X=(4l−A−Z)/2,  Y=(4l−W)/2
    b=kX, e=kZ, c=4ku−b−e
    O=(A,4(g−ku),4(g−ku),0)
    J=(X,b,c,Y)
    K=(Z,e,e,W)

In J the first neighbor is selectable. The two orientations interchange the neighbors, giving the required pool pointwise. Loss integrals are p. O integrates to p+4a=1 and K to p+2kp+f=1. J then integrates to one by pooling. In O a selector change leaves the law unchanged. J needs ratio checks on X,b and Y,c, and K on Z,e and W,e. To check all angles divide by u and check v/u=0 and k−1, since every inequality is linear. At zero, X=Y>0, Z=W>0 and both ratios c/Y and e/W equal k. At the other endpoint the following conservative enclosures follow by substitution (e.g. bound √2 between 1.41421356237 and 1.41421356238 and use the displayed roots).

| k | X/u | Y/u | c/Y | e/W |
|---|---|---|---|---|
| kS | (0.83,0.84) | (1.91,1.92) | kS | (0.57,0.58) |
| 11/5 | (1.18,1.19) | (2.64,2.65) | (1.25,1.26) | (0.81,0.83) |
| kF | (1.29,1.31) | (2.91,2.93) | (1.05,1.06) | (0.95,0.96) |

At kS the exact c=kY follows since c−kY is proportional to v and its integral vanishes by the diagonal equality. At u=0 all flexible entries vanish. The proof covers the continuum. Projecting it at the limiting split preserves the odds inequalities. In particular the 32-state result in B is specific to its objective. The 16-state partition cuts across the first old bin and is not a coarsening of it. One may retain both tests with the union of cuts (40 states by projection and the two separate lower bounds, without asserting joint optimality).

For a finite stationary realization put these source and device weights on independent rows in the B:A2 strip with register size equal to the alphabet. Copy, undo, then shift is a permutation on each three-step cycle. Mixing the corresponding three phases uniformly makes the row ensemble stationary. The continuous construction specifies a law, not a finite encoding of an angle. At k=11/5 a strictly positive sector control also works by shifting 0.01 to the O diagonal from its two neighbors and compensating in J. Sharp boundary witnesses allow zeros.

## Adverse mechanism check

Suppose instead each final selector is the latent selector XOR a fresh independent bit of probability η=1/(1+k), independent also of R and source. These can be preloaded random registers in an ensemble. This implies the adjacent bound by mixing. It also requires nonnegative inverse images under the product of the two binary channels.

For fixed R of type K and fixed label, order the selector records by loss, two neighbors and diagonal. The inverse channel on the loss coordinate has coefficients (k²,−k,−k,1)/(k−1)². Uniform final records let us apply it to the four conditional label masses. Averaging over labels gives k²p−k(1−p−d)+d≥0 for mean K diagonal d, hence d≥k/(1+k)−kp. Combine with the J bound to require

    (2+k)/(1+k) ≤ (6+k)p.

At 11/5 this fails by more than 0.1116346, and it fails even at 9/4, above kF. The excess decreases with k. Both models fail throughout the odds separation interval for this mechanism. At k=5 a sector control works. Before flips use low mass (p−ρ/2)/(1−2ρ) and high mass 1/2 minus that, where ρ is zero, η or 2η(1−η) according to the number of varying wings. All are positive and forward mixing restores the sector pool in each record. E:T3 checks the inverse identity, the rational exclusion margin and this control. Negative inverse entries for a single proposed witness alone would have been insufficient.

The next discriminating question is whether a common preparation rule with only separate wing couplings can realize the sectors at 11/5. For example, require conditional independence of selectors given R and source, with the original adjacent bound, without assuming independent late flips. For each raw record and atom, factorization requires q00 q11=q01 q10. Do not average the rows to impose symmetry in this test, since mixtures may lose factorization. A feasible 64 by 8 witness would retain the full-law exclusion. A universal obstruction would restrict the physical interpretation further.
