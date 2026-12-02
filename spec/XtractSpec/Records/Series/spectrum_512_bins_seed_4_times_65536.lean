/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Records.Series.spectrum_512_bins_seed_4

/-!
# The series `spectrum_512_bins_seed_4_times_65536`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal. Each
amplitude is that of `spectrum_512_bins_seed_4` at its place times 65536,
which is that double, and each frequency is the one at its place.
-/

namespace XtractSpec.Records

def spectrum_512_bins_seed_4_times_65536 : List ℚ :=
  (spectrum_512_bins_seed_4.take 512).map (2 ^ 16 * ·) ++ spectrum_512_bins_seed_4.drop 512

end XtractSpec.Records
