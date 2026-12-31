/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Constants

/-!
# The flatness of a spectrum

The definitions in `src/features.json` of `flatness`, `flatness_db` and
`tonality`. `flatness` takes the coefficients of a spectrum. The other two
take their argument and no data: the flatness of a spectrum, and that
flatness in decibels.

`flatness` is a geometric mean over an arithmetic mean, and the geometric
mean is a root of a rational. A theorem about a record compares powers: the
flatness is within a bound of an expected value when the product of the
coefficients is between the expected value less the bound and the expected
value and the bound, each times the mean and to the power of the count.
Those are rationals, which the kernel compares. The definition is the
feature's only where the library gives a result: it gives none when no
coefficient is above 0, where the definition here is 0, and refuses a
coefficient below 0.

`tonality` is stated over any ordered field: over ℝ it is the specification,
and over ℚ it computes, which gives its value at a double exactly.
`flatness_db` is a logarithm, which has no rational value to compute. A
theorem about a record places it between the two rationals that the kernel
computes for it by the bounds of `Constants.lean`, and compares those with
the expected value.
-/

namespace XtractSpec

/-!
## The flatness
-/

/-- The geometric mean of the coefficients over their arithmetic mean, and 0 when a coefficient
is 0 or below. -/
noncomputable def flatness (xs : List ℝ) : ℝ :=
  if ∃ x ∈ xs, x ≤ 0 then 0 else xs.prod ^ ((xs.length : ℝ)⁻¹) / (xs.sum / xs.length)

theorem flatness_eq_zero {xs : List ℝ} (h : ∃ x ∈ xs, x ≤ 0) : flatness xs = 0 := by
  simp only [flatness, h, ↓reduceIte]

theorem flatness_of_pos {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) :
    flatness xs = xs.prod ^ ((xs.length : ℝ)⁻¹) / (xs.sum / xs.length) := by
  have none : ¬∃ x ∈ xs, x ≤ 0 := by
    rintro ⟨x, hx, nonpos⟩
    exact absurd (h x hx) (not_lt.mpr nonpos)
  simp only [flatness, none, ↓reduceIte]

/-! ### Range -/

/-- The geometric mean of coefficients above 0 is at most their arithmetic mean. -/
theorem geometric_le_arithmetic {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) (hne : xs ≠ []) :
    xs.prod ^ ((xs.length : ℝ)⁻¹) ≤ xs.sum / xs.length := by
  have means := Real.geom_mean_le_arith_mean (Finset.univ : Finset (Fin xs.length)) (fun _ => 1)
    (fun i => xs[i.1]) (fun _ _ => zero_le_one)
    (by simpa using List.length_pos_iff.mpr hne)
    (fun i _ => (h _ (List.getElem_mem i.2)).le)
  simpa [Fin.prod_univ_getElem, Fin.sum_univ_getElem] using means

/-- The range that `src/features.json` states for the result. -/
theorem flatness_nonneg (xs : List ℝ) : 0 ≤ flatness xs := by
  by_cases h : ∃ x ∈ xs, x ≤ 0
  · rw [flatness_eq_zero h]
  · have positive : ∀ x ∈ xs, 0 < x := fun x hx => not_le.mp fun le => h ⟨x, hx, le⟩
    rw [flatness_of_pos positive]
    exact div_nonneg (Real.rpow_nonneg (List.prod_pos positive).le _)
      (div_nonneg (List.sum_nonneg fun x hx => (positive x hx).le) (Nat.cast_nonneg _))

theorem flatness_le_one (xs : List ℝ) : flatness xs ≤ 1 := by
  by_cases h : ∃ x ∈ xs, x ≤ 0
  · rw [flatness_eq_zero h]
    exact zero_le_one
  · have positive : ∀ x ∈ xs, 0 < x := fun x hx => not_le.mp fun le => h ⟨x, hx, le⟩
    rw [flatness_of_pos positive]
    rcases eq_or_ne xs [] with rfl | hne
    · simp
    · have mean : 0 < xs.sum / xs.length :=
        div_pos (List.sum_pos xs positive hne) (by exact_mod_cast List.length_pos_iff.mpr hne)
      rw [div_le_one mean]
      exact geometric_le_arithmetic positive hne

/-! ### Evaluation over ℚ -/

