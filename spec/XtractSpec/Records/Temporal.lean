/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Temporal
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.signed_1024_seed_2
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536
import XtractSpec.Records.Series.two_values
import XtractSpec.Records.Series.one_value
import XtractSpec.Records.Series.positive_1024_seed_26_ending_at_its_peak
import XtractSpec.Records.Series.signed_1024_seed_27_ending_at_its_peak
import XtractSpec.Records.Series.positive_4096_seed_28_ending_at_its_peak
import XtractSpec.Records.Series.positive_1024_seed_26_ending_at_its_peak_times_65536
import XtractSpec.Records.Series.positive_1024_seed_26_ending_at_its_peak_over_65536

/-!
# Certified values of the features of the shape of a series over time

Written by `tests/reference/generate/lean_temporal.py` with the records of
`tests/reference/values/lean_temporal.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def rise_and_fall_with_ties : List ℚ :=
  [(1 : ℚ), (1 / 4 : ℚ),
    (2 : ℚ), (4 : ℚ),
    (4 : ℚ), (2 : ℚ),
    (1 / 4 : ℚ), (3 / 2 : ℚ),
    (1 : ℚ)]

def tenths_with_ties_cycle : List ℚ :=
  (List.replicate 125 [(5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (8106479329266893 / 9007199254740992 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (5404319552844595 / 9007199254740992 : ℚ)]).flatten

theorem temporal_centroid_positive_1024_seed_1 :
    |temporalCentroid (positive_1024_seed_1.map (↑) : List ℝ) - ((2260262541263739 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (temporalCentroid_cast _) (by decide +kernel)

theorem temporal_centroid_signed_1024_seed_2 :
    |temporalCentroid (signed_1024_seed_2.map (↑) : List ℝ) - ((7007716347147067 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (temporalCentroid_cast _) (by decide +kernel)

theorem temporal_centroid_constant_1024 :
    temporalCentroid (constant_1024.map (↑) : List ℝ) = ((1 / 2 : ℚ) : ℝ) :=
  eq_of_rat (temporalCentroid_cast _) (by decide +kernel)

theorem temporal_centroid_rise_and_fall_with_ties :
    temporalCentroid (rise_and_fall_with_ties.map (↑) : List ℝ) = ((249 / 512 : ℚ) : ℝ) :=
  eq_of_rat (temporalCentroid_cast _) (by decide +kernel)

theorem temporal_centroid_tenths_with_ties_cycle :
    |temporalCentroid (tenths_with_ties_cycle.map (↑) : List ℝ) - ((2252155716927493 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (temporalCentroid_cast _) (by decide +kernel)

def two_values_rising : List ℚ :=
  [(1 / 2 : ℚ), (3 / 2 : ℚ)]

theorem temporal_centroid_two_values_rising :
    temporalCentroid (two_values_rising.map (↑) : List ℝ) = ((3 / 4 : ℚ) : ℝ) :=
  eq_of_rat (temporalCentroid_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem temporal_centroid_positive_4096_seed_3 :
    |temporalCentroid (positive_4096_seed_3.map (↑) : List ℝ) - ((2244955358037033 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (temporalCentroid_cast _) (by decide +kernel)

theorem temporal_centroid_positive_1024_seed_1_times_65536 :
    |temporalCentroid (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((2260262541263739 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (temporalCentroid_cast _) (by decide +kernel)

theorem temporal_centroid_positive_1024_seed_1_over_65536 :
    |temporalCentroid (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((2260262541263739 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (temporalCentroid_cast _) (by decide +kernel)

def two_zeros_then_the_least_value : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ)]

theorem temporal_centroid_two_zeros_then_the_least_value :
    temporalCentroid (two_zeros_then_the_least_value.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (temporalCentroid_cast _) (by decide +kernel)

theorem max_position_positive_1024_seed_1 :
    |maxPosition (positive_1024_seed_1.map (↑) : List ℝ) - ((1250266172212337 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (maxPosition_eq_of_rat (k := 284) (q := 5612611035610481 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem max_position_signed_1024_seed_2 :
    |maxPosition (signed_1024_seed_2.map (↑) : List ℝ) - ((6154479256171997 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (maxPosition_eq_of_rat (k := 699) (q := 5595722537007841 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem max_position_constant_1024 :
    maxPosition (constant_1024.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (maxPosition_eq_of_rat (k := 0) (q := 11 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem max_position_rise_and_fall_with_ties :
    maxPosition (rise_and_fall_with_ties.map (↑) : List ℝ) = ((3 / 8 : ℚ) : ℝ) :=
  eq_of_rat (maxPosition_eq_of_rat (k := 3) (q := 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem max_position_tenths_with_ties_cycle :
    |maxPosition (tenths_with_ties_cycle.map (↑) : List ℝ) - ((1731113370280551 / 576460752303423488 : ℚ) : ℝ)| ≤ ((1 / 4611686018427387904 : ℚ) : ℝ) :=
  within_of_rat (maxPosition_eq_of_rat (k := 3) (q := 8106479329266893 / 9007199254740992) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem max_position_two_values :
    maxPosition (two_values.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (maxPosition_eq_of_rat (k := 0) (q := 5 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem max_position_positive_4096_seed_3 :
    |maxPosition (positive_4096_seed_3.map (↑) : List ℝ) - ((1964207310008231 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 72057594037927936 : ℚ) : ℝ) :=
  within_of_rat (maxPosition_eq_of_rat (k := 893) (q := 5623870034678907 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem max_position_positive_1024_seed_1_times_65536 :
    |maxPosition (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((1250266172212337 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (maxPosition_eq_of_rat (k := 284) (q := 5612611035610481 / 8589934592) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem max_position_positive_1024_seed_1_over_65536 :
    |maxPosition (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((1250266172212337 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (maxPosition_eq_of_rat (k := 284) (q := 5612611035610481 / 36893488147419103232) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem min_position_positive_1024_seed_1 :
    |minPosition (positive_1024_seed_1.map (↑) : List ℝ) - ((7739323699821439 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (minPosition_eq_of_rat (k := 879) (q := 5764607523034235 / 576460752303423488) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem min_position_signed_1024_seed_2 :
    |minPosition (signed_1024_seed_2.map (↑) : List ℝ) - ((8223581724269879 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (minPosition_eq_of_rat (k := 467) (q := -5623870034678907 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem min_position_constant_1024 :
    minPosition (constant_1024.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (minPosition_eq_of_rat (k := 0) (q := 11 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem min_position_rise_and_fall_with_ties :
    minPosition (rise_and_fall_with_ties.map (↑) : List ℝ) = ((1 / 8 : ℚ) : ℝ) :=
  eq_of_rat (minPosition_eq_of_rat (k := 1) (q := 1 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem min_position_tenths_with_ties_cycle :
    |minPosition (tenths_with_ties_cycle.map (↑) : List ℝ) - ((577037790093517 / 576460752303423488 : ℚ) : ℝ)| ≤ ((1 / 9223372036854775808 : ℚ) : ℝ) :=
  within_of_rat (minPosition_eq_of_rat (k := 1) (q := 3602879701896397 / 36028797018963968) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem min_position_two_values :
    minPosition (two_values.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (minPosition_eq_of_rat (k := 1) (q := -1 / 2) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem min_position_positive_4096_seed_3 :
    |minPosition (positive_4096_seed_3.map (↑) : List ℝ) - ((2560288139809161 / 36028797018963968 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (minPosition_eq_of_rat (k := 291) (q := 5764607523034235 / 576460752303423488) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem min_position_positive_1024_seed_1_times_65536 :
    |minPosition (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((7739323699821439 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (minPosition_eq_of_rat (k := 879) (q := 5764607523034235 / 8796093022208) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem min_position_positive_1024_seed_1_over_65536 :
    |minPosition (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((7739323699821439 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (minPosition_eq_of_rat (k := 879) (q := 5764607523034235 / 37778931862957161709568) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem peak_asymmetry_positive_1024_seed_1 :
    |peakAsymmetry (positive_1024_seed_1.map (↑) : List ℝ) - ((6136677717948641 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  within_of_rat (peakAsymmetry_eq_of_rat (k := 284) (q := 5612611035610481 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem peak_asymmetry_signed_1024_seed_2 :
    |peakAsymmetry (signed_1024_seed_2.map (↑) : List ℝ) - ((510289834749437 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (peakAsymmetry_eq_of_rat (k := 699) (q := 5595722537007841 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem peak_asymmetry_constant_1024 :
    peakAsymmetry (constant_1024.map (↑) : List ℝ) = ((1024 : ℚ) : ℝ) :=
  eq_of_rat (peakAsymmetry_eq_of_rat (k := 0) (q := 11 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem peak_asymmetry_rise_and_fall_with_ties :
    |peakAsymmetry (rise_and_fall_with_ties.map (↑) : List ℝ) - ((8405828384617335 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (peakAsymmetry_eq_of_rat (k := 3) (q := 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem peak_asymmetry_tenths_with_ties_cycle :
    |peakAsymmetry (tenths_with_ties_cycle.map (↑) : List ℝ) - ((2053950549921441 / 8796093022208 : ℚ) : ℝ)| ≤ ((1 / 70368744177664 : ℚ) : ℝ) :=
  within_of_rat (peakAsymmetry_eq_of_rat (k := 3) (q := 8106479329266893 / 9007199254740992) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem peak_asymmetry_one_value :
    peakAsymmetry (one_value.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (peakAsymmetry_eq_of_rat (k := 0) (q := 5 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem peak_asymmetry_positive_4096_seed_3 :
    |peakAsymmetry (positive_4096_seed_3.map (↑) : List ℝ) - ((2012204608303903 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  within_of_rat (peakAsymmetry_eq_of_rat (k := 893) (q := 5623870034678907 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem peak_asymmetry_positive_1024_seed_1_times_65536 :
    |peakAsymmetry (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((6136677717948641 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  within_of_rat (peakAsymmetry_eq_of_rat (k := 284) (q := 5612611035610481 / 8589934592) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem peak_asymmetry_positive_1024_seed_1_over_65536 :
    |peakAsymmetry (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((6136677717948641 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  within_of_rat (peakAsymmetry_eq_of_rat (k := 284) (q := 5612611035610481 / 36893488147419103232) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

def the_least_value_then_zero : List ℚ :=
  [(1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ), (0 : ℚ)]

theorem peak_asymmetry_the_least_value_then_zero :
    peakAsymmetry (the_least_value_then_zero.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (peakAsymmetry_eq_of_rat (k := 0) (q := 1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem time_reversal_asymmetry_positive_1024_seed_1 :
    |timeReversalAsymmetry (positive_1024_seed_1.map (↑) : List ℝ) 1 - ((-8296252160044781 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (timeReversalAsymmetry_cast _ _) (by decide +kernel)

theorem time_reversal_asymmetry_signed_1024_seed_2 :
    |timeReversalAsymmetry (signed_1024_seed_2.map (↑) : List ℝ) 1 - ((-2806573978897837 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) :=
  within_of_rat (timeReversalAsymmetry_cast _ _) (by decide +kernel)

theorem time_reversal_asymmetry_constant_1024 :
    timeReversalAsymmetry (constant_1024.map (↑) : List ℝ) 1 = ((0 : ℚ) : ℝ) :=
  eq_of_rat (timeReversalAsymmetry_cast _ _) (by decide +kernel)

theorem time_reversal_asymmetry_rise_and_fall_with_ties :
    timeReversalAsymmetry (rise_and_fall_with_ties.map (↑) : List ℝ) 1 = ((-15 / 256 : ℚ) : ℝ) :=
  eq_of_rat (timeReversalAsymmetry_cast _ _) (by decide +kernel)

theorem time_reversal_asymmetry_two_values :
    timeReversalAsymmetry (two_values.map (↑) : List ℝ) 1 = ((35 / 32 : ℚ) : ℝ) :=
  eq_of_rat (timeReversalAsymmetry_cast _ _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem time_reversal_asymmetry_positive_4096_seed_3 :
    |timeReversalAsymmetry (positive_4096_seed_3.map (↑) : List ℝ) 1 - ((8064990942144931 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  within_of_rat (timeReversalAsymmetry_cast _ _) (by decide +kernel)

theorem time_reversal_asymmetry_positive_1024_seed_1_times_65536 :
    |timeReversalAsymmetry (positive_1024_seed_1_times_65536.map (↑) : List ℝ) 1 - ((-8296252160044781 / 32 : ℚ) : ℝ)| ≤ ((1 / 64 : ℚ) : ℝ) :=
  within_of_rat (timeReversalAsymmetry_cast _ _) (by decide +kernel)

theorem time_reversal_asymmetry_positive_1024_seed_1_over_65536 :
    |timeReversalAsymmetry (positive_1024_seed_1_over_65536.map (↑) : List ℝ) 1 - ((-8296252160044781 / 2535301200456458802993406410752 : ℚ) : ℝ)| ≤ ((1 / 5070602400912917605986812821504 : ℚ) : ℝ) :=
  within_of_rat (timeReversalAsymmetry_cast _ _) (by decide +kernel)

theorem time_reversal_asymmetry_tenths_with_ties_cycle :
    |timeReversalAsymmetry (tenths_with_ties_cycle.map (↑) : List ℝ) 3 - ((-1617790556614825 / 576460752303423488 : ℚ) : ℝ)| ≤ ((1 / 4611686018427387904 : ℚ) : ℝ) :=
  within_of_rat (timeReversalAsymmetry_cast _ _) (by decide +kernel)

theorem attack_time_positive_1024_seed_1 :
    |attackTime (positive_1024_seed_1.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) - ((2196040961155899 / 4611686018427387904 : ℚ) : ℝ)| ≤ ((1 / 36893488147419103232 : ℚ) : ℝ) :=
  within_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_signed_1024_seed_2 :
    |attackTime (signed_1024_seed_2.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) - ((3764641647695827 / 18446744073709551616 : ℚ) : ℝ)| ≤ ((1 / 73786976294838206464 : ℚ) : ℝ) :=
  within_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_constant_1024 :
    attackTime (constant_1024.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_tenths_with_ties_cycle :
    |attackTime (tenths_with_ties_cycle.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) - ((5019522196927769 / 73786976294838206464 : ℚ) : ℝ)| ≤ ((1 / 147573952589676412928 : ℚ) : ℝ) :=
  within_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_one_value :
    attackTime (one_value.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem attack_time_positive_4096_seed_3 :
    |attackTime (positive_4096_seed_3.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) - ((3764641647695827 / 18446744073709551616 : ℚ) : ℝ)| ≤ ((1 / 73786976294838206464 : ℚ) : ℝ) :=
  within_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_positive_1024_seed_1_times_65536 :
    |attackTime (positive_1024_seed_1_times_65536.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) - ((2196040961155899 / 4611686018427387904 : ℚ) : ℝ)| ≤ ((1 / 36893488147419103232 : ℚ) : ℝ) :=
  within_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_positive_1024_seed_1_over_65536 :
    |attackTime (positive_1024_seed_1_over_65536.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) - ((2196040961155899 / 4611686018427387904 : ℚ) : ℝ)| ≤ ((1 / 36893488147419103232 : ℚ) : ℝ) :=
  within_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_rise_and_fall_with_ties :
    attackTime (rise_and_fall_with_ties.map (↑) : List ℝ) ((16 : ℚ) : ℝ) ((1 / 4 : ℚ) : ℝ) ((1 : ℚ) : ℝ) = ((3 / 16 : ℚ) : ℝ) :=
  eq_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_two_zeros_then_the_least_value :
    attackTime (two_zeros_then_the_least_value.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_positive_1024_seed_1_at_start_0_0 :
    |attackTime (positive_1024_seed_1.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) - ((2196040961155899 / 4611686018427387904 : ℚ) : ℝ)| ≤ ((1 / 36893488147419103232 : ℚ) : ℝ) :=
  within_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_positive_1024_seed_1_at_start_0_5 :
    |attackTime (positive_1024_seed_1.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((1 / 2 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) - ((8365870328212949 / 18446744073709551616 : ℚ) : ℝ)| ≤ ((1 / 36893488147419103232 : ℚ) : ℝ) :=
  within_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_positive_1024_seed_1_at_start_1_0 :
    attackTime (positive_1024_seed_1.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((1 : ℚ) : ℝ) ((8106479329266893 / 9007199254740992 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_positive_1024_seed_1_at_stop_0_0 :
    attackTime (positive_1024_seed_1.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((0 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_positive_1024_seed_1_at_stop_0_5 :
    |attackTime (positive_1024_seed_1.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((1 / 2 : ℚ) : ℝ) - ((6692696262570359 / 295147905179352825856 : ℚ) : ℝ)| ≤ ((1 / 590295810358705651712 : ℚ) : ℝ) :=
  within_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem attack_time_positive_1024_seed_1_at_stop_1_0 :
    |attackTime (positive_1024_seed_1.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 18014398509481984 : ℚ) : ℝ) ((1 : ℚ) : ℝ) - ((232022184884031 / 36028797018963968 : ℚ) : ℝ)| ≤ ((1 / 2305843009213693952 : ℚ) : ℝ) :=
  within_of_rat (attackTime_cast _ _ _ _) (by decide +kernel)

theorem decay_time_positive_1024_seed_1 :
    |decayTime (positive_1024_seed_1.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 9007199254740992 : ℚ) : ℝ) - ((6692696262570359 / 73786976294838206464 : ℚ) : ℝ)| ≤ ((1 / 147573952589676412928 : ℚ) : ℝ) :=
  within_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem decay_time_signed_1024_seed_2 :
    |decayTime (signed_1024_seed_2.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 9007199254740992 : ℚ) : ℝ) - ((6692696262570359 / 147573952589676412928 : ℚ) : ℝ)| ≤ ((1 / 295147905179352825856 : ℚ) : ℝ) :=
  within_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem decay_time_constant_1024 :
    |decayTime (constant_1024.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 9007199254740992 : ℚ) : ℝ) - ((3343080213188221 / 144115188075855872 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem decay_time_tenths_with_ties_cycle :
    |decayTime (tenths_with_ties_cycle.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 9007199254740992 : ℚ) : ℝ) - ((6692696262570359 / 147573952589676412928 : ℚ) : ℝ)| ≤ ((1 / 295147905179352825856 : ℚ) : ℝ) :=
  within_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem decay_time_one_value :
    decayTime (one_value.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 9007199254740992 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (decayTime_cast _ _ _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem decay_time_positive_4096_seed_3 :
    |decayTime (positive_4096_seed_3.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 9007199254740992 : ℚ) : ℝ) - ((8365870328212949 / 73786976294838206464 : ℚ) : ℝ)| ≤ ((1 / 147573952589676412928 : ℚ) : ℝ) :=
  within_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem decay_time_positive_1024_seed_1_times_65536 :
    |decayTime (positive_1024_seed_1_times_65536.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 9007199254740992 : ℚ) : ℝ) - ((6692696262570359 / 73786976294838206464 : ℚ) : ℝ)| ≤ ((1 / 147573952589676412928 : ℚ) : ℝ) :=
  within_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem decay_time_positive_1024_seed_1_over_65536 :
    |decayTime (positive_1024_seed_1_over_65536.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 9007199254740992 : ℚ) : ℝ) - ((6692696262570359 / 73786976294838206464 : ℚ) : ℝ)| ≤ ((1 / 147573952589676412928 : ℚ) : ℝ) :=
  within_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem decay_time_rise_and_fall_with_ties :
    decayTime (rise_and_fall_with_ties.map (↑) : List ℝ) ((16 : ℚ) : ℝ) ((1 / 2 : ℚ) : ℝ) = ((1 / 8 : ℚ) : ℝ) :=
  eq_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem decay_time_two_zeros_then_the_least_value :
    decayTime (two_zeros_then_the_least_value.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3602879701896397 / 9007199254740992 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem decay_time_positive_1024_seed_1_at_threshold_0_0 :
    |decayTime (positive_1024_seed_1.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((0 : ℚ) : ℝ) - ((4829982947304195 / 288230376151711744 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem decay_time_positive_1024_seed_1_at_threshold_0_7 :
    |decayTime (positive_1024_seed_1.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((3152519739159347 / 4503599627370496 : ℚ) : ℝ) - ((6692696262570359 / 295147905179352825856 : ℚ) : ℝ)| ≤ ((1 / 590295810358705651712 : ℚ) : ℝ) :=
  within_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem decay_time_positive_1024_seed_1_at_threshold_1_0 :
    decayTime (positive_1024_seed_1.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) ((1 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (decayTime_cast _ _ _) (by decide +kernel)

theorem peak_positive_1024_seed_26_ending_at_its_peak :
    peak (positive_1024_seed_26_ending_at_its_peak.map (↑) : List ℝ) ((0 : ℚ) : ℝ) = ((5623870034678907 / 562949953421312 : ℚ) : ℝ) :=
  peak_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem peak_signed_1024_seed_27_ending_at_its_peak :
    peak (signed_1024_seed_27_ending_at_its_peak.map (↑) : List ℝ) ((0 : ℚ) : ℝ) = ((5623870034678907 / 562949953421312 : ℚ) : ℝ) :=
  peak_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem peak_constant_1024 :
    peak (constant_1024.map (↑) : List ℝ) ((0 : ℚ) : ℝ) = ((11 / 4 : ℚ) : ℝ) :=
  peak_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

def tenths_cycle_ending_at_its_peak : List ℚ :=
  (List.replicate 125 [(5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (1 / 2 : ℚ), (4278419646001971 / 4503599627370496 : ℚ)]).flatten

theorem peak_tenths_cycle_ending_at_its_peak :
    peak (tenths_cycle_ending_at_its_peak.map (↑) : List ℝ) ((0 : ℚ) : ℝ) = ((4278419646001971 / 4503599627370496 : ℚ) : ℝ) :=
  peak_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem peak_one_value :
    peak (one_value.map (↑) : List ℝ) ((0 : ℚ) : ℝ) = ((5 / 4 : ℚ) : ℝ) :=
  peak_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem peak_positive_4096_seed_28_ending_at_its_peak :
    peak (positive_4096_seed_28_ending_at_its_peak.map (↑) : List ℝ) ((0 : ℚ) : ℝ) = ((5623870034678907 / 562949953421312 : ℚ) : ℝ) :=
  peak_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem peak_positive_1024_seed_26_ending_at_its_peak_times_65536 :
    peak (positive_1024_seed_26_ending_at_its_peak_times_65536.map (↑) : List ℝ) ((0 : ℚ) : ℝ) = ((5623870034678907 / 8589934592 : ℚ) : ℝ) :=
  peak_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem peak_positive_1024_seed_26_ending_at_its_peak_over_65536 :
    peak (positive_1024_seed_26_ending_at_its_peak_over_65536.map (↑) : List ℝ) ((0 : ℚ) : ℝ) = ((5623870034678907 / 36893488147419103232 : ℚ) : ℝ) :=
  peak_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

def quarters_ending_at_a_tied_peak : List ℚ :=
  [(1 : ℚ), (1 / 4 : ℚ),
    (3 : ℚ), (1 / 2 : ℚ),
    (2 : ℚ), (3 : ℚ)]

theorem peak_quarters_ending_at_a_tied_peak :
    peak (quarters_ending_at_a_tied_peak.map (↑) : List ℝ) ((11 / 8 : ℚ) : ℝ) = ((3 : ℚ) : ℝ) :=
  peak_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem peak_tenths_cycle_ending_at_its_peak_at_threshold_0_25 :
    peak (tenths_cycle_ending_at_its_peak.map (↑) : List ℝ) ((1 / 4 : ℚ) : ℝ) = ((4278419646001971 / 4503599627370496 : ℚ) : ℝ) :=
  peak_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem peak_tenths_cycle_ending_at_its_peak_at_threshold_minus_0_25 :
    peak (tenths_cycle_ending_at_its_peak.map (↑) : List ℝ) ((-1 / 4 : ℚ) : ℝ) = ((4278419646001971 / 4503599627370496 : ℚ) : ℝ) :=
  peak_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
