import Hour.SampledProjection
import Mathlib.Data.Fintype.BigOperators

noncomputable section
open MeasureTheory Filter Set
open scoped BigOperators
namespace Hour.UniformBins

def cell (h : ℝ) (i : ℕ) : Set ℝ := Ico ((i : ℝ) * h) (((i : ℝ) + 1) * h)

theorem cell_order {h : ℝ} (hh : 0 ≤ h) (i : ℕ) :
    (i : ℝ) * h ≤ ((i : ℝ) + 1) * h := by nlinarith

theorem cell_subset {n : ℕ} {h : ℝ} (hh : 0 ≤ h) {i : ℕ} (hi : i < n) :
    cell h i ⊆ Ico 0 ((n : ℝ) * h) := by
  intro x hx
  have hi' : (i : ℝ) + 1 ≤ n := by exact_mod_cast hi
  have h0 : 0 ≤ (i : ℝ) * h := mul_nonneg (Nat.cast_nonneg _) hh
  exact ⟨h0.trans hx.1, hx.2.trans_le (mul_le_mul_of_nonneg_right hi' hh)⟩

/-- Actual interval bin masses. For nonnegative h these are unoriented cell integrals. -/
def binMass {n : ℕ} (h : ℝ) (p : ℝ → ℝ) (i : Fin n) : ℝ :=
  ∫ x in (i : ℝ) * h..((i : ℝ) + 1) * h, p x

theorem binMass_eq_cell {n : ℕ} {h : ℝ} (hh : 0 ≤ h) (p : ℝ → ℝ) (i : Fin n) :
    binMass h p i = ∫ x in cell h i, p x := by
  rw [binMass, intervalIntegral.integral_of_le (cell_order hh i)]
  exact (integral_Ico_eq_integral_Ioc).symm

theorem integrable_cell {n : ℕ} {h : ℝ} (hh : 0 ≤ h) {p : ℝ → ℝ}
    (hp : IntegrableOn p (Ico 0 ((n : ℝ) * h))) {i : ℕ} (hi : i < n) :
    IntervalIntegrable p volume ((i : ℝ) * h) (((i : ℝ) + 1) * h) := by
  apply (intervalIntegrable_iff_integrableOn_Ico_of_le (cell_order hh i)).2
  exact hp.mono_set (cell_subset hh hi)

/-- Exact mass preservation for the actual equal-width interval partition. -/
theorem sum_binMass {n : ℕ} {h : ℝ} (hh : 0 ≤ h) {p : ℝ → ℝ}
    (hp : IntegrableOn p (Ico 0 ((n : ℝ) * h))) :
    (∑ i : Fin n, binMass h p i) = ∫ x in Ico 0 ((n : ℝ) * h), p x := by
  have hi (k : ℕ) (hk : k < n) :
      IntervalIntegrable p volume ((k : ℝ) * h) (((k+1 : ℕ) : ℝ) * h) := by
    simpa only [Nat.cast_add, Nat.cast_one] using integrable_cell hh hp hk
  have hs := intervalIntegral.sum_integral_adjacent_intervals
    (a := fun k : ℕ => (k : ℝ) * h) hi
  have hnh : 0 ≤ (n : ℝ) * h := mul_nonneg (Nat.cast_nonneg _) hh
  simp only [Nat.cast_zero, zero_mul, Nat.cast_add, Nat.cast_one] at hs
  rw [intervalIntegral.integral_of_le hnh, ← integral_Ico_eq_integral_Ioc] at hs
  unfold binMass
  rw [Fin.sum_univ_eq_sum_range
    (fun i : ℕ => ∫ x in (i : ℝ)*h..((i : ℝ)+1)*h, p x) n]
  exact hs

/-- Binning an actual density difference contracts its half-L1 norm. -/
theorem binMass_tv_le {n : ℕ} {h : ℝ} (hh : 0 ≤ h) {p q : ℝ → ℝ}
    (hp : IntegrableOn p (Ico 0 ((n : ℝ) * h)))
    (hq : IntegrableOn q (Ico 0 ((n : ℝ) * h))) :
    (1 / 2 : ℝ) * ∑ i : Fin n, |binMass h p i - binMass h q i| ≤
      Pilot.DensityTV.tv (volume.restrict (Ico 0 ((n : ℝ) * h))) p q := by
  have hpoint (i : Fin n) : |binMass h p i - binMass h q i| ≤
      binMass h (fun x => |p x - q x|) i := by
    unfold binMass
    rw [← intervalIntegral.integral_sub (integrable_cell hh hp i.isLt)
      (integrable_cell hh hq i.isLt)]
    exact intervalIntegral.abs_integral_le_integral_abs (cell_order hh i)
  have hs := Finset.sum_le_sum (fun i (_ : i ∈ Finset.univ) => hpoint i)
  have habs : IntegrableOn (fun x => |p x - q x|) (Ico 0 ((n : ℝ) * h)) :=
    (hp.sub hq).abs
  rw [sum_binMass hh habs] at hs
  exact mul_le_mul_of_nonneg_left hs (by norm_num)

theorem cell_restrict_eq {n : ℕ} {h : ℝ} (hh : 0 ≤ h) (i : Fin n) :
    (volume.restrict (Ico 0 ((n : ℝ)*h))).restrict (cell h i) =
      volume.restrict (cell h i) := by
  rw [Measure.restrict_restrict (show MeasurableSet (cell h i) from measurableSet_Ico)]
  congr 1
  exact inter_eq_left.mpr (cell_subset hh i.isLt)

/-- The normalized hidden density gives genuine nonnegative bin probabilities. -/
theorem binMass_nonneg {n : ℕ} {h : ℝ} (hh : 0 ≤ h) {p : ℝ → ℝ}
    (hp : ∀ᵐ x ∂volume.restrict (Ico 0 ((n : ℝ)*h)), 0 ≤ p x) (i : Fin n) :
    0 ≤ binMass h p i := by
  rw [binMass_eq_cell hh]
  have h := ae_restrict_of_ae (s := cell h i) hp
  rw [cell_restrict_eq hh i] at h
  exact integral_nonneg_of_ae h

theorem binMass_congr_ae {n : ℕ} {h : ℝ} (hh : 0 ≤ h) {p q : ℝ → ℝ}
    (hpq : p =ᵐ[volume.restrict (Ico 0 ((n : ℝ)*h))] q) (i : Fin n) :
    binMass h p i = binMass h q i := by
  simp_rw [binMass_eq_cell hh]
  have heq := ae_restrict_of_ae (s := cell h i) hpq
  rw [cell_restrict_eq hh i] at heq
  exact integral_congr_ae heq

variable {T : Type*} [MeasurableSpace T] {ν : Measure T} [SFinite ν]

/-- Actual density averaging commutes with each actual equal-interval bin. -/
theorem average_binMass {n : ℕ} {h : ℝ} (hh : 0 ≤ h) {ρ : T → ℝ → ℝ}
    (hJoint : Integrable (Function.uncurry ρ)
      (ν.prod (volume.restrict (Ico 0 ((n : ℝ)*h))))) (i : Fin n) :
    (∫ t, binMass h (ρ t) i ∂ν) = binMass h (fun x => ∫ t, ρ t x ∂ν) i := by
  have hj := SampledProjection.joint_integrable_restrict_hidden hJoint (cell h i)
  rw [cell_restrict_eq hh i] at hj
  simp_rw [binMass_eq_cell hh]
  exact integral_integral_swap hj

/-- Pairwise independence supplies the exact continuum bin marginal h. -/
theorem average_binMass_of_marginal {n : ℕ} {h : ℝ} (hh : 0 ≤ h) {ρ : T → ℝ → ℝ}
    (hJoint : Integrable (Function.uncurry ρ)
      (ν.prod (volume.restrict (Ico 0 ((n : ℝ)*h)))))
    (hMarginal : ∀ᵐ x ∂volume.restrict (Ico 0 ((n : ℝ)*h)),
      (∫ t, ρ t x ∂ν) = 1) (i : Fin n) :
    (∫ t, binMass h (ρ t) i ∂ν) = h := by
  rw [average_binMass hh hJoint i, binMass_eq_cell hh]
  have hm := ae_restrict_of_ae (s := cell h i) hMarginal
  rw [cell_restrict_eq hh i] at hm
  calc
    (∫ x in cell h i, ∫ t, ρ t x ∂ν) = ∫ x in cell h i, (1 : ℝ) :=
      integral_congr_ae hm
    _ = h := by
      simp [cell, Real.volume_real_Ico, add_mul, max_eq_left hh]

end Hour.UniformBins
