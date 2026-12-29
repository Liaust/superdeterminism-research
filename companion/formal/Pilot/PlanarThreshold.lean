import Pilot.ContinuousBell
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic

noncomputable section
open MeasureTheory Filter
namespace Pilot.PlanarThreshold

/-- The fundamental interval for the paper's hidden angle, with Lebesgue reference measure. -/
def hiddenMeasure : Measure ℝ := volume.restrict (Set.Ico 0 Real.pi)

/-- A fixed deterministic local threshold response with the +1 convention at ties. -/
def response (a c : ℝ) : ℝ := if 0 ≤ Real.cos (2 * (c-a)) then 1 else -1

theorem measurable_response (a : ℝ) : Measurable (response a) := by
  have hc : Continuous (fun c : ℝ => Real.cos (2 * (c-a))) :=
    Real.continuous_cos.comp (continuous_const.mul (continuous_id.sub continuous_const))
  exact Measurable.ite (measurableSet_le measurable_const hc.measurable)
    measurable_const measurable_const

theorem response_aestronglyMeasurable (a : ℝ) (μ : Measure ℝ) :
    AEStronglyMeasurable (response a) μ := (measurable_response a).aestronglyMeasurable

theorem abs_response (a c : ℝ) : |response a c| = 1 := by
  unfold response
  split_ifs <;> norm_num

theorem response_bounded (a : ℝ) (μ : Measure ℝ) :
    ∀ᵐ c ∂μ, |response a c| ≤ 1 := by
  filter_upwards [] with c
  rw [abs_response]

theorem response_sign (a c : ℝ) : response a c = -1 ∨ response a c = 1 := by
  unfold response
  split_ifs <;> simp

/-- Analyzer angles are pi-periodic, matching the physical setting quotient. -/
theorem response_setting_periodic (a c : ℝ) : response (a + Real.pi) c = response a c := by
  unfold response
  have he : 2 * (c - (a + Real.pi)) = 2 * (c-a) - 2 * Real.pi := by ring
  rw [he, Real.cos_sub_two_pi]

/-- The chosen response descends from the hidden angle's pi-periodic representation. -/
theorem response_hidden_periodic (a c : ℝ) : response a (c + Real.pi) = response a c := by
  unfold response
  have he : 2 * (c + Real.pi - a) = 2 * (c-a) + 2 * Real.pi := by ring
  rw [he, Real.cos_add_two_pi]

/-- The concrete continuum threshold model. The hypotheses concern the actual
    Lebesgue densities, with no Bell inequality or expectation-error premise. -/
def planarModel (ρ : ℝ → ℝ → ℝ → ℝ)
    (hInt : ∀ a b, Integrable (ρ a b) hiddenMeasure)
    (hNonneg : ∀ a b, ∀ᵐ c ∂hiddenMeasure, 0 ≤ ρ a b c)
    (hMass : ∀ a b, (∫ c, ρ a b c ∂hiddenMeasure) = 1) :
    ContinuousBell.Model hiddenMeasure where
  density := ρ
  integrable_density := hInt
  nonnegative_density := hNonneg
  normalized_density := hMass
  alice := response
  bob := response
  measurable_alice := fun a => response_aestronglyMeasurable a hiddenMeasure
  measurable_bob := fun b => response_aestronglyMeasurable b hiddenMeasure
  bounded_alice := fun a => response_bounded a hiddenMeasure
  bounded_bob := fun b => response_bounded b hiddenMeasure

/-- The generic model's correlation is the physical interval integral. -/
theorem planarModel_correlation (ρ : ℝ → ℝ → ℝ → ℝ)
    (hInt : ∀ a b, Integrable (ρ a b) hiddenMeasure)
    (hNonneg : ∀ a b, ∀ᵐ c ∂hiddenMeasure, 0 ≤ ρ a b c)
    (hMass : ∀ a b, (∫ c, ρ a b c ∂hiddenMeasure) = 1) (a b : ℝ) :
    (planarModel ρ hInt hNonneg hMass).correlation a b =
      ∫ c in Set.Ico 0 Real.pi, response a c * response b c * ρ a b c := rfl

end Pilot.PlanarThreshold
