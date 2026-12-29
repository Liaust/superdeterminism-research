/-
A four-state measurement-dependent sanity check for Path A.
This is not a new physical result, a dynamical model, or a Path A no-go theorem.
The scalar c represents a dot product already known to lie in [-1, 1].
-/
module

public import Mathlib.Basic.Real.Basic
public import Mathlib.Data.Fintype.BigOperators
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring

public section

namespace PathA.FourState

/-- Encode the two Boolean states as the signs -1 and +1. -/
def spin (u : Bool) : ℝ := if u then 1 else -1

/-- Conditional hidden-state weight p(u,v | c), with deterministic A=u, B=v. -/
noncomputable def weight (c : ℝ) (u v : Bool) : ℝ := (1 - spin u * spin v * c) / 4

/-- There are exactly four hidden states, independent of the parameter. -/
theorem hiddenState_card : Fintype.card (Bool × Bool) = 4 := by decide

/-- The weights are nonnegative on the physical parameter interval. -/
theorem weight_nonneg (c : ℝ) (hc₁ : -1 ≤ c) (hc₂ : c ≤ 1) (u v : Bool) :
    0 ≤ weight c u v := by
  cases u <;> cases v <;> dsimp [weight, spin] <;> linarith

/-- The four weights sum to one. -/
theorem normalized (c : ℝ) : (∑ u : Bool, ∑ v : Bool, weight c u v) = 1 := by
  norm_num [Fintype.sum_bool, weight, spin]; ring

/-- Each Alice sign has probability one half, with no dependence on c. -/
theorem alice_marginal (c : ℝ) (u : Bool) : (∑ v : Bool, weight c u v) = 1 / 2 := by
  cases u <;> norm_num [Fintype.sum_bool, weight, spin] <;> ring

/-- Each Bob sign has probability one half, with no dependence on c. -/
theorem bob_marginal (c : ℝ) (v : Bool) : (∑ u : Bool, weight c u v) = 1 / 2 := by
  cases v <;> norm_num [Fintype.sum_bool, weight, spin] <;> ring

/-- The deterministic Alice output has zero expectation. -/
theorem alice_mean (c : ℝ) :
    (∑ u : Bool, ∑ v : Bool, spin u * weight c u v) = 0 := by
  norm_num [Fintype.sum_bool, weight, spin]; ring

/-- The deterministic Bob output has zero expectation. -/
theorem bob_mean (c : ℝ) :
    (∑ u : Bool, ∑ v : Bool, spin v * weight c u v) = 0 := by
  norm_num [Fintype.sum_bool, weight, spin]; ring

/-- The output correlation is exactly -c. -/
theorem correlation (c : ℝ) :
    (∑ u : Bool, ∑ v : Bool, (spin u * spin v) * weight c u v) = -c := by
  norm_num [Fintype.sum_bool, weight, spin]; ring

/-- Every weight is affine in the scalar parameter. -/
theorem weight_affine (c d t : ℝ) (u v : Bool) :
    weight (t * c + (1 - t) * d) u v =
      t * weight c u v + (1 - t) * weight d u v := by
  unfold weight
  ring

/-- Exact pointwise sensitivity: no singular parameter dependence is necessary. -/
theorem weight_abs_sub (c d : ℝ) (u v : Bool) :
    |weight c u v - weight d u v| = |c - d| / 4 := by
  have h : weight c u v - weight d u v =
      -(spin u * spin v) * (c - d) / 4 := by
    unfold weight
    ring
  rw [h, abs_div, abs_mul]
  have hs : |-(spin u * spin v)| = 1 := by
    cases u <;> cases v <;> norm_num [spin]
  rw [hs]
  norm_num

/-- Half the L1 distance; a probability total variation distance when c,d ∈ [-1,1]. -/
noncomputable def totalVariation (c d : ℝ) : ℝ :=
  (∑ u : Bool, ∑ v : Bool, |weight c u v - weight d u v|) / 2

/-- Exact finite-state robustness cost with respect to c. -/
theorem totalVariation_eq (c d : ℝ) : totalVariation c d = |c - d| / 2 := by
  simp only [totalVariation, weight_abs_sub, Fintype.sum_bool]
  ring

/-- The distribution really depends on the parameter despite fixed response maps. -/
theorem parameter_dependent : weight (-1) true true ≠ weight 1 true true := by
  norm_num [weight, spin]

/-- A single check bundling positivity, normalization, zero means and correlation. -/
theorem valid_model (c : ℝ) (hc₁ : -1 ≤ c) (hc₂ : c ≤ 1) :
    (∀ u v, 0 ≤ weight c u v) ∧
    (∑ u : Bool, ∑ v : Bool, weight c u v) = 1 ∧
    (∑ u : Bool, ∑ v : Bool, spin u * weight c u v) = 0 ∧
    (∑ u : Bool, ∑ v : Bool, spin v * weight c u v) = 0 ∧
    (∑ u : Bool, ∑ v : Bool, (spin u * spin v) * weight c u v) = -c := by
  exact ⟨weight_nonneg c hc₁ hc₂, normalized c, alice_mean c, bob_mean c, correlation c⟩

end PathA.FourState
