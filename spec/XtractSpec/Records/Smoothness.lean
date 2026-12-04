/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Smoothness
import XtractSpec.Records.Series.harmonics_among_512_bins_seed_6
import XtractSpec.Records.Series.flat_harmonics_among_512_bins
import XtractSpec.Records.Series.harmonics_among_2048_bins_seed_7
import XtractSpec.Records.Series.harmonics_with_the_least_amplitudes
import XtractSpec.Records.Series.harmonics_among_512_bins_seed_6_times_65536
import XtractSpec.Records.Series.harmonics_among_512_bins_seed_6_over_65536

/-!
# Certified values of the smoothness of a spectrum and its irregularity

Written by `tests/reference/generate/lean_smoothness.py` with the records of
`tests/reference/values/lean_smoothness.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

theorem smoothness_harmonics_among_512_bins_seed_6 :
    |smoothness (harmonics_among_512_bins_seed_6.map (↑) : List ℝ) - ((1176495383188373 / 2199023255552 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  smoothness_within (below := 187998762982810721892186965571 / 125000000000000000000000000000 * 2 ^ 266) (above := 1503990103862485775137495724569 / 1000000000000000000000000000000 * 2 ^ 266) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem smoothness_flat_harmonics_among_512_bins :
    smoothness (flat_harmonics_among_512_bins.map (↑) : List ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (smoothness_eq_zero (by decide +kernel) (by decide +kernel)) (by decide +kernel)

def five_partials_among_eight_elements : List ℚ :=
  [(0 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (6530219459687219 / 2251799813685248 : ℚ), (9 : ℚ),
    (7656119366529843 / 4503599627370496 : ℚ), (0 : ℚ),
    (2589569785738035 / 562949953421312 : ℚ), (7 / 2 : ℚ),
    (-1 : ℚ), (110 : ℚ),
    (220 : ℚ), (-1 : ℚ),
    (330 : ℚ), (-1 : ℚ),
    (440 : ℚ), (550 : ℚ)]

theorem smoothness_five_partials_among_eight_elements :
    |smoothness (five_partials_among_eight_elements.map (↑) : List ℝ) - ((1882611390704333 / 140737488355328 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) :=
  smoothness_within (below := 1586111806568749596526208676213 / 1000000000000000000000000000000 * 2 ^ 6) (above := 793055903284374798263104338107 / 500000000000000000000000000000 * 2 ^ 6) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def six_partials_two_at_the_floor : List ℚ :=
  [(1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 4503599627370496 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (6490371073168535 / 649037107316853453566312041152512 : ℚ), (8106479329266893 / 9007199254740992 : ℚ),
    (100 : ℚ), (200 : ℚ),
    (300 : ℚ), (400 : ℚ),
    (500 : ℚ), (600 : ℚ)]

theorem smoothness_six_partials_two_at_the_floor :
    |smoothness (six_partials_two_at_the_floor.map (↑) : List ℝ) - ((5450530839484781 / 8796093022208 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  smoothness_within (below := 1701388888888888966844363611797 / 1000000000000000000000000000000 * 2 ^ 308) (above := 850694444444444483422181805899 / 500000000000000000000000000000 * 2 ^ 308) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def sixteen_partials : List ℚ :=
  [(3152519739159347 / 2251799813685248 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (2476979795053773 / 1125899906842624 : ℚ), (5854679515581645 / 9007199254740992 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (8106479329266893 / 4503599627370496 : ℚ),
    (1 / 4 : ℚ), (6980579422424269 / 2251799813685248 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (2589569785738035 / 2251799813685248 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (8106479329266893 / 4503599627370496 : ℚ),
    (1 / 4 : ℚ), (6980579422424269 / 2251799813685248 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (2589569785738035 / 2251799813685248 : ℚ),
    (100 : ℚ), (200 : ℚ),
    (300 : ℚ), (400 : ℚ),
    (500 : ℚ), (600 : ℚ),
    (700 : ℚ), (800 : ℚ),
    (900 : ℚ), (1000 : ℚ),
    (1100 : ℚ), (1200 : ℚ),
    (1300 : ℚ), (1400 : ℚ),
    (1500 : ℚ), (1600 : ℚ)]

theorem smoothness_sixteen_partials :
    |smoothness (sixteen_partials.map (↑) : List ℝ) - ((7464026613242707 / 70368744177664 : ℚ) : ℝ)| ≤ ((1 / 140737488355328 : ℚ) : ℝ) :=
  smoothness_within (below := 903524427367522048730857324297 / 500000000000000000000000000000 * 2 ^ 52) (above := 361409770947008819492342929719 / 200000000000000000000000000000 * 2 ^ 52) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def three_partials : List ℚ :=
  [(5404319552844595 / 9007199254740992 : ℚ), (2589569785738035 / 1125899906842624 : ℚ),
    (2476979795053773 / 2251799813685248 : ℚ), (100 : ℚ),
    (200 : ℚ), (300 : ℚ)]

theorem smoothness_three_partials :
    |smoothness (three_partials.map (↑) : List ℝ) - ((6784760932745201 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  smoothness_within (below := 1001893939393939195362140940983 / 1000000000000000000000000000000 * 2 ^ 3) (above := 125236742424242399420267617623 / 125000000000000000000000000000 * 2 ^ 3) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem smoothness_harmonics_among_2048_bins_seed_7 :
    |smoothness (harmonics_among_2048_bins_seed_7.map (↑) : List ℝ) - ((5246858235754911 / 2199023255552 : ℚ) : ℝ)| ≤ ((1 / 4398046511104 : ℚ) : ℝ) :=
  smoothness_within (below := 117890184259263899518667781701 / 62500000000000000000000000000 * 2 ^ 1188) (above := 1886242948148222392298684507217 / 1000000000000000000000000000000 * 2 ^ 1188) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem smoothness_harmonics_with_the_least_amplitudes :
    |smoothness (harmonics_with_the_least_amplitudes.map (↑) : List ℝ) - ((5507606716217319 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 35184372088832 : ℚ) : ℝ) :=
  smoothness_within (below := 1 * 2 ^ 156) (above := 1 * 2 ^ 156) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem smoothness_harmonics_among_512_bins_seed_6_times_65536 :
    |smoothness (harmonics_among_512_bins_seed_6_times_65536.map (↑) : List ℝ) - ((1176495383188373 / 2199023255552 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  smoothness_within (below := 187998762982810721892186965571 / 125000000000000000000000000000 * 2 ^ 266) (above := 1503990103862485775137495724569 / 1000000000000000000000000000000 * 2 ^ 266) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem smoothness_harmonics_among_512_bins_seed_6_over_65536 :
    |smoothness (harmonics_among_512_bins_seed_6_over_65536.map (↑) : List ℝ) - ((1176495383188373 / 2199023255552 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  smoothness_within (below := 187998762982810721892186965571 / 125000000000000000000000000000 * 2 ^ 266) (above := 1503990103862485775137495724569 / 1000000000000000000000000000000 * 2 ^ 266) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem irregularity_k_smoothness_of_11_48_decibels :
    |irregularityK ((3231332732638331 / 281474976710656 : ℚ) : ℝ) - ((4773553892110199 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  irregularityK_within (by decide +kernel) (by decide +kernel)

theorem irregularity_k_smoothness_of_0_3_decibels :
    |irregularityK ((5404319552844595 / 18014398509481984 : ℚ) : ℝ) - ((-2354836522404481 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  irregularityK_within (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
