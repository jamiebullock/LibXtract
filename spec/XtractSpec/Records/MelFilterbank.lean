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
# Certified values of the energies, the log energies and the cepstral coefficients of the mel filterbank at each count of bins and at each level

Written by `tests/reference/generate/lean_filterbank.py` with the records of
`tests/reference/values/lean_mel_filterbank.json`. A series that other modules
take too is in a module of its name in `Series`. A list named for a theorem is
the expected values of that theorem with their bounds, which the theorem of a
record at a level of its record states times a factor. A list of the cosines
or of the sines of the parts of a turn is the one that `Turns.lean` defines
for its count, by the theorem that follows it. Each theorem is about the
expected value of one record.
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

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 13 mel
filters of style 0 from 20 Hz to 20000 Hz passes of `positive_1024_seed_1`, for a transform
of 2048 points at 44100 Hz. -/
def energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz : List FixedBounds :=
  [(76613942363794029331445593327111990346118967505, 76613942363794029331445593327111990346217605919),
    (108696566478937976414245217508017883948664988776, 108696566478937976414245217508017883948773724876),
    (104293266620418639121111203740924536294169611963, 104293266620418639121111203740924536294253914745),
    (140713302460270301642839278241696498766118052469, 140713302460270301642839278241696498766201052181),
    (175884624010799641686708713187887046378663396019, 175884624010799641686708713187887046378752313947),
    (258796849213603116328961513374789644168046501136, 258796849213603116328961513374789644168141544289),
    (293186349534058804618425755250738370064167329156, 293186349534058804618425755250738370064257217000),
    (402882922101792711528786056808428306794598976902, 402882922101792711528786056808428306794691338867),
    (495531581246950192919961137912484652965899759113, 495531581246950192919961137912484652965993840746),
    (652506017834139803090321895048051173203247822189, 652506017834139803090321895048051173203343551158),
    (828775589894878215648182109171244700313910549879, 828775589894878215648182109171244700314006060775),
    (1044662194455458520786977533338429946691008006213, 1044662194455458520786977533338429946691104739041),
    (1362514993442231447697925510703431063618040572336, 1362514993442231447697925510703431063618140838586)]

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 22) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 10) (last := 37) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 22) (last := 55) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 37) (last := 79) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 55) (last := 109) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 79) (last := 147) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 109) (last := 196) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 147) (last := 258) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 196) (last := 336) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 258) (last := 436) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 336) (last := 563) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 436) (last := 724) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 563) (last := 929) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11)
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12

/-- The integers either side of each log energy of `positive_1024_seed_1` through the same filters. -/
def log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz : List FixedBounds :=
  [(5684772056089155190329668910053711794976716483, 5684772056089155190329668910053711794978554029),
    (6183996368433784314596235967720536828526644967, 6183996368433784314596235967720536828528072737),
    (6124974817439475264406700296103762854075912365, 6124974817439475264406700296103762854077066047),
    (6552460767096735144873641714283676253355374445, 6552460767096735144873641714283676253356216310),
    (6870885051231319727324745054720211417747226344, 6870885051231319727324745054720211417747947887),
    (7422109737626603172317628520177750532414350519, 7422109737626603172317628520177750532414874678),
    (7600180330452531724597148359724561906964167139, 7600180330452531724597148359724561906964604721),
    (8053813299968874152897138402486678217768983205, 8053813299968874152897138402486678217769310407),
    (8349232283526183123372385982911950071084011391, 8349232283526183123372385982911950071084282371),
    (8741995539943898593428075207469201152672112330, 8741995539943898593428075207469201152672321723),
    (9083291934571950840387442250788118383388130565, 9083291934571950840387442250788118383388295049),
    (9413698968354237386003955624459320847065888486, 9413698968354237386003955624459320847066020648),
    (9792831158042206189111472231780879543366946674, 9792831158042206189111472231780879543367051707)]

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11)
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12

theorem log_filterbank_energies_of_mel_filters_positive_1024_seed_1 :
    EachWithin (logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ))
    [((8968988860283207 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4878312973086125 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2415876589470603 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((646122516519637 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5420172601183857 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5855012206273809 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5995485135323713 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3176669225147235 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((411648933567685 / 70368744177664 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((431013657192387 / 70368744177664 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7165453897893145 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7426099089654029 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((965647706501213 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  melLogEnergies_within (ls := log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

def filterbank_energies_of_mel_filters_positive_1024_seed_1_expected : List (ℚ × ℚ) :=
  [((7554717990706623 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((5359154489186931 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((2571027522332493 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((6937701447215429 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((8671781481976045 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((6379834898093395 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((1806900383530325 / 8796093022208 : ℚ), (1 / 70368744177664 : ℚ)),
    ((4965915416051665 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((3053949154281785 / 8796093022208 : ℚ), (1 / 35184372088832 : ℚ)),
    ((4021378811646853 / 8796093022208 : ℚ), (1 / 35184372088832 : ℚ)),
    ((1276930980604593 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((6438227846627357 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((4198573480875155 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ))]

theorem filterbank_energies_of_mel_filters_positive_1024_seed_1 :
    EachWithin (energies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ))
    filterbank_energies_of_mel_filters_positive_1024_seed_1_expected :=
  melEnergies_within (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

def mel_fixed_cosines_of_52 : List FixedBounds :=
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
theorem mel_fixed_cosines_of_52_hold :
    fixedCosines 52 = mel_fixed_cosines_of_52 :=
  by decide +kernel

theorem filterbank_cepstrum_of_mel_filters_positive_1024_seed_1 :
    EachWithin (cepstrum (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1.map (↑) : List ℝ))
    [((2462090162472497 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((-1165808944414131 / 140737488355328 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((7644650067008903 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-5967769624572541 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4362486115014317 / 18014398509481984 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-5670998016054945 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2366554198941711 / 576460752303423488 : ℚ), (1 / 2305843009213693952 : ℚ)),
    ((-1468227665268425 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-6475738948314435 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2059091485889461 / 9007199254740992 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-1204204208722233 / 18014398509481984 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-4506308131674509 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-5345078154084943 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ))] :=
  melCepstrum_within (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) (ls := log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (fixedCosines_of_eq mel_fixed_cosines_of_52_hold)
    (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 13 mel
filters of style 0 from 20 Hz to 20000 Hz passes of `positive_4096_seed_3`, for a transform
of 8192 points at 44100 Hz. -/
def energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz : List FixedBounds :=
  [(313461310800898217928073614457756521158768239714, 313461310800898217928073614457756521159155148031),
    (355423147098118166035383899742727051435275114107, 355423147098118166035383899742727051435641387195),
    (497756805365157588342777643041979393205715887468, 497756805365157588342777643041979393206102117364),
    (596937735981465490134362847918867974798773185739, 596937735981465490134362847918867974799142005024),
    (776236749127785578115810961527990549477696191332, 776236749127785578115810961527990549478067622620),
    (999476713522497320102067999270118333578126972892, 999476713522497320102067999270118333578514317601),
    (1201033069525644652530654926971841612356517933871, 1201033069525644652530654926971841612356880649760),
    (1619779720077607661798512813762308219422960357698, 1619779720077607661798512813762308219423338003863),
    (2041213388159468142097028828762333399783609681359, 2041213388159468142097028828762333399783991369477),
    (2531333515932739028906136677431897605686415235553, 2531333515932739028906136677431897605686786189173),
    (3230348912507072623261863324448535778228571330877, 3230348912507072623261863324448535778228946709287),
    (4226797064289916104491457099407736450412131476591, 4226797064289916104491457099407736450412519563984),
    (5265215814085980334450630457576993477747786603346, 5265215814085980334450630457576993477748176194122)]

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_0 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 4) (last := 87) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_1 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 40) (last := 145) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_2 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 87) (last := 220) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_3 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 145) (last := 314) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_4 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 220) (last := 435) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_5 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 314) (last := 588) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_6 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 435) (last := 782) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_7 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 588) (last := 1029) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_8 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 782) (last := 1343) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_9 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1029) (last := 1743) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_10 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1343) (last := 2250) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_11 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1743) (last := 2896) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_12 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2250) (last := 3716) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_0)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_1)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_2)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_3)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_4)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_5)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_6)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_7)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_8)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_9)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_10)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_11)
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_12

/-- The integers either side of each log energy of `positive_4096_seed_3` through the same filters. -/
def log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz : List FixedBounds :=
  [(7695616858143141449430670117862517547127251710, 7695616858143141449430670117862517547129013378),
    (7874926412206089733424857611574852893436795845, 7874926412206089733424857611574852893438266665),
    (8355627105703500170961366021268072477223556963, 8355627105703500170961366021268072477224664426),
    (8614959721323461547429416601711652707986891413, 8614959721323461547429416601711652707987773244),
    (8989818834220091380857396782161754944055417249, 8989818834220091380857396782161754944056100194),
    (9350590360404658100158774502634446970429726750, 9350590360404658100158774502634446970430279879),
    (9612783613059286461915844541321067007466116866, 9612783613059286461915844541321067007466547902),
    (10039684940138418233439596872039828020390876123, 10039684940138418233439596872039828020391208883),
    (10369742055450487068290755025312426438185458256, 10369742055450487068290755025312426438185725141),
    (10676888350982362727241177238730737870805231182, 10676888350982362727241177238730737870805440340),
    (11024914006871311392426550284866301515488337409, 11024914006871311392426550284866301515488503263),
    (11408635767843548012862738936578276129468544218, 11408635767843548012862738936578276129468675266),
    (11722170149890630309892688177301779275323004653, 11722170149890630309892688177301779275323110263)]

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_0 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_1 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_2 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_3 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_4 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_5 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_6 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_7 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_8 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_9 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_10 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_11 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_12 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_0)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_1)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_2)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_3)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_4)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_5)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_6)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_7)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_8)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_9)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_10)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_11)
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_12

