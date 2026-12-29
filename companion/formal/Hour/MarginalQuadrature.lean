import Pilot.DensityTV
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

noncomputable section
open MeasureTheory
open scoped BigOperators Interval
namespace Hour.MarginalQuadrature

/-- The exact integrated distance to a midpoint, including zero-width cells. -/
theorem integral_midpoint_distance (c h : ℝ) (hh : 0 ≤ h) :
    (∫ t in (c - h / 2)..(c + h / 2), |t - c|) = h ^ 2 / 4 := by
  have hc1 : c - h / 2 ≤ c := by linarith
  have hc2 : c ≤ c + h / 2 := by linarith
  have hint : Continuous (fun t : ℝ => |t - c|) := (continuous_id.sub continuous_const).abs
  rw [← intervalIntegral.integral_add_adjacent_intervals
    (hint.intervalIntegrable (c - h / 2) c) (hint.intervalIntegrable c (c + h / 2))]
  have left : (∫ t in (c - h / 2)..c, |t - c|) =
      (∫ t in (c - h / 2)..c, c - t) := by
    apply intervalIntegral.integral_congr
    intro t ht
    rw [Set.uIcc_of_le hc1] at ht
    change |t - c| = c - t
    rw [abs_of_nonpos (sub_nonpos.mpr ht.2)]
    ring
  have right : (∫ t in c..(c + h / 2), |t - c|) =
      (∫ t in c..(c + h / 2), t - c) := by
    apply intervalIntegral.integral_congr
    intro t ht
    rw [Set.uIcc_of_le hc2] at ht
    exact abs_of_nonneg (sub_nonneg.mpr ht.1)
  rw [left, right,
    intervalIntegral.integral_sub (f := fun _ : ℝ => c) (g := fun t : ℝ => t) (continuous_const.intervalIntegrable _ _) (continuous_id.intervalIntegrable _ _),
    intervalIntegral.integral_sub (f := fun t : ℝ => t) (g := fun _ : ℝ => c) (continuous_id.intervalIntegrable _ _) (continuous_const.intervalIntegrable _ _)]
  simp only [intervalIntegral.integral_const, integral_id, smul_eq_mul]
  ring

variable {ι : Type*} [Fintype ι]

/-- Integrating a finite signed vector contracts its L1 norm. -/
theorem sum_abs_integral_le {a b : ℝ} (hab : a ≤ b) (f : ℝ → ι → ℝ)
    (hf : ∀ i, Continuous (fun t => f t i)) :
    (∑ i, |∫ t in a..b, f t i|) ≤ ∫ t in a..b, ∑ i, |f t i| := by
  calc
    (∑ i, |∫ t in a..b, f t i|) ≤ ∑ i, ∫ t in a..b, |f t i| :=
      Finset.sum_le_sum (fun i _ => intervalIntegral.abs_integral_le_integral_abs hab)
    _ = ∫ t in a..b, ∑ i, |f t i| := by
      symm
      exact intervalIntegral.integral_finsetSum (fun i _ => (hf i).abs.intervalIntegrable a b)

