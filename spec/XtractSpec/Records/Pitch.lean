/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Pitch

/-!
# Certified values of the fundamental frequency of a series and the pitch of a frequency

Written by `tests/reference/generate/lean_pitch.py` with the records of
`tests/reference/values/lean_pitch.json`. Each list is the series of that name
in `tests/reference/series`, in the form it has there: its prefix, then its
cycle taken a number of times. Every value is the double nearest the stored
decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def sixteen_whole_numbers_of_period_5 : List ℚ :=
  [(6 : ℚ), (-5 : ℚ),
    (-10 : ℚ), (-4 : ℚ),
    (2 : ℚ), (6 : ℚ),
    (-5 : ℚ), (-9 : ℚ),
    (-4 : ℚ), (2 : ℚ),
    (5 : ℚ), (-5 : ℚ),
    (-9 : ℚ), (-4 : ℚ),
    (2 : ℚ), (6 : ℚ)]

theorem f0_sixteen_whole_numbers_of_period_5 :
    |f0 (sixteen_whole_numbers_of_period_5.map (↑) : List ℝ) ((8000 : ℚ) : ℝ) - ((3569429052490203 / 2199023255552 : ℚ) : ℝ)| ≤ ((1 / 8796093022208 : ℚ) : ℝ) :=
  within_of_rat (f0_eq_of_rat (c := 10) _ (by decide +kernel) (by decide +kernel)) (by decide +kernel)

def tenths_of_period_11_cycle : List ℚ :=
  [(5404319552844595 / 18014398509481984 : ℚ), (-3602879701896397 / 18014398509481984 : ℚ),
    (1 / 2 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (-3602879701896397 / 9007199254740992 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (-3602879701896397 / 36028797018963968 : ℚ), (3602879701896397 / 9007199254740992 : ℚ)] ++
  (List.replicate 90 [(3602879701896397 / 36028797018963968 : ℚ), (2476979795053773 / 4503599627370496 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (5854679515581645 / 9007199254740992 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (-3602879701896397 / 18014398509481984 : ℚ),
    (-3152519739159347 / 4503599627370496 : ℚ), (-4278419646001971 / 4503599627370496 : ℚ),
    (-5404319552844595 / 9007199254740992 : ℚ), (-1 / 4 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ)]).flatten

theorem f0_tenths_of_period_11_cycle :
    |f0 (tenths_of_period_11_cycle.map (↑) : List ℝ) ((44100 : ℚ) : ℝ) - ((2197558502995575 / 549755813888 : ℚ) : ℝ)| ≤ ((1 / 4398046511104 : ℚ) : ℝ) :=
  within_of_rat (f0_eq_of_rat (c := 4278419646001971 / 4503599627370496) _ (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem midicent_of_1000_hertz :
    midicent ((1000 : ℚ) : ℝ) = ((8321 : ℚ) : ℝ) :=
  midicent_eq_of_rat (q := 2400) (a := 0) (b := 2843) (c := 0) (d := 2841) rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem midicent_within_half_a_cent_below_0_cents :
    midicent ((2301057934609613 / 281474976710656 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  midicent_eq_of_rat (q := 2400) (a := 13799) (b := 0) (c := 13801) (d := 0) rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