/-- The flatness of coefficients above 0 is within a bound of an expected value when the
product of the coefficients is between two powers: the expected value less the bound, and the
expected value and the bound, each times the mean and to the power of the count. -/
theorem flatness_within_of_rat {xs : List ℚ} {d ε : ℚ} (hpos : ∀ x ∈ xs, 0 < x) (hne : xs ≠ [])
    (hε : 0 ≤ ε) (hd : 0 ≤ d - ε)
    (lower : ((d - ε) * (xs.sum / xs.length)) ^ xs.length ≤ xs.prod)
    (upper : xs.prod ≤ ((d + ε) * (xs.sum / xs.length)) ^ xs.length) :
    |flatness (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have count : xs.length ≠ 0 := by simpa using hne
  have positive : ∀ x ∈ (xs.map (↑) : List ℝ), 0 < x := by
    intro x hx
    obtain ⟨q, hq, rfl⟩ := List.mem_map.mp hx
    exact_mod_cast hpos q hq
  have mean : (0 : ℚ) < xs.sum / xs.length :=
    div_pos (List.sum_pos xs hpos hne) (by exact_mod_cast Nat.pos_of_ne_zero count)
  have meanR : (0 : ℝ) < (xs.sum : ℝ) / xs.length := by exact_mod_cast mean
  rw [flatness_of_pos positive, ← Rat.cast_list_prod, ← Rat.cast_list_sum, List.length_map]
  have low : (d : ℝ) - ε ≤ (xs.prod : ℝ) ^ ((xs.length : ℝ)⁻¹) / ((xs.sum : ℝ) / xs.length) := by
    have base : (0 : ℝ) ≤ ((d : ℝ) - ε) * ((xs.sum : ℝ) / xs.length) :=
      mul_nonneg (by exact_mod_cast hd) meanR.le
    rw [le_div_iff₀ meanR, ← Real.pow_rpow_inv_natCast base count]
    exact Real.rpow_le_rpow (pow_nonneg base _) (by exact_mod_cast lower) (by positivity)
  have high : (xs.prod : ℝ) ^ ((xs.length : ℝ)⁻¹) / ((xs.sum : ℝ) / xs.length) ≤ (d : ℝ) + ε := by
    have base : (0 : ℝ) ≤ ((d : ℝ) + ε) * ((xs.sum : ℝ) / xs.length) :=
      mul_nonneg (by exact_mod_cast (by linarith : (0 : ℚ) ≤ d + ε)) meanR.le
    rw [div_le_iff₀ meanR, ← Real.pow_rpow_inv_natCast base count]
    exact Real.rpow_le_rpow (by exact_mod_cast (List.prod_pos hpos).le) (by exact_mod_cast upper)
      (by positivity)
  rw [abs_le]
  constructor <;> linarith

/-- The flatness is an expected value whose product with the mean, to the power of the count,
is the product of the coefficients. -/
theorem flatness_eq_of_rat {xs : List ℚ} {d : ℚ} (hpos : ∀ x ∈ xs, 0 < x) (hne : xs ≠ [])
    (hd : 0 ≤ d) (h : (d * (xs.sum / xs.length)) ^ xs.length = xs.prod) :
    flatness (xs.map (↑)) = (d : ℝ) := by
  have within := flatness_within_of_rat (ε := 0) hpos hne le_rfl (by simpa using hd)
    (by simpa using h.le) (by simpa using h.ge)
  have : |flatness (xs.map (↑)) - (d : ℝ)| = 0 :=
    le_antisymm (by simpa using within) (abs_nonneg _)
  exact sub_eq_zero.mp (abs_eq_zero.mp this)

/-- A coefficient of 0 or below among rationals gives a flatness of 0. -/
theorem flatness_eq_zero_of_rat {xs : List ℚ} (h : ∃ x ∈ xs, x ≤ 0) :
    flatness (xs.map (↑)) = ((0 : ℚ) : ℝ) := by
  obtain ⟨x, hx, nonpos⟩ := h
  rw [flatness_eq_zero ⟨(x : ℝ), List.mem_map.mpr ⟨x, hx, rfl⟩, by exact_mod_cast nonpos⟩]
  simp

/-!
## The tonality
-/

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The flatness in decibels given over -60, and at most 1. -/
def tonality (flatnessDb : α) : α :=
  min (flatnessDb / -60) 1

end Ordered

/-! ### Evaluation over ℚ -/

theorem tonality_cast (flatnessDb : ℚ) :
    tonality (flatnessDb : ℝ) = ((tonality flatnessDb : ℚ) : ℝ) := by
  simp [tonality]

/-!
### Range

The range that `src/features.json` states for the result, from 0 to 1, for a
flatness in decibels in the range that it states for the argument, which is
at most 0.
-/

theorem tonality_le_one (flatnessDb : ℝ) : tonality flatnessDb ≤ 1 :=
  min_le_right _ _

theorem tonality_nonneg {flatnessDb : ℝ} (h : flatnessDb ≤ 0) : 0 ≤ tonality flatnessDb :=
  le_min (div_nonneg_of_nonpos h (by norm_num)) zero_le_one

/-- A flatness at or below -60 decibels has a tonality of 1. -/
theorem tonality_eq_one {flatnessDb : ℝ} (h : flatnessDb ≤ -60) : tonality flatnessDb = 1 := by
  apply min_eq_right
  rw [le_div_iff_of_neg (by norm_num)]
  linarith

/-!
## The flatness in decibels
-/

/-- Ten times the logarithm to base 10 of the flatness, with a flatness of 0 taken as
`2e-42`. -/
noncomputable def flatnessDb (flatness : ℝ) : ℝ :=
  10 * Real.logb 10 (if flatness = 0 then 2 / 10 ^ 42 else flatness)

/-- The range that `src/features.json` states for the result: a flatness from 0 to 1 is at
most 0 decibels. -/
theorem flatnessDb_nonpos {flatness : ℝ} (h₀ : 0 ≤ flatness) (h₁ : flatness ≤ 1) :
    flatnessDb flatness ≤ 0 := by
  unfold flatnessDb
  have level : Real.logb 10 (if flatness = 0 then 2 / 10 ^ 42 else flatness) ≤ 0 := by
    split_ifs
    · exact Real.logb_nonpos (by norm_num) (by norm_num) (by norm_num)
    · exact Real.logb_nonpos (by norm_num) h₀ h₁
  linarith

/-! ### Between two rationals -/

/-- The bounds of ten times the logarithm to base 10 of a rational above 0. -/
def decibelBounds (q : ℚ) : ℚ × ℚ :=
  Bounds.mul (Bounds.exactly 10) (Bounds.logarithmTen (q, q))

theorem between_decibels {q : ℚ} (hq : 0 < q) :
    Between (10 * Real.logb 10 (q : ℝ)) (decibelBounds q) := by
  have ten := between_exactly 10
  rw [Rat.cast_ofNat] at ten
  exact between_mul ten (between_logb_ten_rat hq)

/-- A flatness above 0 is within a bound of an expected value when the bounds of its level in
decibels are. -/
theorem flatnessDb_within {q d ε : ℚ} (hq : 0 < q)
    (hd : d - ε ≤ (decibelBounds q).1 ∧ (decibelBounds q).2 ≤ d + ε) :
    |flatnessDb (q : ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  have present : (q : ℝ) ≠ 0 := by exact_mod_cast hq.ne'
  have level : flatnessDb (q : ℝ) = 10 * Real.logb 10 (q : ℝ) := by
    simp only [flatnessDb, present, ↓reduceIte]
  rw [level]
  exact within_of_bounds (between_decibels hq) hd

/-- The same for a flatness of 0, whose level is that of `2e-42`. -/
theorem flatnessDb_zero_within {d ε : ℚ}
    (hd : d - ε ≤ (decibelBounds (2 / 10 ^ 42)).1 ∧ (decibelBounds (2 / 10 ^ 42)).2 ≤ d + ε) :
    |flatnessDb 0 - (d : ℝ)| ≤ (ε : ℝ) := by
  have level : flatnessDb 0 = 10 * Real.logb 10 ((2 / 10 ^ 42 : ℚ) : ℝ) := by
    simp only [flatnessDb, ↓reduceIte]
    push_cast
    rfl
  rw [level]
  exact within_of_bounds (between_decibels (by norm_num)) hd

/-!
## The level law

`flatness_db` and `tonality` take a flatness and no data, which the level leaves as they are.
-/

/-- `level`: unit. -/
theorem flatness_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    flatness (xs.map (level * ·)) = flatness xs := by
  have below : ∀ x : ℝ, level * x ≤ 0 ↔ x ≤ 0 := fun x => by
    constructor
    · intro hx
      by_contra hc
      exact absurd hx (not_le.mpr (mul_pos h (lt_of_not_ge hc)))
    · exact fun hx => mul_nonpos_of_nonneg_of_nonpos h.le hx
  have kept : (∃ x ∈ xs.map (level * ·), x ≤ 0) ↔ (∃ x ∈ xs, x ≤ 0) := by
    simp only [List.mem_map, exists_exists_and_eq_and, below]
  cases xs with
  | nil => rfl
  | cons first rest =>
    unfold flatness
    by_cases nonpositive : ∃ x ∈ first :: rest, x ≤ 0
    · simp only [kept.mpr nonpositive, nonpositive, ↓reduceIte]
    · have mapped : ¬∃ x ∈ (first :: rest).map (level * ·), x ≤ 0 := fun e => nonpositive (kept.mp e)
      simp only [mapped, nonpositive, ↓reduceIte]
      have positive : ∀ x ∈ first :: rest, 0 < x := fun x hx =>
        lt_of_not_ge fun hle => nonpositive ⟨x, hx, hle⟩
      have product : ((first :: rest).map (level * ·)).prod =
          level ^ (first :: rest).length * (first :: rest).prod := by
        rw [List.prod_map_mul, List.map_const', List.prod_replicate, List.map_id']
      rw [product, List.length_map,
        Real.mul_rpow (pow_nonneg h.le _) (List.prod_nonneg fun x hx => (positive x hx).le),
        Real.pow_rpow_inv_natCast h.le (by simp), List.sum_map_mul_left, List.map_id',
        mul_div_assoc level (first :: rest).sum, mul_div_mul_left _ _ h.ne']

end XtractSpec
