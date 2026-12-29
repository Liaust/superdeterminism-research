import Pilot.DensityTV
import Pilot.FiniteExpectation
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Data.Nat.Periodic

noncomputable section
open MeasureTheory Filter
open scoped BigOperators
namespace Hour.TriangleProjection

section FiniteSubset
variable {Ω ι : Type*} [MeasurableSpace Ω] [Fintype ι] [DecidableEq ι]
variable (μ : Measure Ω)

/-- A finite subset of bins is the actual union event, not a signed full-bin row. -/
theorem subset_mass_eq_event (g : Ω → ι) {p : Ω → ℝ}
    (hp : Integrable p μ) (hg : ∀ i, MeasurableSet {x | g x = i}) (S : Finset ι) :
    (∑ i ∈ S, Pilot.DensityTV.cellMass μ g p i) =
      ∫ x in {x | g x ∈ S}, p x ∂μ := by
  have hs : MeasurableSet {x | g x ∈ S} := by
    have he : {x | g x ∈ S} = ⋃ i ∈ S, {x | g x = i} := by ext x; simp
    rw [he]
    exact S.measurableSet_biUnion (fun i _ => hg i)
  have hw := Pilot.FiniteExpectation.weighted_projection μ g hp hg
    (fun i => if i ∈ S then (1 : ℝ) else 0)
  rw [← integral_indicator hs]
  simpa [Set.indicator_apply] using hw.symm

/-- DP's factor-one subset bound follows from normalized density event contraction. -/
theorem subset_diameter_row (g : Ω → ι) {p q : Ω → ℝ}
    (hp : Integrable p μ) (hq : Integrable q μ)
    (hg : ∀ i, MeasurableSet {x | g x = i})
    (hmass : (∫ x, p x ∂μ) = ∫ x, q x ∂μ) (S : Finset ι) (D : ℝ)
    (hD : Pilot.DensityTV.tv μ p q ≤ D) :
    (∑ i ∈ S, (Pilot.DensityTV.cellMass μ g p i - Pilot.DensityTV.cellMass μ g q i)) ≤ D := by
  have hs : MeasurableSet {x | g x ∈ S} := by
    have he : {x | g x ∈ S} = ⋃ i ∈ S, {x | g x = i} := by ext x; simp
    rw [he]
    exact S.measurableSet_biUnion (fun i _ => hg i)
  rw [Finset.sum_sub_distrib, subset_mass_eq_event μ g hp hg S,
    subset_mass_eq_event μ g hq hg S]
  exact (le_abs_self _).trans ((Pilot.DensityTV.event_sub_le_tv μ hp hq hmass hs).trans hD)
end FiniteSubset

/-- Product Lebesgue measure on the unfolded kernel coordinates. -/
def plane : Measure (ℝ × ℝ) := volume.prod volume

def rectangle (a b h : ℝ) : Set (ℝ × ℝ) := Set.Ico a (a+h) ×ˢ Set.Ico b (b+h)
def upperCell (a b h : ℝ) : Set (ℝ × ℝ) :=
  rectangle a b h ∩ {z | z.1-a ≤ z.2-b}
def lowerCell (a b h : ℝ) : Set (ℝ × ℝ) :=
  rectangle a b h \ {z | z.1-a ≤ z.2-b}

theorem upperCell_measurable (a b h : ℝ) : MeasurableSet (upperCell a b h) :=
  (measurableSet_Ico.prod measurableSet_Ico).inter
    (measurableSet_le (measurable_fst.sub_const a) (measurable_snd.sub_const b))

theorem lowerCell_measurable (a b h : ℝ) : MeasurableSet (lowerCell a b h) :=
  (measurableSet_Ico.prod measurableSet_Ico).diff
    (measurableSet_le (measurable_fst.sub_const a) (measurable_snd.sub_const b))

/-- The diagonal has zero product-Lebesgue measure; ties need no density regularity. -/
theorem offset_diagonal_ae_ne (a b : ℝ) : ∀ᵐ z ∂plane, z.1-a ≠ z.2-b := by
  apply (Measure.ae_prod_iff_ae_ae (measurableSet_eq_fun
    (measurable_fst.sub_const a) (measurable_snd.sub_const b)).compl).2
  filter_upwards [] with x
  filter_upwards [volume.ae_ne (x-a+b)] with y hy
  intro he
  apply hy
  linarith

/-- The lower triangle is the swapped upper triangle, modulo its null diagonal. -/
theorem lowerCell_ae_swap_upper (a b h : ℝ) :
    lowerCell a b h =ᵐ[plane] Prod.swap ⁻¹' upperCell b a h := by
  filter_upwards [offset_diagonal_ae_ne a b] with z hz
  apply propext
  simp only [lowerCell, upperCell, rectangle, Set.mem_sdiff, Set.mem_inter_iff,
    Set.mem_ofPred_eq, Set.mem_prod, Set.mem_preimage, Prod.fst_swap, Prod.snd_swap]
  constructor
  · rintro ⟨⟨hx, hy⟩, hn⟩
    exact ⟨⟨hy, hx⟩, (lt_of_not_ge hn).le⟩
  · rintro ⟨⟨hy, hx⟩, hn⟩
    exact ⟨⟨hx, hy⟩, fun hh => hz (le_antisymm hh hn)⟩

