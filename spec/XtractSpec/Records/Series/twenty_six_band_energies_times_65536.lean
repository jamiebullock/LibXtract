/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib.Data.Rat.Defs

/-!
# The series `twenty_six_band_energies_times_65536`

Written by `tests/reference/generate/lean_series.py`. The list is the series
of this name in `tests/reference/series`: its prefix, then its cycle taken a
number of times. Every value is the double nearest the stored decimal.
-/

namespace XtractSpec.Records

def twenty_six_band_energies_times_65536 : List ℚ :=
  [(944473296573929 / 72057594037927936 : ℚ), (8854437155380585 / 4503599627370496 : ℚ),
    (5188146770730811 / 17592186044416 : ℚ), (1080863910568919 / 137438953472 : ℚ),
    (4165829655317709 / 17179869184 : ℚ), (3801088 : ℚ),
    (58982400 : ℚ), (26869760 : ℚ),
    (6291456 : ℚ), (1474560 : ℚ),
    (475136 : ℚ), (4728779608739021 / 34359738368 : ℚ),
    (5764607523034235 / 137438953472 : ℚ), (3422735716801577 / 274877906944 : ℚ),
    (7493989779944505 / 2199023255552 : ℚ), (1224979098644775 / 1099511627776 : ℚ),
    (7032821178101767 / 17592186044416 : ℚ), (662929865148937 / 4398046511104 : ℚ),
    (8116567392432203 / 140737488355328 : ℚ), (5718490662849961 / 281474976710656 : ℚ),
    (8854437155380585 / 1125899906842624 : ℚ), (6935975771714791 / 2251799813685248 : ℚ),
    (700976274800963 / 562949953421312 : ℚ), (8618318831237103 / 18014398509481984 : ℚ),
    (6139076427730539 / 36028797018963968 : ℚ), (8878048987794933 / 144115188075855872 : ℚ)]

end XtractSpec.Records