set_option maxRecDepth 32768 in
theorem log_filterbank_energies_of_mel_filters_positive_4096_seed_3 :
    EachWithin (logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ))
    [((6070771280948877 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6212221578081751 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3295713781147243 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6796004924205781 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3545858311667881 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3688157588029843 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7583149182691657 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((989989368751419 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((8180284104771067 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((8422579809499623 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((8697123643444315 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4499913369578937 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4623580877798723 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ))] :=
  melLogEnergies_within (ls := log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem filterbank_energies_of_mel_filters_positive_4096_seed_3 :
    EachWithin (energies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ))
    [((7727417918442547 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((8761857048635073 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((6135326313441831 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((919728208529141 / 2199023255552 : ℚ), (1 / 35184372088832 : ℚ)),
    ((4783928317052815 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((3079875410065153 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((7401937768956019 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((4991331625933823 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((6289974379424713 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((3900136814052709 / 2199023255552 : ℚ), (1 / 8796093022208 : ℚ)),
    ((4977140561132891 / 2199023255552 : ℚ), (1 / 4398046511104 : ℚ)),
    ((814051503496401 / 274877906944 : ℚ), (1 / 4398046511104 : ℚ)),
    ((8112349440007525 / 2199023255552 : ℚ), (1 / 4398046511104 : ℚ))] :=
  melEnergies_within (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem filterbank_cepstrum_of_mel_filters_positive_4096_seed_3 :
    EachWithin (cepstrum (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_4096_seed_3.map (↑) : List ℝ))
    [((3099640541565615 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((-4603617076287865 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((5558676089243363 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((-3927066120233873 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4330607673055809 / 144115188075855872 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((-5294058967633425 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((5425410240600869 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-602924231967975 / 9007199254740992 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-5745354455457543 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((4863547188618123 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((747093939290279 / 4503599627370496 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((5822039690164297 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-402191112218063 / 2305843009213693952 : ℚ), (1 / 73786976294838206464 : ℚ))] :=
  melCepstrum_within (bounds := energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) (ls := log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl
    energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed rfl
    log_energies_of_positive_4096_seed_3_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed
    (fixedCosines_of_eq mel_fixed_cosines_of_52_hold)
    (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 13 mel
filters of style 0 from 20 Hz to 20000 Hz passes of `constant_1024`, for a transform
of 2048 points at 44100 Hz. -/
def energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz : List FixedBounds :=
  [(40459870891491807827984302350861766285618985253, 40459870891491807827984302350861766285670199883),
    (51303579341480623703268037610769738296166080487, 51303579341480623703268037610769738296217925813),
    (65303305761659742291637690430758940147475302514, 65303305761659742291637690430758940147526373194),
    (82988852771644307912083480544451890955865917611, 82988852771644307912083480544451890955916647574),
    (105478610545921763209577781763659920372398825141, 105478610545921763209577781763659920372450048903),
    (134080836410392675028073455103346539087623363904, 134080836410392675028073455103346539087674357479),
    (170444970130175388611896809188487979158866877552, 170444970130175388611896809188487979158917998220),
    (216643248826841893093893767753916001271920129218, 216643248826841893093893767753916001271971494759),
    (275392315539229773336240513088956774617684281073, 275392315539229773336240513088956774617735638220),
    (350051730259440596794102738479646806444636514549, 350051730259440596794102738479646806444687903647),
    (444959701827368207449473326989846576201741317041, 444959701827368207449473326989846576201792722744),
    (565599936351896359959221101586853925234717876911, 565599936351896359959221101586853925234770124558),
    (718949978722597312876499841744415984454174602025, 718949978722597312876499841744415984454227644955)]

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 22) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 10) (last := 37) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 22) (last := 55) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 37) (last := 79) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 55) (last := 109) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 79) (last := 147) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 109) (last := 196) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 147) (last := 258) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 196) (last := 336) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 258) (last := 436) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 336) (last := 563) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 436) (last := 724) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 563) (last := 929) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (constant_1024.map (↑) : List ℝ))
    (energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11)
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12

/-- The integers either side of each log energy of `constant_1024` through the same filters. -/
def log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz : List FixedBounds :=
  [(4773519455857316348506642678229159654078548428, 4773519455857316348506642678229159654080355059),
    (5112419251736355456444055635109950319236192838, 5112419251736355456444055635109950319237635160),
    (5456788624691575494864662521674871519888857329, 5456788624691575494864662521674871519889973516),
    (5798847995625003851137115410667153542554501586, 5798847995625003851137115410667153542555374046),
    (6141104695399409911948010455116593094157636293, 6141104695399409911948010455116593094158329412),
    (6483550922590503751059017410784113435686380365, 6483550922590503751059017410784113435686923177),
    (6826047000396340477936977876852858117206132016, 6826047000396340477936977876852858117206560086),
    (7168357369467095188180334079242134111654640415, 7168357369467095188180334079242134111654978814),
    (7510817884573142771784609642625565115600483815, 7510817884573142771784609642625565115600749982),
    (7853192143038128251746978026427717019404589305, 7853192143038128251746978026427717019404798834),
    (8195592826659321399652366233678608280077365632, 8195592826659321399652366233678608280077530524),
    (8537994231903996503050453155936531940278541765, 8537994231903996503050453155936531940278673611),
    (8880397779379352554129696529717946405750890051, 8880397779379352554129696529717946405750995353)]

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11)
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12

theorem log_filterbank_energies_of_mel_filters_constant_1024 :
    EachWithin (logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ))
    [((7531285758075429 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4032987678794069 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8609294428147833 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2287242239533895 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((605559676133723 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5114619849841271 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5384801615813829 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1413709220856381 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2962495297687267 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6195076262831595 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6465182776061303 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1683822464637891 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7005398630963859 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  melLogEnergies_within (ls := log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_mel_filters_constant_1024 :
    EachWithin (energies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ))
    [((7979302594146873 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((5058923505049801 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((1609850778033357 / 35184372088832 : ℚ), (1 / 281474976710656 : ℚ)),
    ((8183332690086575 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((20314441454275 / 274877906944 : ℚ), (1 / 140737488355328 : ℚ)),
    ((3305347811984149 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((8403585839203655 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((1335167104527839 / 8796093022208 : ℚ), (1 / 70368744177664 : ℚ)),
    ((1697236182243651 / 8796093022208 : ℚ), (1 / 70368744177664 : ℚ)),
    ((8629441400207617 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((1371137942071911 / 4398046511104 : ℚ), (1 / 35184372088832 : ℚ)),
    ((1742889366341811 / 4398046511104 : ℚ), (1 / 35184372088832 : ℚ)),
    ((1107717834030733 / 2199023255552 : ℚ), (1 / 35184372088832 : ℚ))] :=
  melEnergies_within (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_cepstrum_of_mel_filters_constant_1024 :
    EachWithin (cepstrum (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (constant_1024.map (↑) : List ℝ))
    [((273447016144167 / 4398046511104 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-4613494834984419 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((5703721756501143 / 9223372036854775808 : ℚ), (1 / 18446744073709551616 : ℚ)),
    ((-8027284901990129 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((3891171346907243 / 4611686018427387904 : ℚ), (1 / 18446744073709551616 : ℚ)),
    ((-1373114279328657 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6144638791845245 / 4611686018427387904 : ℚ), (1 / 9223372036854775808 : ℚ)),
    ((-5054033287488301 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((4602030535521063 / 2305843009213693952 : ℚ), (1 / 4611686018427387904 : ℚ)),
    ((-1245053164666893 / 18014398509481984 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((234856320352357 / 144115188075855872 : ℚ), (1 / 9223372036854775808 : ℚ)),
    ((-8427530032820951 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((3385688737783469 / 4611686018427387904 : ℚ), (1 / 18446744073709551616 : ℚ))] :=
  melCepstrum_within (bounds := energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) (ls := log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl
    energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_constant_1024_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (fixedCosines_of_eq mel_fixed_cosines_of_52_hold)
    (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 13 mel
filters of style 0 from 20 Hz to 20000 Hz passes of `one_value`, for a transform
of 2 points at 44100 Hz. -/
def energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz : List FixedBounds :=
  [(0, 0),
    (0, 0),
    (0, 0),
    (0, 0),
    (0, 0),
    (0, 0),
    (0, 0),
    (0, 0),
    (0, 0),
    (0, 0),
    (0, 0),
    (0, 0),
    (0, 0)]

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_0 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_1 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_2 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_3 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_4 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_5 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_6 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_7 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_8 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_9 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_10 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_11 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_12 :
    Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melEnergy 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (one_value.map (↑) : List ℝ))
    (energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_0)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_1)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_2)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_3)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_4)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_5)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_6)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_7)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_8)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_9)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_10)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_11)
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_12

theorem filterbank_energies_of_mel_filters_one_value :
    EachWithin (energies (melFilterbank 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (one_value.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ)),
    ((0 : ℚ), (0 : ℚ))] :=
  melEnergies_within (bounds := energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz) rfl
    energies_of_one_value_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_fixed
    (by decide +kernel)

theorem log_filterbank_energies_of_mel_filters_positive_1024_seed_1_times_65536 :
    EachWithin (logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_times_65536.map (↑) : List ℝ))
    [((8485561983236161 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((4341235627354211 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((4329595678817981 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((8827804834243907 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((1119175133594661 / 70368744177664 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((1146352608912783 / 70368744177664 : ℚ), (1 / 562949953421312 : ℚ)),
    ((577566083489201 / 35184372088832 : ℚ), (1 / 562949953421312 : ℚ)),
    ((4709991996656297 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((1192063279588355 / 70368744177664 : ℚ), (1 / 562949953421312 : ℚ)),
    ((1211428003213057 / 70368744177664 : ℚ), (1 / 562949953421312 : ℚ)),
    ((2456510429277983 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((4978182156496187 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((2526476398542553 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ))] := by
  rw [positive_1024_seed_1_times_65536, map_cast_times]
  exact melLogEnergies_within_at_level (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) (ls := log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz)
    (shift := (15828683426557172986495290716356227368539639051, 15828683426557172986495290716356227368539639053)) rfl
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_mel_filters_positive_1024_seed_1_times_65536 :
    EachWithin (energies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_times_65536.map (↑) : List ℝ))
    (scaled (2 ^ 16) filterbank_energies_of_mel_filters_positive_1024_seed_1_expected) :=
  eachWithin_scaled (by rw [positive_1024_seed_1_times_65536, map_cast_times, energies_level])
    (by norm_num) filterbank_energies_of_mel_filters_positive_1024_seed_1

theorem filterbank_cepstrum_of_mel_filters_positive_1024_seed_1_times_65536 :
    EachWithin (cepstrum (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_times_65536.map (↑) : List ℝ))
    [((7534783411606851 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((-1165808944414131 / 140737488355328 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((7644650067008903 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-5967769624572541 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4362486115014317 / 18014398509481984 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-5670998016054945 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2366554198941711 / 576460752303423488 : ℚ), (1 / 2305843009213693952 : ℚ)),
    ((-1468227665268425 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-6475738948314435 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2059091485889461 / 9007199254740992 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-1204204208722233 / 18014398509481984 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-4506308131674509 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-5345078154084943 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ))] := by
  rw [positive_1024_seed_1_times_65536, map_cast_times]
  exact melCepstrum_within_at_level (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) (ls := log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz)
    (shift := (15828683426557172986495290716356227368539639051, 15828683426557172986495290716356227368539639053)) rfl
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (fixedCosines_of_eq mel_fixed_cosines_of_52_hold)
    (by decide +kernel)

theorem log_filterbank_energies_of_mel_filters_positive_1024_seed_1_over_65536 :
    EachWithin (logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_over_65536.map (↑) : List ℝ))
    [((-8002135106189115 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-3804158281622297 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-956859544673689 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-7317649404173623 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-7066456935146861 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-3315808665028455 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-3245572200503503 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-766661385754531 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-2950123299623879 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-5590411021252527 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-2660587819218787 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-2530265223338345 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-2380723942160507 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ))] := by
  rw [positive_1024_seed_1_over_65536, map_cast_over]
  exact melLogEnergies_within_at_level (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) (ls := log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz)
    (shift := (-15828683426557172986495290716356227368539639053, -15828683426557172986495290716356227368539639051)) rfl
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_mel_filters_positive_1024_seed_1_over_65536 :
    EachWithin (energies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_over_65536.map (↑) : List ℝ))
    (scaled (1 / 2 ^ 16) filterbank_energies_of_mel_filters_positive_1024_seed_1_expected) :=
  eachWithin_scaled (by rw [positive_1024_seed_1_over_65536, map_cast_over, energies_level])
    (by norm_num) filterbank_energies_of_mel_filters_positive_1024_seed_1

theorem filterbank_cepstrum_of_mel_filters_positive_1024_seed_1_over_65536 :
    EachWithin (cepstrum (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (positive_1024_seed_1_over_65536.map (↑) : List ℝ))
    [((-2610603086661857 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((-1165808944414131 / 140737488355328 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((7644650067008903 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-5967769624572541 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4362486115014317 / 18014398509481984 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-5670998016054945 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2366554198941711 / 576460752303423488 : ℚ), (1 / 2305843009213693952 : ℚ)),
    ((-1468227665268425 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-6475738948314435 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-2059091485889461 / 9007199254740992 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-1204204208722233 / 18014398509481984 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-4506308131674509 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-5345078154084943 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ))] := by
  rw [positive_1024_seed_1_over_65536, map_cast_over]
  exact melCepstrum_within_at_level (bounds := energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) (ls := log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz)
    (shift := (-15828683426557172986495290716356227368539639053, -15828683426557172986495290716356227368539639051)) rfl
    energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_positive_1024_seed_1_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (fixedCosines_of_eq mel_fixed_cosines_of_52_hold)
    (by decide +kernel)

/-- Two rationals either side of the root that each point of 40 mel filters from 20 Hz
to 20000 Hz is 700 times one less than. -/
private def roots_of_40_mel_filters_from_20_hz_to_20000_hz : List (ℚ × ℚ) :=
  [((2057142857142857142857142857142857142857 / 2000000000000000000000000000000000000000 : ℚ), (5142857142857142857142857142857142857143 / 5000000000000000000000000000000000000000 : ℚ)),
      ((11163772799390344087836263675486509318023 / 10000000000000000000000000000000000000000 : ℚ), (1395471599923793010979532959435813664753 / 1250000000000000000000000000000000000000 : ℚ)),
      ((3029197089634909856765916111649284217169 / 2500000000000000000000000000000000000000 : ℚ), (12116788358539639427063664446597136868677 / 10000000000000000000000000000000000000000 : ℚ)),
      ((6575579903133616797840857432945747678579 / 5000000000000000000000000000000000000000 : ℚ), (13151159806267233595681714865891495357159 / 10000000000000000000000000000000000000000 : ℚ)),
      ((14273832234437390379626634275799236254317 / 10000000000000000000000000000000000000000 : ℚ), (7136916117218695189813317137899618127159 / 5000000000000000000000000000000000000000 : ℚ)),
      ((15492343615182120148398555112874230828097 / 10000000000000000000000000000000000000000 : ℚ), (7746171807591060074199277556437115414049 / 5000000000000000000000000000000000000000 : ℚ)),
      ((4203718853298096345712816071358109879013 / 2500000000000000000000000000000000000000 : ℚ), (16814875413192385382851264285432439516053 / 10000000000000000000000000000000000000000 : ℚ)),
      ((18250307518618644087134750134053228414113 / 10000000000000000000000000000000000000000 : ℚ), (9125153759309322043567375067026614207057 / 5000000000000000000000000000000000000000 : ℚ)),
      ((49520694673543310134969627130589684117 / 25000000000000000000000000000000000000 : ℚ), (19808277869417324053987850852235873646801 / 10000000000000000000000000000000000000000 : ℚ)),
      ((21499247163466220595399451591617180267469 / 10000000000000000000000000000000000000000 : ℚ), (2149924716346622059539945159161718026747 / 1000000000000000000000000000000000000000 : ℚ)),
      ((11667284547473051586320174188426713207661 / 5000000000000000000000000000000000000000 : ℚ), (23334569094946103172640348376853426415323 / 10000000000000000000000000000000000000000 : ℚ)),
      ((25326566586577459200101701303560556174761 / 10000000000000000000000000000000000000000 : ℚ), (12663283293288729600050850651780278087381 / 5000000000000000000000000000000000000000 : ℚ)),
      ((27488614529559340991642048671054235705757 / 10000000000000000000000000000000000000000 : ℚ), (13744307264779670495821024335527117852879 / 5000000000000000000000000000000000000000 : ℚ)),
      ((29835229586752019362263595307436431410693 / 10000000000000000000000000000000000000000 : ℚ), (14917614793376009681131797653718215705347 / 5000000000000000000000000000000000000000 : ℚ)),
      ((32382167662069964860448626775745993207637 / 10000000000000000000000000000000000000000 : ℚ), (16191083831034982430224313387872996603819 / 5000000000000000000000000000000000000000 : ℚ)),
      ((8786632422631249993386170355354068567097 / 2500000000000000000000000000000000000000 : ℚ), (35146529690524999973544681421416274268389 / 10000000000000000000000000000000000000000 : ℚ)),
      ((38146876459226900828438108566656819643483 / 10000000000000000000000000000000000000000 : ℚ), (9536719114806725207109527141664204910871 / 2500000000000000000000000000000000000000 : ℚ)),
      ((8280670646057077250361312237836221379371 / 2000000000000000000000000000000000000000 : ℚ), (5175419153785673281475820148647638362107 / 1250000000000000000000000000000000000000 : ℚ)),
      ((1797513000094817958536752865702590721257 / 400000000000000000000000000000000000000 : ℚ), (22468912501185224481709410821282384015713 / 5000000000000000000000000000000000000000 : ℚ)),
      ((6096752914889905904138717126343894412573 / 1250000000000000000000000000000000000000 : ℚ), (9754804663823849446621947402150231060117 / 2000000000000000000000000000000000000000 : ℚ)),
      ((5293770561010689727481485073694165744311 / 1000000000000000000000000000000000000000 : ℚ), (52937705610106897274814850736941657443111 / 10000000000000000000000000000000000000000 : ℚ)),
      ((57456828134246041636273745198743041423781 / 10000000000000000000000000000000000000000 : ℚ), (28728414067123020818136872599371520711891 / 5000000000000000000000000000000000000000 : ℚ)),
      ((12472346737362201922564918662237796179871 / 2000000000000000000000000000000000000000 : ℚ), (15590433421702752403206148327797245224839 / 2500000000000000000000000000000000000000 : ℚ)),
      ((33842677665204978316310518717641596916333 / 5000000000000000000000000000000000000000 : ℚ), (67685355330409956632621037435283193832667 / 10000000000000000000000000000000000000000 : ℚ)),
      ((73463437517818143994755922913125697884509 / 10000000000000000000000000000000000000000 : ℚ), (7346343751781814399475592291312569788451 / 1000000000000000000000000000000000000000 : ℚ)),
      ((79734776091359889525718237687322168877151 / 10000000000000000000000000000000000000000 : ℚ), (2491711752854996547678694927728817777411 / 312500000000000000000000000000000000000 : ℚ)),
      ((86541478770269743115881696123732638770801 / 10000000000000000000000000000000000000000 : ℚ), (43270739385134871557940848061866319385401 / 5000000000000000000000000000000000000000 : ℚ)),
      ((18785849575005222163229609260522414644657 / 2000000000000000000000000000000000000000 : ℚ), (46964623937513055408074023151306036611643 / 5000000000000000000000000000000000000000 : ℚ)),
      ((2038953743739130115969160103508347875327 / 200000000000000000000000000000000000000 : ℚ), (101947687186956505798458005175417393766351 / 10000000000000000000000000000000000000000 : ℚ)),
      ((110650635003465330665783941143893592442629 / 10000000000000000000000000000000000000000 : ℚ), (11065063500346533066578394114389359244263 / 1000000000000000000000000000000000000000 : ℚ)),
      ((7506032851570041191758726055969732820547 / 625000000000000000000000000000000000000 : ℚ), (120096525625120659068139616895515725128753 / 10000000000000000000000000000000000000000 : ℚ)),
      ((130348781701736835761347826770216328081259 / 10000000000000000000000000000000000000000 : ℚ), (6517439085086841788067391338510816404063 / 500000000000000000000000000000000000000 : ℚ)),
      ((141476240071786617513327587885833930806919 / 10000000000000000000000000000000000000000 : ℚ), (3536906001794665437833189697145848270173 / 250000000000000000000000000000000000000 : ℚ)),
      ((959710087214757607001892832867413029527 / 62500000000000000000000000000000000000 : ℚ), (153553613954361217120302853258786084724321 / 10000000000000000000000000000000000000000 : ℚ)),
      ((16666199459697893471344484745626222932983 / 1000000000000000000000000000000000000000 : ℚ), (166661994596978934713444847456262229329831 / 10000000000000000000000000000000000000000 : ℚ)),
      ((180889395747461909198821909237419645881539 / 10000000000000000000000000000000000000000 : ℚ), (9044469787373095459941095461870982294077 / 500000000000000000000000000000000000000 : ℚ)),
      ((98165672302817322845090159163432270275317 / 5000000000000000000000000000000000000000 : ℚ), (39266268921126929138036063665372908110127 / 2000000000000000000000000000000000000000 : ℚ)),
      ((106545761611338982883212073283073678273869 / 5000000000000000000000000000000000000000 : ℚ), (213091523222677965766424146566147356547739 / 10000000000000000000000000000000000000000 : ℚ)),
      ((46256492930938657702569408681096969801189 / 2000000000000000000000000000000000000000 : ℚ), (115641232327346644256423521702742424502973 / 5000000000000000000000000000000000000000 : ℚ)),
      ((196114303550522626223960296420194011381 / 7812500000000000000000000000000000000 : ℚ), (251026308544668961566669179417848334567681 / 10000000000000000000000000000000000000000 : ℚ)),
      ((136227810603030575383370261716304625559827 / 5000000000000000000000000000000000000000 : ℚ), (54491124241212230153348104686521850223931 / 2000000000000000000000000000000000000000 : ℚ)),
      ((147857142857142857142857142857142857142857 / 5000000000000000000000000000000000000000 : ℚ), (59142857142857142857142857142857142857143 / 2000000000000000000000000000000000000000 : ℚ))]

private theorem points_of_40_mel_filters_from_20_hz_to_20000_hz :
    ∀ i < 40 + 2, FixedNat (melPoint ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) (40 + 1) i)
      (pointNat roots_of_40_mel_filters_from_20_hz_to_20000_hz i) :=
  fixedNat_melPoints (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 40 mel
filters of style 0 from 20 Hz to 20000 Hz passes of `positive_1024_seed_1`, for a transform
of 2048 points at 44100 Hz. -/
def energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz : List FixedBounds :=
  [(24762237037792818853688340418758539009003022352, 24762237037792818853688340418758539009109092692),
    (19982059429637972177146474282718119005049578029, 19982059429637972177146474282718119005142976219),
    (28652378575943621358463126010095536338571855005, 28652378575943621358463126010095536338671609531),
    (26083202111963784013739320641595868542199338728, 26083202111963784013739320641595868542287725868),
    (33661961529427620505451764487844623552870332494, 33661961529427620505451764487844623552980973224),
    (41497500412069333100462491836905345435034100248, 41497500412069333100462491836905345435153394864),
    (39221386717767033428379817917754703052606940771, 39221386717767033428379817917754703052708872037),
    (38796410111378095319377686044162193338697529098, 38796410111378095319377686044162193338793522198),
    (29923038076206813390330052743490698709895241809, 29923038076206813390330052743490698709971467301),
    (39833991990857886877931793501899956940398188528, 39833991990857886877931793501899956940472912339),
    (33732244897465937868643528374201551642984992423, 33732244897465937868643528374201551643051833267),
    (57975953436075529845154245315991160146594272554, 57975953436075529845154245315991160146694639381),
    (51110747671131063913344564325899118026506188848, 51110747671131063913344564325899118026592177246),
    (64845459384764751581464629938796436620973989214, 64845459384764751581464629938796436621063909362),
    (46006931627661979125366205862369878706488949869, 46006931627661979125366205862369878706560368604),
    (73513875643872153186501520715408234437360040706, 73513875643872153186501520715408234437450332730),
    (84079911556820504323984198911812902406851107653, 84079911556820504323984198911812902406954589561),
    (93438865506547316206169534940884336934707020370, 93438865506547316206169534940884336934806850084),
    (103507941679877344763770433271505370184942965167, 103507941679877344763770433271505370185047414634),
    (100361909993642189952382596775110279720646958744, 100361909993642189952382596775110279720741171209),
    (93301483240325488018768840408956338382847233394, 93301483240325488018768840408956338382926789425),
    (108137705097613608254644629122423778377929725695, 108137705097613608254644629122423778378011178273),
    (123498728940123143975605327698591832058505366920, 123498728940123143975605327698591832058594693337),
    (155794494861148929526269229377556018557299270560, 155794494861148929526269229377556018557403661859),
    (163106910347792192071416012459746056439551425447, 163106910347792192071416012459746056439651561868),
    (159852717344624970456559397580982076347373447226, 159852717344624970456559397580982076347463654822),
    (173736857082652259253443362221079305702930603619, 173736857082652259253443362221079305703017873178),
    (179112317238284242313102941240638667028285982315, 179112317238284242313102941240638667028374968370),
    (236020705376367928542224599466384750892324012748, 236020705376367928542224599466384750892427180671),
    (237740853773906749688324707130792865038409487183, 237740853773906749688324707130792865038505338570),
    (230743994545781777730212476764127922877760153712, 230743994545781777730212476764127922877849833066),
    (294393906662483020995616835663401669282568470328, 294393906662483020995616835663401669282666255125),
    (300154642818923298881153558833319765337417008363, 300154642818923298881153558833319765337513663053),
    (311992232566061845511552960495990140815821755329, 311992232566061845511552960495990140815914560558),
    (336721241123915984771442813857928575446547194193, 336721241123915984771442813857928575446638732649),
    (391153150594959472324710733263098099680901442904, 391153150594959472324710733263098099680999100584),
    (434718809668430580832973271433958269912438577016, 434718809668430580832973271433958269912537262609),
    (467349726126624557684463949241875747923060952993, 467349726126624557684463949241875747923159843924),
    (486722928162505775352465534899030510447162417426, 486722928162505775352465534899030510447258793932),
    (515793092701684674907059700990807967671523935050, 515793092701684674907059700990807967671617178983)]

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 0
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 7) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 1
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 4) (last := 11) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 2
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 7) (last := 14) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 3
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 11) (last := 18) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 4
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 14) (last := 23) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 5
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 18) (last := 27) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 6
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 23) (last := 32) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 7
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 27) (last := 38) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 8
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 32) (last := 44) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 9
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 38) (last := 50) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 10
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 44) (last := 57) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 11
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 50) (last := 65) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 12
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 57) (last := 73) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_13 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 13
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 13 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 65) (last := 82) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_14 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 14
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 14 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 73) (last := 92) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_15 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 15
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 15 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 82) (last := 103) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_16 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 16
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 16 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 92) (last := 114) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_17 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 17
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 17 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 103) (last := 127) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_18 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 18
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 18 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 114) (last := 140) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_19 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 19
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 19 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 127) (last := 155) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_20 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 20
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 20 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 140) (last := 171) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_21 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 21
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 21 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 155) (last := 188) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_22 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 22
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 22 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 171) (last := 207) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_23 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 23
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 23 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 188) (last := 227) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_24 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 24
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 24 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 207) (last := 249) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_25 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 25
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 25 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 227) (last := 273) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_26 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 26
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 26 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 249) (last := 299) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_27 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 27
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 27 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 273) (last := 328) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_28 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 28
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 28 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 299) (last := 358) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_29 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 29
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 29 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 328) (last := 392) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_30 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 30
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 30 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 358) (last := 428) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_31 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 31
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 31 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 392) (last := 467) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_32 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 32
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 32 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 428) (last := 510) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_33 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 33
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 33 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 467) (last := 556) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_34 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 34
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 34 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 510) (last := 606) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_35 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 35
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 35 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 556) (last := 661) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_36 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 36
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 36 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 606) (last := 720) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_37 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 37
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 37 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 661) (last := 784) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_38 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 38
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 38 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 720) (last := 854) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_39 :
    Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 39
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 39 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 784) (last := 929) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed :
    ∀ n < 40, Fixed (melEnergy 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 n
      (positive_1024_seed_1.map (↑) : List ℝ))
    (energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_13)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_14)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_15)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_16)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_17)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_18)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_19)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_20)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_21)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_22)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_23)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_24)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_25)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_26)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_27)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_28)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_29)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_30)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_31)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_32)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_33)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_34)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_35)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_36)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_37)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_38)
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_39

/-- The integers either side of each log energy of `positive_1024_seed_1` through the same filters. -/
def log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz : List FixedBounds :=
  [(4072753900734695201895903019272801049047350661, 4072753900734695201895903019272801049053464354),
    (3766630750540195867530301034531818110104251884, 3766630750540195867530301034531818110110922989),
    (4281013129844630846102127817788439421256315288, 4281013129844630846102127817788439421261284317),
    (4146930414326111581361805579558830445849032648, 4146930414326111581361805579558830445853869111),
    (4510988405482580200474102966680568530434592302, 4510988405482580200474102966680568530439283408),
    (4809661012155860730205979125982805267309674777, 4809661012155860730205979125982805267313777750),
    (4729148518540145526213308826297542816065994997, 4729148518540145526213308826297542816069704231),
    (4713599428338236084309304965425310513234557266, 4713599428338236084309304965425310513238088676),
    (4342944584811225476269162977364238779428671296, 4342944584811225476269162977364238779432307048),
    (4751268631763383912872809357413791588207650642, 4751268631763383912872809357413791588210327991),
    (4513965272977643656286674358268529396072886191, 4513965272977643656286674358268529396075714301),
    (5286925695980281616980986772954936848019053074, 5286925695980281616980986772954936848021523899),
    (5107044634925472926963743032527838351246487341, 5107044634925472926963743032527838351248888536),
    (5446746840892340568061516861396915827244575459, 5446746840892340568061516861396915827246554603),
    (4956894283200972527155675666127467697292784443, 4956894283200972527155675666127467697295000030),
    (5625819729005612736219727537470474076338987138, 5625819729005612736219727537470474076340740131),
    (5817489819885224473030781444914253000271007160, 5817489819885224473030781444914253000272763757),
    (5968121117366899946891903114483474149324026233, 5968121117366899946891903114483474149325551102),
    (6114187021210554782432249386783318032159631582, 6114187021210554782432249386783318032161071815),
    (6070134181628335949354445701457589218094967056, 6070134181628335949354445701457589218096306855),
    (5966021104603997800950393773065008713036908856, 5966021104603997800950393773065008713038125840),
    (6176639271445161763494870433766296689062426030, 6176639271445161763494870433766296689063501078),
    (6366214019825818335026096985932921988642120520, 6366214019825818335026096985932921988643152849),
    (6697773555559113537431555559473838297584292588, 6697773555559113537431555559473838297585248929),
    (6763238665977591542286727407252617038407162799, 6763238665977591542286727407252617038408039034),
    (6734475339221772591386224992775504087409438814, 6734475339221772591386224992775504087410244237),
    (6853349321192568934209370770891365345708080866, 6853349321192568934209370770891365345708797788),
    (6896839329281501350508651061493902768208868745, 6896839329281501350508651061493902768209577829),
    (7290626182230622076600754233322248778856929047, 7290626182230622076600754233322248778857552919),
    (7300990419567087359541077677268620313727337988, 7300990419567087359541077677268620313727913423),
    (7258355129121104015354689751563691682847877877, 7258355129121104015354689751563691682848432584),
    (7606046713924777429401565915120396260598872683, 7606046713924777429401565915120396260599346756),
    (7633705530712138681848080367018372000819131338, 7633705530712138681848080367018372000819590938),
    (7688912147939811033540558713649234087739653101, 7688912147939811033540558713649234087740077653),
    (7797778489325637858243296800374895925311950549, 7797778489325637858243296800374895925312338553),
    (8011642653503020824313569953295381659606518883, 8011642653503020824313569953295381659606875222),
    (8162360344857991611564573521648163184892161727, 8162360344857991611564573521648163184892485730),
    (8265662317906941297239663486165998602490752779, 8265662317906941297239663486165998602491054787),
    (8323633079432582177374125761766596761662686782, 8323633079432582177374125761766596761662969396),
    (8406428683996675025621134142657405285878457914, 8406428683996675025621134142657405285878715931)]

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_13 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 13 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 13 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_14 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 14 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 14 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_15 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 15 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 15 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_16 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 16 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 16 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_17 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 17 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 17 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_18 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 18 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 18 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_19 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 19 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 19 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_20 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 20 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 20 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_21 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 21 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 21 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_22 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 22 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 22 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_23 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 23 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 23 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_24 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 24 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 24 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_25 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 25 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 25 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_26 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 26 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 26 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_27 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 27 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 27 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_28 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 28 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 28 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_29 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 29 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 29 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_30 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 30 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 30 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_31 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 31 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 31 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_32 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 32 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 32 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_33 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 33 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 33 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_34 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 34 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 34 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_35 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 35 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 35 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_36 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 36 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 36 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_37 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 37 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 37 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_38 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 38 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 38 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_39 :
    Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD 39 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD 39 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed :
    ∀ n < 40, Fixed ((logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_0)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_1)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_2)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_3)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_4)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_5)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_6)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_7)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_8)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_9)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_10)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_11)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_12)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_13)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_14)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_15)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_16)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_17)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_18)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_19)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_20)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_21)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_22)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_23)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_24)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_25)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_26)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_27)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_28)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_29)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_30)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_31)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_32)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_33)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_34)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_35)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_36)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_37)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_38)
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_39

