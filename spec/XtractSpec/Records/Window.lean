/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Window

/-!
# Certified values of a windowed frame

Written by `tests/reference/generate/lean_window.py` with the records of
`tests/reference/values/lean_window.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def seven_values_of_both_signs : List ℚ :=
  [(3602879701896397 / 4503599627370496 : ℚ), (-5854679515581645 / 4503599627370496 : ℚ),
    (5 / 2 : ℚ), (8106479329266893 / 18014398509481984 : ℚ),
    (-3152519739159347 / 4503599627370496 : ℚ), (4278419646001971 / 2251799813685248 : ℚ),
    (-2476979795053773 / 1125899906842624 : ℚ)]

theorem windowed_hamming_seven_values_of_both_signs :
    EachWithin (windowed (window 1 7) (seven_values_of_both_signs.map (↑) : List ℝ))
    [((1152921504606847 / 18014398509481984 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-907475324915155 / 2251799813685248 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8669429282688205 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8106479329266893 / 18014398509481984 : ℚ), (0 : ℚ)),
    ((-2427440199152697 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((1326310090260611 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-6341068275337659 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ))] :=
  eachWithin_of_rat (windowed_of_rat (window_seven_cast (by decide)) _) (by decide +kernel)

theorem windowed_hann_seven_values_of_both_signs :
    EachWithin (windowed (window 2 7) (seven_values_of_both_signs.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((-5854679515581645 / 18014398509481984 : ℚ), (0 : ℚ)),
    ((15 / 8 : ℚ), (0 : ℚ)),
    ((8106479329266893 / 18014398509481984 : ℚ), (0 : ℚ)),
    ((-1182194902184755 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4278419646001971 / 9007199254740992 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (windowed_of_rat (window_seven_cast (by decide)) _) (by decide +kernel)

theorem windowed_bartlett_seven_values_of_both_signs :
    EachWithin (windowed (window 3 7) (seven_values_of_both_signs.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((-1951559838527215 / 4503599627370496 : ℚ), (0 : ℚ)),
    ((7505999378950827 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8106479329266893 / 18014398509481984 : ℚ), (0 : ℚ)),
    ((-8406719304424925 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((1426139882000657 / 2251799813685248 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (windowed_of_rat (window_cast_of_no_cosine (by decide) _) _) (by decide +kernel)

theorem windowed_triangular_seven_values_of_both_signs :
    EachWithin (windowed (window 4 7) (seven_values_of_both_signs.map (↑) : List ℝ))
    [((4117576802167311 / 36028797018963968 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-2509148363820705 / 4503599627370496 : ℚ), (0 : ℚ)),
    ((8042142191733029 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8106479329266893 / 18014398509481984 : ℚ), (0 : ℚ)),
    ((-9007199254740991 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((3667216839430261 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-5661668102980053 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ))] :=
  eachWithin_of_rat (windowed_of_rat (window_cast_of_no_cosine (by decide) _) _) (by decide +kernel)

theorem windowed_bartlett_hann_seven_values_of_both_signs :
    EachWithin (windowed (window 5 7) (seven_values_of_both_signs.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((-6323053876828177 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8219069319951155 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8106479329266893 / 18014398509481984 : ℚ), (0 : ℚ)),
    ((-4602678819172647 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4620693217682129 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (windowed_of_rat (window_seven_cast (by decide)) _) (by decide +kernel)

theorem windowed_blackman_seven_values_of_both_signs :
    EachWithin (windowed (window 6 7) (seven_values_of_both_signs.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((-6088866696204911 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((7093169413108531 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8106479329266893 / 18014398509481984 : ℚ), (0 : ℚ)),
    ((-3972174871340777 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((2224778215921025 / 9007199254740992 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (windowed_of_rat (window_seven_cast (by decide)) _) (by decide +kernel)

theorem windowed_blackman_harris_seven_values_of_both_signs :
    EachWithin (windowed (window 8 7) (seven_values_of_both_signs.map (↑) : List ℝ))
    [((1770887431076117 / 36893488147419103232 : ℚ), (1 / 295147905179352825856 : ℚ)),
    ((-2606269133156325 / 36028797018963968 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((2930576720022995 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8106479329266893 / 18014398509481984 : ℚ), (0 : ℚ)),
    ((-1641122963212877 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((3809162579228475 / 36028797018963968 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-2434970217729661 / 18446744073709551616 : ℚ), (1 / 73786976294838206464 : ℚ))] :=
  eachWithin_of_rat (windowed_of_rat (window_seven_cast (by decide)) _) (by decide +kernel)

def ten_values_of_both_signs : List ℚ :=
  [(7656119366529843 / 4503599627370496 : ℚ), (-3602879701896397 / 9007199254740992 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (2589569785738035 / 1125899906842624 : ℚ),
    (-3602879701896397 / 2251799813685248 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (-3152519739159347 / 1125899906842624 : ℚ), (2476979795053773 / 2251799813685248 : ℚ),
    (5854679515581645 / 9007199254740992 : ℚ), (-8106479329266893 / 9007199254740992 : ℚ)]

theorem windowed_bartlett_ten_values_of_both_signs :
    EachWithin (windowed (window 3 10) (ten_values_of_both_signs.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((-6405119470038039 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((7606079370670171 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((863189928579345 / 562949953421312 : ℚ), (0 : ℚ)),
    ((-6405119470038039 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6405119470038039 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-8406719304424925 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((275219977228197 / 562949953421312 : ℚ), (0 : ℚ)),
    ((5204159569405907 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (windowed_of_rat (window_cast_of_no_cosine (by decide) _) _) (by decide +kernel)

theorem windowed_triangular_ten_values_of_both_signs :
    EachWithin (windowed (window 4 10) (ten_values_of_both_signs.map (↑) : List ℝ))
    [((3062447746611937 / 18014398509481984 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-8646911284551353 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((4278419646001971 / 9007199254740992 : ℚ), (0 : ℚ)),
    ((3625397700033249 / 2251799813685248 : ℚ), (0 : ℚ)),
    ((-6485183463413515 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6485183463413515 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2206763817411543 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2476979795053773 / 4503599627370496 : ℚ), (0 : ℚ)),
    ((3512807709348987 / 18014398509481984 : ℚ), (0 : ℚ)),
    ((-3242591731706757 / 36028797018963968 : ℚ), (1 / 144115188075855872 : ℚ))] :=
  eachWithin_of_rat (windowed_of_rat (window_cast_of_no_cosine (by decide) _) _) (by decide +kernel)

end XtractSpec.Records
