/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Norms
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.signed_1024_seed_2
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.one_value
import XtractSpec.Records.Series.two_values

/-!
# Certified values of the norm of a series and the flux of two frames

Written by `tests/reference/generate/lean_norms.py` with the records of
`tests/reference/values/lean_norms.json`. Each list is the series of that name
in `tests/reference/series`, in the form it has there: its prefix, then its
cycle taken a number of times. Every value is the double nearest the stored
decimal. A series that other modules take too is in a module of its name in
`Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

theorem lnorm_positive_1024_seed_1 :
    |lnorm (positive_1024_seed_1.map (↑) : List ℝ) 2 0 - ((6561160113077707 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 70368744177664 : ℚ) : ℝ) :=
  lnorm_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem flux_positive_1024_seed_1 :
    |flux (positive_1024_seed_1.map (↑) : List ℝ) 2 0 - ((6565202112486073 / 70368744177664 : ℚ) : ℝ)| ≤ ((1 / 140737488355328 : ℚ) : ℝ) :=
  flux_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem lnorm_signed_1024_seed_2 :
    |lnorm (signed_1024_seed_2.map (↑) : List ℝ) 2 0 - ((3155417730961217 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 70368744177664 : ℚ) : ℝ) :=
  lnorm_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem flux_signed_1024_seed_2 :
    |flux (signed_1024_seed_2.map (↑) : List ℝ) 2 0 - ((6155213343850973 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 70368744177664 : ℚ) : ℝ) :=
  flux_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem lnorm_positive_4096_seed_3 :
    |lnorm (positive_4096_seed_3.map (↑) : List ℝ) 2 0 - ((3262536392923413 / 8796093022208 : ℚ) : ℝ)| ≤ ((1 / 35184372088832 : ℚ) : ℝ) :=
  lnorm_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem flux_positive_4096_seed_3 :
    |flux (positive_4096_seed_3.map (↑) : List ℝ) 2 0 - ((6575515709354705 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 70368744177664 : ℚ) : ℝ) :=
  flux_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem lnorm_positive_1024_seed_1_times_65536 :
    |lnorm (positive_1024_seed_1_times_65536.map (↑) : List ℝ) 2 0 - ((6561160113077707 / 536870912 : ℚ) : ℝ)| ≤ ((1 / 1073741824 : ℚ) : ℝ) :=
  lnorm_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem flux_positive_1024_seed_1_times_65536 :
    |flux (positive_1024_seed_1_times_65536.map (↑) : List ℝ) 2 0 - ((6565202112486073 / 1073741824 : ℚ) : ℝ)| ≤ ((1 / 2147483648 : ℚ) : ℝ) :=
  flux_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem lnorm_positive_1024_seed_1_over_65536 :
    |lnorm (positive_1024_seed_1_over_65536.map (↑) : List ℝ) 2 0 - ((6561160113077707 / 2305843009213693952 : ℚ) : ℝ)| ≤ ((1 / 4611686018427387904 : ℚ) : ℝ) :=
  lnorm_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem flux_positive_1024_seed_1_over_65536 :
    |flux (positive_1024_seed_1_over_65536.map (↑) : List ℝ) 2 0 - ((6565202112486073 / 4611686018427387904 : ℚ) : ℝ)| ≤ ((1 / 9223372036854775808 : ℚ) : ℝ) :=
  flux_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem lnorm_constant_1024 :
    lnorm (constant_1024.map (↑) : List ℝ) 2 0 = ((88 : ℚ) : ℝ) :=
  lnorm_two_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem flux_constant_1024 :
    flux (constant_1024.map (↑) : List ℝ) 2 0 = ((0 : ℚ) : ℝ) :=
  flux_two_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem lnorm_one_value :
    lnorm (one_value.map (↑) : List ℝ) 2 0 = ((5 / 4 : ℚ) : ℝ) :=
  lnorm_two_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem flux_two_values :
    flux (two_values.map (↑) : List ℝ) 2 0 = ((7 / 4 : ℚ) : ℝ) :=
  flux_two_eq_of_rat (by decide +kernel) (by decide +kernel)

def squares_that_sum_to_25 : List ℚ :=
  [(2 : ℚ), (-1 : ℚ),
    (0 : ℚ), (4 : ℚ),
    (-2 : ℚ)]

def squares_above_zero_that_sum_to_25 : List ℚ :=
  [(3 / 2 : ℚ), (-2 : ℚ),
    (0 : ℚ), (9 / 2 : ℚ),
    (-1 / 2 : ℚ), (3 / 2 : ℚ),
    (1 / 2 : ℚ)]

def tenths_of_both_signs_for_the_norm : List ℚ :=
  (List.replicate 125 [(3602879701896397 / 9007199254740992 : ℚ), (-8106479329266893 / 9007199254740992 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (-5404319552844595 / 18014398509481984 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (-3602879701896397 / 18014398509481984 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (-3602879701896397 / 36028797018963968 : ℚ)]).flatten

theorem lnorm_squares_that_sum_to_25 :
    lnorm (squares_that_sum_to_25.map (↑) : List ℝ) 2 0 = ((5 : ℚ) : ℝ) :=
  lnorm_two_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem lnorm_squares_that_sum_to_25_at_order_1 :
    lnorm (squares_that_sum_to_25.map (↑) : List ℝ) 1 0 = ((9 : ℚ) : ℝ) :=
  eq_of_rat (lnorm_one_cast _ _) (by decide +kernel)

theorem lnorm_squares_above_zero_that_sum_to_25 :
    lnorm (squares_above_zero_that_sum_to_25.map (↑) : List ℝ) 2 1 = ((5 : ℚ) : ℝ) :=
  lnorm_two_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem lnorm_tenths_of_both_signs_for_the_norm :
    |lnorm (tenths_of_both_signs_for_the_norm.map (↑) : List ℝ) 2 2 - ((6134604893086071 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) :=
  lnorm_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def frames_whose_differences_have_squares_that_sum_to_25 : List ℚ :=
  [(3 : ℚ), (1 / 2 : ℚ),
    (1 : ℚ), (9 / 2 : ℚ),
    (-1 : ℚ), (1 : ℚ),
    (3 / 2 : ℚ), (1 : ℚ),
    (1 / 2 : ℚ), (1 : ℚ)]

def two_frames_of_500_tenths : List ℚ :=
  (List.replicate 125 [(3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (5404319552844595 / 18014398509481984 : ℚ)]).flatten

theorem flux_frames_whose_differences_have_squares_that_sum_to_25 :
    flux (frames_whose_differences_have_squares_that_sum_to_25.map (↑) : List ℝ) 2 0 = ((5 : ℚ) : ℝ) :=
  flux_two_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem flux_frames_whose_differences_have_squares_that_sum_to_25_at_order_1 :
    flux (frames_whose_differences_have_squares_that_sum_to_25.map (↑) : List ℝ) 1 0 = ((9 : ℚ) : ℝ) :=
  eq_of_rat (flux_one_cast _ _) (by decide +kernel)

theorem flux_two_frames_of_500_tenths :
    |flux (two_frames_of_500_tenths.map (↑) : List ℝ) 2 1 - ((8705543701265573 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  flux_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem flux_two_frames_of_500_tenths_falling :
    |flux (two_frames_of_500_tenths.map (↑) : List ℝ) 2 2 - ((8668515354720719 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  flux_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
