/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Stream

/-!
# Certified values of the last values of a stream

Written by `tests/reference/generate/lean_stream.py` with the records of
`tests/reference/values/lean_stream.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def stream_of_3_values : List ℚ :=
  [(5 / 2 : ℚ), (-1 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ)]

theorem last_n_stream_of_3_values :
    EachWithin (lastN 5 (stream_of_3_values.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((5 / 2 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((3602879701896397 / 36028797018963968 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (lastN_cast _ _) (by decide +kernel)

def stream_of_11_values : List ℚ :=
  [(5404319552844595 / 18014398509481984 : ℚ), (-3152519739159347 / 4503599627370496 : ℚ),
    (3 / 2 : ℚ), (0 : ℚ),
    (-9 / 4 : ℚ), (8106479329266893 / 9007199254740992 : ℚ),
    (4 : ℚ), (-3602879701896397 / 72057594037927936 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (-3 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ)]

theorem last_n_stream_of_11_values :
    EachWithin (lastN 4 (stream_of_11_values.map (↑) : List ℝ))
    [((-3602879701896397 / 72057594037927936 : ℚ), (0 : ℚ)),
    ((5404319552844595 / 9007199254740992 : ℚ), (0 : ℚ)),
    ((-3 : ℚ), (0 : ℚ)),
    ((3602879701896397 / 18014398509481984 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (lastN_cast _ _) (by decide +kernel)

def stream_of_2_values : List ℚ :=
  [(3152519739159347 / 4503599627370496 : ℚ), (-3602879701896397 / 9007199254740992 : ℚ)]

theorem last_n_stream_of_2_values :
    EachWithin (lastN 1 (stream_of_2_values.map (↑) : List ℝ))
    [((-3602879701896397 / 9007199254740992 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (lastN_cast _ _) (by decide +kernel)

end XtractSpec.Records
