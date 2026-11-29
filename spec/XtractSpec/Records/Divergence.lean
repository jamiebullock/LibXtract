/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Tactic
import XtractSpec.Certificate
import XtractSpec.Divergence
import XtractSpec.Interval

/-!
# Certified values of the modified Kullback-Leibler divergence and the Itakura-Saito divergence of two frames

Written by `tests/reference/generate/lean_divergence.py` with the records of
`tests/reference/values/lean_divergence.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def two_frames_of_8_with_a_rise_from_below_0 : List ℚ :=
  [(5404319552844595 / 9007199254740992 : ℚ), (-3602879701896397 / 9007199254740992 : ℚ),
    (2589569785738035 / 1125899906842624 : ℚ), (5404319552844595 / 36028797018963968 : ℚ),
    (2476979795053773 / 2251799813685248 : ℚ), (8106479329266893 / 9007199254740992 : ℚ),
    (8106479329266893 / 18014398509481984 : ℚ), (3602879701896397 / 1125899906842624 : ℚ),
    (1 / 2 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (-3602879701896397 / 18014398509481984 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (2476979795053773 / 2251799813685248 : ℚ), (3039929748475085 / 1125899906842624 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (3602879701896397 / 2251799813685248 : ℚ)]

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_0_two_frames_of_8_with_a_rise_from_below_0 :
    Between (Real.log ((5194607853523092499853 / 2361187963801305476493 : ℚ) : ℝ)) ((1971140673641915036569373 / 2500000000000000000000000 : ℚ), (7884562694567660146277493 / 10000000000000000000000000 : ℚ)) := by
  have lower : (1971140673641915036569373 / 2500000000000000000000000 : ℝ) ≤ Real.log (549999400001199986497823909179 / 250000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (2199997600004799945991295636717 / 1000000000000000000000000000000) ≤ (7884562694567660146277493 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 549999400001199986497823909179 / 250000000000000000000000000000) (above := 2199997600004799945991295636717 / 1000000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_1_two_frames_of_8_with_a_rise_from_below_0 :
    Between (Real.log ((2172289526593333204457 / 944473296573929 : ℚ) : ℝ)) ((36621050289204730641592161 / 2500000000000000000000000 : ℚ), (29296840231363784513273729 / 2000000000000000000000000 : ℚ)) := by
  have lower : (36621050289204730641592161 / 2500000000000000000000000 : ℝ) ≤ Real.log (109672594070434566805060332319 / 100000000000000000000000000000) + 21 * Real.log 2 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (1096725940704345668050603323191 / 1000000000000000000000000000000) + 21 * Real.log 2 ≤ (29296840231363784513273729 / 2000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log_scaled (e := 21) (below := 109672594070434566805060332319 / 100000000000000000000000000000) (above := 1096725940704345668050603323191 / 1000000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_2_two_frames_of_8_with_a_rise_from_below_0 :
    Between (Real.log ((425013927931564627433 / 283342933445475276265 : ℚ) : ℝ)) ((4054639970001396819323223 / 10000000000000000000000000 : ℚ), (506829996250174602415403 / 1250000000000000000000000 : ℚ)) := by
  have lower : (4054639970001396819323223 / 10000000000000000000000000 : ℝ) ≤ Real.log (187499791667361108796305729903 / 125000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (59999933333555554814817833569 / 40000000000000000000000000000) ≤ (506829996250174602415403 / 1250000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 187499791667361108796305729903 / 125000000000000000000000000000) (above := 59999933333555554814817833569 / 40000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_3_two_frames_of_8_with_a_rise_from_below_0 :
    Between (Real.log ((10389210984679703178637 / 5194607853523093024141 : ℚ) : ℝ)) ((277258690405920272439593 / 400000000000000000000000 : ℚ), (3465733630074003405494913 / 5000000000000000000000000 : ℚ)) := by
  have lower : (277258690405920272439593 / 400000000000000000000000 : ℝ) ≤ Real.log (499999772727479338655175312401 / 250000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (399999818181983470924140249921 / 200000000000000000000000000000) ≤ (3465733630074003405494913 / 5000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 499999772727479338655175312401 / 250000000000000000000000000000) (above := 399999818181983470924140249921 / 200000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_4_two_frames_of_8_with_a_rise_from_below_0 :
    Between (Real.log ((17000524060697206582669 / 12750394226114525785485 : ℚ) : ℝ)) ((1438409899296091657078583 / 5000000000000000000000000 : ℚ), (2876819798592183314157167 / 10000000000000000000000000 : ℚ)) := by
  have lower : (1438409899296091657078583 / 5000000000000000000000000 : ℝ) ≤ Real.log (333333302469147230222563145357 / 250000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (1333333209876588920890252581429 / 1000000000000000000000000000000) ≤ (2876819798592183314157167 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 333333302469147230222563145357 / 250000000000000000000000000000) (above := 1333333209876588920890252581429 / 1000000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_5_two_frames_of_8_with_a_rise_from_below_0 :
    Between (Real.log ((2361187963801305542029 / 236123046509965143437 : ℚ) : ℝ)) ((5756417732980107480760701 / 2500000000000000000000000 : ℚ), (4605134186384085984608561 / 2000000000000000000000000 : ℚ)) := by
  have lower : (5756417732980107480760701 / 2500000000000000000000000 : ℝ) ≤ Real.log (999982000359992772390790267001 / 100000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (9999820003599927723907902670011 / 1000000000000000000000000000000) ≤ (4605134186384085984608561 / 2000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 999982000359992772390790267001 / 100000000000000000000000000000) (above := 9999820003599927723907902670011 / 1000000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_6_two_frames_of_8_with_a_rise_from_below_0 :
    Between (Real.log ((22667363840140781153677 / 7555791094957915630989 : ℚ) : ℝ)) ((2197223744003233271522731 / 2000000000000000000000000 : ℚ), (1373264840002020794701707 / 1250000000000000000000000 : ℚ)) := by
  have lower : (2197223744003233271522731 / 2000000000000000000000000 : ℝ) ≤ Real.log (2999998750000781249511845008817 / 1000000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (1499999375000390624755922504409 / 500000000000000000000000000000) ≤ (1373264840002020794701707 / 1250000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 2999998750000781249511845008817 / 1000000000000000000000000000000) (above := 1499999375000390624755922504409 / 500000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

theorem modified_kullback_leibler_two_frames_of_8_with_a_rise_from_below_0 :
    |modifiedKullbackLeibler ((4722366482869645 / 4722366482869645213696 : ℚ) : ℝ) (two_frames_of_8_with_a_rise_from_below_0.map (↑) : List ℝ) - ((2846323948632247 / 140737488355328 : ℚ) : ℝ)| ≤ ((1 / 562949953421312 : ℚ) : ℝ) :=
  modifiedKullbackLeibler_within
    (ratios := [5194607853523092499853 / 2361187963801305476493, 2172289526593333204457 / 944473296573929, 425013927931564627433 / 283342933445475276265, 10389210984679703178637 / 5194607853523093024141, 17000524060697206582669 / 12750394226114525785485, 2361187963801305542029 / 236123046509965143437, 22667363840140781153677 / 7555791094957915630989])
    (bounds := [((1971140673641915036569373 / 2500000000000000000000000 : ℚ), (7884562694567660146277493 / 10000000000000000000000000 : ℚ)), ((36621050289204730641592161 / 2500000000000000000000000 : ℚ), (29296840231363784513273729 / 2000000000000000000000000 : ℚ)), ((4054639970001396819323223 / 10000000000000000000000000 : ℚ), (506829996250174602415403 / 1250000000000000000000000 : ℚ)), ((277258690405920272439593 / 400000000000000000000000 : ℚ), (3465733630074003405494913 / 5000000000000000000000000 : ℚ)), ((1438409899296091657078583 / 5000000000000000000000000 : ℚ), (2876819798592183314157167 / 10000000000000000000000000 : ℚ)), ((5756417732980107480760701 / 2500000000000000000000000 : ℚ), (4605134186384085984608561 / 2000000000000000000000000 : ℚ)), ((2197223744003233271522731 / 2000000000000000000000000 : ℚ), (1373264840002020794701707 / 1250000000000000000000000 : ℚ))])
    (by decide +kernel)
    (.cons modified_kullback_leibler_0_two_frames_of_8_with_a_rise_from_below_0 (.cons modified_kullback_leibler_1_two_frames_of_8_with_a_rise_from_below_0 (.cons modified_kullback_leibler_2_two_frames_of_8_with_a_rise_from_below_0 (.cons modified_kullback_leibler_3_two_frames_of_8_with_a_rise_from_below_0 (.cons modified_kullback_leibler_4_two_frames_of_8_with_a_rise_from_below_0 (.cons modified_kullback_leibler_5_two_frames_of_8_with_a_rise_from_below_0 (.cons modified_kullback_leibler_6_two_frames_of_8_with_a_rise_from_below_0 .nil)))))))
    (by decide +kernel)

def two_frames_of_6_above_0 : List ℚ :=
  [(5404319552844595 / 4503599627370496 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (5 / 2 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (6980579422424269 / 2251799813685248 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (3602879701896397 / 4503599627370496 : ℚ),
    (5 / 2 : ℚ), (3152519739159347 / 9007199254740992 : ℚ),
    (8106479329266893 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ)]

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_0_two_frames_of_6_above_0 :
    Between (Real.log ((3 : ℚ) : ℝ)) ((2746530721670274228488113 / 2500000000000000000000000 : ℚ), (10986122886681096913952453 / 10000000000000000000000000 : ℚ)) := by
  have lower : (2746530721670274228488113 / 2500000000000000000000000 : ℝ) ≤ Real.log (3) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (3) ≤ (10986122886681096913952453 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 3) (above := 3) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_1_two_frames_of_6_above_0 :
    Between (Real.log ((3 / 2 : ℚ) : ℝ)) ((4054651081081643819780131 / 10000000000000000000000000 : ℚ), (1013662770270410954945033 / 2500000000000000000000000 : ℚ)) := by
  have lower : (4054651081081643819780131 / 10000000000000000000000000 : ℝ) ≤ Real.log (3 / 2) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (3 / 2) ≤ (1013662770270410954945033 / 2500000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 3 / 2) (above := 3 / 2) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_2_two_frames_of_6_above_0 :
    Between (Real.log ((2 : ℚ) : ℝ)) ((6931471805599453094172321 / 10000000000000000000000000 : ℚ), (3465735902799726547086161 / 5000000000000000000000000 : ℚ)) := by
  have lower : (6931471805599453094172321 / 10000000000000000000000000 : ℝ) ≤ Real.log (2) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (2) ≤ (3465735902799726547086161 / 5000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 2) (above := 2) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_3_two_frames_of_6_above_0 :
    Between (Real.log ((3 : ℚ) : ℝ)) ((2746530721670274228488113 / 2500000000000000000000000 : ℚ), (10986122886681096913952453 / 10000000000000000000000000 : ℚ)) := by
  have lower : (2746530721670274228488113 / 2500000000000000000000000 : ℝ) ≤ Real.log (3) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (3) ≤ (10986122886681096913952453 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 3) (above := 3) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_4_two_frames_of_6_above_0 :
    Between (Real.log ((3 / 2 : ℚ) : ℝ)) ((4054651081081643819780131 / 10000000000000000000000000 : ℚ), (1013662770270410954945033 / 2500000000000000000000000 : ℚ)) := by
  have lower : (4054651081081643819780131 / 10000000000000000000000000 : ℝ) ≤ Real.log (3 / 2) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (3 / 2) ≤ (1013662770270410954945033 / 2500000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 3 / 2) (above := 3 / 2) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem modified_kullback_leibler_5_two_frames_of_6_above_0 :
    Between (Real.log ((59447515081290549 / 3602879701896397 : ℚ) : ℝ)) ((3504200476133168626009519 / 1250000000000000000000000 : ℚ), (28033603809065349008076153 / 10000000000000000000000000 : ℚ)) := by
  have lower : (3504200476133168626009519 / 1250000000000000000000000 : ℝ) ≤ Real.log (8249999999999999791833182882783 / 500000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (16499999999999999583666365765567 / 1000000000000000000000000000000) ≤ (28033603809065349008076153 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 8249999999999999791833182882783 / 500000000000000000000000000000) (above := 16499999999999999583666365765567 / 1000000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

theorem modified_kullback_leibler_two_frames_of_6_above_0 :
    |modifiedKullbackLeibler ((0 : ℚ) : ℝ) (two_frames_of_6_above_0.map (↑) : List ℝ) - ((7323598739558647 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  modifiedKullbackLeibler_within
    (ratios := [3, 3 / 2, 2, 3, 3 / 2, 59447515081290549 / 3602879701896397])
    (bounds := [((2746530721670274228488113 / 2500000000000000000000000 : ℚ), (10986122886681096913952453 / 10000000000000000000000000 : ℚ)), ((4054651081081643819780131 / 10000000000000000000000000 : ℚ), (1013662770270410954945033 / 2500000000000000000000000 : ℚ)), ((6931471805599453094172321 / 10000000000000000000000000 : ℚ), (3465735902799726547086161 / 5000000000000000000000000 : ℚ)), ((2746530721670274228488113 / 2500000000000000000000000 : ℚ), (10986122886681096913952453 / 10000000000000000000000000 : ℚ)), ((4054651081081643819780131 / 10000000000000000000000000 : ℚ), (1013662770270410954945033 / 2500000000000000000000000 : ℚ)), ((3504200476133168626009519 / 1250000000000000000000000 : ℚ), (28033603809065349008076153 / 10000000000000000000000000 : ℚ))])
    (by decide +kernel)
    (.cons modified_kullback_leibler_0_two_frames_of_6_above_0 (.cons modified_kullback_leibler_1_two_frames_of_6_above_0 (.cons modified_kullback_leibler_2_two_frames_of_6_above_0 (.cons modified_kullback_leibler_3_two_frames_of_6_above_0 (.cons modified_kullback_leibler_4_two_frames_of_6_above_0 (.cons modified_kullback_leibler_5_two_frames_of_6_above_0 .nil))))))
    (by decide +kernel)

set_option maxHeartbeats 0 in
theorem itakura_saito_0_two_frames_of_6_above_0 :
    Between (Real.log ((2 : ℚ) : ℝ)) ((6931471805599453094172321 / 10000000000000000000000000 : ℚ), (3465735902799726547086161 / 5000000000000000000000000 : ℚ)) := by
  have lower : (6931471805599453094172321 / 10000000000000000000000000 : ℝ) ≤ Real.log (2) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (2) ≤ (3465735902799726547086161 / 5000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 2) (above := 2) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem itakura_saito_1_two_frames_of_6_above_0 :
    Between (Real.log ((1 / 2 : ℚ) : ℝ)) ((-3465735902799726547086161 / 5000000000000000000000000 : ℚ), (-6931471805599453094172321 / 10000000000000000000000000 : ℚ)) := by
  have lower : (-3465735902799726547086161 / 5000000000000000000000000 : ℝ) ≤ Real.log (1 / 2) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (1 / 2) ≤ (-6931471805599453094172321 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 1 / 2) (above := 1 / 2) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

set_option maxHeartbeats 0 in
theorem itakura_saito_3_two_frames_of_6_above_0 :
    Between (Real.log ((55844635379394152 / 3602879701896397 : ℚ) : ℝ)) ((27408400239252009096516977 / 10000000000000000000000000 : ℚ), (13704200119626004548258489 / 5000000000000000000000000 : ℚ)) := by
  have lower : (27408400239252009096516977 / 10000000000000000000000000 : ℝ) ≤ Real.log (7749999999999999791833182882783 / 500000000000000000000000000000) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (15499999999999999583666365765567 / 1000000000000000000000000000000) ≤ (13704200119626004548258489 / 5000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact between_log (below := 7749999999999999791833182882783 / 500000000000000000000000000000) (above := 15499999999999999583666365765567 / 1000000000000000000000000000000) (by decide +kernel) (by decide +kernel)
    (by push_cast; exact lower) (by push_cast; exact upper)

theorem itakura_saito_divergence_two_frames_of_6_above_0 :
    |itakuraSaitoDivergence (two_frames_of_6_above_0.map (↑) : List ℝ) - ((897846064278297 / 70368744177664 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) :=
  itakuraSaitoDivergence_within
    (ratios := [2, 1 / 2, 1, 2, 1 / 2, 55844635379394152 / 3602879701896397])
    (bounds := [((6931471805599453094172321 / 10000000000000000000000000 : ℚ), (3465735902799726547086161 / 5000000000000000000000000 : ℚ)), ((-3465735902799726547086161 / 5000000000000000000000000 : ℚ), (-6931471805599453094172321 / 10000000000000000000000000 : ℚ)), ((0 : ℚ), (0 : ℚ)), ((6931471805599453094172321 / 10000000000000000000000000 : ℚ), (3465735902799726547086161 / 5000000000000000000000000 : ℚ)), ((-3465735902799726547086161 / 5000000000000000000000000 : ℚ), (-6931471805599453094172321 / 10000000000000000000000000 : ℚ)), ((27408400239252009096516977 / 10000000000000000000000000 : ℚ), (13704200119626004548258489 / 5000000000000000000000000 : ℚ))])
    (by decide +kernel)
    (.cons itakura_saito_0_two_frames_of_6_above_0 (.cons itakura_saito_1_two_frames_of_6_above_0 (.cons between_log_one (.cons itakura_saito_0_two_frames_of_6_above_0 (.cons itakura_saito_1_two_frames_of_6_above_0 (.cons itakura_saito_3_two_frames_of_6_above_0 .nil))))))
    (by decide +kernel)

def two_frames_of_4_the_first_at_0 : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (5404319552844595 / 4503599627370496 : ℚ),
    (0 : ℚ), (5404319552844595 / 18014398509481984 : ℚ)]

theorem modified_kullback_leibler_two_frames_of_4_the_first_at_0 :
    |modifiedKullbackLeibler ((0 : ℚ) : ℝ) (two_frames_of_4_the_first_at_0.map (↑) : List ℝ) - ((0 : ℚ) : ℝ)| ≤ ((0 : ℚ) : ℝ) :=
  modifiedKullbackLeibler_within
    (ratios := [])
    (bounds := [])
    (by decide +kernel)
     .nil
    (by decide +kernel)

def two_equal_frames_of_4 : List ℚ :=
  [(3152519739159347 / 4503599627370496 : ℚ), (4278419646001971 / 2251799813685248 : ℚ),
    (1 / 4 : ℚ), (3602879701896397 / 1125899906842624 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (4278419646001971 / 2251799813685248 : ℚ),
    (1 / 4 : ℚ), (3602879701896397 / 1125899906842624 : ℚ)]

theorem itakura_saito_divergence_two_equal_frames_of_4 :
    |itakuraSaitoDivergence (two_equal_frames_of_4.map (↑) : List ℝ) - ((0 : ℚ) : ℝ)| ≤ ((0 : ℚ) : ℝ) :=
  itakuraSaitoDivergence_within
    (ratios := [1, 1, 1, 1])
    (bounds := [((0 : ℚ), (0 : ℚ)), ((0 : ℚ), (0 : ℚ)), ((0 : ℚ), (0 : ℚ)), ((0 : ℚ), (0 : ℚ))])
    (by decide +kernel)
    (.cons between_log_one (.cons between_log_one (.cons between_log_one (.cons between_log_one .nil))))
    (by decide +kernel)

end XtractSpec.Records
