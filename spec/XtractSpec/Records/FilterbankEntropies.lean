/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Filterbank
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.signed_1024_seed_2
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536

/-!
# Certified values of the band entropies of the mel filterbank at each count of bins and at each level

Written by `tests/reference/generate/lean_filterbank.py` with the records of
`tests/reference/values/lean_filterbank_entropies.json`. A series that other
modules take too is in a module of its name in `Series`. Each theorem is about
the expected value of one record.
-/

namespace XtractSpec.Records

/-- Two rationals either side of the root that each point of 13 mel filters from 20 Hz
to 20000 Hz is 700 times one less than. -/
private def roots_of_13_mel_filters_from_20_hz_to_20000_hz : List (ℚ × ℚ) :=
  [((2057142857142857142857142857142857142857 / 2000000000000000000000000000000000000000 : ℚ), (5142857142857142857142857142857142857143 / 5000000000000000000000000000000000000000 : ℚ)),
      ((1634304163914510266213149429545040047403 / 1250000000000000000000000000000000000000 : ℚ), (522977332452643285188207817454412815169 / 400000000000000000000000000000000000000 : ℚ)),
      ((8309622533919175591711884534096087160039 / 5000000000000000000000000000000000000000 : ℚ), (16619245067838351183423769068192174320079 / 10000000000000000000000000000000000000000 : ℚ)),
      ((21125145545376370541070116112123607231843 / 10000000000000000000000000000000000000000 : ℚ), (5281286386344092635267529028030901807961 / 2500000000000000000000000000000000000000 : ℚ)),
      ((3356588795788342941321748327337909642529 / 1250000000000000000000000000000000000000 : ℚ), (26852710366306743530573986618703277140233 / 10000000000000000000000000000000000000000 : ℚ)),
      ((34133163838702012927598125588173294018337 / 10000000000000000000000000000000000000000 : ℚ), (17066581919351006463799062794086647009169 / 5000000000000000000000000000000000000000 : ℚ)),
      ((21693766806898234608342944613545474089981 / 5000000000000000000000000000000000000000 : ℚ), (43387533613796469216685889227090948179963 / 10000000000000000000000000000000000000000 : ℚ)),
      ((55150998658784271281901392599650607054749 / 10000000000000000000000000000000000000000 : ℚ), (220603994635137085127605570398602428219 / 40000000000000000000000000000000000000 : ℚ)),
      ((70103838584962548753565611650539248242059 / 10000000000000000000000000000000000000000 : ℚ), (3505191929248127437678280582526962412103 / 500000000000000000000000000000000000000 : ℚ)),
      ((44555387063364723277643526797031572066777 / 5000000000000000000000000000000000000000 : ℚ), (17822154825345889311057410718812628826711 / 2000000000000000000000000000000000000000 : ℚ)),
      ((113270973826079488104845301255181562165703 / 10000000000000000000000000000000000000000 : ℚ), (14158871728259936013105662656897695270713 / 1250000000000000000000000000000000000000 : ℚ)),
      ((143981618802476944071775336799883098771989 / 10000000000000000000000000000000000000000 : ℚ), (14398161880247694407177533679988309877199 / 1000000000000000000000000000000000000000 : ℚ)),
      ((91509350775126593924562109255116257631189 / 5000000000000000000000000000000000000000 : ℚ), (183018701550253187849124218510232515262379 / 10000000000000000000000000000000000000000 : ℚ)),
      ((232639731347182304508651332515454369782803 / 10000000000000000000000000000000000000000 : ℚ), (58159932836795576127162833128863592445701 / 2500000000000000000000000000000000000000 : ℚ)),
      ((147857142857142857142857142857142857142857 / 5000000000000000000000000000000000000000 : ℚ), (59142857142857142857142857142857142857143 / 2000000000000000000000000000000000000000 : ℚ))]