/-- A genuine finite-vector midpoint quadrature bound, in the paper's half-L1 convention. -/
theorem midpoint_cell_tv_bound (Q : ℝ → ι → ℝ)
    (hQ : ∀ i, Continuous (fun t => Q t i)) (L c h : ℝ) (hh : 0 ≤ h)
    (hLip : ∀ s t, (1 / 2 : ℝ) * ∑ i, |Q s i - Q t i| ≤ L * |s - t|) :
    (1 / 2 : ℝ) * ∑ i, |(∫ t in (c - h / 2)..(c + h / 2), Q t i) - h * Q c i| ≤
      L * h ^ 2 / 4 := by
  have hab : c - h / 2 ≤ c + h / 2 := by linarith
  have hd (i : ι) : Continuous (fun t => Q t i - Q c i) := (hQ i).sub continuous_const
  have heq (i : ι) :
      (∫ t in (c - h / 2)..(c + h / 2), Q t i) - h * Q c i =
      ∫ t in (c - h / 2)..(c + h / 2), Q t i - Q c i := by
    rw [intervalIntegral.integral_sub ((hQ i).intervalIntegrable _ _) (continuous_const.intervalIntegrable _ _)]
    simp only [intervalIntegral.integral_const, smul_eq_mul]
    congr 1
    ring
  simp_rw [heq]
  calc
    (1 / 2 : ℝ) * ∑ i, |∫ t in (c - h / 2)..(c + h / 2), Q t i - Q c i| ≤
        (1 / 2 : ℝ) * ∫ t in (c - h / 2)..(c + h / 2), ∑ i, |Q t i - Q c i| :=
      mul_le_mul_of_nonneg_left (sum_abs_integral_le hab (fun t i => Q t i - Q c i) hd) (by norm_num)
    _ = ∫ t in (c - h / 2)..(c + h / 2), (1 / 2 : ℝ) * ∑ i, |Q t i - Q c i| :=
      (intervalIntegral.integral_const_mul _ _).symm
    _ ≤ ∫ t in (c - h / 2)..(c + h / 2), L * |t - c| := by
      apply intervalIntegral.integral_mono hab
      · exact (continuous_const.mul (continuous_finsetSum _ (fun i _ => (hd i).abs))).intervalIntegrable _ _
      · exact (continuous_const.mul (continuous_id.sub continuous_const).abs).intervalIntegrable _ _
      · intro t
        exact hLip t c
    _ = L * h ^ 2 / 4 := by
      rw [intervalIntegral.integral_const_mul, integral_midpoint_distance c h hh]
      ring

/-- No extra regularity assumption on a finite curve is needed: TV-Lipschitz implies
coordinate continuity. -/
theorem coordinate_continuous_of_tv_lipschitz (Q : ℝ → ι → ℝ) (L : ℝ) (hL : 0 ≤ L)
    (hLip : ∀ s t, (1 / 2 : ℝ) * ∑ i, |Q s i - Q t i| ≤ L * |s - t|) :
    ∀ i, Continuous (fun t => Q t i) := by
  classical
  intro i
  let K : NNReal := ⟨2 * L, by positivity⟩
  have hk : LipschitzWith K (fun t => Q t i) := by
    apply LipschitzWith.of_dist_le_mul
    intro s t
    have hi : |Q s i - Q t i| ≤ ∑ j, |Q s j - Q t j| :=
      Finset.single_le_sum (f := fun j => |Q s j - Q t j|) (fun j _ => abs_nonneg _) (Finset.mem_univ i)
    have hl := hLip s t
    change |Q s i - Q t i| ≤ (2 * L) * |s - t|
    linarith
  exact hk.continuous

/-- Integration over a full period is independent of the chosen seam. This proof uses
only interval splitting and translation invariance, with no circle representation assumptions. -/
theorem integral_full_period (f : ℝ → ℝ) (hf : Continuous f) (T a : ℝ)
    (hper : ∀ t, f (t + T) = f t) :
    (∫ t in a..(a + T), f t) = ∫ t in 0..T, f t := by
  have hshift : (∫ t in T..(a + T), f t) = ∫ t in 0..a, f t := by
    calc
      (∫ t in T..(a + T), f t) = ∫ t in (0 + T)..(a + T), f t := by rw [zero_add]
      _ = ∫ t in 0..a, f (t + T) := (intervalIntegral.integral_comp_add_right f T).symm
      _ = ∫ t in 0..a, f t := by simp_rw [hper]
  have hsplit₁ := intervalIntegral.integral_add_adjacent_intervals (μ := volume)
    (hf.intervalIntegrable a 0) (hf.intervalIntegrable 0 T)
  have hsplit₂ := intervalIntegral.integral_add_adjacent_intervals (μ := volume)
    (hf.intervalIntegrable a T) (hf.intervalIntegrable T (a + T))
  rw [hshift] at hsplit₂
  rw [intervalIntegral.integral_symm 0 a] at hsplit₁
  linarith

