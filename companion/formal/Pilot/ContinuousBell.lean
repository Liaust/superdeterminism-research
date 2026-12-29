import Pilot.DensityTV
import Pilot.FiniteBell
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

noncomputable section
open MeasureTheory Filter
namespace Pilot.ContinuousBell

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}

/-- Local bounded response functions and normalized, setting-dependent hidden densities.
    No finite Bell inequality or transfer inequality is assumed in this definition. -/
structure Model (μ : Measure Ω) where
  density : ℝ → ℝ → Ω → ℝ
  integrable_density : ∀ a b, Integrable (density a b) μ
  nonnegative_density : ∀ a b, ∀ᵐ x ∂μ, 0 ≤ density a b x
  normalized_density : ∀ a b, (∫ x, density a b x ∂μ) = 1
  alice : ℝ → Ω → ℝ
  bob : ℝ → Ω → ℝ
  measurable_alice : ∀ a, AEStronglyMeasurable (alice a) μ
  measurable_bob : ∀ b, AEStronglyMeasurable (bob b) μ
  bounded_alice : ∀ a, ∀ᵐ x ∂μ, |alice a x| ≤ 1
  bounded_bob : ∀ b, ∀ᵐ x ∂μ, |bob b x| ≤ 1

namespace Model

def observable (M : Model μ) (a b : ℝ) (x : Ω) := M.alice a x * M.bob b x
def against (M : Model μ) (a b : ℝ) (p : Ω → ℝ) := ∫ x, M.observable a b x * p x ∂μ
def correlation (M : Model μ) (a b : ℝ) := M.against a b (M.density a b)

theorem observable_measurable (M : Model μ) (a b : ℝ) :
    AEStronglyMeasurable (M.observable a b) μ :=
  (M.measurable_alice a).mul (M.measurable_bob b)

theorem observable_bounded (M : Model μ) (a b : ℝ) :
    ∀ᵐ x ∂μ, |M.observable a b x| ≤ 1 := by
  filter_upwards [M.bounded_alice a, M.bounded_bob b] with x ha hb
  unfold observable
  rw [abs_mul]
  nlinarith [abs_nonneg (M.alice a x), abs_nonneg (M.bob b x)]

theorem against_integrable (M : Model μ) (a b : ℝ) {p : Ω → ℝ} (hp : Integrable p μ) :
    Integrable (fun x => M.observable a b x * p x) μ :=
  DensityTV.bounded_mul_integrable μ hp (M.observable_measurable a b) (M.observable_bounded a b)

/-- The ordinary local bound is derived under a common density, by integration. -/
theorem baseline_chsh (M : Model μ) (a₀ a₁ b₀ b₁ : ℝ) :
    M.against a₀ b₀ (M.density a₀ b₀) + M.against a₀ b₁ (M.density a₀ b₀) +
    M.against a₁ b₀ (M.density a₀ b₀) - M.against a₁ b₁ (M.density a₀ b₀) ≤ 2 := by
  let p := M.density a₀ b₀
  have hp : Integrable p μ := M.integrable_density a₀ b₀
  have h00 := M.against_integrable a₀ b₀ hp
  have h01 := M.against_integrable a₀ b₁ hp
  have h10 := M.against_integrable a₁ b₀ hp
  have h11 := M.against_integrable a₁ b₁ hp
  have hpoint : ∀ᵐ x ∂μ,
      M.observable a₀ b₀ x * p x + M.observable a₀ b₁ x * p x +
      M.observable a₁ b₀ x * p x - M.observable a₁ b₁ x * p x ≤ 2 * p x := by
    filter_upwards [M.bounded_alice a₀, M.bounded_alice a₁,
      M.bounded_bob b₀, M.bounded_bob b₁, M.nonnegative_density a₀ b₀]
      with x ha0 ha1 hb0 hb1 hp0
    have h := FiniteBell.chsh_abs_le_two_of_abs_le_one
      (M.alice a₀ x) (M.alice a₁ x) (M.bob b₀ x) (M.bob b₁ x) ha0 ha1 hb0 hb1
    have hh := mul_le_mul_of_nonneg_right (le_trans (le_abs_self _) h) hp0
    dsimp [observable, p]
    nlinarith
  have hi := integral_mono_ae ((h00.add h01).add h10 |>.sub h11) (hp.const_mul 2) hpoint
  simp only [Pi.sub_apply, Pi.add_apply] at hi
  have esub := integral_sub ((h00.add h01).add h10) h11
  have eadd1 := integral_add (h00.add h01) h10
  have eadd0 := integral_add h00 h01
  simp only [Pi.add_apply] at esub eadd1 eadd0
  rw [esub, eadd1, eadd0, integral_const_mul] at hi
  simpa [against, p, M.normalized_density a₀ b₀] using hi

/-- A density model on an arbitrary measured space implies the finite expectation-error constraints. -/
theorem correlation_transfer (M : Model μ) (a b a' b' : ℝ) :
    |M.correlation a b - M.against a b (M.density a' b')| ≤
      2 * DensityTV.tv μ (M.density a b) (M.density a' b') :=
  DensityTV.expectation_sub_le_two_tv μ (M.integrable_density a b)
    (M.integrable_density a' b') (M.observable_measurable a b) (M.observable_bounded a b)

