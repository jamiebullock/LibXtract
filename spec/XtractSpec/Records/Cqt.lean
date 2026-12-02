/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Cqt

/-!
# Certified values of the constant-Q transform

Written by `tests/reference/generate/lean_cqt.py` with the records of
`tests/reference/values/lean_cqt.json`. Each list is the series of that name
in `tests/reference/series`, in the form it has there: its prefix, then its
cycle taken a number of times. Every value is the double nearest the stored
decimal. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def sixteen_complex_bins_for_the_constant_q_transform : List ℚ :=
  [(-9 / 8 : ℚ), (5 / 8 : ℚ),
    (-7 / 8 : ℚ), (7 / 8 : ℚ),
    (-5 / 8 : ℚ), (9 / 8 : ℚ),
    (-3 / 8 : ℚ), (11 / 8 : ℚ),
    (-1 / 8 : ℚ), (-13 / 8 : ℚ),
    (1 / 8 : ℚ), (-11 / 8 : ℚ),
    (3 / 8 : ℚ), (-9 / 8 : ℚ),
    (5 / 8 : ℚ), (-7 / 8 : ℚ),
    (-5 / 8 : ℚ), (5 / 8 : ℚ),
    (-7 / 8 : ℚ), (3 / 8 : ℚ),
    (-9 / 8 : ℚ), (1 / 8 : ℚ),
    (-11 / 8 : ℚ), (-1 / 8 : ℚ),
    (9 / 8 : ℚ), (-3 / 8 : ℚ),
    (7 / 8 : ℚ), (-5 / 8 : ℚ),
    (5 / 8 : ℚ), (-7 / 8 : ℚ),
    (3 / 8 : ℚ), (-9 / 8 : ℚ)]

