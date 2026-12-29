import Pilot.DensityTV
import Mathlib.Data.Fintype.BigOperators

noncomputable section
open MeasureTheory Filter
open scoped BigOperators
namespace Hour.DensityMixture

variable {Ω κ : Type*} [MeasurableSpace Ω] [Fintype κ]
variable (μ : Measure Ω)

/-- A finite weighted average of actual densities over one reference measure. -/
def mixture (w : κ → ℝ) (p : κ → Ω → ℝ) (x : Ω) : ℝ := ∑ i, w i * p i x

theorem integrable_mixture (w : κ → ℝ) (p : κ → Ω → ℝ)
    (hp : ∀ i, Integrable (p i) μ) : Integrable (mixture w p) μ := by
  exact integrable_finsetSum Finset.univ (fun i _ => (hp i).const_mul (w i))

/-- Finite averaging commutes with the actual Bochner integral. -/
theorem integral_mixture (w : κ → ℝ) (p : κ → Ω → ℝ)
    (hp : ∀ i, Integrable (p i) μ) :
    (∫ x, mixture w p x ∂μ) = ∑ i, w i * ∫ x, p i x ∂μ := by
  unfold mixture
  rw [integral_finsetSum Finset.univ (fun i _ => (hp i).const_mul (w i))]
  simp only [integral_const_mul]

theorem nonnegative_mixture (w : κ → ℝ) (p : κ → Ω → ℝ)
    (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, ∀ᵐ x ∂μ, 0 ≤ p i x) :
    ∀ᵐ x ∂μ, 0 ≤ mixture w p x := by
  have hall : ∀ᵐ x ∂μ, ∀ i, 0 ≤ p i x := ae_all_iff.mpr hp
  filter_upwards [hall] with x hx
  exact Finset.sum_nonneg (fun i _ => mul_nonneg (hw i) (hx i))

theorem normalized_mixture (w : κ → ℝ) (p : κ → Ω → ℝ)
    (hwsum : (∑ i, w i) = 1) (hp : ∀ i, Integrable (p i) μ)
    (hmass : ∀ i, (∫ x, p i x ∂μ) = 1) :
    (∫ x, mixture w p x ∂μ) = 1 := by
  rw [integral_mixture μ w p hp]
  simpa only [hmass, mul_one] using hwsum

/-- Every event probability of the mixture is the weighted average of the original probabilities. -/
theorem event_mixture (w : κ → ℝ) (p : κ → Ω → ℝ)
    (hp : ∀ i, Integrable (p i) μ) (s : Set Ω) :
    (∫ x in s, mixture w p x ∂μ) = ∑ i, w i * ∫ x in s, p i x ∂μ :=
  integral_mixture (μ.restrict s) w p (fun i => (hp i).integrableOn)

/-- A common full-event law is preserved by the actual convex density average. -/
theorem event_mixture_of_common_law (w : κ → ℝ) (p : κ → Ω → ℝ)
    (hwsum : (∑ i, w i) = 1) (hp : ∀ i, Integrable (p i) μ)
    (s : Set Ω) (r : ℝ) (hlaw : ∀ i, (∫ x in s, p i x ∂μ) = r) :
    (∫ x in s, mixture w p x ∂μ) = r := by
  rw [event_mixture μ w p hp s]
  simp_rw [hlaw]
  rw [← Finset.sum_mul, hwsum, one_mul]

/-- Convexity of the genuine half-L1 density distance, proved under the integral. -/
theorem tv_mixture_le (w : κ → ℝ) (p q : κ → Ω → ℝ)
    (hw : ∀ i, 0 ≤ w i) (hp : ∀ i, Integrable (p i) μ)
    (hq : ∀ i, Integrable (q i) μ) :
    Pilot.DensityTV.tv μ (mixture w p) (mixture w q) ≤
      ∑ i, w i * Pilot.DensityTV.tv μ (p i) (q i) := by
  have hd : Integrable (fun x => |mixture w p x - mixture w q x|) μ :=
    ((integrable_mixture μ w p hp).sub (integrable_mixture μ w q hq)).abs
  have hr : Integrable (mixture w (fun i x => |p i x - q i x|)) μ :=
    integrable_mixture μ w _ (fun i => (hp i |>.sub (hq i)).abs)
  have hpoint (x : Ω) : |mixture w p x - mixture w q x| ≤
      mixture w (fun i x => |p i x - q i x|) x := by
    unfold mixture
    rw [← Finset.sum_sub_distrib]
    calc
      |∑ i, (w i * p i x - w i * q i x)| ≤ ∑ i, |w i * p i x - w i * q i x| :=
        Finset.abs_sum_le_sum_abs _ _
      _ = ∑ i, w i * |p i x - q i x| := by
        apply Finset.sum_congr rfl
        intro i _
        rw [← mul_sub, abs_mul, abs_of_nonneg (hw i)]
  unfold Pilot.DensityTV.tv
  calc
    (1 / 2 : ℝ) * ∫ x, |mixture w p x - mixture w q x| ∂μ ≤
        (1 / 2 : ℝ) * ∫ x, mixture w (fun i x => |p i x - q i x|) x ∂μ :=
      mul_le_mul_of_nonneg_left (integral_mono hd hr hpoint) (by norm_num)
    _ = (1 / 2 : ℝ) * ∑ i, w i * ∫ x, |p i x - q i x| ∂μ := by
      rw [integral_mixture μ w (fun i x => |p i x - q i x|) (fun i => (hp i |>.sub (hq i)).abs)]
    _ = ∑ i, w i * ((1 / 2 : ℝ) * ∫ x, |p i x - q i x| ∂μ) := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro i _
      ring

/-- A uniform diameter or sensitivity budget survives finite normalized averaging. -/
theorem tv_mixture_budget (w : κ → ℝ) (p q : κ → Ω → ℝ)
    (hw : ∀ i, 0 ≤ w i) (hwsum : (∑ i, w i) = 1)
    (hp : ∀ i, Integrable (p i) μ) (hq : ∀ i, Integrable (q i) μ)
    (B : ℝ) (hB : ∀ i, Pilot.DensityTV.tv μ (p i) (q i) ≤ B) :
    Pilot.DensityTV.tv μ (mixture w p) (mixture w q) ≤ B := by
  calc
    Pilot.DensityTV.tv μ (mixture w p) (mixture w q) ≤
        ∑ i, w i * Pilot.DensityTV.tv μ (p i) (q i) := tv_mixture_le μ w p q hw hp hq
    _ ≤ ∑ i, w i * B := Finset.sum_le_sum (fun i _ => mul_le_mul_of_nonneg_left (hB i) (hw i))
    _ = B := by rw [← Finset.sum_mul, hwsum, one_mul]

end Hour.DensityMixture

#print axioms Hour.DensityMixture.integrable_mixture
#print axioms Hour.DensityMixture.integral_mixture
#print axioms Hour.DensityMixture.nonnegative_mixture
#print axioms Hour.DensityMixture.normalized_mixture
#print axioms Hour.DensityMixture.event_mixture
#print axioms Hour.DensityMixture.event_mixture_of_common_law
#print axioms Hour.DensityMixture.tv_mixture_le
#print axioms Hour.DensityMixture.tv_mixture_budget
