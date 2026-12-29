import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

noncomputable section
open MeasureTheory Filter
namespace Pilot.DensityTV

variable {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω)

/-- The paper's half-L1 convention, for densities with a common reference measure. -/
def tv (p q : Ω → ℝ) : ℝ := (1 / 2) * ∫ x, |p x - q x| ∂μ

theorem tv_nonneg (p q : Ω → ℝ) : 0 ≤ tv μ p q := by
  unfold tv
  exact mul_nonneg (by norm_num) (integral_nonneg (fun x => abs_nonneg _))

theorem bounded_mul_integrable {p f : Ω → ℝ} (hp : Integrable p μ)
    (hf : AEStronglyMeasurable f μ) (hbound : ∀ᵐ x ∂μ, |f x| ≤ 1) :
    Integrable (fun x => f x * p x) μ := by
  apply hp.norm.mono' (hf.mul hp.aestronglyMeasurable)
  filter_upwards [hbound] with x hx
  simpa only [Real.norm_eq_abs, Pi.mul_apply, abs_mul, one_mul] using
    (mul_le_mul_of_nonneg_right hx (abs_nonneg (p x)))

/-- Every bounded observable contracts density L1 distance, with the exact factor two. -/
theorem expectation_sub_le_two_tv {p q f : Ω → ℝ}
    (hp : Integrable p μ) (hq : Integrable q μ)
    (hf : AEStronglyMeasurable f μ) (hbound : ∀ᵐ x ∂μ, |f x| ≤ 1) :
    |(∫ x, f x * p x ∂μ) - (∫ x, f x * q x ∂μ)| ≤ 2 * tv μ p q := by
  have hfp := bounded_mul_integrable μ hp hf hbound
  have hfq := bounded_mul_integrable μ hq hf hbound
  have hfd := bounded_mul_integrable μ (hp.sub hq) hf hbound
  calc
    |(∫ x, f x * p x ∂μ) - (∫ x, f x * q x ∂μ)| =
        |∫ x, f x * (p x - q x) ∂μ| := by
      rw [← integral_sub hfp hfq]
      congr 1
      apply integral_congr_ae
      filter_upwards [] with x
      ring
    _ ≤ ∫ x, |f x * (p x - q x)| ∂μ := abs_integral_le_integral_abs
    _ ≤ ∫ x, |p x - q x| ∂μ := by
      apply integral_mono_ae hfd.abs (hp.sub hq).abs
      filter_upwards [hbound] with x hx
      simpa only [Pi.sub_apply, abs_mul, one_mul] using
        (mul_le_mul_of_nonneg_right hx (abs_nonneg (p x - q x)))
    _ = 2 * tv μ p q := by unfold tv; ring

/-- For equal-mass integrable densities, event probabilities contract half-L1 TV. -/
theorem event_sub_le_tv {p q : Ω → ℝ} (hp : Integrable p μ) (hq : Integrable q μ)
    (hmass : (∫ x, p x ∂μ) = ∫ x, q x ∂μ) {s : Set Ω} (hs : MeasurableSet s) :
    |(∫ x in s, p x ∂μ) - (∫ x in s, q x ∂μ)| ≤ tv μ p q := by
  have hd : Integrable (fun x => p x - q x) μ := hp.sub hq
  have hzero : (∫ x, p x - q x ∂μ) = 0 := by rw [integral_sub hp hq, hmass, sub_self]
  have hsplit := integral_add_compl hs hd
  rw [hzero] at hsplit
  have hcompl : (∫ x in sᶜ, p x - q x ∂μ) = -(∫ x in s, p x - q x ∂μ) := by linarith
  have ha : |∫ x in s, p x - q x ∂μ| ≤ ∫ x in s, |p x - q x| ∂μ :=
    abs_integral_le_integral_abs
  have hb : |∫ x in sᶜ, p x - q x ∂μ| ≤ ∫ x in sᶜ, |p x - q x| ∂μ :=
    abs_integral_le_integral_abs
  rw [hcompl, abs_neg] at hb
  have hsplit_abs := integral_add_compl hs hd.abs
  rw [← integral_sub hp.integrableOn hq.integrableOn]
  unfold tv
  linarith

open scoped BigOperators

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Probability mass assigned to a finite measurable cell. -/
def cellMass (g : Ω → ι) (p : Ω → ℝ) (i : ι) : ℝ :=
  ∫ x in {x | g x = i}, p x ∂μ

