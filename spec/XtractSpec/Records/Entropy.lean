/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Tactic
import XtractSpec.Certificate
import XtractSpec.Entropy

/-!
# Certified values of the sample entropy

Written by `tests/reference/generate/lean_entropy.py` with the records of
`tests/reference/values/lean_entropy.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def twenty_tenths_for_templates : List ℚ :=
  [(5404319552844595 / 18014398509481984 : ℚ), (1 / 2 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (1 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (1 / 2 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (2476979795053773 / 2251799813685248 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (1 / 2 : ℚ), (1 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (5404319552844595 / 9007199254740992 : ℚ)]

set_option maxHeartbeats 0 in
theorem sample_entropy_twenty_tenths_for_templates :
    |sampleEntropy 2 ((1 / 4 : ℚ) : ℝ) (twenty_tenths_for_templates.map (↑) : List ℝ) - ((8104892867965235 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) := by
  have lower : (1124779834266902809 / 10000000000000000000 : ℝ) ≤ -Real.log (42 / 47) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : -Real.log (42 / 47) ≤ (11247798342669028091 / 100000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact sampleEntropy_within (longer := 42) (shorter := 47) (q := 42 / 47) (lo := 1124779834266902809 / 10000000000000000000) (hi := 11247798342669028091 / 100000000000000000000) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

def twelve_quarters_for_templates : List ℚ :=
  [(5 / 4 : ℚ), (1 / 2 : ℚ),
    (2 : ℚ), (7 / 4 : ℚ),
    (3 / 4 : ℚ), (3 / 2 : ℚ),
    (9 / 4 : ℚ), (1 : ℚ),
    (1 / 2 : ℚ), (7 / 4 : ℚ),
    (5 / 4 : ℚ), (2 : ℚ)]

set_option maxHeartbeats 0 in
theorem sample_entropy_twelve_quarters_for_templates :
    |sampleEntropy 1 ((1 / 2 : ℚ) : ℝ) (twelve_quarters_for_templates.map (↑) : List ℝ) - ((1826052509787667 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) := by
  have lower : (16218604324326575279 / 20000000000000000000 : ℝ) ≤ -Real.log (4 / 9) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : -Real.log (4 / 9) ≤ (20273255405408219099 / 25000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact sampleEntropy_within (longer := 12) (shorter := 27) (q := 4 / 9) (lo := 16218604324326575279 / 20000000000000000000) (hi := 20273255405408219099 / 25000000000000000000) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

end XtractSpec.Records
