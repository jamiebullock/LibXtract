/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib.Data.Rat.Defs

/-!
# The series `spectrum_of_two_bins_at_adjacent_frequencies`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal.
-/

namespace XtractSpec.Records

def spectrum_of_two_bins_at_adjacent_frequencies : List ℚ :=
  [(1 : ℚ), (3 : ℚ),
    (100 : ℚ), (7036874417766401 / 70368744177664 : ℚ)]

end XtractSpec.Records
