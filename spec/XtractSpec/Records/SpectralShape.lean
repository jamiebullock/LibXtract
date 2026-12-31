/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.SpectralShape
import XtractSpec.Records.Series.harmonics_among_512_bins_seed_6
import XtractSpec.Records.Series.flat_harmonics_among_512_bins
import XtractSpec.Records.Series.harmonics_among_512_bins_seed_6_times_65536
import XtractSpec.Records.Series.harmonics_among_512_bins_seed_6_over_65536
import XtractSpec.Records.Series.harmonics_among_2048_bins_seed_7
import XtractSpec.Records.Series.spectrum_of_one_bin
import XtractSpec.Records.Series.harmonics_with_the_least_amplitudes
import XtractSpec.Records.Series.harmonic_with_the_least_square
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.one_value
import XtractSpec.Records.Series.spectrum_512_bins_seed_4
import XtractSpec.Records.Series.flat_spectrum_512_bins
import XtractSpec.Records.Series.spectrum_512_bins_seed_4_times_65536
import XtractSpec.Records.Series.spectrum_512_bins_seed_4_over_65536
import XtractSpec.Records.Series.spectrum_2048_bins_seed_5
import XtractSpec.Records.Series.spectrum_with_the_least_amplitude_sum
import XtractSpec.Records.Series.spectrum_with_the_least_frequency_spread
import XtractSpec.Records.Series.spectrum_of_two_bins_at_adjacent_frequencies

/-!
# Certified values of the features of the shape of a spectrum

Written by `tests/reference/generate/lean_spectral_shape.py` with the records
of `tests/reference/values/lean_spectral_shape.json`. Each list is the series
of that name in `tests/reference/series`, in the form it has there: its
prefix, then its cycle taken a number of times. Every value is the double
nearest the stored decimal. A series that other modules take too is in a
module of its name in `Series`. Each theorem is about the expected value of
one record.
-/

namespace XtractSpec.Records

def harmonic_spectrum_with_a_zero : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (6 : ℚ), (0 : ℚ),
    (3 : ℚ), (0 : ℚ),
    (0 : ℚ), (1 : ℚ),
    (5 / 2 : ℚ), (0 : ℚ),
    (3 / 2 : ℚ), (0 : ℚ),
    (1 / 4 : ℚ), (0 : ℚ),
    (11 / 4 : ℚ), (0 : ℚ),
    (-1 : ℚ), (-1 : ℚ),
    (100 : ℚ), (-1 : ℚ),
    (200 : ℚ), (-1 : ℚ),
    (300 : ℚ), (-1 : ℚ),
    (400 : ℚ), (-1 : ℚ),
    (500 : ℚ), (-1 : ℚ),
    (600 : ℚ), (-1 : ℚ),
    (700 : ℚ), (-1 : ℚ)]

theorem tristimulus_1_harmonic_spectrum_with_a_zero :
    tristimulus1 (harmonic_spectrum_with_a_zero.map (↑) : List ℝ) = ((3 / 8 : ℚ) : ℝ) :=
  eq_of_rat (tristimulus1_cast _) (by decide +kernel)

theorem tristimulus_2_harmonic_spectrum_with_a_zero :
    tristimulus2 (harmonic_spectrum_with_a_zero.map (↑) : List ℝ) = ((11 / 32 : ℚ) : ℝ) :=
  eq_of_rat (tristimulus2_cast _) (by decide +kernel)

theorem tristimulus_3_harmonic_spectrum_with_a_zero :
    tristimulus3 (harmonic_spectrum_with_a_zero.map (↑) : List ℝ) = ((9 / 32 : ℚ) : ℝ) :=
  eq_of_rat (tristimulus3_cast _) (by decide +kernel)

