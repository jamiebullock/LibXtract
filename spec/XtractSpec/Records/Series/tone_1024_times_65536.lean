/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Records.Series.tone_1024

/-!
# The series `tone_1024_times_65536`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal. Each is
the value of `tone_1024` at its place times 65536, which is that double.
-/

namespace XtractSpec.Records

def tone_1024_times_65536 : List ℚ :=
  tone_1024.map (2 ^ 16 * ·)

end XtractSpec.Records
