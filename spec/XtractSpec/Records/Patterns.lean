/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Patterns
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536
import XtractSpec.Records.Series.signed_1024_seed_2
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.positive_4096_seed_3

/-!
# Certified values of the local binary patterns of a grid

Written by `tests/reference/generate/lean_patterns.py` with the records of
`tests/reference/values/lean_patterns.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. A list named for a theorem is the expected values of that
theorem with their bounds, which the theorem of a record at a level of its
record states times a factor. Each theorem is about the expected value of one
record.
-/

namespace XtractSpec.Records

def grid_of_3_rows_of_3 : List ℚ :=
  [(3 / 2 : ℚ), (1 / 4 : ℚ),
    (2 : ℚ), (1 : ℚ),
    (5 / 4 : ℚ), (1 / 2 : ℚ),
    (11 / 4 : ℚ), (5 / 4 : ℚ),
    (3 / 4 : ℚ)]

def grid_of_4_rows_of_6 : List ℚ :=
  [(5 / 2 : ℚ), (2 : ℚ),
    (1 / 2 : ℚ), (9 / 4 : ℚ),
    (5 / 2 : ℚ), (9 / 4 : ℚ),
    (5 / 4 : ℚ), (1 / 2 : ℚ),
    (1 : ℚ), (9 / 4 : ℚ),
    (15 / 4 : ℚ), (5 / 4 : ℚ),
    (1 / 4 : ℚ), (1 / 2 : ℚ),
    (3 : ℚ), (1 / 4 : ℚ),
    (7 / 4 : ℚ), (11 / 4 : ℚ),
    (2 : ℚ), (7 / 2 : ℚ),
    (13 / 4 : ℚ), (1 : ℚ),
    (1 / 4 : ℚ), (1 / 4 : ℚ)]

def grid_of_30_rows_of_32_cycle : List ℚ :=
  [(3152519739159347 / 9007199254740992 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ)] ++
  (List.replicate 87 [(5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (1 / 2 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (7656119366529843 / 9007199254740992 : ℚ)]).flatten

def local_binary_patterns_positive_1024_seed_1_expected : List (ℚ × ℚ) :=
  [((3282623728394495 / 18014398509481984 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((2001599834386887 / 18014398509481984 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((5444351549532333 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((6084863496536137 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((5764607523034235 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((4483583629026627 / 288230376151711744 : ℚ), (1 / 1152921504606846976 : ℚ)),
    ((3282623728394495 / 72057594037927936 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((1080863910568919 / 9007199254740992 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((402821966670361 / 2251799813685248 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((2411927800436199 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ))]

theorem local_binary_patterns_positive_1024_seed_1 :
    EachWithin (localBinaryPatterns (positive_1024_seed_1.map (↑) : List ℝ) 32)
    local_binary_patterns_positive_1024_seed_1_expected :=
  eachWithin_of_rat (localBinaryPatterns_rows_whole _ 32 (2 ^ 59) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem local_binary_patterns_positive_1024_seed_1_times_65536 :
    EachWithin (localBinaryPatterns (positive_1024_seed_1_times_65536.map (↑) : List ℝ) 32)
    local_binary_patterns_positive_1024_seed_1_expected :=
  by rw [positive_1024_seed_1_times_65536, map_cast_times, localBinaryPatterns_level _ 32 (by norm_num)]; exact local_binary_patterns_positive_1024_seed_1

theorem local_binary_patterns_positive_1024_seed_1_over_65536 :
    EachWithin (localBinaryPatterns (positive_1024_seed_1_over_65536.map (↑) : List ℝ) 32)
    local_binary_patterns_positive_1024_seed_1_expected :=
  by rw [positive_1024_seed_1_over_65536, map_cast_over, localBinaryPatterns_level _ 32 (by norm_num)]; exact local_binary_patterns_positive_1024_seed_1

theorem local_binary_patterns_signed_1024_seed_2 :
    EachWithin (localBinaryPatterns (signed_1024_seed_2.map (↑) : List ℝ) 32)
    [((390311967705443 / 2251799813685248 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((505403958182689 / 4503599627370496 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((1401119884070821 / 36028797018963968 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((2642111781390691 / 72057594037927936 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((4163327655524725 / 144115188075855872 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((4803839602528529 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((4163327655524725 / 72057594037927936 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((4523615625714365 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((5684543529658759 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((8486783297800401 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ))] :=
  eachWithin_of_rat (localBinaryPatterns_rows_whole _ 32 (2 ^ 59) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem local_binary_patterns_constant_1024 :
    EachWithin (localBinaryPatterns (constant_1024.map (↑) : List ℝ) 32)
    [((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((1 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (localBinaryPatterns_rows_whole _ 32 (2 ^ 2) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem local_binary_patterns_grid_of_3_rows_of_3 :
    EachWithin (localBinaryPatterns (grid_of_3_rows_of_3.map (↑) : List ℝ) 3)
    [((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((1 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (localBinaryPatterns_rows_whole _ 3 (2 ^ 2) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem local_binary_patterns_grid_of_4_rows_of_6 :
    EachWithin (localBinaryPatterns (grid_of_4_rows_of_6.map (↑) : List ℝ) 6)
    [((1 / 8 : ℚ), (0 : ℚ)),
    ((1 / 8 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((1 / 8 : ℚ), (0 : ℚ)),
    ((1 / 8 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((1 / 8 : ℚ), (0 : ℚ)),
    ((1 / 4 : ℚ), (0 : ℚ)),
    ((1 / 8 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (localBinaryPatterns_rows_whole _ 6 (2 ^ 2) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem local_binary_patterns_grid_of_30_rows_of_32_cycle :
    EachWithin (localBinaryPatterns (grid_of_30_rows_of_32_cycle.map (↑) : List ℝ) 32)
    [((6583833740965439 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6519496603431575 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((6433713753386423 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((6605279453476727 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((6519496603431575 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((1372525600722437 / 1152921504606846976 : ℚ), (1 / 9223372036854775808 : ℚ))] :=
  eachWithin_of_rat (localBinaryPatterns_rows_whole _ 32 (2 ^ 56) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem local_binary_patterns_positive_4096_seed_3 :
    EachWithin (localBinaryPatterns (positive_4096_seed_3.map (↑) : List ℝ) 64)
    [((1640228792486653 / 9007199254740992 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((4058394669409833 / 36028797018963968 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((365536702325597 / 9007199254740992 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((8922844631127393 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((6823351776744477 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((7873098203935935 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((1640228792486653 / 36028797018963968 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((8266753114132731 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((6448442338461813 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((8772880855814327 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ))] :=
  eachWithin_of_rat (localBinaryPatterns_rows_whole _ 64 (2 ^ 59) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

end XtractSpec.Records
