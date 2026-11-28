/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Bands

/-!
# Certified values of the features of the bands of a series

Written by `tests/reference/generate/lean_bands.py` with the records of
`tests/reference/values/lean_bands.json`. Each list is the series of that name
in `tests/reference/series`, in the form it has there: its prefix, then its
cycle taken a number of times. Every value is the double nearest the stored
decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def twelve_quarters_in_five_bands : List ℚ :=
  [(1 / 2 : ℚ), (9 / 4 : ℚ),
    (7 / 4 : ℚ), (7 / 2 : ℚ),
    (3 / 4 : ℚ), (4 : ℚ),
    (5 / 4 : ℚ), (2 : ℚ),
    (1 / 4 : ℚ), (5 : ℚ),
    (3 / 2 : ℚ), (11 / 4 : ℚ)]

theorem subbands_twelve_quarters_in_five_bands :
    EachWithin (subbands mean (twelve_quarters_in_five_bands.map (↑) : List ℝ) (linearBands twelve_quarters_in_five_bands.length 5 1))
    [((2 : ℚ), (0 : ℚ)),
    ((17 / 8 : ℚ), (0 : ℚ)),
    ((21 / 8 : ℚ), (0 : ℚ)),
    ((9 / 8 : ℚ), (0 : ℚ)),
    ((13 / 4 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast mean mean mean_cast _ _) (by decide +kernel)

def twelve_quarters_in_octaves : List ℚ :=
  [(3 : ℚ), (3 / 4 : ℚ),
    (5 / 2 : ℚ), (1 : ℚ),
    (1 / 4 : ℚ), (9 / 2 : ℚ),
    (7 / 4 : ℚ), (2 : ℚ),
    (6 : ℚ), (1 / 2 : ℚ),
    (13 / 4 : ℚ), (3 / 2 : ℚ)]

theorem subbands_twelve_quarters_in_octaves :
    EachWithin (subbands highestValue (twelve_quarters_in_octaves.map (↑) : List ℝ) (octaveBands 4 1))
    [((3 / 4 : ℚ), (0 : ℚ)),
    ((5 / 2 : ℚ), (0 : ℚ)),
    ((9 / 2 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (subbands_cast highestValue highestValue highestValue_cast _ _) (by decide +kernel)

def tenths_in_octaves_cycle : List ℚ :=
  (List.replicate 125 [(5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (1 / 2 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ)]).flatten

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

def tenths_in_four_bands_cycle : List ℚ :=
  (List.replicate 125 [(3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (5404319552844595 / 18014398509481984 : ℚ)]).flatten

theorem subbands_tenths_in_four_bands_cycle :
    EachWithin (subbands rmsAmplitude (tenths_in_four_bands_cycle.map (↑) : List ℝ) (linearBands tenths_in_four_bands_cycle.length 4 1))
    [((1113418697268919 / 2251799813685248 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8963504213071047 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8904605731375179 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((4458062106764661 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ))] :=
  eachWithin_sqrt_of_rat (subbands_rmsAmplitude_cast _ _) (by decide +kernel)

end XtractSpec.Records
