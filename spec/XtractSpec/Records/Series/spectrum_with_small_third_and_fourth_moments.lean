/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib.Data.Rat.Defs

/-!
# The series `spectrum_with_small_third_and_fourth_moments`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal.
-/

namespace XtractSpec.Records

def spectrum_with_small_third_and_fourth_moments : List ℚ :=
  [(1766847064778384329583297500742918515827483896875618958121606201292619776 : ℚ), (1 / 1766847064778384329583297500742918515827483896875618958121606201292619776 : ℚ),
    (0 : ℚ), (1 / 1606938044258990275541962092341162602522202993782792835301376 : ℚ)]

end XtractSpec.Records
