/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Tactic
import XtractSpec.Certificate
import XtractSpec.Logarithm

/-!
# Certified values of the logarithm of each value of a series

Written by `tests/reference/generate/lean_logarithm.py` with the records of
`tests/reference/values/lean_logarithm.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def four_values_from_zero : List ℚ :=
  [(0 : ℚ), (1 / 2 : ℚ),
    (4278419646001971 / 2251799813685248 : ℚ), (13 / 4 : ℚ)]

set_option maxHeartbeats 0 in
theorem log_factor_of_1_four_values_from_zero_1 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1 / 2 : ℚ) : ℝ)) - ((1826052509787667 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) := by
  have lower : (40546510810816438197 / 100000000000000000000 : ℝ) ≤ Real.log (3 / 2) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (3 / 2) ≤ (20273255405408219099 / 50000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact compressed_term_within (q := 3 / 2) (lo := 40546510810816438197 / 100000000000000000000) (hi := 20273255405408219099 / 50000000000000000000) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem log_factor_of_1_four_values_from_zero_2 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4278419646001971 / 2251799813685248 : ℚ) : ℝ)) - ((2397515439188233 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) := by
  have lower : (106471073699242831253 / 100000000000000000000 : ℝ) ≤ Real.log (6530219459687219 / 2251799813685248) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (6530219459687219 / 2251799813685248) ≤ (53235536849621415627 / 50000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact compressed_term_within (q := 6530219459687219 / 2251799813685248) (lo := 106471073699242831253 / 100000000000000000000) (hi := 53235536849621415627 / 50000000000000000000) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem log_factor_of_1_four_values_from_zero_3 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((13 / 4 : ℚ) : ℝ)) - ((1629085948096833 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) := by
  have lower : (144691898293632546141 / 100000000000000000000 : ℝ) ≤ Real.log (17 / 4) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (17 / 4) ≤ (72345949146816273071 / 50000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact compressed_term_within (q := 17 / 4) (lo := 144691898293632546141 / 100000000000000000000) (hi := 72345949146816273071 / 50000000000000000000) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

theorem log_factor_of_1_four_values_from_zero :
    EachWithin (compressed ((1 : ℚ) : ℝ) (four_values_from_zero.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((1826052509787667 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((2397515439188233 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1629085948096833 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  compressed_eachWithin (.cons (compressed_zero_within _) (.cons log_factor_of_1_four_values_from_zero_1 (.cons log_factor_of_1_four_values_from_zero_2 (.cons log_factor_of_1_four_values_from_zero_3 .nil))))

set_option maxHeartbeats 0 in
theorem log_factor_of_20_four_values_from_zero_1 :
    |Real.log (1 + ((20 : ℚ) : ℝ) * ((1 / 2 : ℚ) : ℝ)) - ((1349895032131027 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) := by
  have lower : (119894763639918527203 / 50000000000000000000 : ℝ) ≤ Real.log (11) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (11) ≤ (239789527279837054407 / 100000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact compressed_term_within (q := 11) (lo := 119894763639918527203 / 50000000000000000000) (hi := 239789527279837054407 / 100000000000000000000) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem log_factor_of_20_four_values_from_zero_2 :
    |Real.log (1 + ((20 : ℚ) : ℝ) * ((4278419646001971 / 2251799813685248 : ℚ) : ℝ)) - ((4124803716089579 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) := by
  have lower : (36635616461296463819 / 10000000000000000000 : ℝ) ≤ Real.log (21955048183431167 / 562949953421312) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (21955048183431167 / 562949953421312) ≤ (366356164612964638191 / 100000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact compressed_term_within (q := 21955048183431167 / 562949953421312) (lo := 36635616461296463819 / 10000000000000000000) (hi := 366356164612964638191 / 100000000000000000000) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem log_factor_of_20_four_values_from_zero_3 :
    |Real.log (1 + ((20 : ℚ) : ℝ) * ((13 / 4 : ℚ) : ℝ)) - ((2358565941875155 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) := by
  have lower : (418965474202642554487 / 100000000000000000000 : ℝ) ≤ Real.log (66) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (66) ≤ (52370684275330319311 / 12500000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact compressed_term_within (q := 66) (lo := 418965474202642554487 / 100000000000000000000) (hi := 52370684275330319311 / 12500000000000000000) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

theorem log_factor_of_20_four_values_from_zero :
    EachWithin (compressed ((20 : ℚ) : ℝ) (four_values_from_zero.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((1349895032131027 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4124803716089579 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2358565941875155 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  compressed_eachWithin (.cons (compressed_zero_within _) (.cons log_factor_of_20_four_values_from_zero_1 (.cons log_factor_of_20_four_values_from_zero_2 (.cons log_factor_of_20_four_values_from_zero_3 .nil))))

def three_large_values : List ℚ :=
  [(3000000000000000124216469591213846409050312014092089967683834602291815406983585544088716834198144287435868859239419406512331498560169695228350527700992 : ℚ), (99999999999999996973312221251036165947450327545502362648241750950346848435554075534196338404706251868027512415973882408182135734368278484639385041047239877871023591066789981811181813306167128854888448 : ℚ),
    (399999999999999987525536188119707933741485076245118757626576847011166100546682581581016009581583539221037056 : ℚ)]

set_option maxHeartbeats 0 in
theorem log_factor_of_1e200_three_large_values_0 :
    |Real.log (1 + ((99999999999999996973312221251036165947450327545502362648241750950346848435554075534196338404706251868027512415973882408182135734368278484639385041047239877871023591066789981811181813306167128854888448 : ℚ) : ℝ) * ((3000000000000000124216469591213846409050312014092089967683834602291815406983585544088716834198144287435868859239419406512331498560169695228350527700992 : ℚ) : ℝ)) - ((7098476930220245 / 8796093022208 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) := by
  have lower : (80700339483658409910883 / 100000000000000000000 : ℝ) ≤ Real.log (24284314624388950409860269445691 / 20282409603651670423947251286016) + 1164 * Real.log 2 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (24284314624388950409860269445691 / 20282409603651670423947251286016) + 1164 * Real.log 2 ≤ (20175084870914602477721 / 25000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact compressed_large_within (m := 24284314624388950409860269445691 / 20282409603651670423947251286016) (e := 1164) (by decide +kernel) (lo := 80700339483658409910883 / 100000000000000000000) (hi := 20175084870914602477721 / 25000000000000000000) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem log_factor_of_1e200_three_large_values_1 :
    |Real.log (1 + ((99999999999999996973312221251036165947450327545502362648241750950346848435554075534196338404706251868027512415973882408182135734368278484639385041047239877871023591066789981811181813306167128854888448 : ℚ) : ℝ) * ((99999999999999996973312221251036165947450327545502362648241750950346848435554075534196338404706251868027512415973882408182135734368278484639385041047239877871023591066789981811181813306167128854888448 : ℚ) : ℝ)) - ((4050750533905017 / 4398046511104 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) := by
  have lower : (46051701859880913677333 / 50000000000000000000 : ℝ) ≤ Real.log (8654167884912346052707321987561 / 5070602400912917605986812821504) + 1328 * Real.log 2 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (8654167884912346052707321987561 / 5070602400912917605986812821504) + 1328 * Real.log 2 ≤ (92103403719761827354667 / 100000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact compressed_large_within (m := 8654167884912346052707321987561 / 5070602400912917605986812821504) (e := 1328) (by decide +kernel) (lo := 46051701859880913677333 / 50000000000000000000) (hi := 92103403719761827354667 / 100000000000000000000) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

set_option maxHeartbeats 0 in
theorem log_factor_of_1e200_three_large_values_2 :
    |Real.log (1 + ((99999999999999996973312221251036165947450327545502362648241750950346848435554075534196338404706251868027512415973882408182135734368278484639385041047239877871023591066789981811181813306167128854888448 : ℚ) : ℝ) * ((399999999999999987525536188119707933741485076245118757626576847011166100546682581581016009581583539221037056 : ℚ) : ℝ)) - ((3115048021850387 / 4398046511104 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) := by
  have lower : (7082799179102919155509 / 10000000000000000000 : ℝ) ≤ Real.log (9025971879324147325672923681851 / 5070602400912917605986812821504) + 1021 * Real.log 2 := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper : Real.log (9025971879324147325672923681851 / 5070602400912917605986812821504) + 1021 * Real.log 2 ≤ (70827991791029191555091 / 100000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  exact compressed_large_within (m := 9025971879324147325672923681851 / 5070602400912917605986812821504) (e := 1021) (by decide +kernel) (lo := 7082799179102919155509 / 10000000000000000000) (hi := 70827991791029191555091 / 100000000000000000000) (by decide +kernel) (by push_cast; exact lower) (by push_cast; exact upper) (by decide +kernel)

theorem log_factor_of_1e200_three_large_values :
    EachWithin (compressed ((99999999999999996973312221251036165947450327545502362648241750950346848435554075534196338404706251868027512415973882408182135734368278484639385041047239877871023591066789981811181813306167128854888448 : ℚ) : ℝ) (three_large_values.map (↑) : List ℝ))
    [((7098476930220245 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((4050750533905017 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((3115048021850387 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ))] :=
  compressed_eachWithin (.cons log_factor_of_1e200_three_large_values_0 (.cons log_factor_of_1e200_three_large_values_1 (.cons log_factor_of_1e200_three_large_values_2 .nil)))

end XtractSpec.Records
