/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Hjorth

/-!
# Certified values of the parameters of Hjorth

Written by `tests/reference/generate/lean_hjorth.py` with the records of
`tests/reference/values/lean_hjorth.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def running_means_in_binary : List ℚ :=
  [(1 : ℚ), (3 : ℚ),
    (-1 : ℚ), (5 : ℚ),
    (-3 : ℚ), (7 : ℚ),
    (2 : ℚ), (4 : ℚ)]

theorem hjorth_activity_running_means_in_binary :
    hjorthActivity (running_means_in_binary.map (↑) : List ℝ) = ((147 / 16 : ℚ) : ℝ) :=
  eq_of_rat (hjorthActivity_cast _) (by decide +kernel)

theorem hjorth_mobility_running_means_in_binary :
    |hjorthMobility (running_means_in_binary.map (↑) : List ℝ) - ((8838683953709235 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_complexity_running_means_in_binary :
    |hjorthComplexity (running_means_in_binary.map (↑) : List ℝ) - ((37519869304193 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

def tenths_cycle_for_hjorth : List ℚ :=
  (List.replicate 125 [(3152519739159347 / 9007199254740992 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (5404319552844595 / 36028797018963968 : ℚ), (1 / 2 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (1 / 4 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ)]).flatten

theorem hjorth_activity_tenths_cycle_for_hjorth :
    |hjorthActivity (tenths_cycle_for_hjorth.map (↑) : List ℝ) - ((6279706730414735 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  within_of_rat (hjorthActivity_cast _) (by decide +kernel)

theorem hjorth_mobility_tenths_cycle_for_hjorth :
    |hjorthMobility (tenths_cycle_for_hjorth.map (↑) : List ℝ) - ((942986686257353 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  sqrt_within_of_rat (mobilityRatio_cast _) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem hjorth_complexity_tenths_cycle_for_hjorth :
    |hjorthComplexity (tenths_cycle_for_hjorth.map (↑) : List ℝ) - ((2394445116109041 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  hjorthComplexity_within_of_rat (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

end XtractSpec.Records
