/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Constants
import XtractSpec.SpectralMoments
import XtractSpec.Temporal

/-!
# The smoothness of a spectrum, and its irregularity

The definitions in `src/features.json` of `smoothness` and of
`irregularity_k`.

`smoothness` takes the amplitudes of the bins of a spectrum and then their
frequencies, and reads the amplitudes of the bins that are not empty, in
their order: `smoothnessOf` is stated on those. The level of an amplitude
is 20 times its logarithm to base 10, with no amplitude taken as below
`2^-52` times the largest, and the smoothness is the sum, over each level
but the first and the last, of its distance from the mean of it and its two
neighbours. Each distance is a multiple of the magnitude of one logarithm,
that of the square of an amplitude over the product of its neighbours, and
the magnitude is the logarithm of the larger of that quotient and its
inverse. The sum is then one logarithm of a product of rationals:
`smoothnessOf_eq`. A theorem about a record places that product between two
rationals, each a number from 1 to 2 times a power of 2, and LeanCert bounds
the logarithms of those, by interval arithmetic that the kernel checks. The
kernel divides the bounds by those of the logarithm of 10 in `Constants.lean`
and compares the quotients with the expected value. The definition is the
feature's only where the library gives a result, which is for three bins or
more that are not empty and a largest amplitude above 0.

`irregularity_k` takes the smoothness in decibels as its argument and no
data, and gives its logarithm to base 10. A theorem about a record places
it between two rationals that LeanCert proves it lies between, and compares
those with the expected value. The definition is the feature's only where
the feature gives a result, which is for a smoothness above 0. The library
gives no result for a smoothness of 0, where Lean's logarithm is 0.
-/

namespace XtractSpec

/-!
## The smoothness
-/

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- Each amplitude, and for one below `2^-52` times the largest, that product. -/
def floored (xs : List α) : List α :=
  xs.map fun a => max a (largest xs / 2 ^ 52)

/-- The sum, over each level but the first and the last, of its distance from the mean of it
and its two neighbours. -/
def jaggedness : List α → α
  | a :: b :: c :: rest => |b - (a + b + c) / 3| + jaggedness (b :: c :: rest)
  | _ => 0

theorem jaggedness_nonneg [IsStrictOrderedRing α] : ∀ levels : List α, 0 ≤ jaggedness levels
  | a :: b :: c :: rest => by
    rw [jaggedness]
    exact add_nonneg (abs_nonneg _) (jaggedness_nonneg (b :: c :: rest))
  | [] => by simp [jaggedness]
  | [_] => by simp [jaggedness]
  | [_, _] => by simp [jaggedness]

end Ordered

/-- The jaggedness of the levels in decibels of the amplitudes, none taken as below `2^-52`
times the largest. -/
noncomputable def smoothnessOf (amplitudes : List ℝ) : ℝ :=
  jaggedness ((floored amplitudes).map fun a => 20 * Real.logb 10 a)

/-- The smoothness of a spectrum: that of the amplitudes of its bins that are not empty, in
their order. -/
noncomputable def smoothness (xs : List ℝ) : ℝ :=
  smoothnessOf ((presentBins xs).map Prod.fst)

/-- The range that `src/features.json` states for the result. -/
theorem smoothness_nonneg (xs : List ℝ) : 0 ≤ smoothness xs :=
  jaggedness_nonneg _

/-! ### As one logarithm of a rational, which LeanCert takes -/

/-- The level of the larger of an amplitude and a floor, both above 0, is the larger of their
levels, which is the form of the definition in `src/features.json`. -/
theorem level_max {a floor : ℝ} (ha : 0 < a) (hf : 0 < floor) :
    20 * Real.logb 10 (max a floor) = max (20 * Real.logb 10 a) (20 * Real.logb 10 floor) := by
  rcases le_total a floor with h | h
  · rw [max_eq_right h, max_eq_right]
    have := Real.logb_le_logb_of_le (b := 10) (by norm_num) ha h
    linarith
  · rw [max_eq_left h, max_eq_left]
    have := Real.logb_le_logb_of_le (b := 10) (by norm_num) hf h
    linarith

