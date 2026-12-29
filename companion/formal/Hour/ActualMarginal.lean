import Hour.UniformBins
import Hour.MarginalQuadrature

noncomputable section
open MeasureTheory Filter Set
open scoped BigOperators
namespace Hour.ActualMarginal

/-- Lebesgue reference measure on one folded hidden/setting period. -/
def periodMeasure (n : ℕ) (h : ℝ) : Measure ℝ :=
  volume.restrict (Ico 0 ((n : ℝ)*h))

variable (n : ℕ) (h : ℝ) (ρ : ℝ → ℝ → ℝ)

/-- These are integrals of the actual hidden density over equal-width hidden bins. -/
def law (b : ℝ) (i : Fin n) : ℝ := UniformBins.binMass h (ρ b) i

theorem law_lipschitz (hh : 0 ≤ h) (L : ℝ)
    (hInt : ∀ b, Integrable (ρ b) (periodMeasure n h))
    (hLip : ∀ b b', Pilot.DensityTV.tv (periodMeasure n h) (ρ b) (ρ b') ≤ L*|b-b'|)
    (b b' : ℝ) :
    (1/2 : ℝ) * ∑ i, |law n h ρ b i - law n h ρ b' i| ≤ L*|b-b'| :=
  (UniformBins.binMass_tv_le hh (hInt b) (hInt b')).trans (hLip b b')

theorem law_periodic (hh : 0 ≤ h)
    (hPer : ∀ b, ρ (b + (n : ℝ)*h) =ᵐ[periodMeasure n h] ρ b) :
    ∀ i b, law n h ρ (b + (n : ℝ)*h) i = law n h ρ b i := by
  intro i b
  exact UniformBins.binMass_congr_ae hh (hPer b) i

/-- The actual pairwise marginal, not a discrete row-sum premise, yields the
    continuum average of every bin. Joint integrability is derived. -/
theorem law_marginal (hh : 0 ≤ h)
    (hMeas : AEStronglyMeasurable (Function.uncurry ρ)
      ((periodMeasure n h).prod (periodMeasure n h)))
    (hInt : ∀ b, Integrable (ρ b) (periodMeasure n h))
    (hPos : ∀ b, ∀ᵐ x ∂periodMeasure n h, 0 ≤ ρ b x)
    (hNorm : ∀ b, (∫ x, ρ b x ∂periodMeasure n h) = 1)
    (hMarginal : ∀ᵐ x ∂periodMeasure n h,
      (∫ b, ρ b x ∂periodMeasure n h) = 1) (i : Fin n) :
    (∫ b in 0..((n : ℝ)*h), law n h ρ b i) = h := by
  let : IsFiniteMeasure (periodMeasure n h) := by
    unfold periodMeasure
    infer_instance
  have hj := SampledProjection.joint_integrable_of_normalized ρ hMeas hInt hPos hNorm
  have hm := UniformBins.average_binMass_of_marginal hh hj hMarginal i
  change (∫ b, law n h ρ b i ∂periodMeasure n h) = h at hm
  rw [intervalIntegral.integral_of_le (mul_nonneg (Nat.cast_nonneg n) hh),
    ← integral_Ico_eq_integral_Ioc]
  exact hm

/-- The paper's sampled-row allowance, from a genuine folded density family.
    The conclusion is never an input: hidden binning, Fubini, nearest-cell
    quadrature and the periodic seam are all in the formal proof chain. -/
theorem row_sum_allowance (hn : 0 < n) (hh : 0 < h) (L : ℝ) (hL : 0 ≤ L)
    (hMeas : AEStronglyMeasurable (Function.uncurry ρ)
      ((periodMeasure n h).prod (periodMeasure n h)))
    (hInt : ∀ b, Integrable (ρ b) (periodMeasure n h))
    (hPos : ∀ b, ∀ᵐ x ∂periodMeasure n h, 0 ≤ ρ b x)
    (hNorm : ∀ b, (∫ x, ρ b x ∂periodMeasure n h) = 1)
    (hMarginal : ∀ᵐ x ∂periodMeasure n h,
      (∫ b, ρ b x ∂periodMeasure n h) = 1)
    (hPer : ∀ b, ρ (b + (n : ℝ)*h) =ᵐ[periodMeasure n h] ρ b)
    (hLip : ∀ b b', Pilot.DensityTV.tv (periodMeasure n h) (ρ b) (ρ b') ≤ L*|b-b'|) :
    (∑ i : Fin n, |(∑ j : Fin n, law n h ρ ((j : ℝ)*h) i) - 1|) ≤
      (n : ℝ) * (2*h*L) / 4 := by
  exact MarginalQuadrature.periodic_grid_row_sum_allowance (law n h ρ) n hn L h hL hh
    (law_lipschitz n h ρ hh.le L hInt hLip)
    (law_periodic n h ρ hh.le hPer)
    (law_marginal n h ρ hh.le hMeas hInt hPos hNorm hMarginal)

end Hour.ActualMarginal
