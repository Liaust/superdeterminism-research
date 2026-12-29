/- Integral estimates for the threshold curvature/error argument.
   Includes the Euclidean C1,1 lower bound and inverse-square constant.
   Bell event geometry, the C2-to-C1,1 implication and smoothing are separate. -/
module
public import PathA.FourState
public import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
public import Mathlib.Analysis.InnerProductSpace.PiL2

public section
open MeasureTheory Set
namespace PathA.ThresholdCalculus

/-- Integrate the radial derivative bound between half and full displacement. -/
theorem radial_difference (g dg : ℝ → ℝ) (M q : ℝ)
    (hd : ∀ t ∈ Icc (1/2 : ℝ) 1, HasDerivAt g (dg t) t)
    (hi : IntervalIntegrable dg volume (1/2) 1)
    (hb : ∀ t ∈ Icc (1/2 : ℝ) 1, |dg t| ≤ 2*M*t*q) :
    |g 1 - g (1/2)| ≤ 3*M*q/4 := by
  have heq : (∫ t in (1/2 : ℝ)..1, dg t) = g 1 - g (1/2) := by
    apply intervalIntegral.integral_eq_sub_of_hasDerivAt _ hi
    simpa only [uIcc_of_le (by norm_num : (1/2 : ℝ) ≤ 1)] using hd
  have hc : Continuous (fun t : ℝ => 2*M*t*q) :=
    (continuous_const.mul continuous_id).mul continuous_const
  have hbound := intervalIntegral.norm_integral_le_of_norm_le (μ := volume)
    (f := dg) (by norm_num : (1/2 : ℝ) ≤ 1)
    (Filter.Eventually.of_forall (fun t ht =>
      (show ‖dg t‖ ≤ 2*M*t*q from by
        rw [Real.norm_eq_abs]
        exact hb t ⟨ht.1.le, ht.2⟩))) (hc.intervalIntegrable _ _)
  rw [heq, Real.norm_eq_abs] at hbound
  have hv : (∫ t in (1/2 : ℝ)..1, 2*M*t*q) = 3*M*q/4 := by
    rw [intervalIntegral.integral_mul_const, intervalIntegral.integral_const_mul,
      integral_id]
    ring
  rwa [hv] at hbound

/-- Squared Euclidean displacement along the threshold disagreement interval. -/
theorem displacement_integral (h : ℝ) :
    (∫ x in 0..h, x^2 + (h-x)^2) = 2*h^3/3 := by
  have heq : (fun x : ℝ => x^2+(h-x)^2) =
      (fun x : ℝ => 2*x^2 - (2*h)*x + h^2) := by
    funext x
    ring
  rw [heq, intervalIntegral.integral_add, intervalIntegral.integral_sub,
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul,
    integral_pow, integral_id, intervalIntegral.integral_const]
  · simp only [zero_pow (by decide : 3 ≠ 0), zero_pow (by decide : 2 ≠ 0),
      sub_zero, smul_eq_mul]
    ring
  · exact (continuous_const.mul (continuous_id.pow 2)).intervalIntegrable _ _
  · exact (continuous_const.mul continuous_id).intervalIntegrable _ _
  · exact ((continuous_const.mul (continuous_id.pow 2)).sub
      (continuous_const.mul continuous_id)).intervalIntegrable _ _
  · exact continuous_const.intervalIntegrable _ _

