/- Finite total-variation projection and linear-certificate soundness.
   The concrete continuum-to-triangle map, the DT2 matrix instantiation,
   and pi/sine enclosure proofs are separate obligations. -/
import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp

namespace Hour.FiniteDuality

open scoped BigOperators

/-- Half-L1 total variation of two finite real arrays. -/
noncomputable def finiteTV {V : Type*} [Fintype V] (p q : V → ℝ) : ℝ :=
  (∑ j, |p j - q j|) / 2

theorem finiteTV_nonneg {V : Type*} [Fintype V] (p q : V → ℝ) :
    0 ≤ finiteTV p q := by
  unfold finiteTV
  exact div_nonneg (Finset.sum_nonneg (fun _ _ => abs_nonneg _)) (by norm_num)

/-- Equal total masses are the exact premise that removes the extra factor two
    from the one-sided subset inequality. Positivity is not needed here. -/
theorem subset_difference_le_finiteTV {V : Type*} [Fintype V] [DecidableEq V]
    (p q : V → ℝ) (hmass : (∑ j, p j) = ∑ j, q j) (s : Finset V) :
    (∑ j ∈ s, (p j - q j)) ≤ finiteTV p q := by
  have hz : (∑ j, (p j - q j)) = 0 := by
    rw [Finset.sum_sub_distrib, hmass, sub_self]
  have hs : (∑ j ∈ s, (p j - q j)) ≤ ∑ j ∈ s, |p j - q j| :=
    Finset.sum_le_sum (fun j _ => le_abs_self _)
  have hc : -(∑ j ∈ sᶜ, (p j - q j)) ≤ ∑ j ∈ sᶜ, |p j - q j| := by
    rw [← Finset.sum_neg_distrib]
    exact Finset.sum_le_sum (fun j _ => neg_le_abs _)
  have hmassSplit := s.sum_add_sum_compl (fun j => p j - q j)
  have habsSplit := s.sum_add_sum_compl (fun j => |p j - q j|)
  unfold finiteTV
  linarith

/-- A finite nonnegative, column-normalized kernel contracts half-L1 TV. -/
theorem stochastic_projection_contracts {V W : Type*} [Fintype V] [Fintype W]
    (M : W → V → ℝ) (hM : ∀ i j, 0 ≤ M i j)
    (hcol : ∀ j, (∑ i, M i j) = 1) (p q : V → ℝ) :
    finiteTV (fun i => ∑ j, M i j * p j) (fun i => ∑ j, M i j * q j)
      ≤ finiteTV p q := by
  have hpoint (i : W) :
      |(∑ j, M i j * p j) - ∑ j, M i j * q j|
        ≤ ∑ j, M i j * |p j - q j| := by
    rw [← Finset.sum_sub_distrib]
    simp_rw [← mul_sub]
    calc
      |∑ j, M i j * (p j - q j)| ≤ ∑ j, |M i j * (p j - q j)| :=
        Finset.abs_sum_le_sum_abs _ _
      _ = ∑ j, M i j * |p j - q j| := by
        apply Finset.sum_congr rfl
        intro j _
        rw [abs_mul, abs_of_nonneg (hM i j)]
  have hsum := Finset.sum_le_sum (fun i (_ : i ∈ Finset.univ) => hpoint i)
  have hright : (∑ i, ∑ j, M i j * |p j - q j|) = ∑ j, |p j - q j| := by
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro j _
    rw [← Finset.sum_mul, hcol j, one_mul]
  rw [hright] at hsum
  exact div_le_div_of_nonneg_right hsum (by norm_num)

variable {K : Type*} [Field K]

/-- Finite row combination transposes exactly to column combination. -/
theorem weighted_rows {R V : Type*} [Fintype R] [Fintype V]
    (A : R → V → K) (y : R → K) (x : V → K) :
    (∑ i, y i * ∑ j, A i j * x j) =
      ∑ j, (∑ i, y i * A i j) * x j := by
  simp_rw [Finset.mul_sum, ← mul_assoc]
  rw [Finset.sum_comm]
  simp_rw [Finset.sum_mul]

/-- Weak duality for nonnegative variables, equality rows, and upper-bound rows.
    Inequality multipliers are nonpositive, matching the saved DT2 convention. -/
