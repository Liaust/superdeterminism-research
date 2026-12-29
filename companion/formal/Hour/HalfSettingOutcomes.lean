import Hour.HalfSettingAverage
import Pilot.PlanarOutcomes
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Complex

noncomputable section
open MeasureTheory Filter
namespace Hour.HalfSettingOutcomes
open Pilot.PlanarThreshold Pilot.PlanarOutcomes
open HalfSettingAverage

/-- Threshold ties form a countable set and therefore have Lebesgue measure zero. -/
theorem cosine_nonzero_ae (a : ℝ) :
    ∀ᵐ c ∂volume, Real.cos (2 * (c-a)) ≠ 0 := by
  have hall : ∀ᵐ c ∂volume, ∀ k : ℤ, c ≠ a + (2 * (k : ℝ) + 1) * Real.pi / 4 :=
    ae_all_iff.mpr (fun k => volume.ae_ne _)
  filter_upwards [hall] with c hc
  intro hz
  obtain ⟨k, hk⟩ := Real.cos_eq_zero_iff.mp hz
  apply hc k
  linarith

/-- The physical pi/2 setting shift flips the deterministic Boolean outcome away from null ties. -/
theorem outcome_half_shift (a : ℝ) :
    (fun c => outcome (a + Real.pi / 2) c) =ᵐ[hiddenMeasure] (fun c => !(outcome a c)) := by
  filter_upwards [ae_restrict_of_ae (s := Set.Ico 0 Real.pi) (cosine_nonzero_ae a)] with c hc
  have he : 2 * (c - (a + Real.pi / 2)) = 2 * (c-a) - Real.pi := by ring
  unfold outcome
  rw [he, Real.cos_sub_pi]
  by_cases hp : 0 ≤ Real.cos (2 * (c-a))
  · have hp' : 0 < Real.cos (2 * (c-a)) := lt_of_le_of_ne hp (Ne.symm hc)
    simp [hp, show ¬0 ≤ -Real.cos (2 * (c-a)) by linarith]
  · have hp' : Real.cos (2 * (c-a)) < 0 := lt_of_not_ge hp
    simp [hp, show 0 ≤ -Real.cos (2 * (c-a)) by linarith]

def flip (u z : Bool) : Bool := if u then !z else z

/-- The original outcome event agrees AE with the relabelled shifted event. -/
theorem outcome_event_half_shifts (a b : ℝ) (u v : Bool) (z : Bool × Bool) :
    {c | outcomePair a b c = z} =ᵐ[hiddenMeasure]
      {c | outcomePair (a + shift (Real.pi/2) u) (b + shift (Real.pi/2) v) c =
        (flip u z.1, flip v z.2)} := by
  filter_upwards [outcome_half_shift a, outcome_half_shift b] with c ha hb
  apply propext
  cases u <;> cases v <;>
    simp [outcomePair, shift, flip, ha, hb, Prod.ext_iff]

/-- Shifting settings and flipping the matching output labels preserves the target law. -/
theorem target_half_shifts (a b : ℝ) (u v : Bool) (z : Bool × Bool) :
    (1 + Pilot.FiniteExpectation.boolSign (flip u z.1) * Pilot.FiniteExpectation.boolSign (flip v z.2) *
      Real.cos (2 * ((a + shift (Real.pi/2) u) - (b + shift (Real.pi/2) v)))) / 4 =
    (1 + Pilot.FiniteExpectation.boolSign z.1 * Pilot.FiniteExpectation.boolSign z.2 *
      Real.cos (2 * (a-b))) / 4 := by
  have plus : 2 * (a + Real.pi/2 - b) = 2 * (a-b) + Real.pi := by ring
  have minus : 2 * (a - (b + Real.pi/2)) = 2 * (a-b) - Real.pi := by ring
  have both : 2 * (a + Real.pi/2 - (b + Real.pi/2)) = 2 * (a-b) := by ring
  rcases z with ⟨z₁,z₂⟩
  cases u <;> cases v <;> cases z₁ <;> cases z₂ <;>
    simp [shift, flip, Pilot.FiniteExpectation.boolSign, plus, minus,
      Real.cos_add_pi, Real.cos_sub_pi]

/-- Each shifted density still gives the same full outcome law with the original responses. -/
theorem shifted_density_full_law (ρ : ℝ → ℝ → ℝ → ℝ)
    (hLaw : ExactOutcomeLaw ρ) (a b : ℝ) (u v : Bool) (z : Bool × Bool) :
    Pilot.DensityTV.cellMass hiddenMeasure (outcomePair a b)
      (ρ (a + shift (Real.pi/2) u) (b + shift (Real.pi/2) v)) z =
    (1 + Pilot.FiniteExpectation.boolSign z.1 * Pilot.FiniteExpectation.boolSign z.2 *
      Real.cos (2 * (a-b))) / 4 := by
  unfold Pilot.DensityTV.cellMass
  rw [setIntegral_congr_set (outcome_event_half_shifts a b u v z)]
  exact (hLaw _ _ (flip u z.1, flip v z.2)).trans (target_half_shifts a b u v z)

/-- Full exact Bell probabilities survive concrete half-setting symmetrization. -/
theorem average_full_outcome_law (ρ : ℝ → ℝ → ℝ → ℝ)
    (hInt : ∀ a b, Integrable (ρ a b) hiddenMeasure) (hLaw : ExactOutcomeLaw ρ) :
    ExactOutcomeLaw (average (Real.pi/2) ρ) := by
  intro a b z
  apply DensityMixture.event_mixture_of_common_law hiddenMeasure
    (fun _ : Bool × Bool => (1 / 4 : ℝ))
    (fun uv => ρ (a + shift (Real.pi/2) uv.1) (b + shift (Real.pi/2) uv.2))
    quarter_weights_sum (fun _ => hInt _ _)
  intro uv
  exact shifted_density_full_law ρ hLaw a b uv.1 uv.2 z

end Hour.HalfSettingOutcomes

#print axioms Hour.HalfSettingOutcomes.cosine_nonzero_ae
#print axioms Hour.HalfSettingOutcomes.outcome_half_shift
#print axioms Hour.HalfSettingOutcomes.outcome_event_half_shifts
#print axioms Hour.HalfSettingOutcomes.target_half_shifts
#print axioms Hour.HalfSettingOutcomes.shifted_density_full_law
#print axioms Hour.HalfSettingOutcomes.average_full_outcome_law
