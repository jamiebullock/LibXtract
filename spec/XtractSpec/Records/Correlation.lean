/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Correlation

/-!
# Certified values of the correlation of two frames

Written by `tests/reference/generate/lean_correlation.py` with the records of
`tests/reference/values/lean_correlation.json`. Each list is the series of
that name in `tests/reference/series`, in the form it has there: its prefix,
then its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def two_frames_of_4_with_whole_means : List ℚ :=
  [(1 : ℚ), (2 : ℚ),
    (3 : ℚ), (6 : ℚ),
    (5 / 2 : ℚ), (1 / 2 : ℚ),
    (1 : ℚ), (4 : ℚ)]

theorem pearson_correlation_two_frames_of_4_with_whole_means :
    |pearsonCorrelation (two_frames_of_4_with_whole_means.map (↑) : List ℝ) - ((2856791083173205 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  pearsonCorrelation_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def two_frames_of_500_for_correlation : List ℚ :=
  (List.replicate 125 [(5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (2476979795053773 / 4503599627370496 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (5854679515581645 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ)]).flatten

theorem pearson_correlation_two_frames_of_500_for_correlation :
    |pearsonCorrelation (two_frames_of_500_for_correlation.map (↑) : List ℝ) - ((-6248931886069315 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  pearsonCorrelation_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