/-- L1 triangle inequality for a finite sum of signed finite vectors. -/
theorem finite_sum_tv_le {κ : Type*} [Fintype κ] (f : κ → ι → ℝ) :
    (1 / 2 : ℝ) * ∑ i, |∑ j, f j i| ≤
      ∑ j, (1 / 2 : ℝ) * ∑ i, |f j i| := by
  calc
    (1 / 2 : ℝ) * ∑ i, |∑ j, f j i| ≤
        (1 / 2 : ℝ) * ∑ i, ∑ j, |f j i| := by
      apply mul_le_mul_of_nonneg_left _ (by norm_num)
      apply Finset.sum_le_sum
      intro i _
      exact Finset.abs_sum_le_sum_abs _ _
    _ = ∑ j, (1 / 2 : ℝ) * ∑ i, |f j i| := by
      rw [Finset.sum_comm, Finset.mul_sum]

/-- Add the genuine cell-integral errors over any finite family of equal-width cells. -/
theorem midpoint_cells_tv_bound {κ : Type*} [Fintype κ]
    (Q : ℝ → ι → ℝ) (hQ : ∀ i, Continuous (fun t => Q t i))
    (center : κ → ℝ) (L h : ℝ) (hh : 0 ≤ h)
    (hLip : ∀ s t, (1 / 2 : ℝ) * ∑ i, |Q s i - Q t i| ≤ L * |s - t|) :
    (1 / 2 : ℝ) * ∑ i, |(∑ j, ∫ t in (center j - h / 2)..(center j + h / 2), Q t i) -
      h * ∑ j, Q (center j) i| ≤ Fintype.card κ * (L * h ^ 2 / 4) := by
  have heq (i : ι) :
      (∑ j, ∫ t in (center j - h / 2)..(center j + h / 2), Q t i) - h * ∑ j, Q (center j) i =
      ∑ j, ((∫ t in (center j - h / 2)..(center j + h / 2), Q t i) - h * Q (center j) i) := by
    rw [Finset.sum_sub_distrib, Finset.mul_sum]
  simp_rw [heq]
  calc
    (1 / 2 : ℝ) * ∑ i, |∑ j, ((∫ t in (center j - h / 2)..(center j + h / 2), Q t i) -
      h * Q (center j) i)| ≤
        ∑ j, (1 / 2 : ℝ) * ∑ i, |(∫ t in (center j - h / 2)..(center j + h / 2), Q t i) -
          h * Q (center j) i| := finite_sum_tv_le _
    _ ≤ ∑ _j : κ, L * h ^ 2 / 4 := by
      apply Finset.sum_le_sum
      intro j _
      exact midpoint_cell_tv_bound Q hQ L (center j) h hh hLip
    _ = Fintype.card κ * (L * h ^ 2 / 4) := by simp

/-- Adjacent midpoint cells exactly assemble to the ordinary interval integral. -/
theorem sum_midpoint_cells_integral (f : ℝ → ℝ) (hf : Continuous f) (n : ℕ) (a h : ℝ) :
    (∑ j : Fin n, ∫ t in (a + (j : ℝ) * h + h / 2 - h / 2)..
      (a + (j : ℝ) * h + h / 2 + h / 2), f t) =
      ∫ t in a..(a + n * h), f t := by
  calc
    (∑ j : Fin n, ∫ t in (a + (j : ℝ) * h + h / 2 - h / 2)..
      (a + (j : ℝ) * h + h / 2 + h / 2), f t) =
        ∑ j : Fin n, ∫ t in (a + (j : ℝ) * h)..(a + ((j : ℕ) + 1) * h), f t := by
      apply Finset.sum_congr rfl
      intro j _
      congr 1 <;> ring
    _ = ∑ j ∈ Finset.range n, ∫ t in (a + (j : ℝ) * h)..(a + (j + 1) * h), f t := by
      exact Fin.sum_univ_eq_sum_range
        (fun j : ℕ => ∫ t in (a + (j : ℝ) * h)..(a + ((j : ℝ) + 1) * h), f t) n
    _ = ∫ t in a..(a + n * h), f t := by
      simpa only [Nat.cast_zero, zero_mul, add_zero, Nat.cast_add, Nat.cast_one] using
        (intervalIntegral.sum_integral_adjacent_intervals (a := fun j : ℕ => a + (j : ℝ) * h)
          (n := n) (fun j _ => hf.intervalIntegrable _ _))