theorem weak_duality [LinearOrder K] [IsStrictOrderedRing K] {E I V : Type*} [Fintype E] [Fintype I] [Fintype V]
    (A : E → V → K) (B : I → V → K) (b : E → K) (d : I → K)
    (y : E → K) (z : I → K) (c x : V → K)
    (hx : ∀ j, 0 ≤ x j)
    (heq : ∀ i, (∑ j, A i j * x j) = b i)
    (hub : ∀ i, (∑ j, B i j * x j) ≤ d i)
    (hz : ∀ i, z i ≤ 0)
    (hcolumn : ∀ j, (∑ i, y i * A i j) + (∑ i, z i * B i j) ≤ c j) :
    (∑ i, y i * b i) + (∑ i, z i * d i) ≤ ∑ j, c j * x j := by
  calc
    (∑ i, y i * b i) + (∑ i, z i * d i)
        ≤ (∑ i, y i * ∑ j, A i j * x j) +
          (∑ i, z i * ∑ j, B i j * x j) := by
      simp_rw [heq]
      exact add_le_add_right (Finset.sum_le_sum
        (fun i _ => mul_le_mul_of_nonpos_left (hub i) (hz i))) _
    _ = ∑ j, ((∑ i, y i * A i j) + (∑ i, z i * B i j)) * x j := by
      rw [weighted_rows, weighted_rows, ← Finset.sum_add_distrib]
      apply Finset.sum_congr rfl
      intro j _
      ring
    _ ≤ ∑ j, c j * x j :=
      Finset.sum_le_sum (fun j _ => mul_le_mul_of_nonneg_right (hcolumn j) (hx j))

/-- Conservative rounding is valid for any nonnegative dependence resource. -/
theorem affine_rounding (L D A B a b : ℝ) (hD : 0 ≤ D)
    (h : A ≤ L + B * D) (ha : a ≤ A) (hb : B ≤ b) :
    a ≤ L + b * D := by
  have hmul := mul_le_mul_of_nonneg_right hb hD
  linarith

/-- Exact scalar specialization of the manuscript's DT2 affine row.
    This proves its consequence, not the unformalized DT2 continuum premise. -/
theorem dt2_at_tight_cap (L D : ℝ) (hD : D ≤ 87 / 400)
    (hDT2 : (227079 : ℝ) / 250000 ≤ L + (809343 : ℝ) / 500000 * D) :
    (111250359 : ℝ) / 200000000 ≤ L := by
  linarith

/-- The final gap is exact rational arithmetic after the two resource bounds. -/
theorem recorded_gap :
    (111250359 : ℝ) / 200000000 - 272091015598961 / 500000000000000 =
      6034881901039 / 500000000000000 := by norm_num

/-- Integer-numerator duals need no division until the physical conversion. -/
theorem scaled_weak_duality [LinearOrder K] [IsStrictOrderedRing K]
    {E I V : Type*} [Fintype E] [Fintype I] [Fintype V]
    (A : E → V → K) (B : I → V → K) (b : E → K) (d : I → K)
    (y : E → K) (z : I → K) (c x : V → K) (Q : K)
    (hx : ∀ j, 0 ≤ x j)
    (heq : ∀ i, (∑ j, A i j * x j) = b i)
    (hub : ∀ i, (∑ j, B i j * x j) ≤ d i)
    (hz : ∀ i, z i ≤ 0)
    (hcolumn : ∀ j, (∑ i, y i * A i j) + (∑ i, z i * B i j) ≤ Q * c j) :
    (∑ i, y i * b i) + (∑ i, z i * d i) ≤ Q * ∑ j, c j * x j := by
  have h := weak_duality A B b d y z (fun j => Q * c j) x hx heq hub hz hcolumn
  simpa only [Finset.mul_sum, mul_assoc] using h

/-- Physical scaling of an integer-numerator certificate, without a floating objective. -/
theorem physical_affine_conversion (C W D Q s L v : ℝ)
    (hQ : 0 < Q) (hs : 0 < s)
    (hdual : C - W * D ≤ Q * v) (hv : v ≤ s * L) :
    C / (Q * s) ≤ L + (W / (Q * s)) * D := by
  have hd := mul_pos hQ hs
  apply (div_le_iff₀ hd).2
  have hbound : C - W * D ≤ Q * (s * L) :=
    hdual.trans (mul_le_mul_of_nonneg_left hv hQ.le)
  have he : (L + W / (Q * s) * D) * (Q * s) = L * (Q * s) + W * D := by
    field_simp
  rw [he]
  nlinarith

end Hour.FiniteDuality
