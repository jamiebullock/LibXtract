/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.HarmonicProduct
import XtractSpec.Interval
import XtractSpec.LogarithmBounds
import XtractSpec.Records.Series.spectrum_512_bins_seed_4
import XtractSpec.Records.Series.flat_spectrum_512_bins
import XtractSpec.Records.Series.spectrum_2048_bins_seed_5
import XtractSpec.Records.Series.spectrum_512_bins_seed_4_times_65536
import XtractSpec.Records.Series.spectrum_512_bins_seed_4_over_65536

/-!
# Certified values of the fundamental of a spectrum by its harmonic product

Written by `tests/reference/generate/lean_harmonic_product.py` with the
records of `tests/reference/values/lean_harmonic_product.json`. Each list is
the series of that name in `tests/reference/series`, in the form it has there:
its prefix, then its cycle taken a number of times. Every value is the double
nearest the stored decimal. A series that other modules take too is in a
module of its name in `Series`. Each theorem is about the expected value of
one record.
-/

namespace XtractSpec.Records

theorem hps_logarithm_below_spectrum_512_bins_seed_4 :
    Between (Real.log ((3602879701896397 / 1125899906842624 : ℚ) : ℝ)) ((11631508098056809185793203 / 10000000000000000000000000 : ℚ), (2907877024514202296448301 / 2500000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 128000000000000007105427357601 / 40000000000000000000000000000) (above := 1600000000000000088817841970013 / 500000000000000000000000000000) (by decide +kernel)

theorem hps_logarithm_at_spectrum_512_bins_seed_4 :
    Between (Real.log ((5505650544460431 / 562949953421312 : ℚ) : ℝ)) ((2850424355058407376817573 / 1250000000000000000000000 : ℚ), (4560678968093451802908117 / 2000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 9779999999999999360511537815909 / 1000000000000000000000000000000) (above := 977999999999999936051153781591 / 100000000000000000000000000000) (by decide +kernel)

theorem hps_logarithm_above_spectrum_512_bins_seed_4 :
    Between (Real.log ((4368491638549381 / 2251799813685248 : ℚ) : ℝ)) ((6626879730752367360285351 / 10000000000000000000000000 : ℚ), (828359966344045920035669 / 1250000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 242499999999999993338661852249 / 125000000000000000000000000000) (above := 1939999999999999946709294817993 / 1000000000000000000000000000000) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem hps_spectrum_512_bins_seed_4 :
    |hps (spectrum_512_bins_seed_4.map (↑) : List ℝ) 3 - ((8952943652336379 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 70368744177664 : ℚ) : ℝ) :=
  hps_within (k := 6) (lower := 3602879701896397 / 1125899906842624) (centre := 5505650544460431 / 562949953421312) (upper := 4368491638549381 / 2251799813685248)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    hps_logarithm_below_spectrum_512_bins_seed_4 hps_logarithm_at_spectrum_512_bins_seed_4 hps_logarithm_above_spectrum_512_bins_seed_4 (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem hps_flat_spectrum_512_bins :
    hps (flat_spectrum_512_bins.map (↑) : List ℝ) 3 = ((11025 / 256 : ℚ) : ℝ) :=
  eq_of_rat (hps_of_bin (k := 1) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

def peaks_at_bins_4_8_and_12 : List ℚ :=
  [(5764607523034235 / 576460752303423488 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (5764607523034235 / 288230376151711744 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (1 : ℚ), (1 / 2 : ℚ),
    (5764607523034235 / 144115188075855872 : ℚ), (1 / 4 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (1080863910568919 / 36028797018963968 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (1 / 2 : ℚ), (5404319552844595 / 36028797018963968 : ℚ),
    (3458764513820541 / 288230376151711744 : ℚ), (5188146770730811 / 288230376151711744 : ℚ),
    (3170534137668829 / 288230376151711744 : ℚ), (1152921504606847 / 72057594037927936 : ℚ),
    (7493989779944505 / 576460752303423488 : ℚ), (5476377146882523 / 288230376151711744 : ℚ),
    (8070450532247929 / 576460752303423488 : ℚ), (1224979098644775 / 72057594037927936 : ℚ),
    (3314649325744685 / 288230376151711744 : ℚ), (5332261958806667 / 288230376151711744 : ℚ),
    (3602879701896397 / 288230376151711744 : ℚ), (1261007895663739 / 72057594037927936 : ℚ),
    (7782220156096217 / 576460752303423488 : ℚ), (1188950301625811 / 72057594037927936 : ℚ),
    (8358680908399641 / 576460752303423488 : ℚ), (1116892707587883 / 72057594037927936 : ℚ),
    (6052837899185947 / 576460752303423488 : ℚ), (5620492334958379 / 288230376151711744 : ℚ),
    (0 : ℚ), (11025 / 256 : ℚ),
    (11025 / 128 : ℚ), (33075 / 256 : ℚ),
    (11025 / 64 : ℚ), (55125 / 256 : ℚ),
    (33075 / 128 : ℚ), (77175 / 256 : ℚ),
    (11025 / 32 : ℚ), (99225 / 256 : ℚ),
    (55125 / 128 : ℚ), (121275 / 256 : ℚ),
    (33075 / 64 : ℚ), (143325 / 256 : ℚ),
    (77175 / 128 : ℚ), (165375 / 256 : ℚ),
    (11025 / 16 : ℚ), (187425 / 256 : ℚ),
    (99225 / 128 : ℚ), (209475 / 256 : ℚ),
    (55125 / 64 : ℚ), (231525 / 256 : ℚ),
    (121275 / 128 : ℚ), (253575 / 256 : ℚ),
    (33075 / 32 : ℚ), (275625 / 256 : ℚ),
    (143325 / 128 : ℚ), (297675 / 256 : ℚ),
    (77175 / 64 : ℚ), (319725 / 256 : ℚ),
    (165375 / 128 : ℚ), (341775 / 256 : ℚ)]

theorem hps_logarithm_below_peaks_at_bins_4_8_and_12 :
    Between (Real.log ((5404319552844595 / 18014398509481984 : ℚ) : ℝ)) ((-3009932010814840074075451 / 2500000000000000000000000 : ℚ), (-12039728043259360296301803 / 10000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 74999999999999997224442438437 / 250000000000000000000000000000) (above := 299999999999999988897769753749 / 1000000000000000000000000000000) (by decide +kernel)

theorem hps_logarithm_above_peaks_at_bins_4_8_and_12 :
    Between (Real.log ((1 / 2 : ℚ) : ℝ)) ((-3465735902799726547086161 / 5000000000000000000000000 : ℚ), (-6931471805599453094172321 / 10000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 1 / 2) (above := 1 / 2) (by decide +kernel)

theorem hps_peaks_at_bins_4_8_and_12 :
    |hps (peaks_at_bins_4_8_and_12.map (↑) : List ℝ) 3 - ((3132530368372265 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 70368744177664 : ℚ) : ℝ) :=
  hps_within (k := 4) (lower := 5404319552844595 / 18014398509481984) (centre := 1) (upper := 1 / 2)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    hps_logarithm_below_peaks_at_bins_4_8_and_12 between_log_one hps_logarithm_above_peaks_at_bins_4_8_and_12 (by decide +kernel) (by decide +kernel)

def eight_bins_falling_from_bin_1 : List ℚ :=
  [(3602879701896397 / 36028797018963968 : ℚ), (1 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (0 : ℚ), (5764607523034235 / 576460752303423488 : ℚ),
    (0 : ℚ), (11025 / 256 : ℚ),
    (11025 / 128 : ℚ), (33075 / 256 : ℚ),
    (11025 / 64 : ℚ), (55125 / 256 : ℚ),
    (33075 / 128 : ℚ), (77175 / 256 : ℚ)]

theorem hps_eight_bins_falling_from_bin_1 :
    hps (eight_bins_falling_from_bin_1.map (↑) : List ℝ) 3 = ((11025 / 256 : ℚ) : ℝ) :=
  eq_of_rat (hps_of_bin (k := 1) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem hps_logarithm_below_spectrum_2048_bins_seed_5 :
    Between (Real.log ((1975954336508805 / 562949953421312 : ℚ) : ℝ)) ((6278080187388871907365459 / 5000000000000000000000000 : ℚ), (12556160374777743814730919 / 10000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 3509999999999999786837179271969 / 1000000000000000000000000000000) (above := 350999999999999978683717927197 / 100000000000000000000000000000) (by decide +kernel)

theorem hps_logarithm_at_spectrum_2048_bins_seed_5 :
    Between (Real.log ((5612611035610481 / 562949953421312 : ℚ) : ℝ)) ((4599161167947494052692021 / 2000000000000000000000000 : ℚ), (11497902919868735131730053 / 5000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 997000000000000063948846218409 / 100000000000000000000000000000) (above := 9970000000000000639488462184091 / 1000000000000000000000000000000) (by decide +kernel)

theorem hps_logarithm_above_spectrum_2048_bins_seed_5 :
    Between (Real.log ((1452410879826985 / 1125899906842624 : ℚ) : ℝ)) ((2546422183735807743725209 / 10000000000000000000000000 : ℚ), (254642218373580774372521 / 1000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 258000000000000007105427357601 / 200000000000000000000000000000) (above := 645000000000000017763568394003 / 500000000000000000000000000000) (by decide +kernel)

set_option maxRecDepth 131072 in
set_option maxHeartbeats 0 in
theorem hps_spectrum_2048_bins_seed_5 :
    |hps (spectrum_2048_bins_seed_5.map (↑) : List ℝ) 3 - ((4515104090835927 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 35184372088832 : ℚ) : ℝ) :=
  hps_within (k := 24) (lower := 1975954336508805 / 562949953421312) (centre := 5612611035610481 / 562949953421312) (upper := 1452410879826985 / 1125899906842624)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    hps_logarithm_below_spectrum_2048_bins_seed_5 hps_logarithm_at_spectrum_2048_bins_seed_5 hps_logarithm_above_spectrum_2048_bins_seed_5 (by decide +kernel) (by decide +kernel)

theorem hps_logarithm_below_spectrum_512_bins_seed_4_times_65536 :
    Between (Real.log ((3602879701896397 / 17179869184 : ℚ) : ℝ)) ((122535056987648058692550343 / 10000000000000000000000000 : ℚ), (15316882123456007336568793 / 1250000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 400000000000000022204460492503 / 250000000000000000000000000000 * 2 ^ 17) (above := 1600000000000000088817841970013 / 1000000000000000000000000000000 * 2 ^ 17) (by decide +kernel)

theorem hps_logarithm_at_spectrum_512_bins_seed_4_times_65536 :
    Between (Real.log ((5505650544460431 / 8589934592 : ℚ) : ℝ)) ((33426735932514627130324431 / 2500000000000000000000000 : ℚ), (5348277749202340340851909 / 400000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 305624999999999980015985556747 / 250000000000000000000000000000 * 2 ^ 19) (above := 1222499999999999920063942226989 / 1000000000000000000000000000000 * 2 ^ 19) (by decide +kernel)

theorem hps_logarithm_above_spectrum_512_bins_seed_4_times_65536 :
    Between (Real.log ((4368491638549381 / 34359738368 : ℚ) : ℝ)) ((117530428620343616867042491 / 10000000000000000000000000 : ℚ), (29382607155085904216760623 / 2500000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 242499999999999993338661852249 / 125000000000000000000000000000 * 2 ^ 16) (above := 1939999999999999946709294817993 / 1000000000000000000000000000000 * 2 ^ 16) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem hps_spectrum_512_bins_seed_4_times_65536 :
    |hps (spectrum_512_bins_seed_4_times_65536.map (↑) : List ℝ) 3 - ((8952943652336379 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 70368744177664 : ℚ) : ℝ) :=
  hps_within (k := 6) (lower := 3602879701896397 / 17179869184) (centre := 5505650544460431 / 8589934592) (upper := 4368491638549381 / 34359738368)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    hps_logarithm_below_spectrum_512_bins_seed_4_times_65536 hps_logarithm_at_spectrum_512_bins_seed_4_times_65536 hps_logarithm_above_spectrum_512_bins_seed_4_times_65536 (by decide +kernel) (by decide +kernel)

theorem hps_logarithm_below_spectrum_512_bins_seed_4_over_65536 :
    Between (Real.log ((3602879701896397 / 73786976294838206464 : ℚ) : ℝ)) ((-3102251274735451260030123 / 312500000000000000000000 : ℚ), (-19854408158306888064192787 / 2000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 400000000000000022204460492503 / 250000000000000000000000000000 / 2 ^ 15) (above := 1600000000000000088817841970013 / 1000000000000000000000000000000 / 2 ^ 15) (by decide +kernel)

theorem hps_logarithm_at_spectrum_512_bins_seed_4_over_65536 :
    Between (Real.log ((5505650544460431 / 36893488147419103232 : ℚ) : ℝ)) ((-17620030809824798098443311 / 2000000000000000000000000 : ℚ), (-44050077024561995246108277 / 5000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 305624999999999980015985556747 / 250000000000000000000000000000 / 2 ^ 13) (above := 1222499999999999920063942226989 / 1000000000000000000000000000000 / 2 ^ 13) (by decide +kernel)

theorem hps_logarithm_above_spectrum_512_bins_seed_4_over_65536 :
    Between (Real.log ((4368491638549381 / 147573952589676412928 : ℚ) : ℝ)) ((-26069167289709720536617947 / 2500000000000000000000000 : ℚ), (-104276669158838882146471787 / 10000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 242499999999999993338661852249 / 125000000000000000000000000000 / 2 ^ 16) (above := 1939999999999999946709294817993 / 1000000000000000000000000000000 / 2 ^ 16) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem hps_spectrum_512_bins_seed_4_over_65536 :
    |hps (spectrum_512_bins_seed_4_over_65536.map (↑) : List ℝ) 3 - ((8952943652336379 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 70368744177664 : ℚ) : ℝ) :=
  hps_within (k := 6) (lower := 3602879701896397 / 73786976294838206464) (centre := 5505650544460431 / 36893488147419103232) (upper := 4368491638549381 / 147573952589676412928)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    hps_logarithm_below_spectrum_512_bins_seed_4_over_65536 hps_logarithm_at_spectrum_512_bins_seed_4_over_65536 hps_logarithm_above_spectrum_512_bins_seed_4_over_65536 (by decide +kernel) (by decide +kernel)

def a_peak_at_half_the_chosen_bin : List ℚ :=
  [(5764607523034235 / 576460752303423488 : ℚ), (3458764513820541 / 288230376151711744 : ℚ),
    (5764607523034235 / 288230376151711744 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (5404319552844595 / 36028797018963968 : ℚ),
    (1080863910568919 / 36028797018963968 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (1 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (3602879701896397 / 144115188075855872 : ℚ), (3170534137668829 / 288230376151711744 : ℚ),
    (5476377146882523 / 288230376151711744 : ℚ), (7493989779944505 / 576460752303423488 : ℚ),
    (1224979098644775 / 72057594037927936 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (3152519739159347 / 9007199254740992 : ℚ),
    (8070450532247929 / 576460752303423488 : ℚ), (1152921504606847 / 72057594037927936 : ℚ),
    (3314649325744685 / 288230376151711744 : ℚ), (5332261958806667 / 288230376151711744 : ℚ),
    (3602879701896397 / 288230376151711744 : ℚ), (1261007895663739 / 72057594037927936 : ℚ),
    (7782220156096217 / 576460752303423488 : ℚ), (1188950301625811 / 72057594037927936 : ℚ),
    (8358680908399641 / 576460752303423488 : ℚ), (1116892707587883 / 72057594037927936 : ℚ),
    (6052837899185947 / 576460752303423488 : ℚ), (5620492334958379 / 288230376151711744 : ℚ),
    (6456360425798343 / 576460752303423488 : ℚ), (5418731071652181 / 288230376151711744 : ℚ),
    (0 : ℚ), (11025 / 256 : ℚ),
    (11025 / 128 : ℚ), (33075 / 256 : ℚ),
    (11025 / 64 : ℚ), (55125 / 256 : ℚ),
    (33075 / 128 : ℚ), (77175 / 256 : ℚ),
    (11025 / 32 : ℚ), (99225 / 256 : ℚ),
    (55125 / 128 : ℚ), (121275 / 256 : ℚ),
    (33075 / 64 : ℚ), (143325 / 256 : ℚ),
    (77175 / 128 : ℚ), (165375 / 256 : ℚ),
    (11025 / 16 : ℚ), (187425 / 256 : ℚ),
    (99225 / 128 : ℚ), (209475 / 256 : ℚ),
    (55125 / 64 : ℚ), (231525 / 256 : ℚ),
    (121275 / 128 : ℚ), (253575 / 256 : ℚ),
    (33075 / 32 : ℚ), (275625 / 256 : ℚ),
    (143325 / 128 : ℚ), (297675 / 256 : ℚ),
    (77175 / 64 : ℚ), (319725 / 256 : ℚ),
    (165375 / 128 : ℚ), (341775 / 256 : ℚ)]

theorem hps_logarithm_below_a_peak_at_half_the_chosen_bin :
    Between (Real.log ((3602879701896397 / 36028797018963968 : ℚ) : ℝ)) ((-23025850929940456285068403 / 10000000000000000000000000 : ℚ), (-11512925464970228142534201 / 5000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 160000000000000008881784197 / 1600000000000000000000000000) (above := 50000000000000002775557561563 / 500000000000000000000000000000) (by decide +kernel)

theorem hps_logarithm_at_a_peak_at_half_the_chosen_bin :
    Between (Real.log ((5404319552844595 / 18014398509481984 : ℚ) : ℝ)) ((-3009932010814840074075451 / 2500000000000000000000000 : ℚ), (-12039728043259360296301803 / 10000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 74999999999999997224442438437 / 250000000000000000000000000000) (above := 299999999999999988897769753749 / 1000000000000000000000000000000) (by decide +kernel)

theorem hps_logarithm_above_a_peak_at_half_the_chosen_bin :
    Between (Real.log ((5404319552844595 / 36028797018963968 : ℚ) : ℝ)) ((-151769598790870507123793 / 80000000000000000000000 : ℚ), (-4742799962214703347618531 / 2500000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 74999999999999997224442438437 / 500000000000000000000000000000) (above := 239999999999999991118215803 / 1600000000000000000000000000) (by decide +kernel)

theorem hps_a_peak_at_half_the_chosen_bin :
    |hps (a_peak_at_half_the_chosen_bin.map (↑) : List ℝ) 2 - ((6232505768291021 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 70368744177664 : ℚ) : ℝ) :=
  hps_within (k := 4) (lower := 3602879701896397 / 36028797018963968) (centre := 5404319552844595 / 18014398509481984) (upper := 5404319552844595 / 36028797018963968)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    hps_logarithm_below_a_peak_at_half_the_chosen_bin hps_logarithm_at_a_peak_at_half_the_chosen_bin hps_logarithm_above_a_peak_at_half_the_chosen_bin (by decide +kernel) (by decide +kernel)

def a_peak_with_equal_neighbours : List ℚ :=
  [(3602879701896397 / 36028797018963968 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (1 / 2 : ℚ), (1 : ℚ),
    (1 / 2 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (0 : ℚ), (11025 / 256 : ℚ),
    (11025 / 128 : ℚ), (33075 / 256 : ℚ),
    (11025 / 64 : ℚ), (55125 / 256 : ℚ),
    (33075 / 128 : ℚ), (77175 / 256 : ℚ)]

theorem hps_a_peak_with_equal_neighbours :
    hps (a_peak_with_equal_neighbours.map (↑) : List ℝ) 2 = ((33075 / 256 : ℚ) : ℝ) :=
  eq_of_rat (hps_of_equal_neighbours (k := 3) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem hps_spectrum_512_bins_seed_4_of_5_harmonics :
    hps (spectrum_512_bins_seed_4.map (↑) : List ℝ) 5 = ((143325 / 256 : ℚ) : ℝ) :=
  eq_of_rat (hps_of_bin (k := 13) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem hps_spectrum_512_bins_seed_4_of_16_harmonics :
    hps (spectrum_512_bins_seed_4.map (↑) : List ℝ) 16 = ((143325 / 256 : ℚ) : ℝ) :=
  eq_of_rat (hps_of_bin (k := 13) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

def seven_bins_with_two_candidates : List ℚ :=
  [(3602879701896397 / 36028797018963968 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (1 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (1 / 2 : ℚ), (0 : ℚ),
    (11025 / 256 : ℚ), (11025 / 128 : ℚ),
    (33075 / 256 : ℚ), (11025 / 64 : ℚ),
    (55125 / 256 : ℚ), (33075 / 128 : ℚ)]

theorem hps_logarithm_below_seven_bins_with_two_candidates :
    Between (Real.log ((3602879701896397 / 9007199254740992 : ℚ) : ℝ)) ((-114536341484269376209047 / 125000000000000000000000 : ℚ), (-9162907318741550096723759 / 10000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 400000000000000022204460492503 / 1000000000000000000000000000000) (above := 50000000000000002775557561563 / 125000000000000000000000000000) (by decide +kernel)

theorem hps_logarithm_above_seven_bins_with_two_candidates :
    Between (Real.log ((5404319552844595 / 18014398509481984 : ℚ) : ℝ)) ((-3009932010814840074075451 / 2500000000000000000000000 : ℚ), (-12039728043259360296301803 / 10000000000000000000000000 : ℚ)) :=
  between_log_of_bounds (below := 74999999999999997224442438437 / 250000000000000000000000000000) (above := 299999999999999988897769753749 / 1000000000000000000000000000000) (by decide +kernel)

theorem hps_seven_bins_with_two_candidates :
    |hps (seven_bins_with_two_candidates.map (↑) : List ℝ) 3 - ((5855463395677359 / 70368744177664 : ℚ) : ℝ)| ≤ ((1 / 140737488355328 : ℚ) : ℝ) :=
  hps_within (k := 2) (lower := 3602879701896397 / 9007199254740992) (centre := 1) (upper := 5404319552844595 / 18014398509481984)
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    hps_logarithm_below_seven_bins_with_two_candidates between_log_one hps_logarithm_above_seven_bins_with_two_candidates (by decide +kernel) (by decide +kernel)

def eight_bins_one_at_the_least_magnitude : List ℚ :=
  [(0 : ℚ), (1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (11025 / 256 : ℚ),
    (11025 / 128 : ℚ), (33075 / 256 : ℚ),
    (11025 / 64 : ℚ), (55125 / 256 : ℚ),
    (33075 / 128 : ℚ), (77175 / 256 : ℚ)]

theorem hps_eight_bins_one_at_the_least_magnitude :
    hps (eight_bins_one_at_the_least_magnitude.map (↑) : List ℝ) 3 = ((11025 / 256 : ℚ) : ℝ) :=
  eq_of_rat (hps_of_bin (k := 1) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

end XtractSpec.Records
