import Hour.FiniteDuality

namespace Hour.SparseColumns

/-- A column's sparse row incidences, before multiplication by dual weights. -/
abbrev Column := List (Nat × Int)

/-- Exact integer arithmetic over a literal dual vector and row incidences. -/
def columnSum (dual : Array Int) (column : Column) : Int :=
  (column.map (fun term => dual[term.1]?.getD 0 * term.2)).sum

def checkColumn (dual : Array Int) (column : Column) (bound : Int) : Bool :=
  decide (columnSum dual column ≤ bound)

theorem checkColumn_sound (dual : Array Int) (column : Column) (bound : Int)
    (h : checkColumn dual column bound = true) : columnSum dual column ≤ bound := by
  exact of_decide_eq_true h

/-- Every stored incidence must refer to an actual row, avoiding silent default weights. -/
def validIndices (dual : Array Int) (column : Column) : Bool :=
  column.all (fun term => decide (term.1 < dual.size))

theorem validIndices_sound (dual : Array Int) (column : Column)
    (h : validIndices dual column = true) : ∀ term ∈ column, term.1 < dual.size := by
  simpa [validIndices, List.all_eq_true] using h

/-- One chunk records literal columns with their literal objective coefficient. -/
def checkChunk (dual : Array Int) (columns : List (Column × Int)) : Bool :=
  columns.all (fun x => validIndices dual x.1 && checkColumn dual x.1 x.2)

theorem checkChunk_sound (dual : Array Int) (columns : List (Column × Int))
    (h : checkChunk dual columns = true) :
    ∀ entry ∈ columns,
      (∀ term ∈ entry.1, term.1 < dual.size) ∧ columnSum dual entry.1 ≤ entry.2 := by
  intro entry he
  have ha : validIndices dual entry.1 = true ∧ checkColumn dual entry.1 entry.2 = true := by
    have hx := (List.all_eq_true.mp h) entry he
    simpa only [Bool.and_eq_true] using hx
  exact ⟨validIndices_sound dual entry.1 ha.1, checkColumn_sound dual entry.1 entry.2 ha.2⟩

/-- The matrix entry represented by a sparse column, retaining repeated incidences. -/
def coefficient (column : Column) (row : Nat) : Int :=
  (column.map (fun term => if term.1 = row then term.2 else 0)).sum

/-- Sparse column evaluation is exactly the ordinary finite matrix column product. -/
theorem columnSum_eq_matrix (dual : Array Int) (column : Column)
    (hvalid : ∀ term ∈ column, term.1 < dual.size) :
    columnSum dual column =
      ∑ row : Fin dual.size, dual[row.val] * coefficient column row.val := by
  induction column with
  | nil => simp [columnSum, coefficient]
  | cons term rest ih =>
    have ht : term.1 < dual.size := hvalid term (by simp)
    have hr : ∀ t ∈ rest, t.1 < dual.size := fun t h => hvalid t (by simp [h])
    have hsingle :
        (∑ row : Fin dual.size, dual[row.val] * (if term.1 = row.val then term.2 else 0)) =
        dual[term.1]?.getD 0 * term.2 := by
      rw [Finset.sum_eq_single (⟨term.1, ht⟩ : Fin dual.size)]
      · simp [ht]
      · intro row _ hne
        have hne' : term.1 ≠ row.val := by
          intro he
          apply hne
          apply Fin.ext
          exact he.symm
        simp [hne']
      · simp
    simp only [columnSum, coefficient, List.map_cons, List.sum_cons, mul_add,
      Finset.sum_add_distrib]
    rw [hsingle]
    exact congrArg (fun value => dual[term.1]?.getD 0 * term.2 + value) (ih hr)

/-- Kernel-checked sparse integer columns give weak duality for real primal variables.
    The weighted-row premise follows from equality rows or correctly signed inequality rows. -/
theorem sparse_real_weak_duality {V : Type*} [Fintype V]
    (dual : Array Int) (columns : V → Column) (bound : V → Int)
    (hvalid : ∀ j term, term ∈ columns j → term.1 < dual.size)
    (hcolumn : ∀ j, columnSum dual (columns j) ≤ bound j)
    (rhs : Fin dual.size → ℝ) (x : V → ℝ)
    (hx : ∀ j, 0 ≤ x j)
    (hrows : ∀ row : Fin dual.size,
      (dual[row.val] : ℝ) * rhs row ≤
        (dual[row.val] : ℝ) * ∑ j, (coefficient (columns j) row.val : ℝ) * x j) :
    (∑ row : Fin dual.size, (dual[row.val] : ℝ) * rhs row) ≤
      ∑ j, (bound j : ℝ) * x j := by
  have hcol (j : V) :
      (∑ row : Fin dual.size, (dual[row.val] : ℝ) *
        (coefficient (columns j) row.val : ℝ)) ≤ (bound j : ℝ) := by
    have hi := hcolumn j
    rw [columnSum_eq_matrix dual (columns j) (hvalid j)] at hi
    exact_mod_cast hi
  calc
    (∑ row : Fin dual.size, (dual[row.val] : ℝ) * rhs row) ≤
        ∑ row : Fin dual.size, (dual[row.val] : ℝ) *
          ∑ j, (coefficient (columns j) row.val : ℝ) * x j :=
      Finset.sum_le_sum (fun row _ => hrows row)
    _ = ∑ j, (∑ row : Fin dual.size, (dual[row.val] : ℝ) *
        (coefficient (columns j) row.val : ℝ)) * x j :=
      FiniteDuality.weighted_rows _ _ _
    _ ≤ ∑ j, (bound j : ℝ) * x j :=
      Finset.sum_le_sum (fun j _ => mul_le_mul_of_nonneg_right (hcol j) (hx j))

/-- Conventional equality/upper-bound feasibility supplies the weighted-row premise. -/
theorem sparse_mixed_weak_duality {V : Type*} [Fintype V]
    (dual : Array Int) (columns : V → Column) (bound : V → Int) (equalityCount : Nat)
    (hvalid : ∀ j term, term ∈ columns j → term.1 < dual.size)
    (hcolumn : ∀ j, columnSum dual (columns j) ≤ bound j)
    (hsigns : ∀ row : Fin dual.size, equalityCount ≤ row.val → dual[row.val] ≤ 0)
    (rhs : Fin dual.size → ℝ) (x : V → ℝ) (hx : ∀ j, 0 ≤ x j)
    (heq : ∀ row : Fin dual.size, row.val < equalityCount →
      (∑ j, (coefficient (columns j) row.val : ℝ) * x j) = rhs row)
    (hub : ∀ row : Fin dual.size, equalityCount ≤ row.val →
      (∑ j, (coefficient (columns j) row.val : ℝ) * x j) ≤ rhs row) :
    (∑ row : Fin dual.size, (dual[row.val] : ℝ) * rhs row) ≤
      ∑ j, (bound j : ℝ) * x j := by
  apply sparse_real_weak_duality dual columns bound hvalid hcolumn rhs x hx
  intro row
  by_cases hrow : row.val < equalityCount
  · rw [heq row hrow]
  · have hr : equalityCount ≤ row.val := Nat.le_of_not_gt hrow
    have hz : (dual[row.val] : ℝ) ≤ 0 := by exact_mod_cast hsigns row hr
    exact mul_le_mul_of_nonpos_left (hub row hr) hz

end Hour.SparseColumns
