import Pilot.PlanarOutcomes

noncomputable section
open MeasureTheory Filter
namespace Pilot.PlanarPilot

open PlanarThreshold PlanarOutcomes

variable (ρ : ℝ → ℝ → ℝ → ℝ)
variable (hInt : ∀ a b, Integrable (ρ a b) hiddenMeasure)
variable (hNonneg : ∀ a b, ∀ᵐ c ∂hiddenMeasure, 0 ≤ ρ a b c)
variable (hMass : ∀ a b, (∫ c, ρ a b c ∂hiddenMeasure) = 1)
variable (hLaw : ExactOutcomeLaw ρ)
include hInt hNonneg hMass hLaw

/-- A known necessary diameter bound, starting from the full four-outcome law
    of the actual continuum threshold model. No finite Bell constraints are premises. -/
theorem diameter_lower (D : ℝ)
    (hD : ∀ a b a' b', DensityTV.tv hiddenMeasure (ρ a b) (ρ a' b') ≤ D) :
    (Real.sqrt 2 - 1) / 3 ≤ D := by
  exact (planarModel ρ hInt hNonneg hMass).cosine_diameter_lower
    (planarModel_exactCosine ρ hInt hNonneg hMass hLaw) D hD

/-- An entirely rational consequence of the exact square-root lower bound. -/
theorem diameter_lower_rational (D : ℝ)
    (hD : ∀ a b a' b', DensityTV.tv hiddenMeasure (ρ a b) (ρ a' b') ≤ D) :
    (2 : ℝ) / 15 ≤ D := by
  have hd := diameter_lower ρ hInt hNonneg hMass hLaw D hD
  have hs := FiniteBell.sqrt_two_ge_seven_fifths
  linarith

/-- A known necessary sensitivity bound in the physical pi-periodic sum metric. -/
theorem sensitivity_lower (L : ℝ) (hL0 : 0 ≤ L)
    (hL : ∀ a b a' b', DensityTV.tv hiddenMeasure (ρ a b) (ρ a' b') ≤
      L * (dist (a : AddCircle Real.pi) (a' : AddCircle Real.pi) +
           dist (b : AddCircle Real.pi) (b' : AddCircle Real.pi))) :
    (Real.sqrt 2 - 1) / Real.pi ≤ L := by
  exact (planarModel ρ hInt hNonneg hMass).cosine_sensitivity_lower
    (planarModel_exactCosine ρ hInt hNonneg hMass hLaw) L ⟨hL0, hL⟩

end Pilot.PlanarPilot
