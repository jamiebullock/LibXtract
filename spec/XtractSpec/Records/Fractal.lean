/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Tactic
import XtractSpec.Certificate
import XtractSpec.Fractal

/-!
# Certified values of the Katz fractal dimension

Written by `tests/reference/generate/lean_fractal.py` with the records of
`tests/reference/values/lean_fractal.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def sixteen_values_with_a_level_step : List ℚ :=
  [(3602879701896397 / 9007199254740992 : ℚ), (5854679515581645 / 4503599627370496 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (8106479329266893 / 9007199254740992 : ℚ),
    (4728779608739021 / 2251799813685248 : ℚ), (3602879701896397 / 2251799813685248 : ℚ),
    (5404319552844595 / 2251799813685248 : ℚ), (3602879701896397 / 1125899906842624 : ℚ),
    (3152519739159347 / 1125899906842624 : ℚ), (2476979795053773 / 2251799813685248 : ℚ),
    (3 / 2 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (4278419646001971 / 2251799813685248 : ℚ),
    (3152519739159347 / 2251799813685248 : ℚ), (5854679515581645 / 2251799813685248 : ℚ)]

set_option maxHeartbeats 0 in
theorem katz_fractal_dimension_sixteen_values_with_a_level_step :
    |katzFractalDimension (sixteen_values_with_a_level_step.map (↑) : List ℝ) - ((4803190467102159 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) := by
  have lower : (10665225296473755729 / 5000000000000000000 : ℝ) * Real.log (378302368699121685 / 106284951205943708) ≤ Real.log 15 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log 15 ≤ (213304505929475114581 / 100000000000000000000 : ℝ) * Real.log (378302368699121685 / 106284951205943708) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact katzFractalDimension_within (m := 15) (r := 378302368699121685 / 106284951205943708) (lo := 10665225296473755729 / 5000000000000000000) (hi := 213304505929475114581 / 100000000000000000000) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

def eight_rising_values : List ℚ :=
  [(-3 / 2 : ℚ), (-5404319552844595 / 18014398509481984 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (2476979795053773 / 1125899906842624 : ℚ), (6530219459687219 / 2251799813685248 : ℚ),
    (2308094809027379 / 562949953421312 : ℚ), (2589569785738035 / 562949953421312 : ℚ)]

theorem katz_fractal_dimension_eight_rising_values :
    katzFractalDimension (eight_rising_values.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (katzFractalDimension_eq_one (m := 7) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

def tenths_with_turns_cycle_of_120 : List ℚ :=
  (List.replicate 10 [(5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (3152519739159347 / 2251799813685248 : ℚ), (8106479329266893 / 9007199254740992 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (7656119366529843 / 4503599627370496 : ℚ), (5404319552844595 / 4503599627370496 : ℚ),
    (2476979795053773 / 2251799813685248 : ℚ), (1 / 2 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (1 : ℚ)]).flatten

set_option maxHeartbeats 0 in
theorem katz_fractal_dimension_tenths_with_turns_cycle_of_120 :
    |katzFractalDimension (tenths_with_turns_cycle_of_120.map (↑) : List ℝ) - ((5381805557177291 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) := by
  have lower : (59750044436338481147 / 12500000000000000000 : ℝ) * Real.log (3001198791679698463 / 1104282628631245571) ≤ Real.log 119 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log 119 ≤ (478000355490707849177 / 100000000000000000000 : ℝ) * Real.log (3001198791679698463 / 1104282628631245571) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact katzFractalDimension_within (m := 119) (r := 3001198791679698463 / 1104282628631245571) (lo := 59750044436338481147 / 12500000000000000000) (hi := 478000355490707849177 / 100000000000000000000) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

end XtractSpec.Records