private theorem points_of_13_mel_filters_from_20_hz_to_20000_hz :
    ∀ i < 13 + 2, FixedNat (melPoint ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) (13 + 1) i)
      (pointNat roots_of_13_mel_filters_from_20_hz_to_20000_hz i) :=
  fixedNat_melPoints (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- The count of the bins that each of 13 mel filters of style 0 from 20 Hz to
20000 Hz passes, for a transform of 1024 points at 44100 Hz. -/
def passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz : List ℕ :=
  [10, 14, 17, 21, 27, 34, 43, 55, 70, 89, 114, 144, 183]

/-- The integers either side of the determinant, at the scale of `Fixed.lean`, of what each of
those filters passes of `positive_1024_seed_1`. -/
def determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz : List FixedBounds :=
  [(40861873006271289849511660946316308084975057021, 40861873006271289849511660946316308085571438261),
    (66588635442115626430617967011649996897761896543, 66588635442115626430617967011649996898582320747),
    (75209875353778207522562459184143587661528002318, 75209875353778207522562459184143587662748605723),
    (63122107807979048902024419193362949359141287342, 63122107807979048902024419193362949359536381565),
    (48091513421559796478916158278557243491748915996, 48091513421559796478916158278557243492109224780),
    (98343445447406858251079904031157867124115885051, 98343445447406858251079904031157867124396236173),
    (101626105457091986045914522383462120759267157877, 101626105457091986045914522383462120759571322516),
    (77385265330613469648577005032115950513826501635, 77385265330613469648577005032115950514057388766),
    (86283274986163771705387634766796530429542092466, 86283274986163771705387634766796530429758438122),
    (77955274843312386862797776907881100917424277834, 77955274843312386862797776907881100917559958785),
    (103306911398726376718994380588096949476789722033, 103306911398726376718994380588096949476925252628),
    (79640538394123405658180005601953685178080240910, 79640538394123405658180005601953685178166042992),
    (82822058630698905604247884597177646827891744875, 82822058630698905604247884597177646827966457579)]

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 0 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 0 (0, 0)) :=
  melDeterminant_fixed (first := 1) (last := 11) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 1 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 1 (0, 0)) :=
  melDeterminant_fixed (first := 5) (last := 19) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 2 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 2 (0, 0)) :=
  melDeterminant_fixed (first := 11) (last := 28) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 3 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 3 (0, 0)) :=
  melDeterminant_fixed (first := 19) (last := 40) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 4 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 4 (0, 0)) :=
  melDeterminant_fixed (first := 28) (last := 55) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 5 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 5 (0, 0)) :=
  melDeterminant_fixed (first := 40) (last := 74) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 6 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 6 (0, 0)) :=
  melDeterminant_fixed (first := 55) (last := 98) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 7 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 7 (0, 0)) :=
  melDeterminant_fixed (first := 74) (last := 129) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 8 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 8 (0, 0)) :=
  melDeterminant_fixed (first := 98) (last := 168) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 9 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 9 (0, 0)) :=
  melDeterminant_fixed (first := 129) (last := 218) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 10 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 10 (0, 0)) :=
  melDeterminant_fixed (first := 168) (last := 282) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 11 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 11 (0, 0)) :=
  melDeterminant_fixed (first := 218) (last := 362) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12 =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 12 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 12 (0, 0)) :=
  melDeterminant_fixed (first := 282) (last := 465) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed :
    ∀ n < 13, melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n =
        passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD n 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
        (positive_1024_seed_1.map (↑) : List ℝ))
      (determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11)
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12

/-- The integers either side of the logarithm of each of those determinants, taken as at least
2 to the power -52 of the largest. -/
def log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz : List FixedBounds :=
  [(4787630350113406957743485880754958351546825831, 4787630350113406957743485880754958351567656591),
    (5484607487342669431139809555679694407629132985, 5484607487342669431139809555679694407646717798),
    (5658372923684402794313416030972991490076809124, 5658372923684402794313416030972991490099972353),
    (5408302751846162254754313972465608891974899051, 5408302751846162254754313972465608891983832490),
    (5020140841783961287866681191327529622151734249, 5020140841783961287866681191327529622162427404),
    (6041136996781936059243287328611867315947276283, 6041136996781936059243287328611867315951344991),
    (6088000029902111078413362678051258122221924920, 6088000029902111078413362678051258122226196643),
    (5699069248222778149160744797997995349143921142, 5699069248222778149160744797997995349148179489),
    (5854410011315686101685412184182092031456987552, 5854410011315686101685412184182092031460566218),
    (5709543634526568324830456982086684715114053426, 5709543634526568324830456982086684715116537550),
    (6111412364641836207179871783378038274130503539, 6111412364641836207179871783378038274132375979),
    (5740069574969971033976258812638545508090021163, 5740069574969971033976258812638545508091558836),
    (5795976572615457011392476036536685421928776044, 5795976572615457011392476036536685421930063548)]

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (positive_1024_seed_1.map (↑) : List ℝ))
    (log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11)
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12