/-- The product, over each amplitude but the first and the last, of the larger of two
quotients: its square over the product of its two neighbours, and that product over its
square. -/
def turns : List ℚ → ℚ
  | a :: b :: c :: rest => max (b ^ 2 / (a * c)) (a * c / b ^ 2) * turns (b :: c :: rest)
  | _ => 1

theorem one_le_turns : ∀ bs : List ℚ, (∀ b ∈ bs, 0 < b) → 1 ≤ turns bs
  | a :: b :: c :: rest, h => by
    rw [turns]
    have ha : 0 < a := h a (by simp)
    have hb : 0 < b := h b (by simp)
    have hc : 0 < c := h c (by simp)
    have rest := one_le_turns (b :: c :: rest) (fun x hx => h x (List.mem_cons_of_mem _ hx))
    have larger : 1 ≤ max (b ^ 2 / (a * c)) (a * c / b ^ 2) := by
      rcases le_total (a * c) (b ^ 2) with le | le
      · exact le_max_of_le_left ((one_le_div (by positivity)).mpr le)
      · exact le_max_of_le_right ((one_le_div (by positivity)).mpr le)
    exact one_le_mul_of_one_le_of_one_le larger rest
  | [], _ => by simp [turns]
  | [_], _ => by simp [turns]
  | [_, _], _ => by simp [turns]

theorem distance_of_levels {a b c : ℝ} (ha : 0 < a) (hb : 0 < b) (hc : 0 < c) :
    |20 * Real.logb 10 b - (20 * Real.logb 10 a + 20 * Real.logb 10 b + 20 * Real.logb 10 c) / 3| =
      20 / 3 * Real.log (max (b ^ 2 / (a * c)) (a * c / b ^ 2)) * (Real.log 10)⁻¹ := by
  have ten : 0 < Real.log 10 := Real.log_pos (by norm_num)
  have quotient : Real.log (b ^ 2 / (a * c)) = 2 * Real.log b - Real.log a - Real.log c := by
    rw [Real.log_div (by positivity) (by positivity), Real.log_pow, Real.log_mul ha.ne' hc.ne']
    push_cast
    ring
  have inverse : a * c / b ^ 2 = (b ^ 2 / (a * c))⁻¹ := by rw [inv_div]
  have larger : Real.log (max (b ^ 2 / (a * c)) (a * c / b ^ 2)) = |Real.log (b ^ 2 / (a * c))| := by
    have positive : 0 < b ^ 2 / (a * c) := by positivity
    rw [inverse]
    rcases le_total 1 (b ^ 2 / (a * c)) with le | le
    · rw [max_eq_left (le_trans (inv_le_one_of_one_le₀ le) le), abs_of_nonneg (Real.log_nonneg le)]
    · rw [max_eq_right (le_trans le ((one_le_inv₀ positive).mpr le)), Real.log_inv,
        abs_of_nonpos (Real.log_nonpos positive.le le)]
  have form : 20 * Real.logb 10 b - (20 * Real.logb 10 a + 20 * Real.logb 10 b + 20 * Real.logb 10 c) / 3 =
      20 / 3 * (Real.log 10)⁻¹ * Real.log (b ^ 2 / (a * c)) := by
    rw [quotient]
    simp only [Real.logb, div_eq_mul_inv]
    ring
  rw [form, larger, abs_mul, abs_of_nonneg (by positivity)]
  ring

