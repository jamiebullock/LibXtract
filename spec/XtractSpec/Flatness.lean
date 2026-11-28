/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib

/-!
# The flatness of a spectrum

The definition in `src/features.json` of `tonality`, which takes the flatness
of a spectrum in decibels as its argument and no data. It is stated over any
ordered field: over ℝ it is the specification, and over ℚ it computes, which
gives its value at a double exactly.
-/

namespace XtractSpec

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The flatness in decibels given over -60, and at most 1. -/
def tonality (flatnessDb : α) : α :=
  min (flatnessDb / -60) 1

end Ordered

/-! ## Evaluation over ℚ -/

theorem tonality_cast (flatnessDb : ℚ) :
    tonality (flatnessDb : ℝ) = ((tonality flatnessDb : ℚ) : ℝ) := by
  simp [tonality]

/-!
## Range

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

end XtractSpec