/-- Unnormalized midpoint quadrature for an actual real interval and a finite-valued curve. -/
theorem midpoint_grid_tv_bound_unnormalized (Q : ℝ → ι → ℝ)
    (hQ : ∀ i, Continuous (fun t => Q t i)) (n : ℕ) (L a h : ℝ) (hh : 0 ≤ h)
    (hLip : ∀ s t, (1 / 2 : ℝ) * ∑ i, |Q s i - Q t i| ≤ L * |s - t|) :
    (1 / 2 : ℝ) * ∑ i, |(∫ t in a..(a + n * h), Q t i) -
      h * ∑ j : Fin n, Q (a + (j : ℝ) * h + h / 2) i| ≤ n * (L * h ^ 2 / 4) := by
  have hbound := midpoint_cells_tv_bound Q hQ
    (fun j : Fin n => a + (j : ℝ) * h + h / 2) L h hh hLip
  simpa only [sum_midpoint_cells_integral _ (hQ _), Fintype.card_fin] using hbound

/-- The sharp Lh/4 normalized grid-average bound, proved from actual integrals. -/
theorem midpoint_grid_tv_bound (Q : ℝ → ι → ℝ) (n : ℕ) (hn : 0 < n)
    (L a h : ℝ) (hL : 0 ≤ L) (hh : 0 < h)
    (hLip : ∀ s t, (1 / 2 : ℝ) * ∑ i, |Q s i - Q t i| ≤ L * |s - t|) :
    (1 / 2 : ℝ) * ∑ i, |(∑ j : Fin n, Q (a + (j : ℝ) * h + h / 2) i) / n -
      (∫ t in a..(a + n * h), Q t i) / (n * h)| ≤ L * h / 4 := by
  have hnR : (0 : ℝ) < n := by exact_mod_cast hn
  have hden : (0 : ℝ) < n * h := mul_pos hnR hh
  have hQ := coordinate_continuous_of_tv_lipschitz Q L hL hLip
  have hbound := midpoint_grid_tv_bound_unnormalized Q hQ n L a h hh.le hLip
  have heq (i : ι) :
      |(∑ j : Fin n, Q (a + (j : ℝ) * h + h / 2) i) / n -
        (∫ t in a..(a + n * h), Q t i) / (n * h)| =
      |(∫ t in a..(a + n * h), Q t i) - h * ∑ j : Fin n, Q (a + (j : ℝ) * h + h / 2) i| /
        (n * h) := by
    rw [show (∑ j : Fin n, Q (a + (j : ℝ) * h + h / 2) i) / n -
        (∫ t in a..(a + n * h), Q t i) / (n * h) =
      -((∫ t in a..(a + n * h), Q t i) - h * ∑ j : Fin n, Q (a + (j : ℝ) * h + h / 2) i) /
        (n * h) by field_simp [ne_of_gt hnR, ne_of_gt hh]; ring]
    rw [abs_div, abs_neg, abs_of_pos hden]
  simp_rw [heq]
  rw [← Finset.sum_div, ← mul_div_assoc]
  apply (div_le_iff₀ hden).2
  calc
    (1 / 2 : ℝ) * ∑ i, |(∫ t in a..(a + n * h), Q t i) -
      h * ∑ j : Fin n, Q (a + (j : ℝ) * h + h / 2) i| ≤ n * (L * h ^ 2 / 4) := hbound
    _ = L * h / 4 * (n * h) := by ring

