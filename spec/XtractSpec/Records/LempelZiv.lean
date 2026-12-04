/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.LempelZiv
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.signed_1024_seed_2
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.two_values

/-!
# Certified values of the Lempel-Ziv complexity

Written by `tests/reference/generate/lean_lempel_ziv.py` with the records of
`tests/reference/values/lean_lempel_ziv.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

theorem lempel_ziv_complexity_positive_1024_seed_1 :
    lempelZivComplexity ((5 : ℚ) : ℝ) (positive_1024_seed_1.map (↑) : List ℝ) = ((135 / 128 : ℚ) : ℝ) :=
  eq_of_rat (lempelZivComplexity_of_pow (k := 10) (count := 108) (by decide +kernel) (length_exhaustiveHistory_of_packed (by decide +kernel))) (by decide +kernel)

theorem lempel_ziv_complexity_signed_1024_seed_2 :
    lempelZivComplexity ((0 : ℚ) : ℝ) (signed_1024_seed_2.map (↑) : List ℝ) = ((135 / 128 : ℚ) : ℝ) :=
  eq_of_rat (lempelZivComplexity_of_pow (k := 10) (count := 108) (by decide +kernel) (length_exhaustiveHistory_of_packed (by decide +kernel))) (by decide +kernel)

theorem lempel_ziv_complexity_constant_1024 :
    lempelZivComplexity ((11 / 4 : ℚ) : ℝ) (constant_1024.map (↑) : List ℝ) = ((5 / 256 : ℚ) : ℝ) :=
  eq_of_rat (lempelZivComplexity_of_pow (k := 10) (count := 2) (by decide +kernel) (length_exhaustiveHistory_of_packed (by decide +kernel))) (by decide +kernel)

theorem lempel_ziv_complexity_positive_1024_seed_1_times_65536 :
    lempelZivComplexity ((327680 : ℚ) : ℝ) (positive_1024_seed_1_times_65536.map (↑) : List ℝ) = ((135 / 128 : ℚ) : ℝ) :=
  eq_of_rat (lempelZivComplexity_of_pow (k := 10) (count := 108) (by decide +kernel) (length_exhaustiveHistory_of_packed (by decide +kernel))) (by decide +kernel)

theorem lempel_ziv_complexity_positive_1024_seed_1_over_65536 :
    lempelZivComplexity ((5 / 65536 : ℚ) : ℝ) (positive_1024_seed_1_over_65536.map (↑) : List ℝ) = ((135 / 128 : ℚ) : ℝ) :=
  eq_of_rat (lempelZivComplexity_of_pow (k := 10) (count := 108) (by decide +kernel) (length_exhaustiveHistory_of_packed (by decide +kernel))) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem lempel_ziv_complexity_positive_4096_seed_3 :
    lempelZivComplexity ((5 : ℚ) : ℝ) (positive_4096_seed_3.map (↑) : List ℝ) = ((537 / 512 : ℚ) : ℝ) :=
  eq_of_rat (lempelZivComplexity_of_pow (k := 12) (count := 358) (by decide +kernel) (length_exhaustiveHistory_of_packed (by decide +kernel))) (by decide +kernel)

theorem lempel_ziv_complexity_two_values :
    lempelZivComplexity ((0 : ℚ) : ℝ) (two_values.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (lempelZivComplexity_of_pow (k := 1) (count := 2) (by decide +kernel) (length_exhaustiveHistory_of_packed (by decide +kernel))) (by decide +kernel)

def sixteen_values_three_at_the_threshold : List ℚ :=
  [(5404319552844595 / 18014398509481984 : ℚ), (5404319552844595 / 4503599627370496 : ℚ),
    (3 / 4 : ℚ), (5854679515581645 / 2251799813685248 : ℚ),
    (4278419646001971 / 2251799813685248 : ℚ), (5404319552844595 / 4503599627370496 : ℚ),
    (6980579422424269 / 2251799813685248 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (4728779608739021 / 4503599627370496 : ℚ), (5 / 4 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (5404319552844595 / 4503599627370496 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (2476979795053773 / 1125899906842624 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (7656119366529843 / 4503599627370496 : ℚ)]

theorem lempel_ziv_complexity_sixteen_values_three_at_the_threshold :
    lempelZivComplexity ((5404319552844595 / 4503599627370496 : ℚ) : ℝ) (sixteen_values_three_at_the_threshold.map (↑) : List ℝ) = ((3 / 2 : ℚ) : ℝ) :=
  eq_of_rat (lempelZivComplexity_of_pow (k := 4) (count := 6) (by decide +kernel) (length_exhaustiveHistory_of_packed (by decide +kernel))) (by decide +kernel)

def eight_values_below_the_threshold : List ℚ :=
  [(3602879701896397 / 18014398509481984 : ℚ), (3152519739159347 / 2251799813685248 : ℚ),
    (5854679515581645 / 9007199254740992 : ℚ), (2476979795053773 / 2251799813685248 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3152519739159347 / 9007199254740992 : ℚ),
    (6530219459687219 / 4503599627370496 : ℚ), (3602879701896397 / 4503599627370496 : ℚ)]

theorem lempel_ziv_complexity_eight_values_below_the_threshold :
    lempelZivComplexity ((3 / 2 : ℚ) : ℝ) (eight_values_below_the_threshold.map (↑) : List ℝ) = ((3 / 4 : ℚ) : ℝ) :=
  eq_of_rat (lempelZivComplexity_of_pow (k := 3) (count := 2) (by decide +kernel) (length_exhaustiveHistory_of_packed (by decide +kernel))) (by decide +kernel)

def tenths_about_a_half_cycle_of_64 : List ℚ :=
  [(3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (1 / 2 : ℚ), (4278419646001971 / 4503599627370496 : ℚ)] ++
  (List.replicate 9 [(3602879701896397 / 9007199254740992 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ)]).flatten

theorem lempel_ziv_complexity_tenths_about_a_half_cycle_of_64 :
    lempelZivComplexity ((1 / 2 : ℚ) : ℝ) (tenths_about_a_half_cycle_of_64.map (↑) : List ℝ) = ((21 / 32 : ℚ) : ℝ) :=
  eq_of_rat (lempelZivComplexity_of_pow (k := 6) (count := 7) (by decide +kernel) (length_exhaustiveHistory_of_packed (by decide +kernel))) (by decide +kernel)

def twenty_values_of_both_signs : List ℚ :=
  [(-3602879701896397 / 9007199254740992 : ℚ), (5854679515581645 / 4503599627370496 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (-4728779608739021 / 2251799813685248 : ℚ),
    (-5404319552844595 / 9007199254740992 : ℚ), (1 / 4 : ℚ),
    (8106479329266893 / 4503599627370496 : ℚ), (-8106479329266893 / 9007199254740992 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (-3152519739159347 / 2251799813685248 : ℚ),
    (2476979795053773 / 1125899906842624 : ℚ), (-5404319552844595 / 18014398509481984 : ℚ),
    (-3 / 4 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (2476979795053773 / 2251799813685248 : ℚ), (-7656119366529843 / 4503599627370496 : ℚ),
    (8106479329266893 / 18014398509481984 : ℚ), (-3602879701896397 / 18014398509481984 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (-4728779608739021 / 4503599627370496 : ℚ)]

theorem lempel_ziv_complexity_twenty_values_of_both_signs :
    |lempelZivComplexity ((0 : ℚ) : ℝ) (twenty_values_of_both_signs.map (↑) : List ℝ) - ((5839270127297041 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  lempelZivComplexity_within (n := 20) (q := 3 / 10) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
