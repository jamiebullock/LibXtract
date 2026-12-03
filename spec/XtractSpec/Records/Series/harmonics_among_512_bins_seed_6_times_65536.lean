/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Records.Series.harmonics_among_512_bins_seed_6

/-!
# The series `harmonics_among_512_bins_seed_6_times_65536`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal. Each
amplitude is that of `harmonics_among_512_bins_seed_6` at its place times
65536, which is that double, and each frequency is the one at its place.
-/

namespace XtractSpec.Records

def harmonics_among_512_bins_seed_6_times_65536 : List ℚ :=
  (harmonics_among_512_bins_seed_6.take 512).map (2 ^ 16 * ·) ++ harmonics_among_512_bins_seed_6.drop 512

end XtractSpec.Records
