/- Scalar polynomial checks for the monotone wider-class perturbation.
   The trigonometric identity, target integrals, L1 derivative correspondence,
   and continuum resource theorem are NOT formalized by these declarations. -/
module
public import PathA.FourState
public import Mathlib.Tactic.NormNum

public section
namespace PathA.MonotonePerturbation

def B (u v : ℝ) : ℝ :=
  32*v^3 - 48*v + 28 + u^2*(96*v-108)

theorem factorization (u v : ℝ) :
    B u v + 160 =
      (1-u^2)*(108-96*v) + (v+1)*(32*v^2-32*v+80) := by
  unfold B
  ring

theorem bracket_lower (u v : ℝ) (hu : u^2 ≤ 1)
    (hv0 : -1 ≤ v) (hv1 : v ≤ 1) : -160 ≤ B u v := by
  have hp : 0 ≤ (1-u^2)*(108-96*v) :=
    mul_nonneg (by linarith) (by linarith)
  have hq : 0 ≤ 32*v^2-32*v+80 := by
    nlinarith [sq_nonneg (v-(1/2 : ℝ))]
  have ht : 0 ≤ (v+1)*(32*v^2-32*v+80) :=
    mul_nonneg (by linarith) hq
  have he := factorization u v
  linarith

theorem derivative_factor_nonnegative (u v s α : ℝ)
    (hu : u^2 ≤ 1) (hv0 : -1 ≤ v) (hv1 : v ≤ 1)
    (hs0 : 0 ≤ s) (hs1 : s ≤ 1)
    (ha0 : 0 ≤ α) (ha1 : α ≤ 1/5120) :
    0 ≤ 1+32*α*s*B u v := by
  have hb := bracket_lower u v hu hv0 hv1
  have hp : 0 ≤ s*(B u v+160) := mul_nonneg hs0 (by linarith)
  have hscaled : 0 ≤ 32*s*B u v+5120 := by nlinarith
  have ha : 0 ≤ α*(32*s*B u v+5120) := mul_nonneg ha0 hscaled
  nlinarith

theorem seam_nonnegative (v : ℝ) (hv : -1 ≤ v) :
    0 ≤ 16*(v-1)^2*(v+2) := by
  exact mul_nonneg (mul_nonneg (by norm_num) (sq_nonneg (v-1))) (by linarith)

theorem exact_sensitivity_constant :
    (1-(128:ℝ)*(1/5120))/2 = 39/80 := by norm_num

theorem certified_separation_constant :
    (5071:ℝ)/10000 - 39/80 = 49/2500 := by norm_num

end PathA.MonotonePerturbation

#print axioms PathA.MonotonePerturbation.factorization
#print axioms PathA.MonotonePerturbation.bracket_lower
#print axioms PathA.MonotonePerturbation.derivative_factor_nonnegative
#print axioms PathA.MonotonePerturbation.seam_nonnegative
#print axioms PathA.MonotonePerturbation.exact_sensitivity_constant
#print axioms PathA.MonotonePerturbation.certified_separation_constant
