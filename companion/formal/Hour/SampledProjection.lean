import Pilot.ContinuousBell
import Mathlib.MeasureTheory.Integral.Prod

noncomputable section
open MeasureTheory Filter
open scoped BigOperators
namespace Hour.SampledProjection

variable {Ω T ι : Type*} [MeasurableSpace Ω] [MeasurableSpace T]
variable {μ : Measure Ω} {ν : Measure T}

/-- Joint integrability follows from joint measurability and normalized positive slices.
    No additional integrability of the average is assumed. -/
theorem joint_integrable_of_normalized [SFinite μ] [IsFiniteMeasure ν]
    (ρ : T → Ω → ℝ)
    (hMeas : AEStronglyMeasurable (Function.uncurry ρ) (ν.prod μ))
    (hInt : ∀ t, Integrable (ρ t) μ)
    (hPos : ∀ t, ∀ᵐ x ∂μ, 0 ≤ ρ t x)
    (hMass : ∀ t, (∫ x, ρ t x ∂μ) = 1) :
    Integrable (Function.uncurry ρ) (ν.prod μ) := by
  apply (integrable_prod_iff hMeas).2
  constructor
  · exact Filter.Eventually.of_forall hInt
  · have heq : (fun t => ∫ x, ‖ρ t x‖ ∂μ) = fun _ => (1 : ℝ) := by
      funext t
      calc
        (∫ x, ‖ρ t x‖ ∂μ) = ∫ x, ρ t x ∂μ := by
          apply integral_congr_ae
          filter_upwards [hPos t] with x hx
          simp [Real.norm_eq_abs, abs_of_nonneg hx]
        _ = 1 := hMass t
    change Integrable (fun t => ∫ x, ‖ρ t x‖ ∂μ) ν
    rw [heq]
    exact integrable_const 1

theorem joint_integrable_restrict_hidden [SFinite μ] [SFinite ν]
    {ρ : T → Ω → ℝ} (hInt : Integrable (Function.uncurry ρ) (ν.prod μ))
    (s : Set Ω) : Integrable (Function.uncurry ρ) (ν.prod (μ.restrict s)) := by
  have heq : ν.prod (μ.restrict s) = (ν.prod μ).restrict (Set.univ ×ˢ s) := by
    simpa using (Measure.prod_restrict (μ := ν) (ν := μ) Set.univ s)
  rw [heq]
  exact hInt.integrableOn

/-- The average of actual finite-cell probabilities is the finite projection of
    the continuum marginal. This is the Fubini step behind the paper's uniform average. -/
theorem average_cellMass [SFinite μ] [SFinite ν]
    (g : Ω → ι) {ρ : T → Ω → ℝ}
    (hInt : Integrable (Function.uncurry ρ) (ν.prod μ)) (i : ι) :
    (∫ t, Pilot.DensityTV.cellMass μ g (ρ t) i ∂ν) =
      Pilot.DensityTV.cellMass μ g (fun x => ∫ t, ρ t x ∂ν) i := by
  exact integral_integral_swap (joint_integrable_restrict_hidden hInt {x | g x = i})

theorem cellMass_integrable_settings [SFinite μ] [SFinite ν]
    (g : Ω → ι) {ρ : T → Ω → ℝ}
    (hInt : Integrable (Function.uncurry ρ) (ν.prod μ)) (i : ι) :
    Integrable (fun t => Pilot.DensityTV.cellMass μ g (ρ t) i) ν :=
  (joint_integrable_restrict_hidden hInt {x | g x = i}).integral_prod_left

/-- A continuum marginal identity is transferred to each actual bin integral. -/
theorem average_cellMass_of_marginal [SFinite μ] [SFinite ν]
    (g : Ω → ι) {ρ : T → Ω → ℝ} {r : Ω → ℝ}
    (hInt : Integrable (Function.uncurry ρ) (ν.prod μ))
    (hMarginal : ∀ᵐ x ∂μ, (∫ t, ρ t x ∂ν) = r x) (i : ι) :
    (∫ t, Pilot.DensityTV.cellMass μ g (ρ t) i ∂ν) =
      Pilot.DensityTV.cellMass μ g r i := by
  rw [average_cellMass g hInt i]
  exact integral_congr_ae (ae_restrict_of_ae hMarginal)

variable [Fintype ι] [DecidableEq ι]

/-- Finite laws obtained from the model's actual conditional densities. -/
def binLaw (M : Pilot.ContinuousBell.Model μ) (g : Ω → ι) (b : ℝ) (i : ι) : ℝ :=
  Pilot.DensityTV.cellMass μ g (M.density 0 b) i

theorem binLaw_probability (M : Pilot.ContinuousBell.Model μ) (g : Ω → ι)
    (hg : ∀ i, MeasurableSet {x | g x = i}) (b : ℝ) :
    (∀ i, 0 ≤ binLaw M g b i) ∧ (∑ i, binLaw M g b i) = 1 :=
  Pilot.DensityTV.finite_probability μ g (M.integrable_density 0 b)
    (M.nonnegative_density 0 b) (M.normalized_density 0 b) hg

/-- The physical circle sensitivity implies the real-coordinate finite-law bound
    required by nearest-cell quadrature. This is proved by actual TV contraction. -/
theorem binLaw_lipschitz (M : Pilot.ContinuousBell.Model μ) (g : Ω → ι)
    (hg : ∀ i, MeasurableSet {x | g x = i}) (L : ℝ)
    (hL : M.SensitivityAtMost L) (b b' : ℝ) :
    (1 / 2 : ℝ) * ∑ i, |binLaw M g b i - binLaw M g b' i| ≤ L * |b-b'| := by
  have hp := Pilot.DensityTV.finite_projection_tv_le μ g
    (M.integrable_density 0 b) (M.integrable_density 0 b') hg
  have hl := M.real_sensitivity_budget L hL 0 b 0 b'
  simp only [sub_self, abs_zero, zero_add] at hl
  exact hp.trans hl

omit [Fintype ι] [DecidableEq ι] in
/-- Individual event coordinates are Lipschitz with the factor-one TV convention. -/
theorem binLaw_coordinate_lipschitz (M : Pilot.ContinuousBell.Model μ) (g : Ω → ι)
    (hg : ∀ i, MeasurableSet {x | g x = i}) (L : ℝ)
    (hL : M.SensitivityAtMost L) (b b' : ℝ) (i : ι) :
    |binLaw M g b i - binLaw M g b' i| ≤ L * |b-b'| := by
  have he := Pilot.DensityTV.event_sub_le_tv μ (M.integrable_density 0 b)
    (M.integrable_density 0 b')
    ((M.normalized_density 0 b).trans (M.normalized_density 0 b').symm) (hg i)
  have hl := M.real_sensitivity_budget L hL 0 b 0 b'
  simp only [sub_self, abs_zero, zero_add] at hl
  exact he.trans hl

end Hour.SampledProjection