/-- Integrate the radial estimate over the physical interval coordinate. -/
theorem integrated_radial_difference (g dg : ℝ → ℝ → ℝ) (M h : ℝ) (hh : 0 ≤ h)
    (hd : ∀ x ∈ Icc 0 h, ∀ t ∈ Icc (1/2 : ℝ) 1, HasDerivAt (g x) (dg x t) t)
    (hi : ∀ x ∈ Icc 0 h, IntervalIntegrable (dg x) volume (1/2) 1)
    (hb : ∀ x ∈ Icc 0 h, ∀ t ∈ Icc (1/2 : ℝ) 1,
      |dg x t| ≤ 2*M*t*(x^2+(h-x)^2)) :
    |∫ x in 0..h, g x 1 - g x (1/2)| ≤ M*h^3/2 := by
  have hp : ∀ x ∈ Icc 0 h, |g x 1 - g x (1/2)| ≤
      (3*M/4)*(x^2+(h-x)^2) := by
    intro x hx
    convert radial_difference (g x) (dg x) M (x^2+(h-x)^2)
      (hd x hx) (hi x hx) (hb x hx) using 1
    ring
  have hc : Continuous (fun x : ℝ => (3*M/4)*(x^2+(h-x)^2)) :=
    continuous_const.mul ((continuous_id.pow 2).add ((continuous_const.sub continuous_id).pow 2))
  have hbound := intervalIntegral.norm_integral_le_of_norm_le (μ := volume)
    (f := fun x => g x 1 - g x (1/2)) hh
    (Filter.Eventually.of_forall (fun x hx =>
      (show ‖g x 1 - g x (1/2)‖ ≤ (3*M/4)*(x^2+(h-x)^2) from by
        rw [Real.norm_eq_abs]
        exact hp x ⟨hx.1.le, hx.2⟩))) (hc.intervalIntegrable _ _)
  rw [Real.norm_eq_abs, intervalIntegral.integral_const_mul, displacement_integral] at hbound
  convert hbound using 1
  ring

/-- A density expressed in coordinates centered at one simultaneous threshold. -/
noncomputable def paired (f : ℝ → ℝ → ℝ) (h x t : ℝ) : ℝ :=
  f (-t*x) (t*(h-x)) + f (t*x) (-t*(h-x))

noncomputable def pairedMass (f : ℝ → ℝ → ℝ) (h : ℝ) : ℝ :=
  ∫ x in 0..h, paired f h x 1

/-- Half of a displacement at scale h is the full displacement at scale h/2. -/
theorem paired_half (f : ℝ → ℝ → ℝ) (h x : ℝ) :
    paired f h x (1/2) = paired f (h/2) (x/2) 1 := by
  unfold paired
  congr 2 <;> ring

/-- Exact change of scale; this does not assert a probability interpretation. -/
theorem mass_difference (f : ℝ → ℝ → ℝ) (h : ℝ)
    (h1 : IntervalIntegrable (fun x => paired f h x 1) volume 0 h)
    (h2 : IntervalIntegrable (fun x => paired f h x (1/2)) volume 0 h) :
    pairedMass f h - 2*pairedMass f (h/2) =
      ∫ x in 0..h, paired f h x 1 - paired f h x (1/2) := by
  rw [intervalIntegral.integral_sub h1 h2]
  have heq : (∫ x in 0..h, paired f h x (1/2)) = 2*pairedMass f (h/2) := by
    simp_rw [paired_half]
    rw [intervalIntegral.integral_comp_div (fun y => paired f (h/2) y 1) (by norm_num : (2 : ℝ) ≠ 0)]
    simp only [zero_div, smul_eq_mul, pairedMass]
  rw [heq]
  rfl

/-- The Mh^3/2 bound from explicit radial hypotheses on a density. -/
theorem mass_curvature_bound (f : ℝ → ℝ → ℝ) (dg : ℝ → ℝ → ℝ)
    (M h : ℝ) (hh : 0 ≤ h)
    (h1 : IntervalIntegrable (fun x => paired f h x 1) volume 0 h)
    (h2 : IntervalIntegrable (fun x => paired f h x (1/2)) volume 0 h)
    (hd : ∀ x ∈ Icc 0 h, ∀ t ∈ Icc (1/2 : ℝ) 1,
      HasDerivAt (paired f h x) (dg x t) t)
    (hi : ∀ x ∈ Icc 0 h, IntervalIntegrable (dg x) volume (1/2) 1)
    (hb : ∀ x ∈ Icc 0 h, ∀ t ∈ Icc (1/2 : ℝ) 1,
      |dg x t| ≤ 2*M*t*(x^2+(h-x)^2)) :
    |pairedMass f h - 2*pairedMass f (h/2)| ≤ M*h^3/2 := by
  rw [mass_difference f h h1 h2]
  exact integrated_radial_difference (paired f h) dg M h hh hd hi hb

/-- Uniform full-outcome TV error yields two event errors at each scale.
    Here those probability-to-event implications are explicit hypotheses. -/
