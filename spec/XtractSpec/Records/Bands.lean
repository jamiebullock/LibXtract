/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Bands
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536

/-!
# Certified values of the features of the bands of a series

Written by `tests/reference/generate/lean_bands.py` with the records of
`tests/reference/values/lean_bands.json`. Each list is the series of that name
in `tests/reference/series`, in the form it has there: its prefix, then its
cycle taken a number of times. Every value is the double nearest the stored
decimal. A series that other modules take too is in a module of its name in
`Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def sixteen_quarters : List ℚ :=
  [(11 / 4 : ℚ), (5 / 4 : ℚ),
    (13 / 4 : ℚ), (21 / 4 : ℚ),
    (1 / 2 : ℚ), (3 / 4 : ℚ),
    (9 / 2 : ℚ), (1 : ℚ),
    (3 : ℚ), (5 / 2 : ℚ),
    (1 / 4 : ℚ), (9 / 4 : ℚ),
    (17 / 4 : ℚ), (7 / 2 : ℚ),
    (5 : ℚ), (7 / 4 : ℚ)]

def five_quarters : List ℚ :=
  [(11 / 4 : ℚ), (5 / 4 : ℚ),
    (13 / 4 : ℚ), (21 / 4 : ℚ),
    (1 / 2 : ℚ)]

def twelve_quarters_in_five_bands : List ℚ :=
  [(1 / 2 : ℚ), (9 / 4 : ℚ),
    (7 / 4 : ℚ), (7 / 2 : ℚ),
    (3 / 4 : ℚ), (4 : ℚ),
    (5 / 4 : ℚ), (2 : ℚ),
    (1 / 4 : ℚ), (5 : ℚ),
    (3 / 2 : ℚ), (11 / 4 : ℚ)]

def twelve_quarters_in_octaves : List ℚ :=
  [(3 : ℚ), (3 / 4 : ℚ),
    (5 / 2 : ℚ), (1 : ℚ),
    (1 / 4 : ℚ), (9 / 2 : ℚ),
    (7 / 4 : ℚ), (2 : ℚ),
    (6 : ℚ), (1 / 2 : ℚ),
    (13 / 4 : ℚ), (3 / 2 : ℚ)]

def tenths_in_octaves_cycle : List ℚ :=
  (List.replicate 125 [(5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (1 / 2 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ)]).flatten

def tenths_in_four_bands_cycle : List ℚ :=
  (List.replicate 125 [(3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (5404319552844595 / 18014398509481984 : ℚ)]).flatten

theorem subbands_positive_1024_seed_1 :
    EachWithin (subbands mean (positive_1024_seed_1.map (↑) : List ℝ) (linearBands positive_1024_seed_1.length 4 1))
    [((2787374945842151 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1443635483494241 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5820372683126087 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5654534249788797 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem subbands_positive_4096_seed_3 :
    EachWithin (subbands mean (positive_4096_seed_3.map (↑) : List ℝ) (linearBands positive_4096_seed_3.length 4 1))
    [((2864490770322349 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5603943917559273 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5745380278290793 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5575801922820303 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_constant_1024 :
    EachWithin (subbands mean (constant_1024.map (↑) : List ℝ) (linearBands constant_1024.length 4 1))
    [((11 / 4 : ℚ), (0 : ℚ)),
    ((11 / 4 : ℚ), (0 : ℚ)),
    ((11 / 4 : ℚ), (0 : ℚ)),
    ((11 / 4 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_positive_1024_seed_1_times_65536 :
    EachWithin (subbands mean (positive_1024_seed_1_times_65536.map (↑) : List ℝ) (linearBands positive_1024_seed_1_times_65536.length 4 1))
    [((2787374945842151 / 8589934592 : ℚ), (1 / 34359738368 : ℚ)),
    ((1443635483494241 / 4294967296 : ℚ), (1 / 34359738368 : ℚ)),
    ((5820372683126087 / 17179869184 : ℚ), (1 / 34359738368 : ℚ)),
    ((5654534249788797 / 17179869184 : ℚ), (1 / 34359738368 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_positive_1024_seed_1_over_65536 :
    EachWithin (subbands mean (positive_1024_seed_1_over_65536.map (↑) : List ℝ) (linearBands positive_1024_seed_1_over_65536.length 4 1))
    [((2787374945842151 / 36893488147419103232 : ℚ), (1 / 147573952589676412928 : ℚ)),
    ((1443635483494241 / 18446744073709551616 : ℚ), (1 / 147573952589676412928 : ℚ)),
    ((5820372683126087 / 73786976294838206464 : ℚ), (1 / 147573952589676412928 : ℚ)),
    ((5654534249788797 / 73786976294838206464 : ℚ), (1 / 147573952589676412928 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_five_quarters :
    EachWithin (subbands mean (five_quarters.map (↑) : List ℝ) (linearBands five_quarters.length 4 1))
    [((5 / 4 : ℚ), (0 : ℚ)),
    ((13 / 4 : ℚ), (0 : ℚ)),
    ((21 / 4 : ℚ), (0 : ℚ)),
    ((1 / 2 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_sixteen_quarters :
    EachWithin (subbands mean (sixteen_quarters.map (↑) : List ℝ) (linearBands sixteen_quarters.length 4 1))
    [((13 / 4 : ℚ), (0 : ℚ)),
    ((8631899285793451 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4878899596318037 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((9 / 4 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_sixteen_quarters_in_octaves :
    EachWithin (subbands mean (sixteen_quarters.map (↑) : List ℝ) (octaveBands 4 1))
    [((5 / 4 : ℚ), (0 : ℚ)),
    ((17 / 4 : ℚ), (0 : ℚ)),
    ((27 / 16 : ℚ), (0 : ℚ)),
    ((45 / 16 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_sixteen_quarters_highest_value :
    EachWithin (subbands highestValue (sixteen_quarters.map (↑) : List ℝ) (linearBands sixteen_quarters.length 4 1))
    [((21 / 4 : ℚ), (0 : ℚ)),
    ((9 / 2 : ℚ), (0 : ℚ)),
    ((3 : ℚ), (0 : ℚ)),
    ((17 / 4 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast highestValue highestValue highestValue_cast _ _) (by decide +kernel)

theorem subbands_sixteen_quarters_sum :
    EachWithin (subbands sum (sixteen_quarters.map (↑) : List ℝ) (linearBands sixteen_quarters.length 4 1))
    [((39 / 4 : ℚ), (0 : ℚ)),
    ((23 / 4 : ℚ), (0 : ℚ)),
    ((13 / 2 : ℚ), (0 : ℚ)),
    ((27 / 4 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast sum sum sum_cast _ _) (by decide +kernel)

theorem subbands_tenths_in_four_bands_cycle :
    EachWithin (subbands rmsAmplitude (tenths_in_four_bands_cycle.map (↑) : List ℝ) (linearBands tenths_in_four_bands_cycle.length 4 1))
    [((1113418697268919 / 2251799813685248 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8963504213071047 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8904605731375179 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((4458062106764661 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ))] :=
  eachWithin_sqrt_of_rat (subbands_rmsAmplitude_cast _ _) (by decide +kernel)

theorem subbands_sixteen_quarters_in_one_band :
    EachWithin (subbands mean (sixteen_quarters.map (↑) : List ℝ) (linearBands sixteen_quarters.length 1 1))
    [((5854679515581645 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_twelve_quarters_in_five_bands :
    EachWithin (subbands mean (twelve_quarters_in_five_bands.map (↑) : List ℝ) (linearBands twelve_quarters_in_five_bands.length 5 1))
    [((2 : ℚ), (0 : ℚ)),
    ((17 / 8 : ℚ), (0 : ℚ)),
    ((21 / 8 : ℚ), (0 : ℚ)),
    ((9 / 8 : ℚ), (0 : ℚ)),
    ((13 / 4 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_twelve_quarters_in_octaves_mean :
    EachWithin (subbands mean (twelve_quarters_in_octaves.map (↑) : List ℝ) (octaveBands 4 1))
    [((3 / 4 : ℚ), (0 : ℚ)),
    ((7 / 4 : ℚ), (0 : ℚ)),
    ((17 / 8 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_sixteen_quarters_from_the_first :
    EachWithin (subbands mean (sixteen_quarters.map (↑) : List ℝ) (linearBands sixteen_quarters.length 4 0))
    [((25 / 8 : ℚ), (0 : ℚ)),
    ((27 / 16 : ℚ), (0 : ℚ)),
    ((2 : ℚ), (0 : ℚ)),
    ((29 / 8 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_sixteen_quarters_from_the_third :
    EachWithin (subbands mean (sixteen_quarters.map (↑) : List ℝ) (linearBands sixteen_quarters.length 4 2))
    [((3 : ℚ), (0 : ℚ)),
    ((4691249611844267 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8631899285793451 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7505999378950827 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

theorem subbands_twelve_quarters_in_octaves :
    EachWithin (subbands highestValue (twelve_quarters_in_octaves.map (↑) : List ℝ) (octaveBands 4 1))
    [((3 / 4 : ℚ), (0 : ℚ)),
    ((5 / 2 : ℚ), (0 : ℚ)),
    ((9 / 2 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast highestValue highestValue highestValue_cast _ _) (by decide +kernel)

theorem subbands_tenths_in_octaves_cycle :
    EachWithin (subbands sum (tenths_in_octaves_cycle.map (↑) : List ℝ) (octaveBands 9 3))
    [((3602879701896397 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5291729562160333 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5854679515581645 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5826532017910579 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((5826532017910579 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((5826532017910579 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((5826532017910579 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((5826532017910579 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast sum sum sum_cast _ _) (by decide +kernel)

end XtractSpec.Records
