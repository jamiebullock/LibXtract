/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Tactic
import XtractSpec.Certificate
import XtractSpec.Flatness

/-!
# Certified values of the flatness in decibels and the tonality of a spectrum

Written by `tests/reference/generate/lean_flatness.py` with the records of
`tests/reference/values/lean_flatness.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def eight_coefficients_about_1 : List ℚ :=
  [(3602879701896397 / 9007199254740992 : ℚ), (4278419646001971 / 2251799813685248 : ℚ),
    (3 / 4 : ℚ), (3602879701896397 / 1125899906842624 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (2476979795053773 / 2251799813685248 : ℚ),
    (5854679515581645 / 2251799813685248 : ℚ), (8106479329266893 / 9007199254740992 : ℚ)]

theorem flatness_eight_coefficients_about_1 :
    |flatness (eight_coefficients_about_1.map (↑) : List ℝ) - ((6269785042977079 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  flatness_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def eight_equal_coefficients : List ℚ :=
  (List.replicate 8 [(5404319552844595 / 18014398509481984 : ℚ)]).flatten

theorem flatness_eight_equal_coefficients :
    flatness (eight_equal_coefficients.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (flatness_eq_of_rat (d := 1) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

def eight_coefficients_one_of_0 : List ℚ :=
  [(3602879701896397 / 9007199254740992 : ℚ), (4278419646001971 / 2251799813685248 : ℚ),
    (3 / 4 : ℚ), (0 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (2476979795053773 / 2251799813685248 : ℚ),
    (5854679515581645 / 2251799813685248 : ℚ), (8106479329266893 / 9007199254740992 : ℚ)]

theorem flatness_eight_coefficients_one_of_0 :
    flatness (eight_coefficients_one_of_0.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (flatness_eq_zero_of_rat (by decide +kernel)) (by decide +kernel)

def coefficients_cycle_of_64 : List ℚ :=
  [(5404319552844595 / 2251799813685248 : ℚ), (3152519739159347 / 9007199254740992 : ℚ),
    (3602879701896397 / 2251799813685248 : ℚ), (5764607523034235 / 72057594037927936 : ℚ)] ++
  (List.replicate 5 [(3152519739159347 / 4503599627370496 : ℚ), (5854679515581645 / 4503599627370496 : ℚ),
    (1 / 4 : ℚ), (8106479329266893 / 9007199254740992 : ℚ),
    (4728779608739021 / 2251799813685248 : ℚ), (8106479329266893 / 18014398509481984 : ℚ),
    (4728779608739021 / 4503599627370496 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (8106479329266893 / 4503599627370496 : ℚ),
    (2476979795053773 / 4503599627370496 : ℚ), (5404319552844595 / 18014398509481984 : ℚ)]).flatten

theorem flatness_coefficients_cycle_of_64 :
    |flatness (coefficients_cycle_of_64.map (↑) : List ℝ) - ((209768259620099 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  flatness_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem flatness_db_flatness_of_0_37 :
    |flatnessDb ((3332663724254167 / 9007199254740992 : ℚ) : ℝ) - ((-75962756038715 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) := by
  have lower : (-86359655186601001681 / 20000000000000000000 : ℝ) ≤ 10 * Real.log (3332663724254167 / 9007199254740992) * (Real.log 10)⁻¹ := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : 10 * Real.log (3332663724254167 / 9007199254740992) * (Real.log 10)⁻¹ ≤ (-107949568983251252101 / 25000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact flatnessDb_within (by decide +kernel) (lo := -86359655186601001681 / 20000000000000000000) (hi := -107949568983251252101 / 25000000000000000000) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem flatness_db_flatness_of_0 :
    |flatnessDb 0 - ((-7335760381768015 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 35184372088832 : ℚ) : ℝ) := by
  have lower : (-41698970004336018804787 / 100000000000000000000 : ℝ) ≤ 10 * Real.log 2 * (Real.log 10)⁻¹ - 420 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : 10 * Real.log 2 * (Real.log 10)⁻¹ - 420 ≤ (-20849485002168009402393 / 50000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact flatnessDb_zero_within (lo := -41698970004336018804787 / 100000000000000000000) (hi := -20849485002168009402393 / 50000000000000000000) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

theorem tonality_above_minus_60_decibels :
    |tonality ((-8219069319951155 / 1125899906842624 : ℚ) : ℝ) - ((8767007274614565 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (tonality_cast _) (by decide +kernel)

theorem tonality_below_minus_60_decibels :
    tonality ((-75 : ℚ) : ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (tonality_cast _) (by decide +kernel)

end XtractSpec.Records