/-- Actual upper and lower triangle integrals reconstruct a rectangle integral. -/
theorem triangle_split (q : ℝ × ℝ → ℝ) (a b h : ℝ)
    (hq : IntegrableOn q (rectangle a b h) plane) :
    (∫ z in upperCell a b h, q z ∂plane) +
      (∫ z in lowerCell a b h, q z ∂plane) =
      ∫ z in rectangle a b h, q z ∂plane := by
  exact integral_inter_add_sdiff
    (measurableSet_le (measurable_fst.sub_const a) (measurable_snd.sub_const b)) hq

/-- Exchange symmetry identifies the actual lower-cell mass with the transposed upper mass. -/
theorem lower_integral_eq_transpose (q : ℝ × ℝ → ℝ) (a b h : ℝ)
    (hExchange : ∀ᵐ z ∂plane, q z.swap = q z) :
    (∫ z in lowerCell a b h, q z ∂plane) =
      ∫ z in upperCell b a h, q z ∂plane := by
  calc
    (∫ z in lowerCell a b h, q z ∂plane) =
        ∫ z in Prod.swap ⁻¹' upperCell b a h, q z ∂plane :=
      setIntegral_congr_set (lowerCell_ae_swap_upper a b h)
    _ = ∫ z in Prod.swap ⁻¹' upperCell b a h, q z.swap ∂plane := by
      apply integral_congr_ae
      filter_upwards [ae_restrict_of_ae hExchange] with z hz using hz.symm
    _ = ∫ z in upperCell b a h, q z ∂plane :=
      Measure.measurePreserving_swap.setIntegral_preimage_emb
        MeasurableEquiv.prodComm.measurableEmbedding q (upperCell b a h)

/-- The cell identity used by T3, proved with actual triangle geometry and integrals. -/
theorem upper_add_transpose_eq_rectangle (q : ℝ × ℝ → ℝ) (a b h : ℝ)
    (hq : IntegrableOn q (rectangle a b h) plane)
    (hExchange : ∀ᵐ z ∂plane, q z.swap = q z) :
    (∫ z in upperCell a b h, q z ∂plane) +
      (∫ z in upperCell b a h, q z ∂plane) =
      ∫ z in rectangle a b h, q z ∂plane := by
  rw [← lower_integral_eq_transpose q a b h hExchange]
  exact triangle_split q a b h hq

/-- Equal-width bins cover the full finite interval, with no geometric partition premise. -/
theorem grid_cover (h : ℝ) (hh : 0 ≤ h) (n : ℕ) :
    (⋃ j ∈ Finset.range n, Set.Ico ((j : ℝ)*h) ((j : ℝ)*h+h)) =
      Set.Ico 0 ((n : ℝ)*h) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.range_add_one, Finset.set_biUnion_insert, ih, Set.union_comm]
    have hn : (0 : ℝ) ≤ (n : ℝ)*h := mul_nonneg (Nat.cast_nonneg n) hh
    rw [Set.Ico_union_Ico_eq_Ico hn (by linarith)]
    congr 1
    push_cast
    ring

/-- Distinct equal-width half-open bins are disjoint, including the zero-width case. -/
theorem grid_disjoint (h : ℝ) (hh : 0 ≤ h) {i j : ℕ} (hij : i ≠ j) :
    Disjoint (Set.Ico ((i : ℝ)*h) ((i : ℝ)*h+h))
      (Set.Ico ((j : ℝ)*h) ((j : ℝ)*h+h)) := by
  apply Set.disjoint_left.2
  intro x hx hy
  rcases lt_or_gt_of_ne hij with hij | hij
  · have hcast : (i : ℝ)+1 ≤ (j : ℝ) := by exact_mod_cast hij
    have hm := mul_le_mul_of_nonneg_right hcast hh
    have hx' := hx.2
    have hy' := hy.1
    nlinarith
  · have hcast : (j : ℝ)+1 ≤ (i : ℝ) := by exact_mod_cast hij
    have hm := mul_le_mul_of_nonneg_right hcast hh
    have hx' := hx.1
    have hy' := hy.2
    nlinarith

/-- Rectangles in a row partition the actual continuous row slab. -/
theorem row_cover (a h : ℝ) (hh : 0 ≤ h) (n : ℕ) :
    (⋃ j ∈ Finset.range n, rectangle a ((j : ℝ)*h) h) =
      Set.Ico a (a+h) ×ˢ Set.Ico 0 ((n : ℝ)*h) := by
  rw [← grid_cover h hh n]
  ext z
  simp [rectangle]

/-- Integration over the actual grid row is the sum of rectangle masses. -/
theorem row_integral_eq_sum (q : ℝ × ℝ → ℝ) (a h : ℝ) (hh : 0 ≤ h) (n : ℕ)
    (hq : IntegrableOn q (Set.Ico a (a+h) ×ˢ Set.Ico 0 ((n : ℝ)*h)) plane) :
    (∫ z in Set.Ico a (a+h) ×ˢ Set.Ico 0 ((n : ℝ)*h), q z ∂plane) =
      ∑ j ∈ Finset.range n, ∫ z in rectangle a ((j : ℝ)*h) h, q z ∂plane := by
  rw [← row_cover a h hh n] at hq ⊢
  apply integral_biUnion_finset
  · intro j hj
    exact measurableSet_Ico.prod measurableSet_Ico
  · intro i hi j hj hij
    apply Set.disjoint_left.2
    intro z hz hz'
    exact Set.disjoint_left.1 (grid_disjoint h hh hij) hz.2 hz'.2
  · intro j hj
    exact hq.mono_set (by
      intro z hz
      exact Set.mem_iUnion.2 ⟨j, Set.mem_iUnion.2 ⟨hj, hz⟩⟩)

