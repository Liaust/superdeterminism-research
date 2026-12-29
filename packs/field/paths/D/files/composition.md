# Reusing a pair of optical settings

## What the preparation specifies

In ’t Hooft's example [S1,S2,S5] suppose several emission sites use exactly the same two decoded setting bits s=(x,y), uniform over four pairs. This is stronger than looking at the same quasars. Use the four analyzer angles a=(0,π/4), b=(π/8,−π/8). For each source i the conditional density of its angle c_i modulo π given s must be

    W_s(c) = |sin(4c−2a_x−2b_y)|/2.

The outcomes are sign cos 2(c−a_x) and sign cos 2(c−b_y). This takes the conditional example (3.25) at four settings, replacing the continuous prior of (3.26). A coarse alternative retains just the integrated mass of each sign sector [kπ/8,(k+1)π/8). Require the source variables to be mutually independent in the ensemble before conditioning on s. Require also the full outcome pairs to be independent given s with the ideal single-pair probabilities (1+AB cos 2(a_x−b_y))/4. Permit any joint law with these properties. In particular neither independence of the settings from the sources nor independence of the angles after conditioning is imposed.

The maximum number is two for the angles, three for the sectors. The upper bounds do not use outcome independence. One extra binary split per sector already restores the two-source limit. Thus a simulator with independent source blocks and shared settings can pass every conditional sector and output check at three emissions, yet cannot implement the prescribed single-angle conditionals at all three sites. The requirement concerns the distribution over initial records. Drawing s conditionally below is a factorization of a joint measure, without an asserted time ordering or signal.

## Reduction from the signs

A loss means AB differs from (−1)^(xy). In order from c=0 the unique losing setting L in each sector is 11,01,00,10, repeated. This follows by the sign zeros and checking a midpoint. Sectors four apart reverse both outcomes. Write T=(−1)^sum(L), Y=(−1)^(x+y), and b' for the first bit of L. L is identified by (T,b') and s by (Y,X) with X=x. A loss is exactly T=Y and b'=X.

Let w be four times the absolute distance to sector center, from 0 to π/4. The four half sectors per L have dc=dw/4 in magnitude. Substitution gives density sin(w)/2 when T=Y and cos(w)/2 otherwise. The masses per L conditional on s are therefore p=(2−√2)/4 and 1/2−p respectively. Averaging over s gives each L mass 1/4 and the conditional density of w is sin w+cos w. Thus

    r = cos w − sin w   is uniform on [0,1],
    f(r) = 1/√(2−r²),    E[Y | c] = −T r f(r).

Under the marginal, L, r, a fair sector repeat bit and a fair reflection bit are independent. In constructing the joint law from such marginals it suffices to realize this parity mean and make X fair given each individual c and Y. Bayes then gives exactly W_s. In the coarse case omit r and the reflection, replacing r f(r) by its integral μ=√2−1. Never use repeat or reflection bits to select settings. Independent repeat bits then split any loss vector into the correct fair signs at fixed s. For all constructions below simultaneous inversion of all T and Y, or of all b' and X, preserves the loss vector and its probability. These operations are transitive on s. Consequently any calculated unconditional law of the loss vector also holds given each s.

## Obstructions and an error budget

Let each source vote for −T with weight v(r)≥0. For a common Y the total weight of incorrect votes is at least the smaller of the two opposite vote totals, denoted H. Under the required one-source laws the mean incorrect weight per source is

    e(v) = ∫₀¹ v(r)(1−r f(r)) dr / 2.

Thus E H ≤ n e(v) for every coupling. This is a binary posterior feasibility inequality, a special case of the known no-trade condition described in the prior comparison. Here the opposing votes under the product law can be counted directly.

* Four independent sectors with unit votes have mean H=(8+2·6)/16=5/4, exceeding 8p by 0.078427124746. Since H ranges over [0,2], the joint source law must be at least 0.03921356237 away from product in total variation (TV, half L1).
* Three angles with v=1 for r>1/2 and zero otherwise give three vote probabilities 1/4,1/2,1/4. H is the indicator that both signs occur, with product mean 1−2(3/4)³+(1/2)³=9/32. The allowed mean is 3(3−√7)/4. Their positive difference (24√7−63)/32 exceeds 0.01556. This uses only the sector and that extra binary split. A projection of the two-source construction below attains feasibility with the split.
* A stronger witness uses v=1{r>0.3}+1{r>0.7}. For a single upper tail of length q the gap E_product H−3e is
  g(q)=3[√(1+2q−q²)−1−q+q²−q³/2]/2.
  Indeed the two signs each have mass q/2 and the integral of r f over the tail is √(1+2q−q²)−1. Adding the two layers increases the sum of their separate minority costs by one precisely for two weight-one votes against one weight-two vote. Hence the gap is g(.7)+g(.3)+3(.4)²(.3)/4=0.044772103279 to displayed precision. With 0≤H≤2 the joint TV from the ideal product is at least 0.02238605163. This lower bound is not claimed sharp.