theorem filterbank_entropies_positive_1024_seed_1 :
    EachWithin (filterbankEntropies 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (positive_1024_seed_1.map (↑) : List ℝ))
    [((5083552730628127 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((167451929322645 / 35184372088832 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1356750029507243 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1332091206741607 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5175261949094435 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5577973924623873 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1399114532997041 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5443051987736227 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((344020194701989 / 70368744177664 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((170224481395839 / 35184372088832 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5605692669776223 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5459223765172301 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5481275187557705 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  filterbankEntropies_within (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz)
    (ls := log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed rfl
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed
    (by decide +kernel)

/-- The count of the bins that each of 13 mel filters of style 0 from 20 Hz to
20000 Hz passes, for a transform of 4096 points at 44100 Hz. -/
def passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz : List ℕ :=
  [42, 53, 66, 84, 108, 137, 173, 221, 281, 357, 453, 576, 733]

/-- The integers either side of the determinant, at the scale of `Fixed.lean`, of what each of
those filters passes of `positive_4096_seed_3`. -/
def determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz : List FixedBounds :=
  [(44134143729623740829500536559045579568128650493, 44134143729623740829500536559045579569550490266),
    (69911726753101803958314250959594424228177182644, 69911726753101803958314250959594424229082511748),
    (70297098028583707038607838609306438318529841133, 70297098028583707038607838609306438319148573918),
    (63157828697551980109832046424348359808223328751, 63157828697551980109832046424348359808967961935),
    (72765810355762424422685672304468681239987745891, 72765810355762424422685672304468681240502585254),
    (86825968173111339026494816909297988549707684703, 86825968173111339026494816909297988550057806501),
    (86617401523076313811916071509616984594756574916, 86617401523076313811916071509616984595123720092),
    (66041820281675578109495060184226710560561817040, 66041820281675578109495060184226710560796152219),
    (72441417595207434696490845824328322850264122110, 72441417595207434696490845824328322850439417617),
    (77550905682949126189365952838777073667022775454, 77550905682949126189365952838777073667157842614),
    (82349738585410092471847683439890501913180402568, 82349738585410092471847683439890501913315579504),
    (86383034090146581764229306341065674183718671963, 86383034090146581764229306341065674183804454296),
    (80261244076254994426211612839944370068836955041, 80261244076254994426211612839944370068907196801)]

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_0 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 0 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 0 (0, 0)) :=
  melDeterminant_fixed (first := 2) (last := 44) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_1 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 1 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 1 (0, 0)) :=
  melDeterminant_fixed (first := 20) (last := 73) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_2 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 2 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 2 (0, 0)) :=
  melDeterminant_fixed (first := 44) (last := 110) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_3 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 3 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 3 (0, 0)) :=
  melDeterminant_fixed (first := 73) (last := 157) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_4 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 4 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 4 (0, 0)) :=
  melDeterminant_fixed (first := 110) (last := 218) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_5 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 5 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 5 (0, 0)) :=
  melDeterminant_fixed (first := 157) (last := 294) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_6 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 6 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 6 (0, 0)) :=
  melDeterminant_fixed (first := 218) (last := 391) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_7 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 7 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 7 (0, 0)) :=
  melDeterminant_fixed (first := 294) (last := 515) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_8 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 8 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 8 (0, 0)) :=
  melDeterminant_fixed (first := 391) (last := 672) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_9 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 9 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 9 (0, 0)) :=
  melDeterminant_fixed (first := 515) (last := 872) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_10 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 10 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 10 (0, 0)) :=
  melDeterminant_fixed (first := 672) (last := 1125) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_11 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 11 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 11 (0, 0)) :=
  melDeterminant_fixed (first := 872) (last := 1448) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_12 :
    melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12 =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 12 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 12 (0, 0)) :=
  melDeterminant_fixed (first := 1125) (last := 1858) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed :
    ∀ n < 13, melPassed 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n =
        passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD n 0 ∧
      Fixed (melDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
        (positive_4096_seed_3.map (↑) : List ℝ))
      (determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_0)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_1)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_2)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_3)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_4)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_5)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_6)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_7)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_8)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_9)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_10)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_11)
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_12