/-- Physical triangle variables use the paper's 1/h normalization. -/
def triangleMass (q : ℝ × ℝ → ℝ) (h a b : ℝ) : ℝ :=
  (1/h) * ∫ z in upperCell a b h, q z ∂plane

/-- T3 from the actual pairwise marginal, Fubini, triangle geometry, and the verified grid.
    No finite row identity is an input. -/
theorem triangle_row_normalization (q : ℝ × ℝ → ℝ) (a h : ℝ) (hh : 0 < h) (n : ℕ)
    (hq : IntegrableOn q (Set.Ico a (a+h) ×ˢ Set.Ico 0 ((n : ℝ)*h)) plane)
    (hExchange : ∀ᵐ z ∂plane, q z.swap = q z)
    (hMarginal : ∀ᵐ x ∂volume.restrict (Set.Ico a (a+h)),
      (∫ y in Set.Ico 0 ((n : ℝ)*h), q (x,y)) = 1) :
    (∑ j ∈ Finset.range n,
      (triangleMass q h a ((j : ℝ)*h) + triangleMass q h ((j : ℝ)*h) a)) = 1 := by
  have hcell (j : ℕ) (hj : j ∈ Finset.range n) :
      IntegrableOn q (rectangle a ((j : ℝ)*h) h) plane := by
    rw [← row_cover a h hh.le n] at hq
    exact hq.mono_set (by
      intro z hz
      exact Set.mem_iUnion.2 ⟨j, Set.mem_iUnion.2 ⟨hj, hz⟩⟩)
  have hrow : (∫ z in Set.Ico a (a+h) ×ˢ Set.Ico 0 ((n : ℝ)*h), q z ∂plane) = h := by
    rw [show plane = volume.prod volume from rfl, setIntegral_prod q hq]
    calc
      (∫ x in Set.Ico a (a+h), ∫ y in Set.Ico 0 ((n : ℝ)*h), q (x,y)) =
          ∫ x in Set.Ico a (a+h), (1 : ℝ) := integral_congr_ae hMarginal
      _ = h := by simp [Real.volume_real_Ico, max_eq_left hh.le]
  calc
    (∑ j ∈ Finset.range n,
        (triangleMass q h a ((j : ℝ)*h) + triangleMass q h ((j : ℝ)*h) a)) =
        ∑ j ∈ Finset.range n, (1/h) * ∫ z in rectangle a ((j : ℝ)*h) h, q z ∂plane := by
      apply Finset.sum_congr rfl
      intro j hj
      unfold triangleMass
      rw [← mul_add, upper_add_transpose_eq_rectangle q a ((j : ℝ)*h) h (hcell j hj) hExchange]
    _ = (1/h) * ∫ z in Set.Ico a (a+h) ×ˢ Set.Ico 0 ((n : ℝ)*h), q z ∂plane := by
      rw [row_integral_eq_sum q a h hh.le n hq, Finset.mul_sum]
    _ = 1 := by rw [hrow]; field_simp

/-- Horizontal coordinate translation used in the physical Alice increment. -/
def horizontalShift (t : ℝ) (z : ℝ × ℝ) : ℝ × ℝ := (z.1+t,z.2)

theorem horizontalShift_preserves (t : ℝ) : MeasurePreserving (horizontalShift t) plane plane :=
  (measurePreserving_add_right (volume : Measure ℝ) t).prod (MeasurePreserving.id volume)

theorem horizontalShift_embedding (t : ℝ) : MeasurableEmbedding (horizontalShift t) := by
  change MeasurableEmbedding (fun z : ℝ × ℝ => (z.1+t,z.2))
  simpa only [MeasurableEquiv.coe_addRight, Prod.add_def, add_zero] using
    (MeasurableEquiv.addRight (t, (0 : ℝ))).measurableEmbedding

/-- Horizontal translation preserves each actual triangle orientation. -/
theorem upperCell_preimage_horizontal (a b h t : ℝ) :
    horizontalShift t ⁻¹' upperCell (a+t) b h = upperCell a b h := by
  ext z
  simp only [upperCell, rectangle, horizontalShift, Set.mem_preimage, Set.mem_inter_iff,
    Set.mem_prod, Set.mem_Ico, Set.mem_ofPred_eq]
  constructor
  · rintro ⟨⟨⟨ha0, ha1⟩, hb⟩, hd⟩
    exact ⟨⟨⟨by linarith, by linarith⟩, hb⟩, by linarith⟩
  · rintro ⟨⟨⟨ha0, ha1⟩, hb⟩, hd⟩
    exact ⟨⟨⟨by linarith, by linarith⟩, hb⟩, by linarith⟩

/-- Actual shifted upper-cell integrals are pulled back by a proved measure-preserving map. -/
theorem upper_integral_horizontal (q : ℝ × ℝ → ℝ) (a b h t : ℝ) :
    (∫ z in upperCell (a+t) b h, q z ∂plane) =
      ∫ z in upperCell a b h, q (horizontalShift t z) ∂plane := by
  have ht := (horizontalShift_preserves t).setIntegral_preimage_emb
    (horizontalShift_embedding t) q (upperCell (a+t) b h)
  rw [upperCell_preimage_horizontal] at ht
  exact ht.symm

