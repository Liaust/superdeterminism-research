/- Finite algebra for a measured formalization pilot.
   The CHSH consequence is a known weaker obstruction, not the paper's DT2 theorem.
   Model-to-expectation correspondence is proved in the adjoining continuum development. -/
module

public import Mathlib.Analysis.Normed.Group.AddCircle
public import Mathlib.Analysis.SpecialFunctions.Sqrt
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring
public import Mathlib.Tactic.NormNum

public section
namespace Pilot.FiniteBell

def signLike (x : ℝ) : Prop := x = -1 ∨ x = 1

/-- A direct sixteen-case check of the deterministic CHSH polynomial. -/
theorem chsh_abs_le_two (a₀ a₁ b₀ b₁ : ℝ)
    (ha₀ : signLike a₀) (ha₁ : signLike a₁)
    (hb₀ : signLike b₀) (hb₁ : signLike b₁) :
    |a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁| ≤ 2 := by
  rcases ha₀ with rfl | rfl <;> rcases ha₁ with rfl | rfl <;>
    rcases hb₀ with rfl | rfl <;> rcases hb₁ with rfl | rfl <;> norm_num

/-- The elementary norm identity needed for bounded, possibly tied, outcomes. -/
theorem abs_sum_add_abs_difference_le_two (x y : ℝ)
    (hx : |x| ≤ 1) (hy : |y| ≤ 1) : |x + y| + |x - y| ≤ 2 := by
  obtain ⟨hx₀, hx₁⟩ := abs_le.mp hx
  obtain ⟨hy₀, hy₁⟩ := abs_le.mp hy
  by_cases hs : 0 ≤ x + y
  · rw [abs_of_nonneg hs]
    by_cases hd : 0 ≤ x - y
    · rw [abs_of_nonneg hd]; linarith
    · rw [abs_of_nonpos (le_of_not_ge hd)]; linarith
  · rw [abs_of_nonpos (le_of_not_ge hs)]
    by_cases hd : 0 ≤ x - y
    · rw [abs_of_nonneg hd]; linarith
    · rw [abs_of_nonpos (le_of_not_ge hd)]; linarith

/-- Bounded outputs suffice, including any zero-valued threshold ties. -/
theorem chsh_abs_le_two_of_abs_le_one (a₀ a₁ b₀ b₁ : ℝ)
    (ha₀ : |a₀| ≤ 1) (ha₁ : |a₁| ≤ 1)
    (hb₀ : |b₀| ≤ 1) (hb₁ : |b₁| ≤ 1) :
    |a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁| ≤ 2 := by
  have he : a₀ * b₀ + a₀ * b₁ + a₁ * b₀ - a₁ * b₁ =
      a₀ * (b₀ + b₁) + a₁ * (b₀ - b₁) := by ring
  rw [he]
  calc
    |a₀ * (b₀ + b₁) + a₁ * (b₀ - b₁)| ≤
        |a₀ * (b₀ + b₁)| + |a₁ * (b₀ - b₁)| := abs_add_le _ _
    _ = |a₀| * |b₀ + b₁| + |a₁| * |b₀ - b₁| := by rw [abs_mul, abs_mul]
    _ ≤ |b₀ + b₁| + |b₀ - b₁| := by
      nlinarith [abs_nonneg (b₀+b₁), abs_nonneg (b₀-b₁)]
    _ ≤ 2 := abs_sum_add_abs_difference_le_two b₀ b₁ hb₀ hb₁

/-- Three expectation changes relative to the unchanged 00 law cost at most 6D. -/
theorem chsh_transfer_upper (q₀₀ q₀₁ q₁₀ q₁₁ b₀₀ b₀₁ b₁₀ b₁₁ D : ℝ)
    (hbase : b₀₀ + b₀₁ + b₁₀ - b₁₁ ≤ 2) (h₀₀ : q₀₀ = b₀₀)
    (h₀₁ : |q₀₁ - b₀₁| ≤ 2 * D) (h₁₀ : |q₁₀ - b₁₀| ≤ 2 * D)
    (h₁₁ : |q₁₁ - b₁₁| ≤ 2 * D) :
    q₀₀ + q₀₁ + q₁₀ - q₁₁ ≤ 2 + 6 * D := by
  have h₁ := le_trans (le_abs_self (q₀₁-b₀₁)) h₀₁
  have h₂ := le_trans (le_abs_self (q₁₀-b₁₀)) h₁₀
  have h₃ := le_trans (neg_le_abs (q₁₁-b₁₁)) h₁₁
  linarith

