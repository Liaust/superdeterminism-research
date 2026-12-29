import Pilot.PlanarThreshold
import Pilot.FiniteExpectation

noncomputable section
open MeasureTheory Filter
namespace Pilot.PlanarOutcomes

open PlanarThreshold

/-- Boolean labels for the explicit positive-tie threshold response. -/
def outcome (a c : ℝ) : Bool := if 0 ≤ Real.cos (2 * (c-a)) then true else false

/-- The actual jointly observed outcome, using one local setting per response. -/
def outcomePair (a b c : ℝ) : Bool × Bool := (outcome a c, outcome b c)

theorem measurable_outcome (a : ℝ) : Measurable (outcome a) := by
  have hc : Continuous (fun c : ℝ => Real.cos (2 * (c-a))) :=
    Real.continuous_cos.comp (continuous_const.mul (continuous_id.sub continuous_const))
  exact Measurable.ite (measurableSet_le measurable_const hc.measurable)
    measurable_const measurable_const

theorem measurable_outcomePair (a b : ℝ) : Measurable (outcomePair a b) :=
  (measurable_outcome a).prodMk (measurable_outcome b)

theorem outcomePair_fibers (a b : ℝ) (z : Bool × Bool) :
    MeasurableSet {c | outcomePair a b c = z} :=
  (measurable_outcomePair a b) (measurableSet_singleton z)

theorem response_eq_boolSign (a c : ℝ) :
    response a c = FiniteExpectation.boolSign (outcome a c) := by
  unfold response outcome FiniteExpectation.boolSign
  split_ifs <;> simp_all

/-- The full four-outcome law is expressed using actual density event integrals. -/
def ExactOutcomeLaw (ρ : ℝ → ℝ → ℝ → ℝ) : Prop :=
  ∀ a b z, DensityTV.cellMass hiddenMeasure (outcomePair a b) (ρ a b) z =
    (1 + FiniteExpectation.boolSign z.1 * FiniteExpectation.boolSign z.2 *
      Real.cos (2 * (a-b))) / 4

/-- Full physical outcome probabilities imply the correlation hypothesis. -/
theorem planarModel_exactCosine (ρ : ℝ → ℝ → ℝ → ℝ)
    (hInt : ∀ a b, Integrable (ρ a b) hiddenMeasure)
    (hNonneg : ∀ a b, ∀ᵐ c ∂hiddenMeasure, 0 ≤ ρ a b c)
    (hMass : ∀ a b, (∫ c, ρ a b c ∂hiddenMeasure) = 1)
    (hLaw : ExactOutcomeLaw ρ) :
    (planarModel ρ hInt hNonneg hMass).ExactCosine := by
  intro a b
  have h := FiniteExpectation.correlator_from_four_outcome_law hiddenMeasure
    (outcomePair a b) (hInt a b) (outcomePair_fibers a b)
    (Real.cos (2 * (a-b))) (hLaw a b)
  change (∫ c, response a c * response b c * ρ a b c ∂hiddenMeasure) = _
  simpa only [outcomePair, ← response_eq_boolSign] using h

end Pilot.PlanarOutcomes