theorem error_transfer (S T : ℝ → ℝ) (h ε : ℝ)
    (hh : |S h - T h| ≤ 2*ε)
    (hhalf : |S (h/2) - T (h/2)| ≤ 2*ε) :
    |(S h - 2*S (h/2)) - (T h - 2*T (h/2))| ≤ 6*ε := by
  have heq : (S h - 2*S (h/2)) - (T h - 2*T (h/2)) =
      (S h - T h) - 2*(S (h/2) - T (h/2)) := by ring
  rw [heq]
  calc
    _ ≤ |S h - T h| + |2*(S (h/2) - T (h/2))| := abs_sub _ _
    _ ≤ 6*ε := by rw [abs_mul]; norm_num; linarith

/-- Algebraic combination of the checked integral bound and error transfer. -/
theorem error_lower_bound (S T : ℝ → ℝ) (M h ε : ℝ)
    (hh : |S h - T h| ≤ 2*ε)
    (hhalf : |S (h/2) - T (h/2)| ≤ 2*ε)
    (hb : |S h - 2*S (h/2)| ≤ M*h^3/2) :
    (T h - 2*T (h/2) - M*h^3/2)/6 ≤ ε := by
  have he := error_transfer S T h ε hh hhalf
  have he1 := (abs_le.mp he).1
  have hb1 := (abs_le.mp hb).2
  linarith

section NormedSpace
variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- The chain rule for symmetric evaluation along a line. -/
theorem symmetric_derivative (F : E → ℝ) (DF : E → E →L[ℝ] ℝ) (p w : E) (t : ℝ)
    (hp : HasFDerivAt F (DF (p+t • w)) (p+t • w))
    (hm : HasFDerivAt F (DF (p-t • w)) (p-t • w)) :
    HasDerivAt (fun s : ℝ => F (p+s • w) + F (p-s • w))
      ((DF (p+t • w) - DF (p-t • w)) w) t := by
  have hl : HasDerivAt (fun s : ℝ => s • w) w t := by
    simpa only [one_smul, id_eq] using (hasDerivAt_id t).smul_const w
  have hp' := hp.comp_hasDerivAt t (hl.const_add p)
  have hm' := hm.comp_hasDerivAt t (hl.const_sub p)
  simpa only [Function.comp_def, Pi.add_apply, sub_apply, map_neg, sub_eq_add_neg]
    using! hp'.add hm'

/-- A Lipschitz derivative controls the symmetric radial derivative.
    This applies to the Euclidean norm without choosing a product-norm convention. -/
theorem symmetric_derivative_bound (DF : E → E →L[ℝ] ℝ) (p w : E) (M t : ℝ)
    (ht : 0 ≤ t)
    (hL : ‖DF (p+t • w) - DF (p-t • w)‖ ≤ M * ‖(p+t • w) - (p-t • w)‖) :
    |(DF (p+t • w) - DF (p-t • w)) w| ≤ 2*M*t*‖w‖^2 := by
  have hv : (p+t • w) - (p-t • w) = (2*t) • w := by
    rw [sub_sub_eq_add_sub, add_assoc, add_sub_cancel_left, two_mul, add_smul]
  have hn : ‖(p+t • w) - (p-t • w)‖ = 2*t*‖w‖ := by
    rw [hv, norm_smul, Real.norm_eq_abs, abs_of_nonneg (mul_nonneg (by norm_num) ht)]
  have hc := (DF (p+t • w) - DF (p-t • w)).le_opNorm w
  rw [Real.norm_eq_abs] at hc
  calc
    _ ≤ ‖DF (p+t • w) - DF (p-t • w)‖ * ‖w‖ := hc
    _ ≤ (M * ‖(p+t • w) - (p-t • w)‖) * ‖w‖ :=
      mul_le_mul_of_nonneg_right hL (norm_nonneg w)
    _ = 2*M*t*‖w‖^2 := by rw [hn]; ring

/-- The radial finite difference follows from a continuous Lipschitz derivative. -/
theorem symmetric_difference_of_lipschitz_derivative
    (F : E → ℝ) (DF : E → E →L[ℝ] ℝ) (p w : E) (M : ℝ)
    (hd : ∀ z, HasFDerivAt F (DF z) z) (hc : Continuous DF)
    (hL : ∀ u v, ‖DF u - DF v‖ ≤ M*‖u-v‖) :
    |(F (p+w) + F (p-w)) - (F (p+(1/2 : ℝ) • w) + F (p-(1/2 : ℝ) • w))| ≤
      3*M*‖w‖^2/4 := by
  let g := fun t : ℝ => F (p+t • w) + F (p-t • w)
  let dg := fun t : ℝ => (DF (p+t • w) - DF (p-t • w)) w
  have hdc : Continuous dg := by
    exact ((hc.comp (continuous_const.add (continuous_id.smul continuous_const))).sub
      (hc.comp (continuous_const.sub (continuous_id.smul continuous_const)))).clm_apply
      continuous_const
  have hr := radial_difference g dg M (‖w‖^2)
    (fun t _ => symmetric_derivative F DF p w t (hd _) (hd _))
    (hdc.intervalIntegrable _ _)
    (fun t ht => symmetric_derivative_bound DF p w M t (by linarith [ht.1]) (hL _ _))
  simpa only [g, one_smul] using hr
