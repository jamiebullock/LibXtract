/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Logarithm
import XtractSpec.Records.Series.positive_64_seed_22
import XtractSpec.Records.Series.constant_64
import XtractSpec.Records.Series.one_value
import XtractSpec.Records.Series.positive_256_seed_8

/-!
# Certified values of the logarithm of each value of a series

Written by `tests/reference/generate/lean_logarithm.py` with the records of
`tests/reference/values/lean_logarithm.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A series that other modules take too is in a module of its
name in `Series`. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

theorem log_factor_of_1_positive_64_seed_22_0 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((940126422213591 / 140737488355328 : ℚ) : ℝ)) - ((4590563116469049 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1080863910568919 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_1 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3242591731706757 / 4503599627370496 : ℚ) : ℝ)) - ((4884822948150135 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 7746191359077253 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_2 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1553741871442821 / 281474976710656 : ℚ) : ℝ)) - ((8443683540843397 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1835216848153477 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_3 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5612611035610481 / 562949953421312 : ℚ) : ℝ)) - ((2696715233292671 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 6175560989031793 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_4 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4998995586381251 / 1125899906842624 : ℚ) : ℝ)) - ((1907025686843101 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6124895493223875 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_5 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1311673391471657 / 562949953421312 : ℚ) : ℝ)) - ((2708852809998493 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1874623344892969 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_6 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((21 / 4 : ℚ) : ℝ)) - ((1031651649657871 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 25 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_7 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5421208051447235 / 562949953421312 : ℚ) : ℝ)) - ((2661267308376963 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5984158004868547 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_8 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7543529375845581 / 2251799813685248 : ℚ) : ℝ)) - ((3310541694082067 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 9795329189530829 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_9 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5556316040268349 / 562949953421312 : ℚ) : ℝ)) - ((1343202361265827 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 6119265993689661 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_10 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((607985949695017 / 562949953421312 : ℚ) : ℝ)) - ((6596583546450005 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 1170935903116329 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_11 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5314247560297185 / 4503599627370496 : ℚ) : ℝ)) - ((7019534449523061 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 9817847187667681 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_12 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2476979795053773 / 1125899906842624 : ℚ) : ℝ)) - ((5238365553616555 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3602879701896397 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_13 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5241064066352415 / 562949953421312 : ℚ) : ℝ)) - ((5253706341607795 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5804014019773727 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_14 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4165829655317709 / 2251799813685248 : ℚ) : ℝ)) - ((4716705432379969 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6417629469002957 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_15 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7813745353487811 / 2251799813685248 : ℚ) : ℝ)) - ((6743637879114601 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 10065545167173059 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_16 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6327557476455547 / 1125899906842624 : ℚ) : ℝ)) - ((4256116401898321 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7453457383298171 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_17 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2679641778285445 / 2251799813685248 : ℚ) : ℝ)) - ((3530378700680781 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 4931441591970693 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_18 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5111585577065513 / 2251799813685248 : ℚ) : ℝ)) - ((2667909867274599 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7363385390750761 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_19 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4790704103615365 / 562949953421312 : ℚ) : ℝ)) - ((5071827521586835 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5353654057036677 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_20 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7825004352556237 / 1125899906842624 : ℚ) : ℝ)) - ((4668368162708127 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 8950904259398861 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_21 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4610560118520545 / 562949953421312 : ℚ) : ℝ)) - ((4994753052244831 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5173510071941857 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_22 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1155454779397243 / 140737488355328 : ℚ) : ℝ)) - ((4999648271158963 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1296192267752571 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_23 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3935020174414971 / 562949953421312 : ℚ) : ℝ)) - ((4679669565670917 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 4497970127836283 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_24 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7656119366529843 / 2251799813685248 : ℚ) : ℝ)) - ((1668138414604183 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 9907919180215091 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_25 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4638707616191611 / 562949953421312 : ℚ) : ℝ)) - ((5006971203836105 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5201657569612923 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_26 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6034823500676465 / 2251799813685248 : ℚ) : ℝ)) - ((5867797385217897 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 8286623314361713 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_27 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3602879701896397 / 4503599627370496 : ℚ) : ℝ)) - ((1323577902513265 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 8106479329266893 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_28 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1784551352345559 / 281474976710656 : ℚ) : ℝ)) - ((2244300017218875 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2066026329056215 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_29 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1261007895663739 / 140737488355328 : ℚ) : ℝ)) - ((5175935421562197 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1401745384019067 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_30 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1170935903116329 / 1125899906842624 : ℚ) : ℝ)) - ((6421680977989423 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 2296835809958953 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_31 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1362338887279575 / 140737488355328 : ℚ) : ℝ)) - ((2666550752642335 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1503076375634903 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_32 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4458563631096791 / 2251799813685248 : ℚ) : ℝ)) - ((4917585369326933 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6710363444782039 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_33 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3152519739159347 / 1125899906842624 : ℚ) : ℝ)) - ((6012310306674981 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 4278419646001971 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_34 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2015360833248297 / 281474976710656 : ℚ) : ℝ)) - ((4727077628580035 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2296835809958953 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_35 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1131529406376837 / 562949953421312 : ℚ) : ℝ)) - ((4962696928091683 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1694479359798149 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_36 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7926335344172073 / 18014398509481984 : ℚ) : ℝ)) - ((3284413180955451 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 25940733853654057 / 18014398509481984) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_37 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6631550451303055 / 1125899906842624 : ℚ) : ℝ)) - ((8692267419319713 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7757450358145679 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_38 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8219069319951155 / 1125899906842624 : ℚ) : ℝ)) - ((2382691886971383 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9344969226793779 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_39 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6034823500676465 / 9007199254740992 : ℚ) : ℝ)) - ((4619104585781833 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 15042022755417457 / 9007199254740992) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_40 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5877197513718497 / 2251799813685248 : ℚ) : ℝ)) - ((1445326461296151 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 8128997327403745 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_41 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4368491638549381 / 4503599627370496 : ℚ) : ℝ)) - ((1526795805236567 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 8872091265919877 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_42 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7070651414971679 / 2251799813685248 : ℚ) : ℝ)) - ((6398245020710551 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 9322451228656927 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_43 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5967269506265907 / 2251799813685248 : ℚ) : ℝ)) - ((2915466394762299 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 8219069319951155 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_44 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3602879701896397 / 18014398509481984 : ℚ) : ℝ)) - ((6568826361910903 / 36028797018963968 : ℚ) : ℝ)| ≤ ((1 / 72057594037927936 : ℚ) : ℝ) :=
  compressed_term_within (q := 21617278211378381 / 18014398509481984) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_45 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((834573305947095 / 140737488355328 : ℚ) : ℝ)) - ((4359168766688599 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 975310794302423 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_46 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5494391545392005 / 1125899906842624 : ℚ) : ℝ)) - ((3989191186402985 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6620291452234629 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_48 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2116691824864133 / 2251799813685248 : ℚ) : ℝ)) - ((5968962617209091 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 4368491638549381 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_49 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1593148368182313 / 281474976710656 : ℚ) : ℝ)) - ((8539363004079665 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1874623344892969 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_50 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((869757678035927 / 281474976710656 : ℚ) : ℝ)) - ((1585880650568245 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1151232654746583 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_51 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((729020189680599 / 140737488355328 : ℚ) : ℝ)) - ((2050622072178391 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 869757678035927 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_52 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8230328319019581 / 1125899906842624 : ℚ) : ℝ)) - ((298005947045847 / 140737488355328 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9356228225862205 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_53 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((31 / 4 : ℚ) : ℝ)) - ((2442137359182695 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 35 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_55 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8950904259398861 / 1125899906842624 : ℚ) : ℝ)) - ((4935165015665951 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 10076804166241485 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_56 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3512807709348987 / 1125899906842624 : ℚ) : ℝ)) - ((6376435778925897 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 4638707616191611 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_57 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5224175567749775 / 2251799813685248 : ℚ) : ℝ)) - ((5404160949254047 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7475975381435023 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_58 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8196551321814303 / 9007199254740992 : ℚ) : ℝ)) - ((1457146959902537 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 17203750576555295 / 9007199254740992) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_59 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5494391545392005 / 562949953421312 : ℚ) : ℝ)) - ((5349906059495995 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 6057341498813317 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_60 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5764607523034235 / 576460752303423488 : ℚ) : ℝ)) - ((5735975209285239 / 576460752303423488 : ℚ) : ℝ)| ≤ ((1 / 1152921504606846976 : ℚ) : ℝ) :=
  compressed_term_within (q := 582225359826457723 / 576460752303423488) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_61 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((29 / 4 : ℚ) : ℝ)) - ((4751777691376601 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 33 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_62 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5584463537939415 / 562949953421312 : ℚ) : ℝ)) - ((5383143560555983 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 6147413491360727 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_64_seed_22_63 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((607985949695017 / 140737488355328 : ℚ) : ℝ)) - ((3763823273071397 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 748723438050345 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 4096 in
set_option maxHeartbeats 0 in
theorem log_factor_of_1_positive_64_seed_22 :
    EachWithin (compressed ((1 : ℚ) : ℝ) (positive_64_seed_22.map (↑) : List ℝ))
    [((4590563116469049 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4884822948150135 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8443683540843397 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2696715233292671 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1907025686843101 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2708852809998493 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1031651649657871 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2661267308376963 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3310541694082067 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1343202361265827 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6596583546450005 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((7019534449523061 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((5238365553616555 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5253706341607795 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4716705432379969 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6743637879114601 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4256116401898321 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3530378700680781 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((2667909867274599 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5071827521586835 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4668368162708127 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4994753052244831 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4999648271158963 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4679669565670917 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1668138414604183 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5006971203836105 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5867797385217897 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1323577902513265 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((2244300017218875 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5175935421562197 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6421680977989423 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((2666550752642335 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4917585369326933 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6012310306674981 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4727077628580035 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4962696928091683 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3284413180955451 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8692267419319713 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2382691886971383 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4619104585781833 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((1445326461296151 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1526795805236567 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((6398245020710551 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2915466394762299 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6568826361910903 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((4359168766688599 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3989191186402985 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4999648271158963 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5968962617209091 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8539363004079665 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1585880650568245 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2050622072178391 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((298005947045847 / 140737488355328 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2442137359182695 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8443683540843397 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4935165015665951 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6376435778925897 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5404160949254047 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1457146959902537 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((5349906059495995 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5735975209285239 / 576460752303423488 : ℚ), (1 / 1152921504606846976 : ℚ)),
    ((4751777691376601 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5383143560555983 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3763823273071397 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  compressed_eachWithin (.cons log_factor_of_1_positive_64_seed_22_0 (.cons log_factor_of_1_positive_64_seed_22_1 (.cons log_factor_of_1_positive_64_seed_22_2 (.cons log_factor_of_1_positive_64_seed_22_3 (.cons log_factor_of_1_positive_64_seed_22_4 (.cons log_factor_of_1_positive_64_seed_22_5 (.cons log_factor_of_1_positive_64_seed_22_6 (.cons log_factor_of_1_positive_64_seed_22_7 (.cons log_factor_of_1_positive_64_seed_22_8 (.cons log_factor_of_1_positive_64_seed_22_9 (.cons log_factor_of_1_positive_64_seed_22_10 (.cons log_factor_of_1_positive_64_seed_22_11 (.cons log_factor_of_1_positive_64_seed_22_12 (.cons log_factor_of_1_positive_64_seed_22_13 (.cons log_factor_of_1_positive_64_seed_22_14 (.cons log_factor_of_1_positive_64_seed_22_15 (.cons log_factor_of_1_positive_64_seed_22_16 (.cons log_factor_of_1_positive_64_seed_22_17 (.cons log_factor_of_1_positive_64_seed_22_18 (.cons log_factor_of_1_positive_64_seed_22_19 (.cons log_factor_of_1_positive_64_seed_22_20 (.cons log_factor_of_1_positive_64_seed_22_21 (.cons log_factor_of_1_positive_64_seed_22_22 (.cons log_factor_of_1_positive_64_seed_22_23 (.cons log_factor_of_1_positive_64_seed_22_24 (.cons log_factor_of_1_positive_64_seed_22_25 (.cons log_factor_of_1_positive_64_seed_22_26 (.cons log_factor_of_1_positive_64_seed_22_27 (.cons log_factor_of_1_positive_64_seed_22_28 (.cons log_factor_of_1_positive_64_seed_22_29 (.cons log_factor_of_1_positive_64_seed_22_30 (.cons log_factor_of_1_positive_64_seed_22_31 (.cons log_factor_of_1_positive_64_seed_22_32 (.cons log_factor_of_1_positive_64_seed_22_33 (.cons log_factor_of_1_positive_64_seed_22_34 (.cons log_factor_of_1_positive_64_seed_22_35 (.cons log_factor_of_1_positive_64_seed_22_36 (.cons log_factor_of_1_positive_64_seed_22_37 (.cons log_factor_of_1_positive_64_seed_22_38 (.cons log_factor_of_1_positive_64_seed_22_39 (.cons log_factor_of_1_positive_64_seed_22_40 (.cons log_factor_of_1_positive_64_seed_22_41 (.cons log_factor_of_1_positive_64_seed_22_42 (.cons log_factor_of_1_positive_64_seed_22_43 (.cons log_factor_of_1_positive_64_seed_22_44 (.cons log_factor_of_1_positive_64_seed_22_45 (.cons log_factor_of_1_positive_64_seed_22_46 (.cons log_factor_of_1_positive_64_seed_22_22 (.cons log_factor_of_1_positive_64_seed_22_48 (.cons log_factor_of_1_positive_64_seed_22_49 (.cons log_factor_of_1_positive_64_seed_22_50 (.cons log_factor_of_1_positive_64_seed_22_51 (.cons log_factor_of_1_positive_64_seed_22_52 (.cons log_factor_of_1_positive_64_seed_22_53 (.cons log_factor_of_1_positive_64_seed_22_2 (.cons log_factor_of_1_positive_64_seed_22_55 (.cons log_factor_of_1_positive_64_seed_22_56 (.cons log_factor_of_1_positive_64_seed_22_57 (.cons log_factor_of_1_positive_64_seed_22_58 (.cons log_factor_of_1_positive_64_seed_22_59 (.cons log_factor_of_1_positive_64_seed_22_60 (.cons log_factor_of_1_positive_64_seed_22_61 (.cons log_factor_of_1_positive_64_seed_22_62 (.cons log_factor_of_1_positive_64_seed_22_63 .nil))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))

theorem log_factor_of_1_constant_64_0 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((11 / 4 : ℚ) : ℝ)) - ((5952659108419151 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 15 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 4096 in
set_option maxHeartbeats 0 in
theorem log_factor_of_1_constant_64 :
    EachWithin (compressed ((1 : ℚ) : ℝ) (constant_64.map (↑) : List ℝ))
    [((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5952659108419151 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  compressed_eachWithin (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 (.cons log_factor_of_1_constant_64_0 .nil))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))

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

theorem log_factor_of_1_one_value_0 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5 / 4 : ℚ) : ℝ)) - ((1826052509787667 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 9 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_one_value :
    EachWithin (compressed ((1 : ℚ) : ℝ) (one_value.map (↑) : List ℝ))
    [((1826052509787667 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ))] :=
  compressed_eachWithin (.cons log_factor_of_1_one_value_0 .nil)

theorem log_factor_of_1_positive_256_seed_8_0 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4717520609670595 / 562949953421312 : ℚ) : ℝ)) - ((5040833493283799 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5280470563091907 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_1 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8196551321814303 / 2251799813685248 : ℚ) : ℝ)) - ((3455869523955171 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 10448351135499551 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_2 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5342395057968251 / 562949953421312 : ℚ) : ℝ)) - ((5292680772860427 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5905345011389563 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_3 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2871044762448691 / 1125899906842624 : ℚ) : ℝ)) - ((5705824754963457 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3996944669291315 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_4 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7633601368392991 / 1125899906842624 : ℚ) : ℝ)) - ((1154923545025427 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 8759501275235615 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_5 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3512807709348987 / 4503599627370496 : ℚ) : ℝ)) - ((5193671465232629 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 8016407336719483 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_6 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2468535545752453 / 281474976710656 : ℚ) : ℝ)) - ((641570549198959 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2750010522463109 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_7 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5764607523034235 / 18014398509481984 : ℚ) : ℝ)) - ((5001368741960941 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 23779006032516219 / 18014398509481984) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_8 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3805541685128069 / 1125899906842624 : ℚ) : ℝ)) - ((6652036084763461 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 4931441591970693 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_9 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5201657569612923 / 1125899906842624 : ℚ) : ℝ)) - ((7774706638283147 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6327557476455547 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_10 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3000523251735593 / 562949953421312 : ℚ) : ℝ)) - ((259702920498101 / 140737488355328 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3563473205156905 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_11 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8207810320882729 / 1125899906842624 : ℚ) : ℝ)) - ((4762669126460663 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9333710227725353 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_12 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1307451266820997 / 140737488355328 : ℚ) : ℝ)) - ((5249333913411293 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1448188755176325 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_13 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2406611050876109 / 281474976710656 : ℚ) : ℝ)) - ((5081278951259619 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2688086027586765 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_14 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((783907810139177 / 140737488355328 : ℚ) : ℝ)) - ((1059761074318891 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 924645298494505 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_15 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3462142213541069 / 562949953421312 : ℚ) : ℝ)) - ((8859086476656663 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 4025092166962381 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_16 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4520488125973135 / 562949953421312 : ℚ) : ℝ)) - ((4955203410981015 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5083438079394447 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_17 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8489285297593385 / 1125899906842624 : ℚ) : ℝ)) - ((2414786218882251 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9615185204436009 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_18 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1382042135649321 / 281474976710656 : ℚ) : ℝ)) - ((8001301504343481 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1663517112359977 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_19 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2116691824864133 / 281474976710656 : ℚ) : ℝ)) - ((1206073179285625 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2398166801574789 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_20 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6440147467139809 / 4503599627370496 : ℚ) : ℝ)) - ((3998706735758047 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 10943747094510305 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_22 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6913025428013711 / 2251799813685248 : ℚ) : ℝ)) - ((1580361522326127 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 9164825241698959 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_23 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7284572397271777 / 1125899906842624 : ℚ) : ℝ)) - ((4528132984414691 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 8410472304114401 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_24 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7926335344172073 / 1125899906842624 : ℚ) : ℝ)) - ((4693717021169325 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9052235251014697 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_25 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6034823500676465 / 4503599627370496 : ℚ) : ℝ)) - ((3828739408717657 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 10538423128046961 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_26 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2719048275024937 / 562949953421312 : ℚ) : ℝ)) - ((7939922705879959 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3281998228446249 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_27 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8939645260330435 / 2251799813685248 : ℚ) : ℝ)) - ((7221160994431269 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 11191445074015683 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_28 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2116691824864133 / 1125899906842624 : ℚ) : ℝ)) - ((4763863974560405 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3242591731706757 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_29 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5010254585449677 / 562949953421312 : ℚ) : ℝ)) - ((5162329338996033 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5573204538870989 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_30 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1261007895663739 / 562949953421312 : ℚ) : ℝ)) - ((1323577902513265 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1823957849085051 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_31 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4216495151125627 / 562949953421312 : ℚ) : ℝ)) - ((2408174926210667 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 4779445104546939 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_32 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1331376639841403 / 140737488355328 : ℚ) : ℝ)) - ((2643115849886761 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1472114128196731 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_34 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1683220360729723 / 281474976710656 : ℚ) : ℝ)) - ((8750714377547299 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1964695337440379 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_35 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5060920081257595 / 562949953421312 : ℚ) : ℝ)) - ((2591353878466833 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5623870034678907 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_36 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1542482872374395 / 281474976710656 : ℚ) : ℝ)) - ((8415968994135739 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1823957849085051 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_37 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1835216848153477 / 281474976710656 : ℚ) : ℝ)) - ((2271577526779965 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2116691824864133 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_38 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6620291452234629 / 1125899906842624 : ℚ) : ℝ)) - ((4342863121120213 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7746191359077253 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_39 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1573445119812567 / 281474976710656 : ℚ) : ℝ)) - ((4245888678878357 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1854920096523223 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_40 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2668382779217019 / 1125899906842624 : ℚ) : ℝ)) - ((5471480582806595 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3794282686059643 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_41 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2226467065781289 / 281474976710656 : ℚ) : ℝ)) - ((2462539274733979 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2507942042491945 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_42 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4830110600354857 / 1125899906842624 : ℚ) : ℝ)) - ((3751089215684021 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 5956010507197481 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_43 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5595722537007841 / 562949953421312 : ℚ) : ℝ)) - ((5387263963926499 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 6158672490429153 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_44 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5494391545392005 / 9007199254740992 : ℚ) : ℝ)) - ((8579072284276613 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 14501590800132997 / 9007199254740992) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_45 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2035064081618043 / 281474976710656 : ℚ) : ℝ)) - ((4746312155165013 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2316539058328699 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_46 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5364913056105103 / 562949953421312 : ℚ) : ℝ)) - ((5301250906187835 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5927863009526415 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_47 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2758454771764429 / 281474976710656 : ℚ) : ℝ)) - ((2679130770744889 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 3039929748475085 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_48 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((995014042672169 / 140737488355328 : ℚ) : ℝ)) - ((587762952793561 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1135751531027497 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_49 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2750010522463109 / 281474976710656 : ℚ) : ℝ)) - ((5351997838386485 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 3031485499173765 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_50 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3422735716801577 / 4503599627370496 : ℚ) : ℝ)) - ((79560845618289 / 140737488355328 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 7926335344172073 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_51 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8219069319951155 / 2251799813685248 : ℚ) : ℝ)) - ((1730358659376295 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 10470869133636403 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_52 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((940126422213591 / 281474976710656 : ℚ) : ℝ)) - ((6610718367185325 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1221601398924247 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_54 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5150992073805005 / 562949953421312 : ℚ) : ℝ)) - ((5218486858237881 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5713942027226317 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_55 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5584463537939415 / 2251799813685248 : ℚ) : ℝ)) - ((5616134173615329 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7836263351624663 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_56 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5764607523034235 / 72057594037927936 : ℚ) : ℝ)) - ((5545627458923407 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  compressed_term_within (q := 77822201560962171 / 72057594037927936) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_57 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8309141312498565 / 2251799813685248 : ℚ) : ℝ)) - ((6960009602484919 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 10560941126183813 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_58 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1296192267752571 / 140737488355328 : ℚ) : ℝ)) - ((2615879400628773 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1436929756107899 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_59 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2105432825795707 / 562949953421312 : ℚ) : ℝ)) - ((875971033068079 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2668382779217019 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_61 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1874623344892969 / 562949953421312 : ℚ) : ℝ)) - ((6600329436102339 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2437573298314281 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_64 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5134103575202365 / 9007199254740992 : ℚ) : ℝ)) - ((4062927982533175 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 14141302829943357 / 9007199254740992) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_65 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1413004383087493 / 562949953421312 : ℚ) : ℝ)) - ((5654791918505323 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1975954336508805 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_66 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2206763817411543 / 4503599627370496 : ℚ) : ℝ)) - ((7183711940977015 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 6710363444782039 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_67 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2277132561589207 / 281474976710656 : ℚ) : ℝ)) - ((4970116047031617 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2558607538299863 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_68 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2668382779217019 / 281474976710656 : ℚ) : ℝ)) - ((5290533133390349 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2949857755927675 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_69 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5944751508129055 / 9007199254740992 : ℚ) : ℝ)) - ((285312945646421 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 14951950762870047 / 9007199254740992) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_70 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((607985949695017 / 2251799813685248 : ℚ) : ℝ)) - ((8611491391153555 / 36028797018963968 : ℚ) : ℝ)| ≤ ((1 / 72057594037927936 : ℚ) : ℝ) :=
  compressed_term_within (q := 2859785763380265 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_71 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7273313398203351 / 2251799813685248 : ℚ) : ℝ)) - ((1623775089632459 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 9525113211888599 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_72 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2730307274093363 / 562949953421312 : ℚ) : ℝ)) - ((1988836501837285 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3293257227514675 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_74 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1753589104907387 / 281474976710656 : ℚ) : ℝ)) - ((4454598293074007 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2035064081618043 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_75 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3895613677675479 / 2251799813685248 : ℚ) : ℝ)) - ((2261486176473303 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6147413491360727 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_76 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((959829670583337 / 140737488355328 : ℚ) : ℝ)) - ((4631241896761275 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1100567158938665 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_77 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1100567158938665 / 281474976710656 : ℚ) : ℝ)) - ((7166460731363815 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1382042135649321 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_78 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1331376639841403 / 281474976710656 : ℚ) : ℝ)) - ((7862003813675421 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1612851616552059 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_80 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((940126422213591 / 562949953421312 : ℚ) : ℝ)) - ((8845776484807963 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 1503076375634903 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_81 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8511803295730237 / 2251799813685248 : ℚ) : ℝ)) - ((880701732784481 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 10763603109415485 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_82 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2488238794122199 / 562949953421312 : ℚ) : ℝ)) - ((7611514884688057 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3051188747543511 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_84 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((9 : ℚ) : ℝ)) - ((2592480341699211 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 10) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_85 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3563473205156905 / 562949953421312 : ℚ) : ℝ)) - ((8971060191131907 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 4126423158578217 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_86 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5404319552844595 / 18014398509481984 : ℚ) : ℝ)) - ((1181583603691127 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 23418718062326579 / 18014398509481984) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_87 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((17 / 2 : ℚ) : ℝ)) - ((5069458452653233 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 19 / 2) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_88 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5190398570544497 / 1125899906842624 : ℚ) : ℝ)) - ((121354468404337 / 70368744177664 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6316298477387121 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_89 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5623870034678907 / 562949953421312 : ℚ) : ℝ)) - ((5397532106724281 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 6186819988100219 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_90 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2085729577425961 / 281474976710656 : ℚ) : ℝ)) - ((2397515439188233 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2367204554136617 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_91 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2617717283409101 / 562949953421312 : ℚ) : ℝ)) - ((7798683267909197 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3180667236830413 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_92 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6699104445713613 / 1125899906842624 : ℚ) : ℝ)) - ((8731316215637287 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7825004352556237 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_93 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2668382779217019 / 562949953421312 : ℚ) : ℝ)) - ((1967464162123493 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3231332732638331 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_94 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1291970143101911 / 140737488355328 : ℚ) : ℝ)) - ((5225132607715957 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1432707631457239 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_96 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1944992089070633 / 281474976710656 : ℚ) : ℝ)) - ((582126219211063 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2226467065781289 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_97 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2507942042491945 / 281474976710656 : ℚ) : ℝ)) - ((80696917754299 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2789417019202601 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_98 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2336242306698445 / 562949953421312 : ℚ) : ℝ)) - ((7381384993474701 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2899192260119757 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_99 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5764607523034235 / 144115188075855872 : ℚ) : ℝ)) - ((706537556569291 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 288230376151711744 : ℚ) : ℝ) :=
  compressed_term_within (q := 149879795598890107 / 144115188075855872) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_100 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5280470563091907 / 1125899906842624 : ℚ) : ℝ)) - ((7830454825620639 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6406370469934531 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_102 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1272266894732165 / 281474976710656 : ℚ) : ℝ)) - ((7693849895005563 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1553741871442821 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_103 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((605874887369687 / 70368744177664 : ℚ) : ℝ)) - ((5095382127717513 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 676243631547351 / 70368744177664) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_105 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3051188747543511 / 562949953421312 : ℚ) : ℝ)) - ((4187037371004045 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3614138700964823 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_106 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3884354678607053 / 562949953421312 : ℚ) : ℝ)) - ((4654161176694225 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 4447304632028365 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_107 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5764607523034235 / 1125899906842624 : ℚ) : ℝ)) - ((4079275191432529 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6890507429876859 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_108 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6124895493223875 / 1125899906842624 : ℚ) : ℝ)) - ((8388082839234513 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7250795400066499 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_110 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4458563631096791 / 1125899906842624 : ℚ) : ℝ)) - ((1803022574312847 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 5584463537939415 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_111 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4638707616191611 / 4503599627370496 : ℚ) : ℝ)) - ((3188709733761599 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 9142307243562107 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_113 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1190639151486075 / 281474976710656 : ℚ) : ℝ)) - ((7450806015464365 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1472114128196731 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_114 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3895613677675479 / 1125899906842624 : ℚ) : ℝ)) - ((6733551425565049 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 5021513584518103 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_115 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3524066708417413 / 1125899906842624 : ℚ) : ℝ)) - ((1596838400387833 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 4649966615260037 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_116 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7757450358145679 / 1125899906842624 : ℚ) : ℝ)) - ((1162827247905431 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 8883350264988303 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_118 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4177088654386135 / 1125899906842624 : ℚ) : ℝ)) - ((3489586942568467 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 5302988561228759 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_119 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((13 / 2 : ℚ) : ℝ)) - ((4537158246250915 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 15 / 2) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_120 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1643813863990231 / 2251799813685248 : ℚ) : ℝ)) - ((4937038742236041 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 3895613677675479 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_121 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3332663724254167 / 2251799813685248 : ℚ) : ℝ)) - ((8180865826337417 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 5584463537939415 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_122 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7543529375845581 / 1125899906842624 : ℚ) : ℝ)) - ((2298209778108337 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 8669429282688205 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_123 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2015360833248297 / 562949953421312 : ℚ) : ℝ)) - ((1713280760232683 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2578310786669609 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_124 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8286623314361713 / 18014398509481984 : ℚ) : ℝ)) - ((3408652381786229 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 26301021823843697 / 18014398509481984) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_125 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3433994715870003 / 562949953421312 : ℚ) : ℝ)) - ((8827482139046137 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3996944669291315 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_126 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3231332732638331 / 562949953421312 : ℚ) : ℝ)) - ((4296568983444637 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3794282686059643 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_127 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7566047373982433 / 1125899906842624 : ℚ) : ℝ)) - ((287641300259065 / 140737488355328 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 8691947280825057 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_128 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4087016661838725 / 562949953421312 : ℚ) : ℝ)) - ((2377252746408503 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 4649966615260037 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_129 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2308094809027379 / 281474976710656 : ℚ) : ℝ)) - ((2498600995962345 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2589569785738035 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_130 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4942700591039119 / 562949953421312 : ℚ) : ℝ)) - ((1283717006328883 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5505650544460431 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_131 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4497970127836283 / 562949953421312 : ℚ) : ℝ)) - ((2472603251523495 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5060920081257595 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_132 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8601875288277647 / 4503599627370496 : ℚ) : ℝ)) - ((1202633454598053 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 13105474915648143 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_133 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1401745384019067 / 140737488355328 : ℚ) : ℝ)) - ((2695688420720961 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1542482872374395 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_134 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1964695337440379 / 562949953421312 : ℚ) : ℝ)) - ((6763743267985421 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2527645290861691 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_135 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3152519739159347 / 2251799813685248 : ℚ) : ℝ)) - ((1971380339660771 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 5404319552844595 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_136 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7194500404724367 / 1125899906842624 : ℚ) : ℝ)) - ((2251943630464937 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 8320400311566991 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_138 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3242591731706757 / 36028797018963968 : ℚ) : ℝ)) - ((6209757450861617 / 72057594037927936 : ℚ) : ℝ)| ≤ ((1 / 144115188075855872 : ℚ) : ℝ) :=
  compressed_term_within (q := 39271388750670725 / 36028797018963968) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_139 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4267160646933545 / 1125899906842624 : ℚ) : ℝ)) - ((7055025777148379 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 5393060553776169 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_140 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2859785763380265 / 2251799813685248 : ℚ) : ℝ)) - ((3691960143639125 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 5111585577065513 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_142 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5021513584518103 / 1125899906842624 : ℚ) : ℝ)) - ((7644629737029285 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6147413491360727 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_143 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1413004383087493 / 281474976710656 : ℚ) : ℝ)) - ((8084354312174363 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1694479359798149 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_145 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1131529406376837 / 281474976710656 : ℚ) : ℝ)) - ((7266242448216107 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1413004383087493 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_147 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7532270376777155 / 1125899906842624 : ℚ) : ℝ)) - ((2296746620128745 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 8658170283619779 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_148 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6822953435466301 / 2251799813685248 : ℚ) : ℝ)) - ((24519397388315 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 9074753249151549 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_150 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1975954336508805 / 562949953421312 : ℚ) : ℝ)) - ((6783759299277533 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2538904289930117 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_151 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8297882313430139 / 1125899906842624 : ℚ) : ℝ)) - ((4784295221265855 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9423782220272763 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_152 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((889460926405673 / 562949953421312 : ℚ) : ℝ)) - ((8536927967725469 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 1452410879826985 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_153 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5697053528623677 / 1125899906842624 : ℚ) : ℝ)) - ((8114179584275567 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6822953435466301 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_154 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3422735716801577 / 562949953421312 : ℚ) : ℝ)) - ((8814778041405063 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3985685670222889 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_155 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2116691824864133 / 4503599627370496 : ℚ) : ℝ)) - ((1735067604640611 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 6620291452234629 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_156 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3715469692580659 / 1125899906842624 : ℚ) : ℝ)) - ((6569018072706551 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 4841369599423283 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_157 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4751297606875873 / 2251799813685248 : ℚ) : ℝ)) - ((5109886486880527 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7003097420561121 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_158 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4537376624575775 / 562949953421312 : ℚ) : ℝ)) - ((1240668018481567 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5100326577997087 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_159 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((27 / 4 : ℚ) : ℝ)) - ((2305497181587249 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 31 / 4) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_160 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4852628598491709 / 1125899906842624 : ℚ) : ℝ)) - ((3759586583555025 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 5978528505334333 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_161 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5471873547255153 / 1125899906842624 : ℚ) : ℝ)) - ((1990759473964589 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6597773454097777 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_162 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1401745384019067 / 562949953421312 : ℚ) : ℝ)) - ((5629056993464619 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1964695337440379 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_163 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((799388933858263 / 140737488355328 : ℚ) : ℝ)) - ((8552867061056275 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 940126422213591 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_164 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3242591731706757 / 2251799813685248 : ℚ) : ℝ)) - ((8034404074859417 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 5494391545392005 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_166 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2476979795053773 / 4503599627370496 : ℚ) : ℝ)) - ((3947449487269667 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 6980579422424269 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_168 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4559894622712627 / 562949953421312 : ℚ) : ℝ)) - ((4972591912936551 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5122844576133939 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_169 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5224175567749775 / 4503599627370496 : ℚ) : ℝ)) - ((6936518200530785 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 9727775195120271 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_171 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8016407336719483 / 2251799813685248 : ℚ) : ℝ)) - ((1708353400478461 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 10268207150404731 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_172 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1170935903116329 / 281474976710656 : ℚ) : ℝ)) - ((3695060683972707 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1452410879826985 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_173 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8860832266851451 / 1125899906842624 : ℚ) : ℝ)) - ((2457473349846107 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9986732173694075 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_174 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5404319552844595 / 4503599627370496 : ℚ) : ℝ)) - ((887724068583513 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 9907919180215091 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_175 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4751297606875873 / 1125899906842624 : ℚ) : ℝ)) - ((1860546670850749 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 5877197513718497 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_176 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1733885856537641 / 281474976710656 : ℚ) : ℝ)) - ((4432690408391549 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2015360833248297 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_177 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5302988561228759 / 562949953421312 : ℚ) : ℝ)) - ((5277604103726211 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5865938514650071 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_178 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1925288840700887 / 562949953421312 : ℚ) : ℝ)) - ((6692978181529655 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2488238794122199 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_179 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2589569785738035 / 1125899906842624 : ℚ) : ℝ)) - ((5376948784121719 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3715469692580659 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_180 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1151232654746583 / 140737488355328 : ℚ) : ℝ)) - ((2496150723163181 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1291970143101911 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_181 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8399213305045975 / 2251799813685248 : ℚ) : ℝ)) - ((1749564240739481 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 10651013118731223 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_182 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6687845446645187 / 2251799813685248 : ℚ) : ℝ)) - ((6209410470317937 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 8939645260330435 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_183 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7566047373982433 / 36028797018963968 : ℚ) : ℝ)) - ((3433911122010979 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 72057594037927936 : ℚ) : ℝ) :=
  compressed_term_within (q := 43594844392946401 / 36028797018963968) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_184 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((658651445502935 / 70368744177664 : ℚ) : ℝ)) - ((5264600411301813 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 729020189680599 / 70368744177664) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_185 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7656119366529843 / 9007199254740992 : ℚ) : ℝ)) - ((346318726871307 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 16663318621270835 / 9007199254740992) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_186 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1080863910568919 / 36028797018963968 : ℚ) : ℝ)) - ((8519744688674403 / 288230376151711744 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  compressed_term_within (q := 37109660929532887 / 36028797018963968) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_188 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7385903388887613 / 4503599627370496 : ℚ) : ℝ)) - ((8743999139145829 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 11889503016258109 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_189 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5252323065420841 / 562949953421312 : ℚ) : ℝ)) - ((5258070296100931 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 5815273018842153 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_190 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6710363444782039 / 1125899906842624 : ℚ) : ℝ)) - ((8737791557698009 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7836263351624663 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_193 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4728779608739021 / 2251799813685248 : ℚ) : ℝ)) - ((5095382127717513 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6980579422424269 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_194 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6620291452234629 / 4503599627370496 : ℚ) : ℝ)) - ((4072236526283429 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 11123891079605125 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_195 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8680688281756631 / 1125899906842624 : ℚ) : ℝ)) - ((4873957175395457 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9806588188599255 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_197 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6597773454097777 / 1125899906842624 : ℚ) : ℝ)) - ((1084076914629365 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7723673360940401 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_198 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1261007895663739 / 1125899906842624 : ℚ) : ℝ)) - ((3384077216997103 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 2386907802506363 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_199 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1131529406376837 / 140737488355328 : ℚ) : ℝ)) - ((2420749862657 / 1099511627776 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1272266894732165 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_200 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2578310786669609 / 1125899906842624 : ℚ) : ℝ)) - ((2681640396485559 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3704210693512233 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_201 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8669429282688205 / 1125899906842624 : ℚ) : ℝ)) - ((4871370386123407 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9795329189530829 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_204 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6609032453166203 / 1125899906842624 : ℚ) : ℝ)) - ((8679175550718399 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7734932360008827 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_206 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8883350264988303 / 1125899906842624 : ℚ) : ℝ)) - ((4920018323038085 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 10009250171830927 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_207 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1643813863990231 / 281474976710656 : ℚ) : ℝ)) - ((8659466111701511 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1925288840700887 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_208 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1261007895663739 / 4503599627370496 : ℚ) : ℝ)) - ((4447035819940285 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 72057594037927936 : ℚ) : ℝ) :=
  compressed_term_within (q := 5764607523034235 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_211 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1784551352345559 / 562949953421312 : ℚ) : ℝ)) - ((3215381063396735 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2347501305766871 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_213 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5978528505334333 / 1125899906842624 : ℚ) : ℝ)) - ((1037030193311317 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7104428412176957 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_214 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((889460926405673 / 1125899906842624 : ℚ) : ℝ)) - ((5244132097235477 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 2015360833248297 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_215 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5404319552844595 / 1125899906842624 : ℚ) : ℝ)) - ((3958344131229573 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6530219459687219 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_216 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6440147467139809 / 2251799813685248 : ℚ) : ℝ)) - ((6082864224207401 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 8691947280825057 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_218 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1272266894732165 / 562949953421312 : ℚ) : ℝ)) - ((5322026156760717 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1835216848153477 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_219 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1065382786849833 / 140737488355328 : ℚ) : ℝ)) - ((4837468880036527 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 1206120275205161 / 140737488355328) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_220 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1170935903116329 / 2251799813685248 : ℚ) : ℝ)) - ((7542814832173991 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 3422735716801577 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_222 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4818851601286431 / 2251799813685248 : ℚ) : ℝ)) - ((5153121375349267 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7070651414971679 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_223 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1452410879826985 / 562949953421312 : ℚ) : ℝ)) - ((2871861716350209 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2015360833248297 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_224 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4278419646001971 / 1125899906842624 : ℚ) : ℝ)) - ((3532209031702111 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 5404319552844595 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_226 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5854679515581645 / 1125899906842624 : ℚ) : ℝ)) - ((8217039511800193 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 6980579422424269 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_227 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4818851601286431 / 1125899906842624 : ℚ) : ℝ)) - ((7493656953655595 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 5944751508129055 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_228 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((15 / 2 : ℚ) : ℝ)) - ((2409500294117503 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 17 / 2) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_229 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1362338887279575 / 281474976710656 : ℚ) : ℝ)) - ((7947640959058473 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 1643813863990231 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_230 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2578310786669609 / 281474976710656 : ℚ) : ℝ)) - ((5220704288071117 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 2859785763380265 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_232 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8320400311566991 / 1125899906842624 : ℚ) : ℝ)) - ((1197417361928961 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9446300218409615 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_233 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((1593148368182313 / 562949953421312 : ℚ) : ℝ)) - ((47247854900523 / 35184372088832 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2156098321603625 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_234 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((643170321783849 / 70368744177664 : ℚ) : ℝ)) - ((652033405333455 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 713539065961513 / 70368744177664) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_236 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7566047373982433 / 18014398509481984 : ℚ) : ℝ)) - ((6316872625327893 / 18014398509481984 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  compressed_term_within (q := 25580445883464417 / 18014398509481984) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_237 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5764607523034235 / 2251799813685248 : ℚ) : ℝ)) - ((2859246558349497 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 8016407336719483 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_238 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2738751523394683 / 281474976710656 : ℚ) : ℝ)) - ((5343619038714801 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 3020226500105339 / 281474976710656) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_239 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4278419646001971 / 4503599627370496 : ℚ) : ℝ)) - ((1503818056739397 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 8782019273372467 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_240 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3574732204225331 / 562949953421312 : ℚ) : ℝ)) - ((4491665793677387 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 4137682157646643 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_241 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8286623314361713 / 1125899906842624 : ℚ) : ℝ)) - ((4781603290504517 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9412523221204337 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_242 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((6406370469934531 / 1125899906842624 : ℚ) : ℝ)) - ((2139900983838179 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7532270376777155 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_243 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((623467073414103 / 70368744177664 : ℚ) : ℝ)) - ((5153212728107497 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 693835817591767 / 70368744177664) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_245 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((8759501275235615 / 1125899906842624 : ℚ) : ℝ)) - ((38218609140431 / 17592186044416 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 9885401182078239 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_246 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3180667236830413 / 562949953421312 : ℚ) : ℝ)) - ((4266297880345799 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 3743617190251725 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_247 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2206763817411543 / 562949953421312 : ℚ) : ℝ)) - ((7175623704265023 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2769713770832855 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_248 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3856207180935987 / 562949953421312 : ℚ) : ℝ)) - ((4639863986990375 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 4419157134357299 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_250 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((3614138700964823 / 562949953421312 : ℚ) : ℝ)) - ((4513010027548199 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  compressed_term_within (q := 4177088654386135 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_251 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((5956010507197481 / 1125899906842624 : ℚ) : ℝ)) - ((1035243049101123 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 7081910414040105 / 1125899906842624) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_252 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7926335344172073 / 9007199254740992 : ℚ) : ℝ)) - ((1421497669477251 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 16933534598913065 / 9007199254740992) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_253 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((2308094809027379 / 562949953421312 : ℚ) : ℝ)) - ((7337447087626195 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 2871044762448691 / 562949953421312) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_254 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((4998995586381251 / 4503599627370496 : ℚ) : ℝ)) - ((6725567124137771 / 9007199254740992 : ℚ) : ℝ)| ≤ ((1 / 18014398509481984 : ℚ) : ℝ) :=
  compressed_term_within (q := 9502595213751747 / 4503599627370496) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_1_positive_256_seed_8_255 :
    |Real.log (1 + ((1 : ℚ) : ℝ) * ((7160723407519089 / 2251799813685248 : ℚ) : ℝ)) - ((3220774598463177 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  compressed_term_within (q := 9412523221204337 / 2251799813685248) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 16384 in
set_option maxHeartbeats 0 in
theorem log_factor_of_1_positive_256_seed_8 :
    EachWithin (compressed ((1 : ℚ) : ℝ) (positive_256_seed_8.map (↑) : List ℝ))
    [((5040833493283799 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3455869523955171 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5292680772860427 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5705824754963457 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1154923545025427 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5193671465232629 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((641570549198959 / 281474976710656 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5001368741960941 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6652036084763461 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7774706638283147 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((259702920498101 / 140737488355328 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4762669126460663 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5249333913411293 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5081278951259619 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1059761074318891 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8859086476656663 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4955203410981015 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2414786218882251 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8001301504343481 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1206073179285625 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3998706735758047 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4359168766688599 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1580361522326127 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4528132984414691 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4693717021169325 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3828739408717657 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((7939922705879959 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7221160994431269 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4763863974560405 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5162329338996033 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1323577902513265 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2408174926210667 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2643115849886761 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1826052509787667 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8750714377547299 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2591353878466833 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8415968994135739 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2271577526779965 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4342863121120213 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4245888678878357 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5471480582806595 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2462539274733979 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3751089215684021 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5387263963926499 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8579072284276613 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((4746312155165013 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5301250906187835 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2679130770744889 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((587762952793561 / 281474976710656 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5351997838386485 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((79560845618289 / 140737488355328 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((1730358659376295 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6610718367185325 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1445326461296151 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5218486858237881 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5616134173615329 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5545627458923407 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((6960009602484919 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2615879400628773 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((875971033068079 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4763863974560405 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6600329436102339 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3989191186402985 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4693717021169325 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4062927982533175 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((5654791918505323 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7183711940977015 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((4970116047031617 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5290533133390349 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((285312945646421 / 562949953421312 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8611491391153555 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((1623775089632459 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1988836501837285 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5404160949254047 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4454598293074007 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2261486176473303 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4631241896761275 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7166460731363815 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7862003813675421 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6743637879114601 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8845776484807963 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((880701732784481 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7611514884688057 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4256116401898321 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2592480341699211 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8971060191131907 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1181583603691127 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((5069458452653233 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((121354468404337 / 70368744177664 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5397532106724281 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2397515439188233 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7798683267909197 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8731316215637287 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1967464162123493 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5225132607715957 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((880701732784481 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((582126219211063 / 281474976710656 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((80696917754299 / 35184372088832 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7381384993474701 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((706537556569291 / 18014398509481984 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((7830454825620639 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4716705432379969 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7693849895005563 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5095382127717513 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7693849895005563 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4187037371004045 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4654161176694225 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4079275191432529 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8388082839234513 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5253706341607795 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1803022574312847 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3188709733761599 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4619104585781833 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((7450806015464365 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6733551425565049 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1596838400387833 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1162827247905431 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5349906059495995 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3489586942568467 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4537158246250915 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4937038742236041 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8180865826337417 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((2298209778108337 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1713280760232683 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3408652381786229 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8827482139046137 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4296568983444637 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((287641300259065 / 140737488355328 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2377252746408503 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2498600995962345 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1283717006328883 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2472603251523495 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1202633454598053 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2695688420720961 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6763743267985421 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1971380339660771 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((2251943630464937 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7939922705879959 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6209757450861617 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((7055025777148379 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3691960143639125 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((2915466394762299 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7644629737029285 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8084354312174363 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3455869523955171 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7266242448216107 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5249333913411293 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2296746620128745 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((24519397388315 / 17592186044416 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2498600995962345 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6783759299277533 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4784295221265855 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8536927967725469 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8114179584275567 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8814778041405063 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1735067604640611 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6569018072706551 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5109886486880527 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1240668018481567 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2305497181587249 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3759586583555025 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1990759473964589 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5629056993464619 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8552867061056275 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8034404074859417 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((5404160949254047 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3947449487269667 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6960009602484919 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4972591912936551 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6936518200530785 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((6936518200530785 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((1708353400478461 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3695060683972707 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2457473349846107 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((887724068583513 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((1860546670850749 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4432690408391549 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5277604103726211 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6692978181529655 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5376948784121719 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2496150723163181 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1749564240739481 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6209410470317937 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3433911122010979 / 18014398509481984 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((5264600411301813 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((346318726871307 / 562949953421312 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8519744688674403 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((5071827521586835 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8743999139145829 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((5258070296100931 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8737791557698009 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2591353878466833 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5629056993464619 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5095382127717513 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4072236526283429 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4873957175395457 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3408652381786229 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((1084076914629365 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3384077216997103 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((2420749862657 / 1099511627776 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2681640396485559 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4871370386123407 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3998706735758047 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4619104585781833 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8679175550718399 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5290533133390349 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4920018323038085 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8659466111701511 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4447035819940285 / 18014398509481984 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((7862003813675421 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2643115849886761 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3215381063396735 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((887724068583513 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((1037030193311317 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5244132097235477 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((3958344131229573 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6082864224207401 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7221160994431269 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5322026156760717 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4837468880036527 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7542814832173991 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8539363004079665 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5153121375349267 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2871861716350209 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((3532209031702111 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2681640396485559 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8217039511800193 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7493656953655595 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2409500294117503 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7947640959058473 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5220704288071117 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6743637879114601 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1197417361928961 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((47247854900523 / 35184372088832 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((652033405333455 / 281474976710656 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4762669126460663 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6316872625327893 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((2859246558349497 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5343619038714801 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1503818056739397 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4491665793677387 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4781603290504517 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2139900983838179 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5153212728107497 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4454598293074007 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((38218609140431 / 17592186044416 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4266297880345799 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7175623704265023 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4639863986990375 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8217039511800193 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4513010027548199 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1035243049101123 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1421497669477251 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((7337447087626195 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6725567124137771 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((3220774598463177 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  compressed_eachWithin (.cons log_factor_of_1_positive_256_seed_8_0 (.cons log_factor_of_1_positive_256_seed_8_1 (.cons log_factor_of_1_positive_256_seed_8_2 (.cons log_factor_of_1_positive_256_seed_8_3 (.cons log_factor_of_1_positive_256_seed_8_4 (.cons log_factor_of_1_positive_256_seed_8_5 (.cons log_factor_of_1_positive_256_seed_8_6 (.cons log_factor_of_1_positive_256_seed_8_7 (.cons log_factor_of_1_positive_256_seed_8_8 (.cons log_factor_of_1_positive_256_seed_8_9 (.cons log_factor_of_1_positive_256_seed_8_10 (.cons log_factor_of_1_positive_256_seed_8_11 (.cons log_factor_of_1_positive_256_seed_8_12 (.cons log_factor_of_1_positive_256_seed_8_13 (.cons log_factor_of_1_positive_256_seed_8_14 (.cons log_factor_of_1_positive_256_seed_8_15 (.cons log_factor_of_1_positive_256_seed_8_16 (.cons log_factor_of_1_positive_256_seed_8_17 (.cons log_factor_of_1_positive_256_seed_8_18 (.cons log_factor_of_1_positive_256_seed_8_19 (.cons log_factor_of_1_positive_256_seed_8_20 (.cons log_factor_of_1_positive_64_seed_22_45 (.cons log_factor_of_1_positive_256_seed_8_22 (.cons log_factor_of_1_positive_256_seed_8_23 (.cons log_factor_of_1_positive_256_seed_8_24 (.cons log_factor_of_1_positive_256_seed_8_25 (.cons log_factor_of_1_positive_256_seed_8_26 (.cons log_factor_of_1_positive_256_seed_8_27 (.cons log_factor_of_1_positive_256_seed_8_28 (.cons log_factor_of_1_positive_256_seed_8_29 (.cons log_factor_of_1_positive_256_seed_8_30 (.cons log_factor_of_1_positive_256_seed_8_31 (.cons log_factor_of_1_positive_256_seed_8_32 (.cons log_factor_of_1_one_value_0 (.cons log_factor_of_1_positive_256_seed_8_34 (.cons log_factor_of_1_positive_256_seed_8_35 (.cons log_factor_of_1_positive_256_seed_8_36 (.cons log_factor_of_1_positive_256_seed_8_37 (.cons log_factor_of_1_positive_256_seed_8_38 (.cons log_factor_of_1_positive_256_seed_8_39 (.cons log_factor_of_1_positive_256_seed_8_40 (.cons log_factor_of_1_positive_256_seed_8_41 (.cons log_factor_of_1_positive_256_seed_8_42 (.cons log_factor_of_1_positive_256_seed_8_43 (.cons log_factor_of_1_positive_256_seed_8_44 (.cons log_factor_of_1_positive_256_seed_8_45 (.cons log_factor_of_1_positive_256_seed_8_46 (.cons log_factor_of_1_positive_256_seed_8_47 (.cons log_factor_of_1_positive_256_seed_8_48 (.cons log_factor_of_1_positive_256_seed_8_49 (.cons log_factor_of_1_positive_256_seed_8_50 (.cons log_factor_of_1_positive_256_seed_8_51 (.cons log_factor_of_1_positive_256_seed_8_52 (.cons log_factor_of_1_positive_64_seed_22_40 (.cons log_factor_of_1_positive_256_seed_8_54 (.cons log_factor_of_1_positive_256_seed_8_55 (.cons log_factor_of_1_positive_256_seed_8_56 (.cons log_factor_of_1_positive_256_seed_8_57 (.cons log_factor_of_1_positive_256_seed_8_58 (.cons log_factor_of_1_positive_256_seed_8_59 (.cons log_factor_of_1_positive_256_seed_8_28 (.cons log_factor_of_1_positive_256_seed_8_61 (.cons log_factor_of_1_positive_64_seed_22_46 (.cons log_factor_of_1_positive_256_seed_8_24 (.cons log_factor_of_1_positive_256_seed_8_64 (.cons log_factor_of_1_positive_256_seed_8_65 (.cons log_factor_of_1_positive_256_seed_8_66 (.cons log_factor_of_1_positive_256_seed_8_67 (.cons log_factor_of_1_positive_256_seed_8_68 (.cons log_factor_of_1_positive_256_seed_8_69 (.cons log_factor_of_1_positive_256_seed_8_70 (.cons log_factor_of_1_positive_256_seed_8_71 (.cons log_factor_of_1_positive_256_seed_8_72 (.cons log_factor_of_1_positive_64_seed_22_57 (.cons log_factor_of_1_positive_256_seed_8_74 (.cons log_factor_of_1_positive_256_seed_8_75 (.cons log_factor_of_1_positive_256_seed_8_76 (.cons log_factor_of_1_positive_256_seed_8_77 (.cons log_factor_of_1_positive_256_seed_8_78 (.cons log_factor_of_1_positive_64_seed_22_15 (.cons log_factor_of_1_positive_256_seed_8_80 (.cons log_factor_of_1_positive_256_seed_8_81 (.cons log_factor_of_1_positive_256_seed_8_82 (.cons log_factor_of_1_positive_64_seed_22_16 (.cons log_factor_of_1_positive_256_seed_8_84 (.cons log_factor_of_1_positive_256_seed_8_85 (.cons log_factor_of_1_positive_256_seed_8_86 (.cons log_factor_of_1_positive_256_seed_8_87 (.cons log_factor_of_1_positive_256_seed_8_88 (.cons log_factor_of_1_positive_256_seed_8_89 (.cons log_factor_of_1_positive_256_seed_8_90 (.cons log_factor_of_1_positive_256_seed_8_91 (.cons log_factor_of_1_positive_256_seed_8_92 (.cons log_factor_of_1_positive_256_seed_8_93 (.cons log_factor_of_1_positive_256_seed_8_94 (.cons log_factor_of_1_positive_256_seed_8_81 (.cons log_factor_of_1_positive_256_seed_8_96 (.cons log_factor_of_1_positive_256_seed_8_97 (.cons log_factor_of_1_positive_256_seed_8_98 (.cons log_factor_of_1_positive_256_seed_8_99 (.cons log_factor_of_1_positive_256_seed_8_100 (.cons log_factor_of_1_positive_64_seed_22_14 (.cons log_factor_of_1_positive_256_seed_8_102 (.cons log_factor_of_1_positive_256_seed_8_103 (.cons log_factor_of_1_positive_256_seed_8_102 (.cons log_factor_of_1_positive_256_seed_8_105 (.cons log_factor_of_1_positive_256_seed_8_106 (.cons log_factor_of_1_positive_256_seed_8_107 (.cons log_factor_of_1_positive_256_seed_8_108 (.cons log_factor_of_1_positive_64_seed_22_13 (.cons log_factor_of_1_positive_256_seed_8_110 (.cons log_factor_of_1_positive_256_seed_8_111 (.cons log_factor_of_1_positive_64_seed_22_39 (.cons log_factor_of_1_positive_256_seed_8_113 (.cons log_factor_of_1_positive_256_seed_8_114 (.cons log_factor_of_1_positive_256_seed_8_115 (.cons log_factor_of_1_positive_256_seed_8_116 (.cons log_factor_of_1_positive_64_seed_22_59 (.cons log_factor_of_1_positive_256_seed_8_118 (.cons log_factor_of_1_positive_256_seed_8_119 (.cons log_factor_of_1_positive_256_seed_8_120 (.cons log_factor_of_1_positive_256_seed_8_121 (.cons log_factor_of_1_positive_256_seed_8_122 (.cons log_factor_of_1_positive_256_seed_8_123 (.cons log_factor_of_1_positive_256_seed_8_124 (.cons log_factor_of_1_positive_256_seed_8_125 (.cons log_factor_of_1_positive_256_seed_8_126 (.cons log_factor_of_1_positive_256_seed_8_127 (.cons log_factor_of_1_positive_256_seed_8_128 (.cons log_factor_of_1_positive_256_seed_8_129 (.cons log_factor_of_1_positive_256_seed_8_130 (.cons log_factor_of_1_positive_256_seed_8_131 (.cons log_factor_of_1_positive_256_seed_8_132 (.cons log_factor_of_1_positive_256_seed_8_133 (.cons log_factor_of_1_positive_256_seed_8_134 (.cons log_factor_of_1_positive_256_seed_8_135 (.cons log_factor_of_1_positive_256_seed_8_136 (.cons log_factor_of_1_positive_256_seed_8_26 (.cons log_factor_of_1_positive_256_seed_8_138 (.cons log_factor_of_1_positive_256_seed_8_139 (.cons log_factor_of_1_positive_256_seed_8_140 (.cons log_factor_of_1_positive_64_seed_22_43 (.cons log_factor_of_1_positive_256_seed_8_142 (.cons log_factor_of_1_positive_256_seed_8_143 (.cons log_factor_of_1_positive_256_seed_8_1 (.cons log_factor_of_1_positive_256_seed_8_145 (.cons log_factor_of_1_positive_256_seed_8_12 (.cons log_factor_of_1_positive_256_seed_8_147 (.cons log_factor_of_1_positive_256_seed_8_148 (.cons log_factor_of_1_positive_256_seed_8_129 (.cons log_factor_of_1_positive_256_seed_8_150 (.cons log_factor_of_1_positive_256_seed_8_151 (.cons log_factor_of_1_positive_256_seed_8_152 (.cons log_factor_of_1_positive_256_seed_8_153 (.cons log_factor_of_1_positive_256_seed_8_154 (.cons log_factor_of_1_positive_256_seed_8_155 (.cons log_factor_of_1_positive_256_seed_8_156 (.cons log_factor_of_1_positive_256_seed_8_157 (.cons log_factor_of_1_positive_256_seed_8_158 (.cons log_factor_of_1_positive_256_seed_8_159 (.cons log_factor_of_1_positive_256_seed_8_160 (.cons log_factor_of_1_positive_256_seed_8_161 (.cons log_factor_of_1_positive_256_seed_8_162 (.cons log_factor_of_1_positive_256_seed_8_163 (.cons log_factor_of_1_positive_256_seed_8_164 (.cons log_factor_of_1_positive_64_seed_22_57 (.cons log_factor_of_1_positive_256_seed_8_166 (.cons log_factor_of_1_positive_256_seed_8_57 (.cons log_factor_of_1_positive_256_seed_8_168 (.cons log_factor_of_1_positive_256_seed_8_169 (.cons log_factor_of_1_positive_256_seed_8_169 (.cons log_factor_of_1_positive_256_seed_8_171 (.cons log_factor_of_1_positive_256_seed_8_172 (.cons log_factor_of_1_positive_256_seed_8_173 (.cons log_factor_of_1_positive_256_seed_8_174 (.cons log_factor_of_1_positive_256_seed_8_175 (.cons log_factor_of_1_positive_256_seed_8_176 (.cons log_factor_of_1_positive_256_seed_8_177 (.cons log_factor_of_1_positive_256_seed_8_178 (.cons log_factor_of_1_positive_256_seed_8_179 (.cons log_factor_of_1_positive_256_seed_8_180 (.cons log_factor_of_1_positive_256_seed_8_181 (.cons log_factor_of_1_positive_256_seed_8_182 (.cons log_factor_of_1_positive_256_seed_8_183 (.cons log_factor_of_1_positive_256_seed_8_184 (.cons log_factor_of_1_positive_256_seed_8_185 (.cons log_factor_of_1_positive_256_seed_8_186 (.cons log_factor_of_1_positive_64_seed_22_19 (.cons log_factor_of_1_positive_256_seed_8_188 (.cons log_factor_of_1_positive_256_seed_8_189 (.cons log_factor_of_1_positive_256_seed_8_190 (.cons log_factor_of_1_positive_256_seed_8_35 (.cons log_factor_of_1_positive_256_seed_8_162 (.cons log_factor_of_1_positive_256_seed_8_193 (.cons log_factor_of_1_positive_256_seed_8_194 (.cons log_factor_of_1_positive_256_seed_8_195 (.cons log_factor_of_1_positive_256_seed_8_124 (.cons log_factor_of_1_positive_256_seed_8_197 (.cons log_factor_of_1_positive_256_seed_8_198 (.cons log_factor_of_1_positive_256_seed_8_199 (.cons log_factor_of_1_positive_256_seed_8_200 (.cons log_factor_of_1_positive_256_seed_8_201 (.cons log_factor_of_1_positive_256_seed_8_20 (.cons log_factor_of_1_positive_64_seed_22_39 (.cons log_factor_of_1_positive_256_seed_8_204 (.cons log_factor_of_1_positive_256_seed_8_68 (.cons log_factor_of_1_positive_256_seed_8_206 (.cons log_factor_of_1_positive_256_seed_8_207 (.cons log_factor_of_1_positive_256_seed_8_208 (.cons log_factor_of_1_positive_256_seed_8_78 (.cons log_factor_of_1_positive_256_seed_8_32 (.cons log_factor_of_1_positive_256_seed_8_211 (.cons log_factor_of_1_positive_256_seed_8_174 (.cons log_factor_of_1_positive_256_seed_8_213 (.cons log_factor_of_1_positive_256_seed_8_214 (.cons log_factor_of_1_positive_256_seed_8_215 (.cons log_factor_of_1_positive_256_seed_8_216 (.cons log_factor_of_1_positive_256_seed_8_27 (.cons log_factor_of_1_positive_256_seed_8_218 (.cons log_factor_of_1_positive_256_seed_8_219 (.cons log_factor_of_1_positive_256_seed_8_220 (.cons log_factor_of_1_positive_64_seed_22_49 (.cons log_factor_of_1_positive_256_seed_8_222 (.cons log_factor_of_1_positive_256_seed_8_223 (.cons log_factor_of_1_positive_256_seed_8_224 (.cons log_factor_of_1_positive_256_seed_8_200 (.cons log_factor_of_1_positive_256_seed_8_226 (.cons log_factor_of_1_positive_256_seed_8_227 (.cons log_factor_of_1_positive_256_seed_8_228 (.cons log_factor_of_1_positive_256_seed_8_229 (.cons log_factor_of_1_positive_256_seed_8_230 (.cons log_factor_of_1_positive_64_seed_22_15 (.cons log_factor_of_1_positive_256_seed_8_232 (.cons log_factor_of_1_positive_256_seed_8_233 (.cons log_factor_of_1_positive_256_seed_8_234 (.cons log_factor_of_1_positive_256_seed_8_11 (.cons log_factor_of_1_positive_256_seed_8_236 (.cons log_factor_of_1_positive_256_seed_8_237 (.cons log_factor_of_1_positive_256_seed_8_238 (.cons log_factor_of_1_positive_256_seed_8_239 (.cons log_factor_of_1_positive_256_seed_8_240 (.cons log_factor_of_1_positive_256_seed_8_241 (.cons log_factor_of_1_positive_256_seed_8_242 (.cons log_factor_of_1_positive_256_seed_8_243 (.cons log_factor_of_1_positive_256_seed_8_74 (.cons log_factor_of_1_positive_256_seed_8_245 (.cons log_factor_of_1_positive_256_seed_8_246 (.cons log_factor_of_1_positive_256_seed_8_247 (.cons log_factor_of_1_positive_256_seed_8_248 (.cons log_factor_of_1_positive_256_seed_8_226 (.cons log_factor_of_1_positive_256_seed_8_250 (.cons log_factor_of_1_positive_256_seed_8_251 (.cons log_factor_of_1_positive_256_seed_8_252 (.cons log_factor_of_1_positive_256_seed_8_253 (.cons log_factor_of_1_positive_256_seed_8_254 (.cons log_factor_of_1_positive_256_seed_8_255 .nil))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))))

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

def three_values_from_one : List ℚ :=
  [(1 : ℚ), (4278419646001971 / 2251799813685248 : ℚ),
    (13 / 4 : ℚ)]

theorem log_factor_of_the_least_three_values_from_one_0 :
    |Real.log (1 + ((1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ) : ℝ) * ((1 : ℚ) : ℝ)) - ((1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ) : ℝ)| ≤ ((1 / 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568 : ℚ) : ℝ) :=
  compressed_small_within (p := 1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_the_least_three_values_from_one_1 :
    |Real.log (1 + ((1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ) : ℝ) * ((4278419646001971 / 2251799813685248 : ℚ) : ℝ)) - ((4278419646001971 / 101201126653655309176247673359458653524778324882071059178450679013715169783997673445980191850718562247593538932158405955694904368692896738433506699970369254960758712138283180682233453871046608170619883839236372534281003741712346349309051677824579778170405028256179384776166707307615251266093163754323003131653853870546747392 : ℚ) : ℝ)| ≤ ((1 / 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568 : ℚ) : ℝ) :=
  compressed_small_within (p := 4278419646001971 / 101201126653655309176247673359458653524778324882071059178450679013715169783997673445980191850718562247593538932158405955694904368692896738433506699970369254960758712138283180682233453871046608170619883839236372534281003741712346349309051677824579778170405028256179384776166707307615251266093163754323003131653853870546747392) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_the_least_three_values_from_one_2 :
    |Real.log (1 + ((1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ) : ℝ) * ((13 / 4 : ℚ) : ℝ)) - ((13 / 179769313486231590772930519078902473361797697894230657273430081157732675805500963132708477322407536021120113879871393357658789768814416622492847430639474124377767893424865485276302219601246094119453082952085005768838150682342462881473913110540827237163350510684586298239947245938479716304835356329624224137216 : ℚ) : ℝ)| ≤ ((1 / 202402253307310618352495346718917307049556649764142118356901358027430339567995346891960383701437124495187077864316811911389808737385793476867013399940738509921517424276566361364466907742093216341239767678472745068562007483424692698618103355649159556340810056512358769552333414615230502532186327508646006263307707741093494784 : ℚ) : ℝ) :=
  compressed_small_within (p := 13 / 179769313486231590772930519078902473361797697894230657273430081157732675805500963132708477322407536021120113879871393357658789768814416622492847430639474124377767893424865485276302219601246094119453082952085005768838150682342462881473913110540827237163350510684586298239947245938479716304835356329624224137216) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem log_factor_of_the_least_three_values_from_one :
    EachWithin (compressed ((1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ) : ℝ) (three_values_from_one.map (↑) : List ℝ))
    [((1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ), (1 / 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568 : ℚ)),
    ((4278419646001971 / 101201126653655309176247673359458653524778324882071059178450679013715169783997673445980191850718562247593538932158405955694904368692896738433506699970369254960758712138283180682233453871046608170619883839236372534281003741712346349309051677824579778170405028256179384776166707307615251266093163754323003131653853870546747392 : ℚ), (1 / 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568 : ℚ)),
    ((13 / 179769313486231590772930519078902473361797697894230657273430081157732675805500963132708477322407536021120113879871393357658789768814416622492847430639474124377767893424865485276302219601246094119453082952085005768838150682342462881473913110540827237163350510684586298239947245938479716304835356329624224137216 : ℚ), (1 / 202402253307310618352495346718917307049556649764142118356901358027430339567995346891960383701437124495187077864316811911389808737385793476867013399940738509921517424276566361364466907742093216341239767678472745068562007483424692698618103355649159556340810056512358769552333414615230502532186327508646006263307707741093494784 : ℚ))] :=
  compressed_eachWithin (.cons log_factor_of_the_least_three_values_from_one_0 (.cons log_factor_of_the_least_three_values_from_one_1 (.cons log_factor_of_the_least_three_values_from_one_2 .nil)))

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
