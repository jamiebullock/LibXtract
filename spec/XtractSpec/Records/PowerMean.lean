/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.PowerMean
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.one_value

/-!
# Certified values of the power mean of a series

Written by `tests/reference/generate/lean_power_mean.py` with the records of
`tests/reference/values/lean_power_mean.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

theorem power_mean_positive_1024_seed_1 :
    |powerMean (positive_1024_seed_1.map (↑) : List ℝ) 1 - ((1424804891632599 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  within_of_rat (powerMean_one_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem power_mean_positive_4096_seed_3 :
    |powerMean (positive_4096_seed_3.map (↑) : List ℝ) 1 - ((2831427984110387 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  within_of_rat (powerMean_one_cast _) (by decide +kernel)

theorem power_mean_positive_1024_seed_1_times_65536 :
    |powerMean (positive_1024_seed_1_times_65536.map (↑) : List ℝ) 1 - ((1424804891632599 / 4294967296 : ℚ) : ℝ)| ≤ ((1 / 34359738368 : ℚ) : ℝ) :=
  within_of_rat (powerMean_one_cast _) (by decide +kernel)

theorem power_mean_positive_1024_seed_1_over_65536 :
    |powerMean (positive_1024_seed_1_over_65536.map (↑) : List ℝ) 1 - ((1424804891632599 / 18446744073709551616 : ℚ) : ℝ)| ≤ ((1 / 147573952589676412928 : ℚ) : ℝ) :=
  within_of_rat (powerMean_one_cast _) (by decide +kernel)

theorem power_mean_constant_1024 :
    powerMean (constant_1024.map (↑) : List ℝ) 1 = ((11 / 4 : ℚ) : ℝ) :=
  eq_of_rat (powerMean_one_cast _) (by decide +kernel)

theorem power_mean_one_value :
    powerMean (one_value.map (↑) : List ℝ) 1 = ((5 / 4 : ℚ) : ℝ) :=
  eq_of_rat (powerMean_one_cast _) (by decide +kernel)

def three_values_near_each_other : List ℚ :=
  [(1 : ℚ), (2 : ℚ),
    (3 : ℚ)]

def two_squares_and_two_values_of_0 : List ℚ :=
  [(4 : ℚ), (0 : ℚ),
    (9 : ℚ), (0 : ℚ)]

theorem power_mean_three_values_near_each_other :
    powerMean (three_values_near_each_other.map (↑) : List ℝ) 1 = ((2 : ℚ) : ℝ) :=
  eq_of_rat (powerMean_one_cast _) (by decide +kernel)

theorem power_mean_positive_1024_seed_1_at_order_2 :
    |powerMean (positive_1024_seed_1.map (↑) : List ℝ) 2 - ((6561160113077707 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  powerMean_within_of_rat (k := 2) (by norm_num) (by decide) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem power_mean_positive_1024_seed_1_at_order_3 :
    |powerMean (positive_1024_seed_1.map (↑) : List ℝ) 3 - ((7146602542332255 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  powerMean_within_of_rat (k := 3) (by norm_num) (by decide) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem power_mean_positive_1024_seed_1_at_order_minus_1 :
    |powerMean (positive_1024_seed_1.map (↑) : List ℝ) (-1) - ((5624525247390569 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (powerMean_neg_one_cast (by decide +kernel)) (by decide +kernel)

theorem power_mean_positive_1024_seed_1_at_order_0 :
    |powerMean (positive_1024_seed_1.map (↑) : List ℝ) 0 - ((2096139275134177 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  powerMean_zero_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem power_mean_three_values_near_each_other_at_order_2 :
    |powerMean (three_values_near_each_other.map (↑) : List ℝ) 2 - ((4864443565739075 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  powerMean_within_of_rat (k := 2) (by norm_num) (by decide) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem power_mean_three_values_near_each_other_at_order_3 :
    |powerMean (three_values_near_each_other.map (↑) : List ℝ) 3 - ((5155334636208885 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  powerMean_within_of_rat (k := 3) (by norm_num) (by decide) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem power_mean_three_values_near_each_other_at_order_minus_1 :
    |powerMean (three_values_near_each_other.map (↑) : List ℝ) (-1) - ((7369526662969903 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (powerMean_neg_one_cast (by decide +kernel)) (by decide +kernel)

theorem power_mean_three_values_near_each_other_at_order_0 :
    |powerMean (three_values_near_each_other.map (↑) : List ℝ) 0 - ((8183583624766079 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  powerMean_zero_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem power_mean_two_squares_and_two_values_of_0_at_order_a_half :
    powerMean (two_squares_and_two_values_of_0.map (↑) : List ℝ) (1 / 2) = ((25 / 16 : ℚ) : ℝ) :=
  eq_of_rat (powerMean_half_cast (roots := [2, 0, 3, 0]) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem power_mean_two_squares_and_two_values_of_0_at_order_minus_1 :
    powerMean (two_squares_and_two_values_of_0.map (↑) : List ℝ) (-1) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (powerMean_of_neg_of_zero_cast (by norm_num) (by decide +kernel)) (by decide +kernel)

theorem power_mean_two_squares_and_two_values_of_0_at_order_0 :
    powerMean (two_squares_and_two_values_of_0.map (↑) : List ℝ) 0 = ((0 : ℚ) : ℝ) :=
  eq_of_rat (powerMean_zero_of_zero_cast (by decide +kernel)) (by decide +kernel)

end XtractSpec.Records