theorem cqt_cosine_of_32_0 :
    Between (Real.cos (2 * Real.pi * (0 : ℕ) / (32 : ℕ))) ((1 : ℚ), (1 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_1 :
    Between (Real.cos (2 * Real.pi * (1 : ℕ) / (32 : ℕ))) ((98078528040323044912618223613423903 / 100000000000000000000000000000000000 : ℚ), (3064954001260095153519319487919497 / 3125000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_2 :
    Between (Real.cos (2 * Real.pi * (2 : ℕ) / (32 : ℕ))) ((23096988312782168903204579734919707 / 25000000000000000000000000000000000 : ℚ), (92387953251128675612818318939678829 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_3 :
    Between (Real.cos (2 * Real.pi * (3 : ℕ) / (32 : ℕ))) ((3325878449210180948315153510471623 / 4000000000000000000000000000000000 : ℚ), (5196685076890907731742427360111911 / 6250000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_4 :
    Between (Real.cos (2 * Real.pi * (4 : ℕ) / (32 : ℕ))) ((70710678118654752440084436210484903 / 100000000000000000000000000000000000 : ℚ), (8838834764831844055010554526310613 / 12500000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_5 :
    Between (Real.cos (2 * Real.pi * (5 : ℕ) / (32 : ℕ))) ((55557023301960222474283081394853287 / 100000000000000000000000000000000000 : ℚ), (6944627912745027809285385174356661 / 12500000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_6 :
    Between (Real.cos (2 * Real.pi * (6 : ℕ) / (32 : ℕ))) ((19134171618254488586422999201519943 / 50000000000000000000000000000000000 : ℚ), (38268343236508977172845998403039887 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_7 :
    Between (Real.cos (2 * Real.pi * (7 : ℕ) / (32 : ℕ))) ((1219314512600801674051780427981389 / 6250000000000000000000000000000000 : ℚ), (780361288064513071393139473908089 / 4000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_8 :
    Between (Real.cos (2 * Real.pi * (8 : ℕ) / (32 : ℕ))) ((-1 / 100000000000000000000000000000000000 : ℚ), (1 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_9 :
    Between (Real.cos (2 * Real.pi * (9 : ℕ) / (32 : ℕ))) ((-780361288064513071393139473908089 / 4000000000000000000000000000000000 : ℚ), (-1219314512600801674051780427981389 / 6250000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_10 :
    Between (Real.cos (2 * Real.pi * (10 : ℕ) / (32 : ℕ))) ((-38268343236508977172845998403039887 / 100000000000000000000000000000000000 : ℚ), (-19134171618254488586422999201519943 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_11 :
    Between (Real.cos (2 * Real.pi * (11 : ℕ) / (32 : ℕ))) ((-6944627912745027809285385174356661 / 12500000000000000000000000000000000 : ℚ), (-55557023301960222474283081394853287 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_12 :
    Between (Real.cos (2 * Real.pi * (12 : ℕ) / (32 : ℕ))) ((-8838834764831844055010554526310613 / 12500000000000000000000000000000000 : ℚ), (-70710678118654752440084436210484903 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_13 :
    Between (Real.cos (2 * Real.pi * (13 : ℕ) / (32 : ℕ))) ((-5196685076890907731742427360111911 / 6250000000000000000000000000000000 : ℚ), (-3325878449210180948315153510471623 / 4000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_14 :
    Between (Real.cos (2 * Real.pi * (14 : ℕ) / (32 : ℕ))) ((-92387953251128675612818318939678829 / 100000000000000000000000000000000000 : ℚ), (-23096988312782168903204579734919707 / 25000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_15 :
    Between (Real.cos (2 * Real.pi * (15 : ℕ) / (32 : ℕ))) ((-3064954001260095153519319487919497 / 3125000000000000000000000000000000 : ℚ), (-98078528040323044912618223613423903 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_16 :
    Between (Real.cos (2 * Real.pi * (16 : ℕ) / (32 : ℕ))) ((-100000000000000000000000000000000001 / 100000000000000000000000000000000000 : ℚ), (-99999999999999999999999999999999999 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_17 :
    Between (Real.cos (2 * Real.pi * (17 : ℕ) / (32 : ℕ))) ((-3064954001260095153519319487919497 / 3125000000000000000000000000000000 : ℚ), (-98078528040323044912618223613423903 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_18 :
    Between (Real.cos (2 * Real.pi * (18 : ℕ) / (32 : ℕ))) ((-92387953251128675612818318939678829 / 100000000000000000000000000000000000 : ℚ), (-23096988312782168903204579734919707 / 25000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_19 :
    Between (Real.cos (2 * Real.pi * (19 : ℕ) / (32 : ℕ))) ((-5196685076890907731742427360111911 / 6250000000000000000000000000000000 : ℚ), (-3325878449210180948315153510471623 / 4000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_20 :
    Between (Real.cos (2 * Real.pi * (20 : ℕ) / (32 : ℕ))) ((-8838834764831844055010554526310613 / 12500000000000000000000000000000000 : ℚ), (-70710678118654752440084436210484903 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_21 :
    Between (Real.cos (2 * Real.pi * (21 : ℕ) / (32 : ℕ))) ((-6944627912745027809285385174356661 / 12500000000000000000000000000000000 : ℚ), (-55557023301960222474283081394853287 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_22 :
    Between (Real.cos (2 * Real.pi * (22 : ℕ) / (32 : ℕ))) ((-38268343236508977172845998403039887 / 100000000000000000000000000000000000 : ℚ), (-19134171618254488586422999201519943 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_23 :
    Between (Real.cos (2 * Real.pi * (23 : ℕ) / (32 : ℕ))) ((-780361288064513071393139473908089 / 4000000000000000000000000000000000 : ℚ), (-1219314512600801674051780427981389 / 6250000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_24 :
    Between (Real.cos (2 * Real.pi * (24 : ℕ) / (32 : ℕ))) ((-1 / 100000000000000000000000000000000000 : ℚ), (1 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_25 :
    Between (Real.cos (2 * Real.pi * (25 : ℕ) / (32 : ℕ))) ((1219314512600801674051780427981389 / 6250000000000000000000000000000000 : ℚ), (780361288064513071393139473908089 / 4000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_26 :
    Between (Real.cos (2 * Real.pi * (26 : ℕ) / (32 : ℕ))) ((19134171618254488586422999201519943 / 50000000000000000000000000000000000 : ℚ), (38268343236508977172845998403039887 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_27 :
    Between (Real.cos (2 * Real.pi * (27 : ℕ) / (32 : ℕ))) ((55557023301960222474283081394853287 / 100000000000000000000000000000000000 : ℚ), (6944627912745027809285385174356661 / 12500000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_28 :
    Between (Real.cos (2 * Real.pi * (28 : ℕ) / (32 : ℕ))) ((70710678118654752440084436210484903 / 100000000000000000000000000000000000 : ℚ), (8838834764831844055010554526310613 / 12500000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_29 :
    Between (Real.cos (2 * Real.pi * (29 : ℕ) / (32 : ℕ))) ((3325878449210180948315153510471623 / 4000000000000000000000000000000000 : ℚ), (5196685076890907731742427360111911 / 6250000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_30 :
    Between (Real.cos (2 * Real.pi * (30 : ℕ) / (32 : ℕ))) ((23096988312782168903204579734919707 / 25000000000000000000000000000000000 : ℚ), (92387953251128675612818318939678829 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_32_31 :
    Between (Real.cos (2 * Real.pi * (31 : ℕ) / (32 : ℕ))) ((98078528040323044912618223613423903 / 100000000000000000000000000000000000 : ℚ), (3064954001260095153519319487919497 / 3125000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_sine_of_32_0 :
    Between (Real.sin (2 * Real.pi * (0 : ℕ) / (32 : ℕ))) ((0 : ℚ), (0 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_1 :
    Between (Real.sin (2 * Real.pi * (1 : ℕ) / (32 : ℕ))) ((1219314512600801674051780427981389 / 6250000000000000000000000000000000 : ℚ), (780361288064513071393139473908089 / 4000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_2 :
    Between (Real.sin (2 * Real.pi * (2 : ℕ) / (32 : ℕ))) ((19134171618254488586422999201519943 / 50000000000000000000000000000000000 : ℚ), (38268343236508977172845998403039887 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_3 :
    Between (Real.sin (2 * Real.pi * (3 : ℕ) / (32 : ℕ))) ((55557023301960222474283081394853287 / 100000000000000000000000000000000000 : ℚ), (6944627912745027809285385174356661 / 12500000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_4 :
    Between (Real.sin (2 * Real.pi * (4 : ℕ) / (32 : ℕ))) ((70710678118654752440084436210484903 / 100000000000000000000000000000000000 : ℚ), (8838834764831844055010554526310613 / 12500000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_5 :
    Between (Real.sin (2 * Real.pi * (5 : ℕ) / (32 : ℕ))) ((3325878449210180948315153510471623 / 4000000000000000000000000000000000 : ℚ), (5196685076890907731742427360111911 / 6250000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_6 :
    Between (Real.sin (2 * Real.pi * (6 : ℕ) / (32 : ℕ))) ((23096988312782168903204579734919707 / 25000000000000000000000000000000000 : ℚ), (92387953251128675612818318939678829 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_7 :
    Between (Real.sin (2 * Real.pi * (7 : ℕ) / (32 : ℕ))) ((98078528040323044912618223613423903 / 100000000000000000000000000000000000 : ℚ), (3064954001260095153519319487919497 / 3125000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_8 :
    Between (Real.sin (2 * Real.pi * (8 : ℕ) / (32 : ℕ))) ((99999999999999999999999999999999999 / 100000000000000000000000000000000000 : ℚ), (100000000000000000000000000000000001 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_9 :
    Between (Real.sin (2 * Real.pi * (9 : ℕ) / (32 : ℕ))) ((98078528040323044912618223613423903 / 100000000000000000000000000000000000 : ℚ), (3064954001260095153519319487919497 / 3125000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_10 :
    Between (Real.sin (2 * Real.pi * (10 : ℕ) / (32 : ℕ))) ((23096988312782168903204579734919707 / 25000000000000000000000000000000000 : ℚ), (92387953251128675612818318939678829 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_11 :
    Between (Real.sin (2 * Real.pi * (11 : ℕ) / (32 : ℕ))) ((3325878449210180948315153510471623 / 4000000000000000000000000000000000 : ℚ), (5196685076890907731742427360111911 / 6250000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_12 :
    Between (Real.sin (2 * Real.pi * (12 : ℕ) / (32 : ℕ))) ((70710678118654752440084436210484903 / 100000000000000000000000000000000000 : ℚ), (8838834764831844055010554526310613 / 12500000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_13 :
    Between (Real.sin (2 * Real.pi * (13 : ℕ) / (32 : ℕ))) ((55557023301960222474283081394853287 / 100000000000000000000000000000000000 : ℚ), (6944627912745027809285385174356661 / 12500000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_14 :
    Between (Real.sin (2 * Real.pi * (14 : ℕ) / (32 : ℕ))) ((19134171618254488586422999201519943 / 50000000000000000000000000000000000 : ℚ), (38268343236508977172845998403039887 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_15 :
    Between (Real.sin (2 * Real.pi * (15 : ℕ) / (32 : ℕ))) ((1219314512600801674051780427981389 / 6250000000000000000000000000000000 : ℚ), (780361288064513071393139473908089 / 4000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_16 :
    Between (Real.sin (2 * Real.pi * (16 : ℕ) / (32 : ℕ))) ((-1 / 100000000000000000000000000000000000 : ℚ), (1 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_17 :
    Between (Real.sin (2 * Real.pi * (17 : ℕ) / (32 : ℕ))) ((-780361288064513071393139473908089 / 4000000000000000000000000000000000 : ℚ), (-1219314512600801674051780427981389 / 6250000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_18 :
    Between (Real.sin (2 * Real.pi * (18 : ℕ) / (32 : ℕ))) ((-38268343236508977172845998403039887 / 100000000000000000000000000000000000 : ℚ), (-19134171618254488586422999201519943 / 50000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_19 :
    Between (Real.sin (2 * Real.pi * (19 : ℕ) / (32 : ℕ))) ((-6944627912745027809285385174356661 / 12500000000000000000000000000000000 : ℚ), (-55557023301960222474283081394853287 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_20 :
    Between (Real.sin (2 * Real.pi * (20 : ℕ) / (32 : ℕ))) ((-8838834764831844055010554526310613 / 12500000000000000000000000000000000 : ℚ), (-70710678118654752440084436210484903 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_21 :
    Between (Real.sin (2 * Real.pi * (21 : ℕ) / (32 : ℕ))) ((-5196685076890907731742427360111911 / 6250000000000000000000000000000000 : ℚ), (-3325878449210180948315153510471623 / 4000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_22 :
    Between (Real.sin (2 * Real.pi * (22 : ℕ) / (32 : ℕ))) ((-92387953251128675612818318939678829 / 100000000000000000000000000000000000 : ℚ), (-23096988312782168903204579734919707 / 25000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_23 :
    Between (Real.sin (2 * Real.pi * (23 : ℕ) / (32 : ℕ))) ((-3064954001260095153519319487919497 / 3125000000000000000000000000000000 : ℚ), (-98078528040323044912618223613423903 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_24 :
    Between (Real.sin (2 * Real.pi * (24 : ℕ) / (32 : ℕ))) ((-100000000000000000000000000000000001 / 100000000000000000000000000000000000 : ℚ), (-99999999999999999999999999999999999 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_25 :
    Between (Real.sin (2 * Real.pi * (25 : ℕ) / (32 : ℕ))) ((-3064954001260095153519319487919497 / 3125000000000000000000000000000000 : ℚ), (-98078528040323044912618223613423903 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_26 :
    Between (Real.sin (2 * Real.pi * (26 : ℕ) / (32 : ℕ))) ((-92387953251128675612818318939678829 / 100000000000000000000000000000000000 : ℚ), (-23096988312782168903204579734919707 / 25000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_27 :
    Between (Real.sin (2 * Real.pi * (27 : ℕ) / (32 : ℕ))) ((-5196685076890907731742427360111911 / 6250000000000000000000000000000000 : ℚ), (-3325878449210180948315153510471623 / 4000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_28 :
    Between (Real.sin (2 * Real.pi * (28 : ℕ) / (32 : ℕ))) ((-8838834764831844055010554526310613 / 12500000000000000000000000000000000 : ℚ), (-70710678118654752440084436210484903 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_29 :
    Between (Real.sin (2 * Real.pi * (29 : ℕ) / (32 : ℕ))) ((-6944627912745027809285385174356661 / 12500000000000000000000000000000000 : ℚ), (-55557023301960222474283081394853287 / 100000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_30 :
    Between (Real.sin (2 * Real.pi * (30 : ℕ) / (32 : ℕ))) ((-38268343236508977172845998403039887 / 100000000000000000000000000000000000 : ℚ), (-19134171618254488586422999201519943 / 50000000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_sine_of_32_31 :
    Between (Real.sin (2 * Real.pi * (31 : ℕ) / (32 : ℕ))) ((-780361288064513071393139473908089 / 4000000000000000000000000000000000 : ℚ), (-1219314512600801674051780427981389 / 6250000000000000000000000000000000 : ℚ)) :=
  between_sin_turn (by decide +kernel)

theorem cqt_cosine_of_31_0 :
    Between (Real.cos (2 * Real.pi * (0 : ℕ) / (31 : ℕ))) ((1 : ℚ), (1 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_1 :
    Between (Real.cos (2 * Real.pi * (1 : ℕ) / (31 : ℕ))) ((6122062132828090587112540267573567 / 6250000000000000000000000000000000 : ℚ), (97952994125249449393800644281177073 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_2 :
    Between (Real.cos (2 * Real.pi * (2 : ℕ) / (31 : ℕ))) ((18379156232404612582543763465563091 / 20000000000000000000000000000000000 : ℚ), (2871743161313220716022463041494233 / 3125000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_3 :
    Between (Real.cos (2 * Real.pi * (3 : ℕ) / (31 : ℕ))) ((82076344120727632636354456135537077 / 100000000000000000000000000000000000 : ℚ), (41038172060363816318177228067768539 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_4 :
    Between (Real.cos (2 * Real.pi * (4 : ℕ) / (31 : ℕ))) ((8612086488446082097510835047726771 / 12500000000000000000000000000000000 : ℚ), (68896691907568656780086680381814169 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_5 :
    Between (Real.cos (2 * Real.pi * (5 : ℕ) / (31 : ℕ))) ((3306025064543515358534327461951467 / 6250000000000000000000000000000000 : ℚ), (52896401032696245736549239391223473 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_6 :
    Between (Real.cos (2 * Real.pi * (6 : ℕ) / (31 : ℕ))) ((4341315660560253569273179443512653 / 12500000000000000000000000000000000 : ℚ), (1389221011379281142167417421924049 / 4000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_7 :
    Between (Real.cos (2 * Real.pi * (7 : ℕ) / (31 : ℕ))) ((3028555550091533273149352934544393 / 20000000000000000000000000000000000 : ℚ), (7571388875228833182873382336360983 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_8 :
    Between (Real.cos (2 * Real.pi * (8 : ℕ) / (31 : ℕ))) ((-5064916883871271227875185748519953 / 100000000000000000000000000000000000 : ℚ), (-316557305241954451742199109282497 / 6250000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_9 :
    Between (Real.cos (2 * Real.pi * (9 : ℕ) / (31 : ℕ))) ((-501305064517441078629604070531919 / 2000000000000000000000000000000000 : ℚ), (-25065253225872053931480203526595949 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_10 :
    Between (Real.cos (2 * Real.pi * (10 : ℕ) / (31 : ℕ))) ((-44039415155763430951617153371377607 / 100000000000000000000000000000000000 : ℚ), (-22019707577881715475808576685688803 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_11 :
    Between (Real.cos (2 * Real.pi * (11 : ℕ) / (31 : ℕ))) ((-61210598254766284414670562025986007 / 100000000000000000000000000000000000 : ℚ), (-30605299127383142207335281012993003 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_12 :
    Between (Real.cos (2 * Real.pi * (12 : ℕ) / (31 : ℕ))) ((-75875812269279090191325463636343719 / 100000000000000000000000000000000000 : ℚ), (-37937906134639545095662731818171859 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_13 :
    Between (Real.cos (2 * Real.pi * (13 : ℕ) / (31 : ℕ))) ((-87434661614458211882748466420065179 / 100000000000000000000000000000000000 : ℚ), (-43717330807229105941374233210032589 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_14 :
    Between (Real.cos (2 * Real.pi * (14 : ℕ) / (31 : ℕ))) ((-3816557025600195405903586880845203 / 4000000000000000000000000000000000 : ℚ), (-47706962820002442573794836010565037 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_15 :
    Between (Real.cos (2 * Real.pi * (15 : ℕ) / (31 : ℕ))) ((-1989738646783790292642706619767439 / 2000000000000000000000000000000000 : ℚ), (-99486932339189514632135330988371949 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_16 :
    Between (Real.cos (2 * Real.pi * (16 : ℕ) / (31 : ℕ))) ((-1989738646783790292642706619767439 / 2000000000000000000000000000000000 : ℚ), (-99486932339189514632135330988371949 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_17 :
    Between (Real.cos (2 * Real.pi * (17 : ℕ) / (31 : ℕ))) ((-3816557025600195405903586880845203 / 4000000000000000000000000000000000 : ℚ), (-47706962820002442573794836010565037 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_18 :
    Between (Real.cos (2 * Real.pi * (18 : ℕ) / (31 : ℕ))) ((-87434661614458211882748466420065179 / 100000000000000000000000000000000000 : ℚ), (-43717330807229105941374233210032589 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_19 :
    Between (Real.cos (2 * Real.pi * (19 : ℕ) / (31 : ℕ))) ((-75875812269279090191325463636343719 / 100000000000000000000000000000000000 : ℚ), (-37937906134639545095662731818171859 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_20 :
    Between (Real.cos (2 * Real.pi * (20 : ℕ) / (31 : ℕ))) ((-61210598254766284414670562025986007 / 100000000000000000000000000000000000 : ℚ), (-30605299127383142207335281012993003 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_21 :
    Between (Real.cos (2 * Real.pi * (21 : ℕ) / (31 : ℕ))) ((-44039415155763430951617153371377607 / 100000000000000000000000000000000000 : ℚ), (-22019707577881715475808576685688803 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_22 :
    Between (Real.cos (2 * Real.pi * (22 : ℕ) / (31 : ℕ))) ((-501305064517441078629604070531919 / 2000000000000000000000000000000000 : ℚ), (-25065253225872053931480203526595949 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_23 :
    Between (Real.cos (2 * Real.pi * (23 : ℕ) / (31 : ℕ))) ((-5064916883871271227875185748519953 / 100000000000000000000000000000000000 : ℚ), (-316557305241954451742199109282497 / 6250000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_24 :
    Between (Real.cos (2 * Real.pi * (24 : ℕ) / (31 : ℕ))) ((3028555550091533273149352934544393 / 20000000000000000000000000000000000 : ℚ), (7571388875228833182873382336360983 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_25 :
    Between (Real.cos (2 * Real.pi * (25 : ℕ) / (31 : ℕ))) ((4341315660560253569273179443512653 / 12500000000000000000000000000000000 : ℚ), (1389221011379281142167417421924049 / 4000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_26 :
    Between (Real.cos (2 * Real.pi * (26 : ℕ) / (31 : ℕ))) ((3306025064543515358534327461951467 / 6250000000000000000000000000000000 : ℚ), (52896401032696245736549239391223473 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_27 :
    Between (Real.cos (2 * Real.pi * (27 : ℕ) / (31 : ℕ))) ((8612086488446082097510835047726771 / 12500000000000000000000000000000000 : ℚ), (68896691907568656780086680381814169 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_28 :
    Between (Real.cos (2 * Real.pi * (28 : ℕ) / (31 : ℕ))) ((82076344120727632636354456135537077 / 100000000000000000000000000000000000 : ℚ), (41038172060363816318177228067768539 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_29 :
    Between (Real.cos (2 * Real.pi * (29 : ℕ) / (31 : ℕ))) ((18379156232404612582543763465563091 / 20000000000000000000000000000000000 : ℚ), (2871743161313220716022463041494233 / 3125000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_31_30 :
    Between (Real.cos (2 * Real.pi * (30 : ℕ) / (31 : ℕ))) ((6122062132828090587112540267573567 / 6250000000000000000000000000000000 : ℚ), (97952994125249449393800644281177073 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_0 :
    Between (Real.cos (2 * Real.pi * (0 : ℕ) / (15 : ℕ))) ((1 : ℚ), (1 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_1 :
    Between (Real.cos (2 * Real.pi * (1 : ℕ) / (15 : ℕ))) ((91354545764260089550212757198531717 / 100000000000000000000000000000000000 : ℚ), (45677272882130044775106378599265859 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_2 :
    Between (Real.cos (2 * Real.pi * (2 : ℕ) / (15 : ℕ))) ((66913060635885821382627333068678047 / 100000000000000000000000000000000000 : ℚ), (2091033144871431918207104158396189 / 3125000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_3 :
    Between (Real.cos (2 * Real.pi * (3 : ℕ) / (15 : ℕ))) ((6180339887498948482045868343656381 / 20000000000000000000000000000000000 : ℚ), (15450849718747371205114670859140953 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_4 :
    Between (Real.cos (2 * Real.pi * (4 : ℕ) / (15 : ℕ))) ((-2613211581691336784995853870062453 / 25000000000000000000000000000000000 : ℚ), (-10452846326765347139983415480249811 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_5 :
    Between (Real.cos (2 * Real.pi * (5 : ℕ) / (15 : ℕ))) ((-50000000000000000000000000000000001 / 100000000000000000000000000000000000 : ℚ), (-49999999999999999999999999999999999 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_6 :
    Between (Real.cos (2 * Real.pi * (6 : ℕ) / (15 : ℕ))) ((-40450849718747371205114670859140953 / 50000000000000000000000000000000000 : ℚ), (-16180339887498948482045868343656381 / 20000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_7 :
    Between (Real.cos (2 * Real.pi * (7 : ℕ) / (15 : ℕ))) ((-48907380036690281896428337393479977 / 50000000000000000000000000000000000 : ℚ), (-97814760073380563792856674786959953 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_8 :
    Between (Real.cos (2 * Real.pi * (8 : ℕ) / (15 : ℕ))) ((-48907380036690281896428337393479977 / 50000000000000000000000000000000000 : ℚ), (-97814760073380563792856674786959953 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_9 :
    Between (Real.cos (2 * Real.pi * (9 : ℕ) / (15 : ℕ))) ((-40450849718747371205114670859140953 / 50000000000000000000000000000000000 : ℚ), (-16180339887498948482045868343656381 / 20000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_10 :
    Between (Real.cos (2 * Real.pi * (10 : ℕ) / (15 : ℕ))) ((-50000000000000000000000000000000001 / 100000000000000000000000000000000000 : ℚ), (-49999999999999999999999999999999999 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_11 :
    Between (Real.cos (2 * Real.pi * (11 : ℕ) / (15 : ℕ))) ((-2613211581691336784995853870062453 / 25000000000000000000000000000000000 : ℚ), (-10452846326765347139983415480249811 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_12 :
    Between (Real.cos (2 * Real.pi * (12 : ℕ) / (15 : ℕ))) ((6180339887498948482045868343656381 / 20000000000000000000000000000000000 : ℚ), (15450849718747371205114670859140953 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_13 :
    Between (Real.cos (2 * Real.pi * (13 : ℕ) / (15 : ℕ))) ((66913060635885821382627333068678047 / 100000000000000000000000000000000000 : ℚ), (2091033144871431918207104158396189 / 3125000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_15_14 :
    Between (Real.cos (2 * Real.pi * (14 : ℕ) / (15 : ℕ))) ((91354545764260089550212757198531717 / 100000000000000000000000000000000000 : ℚ), (45677272882130044775106378599265859 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_7_0 :
    Between (Real.cos (2 * Real.pi * (0 : ℕ) / (7 : ℕ))) ((1 : ℚ), (1 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_7_1 :
    Between (Real.cos (2 * Real.pi * (1 : ℕ) / (7 : ℕ))) ((62348980185873353052500488400423981 / 100000000000000000000000000000000000 : ℚ), (31174490092936676526250244200211991 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_7_2 :
    Between (Real.cos (2 * Real.pi * (2 : ℕ) / (7 : ℕ))) ((-5563023348907860107222564112419869 / 25000000000000000000000000000000000 : ℚ), (-890083735825257617155610257987179 / 4000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_7_3 :
    Between (Real.cos (2 * Real.pi * (3 : ℕ) / (7 : ℕ))) ((-45048443395120956311805115975372253 / 50000000000000000000000000000000000 : ℚ), (-18019377358048382524722046390148901 / 20000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_7_4 :
    Between (Real.cos (2 * Real.pi * (4 : ℕ) / (7 : ℕ))) ((-45048443395120956311805115975372253 / 50000000000000000000000000000000000 : ℚ), (-18019377358048382524722046390148901 / 20000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_7_5 :
    Between (Real.cos (2 * Real.pi * (5 : ℕ) / (7 : ℕ))) ((-5563023348907860107222564112419869 / 25000000000000000000000000000000000 : ℚ), (-890083735825257617155610257987179 / 4000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_7_6 :
    Between (Real.cos (2 * Real.pi * (6 : ℕ) / (7 : ℕ))) ((62348980185873353052500488400423981 / 100000000000000000000000000000000000 : ℚ), (31174490092936676526250244200211991 / 50000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_3_0 :
    Between (Real.cos (2 * Real.pi * (0 : ℕ) / (3 : ℕ))) ((1 : ℚ), (1 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_3_1 :
    Between (Real.cos (2 * Real.pi * (1 : ℕ) / (3 : ℕ))) ((-50000000000000000000000000000000001 / 100000000000000000000000000000000000 : ℚ), (-49999999999999999999999999999999999 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_cosine_of_3_2 :
    Between (Real.cos (2 * Real.pi * (2 : ℕ) / (3 : ℕ))) ((-50000000000000000000000000000000001 / 100000000000000000000000000000000000 : ℚ), (-49999999999999999999999999999999999 / 100000000000000000000000000000000000 : ℚ)) :=
  between_cos_turn (by decide +kernel)

theorem cqt_of_four_octaves_band_0 :
    |cqtBand (cqtKernelOf 32 ((32 : ℚ) : ℝ) ((1 : ℚ) : ℝ) 1 0) ((0 : ℚ) : ℝ)
      (sixteen_complex_bins_for_the_constant_q_transform.map (↑) : List ℝ) - ((2481152030829527 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  cqtBand_one_within (p := 1) (length := 32) (expected := (2481152030829527 / 1125899906842624, 1 / 4503599627370496))
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (.cons cqt_cosine_of_31_0 (.cons cqt_cosine_of_31_1 (.cons cqt_cosine_of_31_2 (.cons cqt_cosine_of_31_3 (.cons cqt_cosine_of_31_4 (.cons cqt_cosine_of_31_5 (.cons cqt_cosine_of_31_6 (.cons cqt_cosine_of_31_7 (.cons cqt_cosine_of_31_8 (.cons cqt_cosine_of_31_9 (.cons cqt_cosine_of_31_10 (.cons cqt_cosine_of_31_11 (.cons cqt_cosine_of_31_12 (.cons cqt_cosine_of_31_13 (.cons cqt_cosine_of_31_14 (.cons cqt_cosine_of_31_15 (.cons cqt_cosine_of_31_16 (.cons cqt_cosine_of_31_17 (.cons cqt_cosine_of_31_18 (.cons cqt_cosine_of_31_19 (.cons cqt_cosine_of_31_20 (.cons cqt_cosine_of_31_21 (.cons cqt_cosine_of_31_22 (.cons cqt_cosine_of_31_23 (.cons cqt_cosine_of_31_24 (.cons cqt_cosine_of_31_25 (.cons cqt_cosine_of_31_26 (.cons cqt_cosine_of_31_27 (.cons cqt_cosine_of_31_28 (.cons cqt_cosine_of_31_29 (.cons cqt_cosine_of_31_30 .nil)))))))))))))))))))))))))))))))
    (.cons cqt_cosine_of_32_0 (.cons cqt_cosine_of_32_1 (.cons cqt_cosine_of_32_2 (.cons cqt_cosine_of_32_3 (.cons cqt_cosine_of_32_4 (.cons cqt_cosine_of_32_5 (.cons cqt_cosine_of_32_6 (.cons cqt_cosine_of_32_7 (.cons cqt_cosine_of_32_8 (.cons cqt_cosine_of_32_9 (.cons cqt_cosine_of_32_10 (.cons cqt_cosine_of_32_11 (.cons cqt_cosine_of_32_12 (.cons cqt_cosine_of_32_13 (.cons cqt_cosine_of_32_14 (.cons cqt_cosine_of_32_15 (.cons cqt_cosine_of_32_16 (.cons cqt_cosine_of_32_17 (.cons cqt_cosine_of_32_18 (.cons cqt_cosine_of_32_19 (.cons cqt_cosine_of_32_20 (.cons cqt_cosine_of_32_21 (.cons cqt_cosine_of_32_22 (.cons cqt_cosine_of_32_23 (.cons cqt_cosine_of_32_24 (.cons cqt_cosine_of_32_25 (.cons cqt_cosine_of_32_26 (.cons cqt_cosine_of_32_27 (.cons cqt_cosine_of_32_28 (.cons cqt_cosine_of_32_29 (.cons cqt_cosine_of_32_30 (.cons cqt_cosine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (.cons cqt_sine_of_32_0 (.cons cqt_sine_of_32_1 (.cons cqt_sine_of_32_2 (.cons cqt_sine_of_32_3 (.cons cqt_sine_of_32_4 (.cons cqt_sine_of_32_5 (.cons cqt_sine_of_32_6 (.cons cqt_sine_of_32_7 (.cons cqt_sine_of_32_8 (.cons cqt_sine_of_32_9 (.cons cqt_sine_of_32_10 (.cons cqt_sine_of_32_11 (.cons cqt_sine_of_32_12 (.cons cqt_sine_of_32_13 (.cons cqt_sine_of_32_14 (.cons cqt_sine_of_32_15 (.cons cqt_sine_of_32_16 (.cons cqt_sine_of_32_17 (.cons cqt_sine_of_32_18 (.cons cqt_sine_of_32_19 (.cons cqt_sine_of_32_20 (.cons cqt_sine_of_32_21 (.cons cqt_sine_of_32_22 (.cons cqt_sine_of_32_23 (.cons cqt_sine_of_32_24 (.cons cqt_sine_of_32_25 (.cons cqt_sine_of_32_26 (.cons cqt_sine_of_32_27 (.cons cqt_sine_of_32_28 (.cons cqt_sine_of_32_29 (.cons cqt_sine_of_32_30 (.cons cqt_sine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (by decide +kernel) (by decide +kernel)

theorem cqt_of_four_octaves_band_1 :
    |cqtBand (cqtKernelOf 32 ((32 : ℚ) : ℝ) ((1 : ℚ) : ℝ) 1 1) ((0 : ℚ) : ℝ)
      (sixteen_complex_bins_for_the_constant_q_transform.map (↑) : List ℝ) - ((1219808260029389 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  cqtBand_one_within (p := 2) (length := 16) (expected := (1219808260029389 / 281474976710656, 1 / 2251799813685248))
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (.cons cqt_cosine_of_15_0 (.cons cqt_cosine_of_15_1 (.cons cqt_cosine_of_15_2 (.cons cqt_cosine_of_15_3 (.cons cqt_cosine_of_15_4 (.cons cqt_cosine_of_15_5 (.cons cqt_cosine_of_15_6 (.cons cqt_cosine_of_15_7 (.cons cqt_cosine_of_15_8 (.cons cqt_cosine_of_15_9 (.cons cqt_cosine_of_15_10 (.cons cqt_cosine_of_15_11 (.cons cqt_cosine_of_15_12 (.cons cqt_cosine_of_15_13 (.cons cqt_cosine_of_15_14 .nil)))))))))))))))
    (.cons cqt_cosine_of_32_0 (.cons cqt_cosine_of_32_1 (.cons cqt_cosine_of_32_2 (.cons cqt_cosine_of_32_3 (.cons cqt_cosine_of_32_4 (.cons cqt_cosine_of_32_5 (.cons cqt_cosine_of_32_6 (.cons cqt_cosine_of_32_7 (.cons cqt_cosine_of_32_8 (.cons cqt_cosine_of_32_9 (.cons cqt_cosine_of_32_10 (.cons cqt_cosine_of_32_11 (.cons cqt_cosine_of_32_12 (.cons cqt_cosine_of_32_13 (.cons cqt_cosine_of_32_14 (.cons cqt_cosine_of_32_15 (.cons cqt_cosine_of_32_16 (.cons cqt_cosine_of_32_17 (.cons cqt_cosine_of_32_18 (.cons cqt_cosine_of_32_19 (.cons cqt_cosine_of_32_20 (.cons cqt_cosine_of_32_21 (.cons cqt_cosine_of_32_22 (.cons cqt_cosine_of_32_23 (.cons cqt_cosine_of_32_24 (.cons cqt_cosine_of_32_25 (.cons cqt_cosine_of_32_26 (.cons cqt_cosine_of_32_27 (.cons cqt_cosine_of_32_28 (.cons cqt_cosine_of_32_29 (.cons cqt_cosine_of_32_30 (.cons cqt_cosine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (.cons cqt_sine_of_32_0 (.cons cqt_sine_of_32_1 (.cons cqt_sine_of_32_2 (.cons cqt_sine_of_32_3 (.cons cqt_sine_of_32_4 (.cons cqt_sine_of_32_5 (.cons cqt_sine_of_32_6 (.cons cqt_sine_of_32_7 (.cons cqt_sine_of_32_8 (.cons cqt_sine_of_32_9 (.cons cqt_sine_of_32_10 (.cons cqt_sine_of_32_11 (.cons cqt_sine_of_32_12 (.cons cqt_sine_of_32_13 (.cons cqt_sine_of_32_14 (.cons cqt_sine_of_32_15 (.cons cqt_sine_of_32_16 (.cons cqt_sine_of_32_17 (.cons cqt_sine_of_32_18 (.cons cqt_sine_of_32_19 (.cons cqt_sine_of_32_20 (.cons cqt_sine_of_32_21 (.cons cqt_sine_of_32_22 (.cons cqt_sine_of_32_23 (.cons cqt_sine_of_32_24 (.cons cqt_sine_of_32_25 (.cons cqt_sine_of_32_26 (.cons cqt_sine_of_32_27 (.cons cqt_sine_of_32_28 (.cons cqt_sine_of_32_29 (.cons cqt_sine_of_32_30 (.cons cqt_sine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (by decide +kernel) (by decide +kernel)

theorem cqt_of_four_octaves_band_2 :
    |cqtBand (cqtKernelOf 32 ((32 : ℚ) : ℝ) ((1 : ℚ) : ℝ) 1 2) ((0 : ℚ) : ℝ)
      (sixteen_complex_bins_for_the_constant_q_transform.map (↑) : List ℝ) - ((1591957325648465 / 281474976710656 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  cqtBand_one_within (p := 4) (length := 8) (expected := (1591957325648465 / 281474976710656, 1 / 2251799813685248))
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (.cons cqt_cosine_of_7_0 (.cons cqt_cosine_of_7_1 (.cons cqt_cosine_of_7_2 (.cons cqt_cosine_of_7_3 (.cons cqt_cosine_of_7_4 (.cons cqt_cosine_of_7_5 (.cons cqt_cosine_of_7_6 .nil)))))))
    (.cons cqt_cosine_of_32_0 (.cons cqt_cosine_of_32_1 (.cons cqt_cosine_of_32_2 (.cons cqt_cosine_of_32_3 (.cons cqt_cosine_of_32_4 (.cons cqt_cosine_of_32_5 (.cons cqt_cosine_of_32_6 (.cons cqt_cosine_of_32_7 (.cons cqt_cosine_of_32_8 (.cons cqt_cosine_of_32_9 (.cons cqt_cosine_of_32_10 (.cons cqt_cosine_of_32_11 (.cons cqt_cosine_of_32_12 (.cons cqt_cosine_of_32_13 (.cons cqt_cosine_of_32_14 (.cons cqt_cosine_of_32_15 (.cons cqt_cosine_of_32_16 (.cons cqt_cosine_of_32_17 (.cons cqt_cosine_of_32_18 (.cons cqt_cosine_of_32_19 (.cons cqt_cosine_of_32_20 (.cons cqt_cosine_of_32_21 (.cons cqt_cosine_of_32_22 (.cons cqt_cosine_of_32_23 (.cons cqt_cosine_of_32_24 (.cons cqt_cosine_of_32_25 (.cons cqt_cosine_of_32_26 (.cons cqt_cosine_of_32_27 (.cons cqt_cosine_of_32_28 (.cons cqt_cosine_of_32_29 (.cons cqt_cosine_of_32_30 (.cons cqt_cosine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (.cons cqt_sine_of_32_0 (.cons cqt_sine_of_32_1 (.cons cqt_sine_of_32_2 (.cons cqt_sine_of_32_3 (.cons cqt_sine_of_32_4 (.cons cqt_sine_of_32_5 (.cons cqt_sine_of_32_6 (.cons cqt_sine_of_32_7 (.cons cqt_sine_of_32_8 (.cons cqt_sine_of_32_9 (.cons cqt_sine_of_32_10 (.cons cqt_sine_of_32_11 (.cons cqt_sine_of_32_12 (.cons cqt_sine_of_32_13 (.cons cqt_sine_of_32_14 (.cons cqt_sine_of_32_15 (.cons cqt_sine_of_32_16 (.cons cqt_sine_of_32_17 (.cons cqt_sine_of_32_18 (.cons cqt_sine_of_32_19 (.cons cqt_sine_of_32_20 (.cons cqt_sine_of_32_21 (.cons cqt_sine_of_32_22 (.cons cqt_sine_of_32_23 (.cons cqt_sine_of_32_24 (.cons cqt_sine_of_32_25 (.cons cqt_sine_of_32_26 (.cons cqt_sine_of_32_27 (.cons cqt_sine_of_32_28 (.cons cqt_sine_of_32_29 (.cons cqt_sine_of_32_30 (.cons cqt_sine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (by decide +kernel) (by decide +kernel)

theorem cqt_of_four_octaves_band_3 :
    |cqtBand (cqtKernelOf 32 ((32 : ℚ) : ℝ) ((1 : ℚ) : ℝ) 1 3) ((0 : ℚ) : ℝ)
      (sixteen_complex_bins_for_the_constant_q_transform.map (↑) : List ℝ) - ((4868247195408835 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  cqtBand_one_within (p := 8) (length := 4) (expected := (4868247195408835 / 1125899906842624, 1 / 2251799813685248))
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (.cons cqt_cosine_of_3_0 (.cons cqt_cosine_of_3_1 (.cons cqt_cosine_of_3_2 .nil)))
    (.cons cqt_cosine_of_32_0 (.cons cqt_cosine_of_32_1 (.cons cqt_cosine_of_32_2 (.cons cqt_cosine_of_32_3 (.cons cqt_cosine_of_32_4 (.cons cqt_cosine_of_32_5 (.cons cqt_cosine_of_32_6 (.cons cqt_cosine_of_32_7 (.cons cqt_cosine_of_32_8 (.cons cqt_cosine_of_32_9 (.cons cqt_cosine_of_32_10 (.cons cqt_cosine_of_32_11 (.cons cqt_cosine_of_32_12 (.cons cqt_cosine_of_32_13 (.cons cqt_cosine_of_32_14 (.cons cqt_cosine_of_32_15 (.cons cqt_cosine_of_32_16 (.cons cqt_cosine_of_32_17 (.cons cqt_cosine_of_32_18 (.cons cqt_cosine_of_32_19 (.cons cqt_cosine_of_32_20 (.cons cqt_cosine_of_32_21 (.cons cqt_cosine_of_32_22 (.cons cqt_cosine_of_32_23 (.cons cqt_cosine_of_32_24 (.cons cqt_cosine_of_32_25 (.cons cqt_cosine_of_32_26 (.cons cqt_cosine_of_32_27 (.cons cqt_cosine_of_32_28 (.cons cqt_cosine_of_32_29 (.cons cqt_cosine_of_32_30 (.cons cqt_cosine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (.cons cqt_sine_of_32_0 (.cons cqt_sine_of_32_1 (.cons cqt_sine_of_32_2 (.cons cqt_sine_of_32_3 (.cons cqt_sine_of_32_4 (.cons cqt_sine_of_32_5 (.cons cqt_sine_of_32_6 (.cons cqt_sine_of_32_7 (.cons cqt_sine_of_32_8 (.cons cqt_sine_of_32_9 (.cons cqt_sine_of_32_10 (.cons cqt_sine_of_32_11 (.cons cqt_sine_of_32_12 (.cons cqt_sine_of_32_13 (.cons cqt_sine_of_32_14 (.cons cqt_sine_of_32_15 (.cons cqt_sine_of_32_16 (.cons cqt_sine_of_32_17 (.cons cqt_sine_of_32_18 (.cons cqt_sine_of_32_19 (.cons cqt_sine_of_32_20 (.cons cqt_sine_of_32_21 (.cons cqt_sine_of_32_22 (.cons cqt_sine_of_32_23 (.cons cqt_sine_of_32_24 (.cons cqt_sine_of_32_25 (.cons cqt_sine_of_32_26 (.cons cqt_sine_of_32_27 (.cons cqt_sine_of_32_28 (.cons cqt_sine_of_32_29 (.cons cqt_sine_of_32_30 (.cons cqt_sine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (by decide +kernel) (by decide +kernel)

theorem cqt_of_four_octaves :
    EachWithin (cqt 32 ((32 : ℚ) : ℝ) ((1 : ℚ) : ℝ) 1 4 ((0 : ℚ) : ℝ)
      (sixteen_complex_bins_for_the_constant_q_transform.map (↑) : List ℝ))
    ([((2481152030829527 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)), ((1219808260029389 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)), ((1591957325648465 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)), ((4868247195408835 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] ++
      [((1 : ℚ), (0 : ℚ)), ((2 : ℚ), (0 : ℚ)), ((4 : ℚ), (0 : ℚ)), ((8 : ℚ), (0 : ℚ))]) :=
  cqt_within (.cons cqt_of_four_octaves_band_0 (.cons cqt_of_four_octaves_band_1 (.cons cqt_of_four_octaves_band_2 (.cons cqt_of_four_octaves_band_3 .nil))))
    (by decide +kernel)

theorem cqt_of_four_octaves_above_a_hundredth_band_0 :
    |cqtBand (cqtKernelOf 32 ((32 : ℚ) : ℝ) ((1 : ℚ) : ℝ) 1 0) ((5764607523034235 / 576460752303423488 : ℚ) : ℝ)
      (sixteen_complex_bins_for_the_constant_q_transform.map (↑) : List ℝ) - ((2486916128641087 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  cqtBand_one_within (p := 1) (length := 32) (expected := (2486916128641087 / 1125899906842624, 1 / 4503599627370496))
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (.cons cqt_cosine_of_31_0 (.cons cqt_cosine_of_31_1 (.cons cqt_cosine_of_31_2 (.cons cqt_cosine_of_31_3 (.cons cqt_cosine_of_31_4 (.cons cqt_cosine_of_31_5 (.cons cqt_cosine_of_31_6 (.cons cqt_cosine_of_31_7 (.cons cqt_cosine_of_31_8 (.cons cqt_cosine_of_31_9 (.cons cqt_cosine_of_31_10 (.cons cqt_cosine_of_31_11 (.cons cqt_cosine_of_31_12 (.cons cqt_cosine_of_31_13 (.cons cqt_cosine_of_31_14 (.cons cqt_cosine_of_31_15 (.cons cqt_cosine_of_31_16 (.cons cqt_cosine_of_31_17 (.cons cqt_cosine_of_31_18 (.cons cqt_cosine_of_31_19 (.cons cqt_cosine_of_31_20 (.cons cqt_cosine_of_31_21 (.cons cqt_cosine_of_31_22 (.cons cqt_cosine_of_31_23 (.cons cqt_cosine_of_31_24 (.cons cqt_cosine_of_31_25 (.cons cqt_cosine_of_31_26 (.cons cqt_cosine_of_31_27 (.cons cqt_cosine_of_31_28 (.cons cqt_cosine_of_31_29 (.cons cqt_cosine_of_31_30 .nil)))))))))))))))))))))))))))))))
    (.cons cqt_cosine_of_32_0 (.cons cqt_cosine_of_32_1 (.cons cqt_cosine_of_32_2 (.cons cqt_cosine_of_32_3 (.cons cqt_cosine_of_32_4 (.cons cqt_cosine_of_32_5 (.cons cqt_cosine_of_32_6 (.cons cqt_cosine_of_32_7 (.cons cqt_cosine_of_32_8 (.cons cqt_cosine_of_32_9 (.cons cqt_cosine_of_32_10 (.cons cqt_cosine_of_32_11 (.cons cqt_cosine_of_32_12 (.cons cqt_cosine_of_32_13 (.cons cqt_cosine_of_32_14 (.cons cqt_cosine_of_32_15 (.cons cqt_cosine_of_32_16 (.cons cqt_cosine_of_32_17 (.cons cqt_cosine_of_32_18 (.cons cqt_cosine_of_32_19 (.cons cqt_cosine_of_32_20 (.cons cqt_cosine_of_32_21 (.cons cqt_cosine_of_32_22 (.cons cqt_cosine_of_32_23 (.cons cqt_cosine_of_32_24 (.cons cqt_cosine_of_32_25 (.cons cqt_cosine_of_32_26 (.cons cqt_cosine_of_32_27 (.cons cqt_cosine_of_32_28 (.cons cqt_cosine_of_32_29 (.cons cqt_cosine_of_32_30 (.cons cqt_cosine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (.cons cqt_sine_of_32_0 (.cons cqt_sine_of_32_1 (.cons cqt_sine_of_32_2 (.cons cqt_sine_of_32_3 (.cons cqt_sine_of_32_4 (.cons cqt_sine_of_32_5 (.cons cqt_sine_of_32_6 (.cons cqt_sine_of_32_7 (.cons cqt_sine_of_32_8 (.cons cqt_sine_of_32_9 (.cons cqt_sine_of_32_10 (.cons cqt_sine_of_32_11 (.cons cqt_sine_of_32_12 (.cons cqt_sine_of_32_13 (.cons cqt_sine_of_32_14 (.cons cqt_sine_of_32_15 (.cons cqt_sine_of_32_16 (.cons cqt_sine_of_32_17 (.cons cqt_sine_of_32_18 (.cons cqt_sine_of_32_19 (.cons cqt_sine_of_32_20 (.cons cqt_sine_of_32_21 (.cons cqt_sine_of_32_22 (.cons cqt_sine_of_32_23 (.cons cqt_sine_of_32_24 (.cons cqt_sine_of_32_25 (.cons cqt_sine_of_32_26 (.cons cqt_sine_of_32_27 (.cons cqt_sine_of_32_28 (.cons cqt_sine_of_32_29 (.cons cqt_sine_of_32_30 (.cons cqt_sine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (by decide +kernel) (by decide +kernel)

theorem cqt_of_four_octaves_above_a_hundredth_band_1 :
    |cqtBand (cqtKernelOf 32 ((32 : ℚ) : ℝ) ((1 : ℚ) : ℝ) 1 1) ((5764607523034235 / 576460752303423488 : ℚ) : ℝ)
      (sixteen_complex_bins_for_the_constant_q_transform.map (↑) : List ℝ) - ((4876274671358109 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  cqtBand_one_within (p := 2) (length := 16) (expected := (4876274671358109 / 1125899906842624, 1 / 2251799813685248))
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (.cons cqt_cosine_of_15_0 (.cons cqt_cosine_of_15_1 (.cons cqt_cosine_of_15_2 (.cons cqt_cosine_of_15_3 (.cons cqt_cosine_of_15_4 (.cons cqt_cosine_of_15_5 (.cons cqt_cosine_of_15_6 (.cons cqt_cosine_of_15_7 (.cons cqt_cosine_of_15_8 (.cons cqt_cosine_of_15_9 (.cons cqt_cosine_of_15_10 (.cons cqt_cosine_of_15_11 (.cons cqt_cosine_of_15_12 (.cons cqt_cosine_of_15_13 (.cons cqt_cosine_of_15_14 .nil)))))))))))))))
    (.cons cqt_cosine_of_32_0 (.cons cqt_cosine_of_32_1 (.cons cqt_cosine_of_32_2 (.cons cqt_cosine_of_32_3 (.cons cqt_cosine_of_32_4 (.cons cqt_cosine_of_32_5 (.cons cqt_cosine_of_32_6 (.cons cqt_cosine_of_32_7 (.cons cqt_cosine_of_32_8 (.cons cqt_cosine_of_32_9 (.cons cqt_cosine_of_32_10 (.cons cqt_cosine_of_32_11 (.cons cqt_cosine_of_32_12 (.cons cqt_cosine_of_32_13 (.cons cqt_cosine_of_32_14 (.cons cqt_cosine_of_32_15 (.cons cqt_cosine_of_32_16 (.cons cqt_cosine_of_32_17 (.cons cqt_cosine_of_32_18 (.cons cqt_cosine_of_32_19 (.cons cqt_cosine_of_32_20 (.cons cqt_cosine_of_32_21 (.cons cqt_cosine_of_32_22 (.cons cqt_cosine_of_32_23 (.cons cqt_cosine_of_32_24 (.cons cqt_cosine_of_32_25 (.cons cqt_cosine_of_32_26 (.cons cqt_cosine_of_32_27 (.cons cqt_cosine_of_32_28 (.cons cqt_cosine_of_32_29 (.cons cqt_cosine_of_32_30 (.cons cqt_cosine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (.cons cqt_sine_of_32_0 (.cons cqt_sine_of_32_1 (.cons cqt_sine_of_32_2 (.cons cqt_sine_of_32_3 (.cons cqt_sine_of_32_4 (.cons cqt_sine_of_32_5 (.cons cqt_sine_of_32_6 (.cons cqt_sine_of_32_7 (.cons cqt_sine_of_32_8 (.cons cqt_sine_of_32_9 (.cons cqt_sine_of_32_10 (.cons cqt_sine_of_32_11 (.cons cqt_sine_of_32_12 (.cons cqt_sine_of_32_13 (.cons cqt_sine_of_32_14 (.cons cqt_sine_of_32_15 (.cons cqt_sine_of_32_16 (.cons cqt_sine_of_32_17 (.cons cqt_sine_of_32_18 (.cons cqt_sine_of_32_19 (.cons cqt_sine_of_32_20 (.cons cqt_sine_of_32_21 (.cons cqt_sine_of_32_22 (.cons cqt_sine_of_32_23 (.cons cqt_sine_of_32_24 (.cons cqt_sine_of_32_25 (.cons cqt_sine_of_32_26 (.cons cqt_sine_of_32_27 (.cons cqt_sine_of_32_28 (.cons cqt_sine_of_32_29 (.cons cqt_sine_of_32_30 (.cons cqt_sine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (by decide +kernel) (by decide +kernel)

theorem cqt_of_four_octaves_above_a_hundredth_band_2 :
    |cqtBand (cqtKernelOf 32 ((32 : ℚ) : ℝ) ((1 : ℚ) : ℝ) 1 2) ((5764607523034235 / 576460752303423488 : ℚ) : ℝ)
      (sixteen_complex_bins_for_the_constant_q_transform.map (↑) : List ℝ) - ((3186343135494947 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  cqtBand_one_within (p := 4) (length := 8) (expected := (3186343135494947 / 562949953421312, 1 / 2251799813685248))
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (.cons cqt_cosine_of_7_0 (.cons cqt_cosine_of_7_1 (.cons cqt_cosine_of_7_2 (.cons cqt_cosine_of_7_3 (.cons cqt_cosine_of_7_4 (.cons cqt_cosine_of_7_5 (.cons cqt_cosine_of_7_6 .nil)))))))
    (.cons cqt_cosine_of_32_0 (.cons cqt_cosine_of_32_1 (.cons cqt_cosine_of_32_2 (.cons cqt_cosine_of_32_3 (.cons cqt_cosine_of_32_4 (.cons cqt_cosine_of_32_5 (.cons cqt_cosine_of_32_6 (.cons cqt_cosine_of_32_7 (.cons cqt_cosine_of_32_8 (.cons cqt_cosine_of_32_9 (.cons cqt_cosine_of_32_10 (.cons cqt_cosine_of_32_11 (.cons cqt_cosine_of_32_12 (.cons cqt_cosine_of_32_13 (.cons cqt_cosine_of_32_14 (.cons cqt_cosine_of_32_15 (.cons cqt_cosine_of_32_16 (.cons cqt_cosine_of_32_17 (.cons cqt_cosine_of_32_18 (.cons cqt_cosine_of_32_19 (.cons cqt_cosine_of_32_20 (.cons cqt_cosine_of_32_21 (.cons cqt_cosine_of_32_22 (.cons cqt_cosine_of_32_23 (.cons cqt_cosine_of_32_24 (.cons cqt_cosine_of_32_25 (.cons cqt_cosine_of_32_26 (.cons cqt_cosine_of_32_27 (.cons cqt_cosine_of_32_28 (.cons cqt_cosine_of_32_29 (.cons cqt_cosine_of_32_30 (.cons cqt_cosine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (.cons cqt_sine_of_32_0 (.cons cqt_sine_of_32_1 (.cons cqt_sine_of_32_2 (.cons cqt_sine_of_32_3 (.cons cqt_sine_of_32_4 (.cons cqt_sine_of_32_5 (.cons cqt_sine_of_32_6 (.cons cqt_sine_of_32_7 (.cons cqt_sine_of_32_8 (.cons cqt_sine_of_32_9 (.cons cqt_sine_of_32_10 (.cons cqt_sine_of_32_11 (.cons cqt_sine_of_32_12 (.cons cqt_sine_of_32_13 (.cons cqt_sine_of_32_14 (.cons cqt_sine_of_32_15 (.cons cqt_sine_of_32_16 (.cons cqt_sine_of_32_17 (.cons cqt_sine_of_32_18 (.cons cqt_sine_of_32_19 (.cons cqt_sine_of_32_20 (.cons cqt_sine_of_32_21 (.cons cqt_sine_of_32_22 (.cons cqt_sine_of_32_23 (.cons cqt_sine_of_32_24 (.cons cqt_sine_of_32_25 (.cons cqt_sine_of_32_26 (.cons cqt_sine_of_32_27 (.cons cqt_sine_of_32_28 (.cons cqt_sine_of_32_29 (.cons cqt_sine_of_32_30 (.cons cqt_sine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (by decide +kernel) (by decide +kernel)

theorem cqt_of_four_octaves_above_a_hundredth_band_3 :
    |cqtBand (cqtKernelOf 32 ((32 : ℚ) : ℝ) ((1 : ℚ) : ℝ) 1 3) ((5764607523034235 / 576460752303423488 : ℚ) : ℝ)
      (sixteen_complex_bins_for_the_constant_q_transform.map (↑) : List ℝ) - ((4868247195408835 / 1125899906842624 : ℚ) : ℝ)| ≤ ((1 / 2251799813685248 : ℚ) : ℝ) :=
  cqtBand_one_within (p := 8) (length := 4) (expected := (4868247195408835 / 1125899906842624, 1 / 2251799813685248))
    (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)
    (.cons cqt_cosine_of_3_0 (.cons cqt_cosine_of_3_1 (.cons cqt_cosine_of_3_2 .nil)))
    (.cons cqt_cosine_of_32_0 (.cons cqt_cosine_of_32_1 (.cons cqt_cosine_of_32_2 (.cons cqt_cosine_of_32_3 (.cons cqt_cosine_of_32_4 (.cons cqt_cosine_of_32_5 (.cons cqt_cosine_of_32_6 (.cons cqt_cosine_of_32_7 (.cons cqt_cosine_of_32_8 (.cons cqt_cosine_of_32_9 (.cons cqt_cosine_of_32_10 (.cons cqt_cosine_of_32_11 (.cons cqt_cosine_of_32_12 (.cons cqt_cosine_of_32_13 (.cons cqt_cosine_of_32_14 (.cons cqt_cosine_of_32_15 (.cons cqt_cosine_of_32_16 (.cons cqt_cosine_of_32_17 (.cons cqt_cosine_of_32_18 (.cons cqt_cosine_of_32_19 (.cons cqt_cosine_of_32_20 (.cons cqt_cosine_of_32_21 (.cons cqt_cosine_of_32_22 (.cons cqt_cosine_of_32_23 (.cons cqt_cosine_of_32_24 (.cons cqt_cosine_of_32_25 (.cons cqt_cosine_of_32_26 (.cons cqt_cosine_of_32_27 (.cons cqt_cosine_of_32_28 (.cons cqt_cosine_of_32_29 (.cons cqt_cosine_of_32_30 (.cons cqt_cosine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (.cons cqt_sine_of_32_0 (.cons cqt_sine_of_32_1 (.cons cqt_sine_of_32_2 (.cons cqt_sine_of_32_3 (.cons cqt_sine_of_32_4 (.cons cqt_sine_of_32_5 (.cons cqt_sine_of_32_6 (.cons cqt_sine_of_32_7 (.cons cqt_sine_of_32_8 (.cons cqt_sine_of_32_9 (.cons cqt_sine_of_32_10 (.cons cqt_sine_of_32_11 (.cons cqt_sine_of_32_12 (.cons cqt_sine_of_32_13 (.cons cqt_sine_of_32_14 (.cons cqt_sine_of_32_15 (.cons cqt_sine_of_32_16 (.cons cqt_sine_of_32_17 (.cons cqt_sine_of_32_18 (.cons cqt_sine_of_32_19 (.cons cqt_sine_of_32_20 (.cons cqt_sine_of_32_21 (.cons cqt_sine_of_32_22 (.cons cqt_sine_of_32_23 (.cons cqt_sine_of_32_24 (.cons cqt_sine_of_32_25 (.cons cqt_sine_of_32_26 (.cons cqt_sine_of_32_27 (.cons cqt_sine_of_32_28 (.cons cqt_sine_of_32_29 (.cons cqt_sine_of_32_30 (.cons cqt_sine_of_32_31 .nil))))))))))))))))))))))))))))))))
    (by decide +kernel) (by decide +kernel)

theorem cqt_of_four_octaves_above_a_hundredth :
    EachWithin (cqt 32 ((32 : ℚ) : ℝ) ((1 : ℚ) : ℝ) 1 4 ((5764607523034235 / 576460752303423488 : ℚ) : ℝ)
      (sixteen_complex_bins_for_the_constant_q_transform.map (↑) : List ℝ))
    ([((2486916128641087 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)), ((4876274671358109 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)), ((3186343135494947 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)), ((4868247195408835 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] ++
      [((1 : ℚ), (0 : ℚ)), ((2 : ℚ), (0 : ℚ)), ((4 : ℚ), (0 : ℚ)), ((8 : ℚ), (0 : ℚ))]) :=
  cqt_within (.cons cqt_of_four_octaves_above_a_hundredth_band_0 (.cons cqt_of_four_octaves_above_a_hundredth_band_1 (.cons cqt_of_four_octaves_above_a_hundredth_band_2 (.cons cqt_of_four_octaves_above_a_hundredth_band_3 .nil))))
    (by decide +kernel)

end XtractSpec.Records
