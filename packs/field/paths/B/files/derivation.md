# What survives a change of stationary preparation?

## Experiment and scope

Take the signs and conditional density of ’t Hooft, arXiv 1405.1548v3 (3.19,25), with analyzer angles in units of π/8 given by a=(0,2), b=(1,−1). Use modulo π. Replace the continuous setting prior of (3.26) by four equal masses. This is a restricted optical model. It does not impose the calibration assumptions of the earlier filter tests.

The six device bits are four raw outputs R=(A0,A1,B0,B1) and two selectors I=(i,j). All 64 records have weight 1/64. Write s=(x,y)=(Ai,Bj) and u=(A[1−i],B[1−j]). Outcomes are the signs of cos 2(c−a_x) and cos 2(c−b_y), with angles in radians. A loss means the product differs from σ_s=(−1)^(xy). Ignore the null boundaries. For discrete realizations use sector midpoints. The CHSH score is the sum of the four σ-weighted correlators. TV means half the L1 distance.

As c runs through eight consecutive intervals k of width π/8 starting at 0, the unique losing setting L is 11,01,00,10, repeated. This follows by evaluating the signs between their zeros. Adding π/2 reverses both outcomes. Each set L=z consists of two intervals. Let l and g denote the pointwise minimum and maximum of W_s=|sin(4c−2a_x−2b_y)|/2 across s. There are just two values. On L=z the density W_s equals l if z and s have equal bit parity and g otherwise. On each such set the respective masses are

    p = (1−1/√2)/2,    t = 1/2−p = √2/4.

Indeed, centered on either interval and with angular variable w equal to four times the displacement, the two densities are |sin w|/2 and cos(w)/2 for |w|≤π/4. The two intervals give p and t by integration. Each ideal table splits p equally over the two losing cells and 1−p equally over the two winning cells. This gives S=2√2. Integrating a law over the eight intervals gives exactly the finite source needed here. A finite source cannot realize the continuum itself.

## A local reversible realization

Use a strip of three sites across and N≥2 rows periodic lengthwise. Each center stores k modulo 8, each wing stores two binary generator channels and a selector channel, plus a signal register modulo 8. A shared phase 0,1,2 advances modulo 3. At 0 add the center k to both adjacent signal registers mod 8, at 1 subtract it, at 2 shift all channels one row cyclically along their respective columns. Read at phase 1 before subtraction at a fixed row. Each wing reads its own signal and multiplexes its two physical bit streams by the local selector. Neither wing reads the opposite wing. These are simultaneous local gates with an invertible step. Equivalently use synchronized copies of a clock at every site restricted to that invariant sector. One may implement either readout reversibly by adding into a blank bit and undoing before erasure. No outcome cells are stored.

At phase 0 take blank signals and iid rows with probabilities P(k,R,I)=q(k|R,I)/64. Use each phase with probability 1/3 and its pushed-forward law. Three steps simply permute the rows. Hence this is stationary for any q, with uniform mass within each orbit. A phase-0 word of least rotation period d has cycle mass d times the product of its row probabilities. The device streams are distinct local registers even though their shift rules agree. The finite ring repeats. Probabilities refer to ensembles at readout, not to independent draws along a single orbit. Irrational probabilities are ensemble weights, not finite frequency counts. Changing q changes cycle weights alone.

This construction isolates what permutation evolution can guarantee. It transports initially correlated registers, without deriving W_s, equilibration, a quantum Hamiltonian or a physical procedure for controlling those weights. Uniform independent k gives S=2 with identical gates. The model tests a constraint on allowed completions of the example in S1. It is not a reconstruction of ’t Hooft’s microscopic physics.

## Test of robustness

Use baseline q=W_s. Require invariance under swapping the two generator labels at either wing together with toggling its selector, and under c→c+π/2. Fix the joint law of c, both selectors and any three raw outputs to baseline. This is an intentionally strong matching test. Every comparison omitting one raw channel before selection must pass, including the hidden source. It isolates a possible dependence involving all four channels. No source asserts that these constraints are laws of nature.

For fixed selectors the deviation changes sign on flipping each raw bit, since the two deviations sum to zero after that channel is dropped. Therefore

    q(c|R,I) = W_s(c) + (−1)^sum(R) h(c).

Device swaps remove selector dependence of h. Normalization gives ∫h=0, pairing gives period π/2, and both parities occur for every s, so |h|≤l. Conversely these conditions suffice. Summing over either unused bit restores W_s even at fixed selectors. The same argument applies to sector masses. Write H_s=∫_{L=s} h. Full-record loss is p+(−1)^sum(R) H_s. The unbiased cells imply a sharp same-setting TV ceiling 2|H_s|≤2p between opposite parities. The distance from baseline is half of that.

Choose h=λ l sign(cos 4c), 0≤λ≤1. Its signs in interval order are +,−,−,+, repeated. Hence H in setting order 00,01,10,11 is λp times (−,−,+,+). The change of CHSH at fixed I,u is −2(−1)^sum(u)(H00−H01−H10+H11)=0. All four settings reach gap 2λp simultaneously. The edge has zeros in some hidden cells. At λ=1/2 every finite atom has positive probability, and this distribution is equivalent in support to baseline. Thus even arbitrarily small cycle reweightings with the same support can fail S2 (3).

