/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.LogarithmBounds

/-!
# The logarithm of each value of a series

The definition in `src/features.json` of `log`: the natural logarithm of one
more than each value times a factor. A logarithm has no rational value to
compute. A theorem about a record has a theorem for each value, which
compares the bounds that the kernel computes for the logarithm, by
`LogarithmBounds.lean`, with the expected value. `compressed_eachWithin`
gathers them into a statement about the list.

Where the product of a value by the factor is large, as it is where the
library's product overflows, a theorem states the product as a rational from
1 to 2 times a power of 2, the bounds of its logarithm are those of the
logarithm of the rational and that power times those of the logarithm of 2,
and `log_one_add_between` gives how far above it the logarithm of one more
is.

The definition is the feature's only where the library gives a result, which
is for a factor above 0 and values at or above 0.
-/

namespace XtractSpec

/-- The natural logarithm of one more than each value times the factor. -/
noncomputable def compressed (factor : ℝ) (xs : List ℝ) : List ℝ :=
  xs.map fun x => Real.log (1 + factor * x)

/-!
## Laws

The laws that `src/features.json` states under `invariance`, and the sign of
the result.
-/

/-- `order`: reordered. -/
theorem compressed_perm {xs ys : List ℝ} (factor : ℝ) (h : xs.Perm ys) :
    (compressed factor xs).Perm (compressed factor ys) :=
  h.map _

/-- `reversal`: reversed. -/
theorem compressed_reverse (factor : ℝ) (xs : List ℝ) :
    compressed factor xs.reverse = (compressed factor xs).reverse :=
  List.map_reverse

/-- A factor above 0 and values at or above 0 give results at or above 0. -/
theorem compressed_nonneg {factor : ℝ} {xs : List ℝ} (hf : 0 < factor) (hx : ∀ x ∈ xs, 0 ≤ x) :
    ∀ y ∈ compressed factor xs, 0 ≤ y := by
  intro y hy
  obtain ⟨x, hmem, rfl⟩ := List.mem_map.mp hy
  exact Real.log_nonneg (by nlinarith [hx x hmem])

/-! ## A value between two rationals -/

