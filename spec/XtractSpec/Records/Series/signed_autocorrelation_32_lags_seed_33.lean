/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib.Data.Rat.Defs

/-!
# The series `signed_autocorrelation_32_lags_seed_33`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal.
-/

namespace XtractSpec.Records

def signed_autocorrelation_32_lags_seed_33 : List ℚ :=
  [(3273511 : ℚ), (12970 : ℚ),
    (-1317 : ℚ), (-118900 : ℚ),
    (86057 : ℚ), (-21911 : ℚ),
    (-47138 : ℚ), (5653 : ℚ),
    (-48573 : ℚ), (-46290 : ℚ),
    (-102102 : ℚ), (-41837 : ℚ),
    (-125797 : ℚ), (-50616 : ℚ),
    (-47910 : ℚ), (-73359 : ℚ),
    (107520 : ℚ), (-21482 : ℚ),
    (-114478 : ℚ), (99905 : ℚ),
    (-77753 : ℚ), (-178729 : ℚ),
    (23681 : ℚ), (84752 : ℚ),
    (104491 : ℚ), (-15041 : ℚ),
    (229350 : ℚ), (36421 : ℚ),
    (-22505 : ℚ), (-15968 : ℚ),
    (-6112 : ℚ), (-41358 : ℚ)]

end XtractSpec.Records