/-- The integers either side of the logarithm of each of those determinants, taken as at least
2 to the power -52 of the largest. -/
def log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz : List FixedBounds :=
  [(4897580216094165407616811352752242742517806040, 4897580216094165407616811352752242742563786713),
    (5554113701954709117441350540033366469555071033, 5554113701954709117441350540033366469573553327),
    (5561959451317194537420791438327701449297514692, 5561959451317194537420791438327701449310076877),
    (5409110204874647758883890708898532084937584183, 5409110204874647758883890708898532084954411490),
    (5611221888482483147246220454935727405814131579, 5611221888482483147246220454935727405824229776),
    (5863358812919412448977018786183347380982537386, 5863358812919412448977018786183347380988292700),
    (5859926264139468812090714224613013969595058379, 5859926264139468812090714224613013969601108056),
    (5472838771118262609108210922160344805797998879, 5472838771118262609108210922160344805803063162),
    (5604844938852788596730209899568799425013902944, 5604844938852788596730209899568799425017356635),
    (5702120955247828006746228380078376730929463611, 5702120955247828006746228380078376730931949391),
    (5787813925678415448988157474345431469558560820, 5787813925678415448988157474345431469560903648),
    (5856059215119137299533205829122943142300958263, 5856059215119137299533205829122943142302375589),
    (5751150191942515212167254925326603618675251475, 5751150191942515212167254925326603618676500554)]

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_0 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_1 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_2 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_3 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_4 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_5 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_6 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_7 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_8 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_9 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_10 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_11 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_12 :
    Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melLogDeterminant 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (positive_4096_seed_3.map (↑) : List ℝ))
    (log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_0)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_1)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_2)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_3)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_4)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_5)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_6)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_7)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_8)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_9)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_10)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_11)
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_12

set_option maxRecDepth 32768 in
theorem filterbank_entropies_positive_4096_seed_3 :
    EachWithin (filterbankEntropies 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (positive_4096_seed_3.map (↑) : List ℝ))
    [((2563460153015691 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2692938553006655 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5388971708485423 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5328683311029915 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5408402313873225 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((344240799693669 / 70368744177664 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5506498893329823 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2676909899128801 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2702943525372255 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((680531959239919 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1369513897757957 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2752486805717233 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5463594297939985 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  filterbankEntropies_within (cs := passed_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) (ds := determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz)
    (ls := log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl rfl
    determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed rfl
    log_determinants_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed
    (by decide +kernel)

/-- The count of the bins that each of 13 mel filters of style 0 from 20 Hz to
20000 Hz passes, for a transform of 1024 points at 44100 Hz. -/
def passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz : List ℕ :=
  [10, 14, 17, 21, 27, 34, 43, 55, 70, 89, 114, 144, 183]

/-- The integers either side of the determinant, at the scale of `Fixed.lean`, of what each of
those filters passes of `signed_1024_seed_2`. -/
def determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz : List FixedBounds :=
  [(217174139064663337657727909297009109451442374321, 217174139064663337657727909297009109452429667252),
    (35758075520497347433679901288193746792876403528, 35758075520497347433679901288193746793307907450),
    (298188371141581237640893538466714121005883175805, 298188371141581237640893538466714121006800159288),
    (200955082758470285015059189113832247883016638270, 200955082758470285015059189113832247883541778193),
    (85119070003118622348218301822618239819979204174, 85119070003118622348218301822618239820189240131),
    (196384437923424929814704589788096419407587343513, 196384437923424929814704589788096419407918742348),
    (156501261163682954047008764423772284462965303137, 156501261163682954047008764423772284463151590510),
    (165815537099141572293750385788618569106075615419, 165815537099141572293750385788618569106226317952),
    (126604687483347895948913630785071811768739698549, 126604687483347895948913630785071811768856287485),
    (157015688671714159631834215363311416041309913731, 157015688671714159631834215363311416041400782902),
    (154083904895669499077630945928887363075667834577, 154083904895669499077630945928887363075731096237),
    (125130001746906830531580501416344857017178589754, 125130001746906830531580501416344857017221215551),
    (153497954377148699492255726908060578768518833024, 153497954377148699492255726908060578768560568118)]

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 0 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 0 (0, 0)) :=
  melDeterminant_fixed (first := 1) (last := 11) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 1 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 1 (0, 0)) :=
  melDeterminant_fixed (first := 5) (last := 19) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 2 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 2 (0, 0)) :=
  melDeterminant_fixed (first := 11) (last := 28) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 3 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 3 (0, 0)) :=
  melDeterminant_fixed (first := 19) (last := 40) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 4 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 4 (0, 0)) :=
  melDeterminant_fixed (first := 28) (last := 55) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 5 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 5 (0, 0)) :=
  melDeterminant_fixed (first := 40) (last := 74) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 6 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 6 (0, 0)) :=
  melDeterminant_fixed (first := 55) (last := 98) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 7 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 7 (0, 0)) :=
  melDeterminant_fixed (first := 74) (last := 129) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 8 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 8 (0, 0)) :=
  melDeterminant_fixed (first := 98) (last := 168) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 9 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 9 (0, 0)) :=
  melDeterminant_fixed (first := 129) (last := 218) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 10 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 10 (0, 0)) :=
  melDeterminant_fixed (first := 168) (last := 282) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 11 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 11 (0, 0)) :=
  melDeterminant_fixed (first := 218) (last := 362) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12 :
    melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12 =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 12 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 12 (0, 0)) :=
  melDeterminant_fixed (first := 282) (last := 465) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed :
    ∀ n < 13, melPassed 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n =
        passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD n 0 ∧
      Fixed (melDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
        (signed_1024_seed_2.map (↑) : List ℝ))
      (determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11)
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12

