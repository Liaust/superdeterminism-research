import Pilot.DensityTV
import Mathlib.Data.Fintype.BigOperators

noncomputable section
open MeasureTheory Filter
open scoped BigOperators
namespace Pilot.FiniteExpectation

variable {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω)
variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Integrability of a weighted finite projection follows from the actual density. -/
theorem weighted_projection_integrable (g : Ω → ι) {p : Ω → ℝ}
    (hp : Integrable p μ) (hg : ∀ i, MeasurableSet {x | g x = i}) (f : ι → ℝ) :
    Integrable (fun x => f (g x) * p x) μ := by
  classical
  have hi (i : ι) : Integrable (fun x => f i * Set.indicator {x | g x = i} p x) μ :=
    (hp.indicator (hg i)).const_mul (f i)
  apply (integrable_finsetSum Finset.univ (fun i _ => hi i)).congr
  filter_upwards [] with x
  simp [Set.indicator_apply]

/-- An actual weighted integral is exactly the finite weighted cell-mass sum. -/
theorem weighted_projection (g : Ω → ι) {p : Ω → ℝ}
    (hp : Integrable p μ) (hg : ∀ i, MeasurableSet {x | g x = i}) (f : ι → ℝ) :
    (∫ x, f (g x) * p x ∂μ) = ∑ i, f i * DensityTV.cellMass μ g p i := by
  classical
  have hi (i : ι) : Integrable (fun x => f i * Set.indicator {x | g x = i} p x) μ :=
    (hp.indicator (hg i)).const_mul (f i)
  calc
    (∫ x, f (g x) * p x ∂μ) =
        ∫ x, ∑ i, f i * Set.indicator {x | g x = i} p x ∂μ := by
      apply integral_congr_ae
      filter_upwards [] with x
      simp [Set.indicator_apply]
    _ = ∑ i, ∫ x, f i * Set.indicator {x | g x = i} p x ∂μ :=
      integral_finsetSum Finset.univ (fun i _ => hi i)
    _ = ∑ i, f i * DensityTV.cellMass μ g p i := by
      apply Finset.sum_congr rfl
      intro i _
      rw [integral_const_mul, integral_indicator (hg i)]
      rfl

/-- Boolean labels encode the two physical outcomes. -/
def boolSign (u : Bool) : ℝ := if u then 1 else -1

/-- The four exact outcome probabilities give the specified correlation. -/
theorem four_outcome_correlation (c : ℝ) :
    (∑ z : Bool × Bool, (boolSign z.1 * boolSign z.2) *
      ((1 + boolSign z.1 * boolSign z.2 * c) / 4)) = c := by
  simp [Fintype.sum_prod_type, boolSign]
  ring

/-- No correlation premise: it is derived from the four actual event integrals. -/
theorem correlator_from_four_outcome_law (g : Ω → Bool × Bool) {p : Ω → ℝ}
    (hp : Integrable p μ) (hg : ∀ z, MeasurableSet {x | g x = z}) (c : ℝ)
    (hlaw : ∀ z, DensityTV.cellMass μ g p z =
      (1 + boolSign z.1 * boolSign z.2 * c) / 4) :
    (∫ x, (boolSign (g x).1 * boolSign (g x).2) * p x ∂μ) = c := by
  rw [weighted_projection μ g hp hg (fun z => boolSign z.1 * boolSign z.2)]
  simp_rw [hlaw]
  exact four_outcome_correlation c

end Pilot.FiniteExpectation

#print axioms Pilot.FiniteExpectation.weighted_projection_integrable
#print axioms Pilot.FiniteExpectation.weighted_projection
#print axioms Pilot.FiniteExpectation.four_outcome_correlation
#print axioms Pilot.FiniteExpectation.correlator_from_four_outcome_law
