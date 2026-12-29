# Adverse check continued

This resolves and supersedes the last proposed question in A5. No factorization search is needed. The obstruction in E:T3 applies to conditional independence given R and source, even without postulating late flips.

For K raw records, condition on the source atom (or angle) as well as R. Let X and Y be the indicators that each selected setting bit agrees with the corresponding bit of L. The losing pair is X=Y=1. Let x,y be the two posterior means, π the posterior probability of loss and C=π−xy the conditional covariance. Its magnitude is unchanged under reversing one bit. Adjacent odds imply x,y≥η=1/(1+k), even after averaging over the other selector. The inverse-channel numerator for loss from A5 at this point equals

    k²π − k(x+y−2π) + 1−x−y+π
      = ((1+k)x−1)((1+k)y−1) + (1+k)² C.

The product is nonnegative. Under independence C=0, recovering exactly the necessary K inequality used against independent flips. Equivalently a product posterior with both marginals in [η,1−η] is a mixture of the four products with endpoint marginals. The converse need not hold. In particular limiting the marginal fairness of each selector will not supply the needed joint weights.

More generally set γ=E[max(0,−C) | K], averaging over K raw records and their source distributions. Averaging the numerator gives k²p−k(1−p−d)+d where d is the mean K diagonal. Hence

    d ≥ k/(1+k)−kp−(1+k)γ,
    γ ≥ [(2+k)/(1+k)−(6+k)p]/(1+k).

The second line uses d≤4p−2[1/(1+k)−p] from J and the pool as in A5. At k=11/5 the mean negative part must reach at least 0.03488681339. This is a necessary bound, with no assertion of sharpness. For the 8-state witness in T2 the K posterior in relative order is (p,kp,kp,1−(1+2k)p). The columns sum to one over the four equally likely selections and opposite signs split equally. Thus γ=((1+k)p)²−p=0.07316667092. Strict positivity of all sector weights in the control does not remove this dependence. Everything here concerns hidden variables, with no empirical estimate of γ.

Next test, only under fresh authority, at k=11/5 impose γ≤0.05 on the same eight source states. A verified nonnegative 64 by 8 table with the stated pools, all four cells per record, both odds directions and γ≤0.05 would retain discrimination under this further limit. A rigorous lower bound above 0.05 would exclude both models there. Use raw posterior weights for each K record and sector, dividing by their column sum before computing covariance and weighting back by that sum divided by four. Zero-sum columns contribute zero. Avoid symmetrization without proof since covariance is nonlinear.
