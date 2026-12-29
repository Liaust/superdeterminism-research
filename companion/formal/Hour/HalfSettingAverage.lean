import Hour.DensityMixture
import Pilot.ContinuousBell

noncomputable section
open MeasureTheory Filter
open scoped BigOperators
namespace Hour.HalfSettingAverage

variable {Ω : Type*} [MeasurableSpace Ω] (μ : Measure Ω)

def shift (H : ℝ) (u : Bool) : ℝ := if u then H else 0

def average (H : ℝ) (ρ : ℝ → ℝ → Ω → ℝ) (a b : ℝ) : Ω → ℝ :=
  DensityMixture.mixture (fun _ : Bool × Bool => (1 / 4 : ℝ))
    (fun z => ρ (a + shift H z.1) (b + shift H z.2))

theorem quarter_weights_sum : (∑ _ : Bool × Bool, (1 / 4 : ℝ)) = 1 := by norm_num

omit [MeasurableSpace Ω] in
/-- The four equally weighted shifted densities, with no pointwise representative choices. -/
theorem average_eq_four (H : ℝ) (ρ : ℝ → ℝ → Ω → ℝ) (a b : ℝ) (x : Ω) :
    average H ρ a b x =
      (ρ a b x + ρ (a + H) b x + ρ a (b + H) x + ρ (a + H) (b + H) x) / 4 := by
  simp [average, DensityMixture.mixture, Fintype.sum_prod_type, shift]
  ring

theorem average_integrable (H : ℝ) (ρ : ℝ → ℝ → Ω → ℝ)
    (hInt : ∀ a b, Integrable (ρ a b) μ) (a b : ℝ) :
    Integrable (average H ρ a b) μ :=
  DensityMixture.integrable_mixture μ _ _ (fun _ => hInt _ _)

theorem average_nonnegative (H : ℝ) (ρ : ℝ → ℝ → Ω → ℝ)
    (hPos : ∀ a b, ∀ᵐ x ∂μ, 0 ≤ ρ a b x) (a b : ℝ) :
    ∀ᵐ x ∂μ, 0 ≤ average H ρ a b x :=
  DensityMixture.nonnegative_mixture μ _ _ (fun _ => by norm_num) (fun _ => hPos _ _)

theorem average_normalized (H : ℝ) (ρ : ℝ → ℝ → Ω → ℝ)
    (hInt : ∀ a b, Integrable (ρ a b) μ)
    (hMass : ∀ a b, (∫ x, ρ a b x ∂μ) = 1) (a b : ℝ) :
    (∫ x, average H ρ a b x ∂μ) = 1 :=
  DensityMixture.normalized_mixture μ _ _ quarter_weights_sum (fun _ => hInt _ _) (fun _ => hMass _ _)

/-- Pi-periodicity of the original family makes its four-shift average pi/2-periodic in Alice. -/
theorem average_half_periodic_alice (H : ℝ) (ρ : ℝ → ℝ → Ω → ℝ)
    (hPeriod : ∀ a b, ρ (a + 2 * H) b =ᵐ[μ] ρ a b) (a b : ℝ) :
    average H ρ (a + H) b =ᵐ[μ] average H ρ a b := by
  filter_upwards [hPeriod a b, hPeriod a (b + H)] with x hx hy
  simp only [average_eq_four]
  rw [show a + H + H = a + 2 * H by ring, hx, hy]
  ring

/-- The same concrete averaging makes the Bob setting half-periodic. -/
theorem average_half_periodic_bob (H : ℝ) (ρ : ℝ → ℝ → Ω → ℝ)
    (hPeriod : ∀ a b, ρ a (b + 2 * H) =ᵐ[μ] ρ a b) (a b : ℝ) :
    average H ρ a (b + H) =ᵐ[μ] average H ρ a b := by
  filter_upwards [hPeriod a b, hPeriod (a + H) b] with x hx hy
  simp only [average_eq_four]
  rw [show b + H + H = b + 2 * H by ring, hx, hy]
  ring