end NormedSpace

/-- The Euclidean norm used for the physical setting displacement. -/
noncomputable def displacement (h x : ℝ) : EuclideanSpace ℝ (Fin 2) :=
  WithLp.toLp 2 ![-x, h-x]

theorem displacement_norm (h x : ℝ) : ‖displacement h x‖^2 = x^2+(h-x)^2 := by
  rw [EuclideanSpace.real_norm_sq_eq]
  simp [displacement, Fin.sum_univ_two]

/-- Translate an actual Euclidean density to threshold-centered coordinates. -/
noncomputable def densityAt (F : EuclideanSpace ℝ (Fin 2) → ℝ)
    (p : EuclideanSpace ℝ (Fin 2)) (u v : ℝ) : ℝ := F (p + WithLp.toLp 2 ![u,v])

theorem paired_euclidean (F : EuclideanSpace ℝ (Fin 2) → ℝ)
    (p : EuclideanSpace ℝ (Fin 2)) (h x t : ℝ) :
    paired (densityAt F p) h x t =
      F (p+t • displacement h x) + F (p-t • displacement h x) := by
  have hp : (WithLp.toLp 2 ![-t*x, t*(h-x)] : EuclideanSpace ℝ (Fin 2)) =
      t • displacement h x := by
    ext i
    fin_cases i <;> simp [displacement]
  have hm : (WithLp.toLp 2 ![t*x, -t*(h-x)] : EuclideanSpace ℝ (Fin 2)) =
      -(t • displacement h x) := by
    ext i
    fin_cases i <;> simp [displacement]
  unfold paired densityAt
  rw [hp, hm]
  rfl

/-- Complete integral bound for a Euclidean density with continuous Lipschitz derivative.
    No radial derivative bound or interval-integrability premise is left to the caller. -/
theorem euclidean_mass_curvature
    (F : EuclideanSpace ℝ (Fin 2) → ℝ)
    (DF : EuclideanSpace ℝ (Fin 2) → EuclideanSpace ℝ (Fin 2) →L[ℝ] ℝ)
    (p : EuclideanSpace ℝ (Fin 2)) (M h : ℝ) (hh : 0 ≤ h)
    (hd : ∀ z, HasFDerivAt F (DF z) z) (hc : Continuous DF)
    (hL : ∀ u v, ‖DF u - DF v‖ ≤ M*‖u-v‖) :
    |pairedMass (densityAt F p) h - 2*pairedMass (densityAt F p) (h/2)| ≤ M*h^3/2 := by
  let w := displacement h
  let dg := fun x t : ℝ => (DF (p+t • w x) - DF (p-t • w x)) (w x)
  have hw : Continuous w := by
    apply (PiLp.continuous_toLp 2 _).comp
    apply continuous_pi
    intro i
    fin_cases i
    · exact continuous_id.neg
    · exact continuous_const.sub continuous_id
  have hF : Continuous F := (show Differentiable ℝ F from fun z => (hd z).differentiableAt).continuous
  have hpaired : ∀ t : ℝ, Continuous (fun x => paired (densityAt F p) h x t) := by
    intro t
    simp_rw [paired_euclidean]
    exact (hF.comp (continuous_const.add ((continuous_const : Continuous (fun _ : ℝ => t)).smul hw))).add
      (hF.comp (continuous_const.sub ((continuous_const : Continuous (fun _ : ℝ => t)).smul hw)))
  apply mass_curvature_bound (densityAt F p) dg M h hh
    ((hpaired 1).intervalIntegrable _ _) ((hpaired (1/2)).intervalIntegrable _ _)
  · intro x _ t _
    have hs := symmetric_derivative F DF p (w x) t (hd _) (hd _)
    simpa only [dg, w, ← paired_euclidean] using! hs
  · intro x _
    have hdc : Continuous (dg x) :=
      ((hc.comp (continuous_const.add (continuous_id.smul continuous_const))).sub
        (hc.comp (continuous_const.sub (continuous_id.smul continuous_const)))).clm_apply
        continuous_const
    exact hdc.intervalIntegrable _ _
  · intro x _ t ht
    have hb := symmetric_derivative_bound DF p (w x) M t (by linarith [ht.1]) (hL _ _)
    simpa only [dg, w, displacement_norm] using hb

