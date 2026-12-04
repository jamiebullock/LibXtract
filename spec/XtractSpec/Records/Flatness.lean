/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Flatness
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.one_value
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536

/-!
# Certified values of the flatness in decibels and the tonality of a spectrum

Written by `tests/reference/generate/lean_flatness.py` with the records of
`tests/reference/values/lean_flatness.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

theorem flatness_positive_1024_seed_1 :
    |flatness (positive_1024_seed_1.map (↑) : List ℝ) - ((6625589309701211 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  flatness_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem flatness_constant_1024 :
    flatness (constant_1024.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (flatness_eq_of_rat (d := 1) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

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

theorem flatness_one_value :
    flatness (one_value.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (flatness_eq_of_rat (d := 1) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem flatness_positive_4096_seed_3 :
    |flatness (positive_4096_seed_3.map (↑) : List ℝ) - ((833223110471829 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  flatness_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def eight_coefficients_one_of_0 : List ℚ :=
  [(3602879701896397 / 9007199254740992 : ℚ), (4278419646001971 / 2251799813685248 : ℚ),
    (3 / 4 : ℚ), (0 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (2476979795053773 / 2251799813685248 : ℚ),
    (5854679515581645 / 2251799813685248 : ℚ), (8106479329266893 / 9007199254740992 : ℚ)]

theorem flatness_eight_coefficients_one_of_0 :
    flatness (eight_coefficients_one_of_0.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (flatness_eq_zero_of_rat (by decide +kernel)) (by decide +kernel)

def eight_coefficients_one_above_0 : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (3 / 4 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ)]

theorem flatness_eight_coefficients_one_above_0 :
    flatness (eight_coefficients_one_above_0.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (flatness_eq_zero_of_rat (by decide +kernel)) (by decide +kernel)

def eight_coefficients_one_at_the_least_value : List ℚ :=
  [(3602879701896397 / 9007199254740992 : ℚ), (4278419646001971 / 2251799813685248 : ℚ),
    (3 / 4 : ℚ), (1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (2476979795053773 / 2251799813685248 : ℚ),
    (5854679515581645 / 2251799813685248 : ℚ), (8106479329266893 / 9007199254740992 : ℚ)]

theorem flatness_eight_coefficients_one_at_the_least_value :
    |flatness (eight_coefficients_one_at_the_least_value.map (↑) : List ℝ) - ((2273026475301755 / 766247770432944429179173513575154591809369561091801088 : ℚ) : ℝ)| ≤ ((1 / 3064991081731777716716694054300618367237478244367204352 : ℚ) : ℝ) :=
  flatness_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem flatness_positive_1024_seed_1_times_65536 :
    |flatness (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((6625589309701211 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  by rw [positive_1024_seed_1_times_65536, map_cast_times, flatness_level _ (by norm_num)]; exact flatness_positive_1024_seed_1

theorem flatness_positive_1024_seed_1_over_65536 :
    |flatness (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((6625589309701211 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  by rw [positive_1024_seed_1_over_65536, map_cast_over, flatness_level _ (by norm_num)]; exact flatness_positive_1024_seed_1

theorem flatness_db_flatness_of_0_37 :
    |flatnessDb ((3332663724254167 / 9007199254740992 : ℚ) : ℝ) - ((-75962756038715 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  flatnessDb_within (by decide +kernel) (by decide +kernel)

theorem flatness_db_flatness_of_0 :
    |flatnessDb 0 - ((-7335760381768015 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 35184372088832 : ℚ) : ℝ) :=
  flatnessDb_zero_within (by decide +kernel)

theorem tonality_above_minus_60_decibels :
    |tonality ((-8219069319951155 / 1125899906842624 : ℚ) : ℝ) - ((8767007274614565 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (tonality_cast _) (by decide +kernel)

theorem tonality_below_minus_60_decibels :
    tonality ((-75 : ℚ) : ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (tonality_cast _) (by decide +kernel)

end XtractSpec.Records