/-- The integers either side of the logarithm of each of those determinants, taken as at least
2 to the power -52 of the largest. -/
def log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz : List FixedBounds :=
  [(7171850600796265188941935877205443104101331240, 7171850600796265188941935877205443104107819638),
    (4597205113770657068829155391756517512889432447, 4597205113770657068829155391756517512906655496),
    (7624325069166413837949798759033856309460885791, 7624325069166413837949798759033856309465274840),
    (7061070344277974117639271963098959506370260333, 7061070344277974117639271963098959506373990048),
    (5835021310079746931350233935116118438251264684, 5835021310079746931350233935116118438254786498),
    (7028233288261638969378119557267559982861435524, 7028233288261638969378119557267559982863844008),
    (6704233664460874231183997011296535848347001451, 6704233664460874231183997011296535848348700342),
    (6786745536367032563316207983637370513310928557, 6786745536367032563316207983637370513312225723),
    (6401664955596532573076913189882008750749763611, 6401664955596532573076913189882008750751077951),
    (6708917405695294541976335371522216444599271730, 6708917405695294541976335371522216444600097719),
    (6682016017229799869131774765224828875876142921, 6682016017229799869131774765224828875876728903),
    (6384942859026767762637672596526111045764095390, 6384942859026767762637672596526111045764581587),
    (6676578131268322970509338848557342487600721306, 6676578131268322970509338848557342487601109368)]

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12 :
    Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melLogDeterminant 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (signed_1024_seed_2.map (↑) : List ℝ))
    (log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11)
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12

theorem filterbank_entropies_signed_1024_seed_2 :
    EachWithin (filterbankEntropies 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (signed_1024_seed_2.map (↑) : List ℝ))
    [((6023961803228101 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2504221609234497 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1550607878145509 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5980266696509283 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5496675621027803 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1491828690410591 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2919759721690497 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((734008079795335 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((178755535331183 / 35184372088832 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5841366853555997 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5830756126727701 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5713581426479247 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5828611258906671 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  filterbankEntropies_within (cs := passed_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz)
    (ls := log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl rfl
    determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed rfl
    log_determinants_of_signed_1024_seed_2_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_entropies_positive_1024_seed_1_times_65536 :
    EachWithin (filterbankEntropies 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (positive_1024_seed_1_times_65536.map (↑) : List ℝ))
    [((7514202950822391 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((7582930202746519 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((3800032398836301 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((3787702987453483 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((942141281929871 / 35184372088832 : ℚ), (1 / 562949953421312 : ℚ)),
    ((7637808249321327 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((238825915661325 / 8796093022208 : ℚ), (1 / 562949953421312 : ℚ)),
    ((950509720637427 / 35184372088832 : ℚ), (1 / 562949953421312 : ℚ)),
    ((7619395546973315 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((7605110619332071 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((7644737935609415 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((3804060354729217 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((7613633565054785 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ))] := by
  rw [positive_1024_seed_1_times_65536, map_cast_times]
  exact filterbankEntropies_within_at_level (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz)
    (ls := log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (shift := (15828683426557172986495290716356227368539639051, 15828683426557172986495290716356227368539639053)) rfl rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed rfl
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_entropies_positive_1024_seed_1_over_65536 :
    EachWithin (filterbankEntropies 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (positive_1024_seed_1_over_65536.map (↑) : List ℝ))
    [((-4972426585508327 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-4903699333584199 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-1221641184664529 / 70368744177664 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-613902945177969 / 35184372088832 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-2474749640445875 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-4848821287009391 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-2422100117584159 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-2441275885615651 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-4867233989357403 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-4881518916998647 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-605236450090163 / 35184372088832 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-1219627206718071 / 70368744177664 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-4872995971275933 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ))] := by
  rw [positive_1024_seed_1_over_65536, map_cast_over]
  exact filterbankEntropies_within_at_level (cs := passed_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (ds := determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz)
    (ls := log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) (shift := (-15828683426557172986495290716356227368539639053, -15828683426557172986495290716356227368539639051)) rfl rfl
    determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed rfl
    log_determinants_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed
    (by decide +kernel)

end XtractSpec.Records