/-- A triangle's mass change is an integral of the true translated kernel difference. -/
theorem triangleMass_horizontal_difference (q : ℝ × ℝ → ℝ) (a b h t : ℝ)
    (hq : IntegrableOn q (upperCell a b h) plane)
    (htq : IntegrableOn (fun z => q (horizontalShift t z)) (upperCell a b h) plane) :
    triangleMass q h (a+t) b - triangleMass q h a b =
      (1/h) * ∫ z in upperCell a b h, q (horizontalShift t z) - q z ∂plane := by
  unfold triangleMass
  rw [upper_integral_horizontal q a b h t, integral_sub htq hq]
  ring

/-- The absolute mass change contracts the actual translated L1 integral. -/
theorem triangleMass_horizontal_abs_le (q : ℝ × ℝ → ℝ) (a b h t : ℝ) (hh : 0 ≤ h)
    (hq : IntegrableOn q (upperCell a b h) plane)
    (htq : IntegrableOn (fun z => q (horizontalShift t z)) (upperCell a b h) plane) :
    |triangleMass q h (a+t) b - triangleMass q h a b| ≤
      (1/h) * ∫ z in upperCell a b h, |q (horizontalShift t z) - q z| ∂plane := by
  rw [triangleMass_horizontal_difference q a b h t hq htq, abs_mul,
    abs_of_nonneg (one_div_nonneg.mpr hh)]
  exact mul_le_mul_of_nonneg_left abs_integral_le_integral_abs (one_div_nonneg.mpr hh)

theorem lowerCell_preimage_horizontal (a b h t : ℝ) :
    horizontalShift t ⁻¹' lowerCell (a+t) b h = lowerCell a b h := by
  ext z
  simp only [lowerCell, rectangle, horizontalShift, Set.mem_preimage, Set.mem_sdiff,
    Set.mem_prod, Set.mem_Ico, Set.mem_ofPred_eq]
  constructor
  · rintro ⟨⟨⟨ha0, ha1⟩, hb⟩, hd⟩
    exact ⟨⟨⟨by linarith, by linarith⟩, hb⟩, by intro hc; apply hd; linarith⟩
  · rintro ⟨⟨⟨ha0, ha1⟩, hb⟩, hd⟩
    exact ⟨⟨⟨by linarith, by linarith⟩, hb⟩, by intro hc; apply hd; linarith⟩

theorem lower_integral_horizontal (q : ℝ × ℝ → ℝ) (a b h t : ℝ) :
    (∫ z in lowerCell (a+t) b h, q z ∂plane) =
      ∫ z in lowerCell a b h, q (horizontalShift t z) ∂plane := by
  have ht := (horizontalShift_preserves t).setIntegral_preimage_emb
    (horizontalShift_embedding t) q (lowerCell (a+t) b h)
  rw [lowerCell_preimage_horizontal] at ht
  exact ht.symm

/-- The second T4 difference is the same horizontal increment on a lower triangle. -/
theorem triangleMass_transpose_abs_le (q : ℝ × ℝ → ℝ) (a b h t : ℝ) (hh : 0 ≤ h)
    (hExchange : ∀ᵐ z ∂plane, q z.swap = q z)
    (hq : IntegrableOn q (lowerCell a b h) plane)
    (htq : IntegrableOn (fun z => q (horizontalShift t z)) (lowerCell a b h) plane) :
    |triangleMass q h b (a+t) - triangleMass q h b a| ≤
      (1/h) * ∫ z in lowerCell a b h, |q (horizontalShift t z) - q z| ∂plane := by
  unfold triangleMass
  rw [← lower_integral_eq_transpose q (a+t) b h hExchange,
    ← lower_integral_eq_transpose q a b h hExchange, lower_integral_horizontal]
  rw [← mul_sub, ← integral_sub htq hq, abs_mul, abs_of_nonneg (one_div_nonneg.mpr hh)]
  exact mul_le_mul_of_nonneg_left abs_integral_le_integral_abs (one_div_nonneg.mpr hh)

/-- An unwrapped relative-setting strip inside one horizontal bin. -/
def stripCell (a d h : ℝ) : Set (ℝ × ℝ) :=
  {z | z.1 ∈ Set.Ico a (a+h) ∧ z.2-z.1 ∈ Set.Ico d (d+h)}

def strip (d h : ℝ) (n : ℕ) : Set (ℝ × ℝ) :=
  {z | z.1 ∈ Set.Ico 0 ((n : ℝ)*h) ∧ z.2-z.1 ∈ Set.Ico d (d+h)}

theorem stripCell_measurable (a d h : ℝ) : MeasurableSet (stripCell a d h) :=
  (measurableSet_Ico.preimage measurable_fst).inter
    (measurableSet_Ico.preimage (measurable_snd.sub measurable_fst))

theorem strip_measurable (d h : ℝ) (n : ℕ) : MeasurableSet (strip d h n) :=
  (measurableSet_Ico.preimage measurable_fst).inter
    (measurableSet_Ico.preimage (measurable_snd.sub measurable_fst))

/-- The determinant-one strip's actual two-triangle decomposition, including all boundaries. -/
theorem stripCell_eq_triangles (a d h : ℝ) :
    stripCell a d h = upperCell a (a+d) h ∪ lowerCell a (a+d+h) h := by
  ext z
  simp only [stripCell, upperCell, lowerCell, rectangle, Set.mem_union, Set.mem_inter_iff,
    Set.mem_sdiff, Set.mem_prod, Set.mem_Ico, Set.mem_ofPred_eq]
  constructor
  · rintro ⟨⟨hx0,hx1⟩,⟨hd0,hd1⟩⟩
    by_cases hy : z.2 < a+d+h
    · left
      exact ⟨⟨⟨hx0,hx1⟩,⟨by linarith,hy⟩⟩,by linarith⟩
    · right
      exact ⟨⟨⟨hx0,hx1⟩,⟨by linarith,by linarith⟩⟩,by intro hc; linarith⟩
  · rintro (⟨⟨⟨hx0,hx1⟩,⟨hy0,hy1⟩⟩,hd⟩ | ⟨⟨⟨hx0,hx1⟩,⟨hy0,hy1⟩⟩,hd⟩)
    · exact ⟨⟨hx0,hx1⟩,⟨by linarith,by linarith⟩⟩
    · exact ⟨⟨hx0,hx1⟩,⟨by linarith,by push Not at hd; linarith⟩⟩