/-- A periodic grid sampled at the cell centers has the paper's Lh/4 TV error.
The seam is moved by h/2 through a proved integral identity, not an extra quadrature premise. -/
theorem periodic_grid_tv_bound (Q : ℝ → ι → ℝ) (n : ℕ) (hn : 0 < n)
    (L h : ℝ) (hL : 0 ≤ L) (hh : 0 < h)
    (hLip : ∀ s t, (1 / 2 : ℝ) * ∑ i, |Q s i - Q t i| ≤ L * |s - t|)
    (hper : ∀ i t, Q (t + n * h) i = Q t i) :
    (1 / 2 : ℝ) * ∑ i, |(∑ j : Fin n, Q ((j : ℝ) * h) i) / n -
      (∫ t in 0..(n * h), Q t i) / (n * h)| ≤ L * h / 4 := by
  have hQ := coordinate_continuous_of_tv_lipschitz Q L hL hLip
  have hbound := midpoint_grid_tv_bound Q n hn L (-h / 2) h hL hh hLip
  have hcenter (j : Fin n) : -h / 2 + (j : ℝ) * h + h / 2 = (j : ℝ) * h := by ring
  simp_rw [hcenter] at hbound
  have hperiod (i : ι) :
      (∫ t in (-h / 2)..(-h / 2 + n * h), Q t i) = ∫ t in 0..(n * h), Q t i :=
    integral_full_period (fun t => Q t i) (hQ i) (n * h) (-h / 2) (hper i)
  simpa only [hperiod] using hbound

/-- Exact continuum marginals imply the repaired finite row-sum allowance.
The assumption is an actual integral identity for the curve, not an assumed discrete row bound. -/
theorem periodic_grid_row_sum_allowance (Q : ℝ → ι → ℝ) (n : ℕ) (hn : 0 < n)
    (L h : ℝ) (hL : 0 ≤ L) (hh : 0 < h)
    (hLip : ∀ s t, (1 / 2 : ℝ) * ∑ i, |Q s i - Q t i| ≤ L * |s - t|)
    (hper : ∀ i t, Q (t + n * h) i = Q t i)
    (hmarginal : ∀ i, (∫ t in 0..(n * h), Q t i) = h) :
    (∑ i, |(∑ j : Fin n, Q ((j : ℝ) * h) i) - 1|) ≤ n * (2 * h * L) / 4 := by
  have hnR : (0 : ℝ) < n := by exact_mod_cast hn
  have hbound := periodic_grid_tv_bound Q n hn L h hL hh hLip hper
  have heq (i : ι) :
      |(∑ j : Fin n, Q ((j : ℝ) * h) i) / n -
          (∫ t in 0..(n * h), Q t i) / (n * h)| =
        |(∑ j : Fin n, Q ((j : ℝ) * h) i) - 1| / n := by
    rw [hmarginal]
    have hc : h / ((n : ℝ) * h) = 1 / n := by field_simp [ne_of_gt hnR, ne_of_gt hh]
    rw [hc, ← sub_div, abs_div, abs_of_pos hnR]
  simp_rw [heq] at hbound
  rw [← Finset.sum_div, ← mul_div_assoc] at hbound
  have hb := (div_le_iff₀ hnR).1 hbound
  nlinarith

end Hour.MarginalQuadrature

#print axioms Hour.MarginalQuadrature.integral_midpoint_distance
#print axioms Hour.MarginalQuadrature.sum_abs_integral_le
#print axioms Hour.MarginalQuadrature.midpoint_cell_tv_bound

#print axioms Hour.MarginalQuadrature.coordinate_continuous_of_tv_lipschitz
#print axioms Hour.MarginalQuadrature.integral_full_period
#print axioms Hour.MarginalQuadrature.finite_sum_tv_le
#print axioms Hour.MarginalQuadrature.midpoint_cells_tv_bound

#print axioms Hour.MarginalQuadrature.sum_midpoint_cells_integral
#print axioms Hour.MarginalQuadrature.midpoint_grid_tv_bound_unnormalized
#print axioms Hour.MarginalQuadrature.midpoint_grid_tv_bound

#print axioms Hour.MarginalQuadrature.periodic_grid_tv_bound
#print axioms Hour.MarginalQuadrature.periodic_grid_row_sum_allowance
