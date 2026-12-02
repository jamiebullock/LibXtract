/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Patterns

/-!
# Certified values of the local binary patterns of a grid

Written by `tests/reference/generate/lean_patterns.py` with the records of
`tests/reference/values/lean_patterns.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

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
  eachWithin_of_rat (localBinaryPatterns_rows _ _) (by decide +kernel)

def grid_of_30_rows_of_32_cycle : List ℚ :=
  [(3152519739159347 / 9007199254740992 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ)] ++
  (List.replicate 87 [(5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (1 / 2 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (7656119366529843 / 9007199254740992 : ℚ)]).flatten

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
  eachWithin_of_rat (localBinaryPatterns_rows _ _) (by decide +kernel)

end XtractSpec.Records