Record both unused outputs. At λ=1 and even unused parity the correlators in order are (1,√2−1,1,1−√2). Odd parity exchanges which column has perfect oriented correlations. Neither stratum is a quantum CHSH behavior with independent inputs and a common state. For instance E00=E10=1 forces the two Alice vectors to coincide with Bob's first vector, implying E01=E11. Here vectors are the local binary observables applied to the same purified state, with norms at most one. For the other stratum E01=−E11=1 forces opposite Alice vectors. Conditioning on device data need not be such a quantum experiment. This is a table diagnostic, not a causal signal or an experimental prediction of CAI.

Extra covariance changes the answer. Rotate c by π/8 and map (s,u,I) to ((1−y,x),(1−u_B,u_A),(j,i)). This exchanges wings with the required label changes modulo outcome reversals. It preserves W and raw parity. With the device swaps already imposed it forces h to be π/8-periodic. All four H then agree and sum to zero. This removes table differences but can leave continuous structure inside intervals. Without device swaps, selector-indexed deviations could remain. Even covariance under π/4 with both raw pairs complemented suffices if all conditional scores are fixed, since H00=H11 and H01=H10 then combine with the score and normalization equations. Neither symmetry is a consequence of stationarity.

## A control using independent selectors

How much dependence on the selectors remains necessary if we insist on equality of every full-record table? For this comparison replace the three-output matching constraint by ideal tables for each record. Keep the six-bit uniform law and the local signs. Compare the selected-angle requirement q(c|s)=W_s to a control with only the tables fixed. Use the same physical registers and measure

    D = mean over R,I of TV(q(c|R,I), q(c|R)).

This is the joint TV to resetting both selectors independently while retaining the source and four raw outputs. It measures dependence conditional on the raw outputs. It does not measure unconditional source-selector correlation, an entropy drop, or the experimenter's ability to intervene. The lower bounds need only the four labels L. The constructions attain them also for eight sectors and continuous c.

When both raw pairs vary (probability 1/4), the reset selects s uniformly given R and c, so the loss event L=s has reset probability 1/4 there. Actual loss is p. Thus D≥(1/4−p)/4=(√2−1)/16. Attain it using the following masses with equal splitting between the two intervals of each label and any common paired shape within a label.

* Neither wing varies. Use the W_s masses, namely p on s and its diagonal (both bits flipped) and t on each neighbor.
* One wing varies. Use p on both selectable labels and t on the other two.
* Both vary. Use p on s and m=(1−p)/3 on each remaining label.

Only the last case costs TV. Its reset is uniform on the four labels. Given s, the four variation patterns are equally likely. The diagonal averages (p+2t+m)/4=m and either neighbor averages (t+p+t+m)/4=m. Thus the pooled law on L is exactly Hall and Branciard Table I (S12), identifying their hidden label by its losing pair and using their common sign flip. This equivalence concerns the conditional table, without transferring their causal interpretation.

With W_s imposed, test the event that L and s have equal parity. Its actual probability is 2p. Under reset it has probability 1/2 when at least one pair varies, and at least p otherwise since the loss still occurs with probability p on constant records. Consequently

    D ≥ 3/8 + p/4 − 2p = (7√2−8)/16.

Here is a continuous attaining law. On each sector pair use a=l/2+t(g−l)/(t−p), with mass A=(1−p)/2. Columns denote the label of L relative to s. With one varying wing, neighbor 1 is the other selectable setting. Else the neighbors are interchangeable.

| Varying wings | s | diagonal | neighbor 1 | neighbor 2 |
|---|---|---|---|---|
| 0 | l | 0 | a | a |
| 1 | l | 3l/2 | l | 3g−l−a |
| 2 | l | l | g | g |

Each row integrates to one, with paired outcomes and loss p. In the middle row the last entry exceeds or equals 3l/2 because the difference is (3−t/(t−p))(g−l)≥0. Pooling at fixed s gives l on s and its diagonal. For each neighbor the sum across the four patterns is a+l+(3g−l−a)+g=4g. This recovers W_s pointwise. When one wing varies, the alternative selection swaps the first and third entries and the second and fourth. When both vary the reset averages l and g. Hence on flexible records the reset density dominates the actual law on matching parity, with the reverse inequality outside. Constant records have zero cost and matching mass p. This saturates the event bound, even after integration into sectors. Full hidden support at this optimum is not claimed. Mixing in any positive fraction of baseline gives all finite cells positive and approaches the bound.

The resulting extra minimum (6√2−7)/16 is a cost of the specified source law even when all outcome tables match. In contrast, the original three-output matching family has D=3(√2−1)/8 throughout. Its parity term cancels under subtraction of the selector average. On flexible records the two possible W profiles enter equally and have mutual TV √2−1. Under reset and pooling by the new setting the old setting parity contrast retains a factor 1/4 (each wing reuses the same channel with probability 1/2). The parity perturbation averages away. Thus S becomes 2+(√2−1)/2. A nonzero CHSH excess alone does not identify the source law. None of these minima is a universal cost of superdeterminism.