theorem strip_triangles_disjoint (a d h : ℝ) :
    Disjoint (upperCell a (a+d) h) (lowerCell a (a+d+h) h) := by
  apply Set.disjoint_left.2
  intro z hz hz'
  have h1 := hz.1.2.2
  have h2 := hz'.1.2.1
  exact (not_lt_of_ge h2) h1

/-- Triangle integration reconstructs the actual relative-setting strip cell. -/
theorem stripCell_integral (f : ℝ × ℝ → ℝ) (a d h : ℝ)
    (hf : IntegrableOn f (stripCell a d h) plane) :
    (∫ z in upperCell a (a+d) h, f z ∂plane) +
      (∫ z in lowerCell a (a+d+h) h, f z ∂plane) =
      ∫ z in stripCell a d h, f z ∂plane := by
  rw [stripCell_eq_triangles] at hf ⊢
  exact (setIntegral_union (strip_triangles_disjoint a d h) (lowerCell_measurable a (a+d+h) h)
    (hf.mono_set Set.subset_union_left) (hf.mono_set Set.subset_union_right)).symm

theorem strip_cover (d h : ℝ) (hh : 0 ≤ h) (n : ℕ) :
    (⋃ i ∈ Finset.range n, stripCell ((i : ℝ)*h) d h) = strip d h n := by
  ext z
  simp only [stripCell, strip, Set.mem_iUnion, Set.mem_ofPred_eq]
  rw [← grid_cover h hh n]
  simp only [Set.mem_iUnion]
  aesop

/-- Integrating over all true strip cells is exactly integration over the full strip. -/
theorem strip_integral_eq_sum (f : ℝ × ℝ → ℝ) (d h : ℝ) (hh : 0 ≤ h) (n : ℕ)
    (hf : IntegrableOn f (strip d h n) plane) :
    (∫ z in strip d h n, f z ∂plane) =
      ∑ i ∈ Finset.range n, ∫ z in stripCell ((i : ℝ)*h) d h, f z ∂plane := by
  rw [← strip_cover d h hh n] at hf ⊢
  apply integral_biUnion_finset
  · intro i hi
    exact stripCell_measurable _ _ _
  · intro i hi j hj hij
    apply Set.disjoint_left.2
    intro z hz hz'
    exact Set.disjoint_left.1 (grid_disjoint h hh hij) hz.1 hz'.1
  · intro i hi
    exact hf.mono_set (by intro z hz; exact Set.mem_iUnion.2 ⟨i,Set.mem_iUnion.2 ⟨hi,hz⟩⟩)

/-- One real strip cell gives the two absolute differences appearing in T4. -/
theorem stripCell_mass_variation_le (q : ℝ × ℝ → ℝ) (a d h : ℝ) (hh : 0 ≤ h)
    (hExchange : ∀ᵐ z ∂plane, q z.swap = q z)
    (hq : IntegrableOn q (stripCell a d h) plane)
    (htq : IntegrableOn (fun z => q (horizontalShift h z)) (stripCell a d h) plane) :
    |triangleMass q h (a+h) (a+d) - triangleMass q h a (a+d)| +
      |triangleMass q h (a+d+h) (a+h) - triangleMass q h (a+d+h) a| ≤
      (1/h) * ∫ z in stripCell a d h, |q (horizontalShift h z) - q z| ∂plane := by
  have hu : upperCell a (a+d) h ⊆ stripCell a d h := by
    rw [stripCell_eq_triangles]; exact Set.subset_union_left
  have hl : lowerCell a (a+d+h) h ⊆ stripCell a d h := by
    rw [stripCell_eq_triangles]; exact Set.subset_union_right
  calc
    _ ≤ (1/h) * (∫ z in upperCell a (a+d) h, |q (horizontalShift h z)-q z| ∂plane) +
        (1/h) * ∫ z in lowerCell a (a+d+h) h, |q (horizontalShift h z)-q z| ∂plane :=
      add_le_add
        (triangleMass_horizontal_abs_le q a (a+d) h h hh (hq.mono_set hu) (htq.mono_set hu))
        (triangleMass_transpose_abs_le q a (a+d+h) h h hh hExchange
          (hq.mono_set hl) (htq.mono_set hl))
    _ = _ := by
      rw [← mul_add]
      congr 1
      exact stripCell_integral (fun z => |q (horizontalShift h z)-q z|) a d h
        (by simpa only [IntegrableOn, Pi.sub_apply] using (htq.sub hq).abs)

/-- The complete finite absolute-difference row contracts the actual L1 strip increment.
    This is unwrapped geometry; cyclic indexing is not assumed or silently supplied. -/
