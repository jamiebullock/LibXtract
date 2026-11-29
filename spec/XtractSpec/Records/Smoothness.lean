/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Tactic
import XtractSpec.Certificate
import XtractSpec.Smoothness

/-!
# Certified values of the smoothness of a spectrum and its irregularity

Written by `tests/reference/generate/lean_smoothness.py` with the records of
`tests/reference/values/lean_smoothness.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def five_amplitudes : List ℚ :=
  [(3602879701896397 / 4503599627370496 : ℚ), (6530219459687219 / 2251799813685248 : ℚ),
    (7656119366529843 / 4503599627370496 : ℚ), (2589569785738035 / 562949953421312 : ℚ),
    (7 / 2 : ℚ)]

set_option maxHeartbeats 0 in
theorem smoothness_five_amplitudes :
    |smoothness (five_amplitudes.map (↑) : List ℝ) - ((1882611390704333 / 140737488355328 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) := by
  have lower : (5775210875040741098333759 / 1250000000000000000000000 : ℝ) ≤ Real.log (1586111806568749596526208676213 / 1000000000000000000000000000000) + 6 * Real.log 2 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (793055903284374798263104338107 / 500000000000000000000000000000) + 6 * Real.log 2 ≤ (46201687000325928786670073 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact smoothness_within (below := 1586111806568749596526208676213 / 1000000000000000000000000000000) (above := 793055903284374798263104338107 / 500000000000000000000000000000) (e := 6) (lo := 5775210875040741098333759 / 1250000000000000000000000) (hi := 46201687000325928786670073 / 10000000000000000000000000) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel) (by decide +kernel)

def six_amplitudes_two_at_the_floor : List ℚ :=
  [(1 / 2 : ℚ), (0 : ℚ),
    (5404319552844595 / 4503599627370496 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (6490371073168535 / 649037107316853453566312041152512 : ℚ), (8106479329266893 / 9007199254740992 : ℚ)]

set_option maxHeartbeats 0 in
theorem smoothness_six_amplitudes_two_at_the_floor :
    |smoothness (six_amplitudes_two_at_the_floor.map (↑) : List ℝ) - ((5450530839484781 / 8796093022208 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) := by
  have lower : (133762985327144926069173917 / 625000000000000000000000 : ℝ) ≤ Real.log (1701388888888888966844363611797 / 1000000000000000000000000000000) + 308 * Real.log 2 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (850694444444444483422181805899 / 500000000000000000000000000000) + 308 * Real.log 2 ≤ (2140207765234318817106782673 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact smoothness_within (below := 1701388888888888966844363611797 / 1000000000000000000000000000000) (above := 850694444444444483422181805899 / 500000000000000000000000000000) (e := 308) (lo := 133762985327144926069173917 / 625000000000000000000000) (hi := 2140207765234318817106782673 / 10000000000000000000000000) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel) (by decide +kernel)

def amplitudes_cycle_of_16 : List ℚ :=
  [(3152519739159347 / 2251799813685248 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (2476979795053773 / 1125899906842624 : ℚ), (5854679515581645 / 9007199254740992 : ℚ)] ++
  (List.replicate 2 [(8106479329266893 / 9007199254740992 : ℚ), (8106479329266893 / 4503599627370496 : ℚ),
    (1 / 4 : ℚ), (6980579422424269 / 2251799813685248 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (2589569785738035 / 2251799813685248 : ℚ)]).flatten

set_option maxHeartbeats 0 in
theorem smoothness_amplitudes_cycle_of_16 :
    |smoothness (amplitudes_cycle_of_16.map (↑) : List ℝ) - ((7464026613242707 / 70368744177664 : ℚ) : ℝ)| ≤ ((1 / 140737488355328 : ℚ) : ℝ) := by
  have lower : (366353484367397701977839103 / 10000000000000000000000000 : ℝ) ≤ Real.log (903524427367522048730857324297 / 500000000000000000000000000000) + 52 * Real.log 2 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (361409770947008819492342929719 / 200000000000000000000000000000) + 52 * Real.log 2 ≤ (715534149155073636675467 / 19531250000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact smoothness_within (below := 903524427367522048730857324297 / 500000000000000000000000000000) (above := 361409770947008819492342929719 / 200000000000000000000000000000) (e := 52) (lo := 366353484367397701977839103 / 10000000000000000000000000) (hi := 715534149155073636675467 / 19531250000000000000000) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem irregularity_k_smoothness_of_11_48_decibels :
    |irregularityK ((3231332732638331 / 281474976710656 : ℚ) : ℝ) - ((4773553892110199 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) := by
  have lower : (105994188806195473177 / 100000000000000000000 : ℝ) ≤ Real.log (3231332732638331 / 281474976710656) * (Real.log 10)⁻¹ := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (3231332732638331 / 281474976710656) * (Real.log 10)⁻¹ ≤ (52997094403097736589 / 50000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact irregularityK_within (lo := 105994188806195473177 / 100000000000000000000) (hi := 52997094403097736589 / 50000000000000000000) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem irregularity_k_smoothness_of_0_3_decibels :
    |irregularityK ((5404319552844595 / 18014398509481984 : ℚ) : ℝ) - ((-2354836522404481 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) := by
  have lower : (-26143937264016878939 / 50000000000000000000 : ℝ) ≤ Real.log (5404319552844595 / 18014398509481984) * (Real.log 10)⁻¹ := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (5404319552844595 / 18014398509481984) * (Real.log 10)⁻¹ ≤ (-52287874528033757877 / 100000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact irregularityK_within (lo := -26143937264016878939 / 50000000000000000000) (hi := -52287874528033757877 / 100000000000000000000) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

end XtractSpec.Records