theorem jaggedness_levels : ∀ bs : List ℚ, (∀ b ∈ bs, 0 < b) →
    jaggedness (bs.map fun (b : ℚ) => 20 * Real.logb 10 (b : ℝ)) =
      20 / 3 * Real.log (turns bs : ℝ) * (Real.log 10)⁻¹
  | a :: b :: c :: rest, h => by
    have ha : (0 : ℝ) < a := by exact_mod_cast h a (by simp)
    have hb : (0 : ℝ) < b := by exact_mod_cast h b (by simp)
    have hc : (0 : ℝ) < c := by exact_mod_cast h c (by simp)
    have positive : ∀ x ∈ b :: c :: rest, 0 < x := fun x hx => h x (List.mem_cons_of_mem _ hx)
    have ih := jaggedness_levels (b :: c :: rest) positive
    have tail : (0 : ℝ) < (turns (b :: c :: rest) : ℝ) := by
      exact_mod_cast lt_of_lt_of_le zero_lt_one (one_le_turns _ positive)
    have head : (0 : ℝ) < max ((b : ℝ) ^ 2 / (a * c)) (a * c / (b : ℝ) ^ 2) :=
      lt_max_of_lt_left (by positivity)
    simp only [List.map_cons] at ih ⊢
    rw [jaggedness, ih, distance_of_levels ha hb hc, turns]
    push_cast
    rw [Real.log_mul head.ne' tail.ne']
    ring
  | [], _ => by simp [jaggedness, turns]
  | [_], _ => by simp [jaggedness, turns]
  | [_, _], _ => by simp [jaggedness, turns]

theorem floored_cast (xs : List ℚ) :
    floored (xs.map (↑) : List ℝ) = (floored xs).map (↑) := by
  rw [floored, largest_cast, floored, List.map_map, List.map_map]
  apply List.map_congr_left
  intro a _
  simp only [Function.comp_apply]
  push_cast
  rfl

theorem floored_pos {xs : List ℚ} (h : 0 < largest xs) : ∀ b ∈ floored xs, 0 < b := by
  intro b hb
  obtain ⟨a, _, rfl⟩ := List.mem_map.mp hb
  exact lt_max_of_lt_right (by positivity)

/-- The smoothness of amplitudes whose largest is above 0, as one logarithm of a rational. -/
theorem smoothnessOf_eq {xs : List ℚ} (h : 0 < largest xs) :
    smoothnessOf (xs.map (↑)) = 20 / 3 * Real.log (turns (floored xs) : ℝ) * (Real.log 10)⁻¹ := by
  rw [smoothnessOf, floored_cast, List.map_map]
  exact jaggedness_levels _ (floored_pos h)