/-- The logarithm of one more than a product above 0 is at least the logarithm of the product,
and above it by at most one over the product. -/
theorem log_one_add_between {p : ℝ} (hp : 0 < p) :
    Real.log p ≤ Real.log (1 + p) ∧ Real.log (1 + p) ≤ Real.log p + 1 / p := by
  constructor
  · exact Real.log_le_log hp (by linarith)
  · have split : 1 + p = p * (1 + 1 / p) := by field_simp; ring
    rw [split, Real.log_mul hp.ne' (by positivity)]
    have := Real.log_le_sub_one_of_pos (show 0 < 1 + 1 / p by positivity)
    linarith

/-- One result is within a bound of an expected value when the bounds of the logarithm are. -/
theorem compressed_term_within {factor x q d ε : ℚ} (hq : 1 + factor * x = q) (positive : 0 < q)
    (hd : d - ε ≤ (logBounds q).1 ∧ (logBounds q).2 ≤ d + ε) :
    |Real.log (1 + (factor : ℝ) * (x : ℝ)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have cast : (1 : ℝ) + (factor : ℝ) * (x : ℝ) = (q : ℝ) := by exact_mod_cast hq
  rw [cast]
  exact within_of_bounds (between_log_rat positive) hd

/-- The logarithm of one more than a product above 0 is at most the product, and at least the
product over one more than it. -/
theorem log_one_add_near {p : ℝ} (hp : 0 < p) :
    p / (1 + p) ≤ Real.log (1 + p) ∧ Real.log (1 + p) ≤ p := by
  constructor
  · have lower := Real.one_sub_inv_le_log_of_pos (show 0 < 1 + p by positivity)
    have same : 1 - (1 + p)⁻¹ = p / (1 + p) := by field_simp; ring
    rw [same] at lower
    exact lower
  · have upper := Real.log_le_sub_one_of_pos (show 0 < 1 + p by positivity)
    linarith

/-- One result is within a bound of an expected value when the product and the product over
one more than it are, which the logarithm of one more than the product is between. -/
theorem compressed_small_within {factor x p d ε : ℚ} (hp : factor * x = p) (positive : 0 < p)
    (hd : d - ε ≤ p / (1 + p) ∧ p ≤ d + ε) :
    |Real.log (1 + (factor : ℝ) * (x : ℝ)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have cast : (factor : ℝ) * (x : ℝ) = (p : ℝ) := by exact_mod_cast hp
  obtain ⟨below, above⟩ := log_one_add_near (show (0 : ℝ) < (p : ℝ) by exact_mod_cast positive)
  have low : (d : ℝ) - ε ≤ (p : ℝ) / (1 + p) := by exact_mod_cast hd.1
  have high : (p : ℝ) ≤ d + ε := by exact_mod_cast hd.2
  rw [cast, abs_le]
  constructor <;> linarith

/-- A value of 0 has a result of 0. -/
theorem compressed_zero_within (factor : ℚ) :
    |Real.log (1 + (factor : ℝ) * ((0 : ℚ) : ℝ)) - ((0 : ℚ) : ℝ)| ≤ ((0 : ℚ) : ℝ) := by
  simp

/-- The bounds of the logarithm of `m` times 2 to the power `e`: those of the logarithm of `m`
and `e` times those of the logarithm of 2. -/
def scaledLogBounds (m : ℚ) (e : ℕ) : ℚ × ℚ :=
  Bounds.add (logBounds m) (Bounds.mul (Bounds.exactly e) (logBounds 2))

/-- The same for a product stated as `m` times a power of 2, with the bounds of the logarithm
of the product: the logarithm of one more is above that by at most one over the product. -/
theorem compressed_large_within {factor x m d ε : ℚ} {e : ℕ} (hm : 0 < m)
    (hp : factor * x = m * 2 ^ e)
    (hd : d - ε ≤ (scaledLogBounds m e).1 ∧
      (scaledLogBounds m e).2 + 1 / (m * 2 ^ e) ≤ d + ε) :
    |Real.log (1 + (factor : ℝ) * (x : ℝ)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have positive : (0 : ℝ) < (m : ℝ) * 2 ^ e := by positivity
  have cast : (factor : ℝ) * (x : ℝ) = (m : ℝ) * 2 ^ e := by exact_mod_cast hp
  have product : Real.log ((m : ℝ) * 2 ^ e) = Real.log (m : ℝ) + e * Real.log 2 := by
    rw [Real.log_mul (by exact_mod_cast hm.ne') (by positivity), Real.log_pow]
  have power := between_exactly (e : ℚ)
  rw [Rat.cast_natCast] at power
  have enclosure : Between (Real.log (m : ℝ) + e * Real.log 2) (scaledLogBounds m e) :=
    between_add (between_log_rat hm) (between_mul power between_log_two)
  obtain ⟨below, above⟩ := log_one_add_between positive
  rw [product] at below above
  have low : (d : ℝ) - ε ≤ ((scaledLogBounds m e).1 : ℝ) := by exact_mod_cast hd.1
  have high : ((scaledLogBounds m e).2 : ℝ) + 1 / ((m : ℝ) * 2 ^ e) ≤ d + ε := by
    exact_mod_cast hd.2
  rw [cast, abs_le]
  constructor <;> linarith [enclosure.1, enclosure.2]

/-- The results are within the bounds of the expected values when each is, in order. -/
theorem compressed_eachWithin {factor : ℚ} {xs : List ℚ} {expected : List (ℚ × ℚ)}
    (h : List.Forall₂ (fun (x : ℚ) (p : ℚ × ℚ) =>
      |Real.log (1 + (factor : ℝ) * (x : ℝ)) - (p.1 : ℝ)| ≤ (p.2 : ℝ)) xs expected) :
    EachWithin (compressed (factor : ℝ) (xs.map (↑))) expected := by
  induction h with
  | nil => exact ⟨rfl, by simp [compressed]⟩
  | cons head _ ih =>
    refine ⟨by simpa [compressed] using ih.1, ?_⟩
    intro pair hpair
    simp only [compressed, List.map_cons, List.zip_cons_cons, List.mem_cons] at hpair
    rcases hpair with rfl | hrest
    · exact head
    · exact ih.2 pair hrest

end XtractSpec