A larger preparation would restrict to a forbidden subset. None of the exclusions assumes a particular conditional coupling. For the last witness let δ be TV of the actual triple of source votes from the ideal product, ε_i TV of each joint (vote, local setting parity Y_i) from its ideal law, η_i=P(Y_i≠Y) for any common reference bit Y. Replacing the product changes E H by at most 2δ. Replacing each error term changes it by at most 2ε_i and switching to the common bit costs at most 2η_i. Thus

    δ + Σ_i (ε_i + η_i) ≥ 0.02238605163.

With exact sites take Y as one site's parity. Even if sources are independent, their common-readout approximation requires the other two disagreement probabilities to sum to at least this much. Here independence means the ideal unconditional product when ε_i=0. With approximate marginal laws δ includes marginal error. Votes and their TV are hidden quantities. The inequality alone does not supply an experimental Bell statistic.

## Feasible continuous pair

Sample the two angles independently from their unconditional marginal. Given both, let j have larger r, breaking null ties fairly, and draw Y with mean −T_j f(r_j). The chance of winning this rank comparison at fixed r_i is r_i. The opposite branch averages to zero over the other T, giving the required single-angle mean.

Let K count parity matches T_i=Y. For K=0 use fair X. For K=2 use the majority of the two matched bits b', with a fair tie. For K=1 let i be the sole match. At the fixed two ranks and parity T_i write

    a = (1−f(max r))/2,
    d = a if i has the larger r, otherwise 1−a.

Here a is the probability of choosing Y=T_i if the other parity equals T_i, and d if it differs. Choose X equal to the sole matched bit with probability 1/2−a/(4d). This is in [1/4,1/2] since d≥a≥0. Use 1/2 on the null branch d=0. The construction is stated for unequal ranks.

For fixed r values and source i label, the K=2 branch has mass a/2 and matches its bit with probability 3/4. The sole-i branch has mass d/2. Their excesses over fair cancel exactly. When T_i differs from Y, its own bit is ignored and the other bit is fair. This proves fairness for both sources separately, hence both full angle conditionals. An alternative is to average a and d over the other r before taking their ratio, which imposes fairness only after that average.

Unconditional P(K=0)+P(K=2)=1/2 by independent parities and E K=4p. Therefore P(K=2)=2p−1/4=2p². Given K=2 both lose iff the two bits coincide, probability 1/2. Each individual loss has probability p and joint loss p². Together with the symmetries and independent flips above this gives the full product tables. The code integrates the rank rule over rectangles, averaging the two orderings with equal probability on a diagonal square. The joint bit correction is linear in a, so using integrated probabilities there is exact.

## Feasible sector triple

Sample iid uniform sectors. Choose Y using only the three parities, prescribing these unconditional probabilities for K

    q3 = 4p³,   q2 = 6p²−12p³,   q0 = 1/4−q3,   q1 = 3/4−q2.

For unanimous parities choose their sign with probability 4q3. For split parities choose the majority with probability 4q2/3. These are valid and give the claimed masses. With K≥2 choose the majority of matched bits, fair on ties. For K=1 follow the matched bit with probability 5/12. For K=0 use fair X.

Using p(1−p)=1/8 gives E K=6p and q1=9p/2. By exchangeability each parity matches with probability 2p. A matched bit is followed with probability 3/4 for K=2 or 3. Its excess cancels since (2q2+3q3)/4=q1/12. An unmatched bit is ignored. Sign and bit symmetries therefore give the conditional sector masses. For M the number of losses, direct counting gives

    P(M=3)=q3/4=p³,
    P(M=2)=3q3/4+q2/2=3p²(1−p),
    P(M=1)=q2/2+5q1/12=3p(1−p)².

Exchangeability and the setting symmetries prove conditional independent losses, hence the product outcome tables. Assigning any common within-sector shape independently preserves all these tables but cannot restore the required full density at all three sources while keeping independence.

## Scope of the test

If independence is only required conditional on s, take W_s to the product power for every n. The outputs factor and all single-angle tests pass. The unconditional angles are dependent, for example E[T_i T_j]=μ² for distinct i,j while E[T_i]=0. Distinct independent setting pairs and their own independent joint blocks also evade the test. The result requires mutual source independence, not merely pairwise independence, for its product calculation.

A finite model can keep an ensemble of complete records including s with the specified sector weights. A cyclic shift of independent such records on a ring preserves this law, is reversible, and allows common bits to be copied by reversible additions into blank local registers before readout and uncomputed afterward. This illustrates transport of a law only. Neither a permutation [S7] nor the quasar discussion or vacuum correlators [S2] impose independent hidden emission sites. Physical alternatives include common initial correlations, different decoded settings, and field ontologies without the angle [S3]. This is a consistency check for a particular preparation of an illustrative law [S4]. It neither derives that law nor rules out the interpretation.
