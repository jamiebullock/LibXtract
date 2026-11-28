/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Norms

/-!
# Certified values of the norm of a series and the flux of two frames

Written by `tests/reference/generate/lean_norms.py` with the records of
`tests/reference/values/lean_norms.json`. Each list is the series of that name
in `tests/reference/series`, in the form it has there: its prefix, then its
cycle taken a number of times. Every value is the double nearest the stored
decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def squares_that_sum_to_25 : List ℚ :=
  [(2 : ℚ), (-1 : ℚ),
    (0 : ℚ), (4 : ℚ),
    (-2 : ℚ)]

theorem lnorm_squares_that_sum_to_25 :
    lnorm (squares_that_sum_to_25.map (↑) : List ℝ) 2 0 = ((5 : ℚ) : ℝ) :=
  lnorm_two_eq_of_rat (by decide +kernel) (by decide +kernel)

def squares_above_zero_that_sum_to_25 : List ℚ :=
  [(3 / 2 : ℚ), (-2 : ℚ),
    (0 : ℚ), (9 / 2 : ℚ),
    (-1 / 2 : ℚ), (3 / 2 : ℚ),
    (1 / 2 : ℚ)]

theorem lnorm_squares_above_zero_that_sum_to_25 :
    lnorm (squares_above_zero_that_sum_to_25.map (↑) : List ℝ) 2 1 = ((5 : ℚ) : ℝ) :=
  lnorm_two_eq_of_rat (by decide +kernel) (by decide +kernel)

def tenths_of_both_signs_for_the_norm : List ℚ :=
  (List.replicate 125 [(3602879701896397 / 9007199254740992 : ℚ), (-8106479329266893 / 9007199254740992 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (-5404319552844595 / 18014398509481984 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (-3602879701896397 / 18014398509481984 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (-3602879701896397 / 36028797018963968 : ℚ)]).flatten

theorem lnorm_tenths_of_both_signs_for_the_norm :
    |lnorm (tenths_of_both_signs_for_the_norm.map (↑) : List ℝ) 2 2 - ((6134604893086071 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) :=
  lnorm_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def frames_whose_differences_have_squares_that_sum_to_25 : List ℚ :=
  [(3 : ℚ), (1 / 2 : ℚ),
    (1 : ℚ), (9 / 2 : ℚ),
    (-1 : ℚ), (1 : ℚ),
    (3 / 2 : ℚ), (1 : ℚ),
    (1 / 2 : ℚ), (1 : ℚ)]

theorem flux_frames_whose_differences_have_squares_that_sum_to_25 :
    flux (frames_whose_differences_have_squares_that_sum_to_25.map (↑) : List ℝ) 2 0 = ((5 : ℚ) : ℝ) :=
  flux_two_eq_of_rat (by decide +kernel) (by decide +kernel)

def two_frames_of_500_tenths : List ℚ :=
  (List.replicate 125 [(3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (5404319552844595 / 18014398509481984 : ℚ)]).flatten

theorem flux_two_frames_of_500_tenths :
    |flux (two_frames_of_500_tenths.map (↑) : List ℝ) 2 1 - ((8705543701265573 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  flux_two_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
