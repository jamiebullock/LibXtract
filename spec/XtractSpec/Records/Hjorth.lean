/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Hjorth
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.signed_1024_seed_2
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.one_value
import XtractSpec.Records.Series.two_values

/-!
# Certified values of the parameters of Hjorth

Written by `tests/reference/generate/lean_hjorth.py` with the records of
`tests/reference/values/lean_hjorth.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

theorem hjorth_activity_positive_1024_seed_1 :
    |hjorthActivity (positive_1024_seed_1.map (↑) : List ℝ) - ((4693009697262587 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) :=
  within_of_rat (hjorthActivity_cast _) (by decide +kernel)

theorem hjorth_mobility_positive_1024_seed_1 :
    |hjorthMobility (positive_1024_seed_1.map (↑) : List ℝ) - ((6487785327729887 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_complexity_positive_1024_seed_1 :
    |hjorthComplexity (positive_1024_seed_1.map (↑) : List ℝ) - ((677632349540397 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_activity_signed_1024_seed_2 :
    |hjorthActivity (signed_1024_seed_2.map (↑) : List ℝ) - ((4417308675781375 / 140737488355328 : ℚ) : ℝ)| ≤ ((1 / 562949953421312 : ℚ) : ℝ) :=
  within_of_rat (hjorthActivity_cast _) (by decide +kernel)

theorem hjorth_mobility_signed_1024_seed_2 :
    |hjorthMobility (signed_1024_seed_2.map (↑) : List ℝ) - ((6334505843429961 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_complexity_signed_1024_seed_2 :
    |hjorthComplexity (signed_1024_seed_2.map (↑) : List ℝ) - ((5532682814320553 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem hjorth_activity_positive_4096_seed_3 :
    |hjorthActivity (positive_4096_seed_3.map (↑) : List ℝ) - ((4666772365784593 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) :=
  within_of_rat (hjorthActivity_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem hjorth_mobility_positive_4096_seed_3 :
    |hjorthMobility (positive_4096_seed_3.map (↑) : List ℝ) - ((799234331351519 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem hjorth_complexity_positive_4096_seed_3 :
    |hjorthComplexity (positive_4096_seed_3.map (↑) : List ℝ) - ((2742338401906655 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_activity_positive_1024_seed_1_times_65536 :
    |hjorthActivity (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((4693009697262587 / 131072 : ℚ) : ℝ)| ≤ ((1 / 262144 : ℚ) : ℝ) :=
  within_of_rat (hjorthActivity_cast _) (by decide +kernel)

theorem hjorth_mobility_positive_1024_seed_1_times_65536 :
    |hjorthMobility (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((6487785327729887 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_complexity_positive_1024_seed_1_times_65536 :
    |hjorthComplexity (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((677632349540397 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_activity_positive_1024_seed_1_over_65536 :
    |hjorthActivity (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((4693009697262587 / 2417851639229258349412352 : ℚ) : ℝ)| ≤ ((1 / 4835703278458516698824704 : ℚ) : ℝ) :=
  within_of_rat (hjorthActivity_cast _) (by decide +kernel)

theorem hjorth_mobility_positive_1024_seed_1_over_65536 :
    |hjorthMobility (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((6487785327729887 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_complexity_positive_1024_seed_1_over_65536 :
    |hjorthComplexity (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((677632349540397 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_activity_constant_1024 :
    hjorthActivity (constant_1024.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (hjorthActivity_cast _) (by decide +kernel)

theorem hjorth_activity_one_value :
    hjorthActivity (one_value.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (hjorthActivity_cast _) (by decide +kernel)

theorem hjorth_mobility_two_values :
    hjorthMobility (two_values.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  sqrt_eq_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel)

def whole_numbers_with_a_mean_in_binary : List ℚ :=
  [(1 : ℚ), (3 : ℚ),
    (-1 : ℚ), (5 : ℚ),
    (-3 : ℚ), (7 : ℚ),
    (2 : ℚ), (4 : ℚ)]

def tenths_cycle_for_hjorth : List ℚ :=
  (List.replicate 125 [(3152519739159347 / 9007199254740992 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (1 / 2 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (1 / 4 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ)]).flatten

def three_values_for_hjorth : List ℚ :=
  [(1 : ℚ), (3 : ℚ),
    (-1 : ℚ)]

def whole_numbers_with_a_mean_in_binary_at_the_least_level : List ℚ :=
  [(1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ), (3 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ),
    (-1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ), (5 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ),
    (-3 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ), (7 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ),
    (1 / 22471164185778948846616314884862809170224712236778832159178760144716584475687620391588559665300942002640014234983924169707348721101802077811605928829934265547220986678108185659537777450155761764931635369010625721104768835292807860184239138817603404645418813835573287279993405742309964538104419541203028017152 : ℚ), (1 / 11235582092889474423308157442431404585112356118389416079589380072358292237843810195794279832650471001320007117491962084853674360550901038905802964414967132773610493339054092829768888725077880882465817684505312860552384417646403930092119569408801702322709406917786643639996702871154982269052209770601514008576 : ℚ)]

def three_ones_then_a_value_just_above_for_hjorth : List ℚ :=
  [(1 : ℚ), (1 : ℚ),
    (1 : ℚ), (4503599627370497 / 4503599627370496 : ℚ)]

def a_ramp_with_a_last_step_just_shorter_for_hjorth : List ℚ :=
  [(1 / 4 : ℚ), (1 / 2 : ℚ),
    (3 / 4 : ℚ), (9007199254740989 / 9007199254740992 : ℚ)]

theorem hjorth_complexity_three_values_for_hjorth :
    |hjorthComplexity (three_values_for_hjorth.map (↑) : List ℝ) - ((0 : ℚ) : ℝ)| ≤ ((0 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_activity_whole_numbers_with_a_mean_in_binary :
    hjorthActivity (whole_numbers_with_a_mean_in_binary.map (↑) : List ℝ) = ((147 / 16 : ℚ) : ℝ) :=
  eq_of_rat (hjorthActivity_cast _) (by decide +kernel)

theorem hjorth_mobility_whole_numbers_with_a_mean_in_binary :
    |hjorthMobility (whole_numbers_with_a_mean_in_binary.map (↑) : List ℝ) - ((8838683953709235 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_complexity_whole_numbers_with_a_mean_in_binary :
    |hjorthComplexity (whole_numbers_with_a_mean_in_binary.map (↑) : List ℝ) - ((37519869304193 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_activity_tenths_cycle_for_hjorth :
    |hjorthActivity (tenths_cycle_for_hjorth.map (↑) : List ℝ) - ((6279706730414735 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (hjorthActivity_cast _) (by decide +kernel)

theorem hjorth_mobility_tenths_cycle_for_hjorth :
    |hjorthMobility (tenths_cycle_for_hjorth.map (↑) : List ℝ) - ((942986686257353 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_complexity_tenths_cycle_for_hjorth :
    |hjorthComplexity (tenths_cycle_for_hjorth.map (↑) : List ℝ) - ((2394445116109041 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_mobility_whole_numbers_with_a_mean_in_binary_at_the_least_level :
    |hjorthMobility (whole_numbers_with_a_mean_in_binary_at_the_least_level.map (↑) : List ℝ) - ((8838683953709235 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_complexity_whole_numbers_with_a_mean_in_binary_at_the_least_level :
    |hjorthComplexity (whole_numbers_with_a_mean_in_binary_at_the_least_level.map (↑) : List ℝ) - ((37519869304193 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_mobility_three_ones_then_a_value_just_above_for_hjorth :
    |hjorthMobility (three_ones_then_a_value_just_above_for_hjorth.map (↑) : List ℝ) - ((1225724565871797 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_complexity_three_ones_then_a_value_just_above_for_hjorth :
    |hjorthComplexity (three_ones_then_a_value_just_above_for_hjorth.map (↑) : List ℝ) - ((137117520203097 / 140737488355328 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_complexity_a_ramp_with_a_last_step_just_shorter_for_hjorth :
    |hjorthComplexity (a_ramp_with_a_last_step_just_shorter_for_hjorth.map (↑) : List ℝ) - ((7552766182682361 / 4 : ℚ) : ℝ)| ≤ ((1 / 8 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
