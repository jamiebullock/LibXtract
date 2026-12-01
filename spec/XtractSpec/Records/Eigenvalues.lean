/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Eigenvalues

/-!
# Certified values of the principal variances of a matrix

Written by `tests/reference/generate/lean_eigenvalues.py` with the records of
`tests/reference/values/lean_eigenvalues.json`. Each list is the series of
that name in `tests/reference/series`, in the form it has there: its prefix,
then its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def covariances_of_2_series_in_quarters : List ℚ :=
  [(5 / 2 : ℚ), (3 / 4 : ℚ),
    (3 / 4 : ℚ), (5 / 4 : ℚ)]

theorem principal_variances_covariances_of_2_series_in_quarters :
    EachWithin (principalVariances (covariances_of_2_series_in_quarters.map (↑) : List ℝ))
    [((3210257248145037 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1011867402514803 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ))] :=
  principalVariances_two_within (by decide +kernel) rfl (by decide +kernel) (by decide +kernel)

def covariances_of_3_series_in_tenths : List ℚ :=
  [(2308094809027379 / 562949953421312 : ℚ), (5854679515581645 / 4503599627370496 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (5854679515581645 / 4503599627370496 : ℚ),
    (6530219459687219 / 2251799813685248 : ℚ), (-5404319552844595 / 9007199254740992 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (-5404319552844595 / 9007199254740992 : ℚ),
    (7656119366529843 / 4503599627370496 : ℚ)]

theorem principal_variances_covariances_of_3_series_in_tenths :
    EachWithin (principalVariances (covariances_of_3_series_in_tenths.map (↑) : List ℝ))
    [((1388190226070741 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5918174168381147 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2566962402114581 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  principalVariances_three_within (by decide +kernel) rfl (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