/-- The actual density diameter cannot grow under the four-setting average. -/
theorem average_diameter (H : ℝ) (ρ : ℝ → ℝ → Ω → ℝ)
    (hInt : ∀ a b, Integrable (ρ a b) μ) (D : ℝ)
    (hD : ∀ a b a' b', Pilot.DensityTV.tv μ (ρ a b) (ρ a' b') ≤ D)
    (a b a' b' : ℝ) :
    Pilot.DensityTV.tv μ (average H ρ a b) (average H ρ a' b') ≤ D :=
  DensityMixture.tv_mixture_budget μ _ _ _ (fun _ => by norm_num)
    quarter_weights_sum (fun _ => hInt _ _) (fun _ => hInt _ _) D (fun _ => hD _ _ _ _)

omit μ in
/-- Simultaneously translating two analyzer settings preserves their actual circle distance. -/
theorem circle_distance_shift (a a' s : ℝ) :
    dist ((a + s : ℝ) : AddCircle Real.pi) ((a' + s : ℝ) : AddCircle Real.pi) =
      dist (a : AddCircle Real.pi) (a' : AddCircle Real.pi) := by
  rw [AddCircle.coe_add, AddCircle.coe_add, dist_add_right]

/-- Averaging does not enlarge the physical-angle sensitivity constant. -/
theorem average_sensitivity (H : ℝ) (ρ : ℝ → ℝ → Ω → ℝ)
    (hInt : ∀ a b, Integrable (ρ a b) μ) (L : ℝ)
    (hL : ∀ a b a' b', Pilot.DensityTV.tv μ (ρ a b) (ρ a' b') ≤
      L * (dist (a : AddCircle Real.pi) (a' : AddCircle Real.pi) +
        dist (b : AddCircle Real.pi) (b' : AddCircle Real.pi))) (a b a' b' : ℝ) :
    Pilot.DensityTV.tv μ (average H ρ a b) (average H ρ a' b') ≤
      L * (dist (a : AddCircle Real.pi) (a' : AddCircle Real.pi) +
        dist (b : AddCircle Real.pi) (b' : AddCircle Real.pi)) := by
  apply DensityMixture.tv_mixture_budget μ _ _ _ (fun _ => by norm_num)
    quarter_weights_sum (fun _ => hInt _ _) (fun _ => hInt _ _)
  intro z
  simpa only [circle_distance_shift] using
    hL (a + shift H z.1) (b + shift H z.2) (a' + shift H z.1) (b' + shift H z.2)

/-- Exchange symmetry survives the explicit four-setting average. -/
theorem average_exchange (H : ℝ) (ρ : ℝ → ℝ → Ω → ℝ)
    (hEx : ∀ a b, ρ b a =ᵐ[μ] ρ a b) (a b : ℝ) :
    average H ρ b a =ᵐ[μ] average H ρ a b := by
  filter_upwards [hEx a b, hEx (a + H) b, hEx a (b + H), hEx (a + H) (b + H)]
    with x h00 h10 h01 h11
  simp only [average_eq_four]
  rw [h00, h10, h01, h11]
  ring

end Hour.HalfSettingAverage

#print axioms Hour.HalfSettingAverage.quarter_weights_sum
#print axioms Hour.HalfSettingAverage.average_eq_four
#print axioms Hour.HalfSettingAverage.average_integrable
#print axioms Hour.HalfSettingAverage.average_nonnegative
#print axioms Hour.HalfSettingAverage.average_normalized
#print axioms Hour.HalfSettingAverage.average_half_periodic_alice
#print axioms Hour.HalfSettingAverage.average_half_periodic_bob
#print axioms Hour.HalfSettingAverage.average_diameter
#print axioms Hour.HalfSettingAverage.circle_distance_shift
#print axioms Hour.HalfSettingAverage.average_sensitivity
#print axioms Hour.HalfSettingAverage.average_exchange
