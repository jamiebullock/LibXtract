/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Median
import XtractSpec.Statistics
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.signed_1024_seed_2
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.one_value
import XtractSpec.Records.Series.two_values

/-!
# Certified values of the statistics

Written by `tests/reference/generate/lean_statistics.py` with the records of
`tests/reference/values/lean_statistics.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def offset_1e7_integers : List ℚ :=
  [(10000001 : ℚ), (10000003 : ℚ),
    (10000002 : ℚ)]

def offset_1_tenths : List ℚ :=
  [(5404319552844595 / 4503599627370496 : ℚ)] ++
  (List.replicate 500 [(2476979795053773 / 2251799813685248 : ℚ), (5854679515581645 / 4503599627370496 : ℚ)]).flatten

def offset_1e6_tenths : List ℚ :=
  [(4294968154993459 / 4294967296 : ℚ)] ++
  (List.replicate 500 [(8589935450993459 / 8589934592 : ℚ), (4294968584490189 / 4294967296 : ℚ)]).flatten

def offset_1e7_tenths : List ℚ :=
  [(2684354613687091 / 268435456 : ℚ)] ++
  (List.replicate 500 [(5368709173687091 / 536870912 : ℚ), (2684354640530637 / 268435456 : ℚ)]).flatten

def quarters_with_a_zero : List ℚ :=
  [(3 : ℚ), (-3 / 2 : ℚ),
    (17 / 4 : ℚ), (0 : ℚ),
    (2 : ℚ), (19 / 2 : ℚ),
    (-6 : ℚ), (1 : ℚ)]

def powers_of_two_cycle : List ℚ :=
  (List.replicate 125 [(1 / 4 : ℚ), (1 / 2 : ℚ),
    (1 : ℚ), (2 : ℚ),
    (4 : ℚ), (8 : ℚ),
    (16 : ℚ), (32 : ℚ)]).flatten

def signs_cycle : List ℚ :=
  (List.replicate 125 [(1 : ℚ), (-1 / 2 : ℚ),
    (0 : ℚ), (1 / 4 : ℚ),
    (-2 : ℚ), (-4 : ℚ),
    (1 / 2 : ℚ), (8 : ℚ)]).flatten

theorem mean_offset_1e7_integers :
    mean (offset_1e7_integers.map (↑) : List ℝ) = ((10000002 : ℚ) : ℝ) :=
  eq_of_rat (mean_cast _) (by decide +kernel)

theorem variance_offset_1e7_integers :
    variance (offset_1e7_integers.map (↑) : List ℝ) ((10000002 : ℚ) : ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (variance_cast _ _) (by decide +kernel)

theorem standard_deviation_offset_1e7_integers :
    standardDeviation ((1 : ℚ) : ℝ) = ((1 : ℚ) : ℝ) :=
  sqrt_eq_of_rat rfl (by decide +kernel) (by decide +kernel)

theorem mean_offset_1_tenths :
    |mean (offset_1_tenths.map (↑) : List ℝ) - ((5404319552844595 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (mean_cast _) (by decide +kernel)

theorem variance_offset_1_tenths :
    |variance (offset_1_tenths.map (↑) : List ℝ) ((5404319552844595 / 4503599627370496 : ℚ) : ℝ) - ((720575940379279 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 1152921504606846976 : ℚ) : ℝ) :=
  within_of_rat (variance_cast _ _) (by decide +kernel)

theorem standard_deviation_offset_1_tenths :
    |standardDeviation ((720575940379279 / 72057594037927936 : ℚ) : ℝ) - ((900719925474099 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem mean_offset_1e6_tenths :
    |mean (offset_1e6_tenths.map (↑) : List ℝ) - ((4294968154993459 / 4294967296 : ℚ) : ℝ)| ≤ ((1 / 17179869184 : ℚ) : ℝ) :=
  within_of_rat (mean_cast _) (by decide +kernel)

theorem variance_offset_1e6_tenths :
    |variance (offset_1e6_tenths.map (↑) : List ℝ) ((4294968154993459 / 4294967296 : ℚ) : ℝ) - ((5764607527060767 / 576460752303423488 : ℚ) : ℝ)| ≤ ((1 / 1152921504606846976 : ℚ) : ℝ) :=
  within_of_rat (variance_cast _ _) (by decide +kernel)

theorem standard_deviation_offset_1e6_tenths :
    |standardDeviation ((5764607527060767 / 576460752303423488 : ℚ) : ℝ) - ((1717986919 / 17179869184 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem mean_offset_1e7_tenths :
    |mean (offset_1e7_tenths.map (↑) : List ℝ) - ((2684354613687091 / 268435456 : ℚ) : ℝ)| ≤ ((1 / 1073741824 : ℚ) : ℝ) :=
  within_of_rat (mean_cast _) (by decide +kernel)

theorem variance_offset_1e7_tenths :
    variance (offset_1e7_tenths.map (↑) : List ℝ) ((2684354613687091 / 268435456 : ℚ) : ℝ) = ((5764607587458745 / 576460752303423488 : ℚ) : ℝ) :=
  eq_of_rat (variance_cast _ _) (by decide +kernel)

theorem standard_deviation_offset_1e7_tenths :
    |standardDeviation ((5764607587458745 / 576460752303423488 : ℚ) : ℝ) - ((107374183 / 1073741824 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem sum_quarters_with_a_zero :
    sum (quarters_with_a_zero.map (↑) : List ℝ) = ((49 / 4 : ℚ) : ℝ) :=
  eq_of_rat (sum_cast _) (by decide +kernel)

theorem average_deviation_quarters_with_a_zero :
    averageDeviation (quarters_with_a_zero.map (↑) : List ℝ) ((49 / 32 : ℚ) : ℝ) = ((101 / 32 : ℚ) : ℝ) :=
  eq_of_rat (averageDeviation_cast _ _) (by decide +kernel)

theorem rms_amplitude_quarters_with_a_zero :
    |rmsAmplitude (quarters_with_a_zero.map (↑) : List ℝ) - ((2522010293763347 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  sqrt_within_of_rat (meanSquare_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem highest_value_quarters_with_a_zero :
    highestValue (quarters_with_a_zero.map (↑) : List ℝ) = ((19 / 2 : ℚ) : ℝ) :=
  highestValue_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem lowest_value_quarters_with_a_zero :
    lowestValue (quarters_with_a_zero.map (↑) : List ℝ) ((0 : ℚ) : ℝ) = ((1 : ℚ) : ℝ) :=
  lowestValue_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem nonzero_count_quarters_with_a_zero :
    nonzeroCount (quarters_with_a_zero.map (↑) : List ℝ) = ((7 : ℚ) : ℝ) :=
  eq_of_rat (nonzeroCount_cast _) (by decide +kernel)

theorem sum_offset_1_tenths :
    |sum (offset_1_tenths.map (↑) : List ℝ) - ((5282933469138125 / 4398046511104 : ℚ) : ℝ)| ≤ ((1 / 8796093022208 : ℚ) : ℝ) :=
  within_of_rat (sum_cast _) (by decide +kernel)

theorem average_deviation_offset_1_tenths :
    |averageDeviation (offset_1_tenths.map (↑) : List ℝ) ((5404319552844595 / 4503599627370496 : ℚ) : ℝ) - ((3599280421474921 / 36028797018963968 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (averageDeviation_cast _ _) (by decide +kernel)

theorem rms_amplitude_offset_1_tenths :
    |rmsAmplitude (offset_1_tenths.map (↑) : List ℝ) - ((5423033404269271 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (meanSquare_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem highest_value_offset_1_tenths :
    highestValue (offset_1_tenths.map (↑) : List ℝ) = ((5854679515581645 / 4503599627370496 : ℚ) : ℝ) :=
  highestValue_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem lowest_value_offset_1_tenths :
    lowestValue (offset_1_tenths.map (↑) : List ℝ) ((2476979795053773 / 2251799813685248 : ℚ) : ℝ) = ((5404319552844595 / 4503599627370496 : ℚ) : ℝ) :=
  lowestValue_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem nonzero_count_offset_1_tenths :
    nonzeroCount (offset_1_tenths.map (↑) : List ℝ) = ((1001 : ℚ) : ℝ) :=
  eq_of_rat (nonzeroCount_cast _) (by decide +kernel)

theorem skewness_quarters_with_a_zero :
    |skewness (quarters_with_a_zero.map (↑) : List ℝ) ((49 / 32 : ℚ) : ℝ) ((2533763415106861 / 562949953421312 : ℚ) : ℝ) - ((6977091572567347 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (skewness_cast _ _ _) (by decide +kernel)

theorem kurtosis_quarters_with_a_zero :
    |kurtosis (quarters_with_a_zero.map (↑) : List ℝ) ((49 / 32 : ℚ) : ℝ) ((2533763415106861 / 562949953421312 : ℚ) : ℝ) - ((-3361206567134781 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (kurtosis_cast _ _ _) (by decide +kernel)

theorem skewness_powers_of_two_cycle :
    |skewness (powers_of_two_cycle.map (↑) : List ℝ) ((255 / 32 : ℚ) : ℝ) ((5830551679355131 / 562949953421312 : ℚ) : ℝ) - ((6539466318242137 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (skewness_cast _ _ _) (by decide +kernel)

theorem kurtosis_powers_of_two_cycle :
    |kurtosis (powers_of_two_cycle.map (↑) : List ℝ) ((255 / 32 : ℚ) : ℝ) ((5830551679355131 / 562949953421312 : ℚ) : ℝ) - ((7048633697023977 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (kurtosis_cast _ _ _) (by decide +kernel)

theorem median_quarters_with_a_zero :
    median (quarters_with_a_zero.map (↑) : List ℝ) = ((3 / 2 : ℚ) : ℝ) :=
  eq_of_rat (median_eq_of_rat_even (a := 1) (b := 2) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem median_offset_1_tenths :
    median (offset_1_tenths.map (↑) : List ℝ) = ((5404319552844595 / 4503599627370496 : ℚ) : ℝ) :=
  eq_of_rat (median_eq_of_rat_odd (v := 5404319552844595 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem median_signs_cycle :
    median (signs_cycle.map (↑) : List ℝ) = ((1 / 8 : ℚ) : ℝ) :=
  eq_of_rat (median_eq_of_rat_even (a := 0) (b := 1 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem median_absolute_deviation_quarters_with_a_zero :
    medianAbsoluteDeviation (quarters_with_a_zero.map (↑) : List ℝ) ((3 / 2 : ℚ) : ℝ) = ((17 / 8 : ℚ) : ℝ) :=
  eq_of_rat ((medianAbsoluteDeviation_cast _ _).trans (median_eq_of_rat_even (a := 3 / 2) (b := 11 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel))) (by decide +kernel)

theorem median_absolute_deviation_offset_1_tenths :
    medianAbsoluteDeviation (offset_1_tenths.map (↑) : List ℝ) ((5404319552844595 / 4503599627370496 : ℚ) : ℝ) = ((450359962737049 / 4503599627370496 : ℚ) : ℝ) :=
  eq_of_rat ((medianAbsoluteDeviation_cast _ _).trans (median_eq_of_rat_odd (v := 450359962737049 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel))) (by decide +kernel)

theorem median_absolute_deviation_signs_cycle :
    medianAbsoluteDeviation (signs_cycle.map (↑) : List ℝ) ((1 / 8 : ℚ) : ℝ) = ((3 / 4 : ℚ) : ℝ) :=
  eq_of_rat ((medianAbsoluteDeviation_cast _ _).trans (median_eq_of_rat_even (a := 5 / 8) (b := 7 / 8) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel))) (by decide +kernel)

theorem zcr_quarters_with_a_zero :
    zcr (quarters_with_a_zero.map (↑) : List ℝ) = ((1 / 2 : ℚ) : ℝ) :=
  eq_of_rat (zcr_cast _) (by decide +kernel)

theorem zcr_signs_cycle :
    zcr (signs_cycle.map (↑) : List ℝ) = ((1 / 2 : ℚ) : ℝ) :=
  eq_of_rat (zcr_cast _) (by decide +kernel)

theorem crest_quarters_with_a_zero :
    |crest ((19 / 2 : ℚ) : ℝ) ((49 / 32 : ℚ) : ℝ) - ((1746293733062029 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  within_of_rat (crest_cast _ _) (by decide +kernel)

theorem crest_offset_1_tenths :
    |crest ((5854679515581645 / 4503599627370496 : ℚ) : ℝ) ((5404319552844595 / 4503599627370496 : ℚ) : ℝ) - ((2439449798159019 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (crest_cast _ _) (by decide +kernel)

theorem lowest_value_quarters_with_a_zero_default_threshold :
    lowestValue (quarters_with_a_zero.map (↑) : List ℝ) ((-179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 : ℚ) : ℝ) = ((-6 : ℚ) : ℝ) :=
  lowestValue_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem lowest_value_quarters_with_a_zero_highest_alone :
    lowestValue (quarters_with_a_zero.map (↑) : List ℝ) ((5348024557502463 / 562949953421312 : ℚ) : ℝ) = ((19 / 2 : ℚ) : ℝ) :=
  lowestValue_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem crest_mean_just_above_0 :
    crest ((3 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ) : ℝ) ((1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ) : ℝ) = ((3 : ℚ) : ℝ) :=
  eq_of_rat (crest_cast _ _) (by decide +kernel)

theorem mean_positive_1024_seed_1 :
    |mean (positive_1024_seed_1.map (↑) : List ℝ) - ((1424804891632599 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  within_of_rat (mean_cast _) (by decide +kernel)

theorem variance_positive_1024_seed_1 :
    |variance (positive_1024_seed_1.map (↑) : List ℝ) ((1424804891632599 / 281474976710656 : ℚ) : ℝ) - ((4697597194522863 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) :=
  within_of_rat (variance_cast _ _) (by decide +kernel)

theorem standard_deviation_positive_1024_seed_1 :
    |standardDeviation ((4697597194522863 / 562949953421312 : ℚ) : ℝ) - ((6504782390639959 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem average_deviation_positive_1024_seed_1 :
    |averageDeviation (positive_1024_seed_1.map (↑) : List ℝ) ((1424804891632599 / 281474976710656 : ℚ) : ℝ) - ((2813748374006661 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  within_of_rat (averageDeviation_cast _ _) (by decide +kernel)

theorem skewness_positive_1024_seed_1 :
    |skewness (positive_1024_seed_1.map (↑) : List ℝ) ((1424804891632599 / 281474976710656 : ℚ) : ℝ) ((6504782390639959 / 2251799813685248 : ℚ) : ℝ) - ((-6661381509790475 / 288230376151711744 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (skewness_cast _ _ _) (by decide +kernel)

theorem kurtosis_positive_1024_seed_1 :
    |kurtosis (positive_1024_seed_1.map (↑) : List ℝ) ((1424804891632599 / 281474976710656 : ℚ) : ℝ) ((6504782390639959 / 2251799813685248 : ℚ) : ℝ) - ((-5398537681593533 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (kurtosis_cast _ _ _) (by decide +kernel)

theorem sum_positive_1024_seed_1 :
    |sum (positive_1024_seed_1.map (↑) : List ℝ) - ((1424804891632599 / 274877906944 : ℚ) : ℝ)| ≤ ((1 / 2199023255552 : ℚ) : ℝ) :=
  within_of_rat (sum_cast _) (by decide +kernel)

theorem rms_amplitude_positive_1024_seed_1 :
    |rmsAmplitude (positive_1024_seed_1.map (↑) : List ℝ) - ((6561160113077707 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  sqrt_within_of_rat (meanSquare_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem highest_value_positive_1024_seed_1 :
    highestValue (positive_1024_seed_1.map (↑) : List ℝ) = ((5612611035610481 / 562949953421312 : ℚ) : ℝ) :=
  highestValue_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem lowest_value_positive_1024_seed_1 :
    lowestValue (positive_1024_seed_1.map (↑) : List ℝ) ((-179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 : ℚ) : ℝ) = ((5764607523034235 / 576460752303423488 : ℚ) : ℝ) :=
  lowestValue_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem nonzero_count_positive_1024_seed_1 :
    nonzeroCount (positive_1024_seed_1.map (↑) : List ℝ) = ((1024 : ℚ) : ℝ) :=
  eq_of_rat (nonzeroCount_cast _) (by decide +kernel)

theorem median_positive_1024_seed_1 :
    |median (positive_1024_seed_1.map (↑) : List ℝ) - ((1417226507738153 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  within_of_rat (median_eq_of_rat_even (a := 1413004383087493 / 281474976710656) (b := 5685794529555251 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem median_absolute_deviation_positive_1024_seed_1 :
    |medianAbsoluteDeviation (positive_1024_seed_1.map (↑) : List ℝ) ((1417226507738153 / 281474976710656 : ℚ) : ℝ) - ((2831638265709199 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  within_of_rat ((medianAbsoluteDeviation_cast _ _).trans (median_eq_of_rat_even (a := 2831638265709199 / 1125899906842624) (b := 5663276531418399 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel))) (by decide +kernel)

theorem zcr_positive_1024_seed_1 :
    zcr (positive_1024_seed_1.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (zcr_cast _) (by decide +kernel)

theorem crest_positive_1024_seed_1 :
    |crest ((5612611035610481 / 562949953421312 : ℚ) : ℝ) ((1424804891632599 / 281474976710656 : ℚ) : ℝ) - ((8870320812693007 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (crest_cast _ _) (by decide +kernel)

theorem mean_signed_1024_seed_2 :
    |mean (signed_1024_seed_2.map (↑) : List ℝ) - ((6324742726688441 / 36028797018963968 : ℚ) : ℝ)| ≤ ((1 / 72057594037927936 : ℚ) : ℝ) :=
  within_of_rat (mean_cast _) (by decide +kernel)

theorem variance_signed_1024_seed_2 :
    |variance (signed_1024_seed_2.map (↑) : List ℝ) ((6324742726688441 / 36028797018963968 : ℚ) : ℝ) - ((1105406667644215 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 562949953421312 : ℚ) : ℝ) :=
  within_of_rat (variance_cast _ _) (by decide +kernel)

theorem standard_deviation_signed_1024_seed_2 :
    |standardDeviation ((1105406667644215 / 35184372088832 : ℚ) : ℝ) - ((6310821852339265 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem average_deviation_signed_1024_seed_2 :
    |averageDeviation (signed_1024_seed_2.map (↑) : List ℝ) ((6324742726688441 / 36028797018963968 : ℚ) : ℝ) - ((2701314355059753 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  within_of_rat (averageDeviation_cast _ _) (by decide +kernel)

theorem skewness_signed_1024_seed_2 :
    |skewness (signed_1024_seed_2.map (↑) : List ℝ) ((6324742726688441 / 36028797018963968 : ℚ) : ℝ) ((6310821852339265 / 1125899906842624 : ℚ) : ℝ) - ((8323174694513235 / 1152921504606846976 : ℚ) : ℝ)| ≤ ((1 / 2305843009213693952 : ℚ) : ℝ) :=
  within_of_rat (skewness_cast _ _ _) (by decide +kernel)

theorem kurtosis_signed_1024_seed_2 :
    |kurtosis (signed_1024_seed_2.map (↑) : List ℝ) ((6324742726688441 / 36028797018963968 : ℚ) : ℝ) ((6310821852339265 / 1125899906842624 : ℚ) : ℝ) - ((-2541096386018467 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (kurtosis_cast _ _ _) (by decide +kernel)

theorem sum_signed_1024_seed_2 :
    |sum (signed_1024_seed_2.map (↑) : List ℝ) - ((6324742726688441 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 70368744177664 : ℚ) : ℝ) :=
  within_of_rat (sum_cast _) (by decide +kernel)

theorem rms_amplitude_signed_1024_seed_2 :
    |rmsAmplitude (signed_1024_seed_2.map (↑) : List ℝ) - ((3155417730961217 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  sqrt_within_of_rat (meanSquare_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem highest_value_signed_1024_seed_2 :
    highestValue (signed_1024_seed_2.map (↑) : List ℝ) = ((5595722537007841 / 562949953421312 : ℚ) : ℝ) :=
  highestValue_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem lowest_value_signed_1024_seed_2 :
    lowestValue (signed_1024_seed_2.map (↑) : List ℝ) ((-179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 : ℚ) : ℝ) = ((-5623870034678907 / 562949953421312 : ℚ) : ℝ) :=
  lowestValue_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem nonzero_count_signed_1024_seed_2 :
    nonzeroCount (signed_1024_seed_2.map (↑) : List ℝ) = ((1024 : ℚ) : ℝ) :=
  eq_of_rat (nonzeroCount_cast _) (by decide +kernel)

theorem median_signed_1024_seed_2 :
    median (signed_1024_seed_2.map (↑) : List ℝ) = ((1080863910568919 / 9007199254740992 : ℚ) : ℝ) :=
  eq_of_rat (median_eq_of_rat_even (a := 1080863910568919 / 9007199254740992) (b := 1080863910568919 / 9007199254740992) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem median_absolute_deviation_signed_1024_seed_2 :
    |medianAbsoluteDeviation (signed_1024_seed_2.map (↑) : List ℝ) ((1080863910568919 / 9007199254740992 : ℚ) : ℝ) - ((676243631547351 / 140737488355328 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  within_of_rat ((medianAbsoluteDeviation_cast _ _).trans (median_eq_of_rat_even (a := 43234556422756761 / 9007199254740992) (b := 43324628415304169 / 9007199254740992) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel))) (by decide +kernel)

theorem zcr_signed_1024_seed_2 :
    zcr (signed_1024_seed_2.map (↑) : List ℝ) = ((249 / 512 : ℚ) : ℝ) :=
  eq_of_rat (zcr_cast _) (by decide +kernel)

theorem crest_signed_1024_seed_2 :
    |crest ((5595722537007841 / 562949953421312 : ℚ) : ℝ) ((6324742726688441 / 36028797018963968 : ℚ) : ℝ) - ((3984493128265485 / 70368744177664 : ℚ) : ℝ)| ≤ ((1 / 281474976710656 : ℚ) : ℝ) :=
  within_of_rat (crest_cast _ _) (by decide +kernel)

theorem mean_constant_1024 :
    mean (constant_1024.map (↑) : List ℝ) = ((11 / 4 : ℚ) : ℝ) :=
  eq_of_rat (mean_cast _) (by decide +kernel)

theorem variance_constant_1024 :
    variance (constant_1024.map (↑) : List ℝ) ((11 / 4 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (variance_cast _ _) (by decide +kernel)

theorem standard_deviation_constant_1024 :
    standardDeviation ((0 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  sqrt_eq_of_rat rfl (by decide +kernel) (by decide +kernel)

theorem average_deviation_constant_1024 :
    averageDeviation (constant_1024.map (↑) : List ℝ) ((11 / 4 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (averageDeviation_cast _ _) (by decide +kernel)

theorem skewness_constant_1024 :
    skewness (constant_1024.map (↑) : List ℝ) ((11 / 4 : ℚ) : ℝ) ((1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (skewness_cast _ _ _) (by decide +kernel)

theorem kurtosis_constant_1024 :
    kurtosis (constant_1024.map (↑) : List ℝ) ((11 / 4 : ℚ) : ℝ) ((1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ) : ℝ) = ((-3 : ℚ) : ℝ) :=
  eq_of_rat (kurtosis_cast _ _ _) (by decide +kernel)

theorem sum_constant_1024 :
    sum (constant_1024.map (↑) : List ℝ) = ((2816 : ℚ) : ℝ) :=
  eq_of_rat (sum_cast _) (by decide +kernel)

theorem rms_amplitude_constant_1024 :
    rmsAmplitude (constant_1024.map (↑) : List ℝ) = ((11 / 4 : ℚ) : ℝ) :=
  sqrt_eq_of_rat (meanSquare_cast _) (by decide +kernel) (by decide +kernel)

theorem highest_value_constant_1024 :
    highestValue (constant_1024.map (↑) : List ℝ) = ((11 / 4 : ℚ) : ℝ) :=
  highestValue_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem lowest_value_constant_1024 :
    lowestValue (constant_1024.map (↑) : List ℝ) ((-179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 : ℚ) : ℝ) = ((11 / 4 : ℚ) : ℝ) :=
  lowestValue_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem nonzero_count_constant_1024 :
    nonzeroCount (constant_1024.map (↑) : List ℝ) = ((1024 : ℚ) : ℝ) :=
  eq_of_rat (nonzeroCount_cast _) (by decide +kernel)

theorem median_constant_1024 :
    median (constant_1024.map (↑) : List ℝ) = ((11 / 4 : ℚ) : ℝ) :=
  eq_of_rat (median_eq_of_rat_even (a := 11 / 4) (b := 11 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem median_absolute_deviation_constant_1024 :
    medianAbsoluteDeviation (constant_1024.map (↑) : List ℝ) ((11 / 4 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat ((medianAbsoluteDeviation_cast _ _).trans (median_eq_of_rat_even (a := 0) (b := 0) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel))) (by decide +kernel)

theorem zcr_constant_1024 :
    zcr (constant_1024.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (zcr_cast _) (by decide +kernel)

theorem crest_constant_1024 :
    crest ((11 / 4 : ℚ) : ℝ) ((11 / 4 : ℚ) : ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (crest_cast _ _) (by decide +kernel)

theorem mean_positive_1024_seed_1_times_65536 :
    |mean (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((1424804891632599 / 4294967296 : ℚ) : ℝ)| ≤ ((1 / 34359738368 : ℚ) : ℝ) :=
  within_of_rat (mean_cast _) (by decide +kernel)

theorem variance_positive_1024_seed_1_times_65536 :
    |variance (positive_1024_seed_1_times_65536.map (↑) : List ℝ) ((1424804891632599 / 4294967296 : ℚ) : ℝ) - ((4697597194522863 / 131072 : ℚ) : ℝ)| ≤ ((1 / 262144 : ℚ) : ℝ) :=
  within_of_rat (variance_cast _ _) (by decide +kernel)

theorem standard_deviation_positive_1024_seed_1_times_65536 :
    |standardDeviation ((4697597194522863 / 131072 : ℚ) : ℝ) - ((6504782390639959 / 34359738368 : ℚ) : ℝ)| ≤ ((1 / 68719476736 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem average_deviation_positive_1024_seed_1_times_65536 :
    |averageDeviation (positive_1024_seed_1_times_65536.map (↑) : List ℝ) ((1424804891632599 / 4294967296 : ℚ) : ℝ) - ((2813748374006661 / 17179869184 : ℚ) : ℝ)| ≤ ((1 / 68719476736 : ℚ) : ℝ) :=
  within_of_rat (averageDeviation_cast _ _) (by decide +kernel)

theorem skewness_positive_1024_seed_1_times_65536 :
    |skewness (positive_1024_seed_1_times_65536.map (↑) : List ℝ) ((1424804891632599 / 4294967296 : ℚ) : ℝ) ((6504782390639959 / 34359738368 : ℚ) : ℝ) - ((-6661381509790475 / 288230376151711744 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (skewness_cast _ _ _) (by decide +kernel)

theorem kurtosis_positive_1024_seed_1_times_65536 :
    |kurtosis (positive_1024_seed_1_times_65536.map (↑) : List ℝ) ((1424804891632599 / 4294967296 : ℚ) : ℝ) ((6504782390639959 / 34359738368 : ℚ) : ℝ) - ((-5398537681593533 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (kurtosis_cast _ _ _) (by decide +kernel)

theorem sum_positive_1024_seed_1_times_65536 :
    |sum (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((1424804891632599 / 4194304 : ℚ) : ℝ)| ≤ ((1 / 33554432 : ℚ) : ℝ) :=
  within_of_rat (sum_cast _) (by decide +kernel)

theorem rms_amplitude_positive_1024_seed_1_times_65536 :
    |rmsAmplitude (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((6561160113077707 / 17179869184 : ℚ) : ℝ)| ≤ ((1 / 34359738368 : ℚ) : ℝ) :=
  sqrt_within_of_rat (meanSquare_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem highest_value_positive_1024_seed_1_times_65536 :
    highestValue (positive_1024_seed_1_times_65536.map (↑) : List ℝ) = ((5612611035610481 / 8589934592 : ℚ) : ℝ) :=
  highestValue_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem lowest_value_positive_1024_seed_1_times_65536 :
    lowestValue (positive_1024_seed_1_times_65536.map (↑) : List ℝ) ((-179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 : ℚ) : ℝ) = ((5764607523034235 / 8796093022208 : ℚ) : ℝ) :=
  lowestValue_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem nonzero_count_positive_1024_seed_1_times_65536 :
    nonzeroCount (positive_1024_seed_1_times_65536.map (↑) : List ℝ) = ((1024 : ℚ) : ℝ) :=
  eq_of_rat (nonzeroCount_cast _) (by decide +kernel)

theorem median_positive_1024_seed_1_times_65536 :
    |median (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((1417226507738153 / 4294967296 : ℚ) : ℝ)| ≤ ((1 / 34359738368 : ℚ) : ℝ) :=
  within_of_rat (median_eq_of_rat_even (a := 1413004383087493 / 4294967296) (b := 5685794529555251 / 17179869184) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem median_absolute_deviation_positive_1024_seed_1_times_65536 :
    |medianAbsoluteDeviation (positive_1024_seed_1_times_65536.map (↑) : List ℝ) ((1417226507738153 / 4294967296 : ℚ) : ℝ) - ((2831638265709199 / 17179869184 : ℚ) : ℝ)| ≤ ((1 / 68719476736 : ℚ) : ℝ) :=
  within_of_rat ((medianAbsoluteDeviation_cast _ _).trans (median_eq_of_rat_even (a := 2831638265709199 / 17179869184) (b := 5663276531418399 / 34359738368) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel))) (by decide +kernel)

theorem zcr_positive_1024_seed_1_times_65536 :
    zcr (positive_1024_seed_1_times_65536.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (zcr_cast _) (by decide +kernel)

theorem crest_positive_1024_seed_1_times_65536 :
    |crest ((5612611035610481 / 8589934592 : ℚ) : ℝ) ((1424804891632599 / 4294967296 : ℚ) : ℝ) - ((8870320812693007 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (crest_cast _ _) (by decide +kernel)

theorem mean_positive_1024_seed_1_over_65536 :
    |mean (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((1424804891632599 / 18446744073709551616 : ℚ) : ℝ)| ≤ ((1 / 147573952589676412928 : ℚ) : ℝ) :=
  within_of_rat (mean_cast _) (by decide +kernel)

theorem variance_positive_1024_seed_1_over_65536 :
    |variance (positive_1024_seed_1_over_65536.map (↑) : List ℝ) ((1424804891632599 / 18446744073709551616 : ℚ) : ℝ) - ((4697597194522863 / 2417851639229258349412352 : ℚ) : ℝ)| ≤ ((1 / 4835703278458516698824704 : ℚ) : ℝ) :=
  within_of_rat (variance_cast _ _) (by decide +kernel)

theorem standard_deviation_positive_1024_seed_1_over_65536 :
    |standardDeviation ((4697597194522863 / 2417851639229258349412352 : ℚ) : ℝ) - ((6504782390639959 / 147573952589676412928 : ℚ) : ℝ)| ≤ ((1 / 295147905179352825856 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem average_deviation_positive_1024_seed_1_over_65536 :
    |averageDeviation (positive_1024_seed_1_over_65536.map (↑) : List ℝ) ((1424804891632599 / 18446744073709551616 : ℚ) : ℝ) - ((2813748374006661 / 73786976294838206464 : ℚ) : ℝ)| ≤ ((1 / 295147905179352825856 : ℚ) : ℝ) :=
  within_of_rat (averageDeviation_cast _ _) (by decide +kernel)

theorem skewness_positive_1024_seed_1_over_65536 :
    |skewness (positive_1024_seed_1_over_65536.map (↑) : List ℝ) ((1424804891632599 / 18446744073709551616 : ℚ) : ℝ) ((6504782390639959 / 147573952589676412928 : ℚ) : ℝ) - ((-6661381509790475 / 288230376151711744 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (skewness_cast _ _ _) (by decide +kernel)

theorem kurtosis_positive_1024_seed_1_over_65536 :
    |kurtosis (positive_1024_seed_1_over_65536.map (↑) : List ℝ) ((1424804891632599 / 18446744073709551616 : ℚ) : ℝ) ((6504782390639959 / 147573952589676412928 : ℚ) : ℝ) - ((-5398537681593533 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (kurtosis_cast _ _ _) (by decide +kernel)

theorem sum_positive_1024_seed_1_over_65536 :
    |sum (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((1424804891632599 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (sum_cast _) (by decide +kernel)

theorem rms_amplitude_positive_1024_seed_1_over_65536 :
    |rmsAmplitude (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((6561160113077707 / 73786976294838206464 : ℚ) : ℝ)| ≤ ((1 / 147573952589676412928 : ℚ) : ℝ) :=
  sqrt_within_of_rat (meanSquare_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem highest_value_positive_1024_seed_1_over_65536 :
    highestValue (positive_1024_seed_1_over_65536.map (↑) : List ℝ) = ((5612611035610481 / 36893488147419103232 : ℚ) : ℝ) :=
  highestValue_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem lowest_value_positive_1024_seed_1_over_65536 :
    lowestValue (positive_1024_seed_1_over_65536.map (↑) : List ℝ) ((-179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 : ℚ) : ℝ) = ((5764607523034235 / 37778931862957161709568 : ℚ) : ℝ) :=
  lowestValue_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem nonzero_count_positive_1024_seed_1_over_65536 :
    nonzeroCount (positive_1024_seed_1_over_65536.map (↑) : List ℝ) = ((1024 : ℚ) : ℝ) :=
  eq_of_rat (nonzeroCount_cast _) (by decide +kernel)

theorem median_positive_1024_seed_1_over_65536 :
    |median (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((1417226507738153 / 18446744073709551616 : ℚ) : ℝ)| ≤ ((1 / 147573952589676412928 : ℚ) : ℝ) :=
  within_of_rat (median_eq_of_rat_even (a := 1413004383087493 / 18446744073709551616) (b := 5685794529555251 / 73786976294838206464) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem median_absolute_deviation_positive_1024_seed_1_over_65536 :
    |medianAbsoluteDeviation (positive_1024_seed_1_over_65536.map (↑) : List ℝ) ((1417226507738153 / 18446744073709551616 : ℚ) : ℝ) - ((2831638265709199 / 73786976294838206464 : ℚ) : ℝ)| ≤ ((1 / 295147905179352825856 : ℚ) : ℝ) :=
  within_of_rat ((medianAbsoluteDeviation_cast _ _).trans (median_eq_of_rat_even (a := 2831638265709199 / 73786976294838206464) (b := 5663276531418399 / 147573952589676412928) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel))) (by decide +kernel)

theorem zcr_positive_1024_seed_1_over_65536 :
    zcr (positive_1024_seed_1_over_65536.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (zcr_cast _) (by decide +kernel)

theorem crest_positive_1024_seed_1_over_65536 :
    |crest ((5612611035610481 / 36893488147419103232 : ℚ) : ℝ) ((1424804891632599 / 18446744073709551616 : ℚ) : ℝ) - ((8870320812693007 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (crest_cast _ _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem mean_positive_4096_seed_3 :
    |mean (positive_4096_seed_3.map (↑) : List ℝ) - ((2831427984110387 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  within_of_rat (mean_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem variance_positive_4096_seed_3 :
    |variance (positive_4096_seed_3.map (↑) : List ℝ) ((2831427984110387 / 562949953421312 : ℚ) : ℝ) - ((4667911992735945 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) :=
  within_of_rat (variance_cast _ _) (by decide +kernel)

theorem standard_deviation_positive_4096_seed_3 :
    |standardDeviation ((4667911992735945 / 562949953421312 : ℚ) : ℝ) - ((6484197207223709 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem average_deviation_positive_4096_seed_3 :
    |averageDeviation (positive_4096_seed_3.map (↑) : List ℝ) ((2831427984110387 / 562949953421312 : ℚ) : ℝ) - ((703236622212137 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  within_of_rat (averageDeviation_cast _ _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem skewness_positive_4096_seed_3 :
    |skewness (positive_4096_seed_3.map (↑) : List ℝ) ((2831427984110387 / 562949953421312 : ℚ) : ℝ) ((6484197207223709 / 2251799813685248 : ℚ) : ℝ) - ((-976803125050883 / 36028797018963968 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (skewness_cast _ _ _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem kurtosis_positive_4096_seed_3 :
    |kurtosis (positive_4096_seed_3.map (↑) : List ℝ) ((2831427984110387 / 562949953421312 : ℚ) : ℝ) ((6484197207223709 / 2251799813685248 : ℚ) : ℝ) - ((-2708940823909551 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (kurtosis_cast _ _ _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem sum_positive_4096_seed_3 :
    |sum (positive_4096_seed_3.map (↑) : List ℝ) - ((2831427984110387 / 137438953472 : ℚ) : ℝ)| ≤ ((1 / 549755813888 : ℚ) : ℝ) :=
  within_of_rat (sum_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem rms_amplitude_positive_4096_seed_3 :
    |rmsAmplitude (positive_4096_seed_3.map (↑) : List ℝ) - ((3262536392923413 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  sqrt_within_of_rat (meanSquare_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem highest_value_positive_4096_seed_3 :
    highestValue (positive_4096_seed_3.map (↑) : List ℝ) = ((5623870034678907 / 562949953421312 : ℚ) : ℝ) :=
  highestValue_eq_of_rat (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem lowest_value_positive_4096_seed_3 :
    lowestValue (positive_4096_seed_3.map (↑) : List ℝ) ((-179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 : ℚ) : ℝ) = ((5764607523034235 / 576460752303423488 : ℚ) : ℝ) :=
  lowestValue_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem nonzero_count_positive_4096_seed_3 :
    nonzeroCount (positive_4096_seed_3.map (↑) : List ℝ) = ((4096 : ℚ) : ℝ) :=
  eq_of_rat (nonzeroCount_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem median_positive_4096_seed_3 :
    median (positive_4096_seed_3.map (↑) : List ℝ) = ((2840082515010519 / 562949953421312 : ℚ) : ℝ) :=
  eq_of_rat (median_eq_of_rat_even (a := 5674535530486825 / 1125899906842624) (b := 5685794529555251 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem median_absolute_deviation_positive_4096_seed_3 :
    medianAbsoluteDeviation (positive_4096_seed_3.map (↑) : List ℝ) ((2840082515010519 / 562949953421312 : ℚ) : ℝ) = ((693835817591767 / 281474976710656 : ℚ) : ℝ) :=
  eq_of_rat ((medianAbsoluteDeviation_cast _ _).trans (median_eq_of_rat_even (a := 693835817591767 / 281474976710656) (b := 693835817591767 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel))) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem zcr_positive_4096_seed_3 :
    zcr (positive_4096_seed_3.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (zcr_cast _) (by decide +kernel)

theorem crest_positive_4096_seed_3 :
    |crest ((5623870034678907 / 562949953421312 : ℚ) : ℝ) ((2831427984110387 / 562949953421312 : ℚ) : ℝ) - ((8945189188881235 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (crest_cast _ _) (by decide +kernel)

theorem mean_one_value :
    mean (one_value.map (↑) : List ℝ) = ((5 / 4 : ℚ) : ℝ) :=
  eq_of_rat (mean_cast _) (by decide +kernel)

theorem average_deviation_one_value :
    averageDeviation (one_value.map (↑) : List ℝ) ((5 / 4 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (averageDeviation_cast _ _) (by decide +kernel)

theorem skewness_one_value :
    skewness (one_value.map (↑) : List ℝ) ((1 / 2 : ℚ) : ℝ) ((1 / 4 : ℚ) : ℝ) = ((27 : ℚ) : ℝ) :=
  eq_of_rat (skewness_cast _ _ _) (by decide +kernel)

theorem kurtosis_one_value :
    kurtosis (one_value.map (↑) : List ℝ) ((1 / 2 : ℚ) : ℝ) ((1 / 4 : ℚ) : ℝ) = ((78 : ℚ) : ℝ) :=
  eq_of_rat (kurtosis_cast _ _ _) (by decide +kernel)

theorem sum_one_value :
    sum (one_value.map (↑) : List ℝ) = ((5 / 4 : ℚ) : ℝ) :=
  eq_of_rat (sum_cast _) (by decide +kernel)

theorem rms_amplitude_one_value :
    rmsAmplitude (one_value.map (↑) : List ℝ) = ((5 / 4 : ℚ) : ℝ) :=
  sqrt_eq_of_rat (meanSquare_cast _) (by decide +kernel) (by decide +kernel)

theorem highest_value_one_value :
    highestValue (one_value.map (↑) : List ℝ) = ((5 / 4 : ℚ) : ℝ) :=
  highestValue_eq_of_rat (by decide +kernel) (by decide +kernel)

theorem lowest_value_one_value :
    lowestValue (one_value.map (↑) : List ℝ) ((-179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 : ℚ) : ℝ) = ((5 / 4 : ℚ) : ℝ) :=
  lowestValue_eq_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem nonzero_count_one_value :
    nonzeroCount (one_value.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (nonzeroCount_cast _) (by decide +kernel)

theorem median_one_value :
    median (one_value.map (↑) : List ℝ) = ((5 / 4 : ℚ) : ℝ) :=
  eq_of_rat (median_eq_of_rat_odd (v := 5 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem median_absolute_deviation_one_value :
    medianAbsoluteDeviation (one_value.map (↑) : List ℝ) ((5 / 4 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat ((medianAbsoluteDeviation_cast _ _).trans (median_eq_of_rat_odd (v := 0) (by decide +kernel) (by decide +kernel) (by decide +kernel))) (by decide +kernel)

theorem zcr_one_value :
    zcr (one_value.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (zcr_cast _) (by decide +kernel)

theorem crest_one_value :
    crest ((5 / 4 : ℚ) : ℝ) ((5 / 4 : ℚ) : ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (crest_cast _ _) (by decide +kernel)

theorem mean_two_values :
    mean (two_values.map (↑) : List ℝ) = ((3 / 8 : ℚ) : ℝ) :=
  eq_of_rat (mean_cast _) (by decide +kernel)

theorem variance_two_values :
    variance (two_values.map (↑) : List ℝ) ((3 / 8 : ℚ) : ℝ) = ((49 / 32 : ℚ) : ℝ) :=
  eq_of_rat (variance_cast _ _) (by decide +kernel)

theorem standard_deviation_two_values :
    |standardDeviation ((49 / 32 : ℚ) : ℝ) - ((5572920213460051 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