theorem log_filterbank_energies_of_mel_filters_positive_1024_seed_1_through_40_filters :
    EachWithin (logEnergies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ))
    [((6425672657751957 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1485673871752219 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6754247785744545 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1635675640266921 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3558542396990477 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((474269192481935 / 140737488355328 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1865320190630093 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7436748623776289 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6851958392997749 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((3748090073801061 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7121781462754711 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4170648990367233 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8057495707422841 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2148362821708009 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7820600222661555 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4437989244033595 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4589190285428679 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4708017427114689 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((150726347132585 / 35184372088832 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4788491545332335 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2353180404572785 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4872509246895881 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5022057354510491 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5283611710003717 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5335254576268831 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1328141078071767 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5406339349311777 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5440646916460881 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2875644984871229 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5759465911389627 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((178932268674189 / 35184372088832 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3000056447950001 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3010965927574111 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3032741098594317 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6151362597802357 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3160035837974831 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6438966970384765 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1630114464588819 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6566188725768745 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((828937867666687 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  melLogEnergies_within (ls := log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_mel_filters_positive_1024_seed_1_through_40_filters :
    EachWithin (energies (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ))
    [((4883490181232627 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((7881532744922133 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((5650685325038503 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((5144004607276589 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((6638651360904787 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((8183938934868581 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((1933763664387567 / 70368744177664 : ℚ), (1 / 562949953421312 : ℚ)),
    ((7651242799946835 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((1475319681484957 / 70368744177664 : ℚ), (1 / 562949953421312 : ℚ)),
    ((490991859069917 / 17592186044416 : ℚ), (1 / 562949953421312 : ℚ)),
    ((6652512311237959 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((2858435194289611 / 70368744177664 : ℚ), (1 / 281474976710656 : ℚ)),
    ((5039908834296397 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((6394255973717235 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((1134158429069957 / 35184372088832 : ℚ), (1 / 281474976710656 : ℚ)),
    ((7249027810841235 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((2072729848175501 / 35184372088832 : ℚ), (1 / 281474976710656 : ℚ)),
    ((1151722937911239 / 17592186044416 : ℚ), (1 / 140737488355328 : ℚ)),
    ((637916941962123 / 8796093022208 : ℚ), (1 / 140737488355328 : ℚ)),
    ((4948224197955893 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((4600118282964139 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((5331600495739143 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((6088957444084369 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((3840630820144257 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((4020895779523805 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((3940673728328731 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((535368024798729 / 4398046511104 : ℚ), (1 / 140737488355328 : ℚ)),
    ((4415459522275811 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((5818359602940729 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((2930382267439067 / 17592186044416 : ℚ), (1 / 70368744177664 : ℚ)),
    ((5688278637865551 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((3628685057833069 / 17592186044416 : ℚ), (1 / 70368744177664 : ℚ)),
    ((7399383226263291 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((7691202343874625 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((4150409735627421 / 17592186044416 : ℚ), (1 / 70368744177664 : ℚ)),
    ((4821334819662351 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((2679161513372179 / 8796093022208 : ℚ), (1 / 35184372088832 : ℚ)),
    ((22502070801211 / 68719476736 : ℚ), (1 / 35184372088832 : ℚ)),
    ((5999323276595247 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((3178820359495283 / 8796093022208 : ℚ), (1 / 35184372088832 : ℚ))] :=
  melEnergies_within (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (by decide +kernel)

def mel_fixed_cosines_of_160 : List FixedBounds :=
  [(1427247692705959881058285969449495136382746624, 1427247692705959881058285969449495136382746624),
    (1426147336459371776589516565225309903041074057, 1426147336459371776589516565225309903041074478),
    (1422847964389184290316085638258047714516196705, 1422847964389184290316085638258047714516198390),
    (1417354663887986393233277328507270573078155471, 1417354663887986393233277328507270573078159258),
    (1409675905226988569576062167712848795030008572, 1409675905226988569576062167712848795030015299),
    (1399823528495478547756649234064785043937652023, 1399823528495478547756649234064785043937662526),
    (1387812725344261805478072754672340782138496413, 1387812725344261805478072754672340782138511527),
    (1373662015561237140503099213845683411402746605, 1373662015561237140503099213845683411402767164),
    (1357393218515226071712178021525310748952421972, 1357393218515226071712178021525310748952448808),
    (1339031419512087615721470875238241484535944153, 1339031419512087615721470875238241484535978097),
    (1318604931114994871517969156939859888197855938, 1318604931114994871517969156939859888197897821),
    (1296145249488514743055913036709987030801564363, 1296145249488514743055913036709987030801615014),
    (1271687005833805064638046136334236338975955675, 1271687005833805064638046136334236338976015921),
    (1245267912989812535067237139713246740138765759, 1245267912989812535067237139713246740138836427),
    (1216928707282808542931625119017414072357436260, 1216928707282808542931625119017414072357518177),
    (1186713085713926683950977518097688396955421438, 1186713085713926683950977518097688396955515429),
    (1154667638581554234794413344299743800593575161, 1154667638581554234794413344299743800593682049),
    (1120841777642468972090379434412176856167294777, 1120841777642468972090379434412176856167415387),
    (1085287659922491656669293433851324565211648365, 1085287659922491656669293433851324565211783521),
    (1048060107294132634594083539679311241289428944, 1048060107294132634594083539679311241289579470),
    (1009216521945237994791381332037992686769560217, 1009216521945237994791381332037992686769726937),
    (968816797868976503953552595623663362072011530, 968816797868976503953552595623663362072195268),
    (926923228511643343524226315318489552011655067, 926923228511643343524226315318489552011856649),
    (883600410720681041584175795521676124149565853, 883600410720681041584175795521676124149786105),
    (838915145141022789374262393106893466544977421, 838915145141022789374262393106893466545217171),
    (792936333213339761644313179630138478080922243, 792936333213339761644313179630138478081182321),
    (745734870933013677743993252325542714855228917, 745734870933013677743993252325542714855510154),
    (697383539533650567263191138164854093062475201, 697383539533650567263191138164854093062778433),
    (647956893263693838578320179823860063370940894, 647956893263693838578320179823860063371266960),
    (597531144429176978839492345593098327527704846, 597531144429176978839492345593098327528054589),
    (546184045879871628467686761573143975803299721, 546184045879871628467686761573143975803673989),
    (493994771120028872257141080531687781763361398, 493994771120028872257141080531687781763761044),
    (441043792228574294265270359574996232402068390, 441043792228574294265270359574996232402494272),
    (387412755776995007194699306752867568318013571, 387412755776995007194699306752867568318466556),
    (333184356936244280817146153037546947249320193, 333184356936244280817146153037546947249801157),
    (278442211966781797588551005292189080822065020, 278442211966781797588551005292189080822574845),
    (223270729288360651275045120835520167344295157, 223270729288360651275045120835520167344834737),
    (167754979328362131989625260104011255873174950, 167754979328362131989625260104011255873745188),
    (111980563349362731820129465260465943215508960, 111980563349362731820129465260465943216110772),
    (56033481458191755158234277284095719201560897, 56033481458191755158234277284095719202195212),
    (-284357, 383403),
    (-56033481458191755158234277284095719202130167, -56033481458191755158234277284095719201428003),
    (-111980563349362731820129465260465943216079914, -111980563349362731820129465260465943215342337),
    (-167754979328362131989625260104011255873748734, -167754979328362131989625260104011255872974684),
    (-223270729288360651275045120835520167344872938, -223270729288360651275045120835520167344061302),
    (-278442211966781797588551005292189080822647985, -278442211966781797588551005292189080821797593),
    (-333184356936244280817146153037546947249909550, -333184356936244280817146153037546947249019180),
    (-387412755776995007194699306752867568318610550, -387412755776995007194699306752867568317678921),
    (-441043792228574294265270359574996232402674245, -441043792228574294265270359574996232401700017),
    (-493994771120028872257141080531687781763977410, -493994771120028872257141080531687781762959181),
    (-546184045879871628467686761573143975803927195, -546184045879871628467686761573143975802863500),
    (-597531144429176978839492345593098327528345114, -597531144429176978839492345593098327527234424),
    (-647956893263693838578320179823860063371595316, -647956893263693838578320179823860063370436034),
    (-697383539533650567263191138164854093063145169, -697383539533650567263191138164854093061935629),
    (-745734870933013677743993252325542714855915853, -745734870933013677743993252325542714854654316),
    (-792936333213339761644313179630138478081627601, -792936333213339761644313179630138478080312255),
    (-838915145141022789374262393106893466545702689, -838915145141022789374262393106893466544331644),
    (-883600410720681041584175795521676124150312553, -883600410720681041584175795521676124148883840),
    (-926923228511643343524226315318489552012424758, -926923228511643343524226315318489552010936328),
    (-968816797868976503953552595623663362072805808, -968816797868976503953552595623663362071255525),
    (-1009216521945237994791381332037992686770380720, -1009216521945237994791381332037992686768766361),
    (-1048060107294132634594083539679311241290277348, -1048060107294132634594083539679311241288596600),
    (-1085287659922491656669293433851324565212526390, -1085287659922491656669293433851324565210776845),
    (-1120841777642468972090379434412176856168204187, -1120841777642468972090379434412176856166383338),
    (-1154667638581554234794413344299743800594517766, -1154667638581554234794413344299743800592623005),
    (-1186713085713926683950977518097688396956399096, -1186713085713926683950977518097688396954427712),
    (-1216928707282808542931625119017414072358450878, -1216928707282808542931625119017414072356400050),
    (-1245267912989812535067237139713246740139819296, -1245267912989812535067237139713246740137686091),
    (-1271687005833805064638046136334236338977050143, -1271687005833805064638046136334236338974831512),
    (-1296145249488514743055913036709987030802701831, -1296145249488514743055913036709987030800394601),
    (-1318604931114994871517969156939859888199038532, -1318604931114994871517969156939859888196639407),
    (-1339031419512087615721470875238241484537174059, -1339031419512087615721470875238241484534679612),
    (-1357393218515226071712178021525310748953701440, -1357393218515226071712178021525310748951108108),
    (-1373662015561237140503099213845683411404077950, -1373662015561237140503099213845683411401382031),
    (-1387812725344261805478072754672340782139882016, -1387812725344261805478072754672340782137079662),
    (-1399823528495478547756649234064785043939094335, -1399823528495478547756649234064785043936181548),
    (-1409675905226988569576062167712848795031510118, -1409675905226988569576062167712848795028482743),
    (-1417354663887986393233277328507270573079718853, -1417354663887986393233277328507270573076572572),
    (-1422847964389184290316085638258047714517824602, -1422847964389184290316085638258047714514554929),
    (-1426147336459371776589516565225309903042769231, -1426147336459371776589516565225309903039371504),
    (-1427247692705959881058285969449495136384511924, -1427247692705959881058285969449495136380981300),
    (-1426147336459371776589516565225309903042912420, -1426147336459371776589516565225309903039243868),
    (-1422847964389184290316085638258047714518111581, -1422847964389184290316085638258047714514299032),
    (-1417354663887986393233277328507270573080150402, -1417354663887986393233277328507270573076187586),
    (-1409675905226988569576062167712848795032087199, -1409675905226988569576062167712848795027967636),
    (-1399823528495478547756649234064785043939818090, -1399823528495478547756649234064785043935535081),
    (-1387812725344261805478072754672340782140753770, -1387812725344261805478072754672340782136300389),
    (-1373662015561237140503099213845683411405099214, -1373662015561237140503099213845683411400468300),
    (-1357393218515226071712178021525310748954873910, -1357393218515226071712178021525310748950058057),
    (-1339031419512087615721470875238241484538499619, -1339031419512087615721470875238241484533491168),
    (-1318604931114994871517969156939859888200519255, -1318604931114994871517969156939859888195310284),
    (-1296145249488514743055913036709987030804339986, -1296145249488514743055913036709987030798922298),
    (-1271687005833805064638046136334236338978848194, -1271687005833805064638046136334236338973213308),
    (-1245267912989812535067237139713246740141779906, -1245267912989812535067237139713246740135919047),
    (-1216928707282808542931625119017414072360576915, -1216928707282808542931625119017414072354481000),
    (-1186713085713926683950977518097688396958693635, -1186713085713926683950977518097688396952353262),
    (-1154667638581554234794413344299743800596984092, -1154667638581554234794413344299743800590389529),
    (-1120841777642468972090379434412176856170845804, -1120841777642468972090379434412176856163986975),
    (-1085287659922491656669293433851324565215347021, -1085287659922491656669293433851324565208213493),
    (-1048060107294132634594083539679311241293280943, -1048060107294132634594083539679311241285861913),
    (-1009216521945237994791381332037992686773571463, -1009216521945237994791381332037992686765855740),
    (-968816797868976503953552595623663362076188122, -968816797868976503953552595623663362068164115),
    (-926923228511643343524226315318489552016003311, -926923228511643343524226315318489552007659013),
    (-883600410720681041584175795521676124154092265, -883600410720681041584175795521676124145415236),
    (-838915145141022789374262393106893466549688740, -838915145141022789374262393106893466540666090),
    (-792936333213339761644313179630138478085825438, -792936333213339761644313179630138478076443811),
    (-745734870933013677743993252325542714860331198, -745734870933013677743993252325542714850576751),
    (-697383539533650567263191138164854093067784029, -697383539533650567263191138164854093057642415),
    (-647956893263693838578320179823860063376463991, -647956893263693838578320179823860063365920339),
    (-597531144429176978839492345593098327533450207, -597531144429176978839492345593098327522489100),
    (-546184045879871628467686761573143975809275622, -546184045879871628467686761573143975797881077),
    (-493994771120028872257141080531687781769576410, -493994771120028872257141080531687781757731856),
    (-441043792228574294265270359574996232408531392, -441043792228574294265270359574996232396219644),
    (-387412755776995007194699306752867568324733761, -387412755776995007194699306752867568311936999),
    (-333184356936244280817146153037546947256307103, -333184356936244280817146153037546947243006845),
    (-278442211966781797588551005292189080829328526, -278442211966781797588551005292189080815505605),
    (-223270729288360651275045120835520167351845498, -223270729288360651275045120835520167337480031),
    (-167754979328362131989625260104011255881022739, -167754979328362131989625260104011255866094100),
    (-111980563349362731820129465260465943223665202, -111980563349362731820129465260465943208151995),
    (-56033481458191755158234277284095719210037003, -56033481458191755158234277284095719193917029),
    (-8523448, 8226325),
    (56033481458191755158234277284095719192978387, 56033481458191755158234277284095719210381857),
    (111980563349362731820129465260465943206571392, 111980563349362731820129465260465943224653391),
    (167754979328362131989625260104011255863870191, 167754979328362131989625260104011255882656520),
    (223270729288360651275045120835520167334610566, 223270729288360651275045120835520167354128032),
    (278442211966781797588551005292189080811987425, 278442211966781797588551005292189080832263878),
    (333184356936244280817146153037546947238835873, 333184356936244280817146153037546947259900248),
    (387412755776995007194699306752867568307108235, 387412755776995007194699306752867568328990590),
    (441043792228574294265270359574996232390727157, 441043792228574294265270359574996232413458718),
    (493994771120028872257141080531687781751568773, 493994771120028872257141080531687781775181977),
    (546184045879871628467686761573143975791039572, 546184045879871628467686761573143975815568114),
    (597531144429176978839492345593098327514960382, 597531144429176978839492345593098327540439263),
    (647956893263693838578320179823860063357694636, 647956893263693838578320179823860063384160215),
    (697383539533650567263191138164854093048708962, 697383539533650567263191138164854093076199003),
    (745734870933013677743993252325542714840923769, 745734870933013677743993252325542714869477499),
    (792936333213339761644313179630138478066058492, 792936333213339761644313179630138478095716654),
    (838915145141022789374262393106893466529534577, 838915145141022789374262393106893466560339491),
    (883600410720681041584175795521676124133522600, 883600410720681041584175795521676124165518221),
    (926923228511643343524226315318489551994989233, 926923228511643343524226315318489552028221214),
    (968816797868976503953552595623663362054700052, 968816797868976503953552595623663362089215809),
    (1009216521945237994791381332037992686751579109, 1009216521945237994791381332037992686787427889),
    (1048060107294132634594083539679311241270753259, 1048060107294132634594083539679311241307986212),
    (1085287659922491656669293433851324565192252161, 1085287659922491656669293433851324565230922409),
    (1120841777642468972090379434412176856147151078, 1120841777642468972090379434412176856187313793),
    (1154667638581554234794413344299743800572655916, 1154667638581554234794413344299743800614368401),
    (1186713085713926683950977518097688396933697485, 1186713085713926683950977518097688396977019250),
    (1216928707282808542931625119017414072334877277, 1216928707282808542931625119017414072379870128),
    (1245267912989812535067237139713246740115340223, 1245267912989812535067237139713246740162068349),
    (1271687005833805064638046136334236338951630816, 1271687005833805064638046136334236339000160882),
    (1296145249488514743055913036709987030776306117, 1296145249488514743055913036709987030826707357),
    (1318604931114994871517969156939859888171628896, 1318604931114994871517969156939859888223973211),
    (1339031419512087615721470875238241484508711510, 1339031419512087615721470875238241484563073573),
    (1357393218515226071712178021525310748924145474, 1357393218515226071712178021525310748980602835),
    (1373662015561237140503099213845683411373386493, 1373662015561237140503099213845683411432019691),
    (1387812725344261805478072754672340782108011365, 1387812725344261805478072754672340782168904041),
    (1399823528495478547756649234064785043905999096, 1399823528495478547756649234064785043969238113),
    (1409675905226988569576062167712848794997143137, 1409675905226988569576062167712848795062818706),
    (1417354663887986393233277328507270573044031152, 1417354663887986393233277328507270573112236958),
    (1422847964389184290316085638258047714480765311, 1422847964389184290316085638258047714551598645),
    (1426147336459371776589516565225309903004285511, 1426147336459371776589516565225309903077847414)]

set_option maxHeartbeats 0 in
theorem mel_fixed_cosines_of_160_hold :
    fixedCosines 160 = mel_fixed_cosines_of_160 :=
  by decide +kernel

theorem filterbank_cepstrum_of_mel_filters_positive_1024_seed_1_through_40_filters :
    EachWithin (cepstrum (melFilterbank 2048 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_1024_seed_1.map (↑) : List ℝ))
    [((3022729602466517 / 17592186044416 : ℚ), (1 / 70368744177664 : ℚ)),
    ((-3777862576999299 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((1617642922988697 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-595226876627459 / 281474976710656 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((845243852785187 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-849790518410525 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-6907642610246069 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-6581751332190681 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((-3790512176163891 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-2530208000174105 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-8894738597209349 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-8695127612551495 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-8343161049299481 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((1614911893550419 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1377323463070749 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((-623687873111931 / 9007199254740992 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-2319518372181223 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((7653567111028019 / 288230376151711744 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((-6391337441617789 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-5600955234211851 / 4611686018427387904 : ℚ), (1 / 9223372036854775808 : ℚ)),
    ((4577011402897711 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-6303094429877419 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-79029144844503 / 562949953421312 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-7617814231096595 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((4658945793563421 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((826084190293751 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((2221261648540265 / 9007199254740992 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((6998544559194937 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((7635274080614039 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((1244412430838087 / 18014398509481984 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((6481931673607631 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((791323532124761 / 2251799813685248 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-6842662298251371 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((8950871876987469 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6805432538094319 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((445978508911317 / 562949953421312 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((1671229091472851 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-5040006060129675 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-8591243090150181 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-4192849458308863 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ))] :=
  melCepstrum_within (bounds := energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) (ls := log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz) rfl
    energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed rfl
    log_energies_of_positive_1024_seed_1_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2048_points_and_44100_hz_fixed
    (fixedCosines_of_eq mel_fixed_cosines_of_160_hold)
    (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 40 mel
filters of style 0 from 20 Hz to 20000 Hz passes of `positive_4096_seed_3`, for a transform
of 8192 points at 44100 Hz. -/
def energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz : List FixedBounds :=
  [(104363059911314891878685477999775778267891593146, 104363059911314891878685477999775778268334507484),
    (83370255937260198280860773962266657057670933736, 83370255937260198280860773962266657057998924989),
    (115081789885847725201885413282174542047621877461, 115081789885847725201885413282174542048038795089),
    (119691996022554175761677478834568781991742202626, 119691996022554175761677478834568781992168161011),
    (107909736896033879426698023227031277309844576806, 107909736896033879426698023227031277310173390693),
    (120003060097402358493383687430046817564389595262, 120003060097402358493383687430046817564731786830),
    (124350702713733690306856324453352716706111557351, 124350702713733690306856324453352716706467911663),
    (164400508180265527305859389071276357526540163322, 164400508180265527305859389071276357526942391074),
    (185920933462416646861631543302219967003335719859, 185920933462416646861631543302219967003745714520),
    (163271412055459535716992415485454831143546235171, 163271412055459535716992415485454831143894571183),
    (213970059188720210407669184931723711448810496836, 213970059188720210407669184931723711449215606829),
    (199241646560739144034696081690542738886841677140, 199241646560739144034696081690542738887205346259),
    (214485129133571924347737112671591927503233300819, 214485129133571924347737112671591927503578748124),
    (228427836633711701197975256230676796053221415591, 228427836633711701197975256230676796053575067256),
    (289636431961322886543522232579816998879115904353, 289636431961322886543522232579816998879507465884),
    (305622811361932959803048119614704032540917617528, 305622811361932959803048119614704032541310142206),
    (339866243187181035492634231684016214608193518298, 339866243187181035492634231684016214608588647302),
    (329364515739941147424363230162659192568010174831, 329364515739941147424363230162659192568378114928),
    (367825512528992302043998041094561004349581999849, 367825512528992302043998041094561004349947101172),
    (424249846151861033445491808328545129726650086016, 424249846151861033445491808328545129727034304543),
    (402146758580412372140782177011155343378316599296, 402146758580412372140782177011155343378662924672),
    (439834117004087454422153341995004049403077514631, 439834117004087454422153341995004049403419998375),
    (510829302836749573942992546268601114525787704382, 510829302836749573942992546268601114526155205280),
    (585154058517202606304549234637512067202904510240, 585154058517202606304549234637512067203298126921),
    (693980072980386722630843613954360778808737523327, 693980072980386722630843613954360778809151755456),
    (664289838588713189072768878321440520201733378132, 664289838588713189072768878321440520202116394437),
    (726959878391083375478913295609211511115679161885, 726959878391083375478913295609211511116053848373),
    (734570578781234945576762909084855703905743500601, 734570578781234945576762909084855703906094830789),
    (805913544654639245993924464383901516759286758605, 805913544654639245993924464383901516759642746249),
    (933999278978409543069107604323506939210528037174, 933999278978409543069107604323506939210910978454),
    (1045184542823882592657761111186323879960829357618, 1045184542823882592657761111186323879961218365586),
    (1034516377997496320919372238535895835711371370792, 1034516377997496320919372238535895835711729538175),
    (1161254303751515875630708506844393089780299112832, 1161254303751515875630708506844393089780667374812),
    (1279991382539335837107727187065544010147928136181, 1279991382539335837107727187065544010148307993181),
    (1451689488381649290204664697458068541149143769332, 1451689488381649290204664697458068541149538787019),
    (1535638502657748947334600460196773486892016573665, 1535638502657748947334600460196773486892398410582),
    (1627629210613171125027368093091569772856387829656, 1627629210613171125027368093091569772856758083894),
    (1797585289220928446240283175042156435628667838684, 1797585289220928446240283175042156435629046031880),
    (1899557297967279510811112794073548584701216017096, 1899557297967279510811112794073548584701590257849),
    (2053218857411267881913638746571693906106092575472, 2053218857411267881913638746571693906106464873912)]

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_0 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 0
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 4) (last := 28) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_1 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 1
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 16) (last := 41) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_2 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 2
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 28) (last := 56) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_3 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 3
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 41) (last := 72) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_4 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 4
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 56) (last := 89) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_5 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 5
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 72) (last := 108) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_6 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 6
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 89) (last := 128) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_7 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 7
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 108) (last := 150) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_8 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 8
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 128) (last := 174) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_9 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 9
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 150) (last := 200) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_10 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 10
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 174) (last := 228) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_11 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 11
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 200) (last := 258) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_12 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 12
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 228) (last := 292) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_13 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 13
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 13 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 258) (last := 327) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_14 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 14
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 14 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 292) (last := 366) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_15 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 15
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 15 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 327) (last := 409) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_16 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 16
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 16 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 366) (last := 455) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_17 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 17
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 17 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 409) (last := 505) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_18 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 18
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 18 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 455) (last := 559) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_19 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 19
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 19 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 505) (last := 618) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_20 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 20
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 20 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 559) (last := 681) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_21 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 21
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 21 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 618) (last := 751) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_22 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 22
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 22 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 681) (last := 826) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_23 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 23
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 23 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 751) (last := 907) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_24 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 24
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 24 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 826) (last := 996) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_25 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 25
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 25 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 907) (last := 1092) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_26 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 26
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 26 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 996) (last := 1196) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_27 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 27
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 27 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1092) (last := 1309) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_28 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 28
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 28 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1196) (last := 1432) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_29 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 29
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 29 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1309) (last := 1565) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_30 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 30
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 30 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1432) (last := 1710) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_31 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 31
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 31 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1565) (last := 1867) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_32 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 32
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 32 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1710) (last := 2038) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_33 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 33
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 33 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1867) (last := 2223) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_34 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 34
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 34 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2038) (last := 2423) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_35 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 35
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 35 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2223) (last := 2641) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_36 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 36
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 36 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2423) (last := 2878) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_37 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 37
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 37 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2641) (last := 3135) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_38 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 38
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 38 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2878) (last := 3413) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_39 :
    Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 39
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 39 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 3135) (last := 3716) points_of_40_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed :
    ∀ n < 40, Fixed (melEnergy 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40 n
      (positive_4096_seed_3.map (↑) : List ℝ))
    (energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_0)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_1)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_2)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_3)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_4)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_5)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_6)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_7)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_8)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_9)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_10)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_11)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_12)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_13)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_14)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_15)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_16)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_17)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_18)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_19)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_20)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_21)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_22)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_23)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_24)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_25)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_26)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_27)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_28)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_29)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_30)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_31)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_32)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_33)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_34)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_35)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_36)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_37)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_38)
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_39

/-- The integers either side of each log energy of `positive_4096_seed_3` through the same filters. -/
def log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz : List FixedBounds :=
  [(6125929615396180011634394224581731626639558660, 6125929615396180011634394224581731626645615868),
    (5805392365165101605668912574884401343600989238, 5805392365165101605668912574884401343606604250),
    (6265467785012987726116783388125361811675868797, 6265467785012987726116783388125361811681039424),
    (6321528149569602736696569338613332692254635355, 6321528149569602736696569338613332692259714628),
    (6173627273640726224534269873462339029745910103, 6173627273640726224534269873462339029750259100),
    (6325232570841638707713762491207577966101775780, 6325232570841638707713762491207577966105845613),
    (6376026286765059976784590246484605917194911745, 6376026286765059976784590246484605917199001840),
    (6774513489195060064130584333292726100397136335, 6774513489195060064130584333292726100400628289),
    (6950087678162279615453305672516714029938852048, 6950087678162279615453305672516714029941999431),
    (6764677393285624663279724291002116403978919348, 6764677393285624663279724291002116403981964353),
    (7150636817481503513618365561652048437952854620, 7150636817481503513618365561652048437955556833),
    (7048848791108195124727800938561265205857322350, 7048848791108195124727800938561265205859927460),
    (7154068367685777019928815978284925533380169620, 7154068367685777019928815978284925533382468332),
    (7243956340480615415053215488638309795339140799, 7243956340480615415053215488638309795341350465),
    (7582793658267294629299180263759763888542499680, 7582793658267294629299180263759763888544429189),
    (7659472890868509823474670810195441344281100004, 7659472890868509823474670810195441344282933083),
    (7811047222111591760390016161846628256268094795, 7811047222111591760390016161846628256269754118),
    (7766250127706404082158659529643445407319482976, 7766250127706404082158659529643445407321077388),
    (7923880482382152605854717838600769211839483599, 7923880482382152605854717838600769211840900279),
    (8127568519048882077107838237817687444479363307, 8127568519048882077107838237817687444480655886),
    (8051202991292240763279365348773141997911570718, 8051202991292240763279365348773141997912799855),
    (8179056633049148313157427872939829853249610555, 8179056633049148313157427872939829853250721907),
    (8392626895002581397430586137839519106440160859, 8392626895002581397430586137839519106441187652),
    (8586503752565704398592201268435680541062161730, 8586503752565704398592201268435680541063121802),
    (8829946660265554329097942113914622973769140346, 8829946660265554329097942113914622973769992263),
    (8767540699240103576599098157445786105307156553, 8767540699240103576599098157445786105307979478),
    (8896210975077931394991160756278820518797365809, 8896210975077931394991160756278820518798101438),
    (8911075465520803871909479117878212227389050703, 8911075465520803871909479117878212227389733329),
    (9043367610982297107581982767822118667649901073, 9043367610982297107581982767822118667650531519),
    (9253885495580147542674722799262337612607028831, 9253885495580147542674722799262337612607614008),
    (9414412437438690414782925328427898429580656539, 9414412437438690414782925328427898429581187750),
    (9399769709694501930329937939890228870440946733, 9399769709694501930329937939890228870441440874),
    (9564711969091238740962734704521681190959089505, 9564711969091238740962734704521681190959542123),
    (9703658283128124178898106187111825091306186830, 9703658283128124178898106187111825091306610390),
    (9883312654046640339743815757115271585063720710, 9883312654046640339743815757115271585064109079),
    (9963549971176445618424017757283677112691837719, 9963549971176445618424017757283677112692192607),
    (10046584711195078580779077207865349088017330559, 10046584711195078580779077207865349088017655234),
    (10188338629844895573757229759404242303553082899, 10188338629844895573757229759404242303553383180),
    (10267089304407471116473909060719625041323012864, 10267089304407471116473909060719625041323294055),
    (10378111873958802433488144549427335322065171474, 10378111873958802433488144549427335322065430272)]

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_0 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_1 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_2 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_3 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_4 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_5 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_6 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_7 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_8 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_9 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_10 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_11 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_12 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_13 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 13 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 13 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_14 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 14 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 14 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_15 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 15 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 15 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_16 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 16 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 16 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_17 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 17 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 17 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_18 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 18 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 18 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_19 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 19 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 19 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_20 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 20 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 20 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_21 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 21 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 21 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_22 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 22 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 22 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_23 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 23 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 23 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_24 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 24 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 24 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_25 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 25 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 25 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_26 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 26 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 26 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_27 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 27 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 27 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_28 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 28 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 28 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_29 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 29 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 29 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_30 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 30 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 30 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_31 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 31 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 31 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_32 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 32 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 32 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_33 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 33 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 33 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_34 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 34 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 34 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_35 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 35 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 35 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_36 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 36 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 36 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_37 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 37 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 37 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_38 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 38 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 38 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_39 :
    Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD 39 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD 39 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed :
    ∀ n < 40, Fixed ((logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_0)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_1)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_2)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_3)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_4)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_5)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_6)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_7)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_8)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_9)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_10)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_11)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_12)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_13)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_14)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_15)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_16)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_17)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_18)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_19)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_20)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_21)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_22)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_23)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_24)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_25)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_26)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_27)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_28)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_29)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_30)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_31)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_32)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_33)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_34)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_35)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_36)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_37)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_38)
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_39