/-- The Bell target's scale difference has a uniform quadratic lower bound here. -/
theorem target_difference (h : ℝ) (h0 : 0 ≤ h) (hhalf : h ≤ 1/2) :
    5*h^2/12 ≤ Real.sin h ^ 2 - 2*Real.sin (h/2)^2 := by
  have hsmall : h^2 ≤ 1/4 := by nlinarith
  have hcube : h^3 ≤ h/4 := by nlinarith [mul_le_mul_of_nonneg_left hsmall h0]
  have hl : 0 ≤ h-h^3/6 := by linarith
  have hs := Real.sin_ge_sub_cube h0
  have hsquare : (h-h^3/6)^2 ≤ Real.sin h ^ 2 :=
    pow_le_pow_left₀ hl hs 2
  have hfour : h^4 ≤ h^2/4 := by
    nlinarith [mul_le_mul_of_nonneg_left hsmall (sq_nonneg h)]
  have hsix : 0 ≤ h^6 := pow_nonneg h0 6
  have hlo : h^2-h^4/3 ≤ Real.sin h^2 := by nlinarith
  have hhi := Real.sin_sq_le_sq (x := h/2)
  nlinarith

/-- The inverse-square constant, with outcome-event and curvature assumptions explicit. -/
theorem inverse_square_lower_bound (S : ℝ → ℝ) (M ε : ℝ) (hM : 1 ≤ M)
    (herr : ∀ h, 0 < h → h ≤ 1/2 → |S h - Real.sin h ^ 2| ≤ 2*ε)
    (hcurv : ∀ h, 0 < h → h ≤ 1/2 → |S h - 2*S (h/2)| ≤ M*h^3/2) :
    1/(144*M^2) ≤ ε := by
  have hM0 : 0 < M := by linarith
  let h : ℝ := 1/(2*M)
  have h0 : 0 < h := by dsimp [h]; positivity
  have hh : h ≤ 1/2 := by dsimp [h]; apply (div_le_iff₀ (by positivity : 0 < 2*M)).2; linarith
  have hhalf0 : 0 < h/2 := by positivity
  have hhalf : h/2 ≤ 1/2 := by linarith
  have he := error_lower_bound S (fun x => Real.sin x ^ 2) M h ε
    (herr h h0 hh) (herr (h/2) hhalf0 hhalf) (hcurv h h0 hh)
  have ht := target_difference h h0.le hh
  have hm : M*h^3/2 = h^2/4 := by dsimp [h]; field_simp; ring
  have hv : h^2/36 = 1/(144*M^2) := by dsimp [h]; field_simp; ring
  rw [hm] at he
  rw [← hv]
  linarith

/-- Curvature/error lower bound for a Euclidean density.
    The paired outcome-mass approximation is a premise, not a formalized Bell law. -/
theorem euclidean_inverse_square
    (F : EuclideanSpace ℝ (Fin 2) → ℝ)
    (DF : EuclideanSpace ℝ (Fin 2) → EuclideanSpace ℝ (Fin 2) →L[ℝ] ℝ)
    (p : EuclideanSpace ℝ (Fin 2)) (M ε : ℝ) (hM : 1 ≤ M)
    (hd : ∀ z, HasFDerivAt F (DF z) z) (hc : Continuous DF)
    (hL : ∀ u v, ‖DF u - DF v‖ ≤ M*‖u-v‖)
    (herr : ∀ h, 0 < h → h ≤ 1/2 →
      |pairedMass (densityAt F p) h - Real.sin h ^ 2| ≤ 2*ε) :
    1/(144*M^2) ≤ ε := by
  apply inverse_square_lower_bound (pairedMass (densityAt F p)) M ε hM herr
  intro h h0 _
  exact euclidean_mass_curvature F DF p M h h0.le hd hc hL

end PathA.ThresholdCalculus
