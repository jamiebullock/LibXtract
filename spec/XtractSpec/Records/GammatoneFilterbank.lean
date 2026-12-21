/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Filterbank
import XtractSpec.Turns
import XtractSpec.Records.Series.positive_1024_seed_1
import XtractSpec.Records.Series.positive_4096_seed_3
import XtractSpec.Records.Series.constant_1024
import XtractSpec.Records.Series.one_value
import XtractSpec.Records.Series.positive_1024_seed_1_times_65536
import XtractSpec.Records.Series.positive_1024_seed_1_over_65536

/-!
# Certified values of the energies, the log energies and the cepstral coefficients of the gammatone filterbank at each count of bins and at each level

Written by `tests/reference/generate/lean_filterbank.py` with the records of
`tests/reference/values/lean_gammatone_filterbank.json`. A series that other
modules take too is in a module of its name in `Series`. A list named for a
theorem is the expected values of that theorem with their bounds, which the
theorem of a record at a level of its record states times a factor. A list of
the cosines or of the sines of the parts of a turn is the one that
`Turns.lean` defines for its count, by the theorem that follows it. Each
theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

/-- Two rationals either side of the root that each centre of 13 gammatone filters from
20 Hz to 20000 Hz is 100000 / 437 times one less than. -/
private def roots_of_13_gammatone_filters_from_20_hz_to_20000_hz : List (ℚ × ℚ) :=
  [((5437 / 5000 : ℚ), (5437 / 5000 : ℚ)),
      ((15687770959316853043428383024237601912003 / 10000000000000000000000000000000000000000 : ℚ), (3921942739829213260857095756059400478001 / 2500000000000000000000000000000000000000 : ℚ)),
      ((5658133108147535764829720016991362827861 / 2500000000000000000000000000000000000000 : ℚ), (4526506486518028611863776013593090262289 / 2000000000000000000000000000000000000000 : ℚ)),
      ((32651644751865409069100231096230590819543 / 10000000000000000000000000000000000000000 : ℚ), (4081455593983176133637528887028823852443 / 1250000000000000000000000000000000000000 : ℚ)),
      ((47106080955696588052552581825156807920011 / 10000000000000000000000000000000000000000 : ℚ), (11776520238924147013138145456289201980003 / 2500000000000000000000000000000000000000 : ℚ)),
      ((13591859643627103269836619762849319950267 / 2000000000000000000000000000000000000000 : ℚ), (8494912277266939543647887351780824968917 / 1250000000000000000000000000000000000000 : ℚ)),
      ((49021974664429828534985177799757679869297 / 5000000000000000000000000000000000000000 : ℚ), (19608789865771931413994071119903071947719 / 2000000000000000000000000000000000000000 : ℚ)),
      ((141446663694870111504834221919186294487881 / 10000000000000000000000000000000000000000 : ℚ), (70723331847435055752417110959593147243941 / 5000000000000000000000000000000000000000 : ℚ)),
      ((32650106499976321918957375944309810519 / 1600000000000000000000000000000000000 : ℚ), (204063165624852011993483599651936315743751 / 10000000000000000000000000000000000000000 : ℚ)),
      ((294399135879696387484270393996055689694207 / 10000000000000000000000000000000000000000 : ℚ), (287499156132516003402607806636773134467 / 9765625000000000000000000000000000000 : ℚ)),
      ((106181400917359692098103642419679732263969 / 2500000000000000000000000000000000000000 : ℚ), (424725603669438768392414569678718929055877 / 10000000000000000000000000000000000000000 : ℚ)),
      ((153186453718129045125065920556663896486623 / 2500000000000000000000000000000000000000 : ℚ), (612745814872516180500263682226655585946493 / 10000000000000000000000000000000000000000 : ℚ)),
      ((883999999999999999999999999999999999999999 / 10000000000000000000000000000000000000000 : ℚ), (442 / 5 : ℚ))]