/-- End-to-end integral-to-finite-certificate bound with three distinct costs. -/
theorem chsh_density_bound (M : Model μ) (a₀ a₁ b₀ b₁ : ℝ) :
    M.correlation a₀ b₀ + M.correlation a₀ b₁ + M.correlation a₁ b₀ - M.correlation a₁ b₁ ≤
      2 + 2 * DensityTV.tv μ (M.density a₀ b₁) (M.density a₀ b₀) +
      2 * DensityTV.tv μ (M.density a₁ b₀) (M.density a₀ b₀) +
      2 * DensityTV.tv μ (M.density a₁ b₁) (M.density a₀ b₀) := by
  exact FiniteBell.chsh_transfer_upper_variable _ _ _ _ _ _ _ _ _ _ _
    (M.baseline_chsh a₀ a₁ b₀ b₁) rfl
    (M.correlation_transfer a₀ b₁ a₀ b₀)
    (M.correlation_transfer a₁ b₀ a₀ b₀)
    (M.correlation_transfer a₁ b₁ a₀ b₀)

def ExactCosine (M : Model μ) : Prop :=
  ∀ a b, M.correlation a b = Real.cos (2 * (a - b))

def DiameterAtMost (M : Model μ) (D : ℝ) : Prop :=
  ∀ a b a' b', DensityTV.tv μ (M.density a b) (M.density a' b') ≤ D

/-- A known necessary diameter obstruction, proved from the model's integrals. -/
theorem cosine_diameter_lower (M : Model μ) (hQ : M.ExactCosine) (D : ℝ)
    (hD : M.DiameterAtMost D) : (Real.sqrt 2 - 1) / 3 ≤ D := by
  have hb := M.chsh_density_bound 0 (Real.pi / 4) (Real.pi / 8) (-Real.pi / 8)
  change ∀ a b, M.correlation a b = Real.cos (2 * (a - b)) at hQ
  rw [hQ, hQ, hQ, hQ] at hb
  rw [FiniteBell.planar_chsh_target] at hb
  have hd1 := hD 0 (-Real.pi/8) 0 (Real.pi/8)
  have hd2 := hD (Real.pi/4) (Real.pi/8) 0 (Real.pi/8)
  have hd3 := hD (Real.pi/4) (-Real.pi/8) 0 (Real.pi/8)
  apply FiniteBell.diameter_lower_of_quantum_bound
  linarith

def SensitivityAtMost (M : Model μ) (L : ℝ) : Prop :=
  0 ≤ L ∧ ∀ a b a' b', DensityTV.tv μ (M.density a b) (M.density a' b') ≤
    L * (dist (a : AddCircle Real.pi) (a' : AddCircle Real.pi) +
         dist (b : AddCircle Real.pi) (b' : AddCircle Real.pi))

/-- The actual circle metric supplies a real-coordinate upper budget. -/
theorem real_sensitivity_budget (M : Model μ) (L : ℝ) (hL : M.SensitivityAtMost L)
    (a b a' b' : ℝ) :
    DensityTV.tv μ (M.density a b) (M.density a' b') ≤ L * (|a-a'| + |b-b'|) := by
  exact (hL.2 a b a' b').trans (mul_le_mul_of_nonneg_left
    (add_le_add (FiniteBell.circle_distance_le_real Real.pi a a')
      (FiniteBell.circle_distance_le_real Real.pi b b')) hL.1)

/-- A known physical-angle sensitivity obstruction, with the exact pi normalization. -/
theorem cosine_sensitivity_lower (M : Model μ) (hQ : M.ExactCosine) (L : ℝ)
    (hL : M.SensitivityAtMost L) : (Real.sqrt 2 - 1) / Real.pi ≤ L := by
  have hb := M.chsh_density_bound 0 (Real.pi / 4) (Real.pi / 8) (-Real.pi / 8)
  change ∀ a b, M.correlation a b = Real.cos (2 * (a - b)) at hQ
  rw [hQ, hQ, hQ, hQ, FiniteBell.planar_chsh_target] at hb
  have hd1 := M.real_sensitivity_budget L hL 0 (-Real.pi/8) 0 (Real.pi/8)
  have hd2 := M.real_sensitivity_budget L hL (Real.pi/4) (Real.pi/8) 0 (Real.pi/8)
  have hd3 := M.real_sensitivity_budget L hL (Real.pi/4) (-Real.pi/8) 0 (Real.pi/8)
  have hpi : 0 ≤ Real.pi := Real.pi_pos.le
  have e1 : |(0 : ℝ)-0| + |(-Real.pi/8)-Real.pi/8| = Real.pi/4 := by
    rw [sub_self, abs_zero, zero_add, abs_of_nonpos (by linarith)]
    ring
  have e2 : |Real.pi/4-0| + |Real.pi/8-Real.pi/8| = Real.pi/4 := by
    rw [sub_self, abs_zero, add_zero, sub_zero, abs_of_nonneg (by positivity)]
  have e3 : |Real.pi/4-0| + |(-Real.pi/8)-Real.pi/8| = Real.pi/2 := by
    rw [sub_zero, abs_of_nonneg (by positivity : (0:ℝ) ≤ Real.pi/4),
      abs_of_nonpos (by linarith : (-Real.pi/8)-Real.pi/8 ≤ 0)]
    ring
  rw [e1] at hd1
  rw [e2] at hd2
  rw [e3] at hd3
  apply FiniteBell.sensitivity_lower_of_quantum_bound
  nlinarith

end Model
end Pilot.ContinuousBell