/-- Unequal budgets retain the actual geometric sensitivity allowance. -/
theorem chsh_transfer_upper_variable (q₀₀ q₀₁ q₁₀ q₁₁ b₀₀ b₀₁ b₁₀ b₁₁ e₀₁ e₁₀ e₁₁ : ℝ)
    (hbase : b₀₀ + b₀₁ + b₁₀ - b₁₁ ≤ 2) (h₀₀ : q₀₀ = b₀₀)
    (h₀₁ : |q₀₁ - b₀₁| ≤ e₀₁) (h₁₀ : |q₁₀ - b₁₀| ≤ e₁₀)
    (h₁₁ : |q₁₁ - b₁₁| ≤ e₁₁) :
    q₀₀ + q₀₁ + q₁₀ - q₁₁ ≤ 2 + e₀₁ + e₁₀ + e₁₁ := by
  have h₁ := le_trans (le_abs_self (q₀₁-b₀₁)) h₀₁
  have h₂ := le_trans (le_abs_self (q₁₀-b₁₀)) h₁₀
  have h₃ := le_trans (neg_le_abs (q₁₁-b₁₁)) h₁₁
  linarith

/-- Exact arithmetic consequences; no transcendental numerical oracle is used. -/
theorem diameter_lower_of_quantum_bound (D : ℝ) (h : 2 * Real.sqrt 2 ≤ 2 + 6 * D) :
    (Real.sqrt 2 - 1) / 3 ≤ D := by linarith

theorem sqrt_two_ge_seven_fifths : (7 : ℝ) / 5 ≤ Real.sqrt 2 := by
  have hn := Real.sqrt_nonneg (2 : ℝ)
  have hs := Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)
  nlinarith

theorem diameter_lower_rational (D : ℝ) (h : 2 * Real.sqrt 2 ≤ 2 + 6 * D) :
    (2 : ℝ) / 15 ≤ D := by
  have hl := diameter_lower_of_quantum_bound D h
  have hs := sqrt_two_ge_seven_fifths
  linarith

/-- The actual planar quantum target at the four chosen physical angles. -/
theorem planar_chsh_target :
    Real.cos (2 * ((0 : ℝ) - Real.pi / 8)) +
    Real.cos (2 * ((0 : ℝ) - (-Real.pi / 8))) +
    Real.cos (2 * (Real.pi / 4 - Real.pi / 8)) -
    Real.cos (2 * (Real.pi / 4 - (-Real.pi / 8))) = 2 * Real.sqrt 2 := by
  have e₀₀ : 2 * ((0 : ℝ) - Real.pi / 8) = -(Real.pi / 4) := by ring
  have e₀₁ : 2 * ((0 : ℝ) - (-Real.pi / 8)) = Real.pi / 4 := by ring
  have e₁₀ : 2 * (Real.pi / 4 - Real.pi / 8) = Real.pi / 4 := by ring
  have e₁₁ : 2 * (Real.pi / 4 - (-Real.pi / 8)) = Real.pi - Real.pi / 4 := by ring
  rw [e₀₀, e₀₁, e₁₀, e₁₁, Real.cos_neg, Real.cos_pi_sub, Real.cos_pi_div_four]
  ring

/-- A physical-angle sensitivity consequence once the three geometric budgets are proved. -/
theorem sensitivity_lower_of_quantum_bound (L : ℝ)
    (h : 2 * Real.sqrt 2 ≤ 2 + 2 * Real.pi * L) :
    (Real.sqrt 2 - 1) / Real.pi ≤ L := by
  apply (div_le_iff₀ Real.pi_pos).2
  nlinarith

/-- Passing from real angular representatives to the quotient cannot enlarge distance. -/
theorem circle_distance_le_real (period a b : ℝ) :
    dist (a : AddCircle period) (b : AddCircle period) ≤ |a - b| := by
  calc
    dist (a : AddCircle period) (b : AddCircle period) =
        ‖((a-b : ℝ) : AddCircle period)‖ := by rw [dist_eq_norm, QuotientAddGroup.mk_sub]
    _ ≤ ‖a-b‖ := QuotientAddGroup.norm_mk_le_norm
    _ = |a-b| := Real.norm_eq_abs _

end Pilot.FiniteBell