theorem strip_mass_variation_le (q : ℝ × ℝ → ℝ) (d h : ℝ) (hh : 0 ≤ h) (n : ℕ)
    (hExchange : ∀ᵐ z ∂plane, q z.swap = q z)
    (hq : IntegrableOn q (strip d h n) plane)
    (htq : IntegrableOn (fun z => q (horizontalShift h z)) (strip d h n) plane) :
    (∑ i ∈ Finset.range n,
      (|triangleMass q h ((i : ℝ)*h+h) ((i : ℝ)*h+d) -
          triangleMass q h ((i : ℝ)*h) ((i : ℝ)*h+d)| +
       |triangleMass q h ((i : ℝ)*h+d+h) ((i : ℝ)*h+h) -
          triangleMass q h ((i : ℝ)*h+d+h) ((i : ℝ)*h)|)) ≤
      (1/h) * ∫ z in strip d h n, |q (horizontalShift h z)-q z| ∂plane := by
  have hc (i : ℕ) (hi : i ∈ Finset.range n) : stripCell ((i : ℝ)*h) d h ⊆ strip d h n := by
    rw [← strip_cover d h hh n]
    intro z hz
    exact Set.mem_iUnion.2 ⟨i,Set.mem_iUnion.2 ⟨hi,hz⟩⟩
  calc
    _ ≤ ∑ i ∈ Finset.range n,
        (1/h) * ∫ z in stripCell ((i : ℝ)*h) d h, |q (horizontalShift h z)-q z| ∂plane := by
      apply Finset.sum_le_sum
      intro i hi
      exact stripCell_mass_variation_le q ((i : ℝ)*h) d h hh hExchange
        (hq.mono_set (hc i hi)) (htq.mono_set (hc i hi))
    _ = _ := by
      rw [strip_integral_eq_sum (fun z => |q (horizontalShift h z)-q z|) d h hh n
        (by simpa only [IntegrableOn, Pi.sub_apply] using (htq.sub hq).abs), Finset.mul_sum]

/-- The actual determinant-one (x,d) to (x,y) coordinate map. -/
def shear : (ℝ × ℝ) ≃ᵐ (ℝ × ℝ) where
  toFun z := (z.1,z.1+z.2)
  invFun z := (z.1,z.2-z.1)
  left_inv := by intro z; ext <;> simp
  right_inv := by intro z; ext <;> simp
  measurable_toFun := measurable_fst.prodMk (measurable_fst.add measurable_snd)
  measurable_invFun := measurable_fst.prodMk (measurable_snd.sub measurable_fst)

theorem shear_preserves : MeasurePreserving shear plane plane := by
  apply (MeasurePreserving.id (volume : Measure ℝ)).skew_product
    (measurable_fst.add measurable_snd)
  filter_upwards [] with x
  exact (measurePreserving_add_left volume x).map_eq

theorem shear_preimage_strip (d h : ℝ) (n : ℕ) :
    shear ⁻¹' strip d h n = Set.Ico 0 ((n : ℝ)*h) ×ˢ Set.Ico d (d+h) := by
  ext z
  simp [shear, strip, add_sub_cancel_left]

/-- Integrability is transported by the verified shear, rather than assumed for its output. -/
theorem shear_integrable_iff (f : ℝ × ℝ → ℝ) (d h : ℝ) (n : ℕ) :
    IntegrableOn (fun z => f (shear z))
      (Set.Ico 0 ((n : ℝ)*h) ×ˢ Set.Ico d (d+h)) plane ↔
      IntegrableOn f (strip d h n) plane := by
  have he := (shear_preserves.restrict_preimage_emb shear.measurableEmbedding (strip d h n)).integrable_comp_emb shear.measurableEmbedding (g := f)
  simpa only [shear_preimage_strip, IntegrableOn, Function.comp_def] using he

/-- Strip integration equals relative-setting averaging of the true conditional slices. -/
theorem strip_integral_shear (f : ℝ × ℝ → ℝ) (d h : ℝ) (n : ℕ)
    (hf : IntegrableOn f (strip d h n) plane) :
    (∫ z in strip d h n, f z ∂plane) =
      ∫ e in Set.Ico d (d+h), ∫ x in Set.Ico 0 ((n : ℝ)*h), f (x,x+e) := by
  have hp := (shear_integrable_iff f d h n).2 hf
  have ht := shear_preserves.setIntegral_preimage_emb shear.measurableEmbedding f (strip d h n)
  rw [shear_preimage_strip] at ht
  rw [← ht]
  change (∫ z in Set.Ico 0 ((n : ℝ)*h) ×ˢ Set.Ico d (d+h), f (shear z) ∂volume.prod volume) = _
  rw [← Measure.prod_restrict]
  have hp' : Integrable (fun z => f (shear z))
      ((volume.restrict (Set.Ico 0 ((n : ℝ)*h))).prod (volume.restrict (Set.Ico d (d+h)))) := by
    simpa only [IntegrableOn, plane, ← Measure.prod_restrict] using hp
  exact integral_prod_symm _ hp'

