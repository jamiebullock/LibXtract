/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Nyquist
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.signed_1024_seed_2
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.two_values

/-!
# Certified values of the Nyquist coefficient

Written by `tests/reference/generate/lean_nyquist.py` with the records of
`tests/reference/values/lean_nyquist.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

theorem nyquist_coefficient_positive_1024_seed_1 :
    |nyquistCoefficient (positive_1024_seed_1.map (↑) : List ℝ) - ((-4812518414310441 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (nyquistCoefficient_cast _) (by decide +kernel)

theorem nyquist_coefficient_signed_1024_seed_2 :
    |nyquistCoefficient (signed_1024_seed_2.map (↑) : List ℝ) - ((-599189856672809 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 288230376151711744 : ℚ) : ℝ) :=
  within_of_rat (nyquistCoefficient_cast _) (by decide +kernel)

theorem nyquist_coefficient_constant_1024 :
    nyquistCoefficient (constant_1024.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (nyquistCoefficient_cast _) (by decide +kernel)

theorem nyquist_coefficient_positive_1024_seed_1_times_65536 :
    |nyquistCoefficient (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((-4812518414310441 / 1099511627776 : ℚ) : ℝ)| ≤ ((1 / 2199023255552 : ℚ) : ℝ) :=
  within_of_rat (nyquistCoefficient_cast _) (by decide +kernel)

theorem nyquist_coefficient_positive_1024_seed_1_over_65536 :
    |nyquistCoefficient (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((-4812518414310441 / 4722366482869645213696 : ℚ) : ℝ)| ≤ ((1 / 9444732965739290427392 : ℚ) : ℝ) :=
  within_of_rat (nyquistCoefficient_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem nyquist_coefficient_positive_4096_seed_3 :
    |nyquistCoefficient (positive_4096_seed_3.map (↑) : List ℝ) - ((-4463049638538117 / 36028797018963968 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (nyquistCoefficient_cast _) (by decide +kernel)

theorem nyquist_coefficient_two_values :
    nyquistCoefficient (two_values.map (↑) : List ℝ) = ((7 / 8 : ℚ) : ℝ) :=
  eq_of_rat (nyquistCoefficient_cast _) (by decide +kernel)

def six_values_of_both_signs : List ℚ :=
  [(3 : ℚ), (-3 / 2 : ℚ),
    (17 / 4 : ℚ), (1 / 2 : ℚ),
    (2 : ℚ), (-6 : ℚ)]

theorem nyquist_coefficient_six_values_of_both_signs :
    |nyquistCoefficient (six_values_of_both_signs.map (↑) : List ℝ) - ((6098624495397547 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  within_of_rat (nyquistCoefficient_cast _) (by decide +kernel)

def alternation_on_an_offset_of_1e7 : List ℚ :=
  (List.replicate 512 [(2684354640530637 / 268435456 : ℚ), (5368709173687091 / 536870912 : ℚ)]).flatten

theorem nyquist_coefficient_alternation_on_an_offset_of_1e7 :
    nyquistCoefficient (alternation_on_an_offset_of_1e7.map (↑) : List ℝ) = ((107374183 / 1073741824 : ℚ) : ℝ) :=
  eq_of_rat (nyquistCoefficient_cast _) (by decide +kernel)

end XtractSpec.Records