theorem odd_even_ratio_harmonic_spectrum_with_a_zero :
    |oddEvenRatio (harmonic_spectrum_with_a_zero.map (↑) : List ℝ) - ((1003519482185817 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (oddEvenRatio_cast _) (by decide +kernel)

theorem irregularity_j_harmonic_spectrum_with_a_zero :
    |irregularityJ (harmonic_spectrum_with_a_zero.map (↑) : List ℝ) - ((1496594968195717 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (irregularityJ_cast _) (by decide +kernel)

def falling_harmonics_between_empty_bins : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (0 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (-1 : ℚ),
    (-1 : ℚ), (110 : ℚ),
    (-1 : ℚ), (220 : ℚ),
    (-1 : ℚ), (330 : ℚ),
    (-1 : ℚ), (440 : ℚ),
    (-1 : ℚ), (550 : ℚ),
    (-1 : ℚ), (660 : ℚ),
    (-1 : ℚ), (770 : ℚ),
    (-1 : ℚ), (880 : ℚ),
    (-1 : ℚ), (990 : ℚ),
    (-1 : ℚ), (1100 : ℚ),
    (-1 : ℚ), (1210 : ℚ),
    (-1 : ℚ), (1320 : ℚ),
    (-1 : ℚ), (1430 : ℚ),
    (-1 : ℚ), (1540 : ℚ),
    (-1 : ℚ), (1650 : ℚ),
    (-1 : ℚ), (1760 : ℚ),
    (-1 : ℚ), (1870 : ℚ),
    (-1 : ℚ), (1980 : ℚ),
    (-1 : ℚ), (2090 : ℚ),
    (-1 : ℚ), (2200 : ℚ),
    (-1 : ℚ), (2310 : ℚ),
    (-1 : ℚ), (2420 : ℚ),
    (-1 : ℚ), (2530 : ℚ),
    (-1 : ℚ), (2640 : ℚ),
    (-1 : ℚ), (2750 : ℚ),
    (-1 : ℚ), (2860 : ℚ),
    (-1 : ℚ), (2970 : ℚ),
    (-1 : ℚ), (3080 : ℚ),
    (-1 : ℚ), (3190 : ℚ),
    (-1 : ℚ), (3300 : ℚ),
    (-1 : ℚ), (3410 : ℚ),
    (-1 : ℚ), (3520 : ℚ),
    (-1 : ℚ), (3630 : ℚ),
    (-1 : ℚ), (3740 : ℚ),
    (-1 : ℚ), (3850 : ℚ),
    (-1 : ℚ), (3960 : ℚ),
    (-1 : ℚ), (4070 : ℚ),
    (-1 : ℚ), (4180 : ℚ),
    (-1 : ℚ), (4290 : ℚ),
    (-1 : ℚ), (4400 : ℚ),
    (-1 : ℚ), (4510 : ℚ),
    (-1 : ℚ), (4620 : ℚ),
    (-1 : ℚ), (4730 : ℚ),
    (-1 : ℚ), (4840 : ℚ),
    (-1 : ℚ), (4950 : ℚ),
    (-1 : ℚ), (5060 : ℚ),
    (-1 : ℚ), (5170 : ℚ),
    (-1 : ℚ), (5280 : ℚ),
    (-1 : ℚ), (5390 : ℚ),
    (-1 : ℚ), (5500 : ℚ),
    (-1 : ℚ), (5610 : ℚ),
    (-1 : ℚ), (5720 : ℚ),
    (-1 : ℚ), (5830 : ℚ),
    (-1 : ℚ), (5940 : ℚ),
    (-1 : ℚ), (6050 : ℚ),
    (-1 : ℚ), (6160 : ℚ),
    (-1 : ℚ), (6270 : ℚ),
    (-1 : ℚ), (6380 : ℚ),
    (-1 : ℚ), (6490 : ℚ),
    (-1 : ℚ), (6600 : ℚ),
    (-1 : ℚ), (6710 : ℚ),
    (-1 : ℚ), (6820 : ℚ),
    (-1 : ℚ), (6930 : ℚ),
    (-1 : ℚ), (7040 : ℚ),
    (-1 : ℚ), (7150 : ℚ),
    (-1 : ℚ), (7260 : ℚ),
    (-1 : ℚ), (7370 : ℚ),
    (-1 : ℚ), (7480 : ℚ),
    (-1 : ℚ), (7590 : ℚ),
    (-1 : ℚ), (7700 : ℚ),
    (-1 : ℚ), (7810 : ℚ),
    (-1 : ℚ), (7920 : ℚ),
    (-1 : ℚ), (8030 : ℚ),
    (-1 : ℚ), (8140 : ℚ),
    (-1 : ℚ), (8250 : ℚ),
    (-1 : ℚ), (8360 : ℚ),
    (-1 : ℚ), (8470 : ℚ),
    (-1 : ℚ), (8580 : ℚ),
    (-1 : ℚ), (8690 : ℚ),
    (-1 : ℚ), (8800 : ℚ),
    (-1 : ℚ), (8910 : ℚ),
    (-1 : ℚ), (9020 : ℚ),
    (-1 : ℚ), (9130 : ℚ),
    (-1 : ℚ), (9240 : ℚ),
    (-1 : ℚ), (9350 : ℚ),
    (-1 : ℚ), (9460 : ℚ),
    (-1 : ℚ), (9570 : ℚ),
    (-1 : ℚ), (9680 : ℚ),
    (-1 : ℚ), (9790 : ℚ),
    (-1 : ℚ), (9900 : ℚ),
    (-1 : ℚ), (10010 : ℚ),
    (-1 : ℚ), (10120 : ℚ),
    (-1 : ℚ), (10230 : ℚ),
    (-1 : ℚ), (10340 : ℚ),
    (-1 : ℚ), (10450 : ℚ),
    (-1 : ℚ), (10560 : ℚ),
    (-1 : ℚ), (10670 : ℚ),
    (-1 : ℚ), (10780 : ℚ),
    (-1 : ℚ), (10890 : ℚ),
    (-1 : ℚ), (11000 : ℚ),
    (-1 : ℚ), (11110 : ℚ),
    (-1 : ℚ), (11220 : ℚ),
    (-1 : ℚ), (11330 : ℚ),
    (-1 : ℚ), (11440 : ℚ),
    (-1 : ℚ), (11550 : ℚ),
    (-1 : ℚ), (11660 : ℚ),
    (-1 : ℚ), (11770 : ℚ),
    (-1 : ℚ), (11880 : ℚ),
    (-1 : ℚ), (11990 : ℚ),
    (-1 : ℚ), (12100 : ℚ),
    (-1 : ℚ), (12210 : ℚ),
    (-1 : ℚ), (12320 : ℚ),
    (-1 : ℚ), (12430 : ℚ),
    (-1 : ℚ), (12540 : ℚ),
    (-1 : ℚ), (12650 : ℚ),
    (-1 : ℚ), (12760 : ℚ),
    (-1 : ℚ), (12870 : ℚ),
    (-1 : ℚ), (12980 : ℚ),
    (-1 : ℚ), (13090 : ℚ),
    (-1 : ℚ), (13200 : ℚ),
    (-1 : ℚ), (13310 : ℚ),
    (-1 : ℚ), (13420 : ℚ),
    (-1 : ℚ), (13530 : ℚ),
    (-1 : ℚ), (13640 : ℚ),
    (-1 : ℚ), (13750 : ℚ),
    (-1 : ℚ), (13860 : ℚ),
    (-1 : ℚ), (13970 : ℚ),
    (-1 : ℚ), (14080 : ℚ),
    (-1 : ℚ), (14190 : ℚ),
    (-1 : ℚ), (14300 : ℚ),
    (-1 : ℚ), (14410 : ℚ),
    (-1 : ℚ), (14520 : ℚ),
    (-1 : ℚ), (14630 : ℚ),
    (-1 : ℚ), (14740 : ℚ),
    (-1 : ℚ), (14850 : ℚ),
    (-1 : ℚ), (14960 : ℚ),
    (-1 : ℚ), (15070 : ℚ),
    (-1 : ℚ), (15180 : ℚ),
    (-1 : ℚ), (15290 : ℚ),
    (-1 : ℚ), (15400 : ℚ),
    (-1 : ℚ), (15510 : ℚ),
    (-1 : ℚ), (15620 : ℚ),
    (-1 : ℚ), (15730 : ℚ),
    (-1 : ℚ), (15840 : ℚ),
    (-1 : ℚ), (15950 : ℚ),
    (-1 : ℚ), (16060 : ℚ),
    (-1 : ℚ), (16170 : ℚ),
    (-1 : ℚ), (16280 : ℚ),
    (-1 : ℚ), (16390 : ℚ),
    (-1 : ℚ), (16500 : ℚ),
    (-1 : ℚ), (16610 : ℚ),
    (-1 : ℚ), (16720 : ℚ),
    (-1 : ℚ), (16830 : ℚ),
    (-1 : ℚ), (16940 : ℚ),
    (-1 : ℚ), (17050 : ℚ),
    (-1 : ℚ), (17160 : ℚ),
    (-1 : ℚ), (17270 : ℚ),
    (-1 : ℚ), (17380 : ℚ),
    (-1 : ℚ), (17490 : ℚ),
    (-1 : ℚ), (17600 : ℚ),
    (-1 : ℚ), (17710 : ℚ),
    (-1 : ℚ), (17820 : ℚ),
    (-1 : ℚ), (17930 : ℚ),
    (-1 : ℚ), (18040 : ℚ),
    (-1 : ℚ), (18150 : ℚ),
    (-1 : ℚ), (18260 : ℚ),
    (-1 : ℚ), (18370 : ℚ),
    (-1 : ℚ), (18480 : ℚ),
    (-1 : ℚ), (18590 : ℚ),
    (-1 : ℚ), (18700 : ℚ),
    (-1 : ℚ), (18810 : ℚ),
    (-1 : ℚ), (18920 : ℚ),
    (-1 : ℚ), (19030 : ℚ),
    (-1 : ℚ), (19140 : ℚ),
    (-1 : ℚ), (19250 : ℚ),
    (-1 : ℚ), (19360 : ℚ),
    (-1 : ℚ), (19470 : ℚ),
    (-1 : ℚ), (19580 : ℚ),
    (-1 : ℚ), (19690 : ℚ),
    (-1 : ℚ), (19800 : ℚ),
    (-1 : ℚ), (19910 : ℚ),
    (-1 : ℚ), (20020 : ℚ),
    (-1 : ℚ), (20130 : ℚ),
    (-1 : ℚ), (20240 : ℚ),
    (-1 : ℚ), (20350 : ℚ),
    (-1 : ℚ), (20460 : ℚ),
    (-1 : ℚ), (20570 : ℚ),
    (-1 : ℚ), (20680 : ℚ),
    (-1 : ℚ), (20790 : ℚ),
    (-1 : ℚ), (20900 : ℚ),
    (-1 : ℚ), (21010 : ℚ),
    (-1 : ℚ), (21120 : ℚ),
    (-1 : ℚ), (21230 : ℚ),
    (-1 : ℚ), (21340 : ℚ),
    (-1 : ℚ), (21450 : ℚ),
    (-1 : ℚ), (21560 : ℚ),
    (-1 : ℚ), (21670 : ℚ),
    (-1 : ℚ), (21780 : ℚ),
    (-1 : ℚ), (21890 : ℚ),
    (-1 : ℚ), (22000 : ℚ)]

theorem tristimulus_1_falling_harmonics_between_empty_bins :
    |tristimulus1 (falling_harmonics_between_empty_bins.map (↑) : List ℝ) - ((3640804751390043 / 288230376151711744 : ℚ) : ℝ)| ≤ ((1 / 1152921504606846976 : ℚ) : ℝ) :=
  within_of_rat (tristimulus1_cast _) (by decide +kernel)

theorem tristimulus_2_falling_harmonics_between_empty_bins :
    |tristimulus2 (falling_harmonics_between_empty_bins.map (↑) : List ℝ) - ((6068007918983405 / 288230376151711744 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (tristimulus2_cast _) (by decide +kernel)

theorem tristimulus_3_falling_harmonics_between_empty_bins :
    |tristimulus3 (falling_harmonics_between_empty_bins.map (↑) : List ℝ) - ((4351899429395911 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (tristimulus3_cast _) (by decide +kernel)

theorem odd_even_ratio_falling_harmonics_between_empty_bins :
    |oddEvenRatio (falling_harmonics_between_empty_bins.map (↑) : List ℝ) - ((6657495101330299 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (oddEvenRatio_cast _) (by decide +kernel)

theorem irregularity_j_falling_harmonics_between_empty_bins :
    |irregularityJ (falling_harmonics_between_empty_bins.map (↑) : List ℝ) - ((4423976515015811 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (irregularityJ_cast _) (by decide +kernel)

theorem tristimulus_1_harmonics_among_512_bins_seed_6 :
    |tristimulus1 (harmonics_among_512_bins_seed_6.map (↑) : List ℝ) - ((4897866029521439 / 2305843009213693952 : ℚ) : ℝ)| ≤ ((1 / 4611686018427387904 : ℚ) : ℝ) :=
  within_of_rat (tristimulus1_cast _) (by decide +kernel)

theorem tristimulus_2_harmonics_among_512_bins_seed_6 :
    |tristimulus2 (harmonics_among_512_bins_seed_6.map (↑) : List ℝ) - ((6993429515306619 / 288230376151711744 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (tristimulus2_cast _) (by decide +kernel)

theorem tristimulus_3_harmonics_among_512_bins_seed_6 :
    |tristimulus3 (harmonics_among_512_bins_seed_6.map (↑) : List ℝ) - ((4384761146604921 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (tristimulus3_cast _) (by decide +kernel)

theorem odd_even_ratio_harmonics_among_512_bins_seed_6 :
    |oddEvenRatio (harmonics_among_512_bins_seed_6.map (↑) : List ℝ) - ((5748688393047437 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (oddEvenRatio_cast _) (by decide +kernel)

theorem irregularity_j_harmonics_among_512_bins_seed_6 :
    |irregularityJ (harmonics_among_512_bins_seed_6.map (↑) : List ℝ) - ((7805816183353703 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (irregularityJ_cast _) (by decide +kernel)

theorem tristimulus_1_flat_harmonics_among_512_bins :
    |tristimulus1 (flat_harmonics_among_512_bins.map (↑) : List ℝ) - ((567382630219905 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 1152921504606846976 : ℚ) : ℝ) :=
  within_of_rat (tristimulus1_cast _) (by decide +kernel)

theorem tristimulus_2_flat_harmonics_among_512_bins :
    |tristimulus2 (flat_harmonics_among_512_bins.map (↑) : List ℝ) - ((1702147890659715 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (tristimulus2_cast _) (by decide +kernel)

theorem tristimulus_3_flat_harmonics_among_512_bins :
    |tristimulus3 (flat_harmonics_among_512_bins.map (↑) : List ℝ) - ((8723507939631039 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (tristimulus3_cast _) (by decide +kernel)

theorem odd_even_ratio_flat_harmonics_among_512_bins :
    |oddEvenRatio (flat_harmonics_among_512_bins.map (↑) : List ℝ) - ((285942833483841 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (oddEvenRatio_cast _) (by decide +kernel)

theorem irregularity_j_flat_harmonics_among_512_bins :
    |irregularityJ (flat_harmonics_among_512_bins.map (↑) : List ℝ) - ((567382630219905 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 1152921504606846976 : ℚ) : ℝ) :=
  within_of_rat (irregularityJ_cast _) (by decide +kernel)

theorem tristimulus_1_harmonics_among_512_bins_seed_6_times_65536 :
    |tristimulus1 (harmonics_among_512_bins_seed_6_times_65536.map (↑) : List ℝ) - ((4897866029521439 / 2305843009213693952 : ℚ) : ℝ)| ≤ ((1 / 4611686018427387904 : ℚ) : ℝ) :=
  within_of_rat (tristimulus1_cast _) (by decide +kernel)

theorem tristimulus_2_harmonics_among_512_bins_seed_6_times_65536 :
    |tristimulus2 (harmonics_among_512_bins_seed_6_times_65536.map (↑) : List ℝ) - ((6993429515306619 / 288230376151711744 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (tristimulus2_cast _) (by decide +kernel)

theorem tristimulus_3_harmonics_among_512_bins_seed_6_times_65536 :
    |tristimulus3 (harmonics_among_512_bins_seed_6_times_65536.map (↑) : List ℝ) - ((4384761146604921 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (tristimulus3_cast _) (by decide +kernel)

theorem odd_even_ratio_harmonics_among_512_bins_seed_6_times_65536 :
    |oddEvenRatio (harmonics_among_512_bins_seed_6_times_65536.map (↑) : List ℝ) - ((5748688393047437 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (oddEvenRatio_cast _) (by decide +kernel)

theorem irregularity_j_harmonics_among_512_bins_seed_6_times_65536 :
    |irregularityJ (harmonics_among_512_bins_seed_6_times_65536.map (↑) : List ℝ) - ((7805816183353703 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (irregularityJ_cast _) (by decide +kernel)

theorem tristimulus_1_harmonics_among_512_bins_seed_6_over_65536 :
    |tristimulus1 (harmonics_among_512_bins_seed_6_over_65536.map (↑) : List ℝ) - ((4897866029521439 / 2305843009213693952 : ℚ) : ℝ)| ≤ ((1 / 4611686018427387904 : ℚ) : ℝ) :=
  within_of_rat (tristimulus1_cast _) (by decide +kernel)

theorem tristimulus_2_harmonics_among_512_bins_seed_6_over_65536 :
    |tristimulus2 (harmonics_among_512_bins_seed_6_over_65536.map (↑) : List ℝ) - ((6993429515306619 / 288230376151711744 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (tristimulus2_cast _) (by decide +kernel)

theorem tristimulus_3_harmonics_among_512_bins_seed_6_over_65536 :
    |tristimulus3 (harmonics_among_512_bins_seed_6_over_65536.map (↑) : List ℝ) - ((4384761146604921 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (tristimulus3_cast _) (by decide +kernel)

theorem odd_even_ratio_harmonics_among_512_bins_seed_6_over_65536 :
    |oddEvenRatio (harmonics_among_512_bins_seed_6_over_65536.map (↑) : List ℝ) - ((5748688393047437 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (oddEvenRatio_cast _) (by decide +kernel)

theorem irregularity_j_harmonics_among_512_bins_seed_6_over_65536 :
    |irregularityJ (harmonics_among_512_bins_seed_6_over_65536.map (↑) : List ℝ) - ((7805816183353703 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (irregularityJ_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem tristimulus_1_harmonics_among_2048_bins_seed_7 :
    |tristimulus1 (harmonics_among_2048_bins_seed_7.map (↑) : List ℝ) - ((4662433725057527 / 2305843009213693952 : ℚ) : ℝ)| ≤ ((1 / 4611686018427387904 : ℚ) : ℝ) :=
  within_of_rat (tristimulus1_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem tristimulus_2_harmonics_among_2048_bins_seed_7 :
    |tristimulus2 (harmonics_among_2048_bins_seed_7.map (↑) : List ℝ) - ((157670410263577 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 1152921504606846976 : ℚ) : ℝ) :=
  within_of_rat (tristimulus2_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem tristimulus_3_harmonics_among_2048_bins_seed_7 :
    |tristimulus3 (harmonics_among_2048_bins_seed_7.map (↑) : List ℝ) - ((4455075708935349 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (tristimulus3_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem odd_even_ratio_harmonics_among_2048_bins_seed_7 :
    |oddEvenRatio (harmonics_among_2048_bins_seed_7.map (↑) : List ℝ) - ((8885744141598993 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (oddEvenRatio_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem irregularity_j_harmonics_among_2048_bins_seed_7 :
    |irregularityJ (harmonics_among_2048_bins_seed_7.map (↑) : List ℝ) - ((8937815800365611 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (irregularityJ_cast _) (by decide +kernel)

theorem tristimulus_1_spectrum_of_one_bin :
    tristimulus1 (spectrum_of_one_bin.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (tristimulus1_cast _) (by decide +kernel)

theorem tristimulus_2_spectrum_of_one_bin :
    tristimulus2 (spectrum_of_one_bin.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (tristimulus2_cast _) (by decide +kernel)

theorem tristimulus_3_spectrum_of_one_bin :
    tristimulus3 (spectrum_of_one_bin.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (tristimulus3_cast _) (by decide +kernel)

theorem irregularity_j_spectrum_of_one_bin :
    irregularityJ (spectrum_of_one_bin.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (irregularityJ_cast _) (by decide +kernel)

theorem tristimulus_1_harmonics_with_the_least_amplitudes :
    |tristimulus1 (harmonics_with_the_least_amplitudes.map (↑) : List ℝ) - ((6004799503160661 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (tristimulus1_cast _) (by decide +kernel)

theorem tristimulus_2_harmonics_with_the_least_amplitudes :
    |tristimulus2 (harmonics_with_the_least_amplitudes.map (↑) : List ℝ) - ((6004799503160661 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (tristimulus2_cast _) (by decide +kernel)

theorem tristimulus_3_harmonics_with_the_least_amplitudes :
    |tristimulus3 (harmonics_with_the_least_amplitudes.map (↑) : List ℝ) - ((6004799503160661 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (tristimulus3_cast _) (by decide +kernel)

theorem odd_even_ratio_harmonics_with_the_least_amplitudes :
    oddEvenRatio (harmonics_with_the_least_amplitudes.map (↑) : List ℝ) = ((2 : ℚ) : ℝ) :=
  eq_of_rat (oddEvenRatio_cast _) (by decide +kernel)

theorem irregularity_j_harmonic_with_the_least_square :
    irregularityJ (harmonic_with_the_least_square.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (irregularityJ_cast _) (by decide +kernel)

def harmonics_with_a_zero : List ℚ :=
  [(6 : ℚ), (3 : ℚ),
    (0 : ℚ), (5 / 2 : ℚ),
    (3 / 2 : ℚ), (1 / 4 : ℚ),
    (11 / 4 : ℚ)]

def falling_harmonics_cycle : List ℚ :=
  (List.replicate 125 [(8106479329266893 / 9007199254740992 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (1 / 2 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (3602879701896397 / 72057594037927936 : ℚ)]).flatten

theorem rolloff_harmonics_with_a_zero :
    rolloff (harmonics_with_a_zero.map (↑) : List ℝ) ((11025 / 64 : ℚ) : ℝ) ((575 / 8 : ℚ) : ℝ) = ((33075 / 64 : ℚ) : ℝ) :=
  eq_of_rat (rolloff_cast _ _ _) (by decide +kernel)

theorem rolloff_falling_harmonics_cycle :
    rolloff (falling_harmonics_cycle.map (↑) : List ℝ) ((24 : ℚ) : ℝ) ((95 : ℚ) : ℝ) = ((22728 : ℚ) : ℝ) :=
  eq_of_rat (rolloff_cast _ _ _) (by decide +kernel)

theorem rolloff_positive_1024_seed_1 :
    rolloff (positive_1024_seed_1.map (↑) : List ℝ) ((11025 / 512 : ℚ) : ℝ) ((95 : ℚ) : ℝ) = ((1334025 / 64 : ℚ) : ℝ) :=
  eq_of_rat (rolloff_cast _ _ _) (by decide +kernel)

theorem rolloff_constant_1024 :
    rolloff (constant_1024.map (↑) : List ℝ) ((11025 / 512 : ℚ) : ℝ) ((95 : ℚ) : ℝ) = ((2679075 / 128 : ℚ) : ℝ) :=
  eq_of_rat (rolloff_cast _ _ _) (by decide +kernel)

theorem rolloff_positive_1024_seed_1_times_65536 :
    rolloff (positive_1024_seed_1_times_65536.map (↑) : List ℝ) ((11025 / 512 : ℚ) : ℝ) ((95 : ℚ) : ℝ) = ((1334025 / 64 : ℚ) : ℝ) :=
  eq_of_rat (rolloff_cast _ _ _) (by decide +kernel)

theorem rolloff_positive_1024_seed_1_over_65536 :
    rolloff (positive_1024_seed_1_over_65536.map (↑) : List ℝ) ((11025 / 512 : ℚ) : ℝ) ((95 : ℚ) : ℝ) = ((1334025 / 64 : ℚ) : ℝ) :=
  eq_of_rat (rolloff_cast _ _ _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem rolloff_positive_4096_seed_3 :
    rolloff (positive_4096_seed_3.map (↑) : List ℝ) ((11025 / 2048 : ℚ) : ℝ) ((95 : ℚ) : ℝ) = ((42986475 / 2048 : ℚ) : ℝ) :=
  eq_of_rat (rolloff_cast _ _ _) (by decide +kernel)

theorem rolloff_one_value :
    rolloff (one_value.map (↑) : List ℝ) ((22050 : ℚ) : ℝ) ((95 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (rolloff_cast _ _ _) (by decide +kernel)

theorem rolloff_positive_1024_seed_1_at_0_percent :
    rolloff (positive_1024_seed_1.map (↑) : List ℝ) ((11025 / 512 : ℚ) : ℝ) ((0 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (rolloff_cast _ _ _) (by decide +kernel)

theorem rolloff_positive_1024_seed_1_at_100_percent :
    rolloff (positive_1024_seed_1.map (↑) : List ℝ) ((11025 / 512 : ℚ) : ℝ) ((100 : ℚ) : ℝ) = ((11278575 / 512 : ℚ) : ℝ) :=
  eq_of_rat (rolloff_cast _ _ _) (by decide +kernel)

def spectrum_with_an_empty_first_bin : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (4 : ℚ), (3 : ℚ),
    (1 : ℚ), (-1 : ℚ),
    (0 : ℚ), (100 : ℚ),
    (200 : ℚ), (300 : ℚ)]

theorem spectral_slope_spectrum_with_an_empty_first_bin :
    |spectralSlope (spectrum_with_an_empty_first_bin.map (↑) : List ℝ) - ((1152921504606847 / 4611686018427387904 : ℚ) : ℝ)| ≤ ((1 / 36893488147419103232 : ℚ) : ℝ) :=
  within_of_rat (spectralSlope_cast _) (by decide +kernel)

def falling_spectrum_64_bins : List ℚ :=
  [(1 : ℚ), (1 / 2 : ℚ),
    (6004199023210345 / 18014398509481984 : ℚ), (1 / 4 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (6002397583359397 / 36028797018963968 : ℚ),
    (5144912214308055 / 36028797018963968 : ℚ), (1 / 8 : ℚ),
    (4002799348806897 / 36028797018963968 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (6550035298047649 / 72057594037927936 : ℚ), (6002397583359397 / 72057594037927936 : ℚ),
    (2770614490758329 / 36028797018963968 : ℚ), (5144912214308055 / 72057594037927936 : ℚ),
    (4799035762926001 / 72057594037927936 : ℚ), (1 / 16 : ℚ),
    (8473973058860325 / 144115188075855872 : ℚ), (7998392938210001 / 144115188075855872 : ℚ),
    (7580458892790019 / 144115188075855872 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (1714970738102685 / 36028797018963968 : ℚ), (6542829538643857 / 144115188075855872 : ℚ),
    (6254599162492145 / 144115188075855872 : ℚ), (1498797955988901 / 36028797018963968 : ℚ),
    (5764607523034235 / 144115188075855872 : ℚ), (5534023222112865 / 144115188075855872 : ℚ),
    (5332261958806667 / 144115188075855872 : ℚ), (5144912214308055 / 144115188075855872 : ℚ),
    (2478781234904721 / 72057594037927936 : ℚ), (4799035762926001 / 144115188075855872 : ℚ),
    (4640509056042559 / 144115188075855872 : ℚ), (4496393867966703 / 144115188075855872 : ℚ),
    (4366690198698433 / 144115188075855872 : ℚ), (8473973058860325 / 288230376151711744 : ℚ),
    (8214565720323785 / 288230376151711744 : ℚ), (7983981419402415 / 288230376151711744 : ℚ),
    (7782220156096217 / 288230376151711744 : ℚ), (7580458892790019 / 288230376151711744 : ℚ),
    (7378697629483821 / 288230376151711744 : ℚ), (3602879701896397 / 144115188075855872 : ℚ),
    (7003998140486595 / 288230376151711744 : ℚ), (1714970738102685 / 72057594037927936 : ℚ),
    (208967022709991 / 9007199254740992 : ℚ), (6542829538643857 / 288230376151711744 : ℚ),
    (6398714350568001 / 288230376151711744 : ℚ), (6254599162492145 / 288230376151711744 : ℚ),
    (6110483974416289 / 288230376151711744 : ℚ), (1498797955988901 / 72057594037927936 : ℚ),
    (734987459186865 / 36028797018963968 : ℚ), (5764607523034235 / 288230376151711744 : ℚ),
    (2824657686286775 / 144115188075855872 : ℚ), (5534023222112865 / 288230376151711744 : ℚ),
    (5418731071652181 / 288230376151711744 : ℚ), (5332261958806667 / 288230376151711744 : ℚ),
    (5216969808345983 / 288230376151711744 : ℚ), (5130500695500469 / 288230376151711744 : ℚ),
    (1261007895663739 / 72057594037927936 : ℚ), (2478781234904721 / 144115188075855872 : ℚ),
    (608886669620491 / 36028797018963968 : ℚ), (4784624244118415 / 288230376151711744 : ℚ),
    (4698155131272901 / 288230376151711744 : ℚ), (4640509056042559 / 288230376151711744 : ℚ),
    (2277019971598523 / 144115188075855872 : ℚ), (4496393867966703 / 288230376151711744 : ℚ),
    (0 : ℚ), (11025 / 32 : ℚ),
    (11025 / 16 : ℚ), (33075 / 32 : ℚ),
    (11025 / 8 : ℚ), (55125 / 32 : ℚ),
    (33075 / 16 : ℚ), (77175 / 32 : ℚ),
    (11025 / 4 : ℚ), (99225 / 32 : ℚ),
    (55125 / 16 : ℚ), (121275 / 32 : ℚ),
    (33075 / 8 : ℚ), (143325 / 32 : ℚ),
    (77175 / 16 : ℚ), (165375 / 32 : ℚ),
    (11025 / 2 : ℚ), (187425 / 32 : ℚ),
    (99225 / 16 : ℚ), (209475 / 32 : ℚ),
    (55125 / 8 : ℚ), (231525 / 32 : ℚ),
    (121275 / 16 : ℚ), (253575 / 32 : ℚ),
    (33075 / 4 : ℚ), (275625 / 32 : ℚ),
    (143325 / 16 : ℚ), (297675 / 32 : ℚ),
    (77175 / 8 : ℚ), (319725 / 32 : ℚ),
    (165375 / 16 : ℚ), (341775 / 32 : ℚ),
    (11025 : ℚ), (363825 / 32 : ℚ),
    (187425 / 16 : ℚ), (385875 / 32 : ℚ),
    (99225 / 8 : ℚ), (407925 / 32 : ℚ),
    (209475 / 16 : ℚ), (429975 / 32 : ℚ),
    (55125 / 4 : ℚ), (452025 / 32 : ℚ),
    (231525 / 16 : ℚ), (474075 / 32 : ℚ),
    (121275 / 8 : ℚ), (496125 / 32 : ℚ),
    (253575 / 16 : ℚ), (518175 / 32 : ℚ),
    (33075 / 2 : ℚ), (540225 / 32 : ℚ),
    (275625 / 16 : ℚ), (562275 / 32 : ℚ),
    (143325 / 8 : ℚ), (584325 / 32 : ℚ),
    (297675 / 16 : ℚ), (606375 / 32 : ℚ),
    (77175 / 4 : ℚ), (628425 / 32 : ℚ),
    (319725 / 16 : ℚ), (650475 / 32 : ℚ),
    (165375 / 8 : ℚ), (672525 / 32 : ℚ),
    (341775 / 16 : ℚ), (694575 / 32 : ℚ)]

theorem spectral_slope_falling_spectrum_64_bins :
    |spectralSlope (falling_spectrum_64_bins.map (↑) : List ℝ) - ((-5968524531374029 / 2361183241434822606848 : ℚ) : ℝ)| ≤ ((1 / 4722366482869645213696 : ℚ) : ℝ) :=
  within_of_rat (spectralSlope_cast _) (by decide +kernel)

theorem spectral_slope_spectrum_512_bins_seed_4 :
    |spectralSlope (spectrum_512_bins_seed_4.map (↑) : List ℝ) - ((-3404294321550779 / 4835703278458516698824704 : ℚ) : ℝ)| ≤ ((1 / 19342813113834066795298816 : ℚ) : ℝ) :=
  within_of_rat (spectralSlope_cast _) (by decide +kernel)

theorem spectral_slope_flat_spectrum_512_bins :
    spectralSlope (flat_spectrum_512_bins.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (spectralSlope_cast _) (by decide +kernel)

theorem spectral_slope_spectrum_512_bins_seed_4_times_65536 :
    |spectralSlope (spectrum_512_bins_seed_4_times_65536.map (↑) : List ℝ) - ((-3404294321550779 / 4835703278458516698824704 : ℚ) : ℝ)| ≤ ((1 / 19342813113834066795298816 : ℚ) : ℝ) :=
  within_of_rat (spectralSlope_cast _) (by decide +kernel)

theorem spectral_slope_spectrum_512_bins_seed_4_over_65536 :
    |spectralSlope (spectrum_512_bins_seed_4_over_65536.map (↑) : List ℝ) - ((-3404294321550779 / 4835703278458516698824704 : ℚ) : ℝ)| ≤ ((1 / 19342813113834066795298816 : ℚ) : ℝ) :=
  within_of_rat (spectralSlope_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem spectral_slope_spectrum_2048_bins_seed_5 :
    |spectralSlope (spectrum_2048_bins_seed_5.map (↑) : List ℝ) - ((-8004274924428091 / 9671406556917033397649408 : ℚ) : ℝ)| ≤ ((1 / 19342813113834066795298816 : ℚ) : ℝ) :=
  within_of_rat (spectralSlope_cast _) (by decide +kernel)

theorem spectral_slope_spectrum_with_the_least_amplitude_sum :
    |spectralSlope (spectrum_with_the_least_amplitude_sum.map (↑) : List ℝ) - ((-5764607523034235 / 576460752303423488 : ℚ) : ℝ)| ≤ ((1 / 1152921504606846976 : ℚ) : ℝ) :=
  within_of_rat (spectralSlope_cast _) (by decide +kernel)

theorem spectral_slope_spectrum_with_the_least_frequency_spread :
    spectralSlope (spectrum_with_the_least_frequency_spread.map (↑) : List ℝ) = ((112472844863579909570263462692149546471742427957547915827518889315295939516787196757976017152597271428748022765838022378080206651387357492225212879521629096378368 : ℚ) : ℝ) :=
  eq_of_rat (spectralSlope_cast _) (by decide +kernel)

theorem spectral_slope_spectrum_of_two_bins_at_adjacent_frequencies :
    spectralSlope (spectrum_of_two_bins_at_adjacent_frequencies.map (↑) : List ℝ) = ((35184372088832 : ℚ) : ℝ) :=
  eq_of_rat (spectralSlope_cast _) (by decide +kernel)

end XtractSpec.Records