private theorem centres_of_13_gammatone_filters_from_20_hz_to_20000_hz :
    ∀ i < 13, FixedNat (gammatoneCentre ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) (13 - 1) i)
      (centreNat roots_of_13_gammatone_filters_from_20_hz_to_20000_hz i) :=
  fixedNat_gammatoneCentres (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 13
gammatone filters from 20 Hz to 20000 Hz passes of `positive_1024_seed_1`, for a transform of
2048 points at 44100 Hz. -/
def energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz : List FixedBounds :=
  [(9381770628490937784254510765022953067586914638, 9381770628490937784254510765022953067586921122),
    (11661578867078369998295939037226627642297799132, 11661578867078369998295939037226627642307139466),
    (15698570719823813924640287819280013816283772629, 15698570719823813924640287819280013816301016587),
    (31019318392887068384761021059132322721000407372, 31019318392887068384761021059132322721019854960),
    (29189484521343607659443588851169297676867366807, 29189484521343607659443588851169297676881714341),
    (54013640632039015528974439646173353325920516864, 54013640632039015528974439646173353325936535574),
    (87860436189214810774996634351773584162976323196, 87860436189214810774996634351773584162991657520),
    (115367533311440765734586474026995687064264984451, 115367533311440765734586474026995687064281033529),
    (183682384617328458195107693484839124860789584722, 183682384617328458195107693484839124860807449297),
    (230374814617143669440560946715710273970155772276, 230374814617143669440560946715710273970171980420),
    (367356708246657617606802904071171064097477266224, 367356708246657617606802904071171064097494351178),
    (529866115235306731071853903838118102776383370347, 529866115235306731071853903838118102776401222703),
    (731469806729096528776974690787600852639184790289, 731469806729096528776974690787600852639200845482)]

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_0 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_1 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_2 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_3 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_4 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_5 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_6 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_7 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_8 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_9 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_10 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_11 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_12 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_0)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_1)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_2)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_3)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_4)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_5)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_6)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_7)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_8)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_9)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_10)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_11)
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_12

/-- The integers either side of each log energy of `positive_1024_seed_1` through the same filters. -/
def log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz : List FixedBounds :=
  [(2687536824234219565623884529288973791057926986, 2687536824234219565623884529288973791057927975),
    (2998007540596425926655841660341962077823813184, 2998007540596425926655841660341962077824956340),
    (3422285591602134443541836048489166880116964899, 3422285591602134443541836048489166880118532649),
    (4394299092564436664639446501641063133790169593, 4394299092564436664639446501641063133791064410),
    (4307520064939403066164346376226745555402229592, 4307520064939403066164346376226745555402931131),
    (5185888391668466666732851646414818184201752383, 5185888391668466666732851646414818184202175662),
    (5880262925792238292354251893103255827667314471, 5880262925792238292354251893103255827667563572),
    (6269007190972008671333714497259725390708285119, 6269007190972008671333714497259725390708483670),
    (6932798857497658070310354949990828057557568158, 6932798857497658070310354949990828057557706971),
    (7256069768804182449036744826338190264471271761, 7256069768804182449036744826338190264471372178),
    (7922060253595124388052772499704732891217689200, 7922060253595124388052772499704732891217755581),
    (8444848279287574696092295487707604993582202543, 8444848279287574696092295487707604993582250633),
    (8905038010618404852590122593086619643921175525, 8905038010618404852590122593086619643921206855)]

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_0 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 0 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_1 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 1 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_2 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 2 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_3 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 3 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_4 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 4 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_5 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 5 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_6 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 6 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_7 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 7 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_8 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 8 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_9 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 9 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_10 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 10 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_11 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 11 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_12 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 12 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_0)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_1)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_2)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_3)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_4)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_5)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_6)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_7)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_8)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_9)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_10)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_11)
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_12