/-- Conditional L1 increment bounds imply the true integrated strip allowance. -/
theorem strip_increment_bound (q : ℝ × ℝ → ℝ) (d h L : ℝ) (hh : 0 ≤ h) (n : ℕ)
    (hf : IntegrableOn (fun z => |q (horizontalShift h z)-q z|) (strip d h n) plane)
    (hSlice : ∀ᵐ e ∂volume.restrict (Set.Ico d (d+h)),
      (∫ x in Set.Ico 0 ((n : ℝ)*h), |q (x+h,x+e)-q (x,x+e)|) ≤ 2*h*L) :
    (∫ z in strip d h n, |q (horizontalShift h z)-q z| ∂plane) ≤ 2*h*h*L := by
  have hp := (shear_integrable_iff (fun z => |q (horizontalShift h z)-q z|) d h n).2 hf
  have hp' : Integrable (fun z => |q (horizontalShift h (shear z))-q (shear z)|)
      ((volume.restrict (Set.Ico 0 ((n : ℝ)*h))).prod (volume.restrict (Set.Ico d (d+h)))) := by
    simpa only [IntegrableOn, plane, ← Measure.prod_restrict] using hp
  rw [strip_integral_shear _ d h n hf]
  calc
    _ ≤ ∫ e in Set.Ico d (d+h), (2*h*L) :=
      integral_mono_ae hp'.integral_prod_right (integrable_const _) hSlice
    _ = 2*h*h*L := by
      simp [Real.volume_real_Ico, max_eq_left hh]
      ring

/-- The actual unwrapped T4 row follows from conditional finite increments, not a finite-row premise. -/
theorem triangle_sensitivity_row (q : ℝ × ℝ → ℝ) (d h L : ℝ) (hh : 0 < h) (n : ℕ)
    (hExchange : ∀ᵐ z ∂plane, q z.swap = q z)
    (hq : IntegrableOn q (strip d h n) plane)
    (htq : IntegrableOn (fun z => q (horizontalShift h z)) (strip d h n) plane)
    (hSlice : ∀ᵐ e ∂volume.restrict (Set.Ico d (d+h)),
      (∫ x in Set.Ico 0 ((n : ℝ)*h), |q (x+h,x+e)-q (x,x+e)|) ≤ 2*h*L) :
    (∑ i ∈ Finset.range n,
      (|triangleMass q h ((i : ℝ)*h+h) ((i : ℝ)*h+d) -
          triangleMass q h ((i : ℝ)*h) ((i : ℝ)*h+d)| +
       |triangleMass q h ((i : ℝ)*h+d+h) ((i : ℝ)*h+h) -
          triangleMass q h ((i : ℝ)*h+d+h) ((i : ℝ)*h)|)) ≤ 2*h*L := by
  have hb := strip_increment_bound q d h L hh.le n
    (by simpa only [IntegrableOn, Pi.sub_apply] using (htq.sub hq).abs) hSlice
  calc
    _ ≤ (1/h) * ∫ z in strip d h n, |q (horizontalShift h z)-q z| ∂plane :=
      strip_mass_variation_le q d h hh.le n hExchange hq htq
    _ ≤ (1/h) * (2*h*h*L) := mul_le_mul_of_nonneg_left hb (one_div_nonneg.mpr hh.le)
    _ = 2*h*L := by field_simp

def verticalShift (t : ℝ) (z : ℝ × ℝ) : ℝ × ℝ := (z.1,z.2+t)

theorem verticalShift_preserves (t : ℝ) : MeasurePreserving (verticalShift t) plane plane :=
  (MeasurePreserving.id volume).prod (measurePreserving_add_right (volume : Measure ℝ) t)

theorem verticalShift_embedding (t : ℝ) : MeasurableEmbedding (verticalShift t) := by
  change MeasurableEmbedding (fun z : ℝ × ℝ => (z.1,z.2+t))
  simpa only [MeasurableEquiv.coe_addRight, Prod.add_def, add_zero] using
    (MeasurableEquiv.addRight ((0 : ℝ),t)).measurableEmbedding

theorem upperCell_preimage_vertical (a b h t : ℝ) :
    verticalShift t ⁻¹' upperCell a (b+t) h = upperCell a b h := by
  ext z
  simp only [upperCell, rectangle, verticalShift, Set.mem_preimage, Set.mem_inter_iff,
    Set.mem_prod, Set.mem_Ico, Set.mem_ofPred_eq]
  constructor
  · rintro ⟨⟨ha,⟨hb0,hb1⟩⟩,hd⟩
    exact ⟨⟨ha,⟨by linarith,by linarith⟩⟩,by linarith⟩
  · rintro ⟨⟨ha,⟨hb0,hb1⟩⟩,hd⟩
    exact ⟨⟨ha,⟨by linarith,by linarith⟩⟩,by linarith⟩

theorem upper_integral_vertical (q : ℝ × ℝ → ℝ) (a b h t : ℝ) :
    (∫ z in upperCell a (b+t) h, q z ∂plane) =
      ∫ z in upperCell a b h, q (verticalShift t z) ∂plane := by
  have ht := (verticalShift_preserves t).setIntegral_preimage_emb
    (verticalShift_embedding t) q (upperCell a (b+t) h)
  rw [upperCell_preimage_vertical] at ht
  exact ht.symm

/-- Periodicity of the actual kernel yields horizontal periodicity of triangle masses. -/
theorem triangleMass_periodic_left (q : ℝ × ℝ → ℝ) (h H b : ℝ)
    (hPeriod : ∀ᵐ z ∂plane, q (horizontalShift H z) = q z) :
    Function.Periodic (fun a => triangleMass q h a b) H := by
  intro a
  dsimp only [triangleMass]
  rw [upper_integral_horizontal q a b h H]
  congr 1
  exact integral_congr_ae (ae_restrict_of_ae hPeriod)

/-- Periodicity of the actual kernel yields vertical periodicity of triangle masses. -/
theorem triangleMass_periodic_right (q : ℝ × ℝ → ℝ) (h H a : ℝ)
    (hPeriod : ∀ᵐ z ∂plane, q (verticalShift H z) = q z) :
    Function.Periodic (fun b => triangleMass q h a b) H := by
  intro b
  dsimp only [triangleMass]
  rw [upper_integral_vertical q a b h H]
  congr 1
  exact integral_congr_ae (ae_restrict_of_ae hPeriod)

