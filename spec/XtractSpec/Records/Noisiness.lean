/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Noisiness
import XtractSpec.Records.Series.spectrum_512_bins_seed_4
import XtractSpec.Records.Series.spectrum_2048_bins_seed_5
import XtractSpec.Records.Series.spectrum_512_bins_seed_4_times_65536
import XtractSpec.Records.Series.spectrum_512_bins_seed_4_over_65536
import XtractSpec.Records.Series.flat_spectrum_512_bins
import XtractSpec.Records.Series.spectrum_of_one_bin

/-!
# Certified values of the noisiness of a spectrum

Written by `tests/reference/generate/lean_noisiness.py` with the records of
`tests/reference/values/lean_noisiness.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

theorem noisiness_spectrum_512_bins_seed_4 :
    |noisiness (spectrum_512_bins_seed_4.map (↑) : List ℝ) ((440 : ℚ) : ℝ) ((3602879701896397 / 36028797018963968 : ℚ) : ℝ) 2 - ((1135851337712855 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast_walked _ _ _ _ (by decide +kernel)) (by decide +kernel)

set_option maxHeartbeats 0 in
set_option maxRecDepth 32768 in
theorem noisiness_spectrum_2048_bins_seed_5 :
    |noisiness (spectrum_2048_bins_seed_5.map (↑) : List ℝ) ((440 : ℚ) : ℝ) ((3602879701896397 / 36028797018963968 : ℚ) : ℝ) 2 - ((4451943023467257 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast_walked _ _ _ _ (by decide +kernel)) (by decide +kernel)

theorem noisiness_spectrum_512_bins_seed_4_times_65536 :
    |noisiness (spectrum_512_bins_seed_4_times_65536.map (↑) : List ℝ) ((440 : ℚ) : ℝ) ((3602879701896397 / 36028797018963968 : ℚ) : ℝ) 2 - ((1135851337712855 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast_walked _ _ _ _ (by decide +kernel)) (by decide +kernel)

theorem noisiness_spectrum_512_bins_seed_4_over_65536 :
    |noisiness (spectrum_512_bins_seed_4_over_65536.map (↑) : List ℝ) ((440 : ℚ) : ℝ) ((3602879701896397 / 36028797018963968 : ℚ) : ℝ) 2 - ((1135851337712855 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast_walked _ _ _ _ (by decide +kernel)) (by decide +kernel)

theorem noisiness_flat_spectrum_512_bins :
    noisiness (flat_spectrum_512_bins.map (↑) : List ℝ) ((440 : ℚ) : ℝ) ((3602879701896397 / 36028797018963968 : ℚ) : ℝ) 2 = ((1 : ℚ) : ℝ) :=
  eq_of_rat (noisiness_cast_walked _ _ _ _ (by decide +kernel)) (by decide +kernel)

theorem noisiness_spectrum_of_one_bin :
    noisiness (spectrum_of_one_bin.map (↑) : List ℝ) ((80 : ℚ) : ℝ) ((3602879701896397 / 36028797018963968 : ℚ) : ℝ) 2 = ((1 : ℚ) : ℝ) :=
  eq_of_rat (noisiness_cast_walked _ _ _ _ (by decide +kernel)) (by decide +kernel)

def sixteen_powers_10_apart : List ℚ :=
  [(1 : ℚ), (1 : ℚ),
    (1 : ℚ), (1 : ℚ),
    (3 : ℚ), (100 : ℚ),
    (3 : ℚ), (2 : ℚ),
    (4 : ℚ), (4 : ℚ),
    (50 : ℚ), (4 : ℚ),
    (5 : ℚ), (7 : ℚ),
    (2 : ℚ), (20 : ℚ),
    (0 : ℚ), (10 : ℚ),
    (20 : ℚ), (30 : ℚ),
    (40 : ℚ), (50 : ℚ),
    (60 : ℚ), (70 : ℚ),
    (80 : ℚ), (90 : ℚ),
    (100 : ℚ), (110 : ℚ),
    (120 : ℚ), (130 : ℚ),
    (140 : ℚ), (150 : ℚ)]

def twenty_powers_in_decimal : List ℚ :=
  [(5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (1 / 2 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (8106479329266893 / 9007199254740992 : ℚ),
    (1 / 2 : ℚ), (5404319552844595 / 36028797018963968 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (0 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (5404319552844595 / 36028797018963968 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (1 / 4 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (3152519739159347 / 9007199254740992 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (8106479329266893 / 18014398509481984 : ℚ),
    (1 / 2 : ℚ), (2476979795053773 / 4503599627370496 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (5854679515581645 / 9007199254740992 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (3 / 4 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (7656119366529843 / 9007199254740992 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (4278419646001971 / 4503599627370496 : ℚ)]

def eight_powers_at_the_limits_of_a_harmonic : List ℚ :=
  [(1 : ℚ), (2 : ℚ),
    (9 : ℚ), (5 : ℚ),
    (9 : ℚ), (3 : ℚ),
    (1 : ℚ), (6 : ℚ),
    (0 : ℚ), (100 : ℚ),
    (150 : ℚ), (200 : ℚ),
    (250 : ℚ), (300 : ℚ),
    (325 : ℚ), (375 : ℚ)]

theorem noisiness_sixteen_powers_10_apart :
    |noisiness (sixteen_powers_10_apart.map (↑) : List ℝ) ((70 : ℚ) : ℝ) ((3602879701896397 / 36028797018963968 : ℚ) : ℝ) 2 - ((2598230554252209 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast _ _ _ _) (by decide +kernel)

theorem noisiness_sixteen_powers_10_apart_at_a_half_width_of_0 :
    |noisiness (sixteen_powers_10_apart.map (↑) : List ℝ) ((50 : ℚ) : ℝ) ((3602879701896397 / 36028797018963968 : ℚ) : ℝ) 0 - ((4217794266402753 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 72057594037927936 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast _ _ _ _) (by decide +kernel)

theorem noisiness_sixteen_powers_10_apart_at_a_half_width_of_1 :
    |noisiness (sixteen_powers_10_apart.map (↑) : List ℝ) ((50 : ℚ) : ℝ) ((3602879701896397 / 36028797018963968 : ℚ) : ℝ) 1 - ((2316755577541553 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast _ _ _ _) (by decide +kernel)

theorem noisiness_sixteen_powers_10_apart_at_a_half_width_of_3 :
    |noisiness (sixteen_powers_10_apart.map (↑) : List ℝ) ((50 : ℚ) : ℝ) ((3602879701896397 / 36028797018963968 : ℚ) : ℝ) 3 - ((1385722962267845 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast _ _ _ _) (by decide +kernel)

theorem noisiness_twenty_powers_in_decimal :
    |noisiness (twenty_powers_in_decimal.map (↑) : List ℝ) ((6070852297695429 / 18014398509481984 : ℚ) : ℝ) ((1 / 4 : ℚ) : ℝ) 2 - ((5547270889331355 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast _ _ _ _) (by decide +kernel)

theorem noisiness_twenty_powers_in_decimal_at_a_threshold_of_0 :
    |noisiness (twenty_powers_in_decimal.map (↑) : List ℝ) ((6070852297695429 / 18014398509481984 : ℚ) : ℝ) ((0 : ℚ) : ℝ) 2 - ((5468204884637351 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast _ _ _ _) (by decide +kernel)

theorem noisiness_twenty_powers_in_decimal_at_a_threshold_of_1 :
    |noisiness (twenty_powers_in_decimal.map (↑) : List ℝ) ((6070852297695429 / 18014398509481984 : ℚ) : ℝ) ((1 : ℚ) : ℝ) 2 - ((2025143933562435 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast _ _ _ _) (by decide +kernel)

theorem noisiness_eight_powers_at_the_limits_of_a_harmonic :
    |noisiness (eight_powers_at_the_limits_of_a_harmonic.map (↑) : List ℝ) ((200 : ℚ) : ℝ) ((1 / 4 : ℚ) : ℝ) 0 - ((7130699410003285 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (noisiness_cast _ _ _ _) (by decide +kernel)

end XtractSpec.Records
