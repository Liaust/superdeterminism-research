/- Finite cyclic-kernel repair algebra. This does not formalize the continuum lift. -/
module

public import PathA.FourState
public import Mathlib.Algebra.BigOperators.Field

public section
namespace PathA.GridRepair
variable {G : Type*} [Fintype G] [AddCommGroup G]

noncomputable def row (q : G → G → ℝ) (i : G) : ℝ := ∑ j, q i j
noncomputable def col (q : G → G → ℝ) (j : G) : ℝ := ∑ i, q i j
noncomputable def diag (q : G → G → ℝ) (k : G) : ℝ := ∑ i, q i (i + k)
noncomputable def total (q : G → G → ℝ) : ℝ := ∑ i, row q i

theorem sum_translate (f : G → ℝ) (k : G) : (∑ i, f (i + k)) = ∑ i, f i :=
  Fintype.sum_equiv (Equiv.addRight k) _ _ (fun _ => rfl)

theorem sum_sub_right (f : G → ℝ) (k : G) : (∑ i, f (i - k)) = ∑ i, f i :=
  Fintype.sum_equiv (Equiv.subRight k) _ _ (fun _ => rfl)

theorem sum_sub_left (f : G → ℝ) (k : G) : (∑ i, f (k - i)) = ∑ i, f i :=
  Fintype.sum_equiv (Equiv.subLeft k) _ _ (fun _ => rfl)

omit [AddCommGroup G] in
theorem sum_col (q : G → G → ℝ) : (∑ j, col q j) = total q := by
  unfold col total row
  exact Finset.sum_comm

theorem sum_diag (q : G → G → ℝ) : (∑ k, diag q k) = total q := by
  unfold diag total row
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  exact Fintype.sum_equiv (Equiv.addLeft i) _ _ (fun _ => rfl)

/-- Numerator; dividing by K * card(G)^2 gives unit line sums when nonzero. -/
noncomputable def numerator (q : G → G → ℝ) (K : ℝ) (i j : G) : ℝ :=
  let n : ℝ := Fintype.card G
  n*n*q i j - n*(row q i-K) - n*(col q j-K) - n*(diag q (j-i)-K)
    + 2*(total q-n*K)

theorem numerator_row (q : G → G → ℝ) (K : ℝ) (i : G) :
    (∑ j, numerator q K i j) = K*(Fintype.card G : ℝ)^2 := by
  simp only [numerator, Finset.sum_add_distrib, Finset.sum_sub_distrib,
    ← Finset.mul_sum, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  rw [sum_sub_right, sum_diag, sum_col]
  change _ * _ * row q i - _ - _ - _ + _ = _
  ring

theorem numerator_col (q : G → G → ℝ) (K : ℝ) (j : G) :
    (∑ i, numerator q K i j) = K*(Fintype.card G : ℝ)^2 := by
  simp only [numerator, Finset.sum_add_distrib, Finset.sum_sub_distrib,
    ← Finset.mul_sum, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  rw [sum_sub_left, sum_diag]
  change _ * _ * col q j - _ * (total q - _) - _ - _ + _ = _
  ring

theorem numerator_diag (q : G → G → ℝ) (K : ℝ) (k : G) :
    (∑ i, numerator q K i (i+k)) = K*(Fintype.card G : ℝ)^2 := by
  simp only [numerator, add_sub_cancel_left, Finset.sum_add_distrib,
    Finset.sum_sub_distrib, ← Finset.mul_sum, Finset.sum_const,
    Finset.card_univ, nsmul_eq_mul]
  rw [sum_translate, sum_col]
  change _ * _ * diag q k - _ * (total q - _) - _ - _ + _ = _
  ring

/-- This identity verifies all three finite normalization families at once. -/
theorem repaired_line_sums (q : G → G → ℝ) (K : ℝ)
    (hden : K*(Fintype.card G : ℝ)^2 ≠ 0) :
    (∀ i, (∑ j, numerator q K i j / (K*(Fintype.card G : ℝ)^2)) = 1) ∧
    (∀ j, (∑ i, numerator q K i j / (K*(Fintype.card G : ℝ)^2)) = 1) ∧
    (∀ k, (∑ i, numerator q K i (i+k) / (K*(Fintype.card G : ℝ)^2)) = 1) := by
  constructor
  · intro i
    rw [← Finset.sum_div, numerator_row, div_self hden]
  constructor
  · intro j
    rw [← Finset.sum_div, numerator_col, div_self hden]
  · intro k
    rw [← Finset.sum_div, numerator_diag, div_self hden]

/-- A feasible input is left unchanged except for the common scaling. -/
theorem feasible_numerator (q : G → G → ℝ) (K : ℝ)
    (hr : ∀ i, row q i = K) (hc : ∀ j, col q j = K)
    (hd : ∀ k, diag q k = K) (i j : G) :
    numerator q K i j = (Fintype.card G : ℝ)^2 * q i j := by
  have ht : total q = (Fintype.card G : ℝ)*K := by
    simp [total, hr]
  simp [numerator, hr, hc, hd, ht, pow_two]

end PathA.GridRepair
