/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Tactic
import XtractSpec.Certificate
import XtractSpec.Contrast
import XtractSpec.Interval

/-!
# Certified values of the contrast of a spectrum

Written by `tests/reference/generate/lean_contrast.py` with the records of
`tests/reference/values/lean_contrast.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def twelve_bins_100_hz_apart : List ℚ :=
  [(8106479329266893 / 9007199254740992 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (3602879701896397 / 2251799813685248 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (5 / 2 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (2476979795053773 / 2251799813685248 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (3602879701896397 / 1125899906842624 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (4278419646001971 / 2251799813685248 : ℚ), (1 / 2 : ℚ),
    (0 : ℚ), (100 : ℚ),
    (200 : ℚ), (300 : ℚ),
    (400 : ℚ), (500 : ℚ),
    (600 : ℚ), (700 : ℚ),
    (800 : ℚ), (900 : ℚ),
    (1000 : ℚ), (1100 : ℚ)]

set_option maxHeartbeats 0 in
theorem spectral_contrast_ratio_0_twelve_bins_100_hz_apart :
    Between (Real.log ((8106479329266893 / 3602879701896397 : ℚ) : ℝ)) ((8109302162163287331164977 / 10000000000000000000000000 : ℚ), (4054651081081643665582489 / 5000000000000000000000000 : ℚ)) := by
  have lower : (8109302162163287331164977 / 10000000000000000000000000 : ℝ) ≤ Real.log (2249999999999999930611060960927 / 1000000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (70312499999999997831595655029 / 31250000000000000000000000000) ≤ (4054651081081643665582489 / 5000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 2249999999999999930611060960927 / 1000000000000000000000000000000) (above := 70312499999999997831595655029 / 31250000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem spectral_contrast_ratio_1_twelve_bins_100_hz_apart :
    Between (Real.log ((7205759403792794 / 3152519739159347 : ℚ) : ℝ)) ((4133392865922340257580213 / 5000000000000000000000000 : ℚ), (8266785731844680515160427 / 10000000000000000000000000 : ℚ)) := by
  have lower : (4133392865922340257580213 / 5000000000000000000000000 : ℝ) ≤ Real.log (114285714285714299308853362757 / 50000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (2285714285714285986177067255141 / 1000000000000000000000000000000) ≤ (8266785731844680515160427 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 114285714285714299308853362757 / 50000000000000000000000000000) (above := 2285714285714285986177067255141 / 1000000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem spectral_contrast_ratio_2_twelve_bins_100_hz_apart :
    Between (Real.log ((102682071504047312 / 14411518807585587 : ℚ) : ℝ)) ((19636097261547142681945191 / 10000000000000000000000000 : ℚ), (2454512157693392835243149 / 1250000000000000000000000 : ℚ)) := by
  have lower : (19636097261547142681945191 / 10000000000000000000000000 : ℝ) ≤ Real.log (7125000000000000320923843055709 / 1000000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (712500000000000032092384305571 / 100000000000000000000000000000) ≤ (2454512157693392835243149 / 1250000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 7125000000000000320923843055709 / 1000000000000000000000000000000) (above := 712500000000000032092384305571 / 100000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem spectral_contrast_twelve_bins_100_hz_apart :
    EachWithin (spectralContrast (twelve_bins_100_hz_apart.map (↑) : List ℝ) 2 ((200 : ℚ) : ℝ) ((5404319552844595 / 18014398509481984 : ℚ) : ℝ))
    [((1826052509787667 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((7446058628297487 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8843312031011453 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  spectralContrast_within
    (ratios := [(8106479329266893 / 3602879701896397 : ℚ), (7205759403792794 / 3152519739159347 : ℚ), (102682071504047312 / 14411518807585587 : ℚ)])
    (by decide +kernel)
    (.cons spectral_contrast_ratio_0_twelve_bins_100_hz_apart (.cons spectral_contrast_ratio_1_twelve_bins_100_hz_apart (.cons spectral_contrast_ratio_2_twelve_bins_100_hz_apart .nil)))
    (by decide +kernel)

def twenty_four_bins_after_an_empty_element : List ℚ :=
  [(0 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (5854679515581645 / 4503599627370496 : ℚ), (4728779608739021 / 2251799813685248 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (8106479329266893 / 4503599627370496 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (3715469692580659 / 1125899906842624 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (5404319552844595 / 4503599627370496 : ℚ),
    (3039929748475085 / 1125899906842624 : ℚ), (1 / 2 : ℚ),
    (3 / 2 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (2476979795053773 / 1125899906842624 : ℚ), (3152519739159347 / 9007199254740992 : ℚ),
    (4728779608739021 / 4503599627370496 : ℚ), (6530219459687219 / 2251799813685248 : ℚ),
    (5854679515581645 / 9007199254740992 : ℚ), (6530219459687219 / 4503599627370496 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (8106479329266893 / 2251799813685248 : ℚ),
    (2476979795053773 / 4503599627370496 : ℚ), (7 / 4 : ℚ),
    (5404319552844595 / 2251799813685248 : ℚ), (-1 : ℚ),
    (0 : ℚ), (150 : ℚ),
    (300 : ℚ), (450 : ℚ),
    (600 : ℚ), (750 : ℚ),
    (900 : ℚ), (1050 : ℚ),
    (1200 : ℚ), (1350 : ℚ),
    (1500 : ℚ), (1650 : ℚ),
    (1800 : ℚ), (1950 : ℚ),
    (2100 : ℚ), (2250 : ℚ),
    (2400 : ℚ), (2550 : ℚ),
    (2700 : ℚ), (2850 : ℚ),
    (3000 : ℚ), (3150 : ℚ),
    (3300 : ℚ), (3450 : ℚ)]

set_option maxHeartbeats 0 in
theorem spectral_contrast_ratio_0_twenty_four_bins_after_an_empty_element :
    Between (Real.log ((5854679515581645 / 3152519739159347 : ℚ) : ℝ)) ((1547598021015558821375397 / 2500000000000000000000000 : ℚ), (6190392084062235285501589 / 10000000000000000000000000 : ℚ)) := by
  have lower : (1547598021015558821375397 / 2500000000000000000000000 : ℝ) ≤ Real.log (46428571428571433102951120919 / 25000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (1857142857142857324118044836761 / 1000000000000000000000000000000) ≤ (6190392084062235285501589 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 46428571428571433102951120919 / 25000000000000000000000000000) (above := 1857142857142857324118044836761 / 1000000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem spectral_contrast_ratio_2_twenty_four_bins_after_an_empty_element :
    Between (Real.log ((16212958658533786 / 3602879701896397 : ℚ) : ℝ)) ((7520386983881370212668649 / 5000000000000000000000000 : ℚ), (15040773967762740425337299 / 10000000000000000000000000 : ℚ)) := by
  have lower : (7520386983881370212668649 / 5000000000000000000000000 : ℝ) ≤ Real.log (899999999999999972244424384371 / 200000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (70312499999999997831595655029 / 15625000000000000000000000000) ≤ (15040773967762740425337299 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 899999999999999972244424384371 / 200000000000000000000000000000) (above := 70312499999999997831595655029 / 15625000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem spectral_contrast_ratio_3_twenty_four_bins_after_an_empty_element :
    Between (Real.log ((3715469692580659 / 562949953421312 : ℚ) : ℝ)) ((18870696490323798070274343 / 10000000000000000000000000 : ℚ), (2358837061290474758784293 / 1250000000000000000000000 : ℚ)) := by
  have lower : (18870696490323798070274343 / 10000000000000000000000000 : ℝ) ≤ Real.log (6599999999999999644728632119949 / 1000000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (131999999999999992894572642399 / 20000000000000000000000000000) ≤ (2358837061290474758784293 / 1250000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 6599999999999999644728632119949 / 1000000000000000000000000000000) (above := 131999999999999992894572642399 / 20000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem spectral_contrast_ratio_4_twenty_four_bins_after_an_empty_element :
    Between (Real.log ((32425917317067572 / 3152519739159347 : ℚ) : ℝ)) ((932302387984296837619909 / 400000000000000000000000 : ℚ), (11653779849803710470248863 / 5000000000000000000000000 : ℚ)) := by
  have lower : (932302387984296837619909 / 400000000000000000000000 : ℝ) ≤ Real.log (10285714285714286620590224183801 / 1000000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (5142857142857143310295112091901 / 500000000000000000000000000000) ≤ (11653779849803710470248863 / 5000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 10285714285714286620590224183801 / 1000000000000000000000000000000) (above := 5142857142857143310295112091901 / 500000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem spectral_contrast_ratio_5_twenty_four_bins_after_an_empty_element :
    Between (Real.log ((5404319552844595 / 3940649673949184 : ℚ) : ℝ)) ((1579264747092386061753137 / 5000000000000000000000000 : ℚ), (126341179767390884940251 / 400000000000000000000000 : ℚ)) := by
  have lower : (1579264747092386061753137 / 5000000000000000000000000 : ℝ) ≤ Real.log (274285714285714275563675203427 / 200000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (85714285714285711113648501071 / 62500000000000000000000000000) ≤ (126341179767390884940251 / 400000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 274285714285714275563675203427 / 200000000000000000000000000000) (above := 85714285714285711113648501071 / 62500000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem spectral_contrast_twenty_four_bins_after_an_empty_element :
    EachWithin (spectralContrast (twenty_four_bins_after_an_empty_element.map (↑) : List ℝ) 5 ((200 : ℚ) : ℝ) ((5764607523034235 / 288230376151711744 : ℚ) : ℝ))
    [((2787904748305995 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((6773762403658013 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4249303084102199 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5248395858903379 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((711237612652463 / 2251799813685248 : ℚ), (1 / 36028797018963968 : ℚ))] :=
  spectralContrast_within
    (ratios := [(5854679515581645 / 3152519739159347 : ℚ), (1 : ℚ), (16212958658533786 / 3602879701896397 : ℚ), (3715469692580659 / 562949953421312 : ℚ), (32425917317067572 / 3152519739159347 : ℚ), (5404319552844595 / 3940649673949184 : ℚ)])
    (by decide +kernel)
    (.cons spectral_contrast_ratio_0_twenty_four_bins_after_an_empty_element (.cons between_log_one (.cons spectral_contrast_ratio_2_twenty_four_bins_after_an_empty_element (.cons spectral_contrast_ratio_3_twenty_four_bins_after_an_empty_element (.cons spectral_contrast_ratio_4_twenty_four_bins_after_an_empty_element (.cons spectral_contrast_ratio_5_twenty_four_bins_after_an_empty_element .nil))))))
    (by decide +kernel)

end XtractSpec.Records
