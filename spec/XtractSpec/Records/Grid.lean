/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Grid
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536
import XtractSpec.Records.Series.signed_1024_seed_2
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.one_value
import XtractSpec.Records.Series.positive_4096_seed_3

/-!
# Certified values of the moments of a grid and the invariants of Hu

Written by `tests/reference/generate/lean_grid.py` with the records of
`tests/reference/values/lean_grid.json`. Each list is the series of that name
in `tests/reference/series`, in the form it has there: its prefix, then its
cycle taken a number of times. Every value is the double nearest the stored
decimal. A series that other modules take too is in a module of its name in
`Series`. A list named for a theorem is the expected values of that theorem
with their bounds, which the theorem of a record at a level of its record
states times a factor. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def grid_of_3_rows_of_4 : List ℚ :=
  [(1 : ℚ), (0 : ℚ),
    (5 / 2 : ℚ), (1 / 2 : ℚ),
    (3 : ℚ), (3 / 2 : ℚ),
    (0 : ℚ), (2 : ℚ),
    (1 / 4 : ℚ), (4 : ℚ),
    (1 : ℚ), (1 / 4 : ℚ)]

def grid_of_30_rows_cycle : List ℚ :=
  (List.replicate 160 [(1 / 2 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (3602879701896397 / 18014398509481984 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (5404319552844595 / 18014398509481984 : ℚ)]).flatten

def grid_moments_positive_1024_seed_1_expected : List (ℚ × ℚ) :=
  [((1424804891632599 / 274877906944 : ℚ), (1 / 2199023255552 : ℚ)),
    ((1364862266465321 / 17179869184 : ℚ), (1 / 137438953472 : ℚ)),
    ((2772222031733719 / 34359738368 : ℚ), (1 / 137438953472 : ℚ)),
    ((886799388859433 / 536870912 : ℚ), (1 / 8589934592 : ℚ)),
    ((5250720870820741 / 4294967296 : ℚ), (1 / 8589934592 : ℚ)),
    ((1692221 : ℚ), (1 / 8589934592 : ℚ)),
    ((2598921141527511 / 67108864 : ℚ), (1 / 268435456 : ℚ)),
    ((3380923845102797 / 134217728 : ℚ), (1 / 536870912 : ℚ)),
    ((25505097 : ℚ), (1 / 536870912 : ℚ)),
    ((668589171366953 / 16777216 : ℚ), (1 / 268435456 : ℚ))]

theorem grid_moments_positive_1024_seed_1 :
    EachWithin (gridMoments (positive_1024_seed_1.map (↑) : List ℝ) 32)
    grid_moments_positive_1024_seed_1_expected :=
  eachWithin_of_whole (gridMoments_cast_whole _ 32 (2 ^ 59) (by decide +kernel)) (by decide +kernel)

def grid_central_moments_positive_1024_seed_1_expected : List (ℚ × ℚ) :=
  [((1424804891632599 / 274877906944 : ℚ), (1 / 2199023255552 : ℚ)),
    ((7458516873625139 / 17179869184 : ℚ), (1 / 34359738368 : ℚ)),
    ((-7739419529959683 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ)),
    ((3748324010107113 / 8589934592 : ℚ), (1 / 34359738368 : ℚ)),
    ((7011930402543981 / 68719476736 : ℚ), (1 / 137438953472 : ℚ)),
    ((-3077352476220075 / 34359738368 : ℚ), (1 / 137438953472 : ℚ)),
    ((3798098160945027 / 549755813888 : ℚ), (1 / 2199023255552 : ℚ)),
    ((-2528821282001873 / 34359738368 : ℚ), (1 / 137438953472 : ℚ))]

theorem grid_central_moments_positive_1024_seed_1 :
    EachWithin (gridCentralMoments (positive_1024_seed_1.map (↑) : List ℝ) 32)
    grid_central_moments_positive_1024_seed_1_expected :=
  eachWithin_of_whole (gridCentralMoments_cast_whole _ 32 (2 ^ 59) (T := 2988032428097088336497) (A := 45797178109476492371753) (B := 46510167826355458721149) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem grid_moments_positive_1024_seed_1_times_65536 :
    EachWithin (gridMoments (positive_1024_seed_1_times_65536.map (↑) : List ℝ) 32)
    (scaled (2 ^ 16) grid_moments_positive_1024_seed_1_expected) :=
  eachWithin_scaled (by rw [positive_1024_seed_1_times_65536, map_cast_times, gridMoments_level])
    (by norm_num) grid_moments_positive_1024_seed_1

theorem grid_central_moments_positive_1024_seed_1_times_65536 :
    EachWithin (gridCentralMoments (positive_1024_seed_1_times_65536.map (↑) : List ℝ) 32)
    (scaled (2 ^ 16) grid_central_moments_positive_1024_seed_1_expected) :=
  eachWithin_scaled (by rw [positive_1024_seed_1_times_65536, map_cast_times, gridCentralMoments_level])
    (by norm_num) grid_central_moments_positive_1024_seed_1

theorem grid_moments_positive_1024_seed_1_over_65536 :
    EachWithin (gridMoments (positive_1024_seed_1_over_65536.map (↑) : List ℝ) 32)
    (scaled (1 / 2 ^ 16) grid_moments_positive_1024_seed_1_expected) :=
  eachWithin_scaled (by rw [positive_1024_seed_1_over_65536, map_cast_over, gridMoments_level])
    (by norm_num) grid_moments_positive_1024_seed_1

theorem grid_central_moments_positive_1024_seed_1_over_65536 :
    EachWithin (gridCentralMoments (positive_1024_seed_1_over_65536.map (↑) : List ℝ) 32)
    (scaled (1 / 2 ^ 16) grid_central_moments_positive_1024_seed_1_expected) :=
  eachWithin_scaled (by rw [positive_1024_seed_1_over_65536, map_cast_over, gridCentralMoments_level])
    (by norm_num) grid_central_moments_positive_1024_seed_1

theorem grid_moments_signed_1024_seed_2 :
    EachWithin (gridMoments (signed_1024_seed_2.map (↑) : List ℝ) 32)
    [((6324742726688441 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((-3300997789374231 / 70368744177664 : ℚ), (1 / 281474976710656 : ℚ)),
    ((2459574525986079 / 1099511627776 : ℚ), (1 / 4398046511104 : ℚ)),
    ((-7316065159070353 / 274877906944 : ℚ), (1 / 549755813888 : ℚ)),
    ((475937008380805 / 34359738368 : ℚ), (1 / 1099511627776 : ℚ)),
    ((971709550124073 / 34359738368 : ℚ), (1 / 549755813888 : ℚ)),
    ((-2483380176793109 / 2147483648 : ℚ), (1 / 8589934592 : ℚ)),
    ((7018628709498217 / 68719476736 : ℚ), (1 / 137438953472 : ℚ)),
    ((1197151180900269 / 17179869184 : ℚ), (1 / 137438953472 : ℚ)),
    ((3784726985121465 / 8589934592 : ℚ), (1 / 34359738368 : ℚ))] :=
  eachWithin_of_whole (gridMoments_cast_whole _ 32 (2 ^ 59) (by decide +kernel)) (by decide +kernel)

theorem grid_central_moments_signed_1024_seed_2 :
    EachWithin (gridCentralMoments (signed_1024_seed_2.map (↑) : List ℝ) 32)
    [((6324742726688441 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((-3659715050763085 / 137438953472 : ℚ), (1 / 549755813888 : ℚ)),
    ((7935916257963617 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ)),
    ((7796159499299433 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((-5056281238093441 / 4294967296 : ℚ), (1 / 8589934592 : ℚ)),
    ((7574254178426889 / 17179869184 : ℚ), (1 / 34359738368 : ℚ)),
    ((-2424160180787611 / 8589934592 : ℚ), (1 / 34359738368 : ℚ)),
    ((5335568071633223 / 68719476736 : ℚ), (1 / 137438953472 : ℚ))] :=
  eachWithin_of_whole (gridCentralMoments_cast_whole _ 32 (2 ^ 59) (T := 103624584834063410167) (A := -27041773890553701922) (B := 1289525409080189290933) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem grid_moments_constant_1024 :
    EachWithin (gridMoments (constant_1024.map (↑) : List ℝ) 32)
    [((2816 : ℚ), (0 : ℚ)),
    ((43648 : ℚ), (0 : ℚ)),
    ((43648 : ℚ), (0 : ℚ)),
    ((916608 : ℚ), (0 : ℚ)),
    ((676544 : ℚ), (0 : ℚ)),
    ((916608 : ℚ), (0 : ℚ)),
    ((21649408 : ℚ), (0 : ℚ)),
    ((14207424 : ℚ), (0 : ℚ)),
    ((14207424 : ℚ), (0 : ℚ)),
    ((21649408 : ℚ), (0 : ℚ))] :=
  eachWithin_of_whole (gridMoments_cast_whole _ 32 (2 ^ 2) (by decide +kernel)) (by decide +kernel)

theorem grid_central_moments_constant_1024 :
    EachWithin (gridCentralMoments (constant_1024.map (↑) : List ℝ) 32)
    [((2816 : ℚ), (0 : ℚ)),
    ((240064 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((240064 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_whole (gridCentralMoments_cast_whole _ 32 (2 ^ 2) (T := 11264) (A := 174592) (B := 174592) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem grid_moments_grid_of_3_rows_of_4 :
    EachWithin (gridMoments (grid_of_3_rows_of_4.map (↑) : List ℝ) 4)
    [((16 : ℚ), (0 : ℚ)),
    ((83 / 4 : ℚ), (0 : ℚ)),
    ((35 / 2 : ℚ), (0 : ℚ)),
    ((177 / 4 : ℚ), (0 : ℚ)),
    ((21 : ℚ), (0 : ℚ)),
    ((57 / 2 : ℚ), (0 : ℚ)),
    ((431 / 4 : ℚ), (0 : ℚ)),
    ((40 : ℚ), (0 : ℚ)),
    ((69 / 2 : ℚ), (0 : ℚ)),
    ((101 / 2 : ℚ), (0 : ℚ))] :=
  eachWithin_of_whole (gridMoments_cast_whole _ 4 (2 ^ 2) (by decide +kernel)) (by decide +kernel)

theorem grid_central_moments_grid_of_3_rows_of_4 :
    EachWithin (gridCentralMoments (grid_of_3_rows_of_4.map (↑) : List ℝ) 4)
    [((16 : ℚ), (0 : ℚ)),
    ((4439 / 256 : ℚ), (0 : ℚ)),
    ((-217 / 128 : ℚ), (0 : ℚ)),
    ((599 / 64 : ℚ), (0 : ℚ)),
    ((44139 / 8192 : ℚ), (0 : ℚ)),
    ((-16389 / 4096 : ℚ), (0 : ℚ)),
    ((2555 / 2048 : ℚ), (0 : ℚ)),
    ((-1173 / 1024 : ℚ), (0 : ℚ))] :=
  eachWithin_of_whole (gridCentralMoments_cast_whole _ 4 (2 ^ 2) (T := 64) (A := 83) (B := 70) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem grid_moments_grid_of_30_rows_cycle :
    EachWithin (gridMoments (grid_of_30_rows_cycle.map (↑) : List ℝ) 32)
    [((440 : ℚ), (1 / 35184372088832 : ℚ)),
    ((6688 : ℚ), (1 / 2199023255552 : ℚ)),
    ((12773 / 2 : ℚ), (1 / 2199023255552 : ℚ)),
    ((139128 : ℚ), (1 / 68719476736 : ℚ)),
    ((194177 / 2 : ℚ), (1 / 137438953472 : ℚ)),
    ((125661 : ℚ), (1 / 137438953472 : ℚ)),
    ((3253888 : ℚ), (1 / 4294967296 : ℚ)),
    ((4041997 / 2 : ℚ), (1 / 8589934592 : ℚ)),
    ((1910477 : ℚ), (1 / 8589934592 : ℚ)),
    ((2780818 : ℚ), (1 / 4294967296 : ℚ))] :=
  eachWithin_of_whole (gridMoments_cast_whole _ 32 (2 ^ 56) (by decide +kernel)) (by decide +kernel)

theorem grid_central_moments_grid_of_30_rows_cycle :
    EachWithin (gridCentralMoments (grid_of_30_rows_cycle.map (↑) : List ℝ) 32)
    [((440 : ℚ), (1 / 35184372088832 : ℚ)),
    ((5149892562177229 / 137438953472 : ℚ), (1 / 274877906944 : ℚ)),
    ((7712414361871977 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((2265159153278827 / 68719476736 : ℚ), (1 / 274877906944 : ℚ)),
    ((5944751508129055 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((5148881011479675 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((1129250418639265 / 35184372088832 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-7273573646244835 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  eachWithin_of_whole (gridCentralMoments_cast_whole _ 32 (2 ^ 56) (T := 31705341376688292640) (A := 481921188925662048000) (B := 460195824323226774870) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

theorem grid_moments_one_value :
    EachWithin (gridMoments (one_value.map (↑) : List ℝ) 1)
    [((5 / 4 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_whole (gridMoments_cast_whole _ 1 (2 ^ 2) (by decide +kernel)) (by decide +kernel)

theorem grid_central_moments_one_value :
    EachWithin (gridCentralMoments (one_value.map (↑) : List ℝ) 1)
    [((5 / 4 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_whole (gridCentralMoments_cast_whole _ 1 (2 ^ 2) (T := 5) (A := 0) (B := 0) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem grid_moments_positive_4096_seed_3 :
    EachWithin (gridMoments (positive_4096_seed_3.map (↑) : List ℝ) 64)
    [((2831427984110387 / 137438953472 : ℚ), (1 / 549755813888 : ℚ)),
    ((2745265915040891 / 4294967296 : ℚ), (1 / 17179869184 : ℚ)),
    ((2779237774912389 / 4294967296 : ℚ), (1 / 17179869184 : ℚ)),
    ((1808794752259195 / 67108864 : ℚ), (1 / 536870912 : ℚ)),
    ((5381889869972767 / 268435456 : ℚ), (1 / 536870912 : ℚ)),
    ((3668591474775163 / 134217728 : ℚ), (1 / 536870912 : ℚ)),
    ((2689863452930867 / 2097152 : ℚ), (1 / 8388608 : ℚ)),
    ((1773139508896727 / 2097152 : ℚ), (1 / 16777216 : ℚ)),
    ((7089823569999299 / 8388608 : ℚ), (1 / 16777216 : ℚ)),
    ((5449888360782889 / 4194304 : ℚ), (1 / 8388608 : ℚ))] :=
  eachWithin_of_whole (gridMoments_cast_whole _ 64 (2 ^ 59) (by decide +kernel)) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem grid_central_moments_positive_4096_seed_3 :
    EachWithin (gridCentralMoments (positive_4096_seed_3.map (↑) : List ℝ) 64)
    [((2831427984110387 / 137438953472 : ℚ), (1 / 549755813888 : ℚ)),
    ((7646909556648879 / 1073741824 : ℚ), (1 / 2147483648 : ℚ)),
    ((-7616410713181035 / 274877906944 : ℚ), (1 / 549755813888 : ℚ)),
    ((7524655317084401 / 1073741824 : ℚ), (1 / 2147483648 : ℚ)),
    ((4779641695450963 / 1073741824 : ℚ), (1 / 2147483648 : ℚ)),
    ((2644154121623207 / 4294967296 : ℚ), (1 / 17179869184 : ℚ)),
    ((-2427610244156715 / 2147483648 : ℚ), (1 / 8589934592 : ℚ)),
    ((4974081270120375 / 8589934592 : ℚ), (1 / 17179869184 : ℚ))] :=
  eachWithin_of_whole (gridCentralMoments_cast_whole _ 64 (2 ^ 59) (T := 11875869719466133474416) (A := 368463353872629401169989) (B := 373022979720516266827782) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)) (by decide +kernel)

def central_moments_above_zero : List ℚ :=
  [(440 : ℚ), (75001 / 2 : ℚ),
    (3249 / 4 : ℚ), (4528627260797747 / 137438953472 : ℚ),
    (4803 / 4 : ℚ), (2816069181059891 / 4398046511104 : ℚ),
    (2734705320604467 / 8796093022208 : ℚ), (3363625971692339 / 35184372088832 : ℚ)]

theorem normalised_moments_central_moments_above_zero :
    EachWithin (normalisedMoments (central_moments_above_zero.map (↑) : List ℝ))
    ([((6978811480421789 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((1209272329696425 / 288230376151711744 : ℚ), (1 / 2305843009213693952 : ℚ)),
    ((3065992935574805 / 18014398509481984 : ℚ), (1 / 72057594037927936 : ℚ))] ++
    [((5454320157923457 / 18446744073709551616 : ℚ), (1 / 36893488147419103232 : ℚ)),
    ((5817033016228839 / 36893488147419103232 : ℚ), (1 / 73786976294838206464 : ℚ)),
    ((5648963188335299 / 73786976294838206464 : ℚ), (1 / 147573952589676412928 : ℚ)),
    ((6948097533674553 / 295147905179352825856 : ℚ), (1 / 590295810358705651712 : ℚ))]) :=
  normalisedMoments_within (by decide +kernel) (by decide +kernel) (by decide +kernel)

def central_moments_of_a_sum_of_16 : List ℚ :=
  [(16 : ℚ), (35 / 2 : ℚ),
    (-7 / 4 : ℚ), (37 / 4 : ℚ),
    (11 / 2 : ℚ), (0 : ℚ),
    (5 / 4 : ℚ), (-1 : ℚ)]

theorem normalised_moments_central_moments_of_a_sum_of_16 :
    EachWithin (normalisedMoments (central_moments_of_a_sum_of_16.map (↑) : List ℝ))
    ([((35 / 512 : ℚ), (0 : ℚ)),
    ((-7 / 1024 : ℚ), (0 : ℚ)),
    ((37 / 1024 : ℚ), (0 : ℚ))] ++
    [((11 / 2048 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((5 / 4096 : ℚ), (0 : ℚ)),
    ((-1 / 1024 : ℚ), (0 : ℚ))]) :=
  normalisedMoments_within (by decide +kernel) (by decide +kernel) (by decide +kernel)

def central_moments_in_decimal : List ℚ :=
  [(440 : ℚ), (75001 / 2 : ℚ),
    (-3249 / 4 : ℚ), (4528627260797747 / 137438953472 : ℚ),
    (4803 / 4 : ℚ), (-2816069181059891 / 4398046511104 : ℚ),
    (2734705320604467 / 8796093022208 : ℚ), (-3363625971692339 / 35184372088832 : ℚ)]

theorem normalised_moments_central_moments_in_decimal :
    EachWithin (normalisedMoments (central_moments_in_decimal.map (↑) : List ℝ))
    ([((6978811480421789 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-1209272329696425 / 288230376151711744 : ℚ), (1 / 2305843009213693952 : ℚ)),
    ((3065992935574805 / 18014398509481984 : ℚ), (1 / 72057594037927936 : ℚ))] ++
    [((5454320157923457 / 18446744073709551616 : ℚ), (1 / 36893488147419103232 : ℚ)),
    ((-5817033016228839 / 36893488147419103232 : ℚ), (1 / 73786976294838206464 : ℚ)),
    ((5648963188335299 / 73786976294838206464 : ℚ), (1 / 147573952589676412928 : ℚ)),
    ((-6948097533674553 / 295147905179352825856 : ℚ), (1 / 590295810358705651712 : ℚ))]) :=
  normalisedMoments_within (by decide +kernel) (by decide +kernel) (by decide +kernel)

def central_moments_of_4 : List ℚ :=
  (List.replicate 8 [(4 : ℚ)]).flatten

theorem normalised_moments_central_moments_of_4 :
    EachWithin (normalisedMoments (central_moments_of_4.map (↑) : List ℝ))
    ([((1 / 4 : ℚ), (0 : ℚ)),
    ((1 / 4 : ℚ), (0 : ℚ)),
    ((1 / 4 : ℚ), (0 : ℚ))] ++
    [((1 / 8 : ℚ), (0 : ℚ)),
    ((1 / 8 : ℚ), (0 : ℚ)),
    ((1 / 8 : ℚ), (0 : ℚ)),
    ((1 / 8 : ℚ), (0 : ℚ))]) :=
  normalisedMoments_within (by decide +kernel) (by decide +kernel) (by decide +kernel)

def moments_above_zero : List ℚ :=
  [(3422735716801577 / 18014398509481984 : ℚ), (7493989779944505 / 576460752303423488 : ℚ),
    (7926335344172073 / 72057594037927936 : ℚ), (5908722711110091 / 144115188075855872 : ℚ),
    (3314649325744685 / 144115188075855872 : ℚ), (1224979098644775 / 72057594037927936 : ℚ),
    (5188146770730811 / 144115188075855872 : ℚ)]

theorem hu_moments_moments_above_zero :
    EachWithin (huMoments (moments_above_zero.map (↑) : List ℝ))
    [((5404319552844595 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8158072566598049 / 1152921504606846976 : ℚ), (1 / 2305843009213693952 : ℚ)),
    ((5483294675910165 / 4611686018427387904 : ℚ), (1 / 9223372036854775808 : ℚ)),
    ((1972936924758467 / 288230376151711744 : ℚ), (1 / 2305843009213693952 : ℚ)),
    ((5010854965864437 / 295147905179352825856 : ℚ), (1 / 590295810358705651712 : ℚ)),
    ((777456475730563 / 4611686018427387904 : ℚ), (1 / 73786976294838206464 : ℚ)),
    ((-5695596630141007 / 590295810358705651712 : ℚ), (1 / 1180591620717411303424 : ℚ))] :=
  eachWithin_of_rat (huMoments_cast _) (by decide +kernel)

def moments_in_powers_of_two : List ℚ :=
  [(1 / 2 : ℚ), (1 / 8 : ℚ),
    (1 / 4 : ℚ), (1 / 4 : ℚ),
    (-1 / 8 : ℚ), (1 / 16 : ℚ),
    (-3 / 8 : ℚ)]

theorem hu_moments_moments_in_powers_of_two :
    EachWithin (huMoments (moments_in_powers_of_two.map (↑) : List ℝ))
    [((3 / 4 : ℚ), (0 : ℚ)),
    ((1 / 8 : ℚ), (0 : ℚ)),
    ((1 / 256 : ℚ), (0 : ℚ)),
    ((89 / 256 : ℚ), (0 : ℚ)),
    ((-835 / 65536 : ℚ), (0 : ℚ)),
    ((-119 / 1024 : ℚ), (0 : ℚ)),
    ((11 / 8192 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (huMoments_cast _) (by decide +kernel)

def moments_in_decimal : List ℚ :=
  [(3422735716801577 / 18014398509481984 : ℚ), (7493989779944505 / 576460752303423488 : ℚ),
    (7926335344172073 / 72057594037927936 : ℚ), (5908722711110091 / 144115188075855872 : ℚ),
    (-3314649325744685 / 144115188075855872 : ℚ), (1224979098644775 / 72057594037927936 : ℚ),
    (-5188146770730811 / 144115188075855872 : ℚ)]

theorem hu_moments_moments_in_decimal :
    EachWithin (huMoments (moments_in_decimal.map (↑) : List ℝ))
    [((5404319552844595 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8158072566598049 / 1152921504606846976 : ℚ), (1 / 2305843009213693952 : ℚ)),
    ((5483294675910165 / 4611686018427387904 : ℚ), (1 / 9223372036854775808 : ℚ)),
    ((1972936924758467 / 288230376151711744 : ℚ), (1 / 2305843009213693952 : ℚ)),
    ((5010854965864437 / 295147905179352825856 : ℚ), (1 / 590295810358705651712 : ℚ)),
    ((-6910297903964185 / 36893488147419103232 : ℚ), (1 / 73786976294838206464 : ℚ)),
    ((5695596630141007 / 590295810358705651712 : ℚ), (1 / 1180591620717411303424 : ℚ))] :=
  eachWithin_of_rat (huMoments_cast _) (by decide +kernel)

def moments_of_a_quarter : List ℚ :=
  (List.replicate 7 [(1 / 4 : ℚ)]).flatten

theorem hu_moments_moments_of_a_quarter :
    EachWithin (huMoments (moments_of_a_quarter.map (↑) : List ℝ))
    [((1 / 2 : ℚ), (0 : ℚ)),
    ((1 / 4 : ℚ), (0 : ℚ)),
    ((1 / 2 : ℚ), (0 : ℚ)),
    ((1 / 2 : ℚ), (0 : ℚ)),
    ((1 / 4 : ℚ), (0 : ℚ)),
    ((1 / 4 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  eachWithin_of_rat (huMoments_cast _) (by decide +kernel)

end XtractSpec.Records