theorem log_filterbank_energies_of_gammatone_filters_positive_1024_seed_1 :
    EachWithin (logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ))
    [((8480370927920839 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((591252735583579 / 281474976710656 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5399414619432171 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6932981519944505 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3398034177685769 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8181889222053447 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1159677383644505 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4945374687507211 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5469013982440799 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5724029766165685 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((390587726429153 / 70368744177664 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1665452664513225 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7024836346083953 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  gammatoneLogEnergies_within (ls := log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

def filterbank_energies_of_gammatone_filters_positive_1024_seed_1_expected : List (ℚ × ℚ) :=
  [((3700456035283631 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((287480114418427 / 35184372088832 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((3095997177179071 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((3058740948343959 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((2878305397805229 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((2663078090204545 / 70368744177664 : ℚ), (1 / 281474976710656 : ℚ)),
    ((4331853951583559 / 70368744177664 : ℚ), (1 / 281474976710656 : ℚ)),
    ((2844029273786825 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((283007523832773 / 2199023255552 : ℚ), (1 / 70368744177664 : ℚ)),
    ((1419794412492209 / 8796093022208 : ℚ), (1 / 70368744177664 : ℚ)),
    ((4528021021976085 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((204097003569563 / 549755813888 : ℚ), (1 / 35184372088832 : ℚ)),
    ((4508030733423075 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ))]

theorem filterbank_energies_of_gammatone_filters_positive_1024_seed_1 :
    EachWithin (energies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ))
    filterbank_energies_of_gammatone_filters_positive_1024_seed_1_expected :=
  gammatoneEnergies_within (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

def gammatone_fixed_cosines_of_52 : List FixedBounds :=
  [(1427247692705959881058285969449495136382746624, 1427247692705959881058285969449495136382746624),
    (1416841450085178781600024585800507777153757308, 1416841450085178781600024585800507777153761289),
    (1385774468673064106376335976024501117509194090, 1385774468673064106376335976024501117509209956),
    (1334499775015354144290780968442817647768277905, 1334499775015354144290780968442817647768313443),
    (1263765069606133046867853893967290928773410410, 1263765069606133046867853893967290928773473291),
    (1174601823730952198683974317284065468297354073, 1174601823730952198683974317284065468297451854),
    (1068310238292815822874660048527922278683928688, 1068310238292815822874660048527922278684068820),
    (946440283955217725775666206202502494526145934, 946440283955217725775666206202502494526335765),
    (810769099079637584663117235319904140839046243, 810769099079637584663117235319904140839293035),
    (663275075046463495030792722876409525181386523, 663275075046463495030792722876409525181697473),
    (506109006853716501872176326349709228138058800, 506109006853716501872176326349709228138441066),
    (341562729682810905375561153055697335007655511, 341562729682810905375561153055697335008116254),
    (172035698780845859063058236890189986527217636, 172035698780845859063058236890189986527764069),
    (-270199, 369247),
    (-172035698780845859063058236890189986527762513, -172035698780845859063058236890189986527022540),
    (-341562729682810905375561153055697335008214339, -341562729682810905375561153055697335007365087),
    (-506109006853716501872176326349709228138641623, -506109006853716501872176326349709228137673022),
    (-663275075046463495030792722876409525182004015, -663275075046463495030792722876409525180904579),
    (-810769099079637584663117235319904140839709767, -810769099079637584663117235319904140838466485),
    (-946440283955217725775666206202502494526867612, -946440283955217725775666206202502494525465816),
    (-1068310238292815822874660048527922278684721470, -1068310238292815822874660048527922278683144683),
    (-1174601823730952198683974317284065468298231820, -1174601823730952198683974317284065468296461584),
    (-1263765069606133046867853893967290928774387989, -1263765069606133046867853893967290928772403662),
    (-1334499775015354144290780968442817647769371290, -1334499775015354144290780968442817647767149823),
    (-1385774468673064106376335976024501117510420485, -1385774468673064106376335976024501117507936166),
    (-1416841450085178781600024585800507777155135285, -1416841450085178781600024585800507777152359448),
    (-1427247692705959881058285969449495136384296280, -1427247692705959881058285969449495136381196983),
    (-1416841450085178781600024585800507777155500415, -1416841450085178781600024585800507777152042075),
    (-1385774468673064106376335976024501117511158220, -1385774468673064106376335976024501117507293248),
    (-1334499775015354144290780968442817647770492624, -1334499775015354144290780968442817647766168985),
    (-1263765069606133046867853893967290928775907535, -1263765069606133046867853893967290928771068240),
    (-1174601823730952198683974317284065468300167967, -1174601823730952198683974317284065468294750504),
    (-1068310238292815822874660048527922278687096592, -1068310238292815822874660048527922278681032290),
    (-946440283955217725775666206202502494529708334, -946440283955217725775666206202502494522921653),
    (-810769099079637584663117235319904140843047295, -810769099079637584663117235319904140835455023),
    (-663275075046463495030792722876409525185874524, -663275075046463495030792722876409525177384886),
    (-506109006853716501872176326349709228143086721, -506109006853716501872176326349709228133598376),
    (-341562729682810905375561153055697335013281597, -341562729682810905375561153055697335002682514),
    (-172035698780845859063058236890189986533506080, -172035698780845859063058236890189986521672281),
    (-6751498, 6454350),
    (172035698780845859063058236890189986519929123, 172035698780845859063058236890189986534659277),
    (341562729682810905375561153055697334999481364, 341562729682810905375561153055697335015905723),
    (506109006853716501872176326349709228128910690, 506109006853716501872176326349709228147218735),
    (663275075046463495030792722876409525171165121, 663275075046463495030792722876409525191568073),
    (810769099079637584663117235319904140827639998, 810769099079637584663117235319904140850373232),
    (946440283955217725775666206202502494513429712, 946440283955217725775666206202502494538755448),
    (1068310238292815822874660048527922278669762246, 1068310238292815822874660048527922278697972556),
    (1174601823730952198683974317284065468281580367, 1174601823730952198683974317284065468313000518),
    (1263765069606133046867853893967290928755853706, 1263765069606133046867853893967290928790845899),
    (1334499775015354144290780968442817647748741678, 1334499775015354144290780968442817647787709205),
    (1385774468673064106376335976024501117487458688, 1385774468673064106376335976024501117530850572),
    (1416841450085178781600024585800507777129577359, 1416841450085178781600024585800507777177893514)]

set_option maxHeartbeats 0 in
theorem gammatone_fixed_cosines_of_52_hold :
    fixedCosines 52 = gammatone_fixed_cosines_of_52 :=
  by decide +kernel

theorem filterbank_cepstrum_of_gammatone_filters_positive_1024_seed_1 :
    EachWithin (cepstrum (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ))
    [((7356682391301297 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-3617959725879563 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((391044989036769 / 18014398509481984 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((-1252949255141799 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6116947200534297 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2430029188506549 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-8487902109643343 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((175123120308755 / 1125899906842624 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((7107149603011889 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((5203076540860003 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-7215797830547891 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2838923766210259 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-5690692680780979 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ))] :=
  gammatoneCepstrum_within (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) (ls := log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed
    (fixedCosines_of_eq gammatone_fixed_cosines_of_52_hold)
    (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 13
gammatone filters from 20 Hz to 20000 Hz passes of `positive_4096_seed_3`, for a transform of
8192 points at 44100 Hz. -/
def energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz : List FixedBounds :=
  [(33512427655325607889662992528193875916453551850, 33512427655325607889662992528193875916453577731),
    (48160715742711117159923019137339602795670274963, 48160715742711117159923019137339602795735923636),
    (82089284621162871060103385589855243989066581345, 82089284621162871060103385589855243989143800328),
    (104029112103385412511932613959592565261332295087, 104029112103385412511932613959592565261395730066),
    (155462487988100421385102527039743258679311491341, 155462487988100421385102527039743258679381640321),
    (193871096957959042450071730248576775195257135471, 193871096957959042450071730248576775195315583228),
    (330273309721047921177633198892189437939640517664, 330273309721047921177633198892189437939709831042),
    (482541734981730231153309928833229620870430511957, 482541734981730231153309928833229620870494271476),
    (699545714798207210323313961081727045100768576353, 699545714798207210323313961081727045100838095932),
    (919912914675457942455454396304096871017652733420, 919912914675457942455454396304096871017715852652),
    (1354203290298788264004236277567376471706769910328, 1354203290298788264004236277567376471706833918744),
    (1999801071437820128763441569086994586530950527609, 1999801071437820128763441569086994586531018556289),
    (2752389636991914255443888388711042863013442749697, 2752389636991914255443888388711042863013509118579)]

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_0 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_1 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_2 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_3 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_4 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_5 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_6 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_7 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_8 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_9 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_10 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_11 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_12 :
    Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (gammatoneEnergy 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_0)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_1)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_2)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_3)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_4)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_5)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_6)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_7)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_8)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_9)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_10)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_11)
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_12

/-- The integers either side of each log energy of `positive_4096_seed_3` through the same filters. -/
def log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz : List FixedBounds :=
  [(4504634131721128702394158135953864042664843946, 4504634131721128702394158135953864042664845051),
    (5022193134412798988046360310611156083000288182, 5022193134412798988046360310611156083002233691),
    (5783292704095642224574737722520219809267101138, 5783292704095642224574737722520219809268443711),
    (6121355291497775234152940805113122053162759997, 6121355291497775234152940805113122053163630308),
    (6694728764602797561108336407475091883516768350, 6694728764602797561108336407475091883517412366),
    (7009849386591441357689057263113010374951896194, 7009849386591441357689057263113010374952326480),
    (7770182815867318072468921702015869541959688826, 7770182815867318072468921702015869541959988361),
    (8311319341887540200465923892758536575950332445, 8311319341887540200465923892758536575950521034),
    (8841347370248904125996962484129309025361008503, 8841347370248904125996962484129309025361150343),
    (9232196099577186985838851001141225998768308532, 9232196099577186985838851001141225998768406465),
    (9784097903498635176027662677599673009162794167, 9784097903498635176027662677599673009162861632),
    (10340488162234892195038569256395532409844316343, 10340488162234892195038569256395532409844364897),
    (10796382163489452846134224564436632025630719445, 10796382163489452846134224564436632025630753863)]

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_0 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 0 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_1 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 1 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_2 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 2 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_3 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 3 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_4 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 4 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_5 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 5 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_6 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 6 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_7 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 7 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_8 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 8 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_9 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 9 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_10 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 10 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_11 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 11 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_12 :
    Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD 12 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_0)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_1)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_2)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_3)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_4)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_5)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_6)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_7)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_8)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_9)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_10)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_11)
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_12

set_option maxRecDepth 32768 in
theorem log_filterbank_energies_of_gammatone_filters_positive_4096_seed_3 :
    EachWithin (logEnergies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ))
    [((888382439709749 / 281474976710656 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3961811822207631 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4562213517710961 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2414448938215183 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5281209793453709 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5529796132569479 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6129593449857843 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6556474899622309 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6974593289867963 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3641459286145177 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7718292328924937 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4078603426043887 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2129210951650569 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  gammatoneLogEnergies_within (ls := log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem filterbank_energies_of_gammatone_filters_positive_4096_seed_3 :
    EachWithin (energies (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ))
    [((6609161004083457 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((2374506613555433 / 70368744177664 : ℚ), (1 / 281474976710656 : ℚ)),
    ((4047314210949739 / 70368744177664 : ℚ), (1 / 281474976710656 : ℚ)),
    ((5129031221450921 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((7664892437637723 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((4779291532576441 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((8141865689902671 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((2973893045817229 / 8796093022208 : ℚ), (1 / 35184372088832 : ℚ)),
    ((4311283326712449 / 8796093022208 : ℚ), (1 / 35184372088832 : ℚ)),
    ((5669401051526415 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((8345922136237303 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((6162362826079641 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((8481455392806147 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ))] :=
  gammatoneEnergies_within (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem filterbank_cepstrum_of_gammatone_filters_positive_4096_seed_3 :
    EachWithin (cepstrum (gammatoneFilterbank 8192 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ))
    [((4940836381279037 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((-440851935218489 / 35184372088832 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-863113711085707 / 9007199254740992 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-5814828898597571 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((-4927300325520073 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-3560312790559657 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-7378063294303731 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-1678397183334877 / 36028797018963968 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((-4509915073996653 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((-1336209952467087 / 18014398509481984 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((65105144686389 / 2251799813685248 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((1303199947772093 / 9007199254740992 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((5028149440252277 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ))] :=
  gammatoneCepstrum_within (bounds := energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) (ls := log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz) rfl
    energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed rfl
    log_energies_of_positive_4096_seed_3_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_8192_points_and_44100_hz_fixed
    (fixedCosines_of_eq gammatone_fixed_cosines_of_52_hold)
    (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 13
gammatone filters from 20 Hz to 20000 Hz passes of `constant_1024`, for a transform of
2048 points at 44100 Hz. -/
def energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz : List FixedBounds :=
  [(5067669399537596582676544490625341665470270170, 5067669399537596582676544490625341665470273896),
    (7088178713821963441611585642702591504509997078, 7088178713821963441611585642702591504517172389),
    (10193112203046323642776711397572623178331015273, 10193112203046323642776711397572623178340245216),
    (14706164125089218528033176521958323178600686591, 14706164125089218528033176521958323178609242697),
    (21216383435173561126389070274533830180247880297, 21216383435173561126389070274533830180256770043),
    (30608587578591667107388651775176207343304096119, 30608587578591667107388651775176207343312940415),
    (44158591315770061453573065187272930521981639390, 44158591315770061453573065187272930521990471228),
    (63706995968329152160806402020192800456274887218, 63706995968329152160806402020192800456283715787),
    (91909211649037396270533711821624816445538536074, 91909211649037396270533711821624816445547378945),
    (132596162098744839102615412810235965799567302673, 132596162098744839102615412810235965799576200083),
    (191294667692627536629851198550488297833735735038, 191294667692627536629851198550488297833744655239),
    (275977911642203645525976184054323506790114441110, 275977911642203645525976184054323506790123683388),
    (389040395002845240046620069647954727091999390727, 389040395002845240046620069647954727092008486494)]

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_0 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_1 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_2 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_3 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_4 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_5 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_6 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_7 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_8 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_9 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_10 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_11 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_12 :
    Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (gammatoneEnergy 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_0)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_1)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_2)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_3)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_4)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_5)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_6)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_7)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_8)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_9)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_10)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_11)
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_12

/-- The integers either side of each log energy of `constant_1024` through the same filters. -/
def log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz : List FixedBounds :=
  [(1808512833498645153942677469663863688626264709, 1808512833498645153942677469663863688626265761),
    (2287422084734432301695724195121973518061511741, 2287422084734432301695724195121973518062956536),
    (2805918037833961748218131257615847780264945065, 2805918037833961748218131257615847780266237451),
    (3329082125259683546002134872112838832266318311, 3329082125259683546002134872112838832267148692),
    (3852178327770747816921176380266441847458972499, 3852178327770747816921176380266441847459570523),
    (4375274487476039209928769987751011022351724450, 4375274487476039209928769987751011022352136854),
    (4898370604154822099054921008009353996084178254, 4898370604154822099054921008009353996084463710),
    (5421466705076920890875929847491387828865264103, 5421466705076920890875929847491387828865461894),
    (5944562798985389876886530326415734874789230683, 5944562798985389876886530326415734874789368005),
    (6467658889226284077648287155739507661663937225, 6467658889226284077648287155739507661664032998),
    (6990754971104024071060967796152620075142861626, 6990754971104024071060967796152620075142928182),
    (7513849571667883218543742002670733430966625131, 7513849571667883218543742002670733430966672931),
    (8003912692310559035550158117997232123635491320, 8003912692310559035550158117997232123635524691)]

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_0 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 0 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_1 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 1 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_2 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 2 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_3 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 3 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_4 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 4 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_5 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 5 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_6 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 6 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_7 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 7 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_8 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 8 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_9 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 9 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_10 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 10 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_11 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 11 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_12 :
    Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD 12 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_0)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_1)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_2)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_3)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_4)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_5)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_6)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_7)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_8)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_9)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_10)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_11)
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_12

theorem log_filterbank_energies_of_gammatone_filters_constant_1024 :
    EachWithin (logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ))
    [((5706660283750233 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7217831425544553 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8853916173206657 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((656545684721861 / 281474976710656 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6077665765435991 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3451482992780747 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7728266137803135 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1069195783148139 / 281474976710656 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2344716595375383 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2551041623007885 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5514733294683409 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2963691087400219 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6313973811766053 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  gammatoneLogEnergies_within (ls := log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_gammatone_filters_constant_1024 :
    EachWithin (energies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ))
    [((1998843134940025 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5591587076553901 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((8040947719514465 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5800558972023325 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((2092096930273387 / 140737488355328 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((3018239763098055 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((4354373289830385 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((785249351695117 / 17592186044416 : ℚ), (1 / 281474976710656 : ℚ)),
    ((4531473993725575 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((817186941109749 / 8796093022208 : ℚ), (1 / 140737488355328 : ℚ)),
    ((4715777647498713 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((6803380787471037 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((4795293096398195 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ))] :=
  gammatoneEnergies_within (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_cepstrum_of_gammatone_filters_constant_1024 :
    EachWithin (cepstrum (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ))
    [((6281202813065263 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-7014980068302635 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((3755341141591651 / 288230376151711744 : ℚ), (1 / 1152921504606846976 : ℚ)),
    ((-5888890808140923 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5850491249332925 / 576460752303423488 : ℚ), (1 / 1152921504606846976 : ℚ)),
    ((-7582762251305017 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((7453134735377995 / 1152921504606846976 : ℚ), (1 / 2305843009213693952 : ℚ)),
    ((-6539345539955161 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((1818577912974241 / 576460752303423488 : ℚ), (1 / 4611686018427387904 : ℚ)),
    ((-6138299733857397 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((4795429646936781 / 4611686018427387904 : ℚ), (1 / 9223372036854775808 : ℚ)),
    ((-5038626469357845 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((6342485836114823 / 36893488147419103232 : ℚ), (1 / 73786976294838206464 : ℚ))] :=
  gammatoneCepstrum_within (bounds := energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) (ls := log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) rfl
    energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_constant_1024_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed
    (fixedCosines_of_eq gammatone_fixed_cosines_of_52_hold)
    (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 13
gammatone filters from 20 Hz to 20000 Hz passes of `one_value`, for a transform of
2 points at 44100 Hz. -/
def energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz : List FixedBounds :=
  [(322189204182697666021157327120878873636814855, 322189204182697666021157327120878873636814892),
    (89999496834267804626227389103177195713167, 89999496834267804626227389103177195713328),
    (3483296064240777490764321159854487553508, 3483296064240777490764321159854487553514),
    (644977639401575135535771499086248488738, 644977639401575135535771499086248488740),
    (238638852670193322075432365527529960070, 238638852670193322075432365527529960072),
    (127814519715366322346297755364398679943, 127814519715366322346297755364398679945),
    (85139815257517320993540138538910980496, 85139815257517320993540138538910980498),
    (64984339754951856932858827975897678888, 64984339754951856932858827975897678890),
    (54164957462068846238147268907369113378, 54164957462068846238147268907369113380),
    (47854288991415730499288020018975769715, 47854288991415730499288020018975769717),
    (43965062688285981465632800653177192673, 43965062688285981465632800653177192675),
    (41477704326183724851531236469869313853, 41477704326183724851531236469869313855),
    (39846385586111624625812844208821334108, 39846385586111624625812844208821334110)]

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_0 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_1 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_2 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_3 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_4 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_5 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_6 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_7 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_8 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_9 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_10 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_11 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_12 :
    Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (gammatoneEnergy 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_0)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_1)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_2)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_3)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_4)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_5)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_6)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_7)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_8)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_9)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_10)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_11)
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_12

/-- The integers either side of each log energy of `one_value` through the same filters. -/
def log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz : List FixedBounds :=
  [(-2124264391239287322466279506289105377736870785, -2124264391239287322466279506289105377736870619),
    (-13803560945597267805657100204123814973116869441, -13803560945597267805657100204123814973114316236),
    (-18444720801183983374194300305052612417240133822, -18444720801183983374194300305052612417237675377),
    (-20851800611435282348299554061780086404346078826, -20851800611435282348299554061780086404341653095),
    (-22270862062657929348297066528539389301192708662, -22270862062657929348297066528539389301180747089),
    (-23161994394590534736838438136547422694645645598, -23161994394590534736838438136547422694623312489),
    (-23741864234027580074354237811500316503531448411, -23741864234027580074354237811500316503497921258),
    (-24127433023813609684693474024769808143748286360, -24127433023813609684693474024769808143704360460),
    (-24387352178226653113168932406952145133239162390, -24387352178226653113168932406952145133186462348),
    (-24564150216952330333613808027673914953375246787, -24564150216952330333613808027673914953315597055),
    (-24685131523128739198246004080852595073558150000, -24685131523128739198246004080852595073493223549),
    (-24768253359716819350646141718033459188299762810, -24768253359716819350646141718033459188230942813),
    (-24825520727218287794269177679093054142126436713, -24825520727218287794269177679093054142054799212)]

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_0 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 0 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_1 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 1 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_2 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 2 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_3 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 3 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_4 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 4 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_5 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 5 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_6 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 6 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_7 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 7 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_8 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 8 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_9 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 9 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_10 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 10 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_11 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 11 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_12 :
    Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD 12 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_0)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_1)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_2)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_3)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_4)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_5)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_6)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_7)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_8)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_9)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_10)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_11)
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_12

theorem log_filterbank_energies_of_gammatone_filters_one_value :
    EachWithin (logEnergies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ))
    [((-6702996522407143 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((-5444544791408633 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-1818789893471353 / 140737488355328 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-4112292576456221 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-1098038275425039 / 70368744177664 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-4567897966210173 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-1170564281955585 / 70368744177664 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-4758297163956235 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-4809557178814873 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-2422212222016241 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-152133868740899 / 8796093022208 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-2442338345761197 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-2447985344182051 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ))] :=
  gammatoneLogEnergies_within (ls := log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_gammatone_filters_one_value :
    EachWithin (energies (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ))
    [((8133198952448009 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((581608116569015 / 9223372036854775808 : ℚ), (1 / 147573952589676412928 : ℚ)),
    ((2881314972122237 / 1180591620717411303424 : ℚ), (1 / 4722366482869645213696 : ℚ)),
    ((8536207981491211 / 18889465931478580854784 : ℚ), (1 / 37778931862957161709568 : ℚ)),
    ((789589729322729 / 4722366482869645213696 : ℚ), (1 / 75557863725914323419136 : ℚ)),
    ((422902770845311 / 4722366482869645213696 : ℚ), (1 / 151115727451828646838272 : ℚ)),
    ((4507264290391347 / 75557863725914323419136 : ℚ), (1 / 151115727451828646838272 : ℚ)),
    ((6880484603501459 / 151115727451828646838272 : ℚ), (1 / 302231454903657293676544 : ℚ)),
    ((2867468972312499 / 75557863725914323419136 : ℚ), (1 / 302231454903657293676544 : ℚ)),
    ((316673120649671 / 9444732965739290427392 : ℚ), (1 / 302231454903657293676544 : ℚ)),
    ((1163745519533717 / 37778931862957161709568 : ℚ), (1 / 302231454903657293676544 : ℚ)),
    ((8783245535187461 / 302231454903657293676544 : ℚ), (1 / 604462909807314587353088 : ℚ)),
    ((4218900177554425 / 151115727451828646838272 : ℚ), (1 / 604462909807314587353088 : ℚ))] :=
  gammatoneEnergies_within (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_cepstrum_of_gammatone_filters_one_value :
    EachWithin (cepstrum (gammatoneFilterbank 2 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ))
    [((-1674831256371413 / 8796093022208 : ℚ), (1 / 70368744177664 : ℚ)),
    ((4102079782482093 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((5376402604123727 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((7506680240660039 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((2722979372771811 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((4119752088811339 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6282107314738871 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4850789288445675 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3692327181730239 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5533419587597473 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((981733089680881 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2531626244045659 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((77181790270955 / 140737488355328 : ℚ), (1 / 18014398509481984 : ℚ))] :=
  gammatoneCepstrum_within (bounds := energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) (ls := log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz) rfl
    energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed rfl
    log_energies_of_one_value_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2_points_and_44100_hz_fixed
    (fixedCosines_of_eq gammatone_fixed_cosines_of_52_hold)
    (by decide +kernel)

theorem log_filterbank_energies_of_gammatone_filters_positive_1024_seed_1_times_65536 :
    EachWithin (logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_times_65536.map (↑) : List ℝ))
    [((912920141769433 / 70368744177664 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((7425820239332517 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((3796584211511701 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((7976560148151485 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((1985582964252061 / 140737488355328 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((8288787073678721 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((8562669535454369 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((8716002111918965 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((8977821759385759 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((4552664825624101 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((1171002072449823 / 70368744177664 : ℚ), (1 / 562949953421312 : ℚ)),
    ((4787110048595905 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((1219466617650917 / 70368744177664 : ℚ), (1 / 562949953421312 : ℚ))] := by
  rw [positive_1024_seed_1_times_65536, map_cast_times]
  exact gammatoneLogEnergies_within_at_level (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) (ls := log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz)
    (shift := (15828683426557172986495290716356227368539639051, 15828683426557172986495290716356227368539639053)) rfl
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_gammatone_filters_positive_1024_seed_1_times_65536 :
    EachWithin (energies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_times_65536.map (↑) : List ℝ))
    (scaled (2 ^ 16) filterbank_energies_of_gammatone_filters_positive_1024_seed_1_expected) :=
  eachWithin_scaled (by rw [positive_1024_seed_1_times_65536, map_cast_times, energies_level])
    (by norm_num) filterbank_energies_of_gammatone_filters_positive_1024_seed_1

theorem filterbank_cepstrum_of_gammatone_filters_positive_1024_seed_1_times_65536 :
    EachWithin (cepstrum (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_times_65536.map (↑) : List ℝ))
    [((6911863846959679 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((-3617959725879563 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((391044989036769 / 18014398509481984 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((-1252949255141799 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6116947200534297 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2430029188506549 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-8487902109643343 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((175123120308755 / 1125899906842624 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((7107149603011889 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((5203076540860003 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-7215797830547891 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2838923766210259 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-5690692680780979 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ))] := by
  rw [positive_1024_seed_1_times_65536, map_cast_times]
  exact gammatoneCepstrum_within_at_level (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) (ls := log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz)
    (shift := (15828683426557172986495290716356227368539639051, 15828683426557172986495290716356227368539639053)) rfl
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed
    (fixedCosines_of_eq gammatone_fixed_cosines_of_52_hold)
    (by decide +kernel)

theorem log_filterbank_energies_of_gammatone_filters_positive_1024_seed_1_over_65536 :
    EachWithin (logEnergies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_over_65536.map (↑) : List ℝ))
    [((-2591634201087627 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-5060809296998201 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-1223365278326829 / 140737488355328 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-4510069388179233 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-4544297679322475 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-8395684925303995 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-3923960000876349 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-7541254848823507 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-7017615553889919 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-6762599770165033 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-3118612956732135 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-2912409439138909 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-5461793190246765 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] := by
  rw [positive_1024_seed_1_over_65536, map_cast_over]
  exact gammatoneLogEnergies_within_at_level (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) (ls := log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz)
    (shift := (-15828683426557172986495290716356227368539639053, -15828683426557172986495290716356227368539639051)) rfl
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_gammatone_filters_positive_1024_seed_1_over_65536 :
    EachWithin (energies (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_over_65536.map (↑) : List ℝ))
    (scaled (1 / 2 ^ 16) filterbank_energies_of_gammatone_filters_positive_1024_seed_1_expected) :=
  eachWithin_scaled (by rw [positive_1024_seed_1_over_65536, map_cast_over, energies_level])
    (by norm_num) filterbank_energies_of_gammatone_filters_positive_1024_seed_1

theorem filterbank_cepstrum_of_gammatone_filters_positive_1024_seed_1_over_65536 :
    EachWithin (cepstrum (gammatoneFilterbank 2048 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_over_65536.map (↑) : List ℝ))
    [((-1616761325654515 / 17592186044416 : ℚ), (1 / 140737488355328 : ℚ)),
    ((-3617959725879563 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((391044989036769 / 18014398509481984 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((-1252949255141799 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6116947200534297 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2430029188506549 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-8487902109643343 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((175123120308755 / 1125899906842624 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((7107149603011889 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((5203076540860003 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-7215797830547891 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2838923766210259 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-5690692680780979 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ))] := by
  rw [positive_1024_seed_1_over_65536, map_cast_over]
  exact gammatoneCepstrum_within_at_level (bounds := energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz) (ls := log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz)
    (shift := (-15828683426557172986495290716356227368539639053, -15828683426557172986495290716356227368539639051)) rfl
    energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_positive_1024_seed_1_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_2048_points_and_44100_hz_fixed
    (fixedCosines_of_eq gammatone_fixed_cosines_of_52_hold)
    (by decide +kernel)

end XtractSpec.Records