/-- The smoothness is within a bound of an expected value when the rational is between two
others, each stated as a number times a power of 2, and two rationals that have the
logarithms of those between them, each over a bound of the logarithm of 10, are within the
bound. -/
theorem smoothnessOf_within {xs : List ℚ} {below above d ε lo hi : ℚ} {e : ℕ}
    (h : 0 < largest xs) (hb : 0 < below)
    (enclosed : below * 2 ^ e ≤ turns (floored xs) ∧ turns (floored xs) ≤ above * 2 ^ e)
    (lower : (lo : ℝ) ≤ Real.log (below : ℝ) + e * Real.log 2)
    (upper : Real.log (above : ℝ) + e * Real.log 2 ≤ (hi : ℝ)) (hlo : 0 ≤ lo)
    (hd : d - ε ≤ 20 / 3 * lo / logTenAbove ∧ 20 / 3 * hi / logTenBelow ≤ d + ε) :
    |smoothnessOf (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  have product : ∀ m : ℚ, 0 < m →
      Real.log ((m * 2 ^ e : ℚ) : ℝ) = Real.log (m : ℝ) + e * Real.log 2 := by
    intro m hm
    push_cast
    rw [Real.log_mul (by exact_mod_cast hm.ne') (by positivity), Real.log_pow]
  have least : (0 : ℚ) < below * 2 ^ e := by positivity
  have turned : (0 : ℚ) < turns (floored xs) := lt_of_lt_of_le least enclosed.1
  have most : (0 : ℚ) < above :=
    (mul_pos_iff_of_pos_right (by positivity)).mp (lt_of_lt_of_le turned enclosed.2)
  have low : (lo : ℝ) ≤ Real.log (turns (floored xs) : ℝ) := by
    refine le_trans lower ?_
    rw [← product below hb]
    exact Real.log_le_log (by exact_mod_cast least) (by exact_mod_cast enclosed.1)
  have high : Real.log (turns (floored xs) : ℝ) ≤ (hi : ℝ) := by
    refine le_trans ?_ upper
    rw [← product above most]
    exact Real.log_le_log (by exact_mod_cast turned) (by exact_mod_cast enclosed.2)
  have floor : (0 : ℝ) ≤ lo := by exact_mod_cast hlo
  have tenBelow : (0 : ℝ) < (logTenBelow : ℝ) := by
    have : (0 : ℚ) < logTenBelow := by decide +kernel
    exact_mod_cast this
  obtain ⟨ten, tenAbove⟩ := logTen_between
  have tenPos : 0 < Real.log 10 := lt_of_lt_of_le tenBelow ten
  rw [smoothnessOf_eq h]
  apply within_of_between (lo := 20 / 3 * lo / logTenAbove) (hi := 20 / 3 * hi / logTenBelow) _ _ hd
  · push_cast
    rw [← div_eq_mul_inv, mul_div_assoc, mul_div_assoc]
    have nonneg : (0 : ℝ) ≤ Real.log (turns (floored xs) : ℝ) := le_trans floor low
    gcongr
  · push_cast
    rw [← div_eq_mul_inv, mul_div_assoc, mul_div_assoc]
    have nonneg : (0 : ℝ) ≤ hi := le_trans (le_trans floor low) high
    gcongr

/-- The smoothness of a spectrum of doubles is that of the amplitudes of its bins that are not
empty. -/
theorem smoothness_cast (xs : List ℚ) :
    smoothness (xs.map (↑)) = smoothnessOf (((presentBins xs).map Prod.fst).map (↑)) := by
  rw [smoothness, presentBins_cast]
  simp [List.map_map, Function.comp_def]

/-- `smoothnessOf_within` for a spectrum: the amplitudes are those of its bins that are not
empty. -/
theorem smoothness_within {xs : List ℚ} {below above d ε lo hi : ℚ} {e : ℕ}
    (h : 0 < largest ((presentBins xs).map Prod.fst)) (hb : 0 < below)
    (enclosed : below * 2 ^ e ≤ turns (floored ((presentBins xs).map Prod.fst)) ∧
      turns (floored ((presentBins xs).map Prod.fst)) ≤ above * 2 ^ e)
    (lower : (lo : ℝ) ≤ Real.log (below : ℝ) + e * Real.log 2)
    (upper : Real.log (above : ℝ) + e * Real.log 2 ≤ (hi : ℝ)) (hlo : 0 ≤ lo)
    (hd : d - ε ≤ 20 / 3 * lo / logTenAbove ∧ 20 / 3 * hi / logTenBelow ≤ d + ε) :
    |smoothness (xs.map (↑)) - (d : ℝ)| ≤ (ε : ℝ) := by
  rw [smoothness_cast]
  exact smoothnessOf_within h hb enclosed lower upper hlo hd

/-!
## The irregularity
-/

/-- The logarithm to base 10 of the smoothness. -/
noncomputable def irregularityK (smoothness : ℝ) : ℝ :=
  Real.logb 10 smoothness

/-- A smoothness of 1 decibel or more has an irregularity of 0 or more. -/
theorem irregularityK_nonneg {smoothness : ℝ} (h : 1 ≤ smoothness) :
    0 ≤ irregularityK smoothness :=
  Real.logb_nonneg (by norm_num) h

/-- A smoothness between 0 and 1 decibel has an irregularity below 0. -/
theorem irregularityK_neg {smoothness : ℝ} (h₀ : 0 < smoothness) (h₁ : smoothness < 1) :
    irregularityK smoothness < 0 :=
  Real.logb_neg (by norm_num) h₀ h₁

/-- The irregularity rises with the smoothness. -/
theorem irregularityK_lt {a b : ℝ} (ha : 0 < a) (hab : a < b) :
    irregularityK a < irregularityK b :=
  Real.logb_lt_logb (by norm_num) ha hab

/-- Ten times the smoothness is one more of irregularity. -/
theorem irregularityK_ten_mul {smoothness : ℝ} (h : 0 < smoothness) :
    irregularityK (10 * smoothness) = irregularityK smoothness + 1 := by
  unfold irregularityK
  rw [Real.logb_mul (by norm_num) h.ne', Real.logb_self_eq_one (by norm_num)]
  ring

/-! ### In natural logarithms, which LeanCert takes -/

theorem irregularityK_eq (smoothness : ℝ) :
    irregularityK smoothness = Real.log smoothness * (Real.log 10)⁻¹ := by
  rw [irregularityK, Real.logb, div_eq_mul_inv]

theorem irregularityK_within {q d ε lo hi : ℚ}
    (lower : (lo : ℝ) ≤ Real.log (q : ℝ) * (Real.log 10)⁻¹)
    (upper : Real.log (q : ℝ) * (Real.log 10)⁻¹ ≤ (hi : ℝ))
    (hd : d - ε ≤ lo ∧ hi ≤ d + ε) : |irregularityK (q : ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  rw [irregularityK_eq]
  exact within_of_between lower upper hd

/-!
## The level law

The level moves each amplitude and the floor with it, and each level in decibels by one amount,
which leaves the distance of each from the mean of it and its neighbours. `irregularity_k`
takes a smoothness and no data, which the level leaves as they are.
-/

theorem floored_scale (amplitudes : List ℝ) {level : ℝ} (h : 0 < level) :
    floored (amplitudes.map (level * ·)) = (floored amplitudes).map (level * ·) := by
  unfold floored
  rw [largest_scale amplitudes h, List.map_map, List.map_map]
  apply List.map_congr_left
  intro a _
  simp only [Function.comp_apply]
  rw [mul_div_assoc, ← mul_max_of_nonneg _ _ h.le]

theorem jaggedness_shift (shift : ℝ) :
    ∀ levels : List ℝ, jaggedness (levels.map (shift + ·)) = jaggedness levels
  | a :: b :: c :: rest => by
    have ih := jaggedness_shift shift (b :: c :: rest)
    simp only [List.map_cons, jaggedness] at ih ⊢
    rw [ih]
    congr 1
    congr 1
    ring
  | [] => rfl
  | [_] => rfl
  | [_, _] => rfl

/-- `level`: unit. The largest amplitude is above 0, where the library gives a result. -/
theorem smoothnessOf_level (amplitudes : List ℝ) {level : ℝ} (h : 0 < level)
    (positive : 0 < largest amplitudes) :
    smoothnessOf (amplitudes.map (level * ·)) = smoothnessOf amplitudes := by
  have above : ∀ f ∈ floored amplitudes, f ≠ 0 := by
    intro f hf
    obtain ⟨a, _, rfl⟩ := List.mem_map.mp hf
    exact (lt_of_lt_of_le (by positivity) (le_max_right a _)).ne'
  have levels : (floored amplitudes).map (fun f => 20 * Real.logb 10 (level * f)) =
      ((floored amplitudes).map fun f => 20 * Real.logb 10 f).map
        (20 * Real.logb 10 level + ·) := by
    rw [List.map_map]
    apply List.map_congr_left
    intro f hf
    simp only [Function.comp_apply]
    rw [Real.logb_mul h.ne' (above f hf)]
    ring
  unfold smoothnessOf
  rw [floored_scale amplitudes h, List.map_map]
  rw [show ((fun a => 20 * Real.logb 10 a) ∘ (level * ·)) =
      fun f => 20 * Real.logb 10 (level * f) from rfl, levels, jaggedness_shift]

/-- `level`: unit. The largest amplitude of the bins that are not empty is above 0, where the
library gives a result. -/
theorem smoothness_level (xs : List ℝ) {level : ℝ} (h : 0 < level)
    (positive : 0 < largest ((presentBins xs).map Prod.fst)) :
    smoothness (amplitudesTimes level xs) = smoothness xs := by
  unfold smoothness
  rw [presentBins_amplitudesTimes, List.map_map]
  rw [show (Prod.fst ∘ Prod.map (level * ·) id) = (level * ·) ∘ (Prod.fst : ℝ × ℝ → ℝ) from rfl,
    ← List.map_map, smoothnessOf_level _ h positive]

end XtractSpec
