/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.McLeod
import XtractSpec.Records.Series.tone_1024
import XtractSpec.Records.Series.tone_1024_times_65536
import XtractSpec.Records.Series.tone_1024_over_65536
import XtractSpec.Records.Series.tone_4096

/-!
# Certified values of the period of a series by its normalised square difference

Written by `tests/reference/generate/lean_mcleod.py` with the records of
`tests/reference/values/lean_mcleod.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def forty_eight_hundredths_of_periods_7_3_and_14_6 : List ℚ :=
  [(8286623314361713 / 36028797018963968 : ℚ), (4368491638549381 / 4503599627370496 : ℚ),
    (5674535530486825 / 4503599627370496 : ℚ), (4368491638549381 / 4503599627370496 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (-5584463537939415 / 18014398509481984 : ℚ),
    (-2386907802506363 / 4503599627370496 : ℚ), (-6124895493223875 / 18014398509481984 : ℚ),
    (5764607523034235 / 576460752303423488 : ℚ), (5404319552844595 / 36028797018963968 : ℚ),
    (-3242591731706757 / 36028797018963968 : ℚ), (-5224175567749775 / 9007199254740992 : ℚ),
    (-4278419646001971 / 4503599627370496 : ℚ), (-7746191359077253 / 9007199254740992 : ℚ),
    (-1170935903116329 / 4503599627370496 : ℚ), (1261007895663739 / 2251799813685248 : ℚ),
    (5224175567749775 / 4503599627370496 : ℚ), (1362338887279575 / 1125899906842624 : ℚ),
    (3242591731706757 / 4503599627370496 : ℚ), (1080863910568919 / 36028797018963968 : ℚ),
    (-8286623314361713 / 18014398509481984 : ℚ), (-1 / 2 : ℚ),
    (-3602879701896397 / 18014398509481984 : ℚ), (7926335344172073 / 72057594037927936 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (-607985949695017 / 2251799813685248 : ℚ),
    (-3422735716801577 / 4503599627370496 : ℚ), (-2206763817411543 / 2251799813685248 : ℚ),
    (-6034823500676465 / 9007199254740992 : ℚ), (1261007895663739 / 18014398509481984 : ℚ),
    (7656119366529843 / 9007199254740992 : ℚ), (5 / 4 : ℚ),
    (4818851601286431 / 4503599627370496 : ℚ), (8106479329266893 / 18014398509481984 : ℚ),
    (-7566047373982433 / 36028797018963968 : ℚ), (-2386907802506363 / 4503599627370496 : ℚ),
    (-3602879701896397 / 9007199254740992 : ℚ), (-3602879701896397 / 72057594037927936 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (-5764607523034235 / 576460752303423488 : ℚ),
    (-1080863910568919 / 2251799813685248 : ℚ), (-8106479329266893 / 9007199254740992 : ℚ),
    (-8286623314361713 / 9007199254740992 : ℚ), (-7385903388887613 / 18014398509481984 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (607985949695017 / 562949953421312 : ℚ),
    (5 / 4 : ℚ), (7656119366529843 / 9007199254740992 : ℚ)]

def forty_eight_hundredths_of_periods_9_3_and_18_6 : List ℚ :=
  [(3422735716801577 / 18014398509481984 : ℚ), (7926335344172073 / 9007199254740992 : ℚ),
    (2859785763380265 / 2251799813685248 : ℚ), (2679641778285445 / 2251799813685248 : ℚ),
    (1553741871442821 / 2251799813685248 : ℚ), (-1080863910568919 / 36028797018963968 : ℚ),
    (-6034823500676465 / 9007199254740992 : ℚ), (-2206763817411543 / 2251799813685248 : ℚ),
    (-7656119366529843 / 9007199254740992 : ℚ), (-3332663724254167 / 9007199254740992 : ℚ),
    (7566047373982433 / 36028797018963968 : ℚ), (5674535530486825 / 9007199254740992 : ℚ),
    (6034823500676465 / 9007199254740992 : ℚ), (5764607523034235 / 18014398509481984 : ℚ),
    (-1170935903116329 / 4503599627370496 : ℚ), (-3602879701896397 / 4503599627370496 : ℚ),
    (-1170935903116329 / 1125899906842624 : ℚ), (-7475975381435023 / 9007199254740992 : ℚ),
    (-1 / 4 : ℚ), (2206763817411543 / 4503599627370496 : ℚ),
    (4908923593833841 / 4503599627370496 : ℚ), (5854679515581645 / 4503599627370496 : ℚ),
    (1170935903116329 / 1125899906842624 : ℚ), (7385903388887613 / 18014398509481984 : ℚ),
    (-5584463537939415 / 18014398509481984 : ℚ), (-7566047373982433 / 9007199254740992 : ℚ),
    (-2206763817411543 / 2251799813685248 : ℚ), (-1553741871442821 / 2251799813685248 : ℚ),
    (-1170935903116329 / 9007199254740992 : ℚ), (7385903388887613 / 18014398509481984 : ℚ),
    (1553741871442821 / 2251799813685248 : ℚ), (5134103575202365 / 9007199254740992 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (-1 / 2 : ℚ),
    (-2116691824864133 / 2251799813685248 : ℚ), (-4548635623644201 / 4503599627370496 : ℚ),
    (-5764607523034235 / 9007199254740992 : ℚ), (5764607523034235 / 144115188075855872 : ℚ),
    (3422735716801577 / 4503599627370496 : ℚ), (2769713770832855 / 2251799813685248 : ℚ),
    (5 / 4 : ℚ), (7385903388887613 / 9007199254740992 : ℚ),
    (1080863910568919 / 9007199254740992 : ℚ), (-1261007895663739 / 2251799813685248 : ℚ),
    (-4278419646001971 / 4503599627370496 : ℚ), (-8196551321814303 / 9007199254740992 : ℚ),
    (-1080863910568919 / 2251799813685248 : ℚ), (3602879701896397 / 36028797018963968 : ℚ)]

def ones_and_zeros_of_period_4 : List ℚ :=
  (List.replicate 8 [(1 : ℚ), (0 : ℚ),
    (-1 : ℚ), (0 : ℚ)]).flatten

def forty_one_tenths_of_period_10_7 : List ℚ :=
  [(3602879701896397 / 36028797018963968 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (-1 / 2 : ℚ), (-3152519739159347 / 4503599627370496 : ℚ),
    (-3152519739159347 / 4503599627370496 : ℚ), (-8106479329266893 / 9007199254740992 : ℚ),
    (-1 / 2 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (-3602879701896397 / 36028797018963968 : ℚ), (-5404319552844595 / 9007199254740992 : ℚ),
    (-3152519739159347 / 4503599627370496 : ℚ), (-3602879701896397 / 4503599627370496 : ℚ),
    (-3602879701896397 / 4503599627370496 : ℚ), (-5404319552844595 / 18014398509481984 : ℚ),
    (1 / 2 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (8106479329266893 / 9007199254740992 : ℚ),
    (1 / 2 : ℚ), (-5404319552844595 / 18014398509481984 : ℚ),
    (-3152519739159347 / 4503599627370496 : ℚ), (-3152519739159347 / 4503599627370496 : ℚ),
    (-3602879701896397 / 4503599627370496 : ℚ), (-3152519739159347 / 4503599627370496 : ℚ),
    (0 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (-1 / 2 : ℚ), (-3152519739159347 / 4503599627370496 : ℚ),
    (-3152519739159347 / 4503599627370496 : ℚ)]

def one_key_maximum_just_above_a_hundredth : List ℚ :=
  [(1000 : ℚ), (-1 : ℚ),
    (5 : ℚ), (-1 : ℚ)] ++
  (List.replicate 4 [(0 : ℚ)]).flatten

theorem periodicity_forty_eight_hundredths_of_periods_7_3_and_14_6 :
    |periodicity (forty_eight_hundredths_of_periods_7_3_and_14_6.map (↑) : List ℝ) - ((8935645184850751 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (periodicity_cast _) (by decide +kernel)

theorem signal_confidence_forty_eight_hundredths_of_periods_7_3_and_14_6 :
    |signalConfidence (forty_eight_hundredths_of_periods_7_3_and_14_6.map (↑) : List ℝ) - ((8935645184850751 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (signalConfidence_cast _) (by decide +kernel)

theorem mcleod_f0_forty_eight_hundredths_of_periods_7_3_and_14_6 :
    |mcleodF0 (forty_eight_hundredths_of_periods_7_3_and_14_6.map (↑) : List ℝ) ((48000 : ℚ) : ℝ) - ((902276669360667 / 274877906944 : ℚ) : ℝ)| ≤ ((1 / 4398046511104 : ℚ) : ℝ) :=
  within_of_rat (mcleodF0_cast _ _) (by decide +kernel)

theorem periodicity_forty_eight_hundredths_of_periods_9_3_and_18_6 :
    |periodicity (forty_eight_hundredths_of_periods_9_3_and_18_6.map (↑) : List ℝ) - ((559256007434873 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (periodicity_cast _) (by decide +kernel)

theorem signal_confidence_forty_eight_hundredths_of_periods_9_3_and_18_6 :
    |signalConfidence (forty_eight_hundredths_of_periods_9_3_and_18_6.map (↑) : List ℝ) - ((7442063993030391 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (signalConfidence_cast _) (by decide +kernel)

theorem mcleod_f0_forty_eight_hundredths_of_periods_9_3_and_18_6 :
    |mcleodF0 (forty_eight_hundredths_of_periods_9_3_and_18_6.map (↑) : List ℝ) ((22050 : ℚ) : ℝ) - ((2596692117168917 / 1099511627776 : ℚ) : ℝ)| ≤ ((1 / 4398046511104 : ℚ) : ℝ) :=
  within_of_rat (mcleodF0_cast _ _) (by decide +kernel)

theorem periodicity_ones_and_zeros_of_period_4 :
    periodicity (ones_and_zeros_of_period_4.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (periodicity_cast _) (by decide +kernel)

theorem signal_confidence_ones_and_zeros_of_period_4 :
    signalConfidence (ones_and_zeros_of_period_4.map (↑) : List ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (signalConfidence_cast _) (by decide +kernel)

theorem mcleod_f0_ones_and_zeros_of_period_4 :
    mcleodF0 (ones_and_zeros_of_period_4.map (↑) : List ℝ) ((8000 : ℚ) : ℝ) = ((2000 : ℚ) : ℝ) :=
  eq_of_rat (mcleodF0_cast _ _) (by decide +kernel)

theorem periodicity_forty_one_tenths_of_period_10_7 :
    |periodicity (forty_one_tenths_of_period_10_7.map (↑) : List ℝ) - ((8937212205977209 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (periodicity_cast _) (by decide +kernel)

theorem signal_confidence_forty_one_tenths_of_period_10_7 :
    |signalConfidence (forty_one_tenths_of_period_10_7.map (↑) : List ℝ) - ((8937212205977209 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (signalConfidence_cast _) (by decide +kernel)

theorem mcleod_f0_forty_one_tenths_of_period_10_7 :
    |mcleodF0 (forty_one_tenths_of_period_10_7.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) - ((4518022980637209 / 1099511627776 : ℚ) : ℝ)| ≤ ((1 / 2199023255552 : ℚ) : ℝ) :=
  within_of_rat (mcleodF0_cast _ _) (by decide +kernel)

theorem periodicity_one_key_maximum_just_above_a_hundredth :
    |periodicity (one_key_maximum_just_above_a_hundredth.map (↑) : List ℝ) - ((1441364017223023 / 144115188075855872 : ℚ) : ℝ)| ≤ ((1 / 1152921504606846976 : ℚ) : ℝ) :=
  within_of_rat (periodicity_cast _) (by decide +kernel)

theorem signal_confidence_one_key_maximum_just_above_a_hundredth :
    |signalConfidence (one_key_maximum_just_above_a_hundredth.map (↑) : List ℝ) - ((1441364017223023 / 144115188075855872 : ℚ) : ℝ)| ≤ ((1 / 1152921504606846976 : ℚ) : ℝ) :=
  within_of_rat (signalConfidence_cast _) (by decide +kernel)

theorem mcleod_f0_one_key_maximum_just_above_a_hundredth :
    |mcleodF0 (one_key_maximum_just_above_a_hundredth.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) - ((6059799933783541 / 274877906944 : ℚ) : ℝ)| ≤ ((1 / 549755813888 : ℚ) : ℝ) :=
  within_of_rat (mcleodF0_cast _ _) (by decide +kernel)

theorem periodicity_tone_1024 :
    |periodicity (tone_1024.map (↑) : List ℝ) - ((2251747505399439 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (periodicity_cast_whole _ (2 ^ 59) 10 (H := 2 ^ 131) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem signal_confidence_tone_1024 :
    |signalConfidence (tone_1024.map (↑) : List ℝ) - ((8958845367936253 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (signalConfidence_cast_whole _ (2 ^ 59) 10 (H := 2 ^ 131) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem mcleod_f0_tone_1024 :
    |mcleodF0 (tone_1024.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) - ((4168712196609939 / 4398046511104 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  within_of_rat (mcleodF0_cast_whole _ (2 ^ 59) 10 _ (H := 2 ^ 131) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem periodicity_tone_1024_times_65536 :
    |periodicity (tone_1024_times_65536.map (↑) : List ℝ) - ((2251747505399439 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (periodicity_cast_whole _ (2 ^ 43) 10 (H := 2 ^ 131) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem signal_confidence_tone_1024_times_65536 :
    |signalConfidence (tone_1024_times_65536.map (↑) : List ℝ) - ((8958845367936253 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (signalConfidence_cast_whole _ (2 ^ 43) 10 (H := 2 ^ 131) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem mcleod_f0_tone_1024_times_65536 :
    |mcleodF0 (tone_1024_times_65536.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) - ((4168712196609939 / 4398046511104 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  within_of_rat (mcleodF0_cast_whole _ (2 ^ 43) 10 _ (H := 2 ^ 131) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem periodicity_tone_1024_over_65536 :
    |periodicity (tone_1024_over_65536.map (↑) : List ℝ) - ((2251747505399439 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (periodicity_cast_whole _ (2 ^ 75) 10 (H := 2 ^ 131) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem signal_confidence_tone_1024_over_65536 :
    |signalConfidence (tone_1024_over_65536.map (↑) : List ℝ) - ((8958845367936253 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (signalConfidence_cast_whole _ (2 ^ 75) 10 (H := 2 ^ 131) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem mcleod_f0_tone_1024_over_65536 :
    |mcleodF0 (tone_1024_over_65536.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) - ((4168712196609939 / 4398046511104 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  within_of_rat (mcleodF0_cast_whole _ (2 ^ 75) 10 _ (H := 2 ^ 131) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem periodicity_tone_4096 :
    |periodicity (tone_4096.map (↑) : List ℝ) - ((9007081112510309 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (periodicity_cast_whole _ (2 ^ 59) 12 (H := 2 ^ 133) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem signal_confidence_tone_4096 :
    |signalConfidence (tone_4096.map (↑) : List ℝ) - ((8958934453812519 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  within_of_rat (signalConfidence_cast_whole _ (2 ^ 59) 12 (H := 2 ^ 133) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem mcleod_f0_tone_4096 :
    |mcleodF0 (tone_4096.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) - ((8338277159236623 / 8796093022208 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  within_of_rat (mcleodF0_cast_whole _ (2 ^ 59) 12 _ (H := 2 ^ 133) (M := 2 ^ 60) (by norm_num) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

end XtractSpec.Records
