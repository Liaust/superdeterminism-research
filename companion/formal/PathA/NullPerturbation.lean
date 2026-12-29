/- The derivative and endpoint identities behind the exact-target perturbation.
   Integration, Fourier analysis and positivity are separate informal arguments. -/
module
public import PathA.FourState
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv

public section
namespace PathA.NullPerturbation

noncomputable def bracket (q : ℝ → ℝ) (θ t : ℝ) : ℝ :=
  (Real.sin (2*t)*q (t+θ) + Real.sin (2*(t+θ))*q t)/2

noncomputable def perturbation (q dq : ℝ → ℝ) (θ t : ℝ) : ℝ :=
  Real.cos (2*t)*q (t+θ) + Real.cos (2*(t+θ))*q t +
    Real.sin (2*t)*dq (t+θ)/2 + Real.sin (2*(t+θ))*dq t/2

theorem derivative (q dq : ℝ → ℝ) (θ t : ℝ)
    (h0 : HasDerivAt q (dq t) t) (h1 : HasDerivAt q (dq (t+θ)) (t+θ)) :
    HasDerivAt (bracket q θ) (perturbation q dq θ t) t := by
  have ht : HasDerivAt (fun x : ℝ => 2*x) 2 t := by
    simpa using (hasDerivAt_id t).const_mul 2
  have hs : HasDerivAt (fun x : ℝ => x+θ) 1 t := by
    simpa using (hasDerivAt_id t).add_const θ
  have hst : HasDerivAt (fun x : ℝ => 2*(x+θ)) 2 t := by
    simpa using hs.const_mul 2
  have hq : HasDerivAt (fun x : ℝ => q (x+θ)) (dq (t+θ)) t := by
    simpa only [Function.comp_def, mul_one] using h1.comp t hs
  have h := (((ht.sin).mul hq).add ((hst.sin).mul h0)).div_const 2
  have heq : perturbation q dq θ t =
      (Real.cos (2*t)*2*q (t+θ) + Real.sin (2*t)*dq (t+θ) +
        (Real.cos (2*(t+θ))*2*q t + Real.sin (2*(t+θ))*dq t))/2 := by
    unfold perturbation
    ring
  rw [heq]
  exact h

theorem boundary_left (q : ℝ → ℝ) (θ t : ℝ)
    (hs : Real.sin (2*t) = 0) (hq : q t = 0) : bracket q θ t = 0 := by
  simp [bracket, hs, hq]

theorem boundary_right (q : ℝ → ℝ) (θ t : ℝ)
    (hs : Real.sin (2*(t+θ)) = 0) (hq : q (t+θ) = 0) : bracket q θ t = 0 := by
  simp [bracket, hs, hq]

theorem coefficient_constraint (p : ℝ) :
    -(p^2/6-469/250)+(2/25)-(-3/100)+(7/500) = 2-p^2/6 := by
  ring

end PathA.NullPerturbation