/-- Literal finite cyclic matrix coefficients, defined by actual upper-triangle integrals. -/
def cyclicMass (q : ℝ × ℝ → ℝ) (h : ℝ) (n i j : ℕ) : ℝ :=
  triangleMass q h (((i % n : ℕ) : ℝ)*h) (((j % n : ℕ) : ℝ)*h)

/-- The finite modulo indices agree with unwrapped cells because kernel periodicity is proved to descend. -/
theorem cyclicMass_eq (q : ℝ × ℝ → ℝ) (h : ℝ) (n i j : ℕ)
    (hPX : ∀ᵐ z ∂plane, q (horizontalShift ((n : ℝ)*h) z) = q z)
    (hPY : ∀ᵐ z ∂plane, q (verticalShift ((n : ℝ)*h) z) = q z) :
    cyclicMass q h n i j = triangleMass q h ((i : ℝ)*h) ((j : ℝ)*h) := by
  have hx (b : ℝ) : Function.Periodic (fun r : ℕ => triangleMass q h ((r : ℝ)*h) b) n := by
    intro r
    simpa only [Nat.cast_add, add_mul] using
      triangleMass_periodic_left q h ((n : ℝ)*h) b hPX ((r : ℝ)*h)
  have hy (a : ℝ) : Function.Periodic (fun r : ℕ => triangleMass q h a ((r : ℝ)*h)) n := by
    intro r
    simpa only [Nat.cast_add, add_mul] using
      triangleMass_periodic_right q h ((n : ℝ)*h) a hPY ((r : ℝ)*h)
  unfold cyclicMass
  rw [(hx (((j % n : ℕ) : ℝ)*h)).map_mod_nat, (hy ((i : ℝ)*h)).map_mod_nat]

/-- Nonnegative kernels give nonnegative literal triangle coefficients. -/
theorem cyclicMass_nonneg (q : ℝ × ℝ → ℝ) (h : ℝ) (hh : 0 ≤ h) (n i j : ℕ)
    (hNonneg : ∀ᵐ z ∂plane, 0 ≤ q z) : 0 ≤ cyclicMass q h n i j := by
  unfold cyclicMass triangleMass
  exact mul_nonneg (one_div_nonneg.mpr hh) (integral_nonneg_of_ae (ae_restrict_of_ae hNonneg))

/-- The paper's exact T3 row in literal cyclic matrix indices. -/
theorem cyclic_marginal_row (q : ℝ × ℝ → ℝ) (h : ℝ) (hh : 0 < h) (n i : ℕ)
    (hPX : ∀ᵐ z ∂plane, q (horizontalShift ((n : ℝ)*h) z) = q z)
    (hPY : ∀ᵐ z ∂plane, q (verticalShift ((n : ℝ)*h) z) = q z)
    (hExchange : ∀ᵐ z ∂plane, q z.swap = q z)
    (hq : IntegrableOn q (Set.Ico ((i : ℝ)*h) ((i : ℝ)*h+h) ×ˢ Set.Ico 0 ((n : ℝ)*h)) plane)
    (hMarginal : ∀ᵐ x ∂volume.restrict (Set.Ico ((i : ℝ)*h) ((i : ℝ)*h+h)),
      (∫ y in Set.Ico 0 ((n : ℝ)*h), q (x,y)) = 1) :
    (∑ j ∈ Finset.range n, (cyclicMass q h n i j + cyclicMass q h n j i)) = 1 := by
  simp_rw [cyclicMass_eq q h n _ _ hPX hPY]
  exact triangle_row_normalization q ((i : ℝ)*h) h hh n hq hExchange hMarginal

/-- The exact T4 cyclic finite row, derived from real triangles and conditional L1 increments. -/
theorem cyclic_sensitivity_row (q : ℝ × ℝ → ℝ) (h L : ℝ) (hh : 0 < h) (n k : ℕ)
    (hPX : ∀ᵐ z ∂plane, q (horizontalShift ((n : ℝ)*h) z) = q z)
    (hPY : ∀ᵐ z ∂plane, q (verticalShift ((n : ℝ)*h) z) = q z)
    (hExchange : ∀ᵐ z ∂plane, q z.swap = q z)
    (hq : IntegrableOn q (strip ((k : ℝ)*h) h n) plane)
    (htq : IntegrableOn (fun z => q (horizontalShift h z)) (strip ((k : ℝ)*h) h n) plane)
    (hSlice : ∀ᵐ e ∂volume.restrict (Set.Ico ((k : ℝ)*h) ((k : ℝ)*h+h)),
      (∫ x in Set.Ico 0 ((n : ℝ)*h), |q (x+h,x+e)-q (x,x+e)|) ≤ 2*h*L) :
    (∑ i ∈ Finset.range n,
      (|cyclicMass q h n (i+1) (i+k) - cyclicMass q h n i (i+k)| +
       |cyclicMass q h n (i+k+1) (i+1) - cyclicMass q h n (i+k+1) i|)) ≤ 2*h*L := by
  simp_rw [cyclicMass_eq q h n _ _ hPX hPY]
  simpa only [Nat.cast_add, Nat.cast_one, add_mul, one_mul] using
    triangle_sensitivity_row q ((k : ℝ)*h) h L hh n hExchange hq htq hSlice

end Hour.TriangleProjection