set_option maxRecDepth 32768 in
theorem log_filterbank_energies_of_mel_filters_positive_4096_seed_3_through_40_filters :
    EachWithin (logEnergies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ))
    [((4832506381721635 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4579647076347293 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4942582588518433 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4986806418449585 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2435066599790675 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4989728691567563 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1257449467072613 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2672074421759185 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((342665778572531 / 70368744177664 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1334097382998853 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2820428916372577 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2780280619059823 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((705445606068201 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2857236978066513 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((2990884734682443 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6042258718206333 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1540457445589755 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((765811388239409 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6250839530195093 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6411521059182699 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6351279279828915 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((403258626212567 / 70368744177664 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3310307624786973 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1693389280733149 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6965599715470335 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6916370092564611 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7017873042837077 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7029599058223491 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3566979579922937 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7300028488854947 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7426661917521837 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1853777710514663 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7545227342115561 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7654836657183821 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7796558966853513 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7859855049477037 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((7925357909652927 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((8037182034237647 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4049652681329923 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((1023360840922009 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  melLogEnergies_within (ls := log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem filterbank_energies_of_mel_filters_positive_4096_seed_3_through_40_filters :
    EachWithin (energies (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ))
    [((1286374029894915 / 17592186044416 : ℚ), (1 / 140737488355328 : ℚ)),
    ((4110470972948407 / 70368744177664 : ℚ), (1 / 281474976710656 : ℚ)),
    ((5673970308987757 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((46103679848663 / 549755813888 : ℚ), (1 / 140737488355328 : ℚ)),
    ((2660180397811453 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((5916607663608019 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((1532740748556639 / 17592186044416 : ℚ), (1 / 140737488355328 : ℚ)),
    ((4052785428183707 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((4583304870959297 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((4024951059711957 / 35184372088832 : ℚ), (1 / 140737488355328 : ℚ)),
    ((2637384602840739 / 17592186044416 : ℚ), (1 / 70368744177664 : ℚ)),
    ((613960725248553 / 4398046511104 : ℚ), (1 / 70368744177664 : ℚ)),
    ((5287466660148599 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((1407795234254275 / 8796093022208 : ℚ), (1 / 70368744177664 : ℚ)),
    ((7140089309437287 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((7534183988348905 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((8378349757959505 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((507466386785723 / 2199023255552 : ℚ), (1 / 70368744177664 : ℚ)),
    ((4533799480890679 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((5229283088675501 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((4956841500084997 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((5421374057608263 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((3148228642572005 / 8796093022208 : ℚ), (1 / 35184372088832 : ℚ)),
    ((7212580629619209 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((8553964821510183 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((1023500553512133 / 2199023255552 : ℚ), (1 / 35184372088832 : ℚ)),
    ((4480236154116771 / 8796093022208 : ℚ), (1 / 35184372088832 : ℚ)),
    ((4527140716610059 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((2483412845180207 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((5756214974145941 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((1610361766748159 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((6375699425102089 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((7156782197259505 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((7888555943008397 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((8946727218004495 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((4732051481636059 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((626939967015853 / 549755813888 : ℚ), (1 / 8796093022208 : ℚ)),
    ((2769618668880461 / 2199023255552 : ℚ), (1 / 8796093022208 : ℚ)),
    ((5853462849975185 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((6326969087790251 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ))] :=
  melEnergies_within (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem filterbank_cepstrum_of_mel_filters_positive_4096_seed_3_through_40_filters :
    EachWithin (cepstrum (melFilterbank 8192 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 40)
      (positive_4096_seed_3.map (↑) : List ℝ))
    [((8013642582393347 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((-929349533485003 / 35184372088832 : ℚ), (1 / 562949953421312 : ℚ)),
    ((939826223518145 / 4503599627370496 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-6218354421830787 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6716684131656273 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-7607571315917991 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((5119636037388121 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-8132115491208767 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-1758613638103677 / 18014398509481984 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((8077976580676401 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((6088179729013329 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-3783857365327195 / 18014398509481984 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-8462405513933627 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-1040568736514507 / 4503599627370496 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-1494711213226541 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-2473214995283921 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((1486909610609653 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-1316481081064225 / 18014398509481984 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-8865254107679299 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((4573863354026715 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((3440881559894579 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6432215214655885 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((3062936983914787 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((202167873458599 / 1125899906842624 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((5018307743313689 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((3974353429109351 / 144115188075855872 : ℚ), (1 / 576460752303423488 : ℚ)),
    ((3338766790418547 / 36028797018963968 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((1331646275032611 / 9007199254740992 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((3033996604705091 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6349465329733075 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((2864483890327395 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((5106196332676513 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((3015790087837469 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((441008658196209 / 2251799813685248 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-7254347626794543 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-3374799062956489 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-6844075881543661 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((4587564183827325 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((5311286412910649 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((6947869978011797 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ))] :=
  melCepstrum_within (bounds := energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) (ls := log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz) rfl
    energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed rfl
    log_energies_of_positive_4096_seed_3_through_40_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_8192_points_and_44100_hz_fixed
    (fixedCosines_of_eq mel_fixed_cosines_of_160_hold)
    (by decide +kernel)

end XtractSpec.Records
