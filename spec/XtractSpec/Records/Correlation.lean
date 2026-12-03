/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Correlation
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.signed_1024_seed_2
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536

/-!
# Certified values of the correlation of two frames

Written by `tests/reference/generate/lean_correlation.py` with the records of
`tests/reference/values/lean_correlation.json`. Each list is the series of
that name in `tests/reference/series`, in the form it has there: its prefix,
then its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

theorem pearson_correlation_positive_1024_seed_1 :
    |pearsonCorrelation (positive_1024_seed_1.map (↑) : List ℝ) - ((-2832132240403227 / 144115188075855872 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  pearsonCorrelation_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem pearson_correlation_signed_1024_seed_2 :
    |pearsonCorrelation (signed_1024_seed_2.map (↑) : List ℝ) - ((3515750637603875 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 288230376151711744 : ℚ) : ℝ) :=
  pearsonCorrelation_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem pearson_correlation_positive_4096_seed_3 :
    |pearsonCorrelation (positive_4096_seed_3.map (↑) : List ℝ) - ((-4124367702942867 / 144115188075855872 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  pearsonCorrelation_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem pearson_correlation_positive_1024_seed_1_times_65536 :
    |pearsonCorrelation (positive_1024_seed_1_times_65536.map (↑) : List ℝ) - ((-2832132240403227 / 144115188075855872 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  pearsonCorrelation_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem pearson_correlation_positive_1024_seed_1_over_65536 :
    |pearsonCorrelation (positive_1024_seed_1_over_65536.map (↑) : List ℝ) - ((-2832132240403227 / 144115188075855872 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  pearsonCorrelation_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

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

def two_frames_of_2 : List ℚ :=
  [(1 : ℚ), (5 / 2 : ℚ),
    (3 : ℚ), (1 / 2 : ℚ)]

theorem pearson_correlation_two_frames_of_2 :
    |pearsonCorrelation (two_frames_of_2.map (↑) : List ℝ) - ((-1 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  pearsonCorrelation_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def two_frames_of_4_with_the_first_at_the_least_normal_level : List ℚ :=
  [(1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ), (1 / 22471164185778948846616314884862809170224712236778832159178760144716584475687620391588559665300942002640014234983924169707348721101802077811605928829934265547220986678108185659537777450155761764931635369010625721104768835292807860184239138817603404645418813835573287279993405742309964538104419541203028017152 : ℚ),
    (3 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ), (3 / 22471164185778948846616314884862809170224712236778832159178760144716584475687620391588559665300942002640014234983924169707348721101802077811605928829934265547220986678108185659537777450155761764931635369010625721104768835292807860184239138817603404645418813835573287279993405742309964538104419541203028017152 : ℚ),
    (5 / 2 : ℚ), (1 / 2 : ℚ),
    (1 : ℚ), (4 : ℚ)]

theorem pearson_correlation_two_frames_of_4_with_the_first_at_the_least_normal_level :
    |pearsonCorrelation (two_frames_of_4_with_the_first_at_the_least_normal_level.map (↑) : List ℝ) - ((2856791083173205 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  pearsonCorrelation_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem normalised_cross_correlation_two_frames_of_4_with_whole_means :
    EachWithin (normalisedCrossCorrelation (two_frames_of_4_with_whole_means.map (↑) : List ℝ))
    [((-3516050563905483 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((3516050563905483 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((2856791083173205 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-6153088486834595 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-7911113768787337 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((5274075845858225 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ))] :=
  normalisedCrossCorrelation_within (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def two_frames_of_20_for_correlation : List ℚ :=
  (List.replicate 5 [(5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (2476979795053773 / 4503599627370496 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (5854679515581645 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ)]).flatten

theorem normalised_cross_correlation_two_frames_of_20_for_correlation :
    EachWithin (normalisedCrossCorrelation (two_frames_of_20_for_correlation.map (↑) : List ℝ))
    [((4820748991956977 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((-6503670270764043 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((8800514363013483 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-5010602356176141 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((483577507480347 / 18014398509481984 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((7945220187021117 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((-1891915010461643 / 9007199254740992 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((112870776580281 / 281474976710656 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-5145360083291503 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-4498284483886235 / 36028797018963968 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((4892182512790695 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-3758548040260935 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6351262859035343 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((5918845586008529 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((-6959103686563659 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((112870776580281 / 140737488355328 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-5747953707286125 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-359045864524403 / 2251799813685248 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((7584236434828019 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-6264445491477835 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((7928882303291201 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-1456456744477799 / 9007199254740992 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-1476044316759833 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((112870776580281 / 140737488355328 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-6787377025460897 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6891963332257509 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((5692977324808089 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-3758548040260935 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((5236828381253877 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-4579377629406983 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-1364451800699479 / 9007199254740992 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((112870776580281 / 281474976710656 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-903025839955131 / 4503599627370496 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((8431779060145607 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((2470955845867523 / 288230376151711744 : ℚ), (1 / 1152921504606846976 : ℚ)),
    ((-5010602356176141 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((5089548918433105 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-1666464140451385 / 18014398509481984 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((7141921027862643 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ))] :=
  normalisedCrossCorrelation_within (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def two_frames_of_8_with_equal_lags : List ℚ :=
  [(1 : ℚ), (3 : ℚ),
    (2 : ℚ), (0 : ℚ),
    (1 : ℚ), (3 : ℚ),
    (2 : ℚ), (0 : ℚ),
    (2 : ℚ), (0 : ℚ),
    (1 : ℚ), (3 : ℚ),
    (2 : ℚ), (0 : ℚ),
    (1 : ℚ), (3 : ℚ)]

theorem cross_correlation_lag_two_frames_of_8_with_equal_lags :
    crossCorrelationLag (two_frames_of_8_with_equal_lags.map (↑) : List ℝ) = ((-2 : ℚ) : ℝ) :=
  crossCorrelationLag_eq_of_rat 5 (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def two_frames_of_52_three_apart : List ℚ :=
  [(3602879701896397 / 4503599627370496 : ℚ), (5404319552844595 / 36028797018963968 : ℚ),
    (2476979795053773 / 4503599627370496 : ℚ), (4278419646001971 / 4503599627370496 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (5854679515581645 / 9007199254740992 : ℚ)] ++
  (List.replicate 14 [(5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (2476979795053773 / 4503599627370496 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (5854679515581645 / 9007199254740992 : ℚ)]).flatten

theorem cross_correlation_lag_two_frames_of_52_three_apart :
    crossCorrelationLag (two_frames_of_52_three_apart.map (↑) : List ℝ) = ((3 : ℚ) : ℝ) :=
  crossCorrelationLag_eq_of_rat 54 (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