/-- Finite projection preserves total mass, proved by integration of the partition. -/
theorem sum_cellMass (g : Ω → ι) {p : Ω → ℝ} (hp : Integrable p μ)
    (hg : ∀ i, MeasurableSet {x | g x = i}) :
    (∑ i, cellMass μ g p i) = ∫ x, p x ∂μ := by
  classical
  have hi (i : ι) : Integrable (Set.indicator {x | g x = i} p) μ := hp.indicator (hg i)
  calc
    (∑ i, cellMass μ g p i) =
        ∑ i, ∫ x, Set.indicator {x | g x = i} p x ∂μ := by
      apply Finset.sum_congr rfl
      intro i _
      exact (integral_indicator (hg i)).symm
    _ = ∫ x, ∑ i, Set.indicator {x | g x = i} p x ∂μ :=
      (integral_finsetSum Finset.univ (fun i _ => hi i)).symm
    _ = ∫ x, p x ∂μ := by
      apply integral_congr_ae
      filter_upwards [] with x
      simp [Set.indicator_apply]

omit [Fintype ι] [DecidableEq ι] in
theorem cellMass_sub (g : Ω → ι) {p q : Ω → ℝ}
    (hp : Integrable p μ) (hq : Integrable q μ) (i : ι) :
    cellMass μ g (fun x => p x - q x) i = cellMass μ g p i - cellMass μ g q i := by
  exact integral_sub hp.integrableOn hq.integrableOn

omit [Fintype ι] [DecidableEq ι] in
theorem abs_cellMass_sub_le (g : Ω → ι) {p q : Ω → ℝ}
    (hp : Integrable p μ) (hq : Integrable q μ) (i : ι) :
    |cellMass μ g p i - cellMass μ g q i| ≤
      cellMass μ g (fun x => |p x - q x|) i := by
  rw [← cellMass_sub μ g hp hq i]
  exact abs_integral_le_integral_abs

/-- The finite half-L1 distance is bounded by the continuum half-L1 distance. -/
theorem finite_projection_tv_le (g : Ω → ι) {p q : Ω → ℝ}
    (hp : Integrable p μ) (hq : Integrable q μ)
    (hg : ∀ i, MeasurableSet {x | g x = i}) :
    (1 / 2 : ℝ) * ∑ i, |cellMass μ g p i - cellMass μ g q i| ≤ tv μ p q := by
  have hsum : (∑ i, |cellMass μ g p i - cellMass μ g q i|) ≤
      ∑ i, cellMass μ g (fun x => |p x - q x|) i :=
    Finset.sum_le_sum (fun i _ => abs_cellMass_sub_le μ g hp hq i)
  calc
    (1 / 2 : ℝ) * ∑ i, |cellMass μ g p i - cellMass μ g q i| ≤
        (1 / 2 : ℝ) * ∑ i, cellMass μ g (fun x => |p x - q x|) i :=
      mul_le_mul_of_nonneg_left hsum (by norm_num)
    _ = tv μ p q := by
      have habs : Integrable (fun x => |p x - q x|) μ := by
        simpa only [Pi.sub_apply] using (hp.sub hq).abs
      rw [sum_cellMass μ g habs hg]
      rfl

omit [Fintype ι] [DecidableEq ι] in
theorem cellMass_nonneg (g : Ω → ι) {p : Ω → ℝ}
    (hp : ∀ᵐ x ∂μ, 0 ≤ p x) (i : ι) : 0 ≤ cellMass μ g p i := by
  exact integral_nonneg_of_ae (ae_restrict_of_ae hp)

/-- An actual density projects to a normalized nonnegative finite vector. -/
theorem finite_probability (g : Ω → ι) {p : Ω → ℝ} (hp : Integrable p μ)
    (hnonneg : ∀ᵐ x ∂μ, 0 ≤ p x) (hmass : (∫ x, p x ∂μ) = 1)
    (hg : ∀ i, MeasurableSet {x | g x = i}) :
    (∀ i, 0 ≤ cellMass μ g p i) ∧ (∑ i, cellMass μ g p i) = 1 := by
  constructor
  · exact cellMass_nonneg μ g hnonneg
  · rw [sum_cellMass μ g hp hg, hmass]

end Pilot.DensityTV

#print axioms Pilot.DensityTV.tv_nonneg
#print axioms Pilot.DensityTV.bounded_mul_integrable
#print axioms Pilot.DensityTV.expectation_sub_le_two_tv
#print axioms Pilot.DensityTV.event_sub_le_tv
#print axioms Pilot.DensityTV.sum_cellMass
#print axioms Pilot.DensityTV.cellMass_sub
#print axioms Pilot.DensityTV.abs_cellMass_sub_le
#print axioms Pilot.DensityTV.finite_projection_tv_le
#print axioms Pilot.DensityTV.cellMass_nonneg
#print axioms Pilot.DensityTV.finite_probability
