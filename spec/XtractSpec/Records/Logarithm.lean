/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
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

theorem log_factor_of_1_four_values_from_zero_1 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1 / 2 : ℚ) : ℝ)) - ((1826052509787667 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 3 / 2) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_four_values_from_zero_2 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4278419646001971 / 2251799813685248 : ℚ) : ℝ)) - ((2397515439188233 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6530219459687219 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_four_values_from_zero_3 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((13 / 4 : ℚ) : ℝ)) - ((1629085948096833 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 17 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_four_values_from_zero :
    EachWithin (compressed ((1 : ℚ) : ℝ) (four_values_from_zero.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((1826052509787667 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((2397515439188233 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1629085948096833 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  compressed_eachWithin (.cons (compressed_zero_within _) (.cons log_factor_of_1_four_values_from_zero_1 (.cons log_factor_of_1_four_values_from_zero_2 (.cons log_factor_of_1_four_values_from_zero_3 .nil))))

theorem log_factor_of_20_four_values_from_zero_1 :
    |Real.log (1 + ((20 : ℚ) : ℝ) * ((1 / 2 : ℚ) : ℝ)) - ((1349895032131027 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 11) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_20_four_values_from_zero_2 :
    |Real.log (1 + ((20 : ℚ) : ℝ) * ((4278419646001971 / 2251799813685248 : ℚ) : ℝ)) - ((4124803716089579 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 21955048183431167 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_20_four_values_from_zero_3 :
    |Real.log (1 + ((20 : ℚ) : ℝ) * ((13 / 4 : ℚ) : ℝ)) - ((2358565941875155 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  compressed_term_within (q := 66) (by decide +kernel) (by decide +kernel) (by decide +kernel)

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

theorem log_factor_of_1e200_three_large_values_0 :
    |Real.log (1 + ((99999999999999996973312221251036165947450327545502362648241750950346848435554075534196338404706251868027512415973882408182135734368278484639385041047239877871023591066789981811181813306167128854888448 : ℚ) : ℝ) * ((3000000000000000124216469591213846409050312014092089967683834602291815406983585544088716834198144287435868859239419406512331498560169695228350527700992 : ℚ) : ℝ)) - ((7098476930220245 / 8796093022208 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  compressed_large_within (m := 24284314624388950409860269445691 / 20282409603651670423947251286016) (e := 1164) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1e200_three_large_values_1 :
    |Real.log (1 + ((99999999999999996973312221251036165947450327545502362648241750950346848435554075534196338404706251868027512415973882408182135734368278484639385041047239877871023591066789981811181813306167128854888448 : ℚ) : ℝ) * ((99999999999999996973312221251036165947450327545502362648241750950346848435554075534196338404706251868027512415973882408182135734368278484639385041047239877871023591066789981811181813306167128854888448 : ℚ) : ℝ)) - ((4050750533905017 / 4398046511104 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  compressed_large_within (m := 8654167884912346052707321987561 / 5070602400912917605986812821504) (e := 1328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1e200_three_large_values_2 :
    |Real.log (1 + ((99999999999999996973312221251036165947450327545502362648241750950346848435554075534196338404706251868027512415973882408182135734368278484639385041047239877871023591066789981811181813306167128854888448 : ℚ) : ℝ) * ((399999999999999987525536188119707933741485076245118757626576847011166100546682581581016009581583539221037056 : ℚ) : ℝ)) - ((3115048021850387 / 4398046511104 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  compressed_large_within (m := 9025971879324147325672923681851 / 5070602400912917605986812821504) (e := 1021) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1e200_three_large_values :
    EachWithin (compressed ((99999999999999996973312221251036165947450327545502362648241750950346848435554075534196338404706251868027512415973882408182135734368278484639385041047239877871023591066789981811181813306167128854888448 : ℚ) : ℝ) (three_large_values.map (↑) : List ℝ))
    [((7098476930220245 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((4050750533905017 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((3115048021850387 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ))] :=
  compressed_eachWithin (.cons log_factor_of_1e200_three_large_values_0 (.cons log_factor_of_1e200_three_large_values_1 (.cons log_factor_of_1e200_three_large_values_2 .nil)))

end XtractSpec.Records
