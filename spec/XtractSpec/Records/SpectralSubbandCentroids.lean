/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Filterbank
import XtractSpec.Records.Series.spectrum_512_bins_seed_4
import XtractSpec.Records.Series.spectrum_2048_bins_seed_5
import XtractSpec.Records.Series.flat_spectrum_512_bins
import XtractSpec.Records.Series.spectrum_of_one_bin
import XtractSpec.Records.Series.spectrum_512_bins_seed_4_times_65536
import XtractSpec.Records.Series.spectrum_512_bins_seed_4_over_65536

/-!
# Certified values of the subband centroids of the mel filterbank at each count of bins and at each level

Written by `tests/reference/generate/lean_filterbank.py` with the records of
`tests/reference/values/lean_spectral_subband_centroids.json`. A series that
other modules take too is in a module of its name in `Series`. Each theorem is
about the expected value of one record.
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

/-- The integers either side of the centroid, at the scale of `Fixed.lean`, of what each of 13
mel filters of style 0 from 20 Hz to 20000 Hz passes of `spectrum_512_bins_seed_4`, for a
transform of 1024 points at 44100 Hz. -/
def centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz : List FixedBounds :=
  [(344540893890313536377542286435490622218833807877, 344540893890313536377542286435490622219638746741),
    (688649678419142481873498463646648052371292855377, 688649678419142481873498463646648052372724885833),
    (1172332456274491841553625663379459003066155253504, 1172332456274491841553625663379459003068052249426),
    (1690897161938134579305975890594735834542462662568, 1690897161938134579305975890594735834544521041029),
    (2503104606928095957751161872829669079008540666073, 2503104606928095957751161872829669079010904012762),
    (3454525496238073347435693182043549970855019512943, 3454525496238073347435693182043549970857752567769),
    (4614515661275768866278668095744324279375135704655, 4614515661275768866278668095744324279377857422381),
    (6104613882070724165817132185634329019183817112174, 6104613882070724165817132185634329019186680942919),
    (8132402399137556095027790736906861426069781808274, 8132402399137556095027790736906861426072776847322),
    (10411630115863601220072904569994514320691554261181, 10411630115863601220072904569994514320694639101664),
    (13605311856639719940303219205717799917572816570683, 13605311856639719940303219205717799917576039720247),
    (17807348410933158060540772517718766592547312310705, 17807348410933158060540772517718766592550557758256),
    (22665457794315308960603568773268864361196081268693, 22665457794315308960603568773268864361199384303933)]

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 0 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 11) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 1 (0, 0)) :=
  melCentroid_fixed (first := 5) (last := 19) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 2 (0, 0)) :=
  melCentroid_fixed (first := 11) (last := 28) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 3 (0, 0)) :=
  melCentroid_fixed (first := 19) (last := 40) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 4 (0, 0)) :=
  melCentroid_fixed (first := 28) (last := 55) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 5 (0, 0)) :=
  melCentroid_fixed (first := 40) (last := 74) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 6 (0, 0)) :=
  melCentroid_fixed (first := 55) (last := 98) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 7 (0, 0)) :=
  melCentroid_fixed (first := 74) (last := 129) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 8 (0, 0)) :=
  melCentroid_fixed (first := 98) (last := 168) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 9 (0, 0)) :=
  melCentroid_fixed (first := 129) (last := 218) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 10 (0, 0)) :=
  melCentroid_fixed (first := 168) (last := 282) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 11 (0, 0)) :=
  melCentroid_fixed (first := 218) (last := 362) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 12 (0, 0)) :=
  melCentroid_fixed (first := 282) (last := 465) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    (centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11)
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12

theorem spectral_subband_centroids_spectrum_512_bins_seed_4 :
    EachWithin (spectralSubbandCentroids 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (spectrum_512_bins_seed_4.map (↑) : List ℝ))
    [((8493588794999041 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((2122065658976107 / 4398046511104 : ℚ), (1 / 35184372088832 : ℚ)),
    ((1806264145852867 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((2605239581644837 / 2199023255552 : ℚ), (1 / 8796093022208 : ℚ)),
    ((7713286586266339 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((5322539277483265 / 2199023255552 : ℚ), (1 / 4398046511104 : ℚ)),
    ((888723389089487 / 274877906944 : ℚ), (1 / 4398046511104 : ℚ)),
    ((4702823469760807 / 1099511627776 : ℚ), (1 / 2199023255552 : ℚ)),
    ((6264974920122247 / 1099511627776 : ℚ), (1 / 2199023255552 : ℚ)),
    ((4010414042005131 / 549755813888 : ℚ), (1 / 2199023255552 : ℚ)),
    ((5240575501485827 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ)),
    ((3429570553475263 / 274877906944 : ℚ), (1 / 1099511627776 : ℚ)),
    ((8730416773863385 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ))] :=
  spectralSubbandCentroids_within (cs := centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed
    (by decide +kernel)

/-- The integers either side of the centroid, at the scale of `Fixed.lean`, of what each of 13
mel filters of style 0 from 20 Hz to 20000 Hz passes of `spectrum_2048_bins_seed_5`, for a
transform of 4096 points at 44100 Hz. -/
def centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz : List FixedBounds :=
  [(324096813301129285129627277189144578358084106980, 324096813301129285129627277189144578358855866101),
    (702388901882081163857146294939559765871472334480, 702388901882081163857146294939559765872877435895),
    (1165504180106401911885479403262894301908055406542, 1165504180106401911885479403262894301909889133793),
    (1718089284040111670129412615016850632495593887957, 1718089284040111670129412615016850632497738143530),
    (2495513363152795723489499654669177462945049585413, 2495513363152795723489499654669177462947387203637),
    (3417781450710156302017965530203691447236563825268, 3417781450710156302017965530203691447239117072210),
    (4615772355450525581677944939153908869045750971540, 4615772355450525581677944939153908869048575938779),
    (6157018833828200892034008605751691658850943621928, 6157018833828200892034008605751691658853796890311),
    (8046682905297491648455409844584519957919939090280, 8046682905297491648455409844584519957922982468531),
    (10576099152801165408350135046996090998576887327328, 10576099152801165408350135046996090998579964683754),
    (13589520129324840110514056257892494498595961040714, 13589520129324840110514056257892494498599128031839),
    (17656962008309292187844736281104501626204563335677, 17656962008309292187844736281104501626207796810106),
    (22717144583957370033754001435755090866962771409563, 22717144583957370033754001435755090866966142077259)]

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_0 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 0 (0, 0)) :=
  melCentroid_fixed (first := 2) (last := 44) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_1 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 1 (0, 0)) :=
  melCentroid_fixed (first := 20) (last := 73) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_2 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 2 (0, 0)) :=
  melCentroid_fixed (first := 44) (last := 110) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_3 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 3 (0, 0)) :=
  melCentroid_fixed (first := 73) (last := 157) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_4 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 4 (0, 0)) :=
  melCentroid_fixed (first := 110) (last := 218) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_5 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 5 (0, 0)) :=
  melCentroid_fixed (first := 157) (last := 294) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_6 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 6 (0, 0)) :=
  melCentroid_fixed (first := 218) (last := 391) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_7 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 7 (0, 0)) :=
  melCentroid_fixed (first := 294) (last := 515) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_8 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 8 (0, 0)) :=
  melCentroid_fixed (first := 391) (last := 672) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_9 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 9 (0, 0)) :=
  melCentroid_fixed (first := 515) (last := 872) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_10 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 10 (0, 0)) :=
  melCentroid_fixed (first := 672) (last := 1125) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_11 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 11 (0, 0)) :=
  melCentroid_fixed (first := 872) (last := 1448) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

set_option maxRecDepth 32768 in
theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_12 :
    Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD 12 (0, 0)) :=
  melCentroid_fixed (first := 1125) (last := 1858) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melCentroid 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    (centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_0)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_1)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_2)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_3)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_4)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_5)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_6)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_7)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_8)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_9)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_10)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_11)
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_12

set_option maxRecDepth 32768 in
theorem spectral_subband_centroids_spectrum_2048_bins_seed_5 :
    EachWithin (spectralSubbandCentroids 4096 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (spectrum_2048_bins_seed_5.map (↑) : List ℝ))
    [((7989603297499191 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((8657611639935797 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((7182974082481323 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((5294271358821885 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((1922473565085787 / 1099511627776 : ℚ), (1 / 8796093022208 : ℚ)),
    ((2632963055717575 / 1099511627776 : ℚ), (1 / 4398046511104 : ℚ)),
    ((7111723356669577 / 2199023255552 : ℚ), (1 / 4398046511104 : ℚ)),
    ((1185798694022591 / 274877906944 : ℚ), (1 / 2199023255552 : ℚ)),
    ((387433689007533 / 68719476736 : ℚ), (1 / 2199023255552 : ℚ)),
    ((254610325664853 / 34359738368 : ℚ), (1 / 2199023255552 : ℚ)),
    ((2617246374691981 / 274877906944 : ℚ), (1 / 1099511627776 : ℚ)),
    ((3400607185871065 / 274877906944 : ℚ), (1 / 1099511627776 : ℚ)),
    ((8750325801043563 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ))] :=
  spectralSubbandCentroids_within (cs := centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz) rfl
    centroids_of_spectrum_2048_bins_seed_5_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_4096_points_and_44100_hz_fixed
    (by decide +kernel)

/-- The integers either side of the centroid, at the scale of `Fixed.lean`, of what each of 13
mel filters of style 0 from 20 Hz to 20000 Hz passes of `flat_spectrum_512_bins`, for a
transform of 1024 points at 44100 Hz. -/
def centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz : List FixedBounds :=
  [(331718753866914697825841105055160617121964371924, 331718753866914697825841105055160617122759159792),
    (693833984649891802905171660073334033713538053221, 693833984649891802905171660073334033714944806802),
    (1152266148896754326020482751917469326528305583655, 1152266148896754326020482751917469326530129165273),
    (1735773275750856078699380783281908683654500114651, 1735773275750856078699380783281908683656623993883),
    (2476700141229174626905871615459093682016304110895, 2476700141229174626905871615459093682018705168631),
    (3419328459013580698443695085728935823992680384697, 3419328459013580698443695085728935823995276126853),
    (4617159866364632810932689611218607393869205868383, 4617159866364632810932689611218607393871953582332),
    (6139829152643537824620708633881972485228682353758, 6139829152643537824620708633881972485231564178641),
    (8075293527084506989114689671561702744961462477102, 8075293527084506989114689671561702744964458577610),
    (10535617886750231348524307105088802076028631522037, 10535617886750231348524307105088802076031709949386),
    (13663068428217341801037368769084629202845614493936, 13663068428217341801037368769084629202848763347307),
    (17638281472818618267012019876502000127228307961281, 17638281472818618267012019876502000127231558329461),
    (22691395614789850917754093997874456493254073163630, 22691395614789850917754093997874456493257406565938)]

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 0 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 11) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 1 (0, 0)) :=
  melCentroid_fixed (first := 5) (last := 19) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 2 (0, 0)) :=
  melCentroid_fixed (first := 11) (last := 28) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 3 (0, 0)) :=
  melCentroid_fixed (first := 19) (last := 40) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 4 (0, 0)) :=
  melCentroid_fixed (first := 28) (last := 55) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 5 (0, 0)) :=
  melCentroid_fixed (first := 40) (last := 74) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 6 (0, 0)) :=
  melCentroid_fixed (first := 55) (last := 98) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 7 (0, 0)) :=
  melCentroid_fixed (first := 74) (last := 129) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 8 (0, 0)) :=
  melCentroid_fixed (first := 98) (last := 168) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 9 (0, 0)) :=
  melCentroid_fixed (first := 129) (last := 218) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 10 (0, 0)) :=
  melCentroid_fixed (first := 168) (last := 282) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 11 (0, 0)) :=
  melCentroid_fixed (first := 218) (last := 362) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12 :
    Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD 12 (0, 0)) :=
  melCentroid_fixed (first := 282) (last := 465) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melCentroid 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    (centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_0)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_1)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_2)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_3)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_4)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_5)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_6)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_7)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_8)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_9)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_10)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_11)
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_12

theorem spectral_subband_centroids_flat_spectrum_512_bins :
    EachWithin (spectralSubbandCentroids 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (flat_spectrum_512_bins.map (↑) : List ℝ))
    [((8177498639195011 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((4276082071906369 / 8796093022208 : ℚ), (1 / 35184372088832 : ℚ)),
    ((3550694208102433 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((2674382182748557 / 2199023255552 : ℚ), (1 / 8796093022208 : ℚ)),
    ((3815960772209091 / 2199023255552 : ℚ), (1 / 8796093022208 : ℚ)),
    ((5268309655127775 / 2199023255552 : ℚ), (1 / 4398046511104 : ℚ)),
    ((1778465288930923 / 549755813888 : ℚ), (1 / 4398046511104 : ℚ)),
    ((4729952327399159 / 1099511627776 : ℚ), (1 / 2199023255552 : ℚ)),
    ((1555244961352847 / 274877906944 : ℚ), (1 / 2199023255552 : ℚ)),
    ((507271549267851 / 68719476736 : ℚ), (1 / 2199023255552 : ℚ)),
    ((5262822523623125 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ)),
    ((6794018891206395 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ)),
    ((8740407658892197 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ))] :=
  spectralSubbandCentroids_within (cs := centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    centroids_of_flat_spectrum_512_bins_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed
    (by decide +kernel)

/-- The integers either side of the centroid, at the scale of `Fixed.lean`, of what each of 13
mel filters of style 0 from 20 Hz to 20000 Hz passes of `spectrum_of_one_bin`, for a
transform of 2 points at 44100 Hz. -/
def centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz : List FixedBounds :=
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

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_0 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 0 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_1 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 1 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_2 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 2 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_3 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 3 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_4 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 4 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_5 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 5 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_6 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 6 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_7 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 7 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_8 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 8 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_9 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 9 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_10 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 10 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_11 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 11 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_12 :
    Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD 12 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melCentroid 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (spectrum_of_one_bin.map (↑) : List ℝ))
    (centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_0)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_1)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_2)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_3)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_4)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_5)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_6)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_7)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_8)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_9)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_10)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_11)
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_12

theorem spectral_subband_centroids_spectrum_of_one_bin :
    EachWithin (spectralSubbandCentroids 2 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (spectrum_of_one_bin.map (↑) : List ℝ))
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
  spectralSubbandCentroids_within (cs := centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz) rfl
    centroids_of_spectrum_of_one_bin_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_2_points_and_44100_hz_fixed
    (by decide +kernel)

theorem spectral_subband_centroids_spectrum_512_bins_seed_4_times_65536 :
    EachWithin (spectralSubbandCentroids 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (spectrum_512_bins_seed_4_times_65536.map (↑) : List ℝ))
    [((8493588794999041 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((2122065658976107 / 4398046511104 : ℚ), (1 / 35184372088832 : ℚ)),
    ((1806264145852867 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((2605239581644837 / 2199023255552 : ℚ), (1 / 8796093022208 : ℚ)),
    ((7713286586266339 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((5322539277483265 / 2199023255552 : ℚ), (1 / 4398046511104 : ℚ)),
    ((888723389089487 / 274877906944 : ℚ), (1 / 4398046511104 : ℚ)),
    ((4702823469760807 / 1099511627776 : ℚ), (1 / 2199023255552 : ℚ)),
    ((6264974920122247 / 1099511627776 : ℚ), (1 / 2199023255552 : ℚ)),
    ((4010414042005131 / 549755813888 : ℚ), (1 / 2199023255552 : ℚ)),
    ((5240575501485827 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ)),
    ((3429570553475263 / 274877906944 : ℚ), (1 / 1099511627776 : ℚ)),
    ((8730416773863385 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ))] := by
  rw [spectrum_512_bins_seed_4_times_65536, amplitudes_times (xs := spectrum_512_bins_seed_4) (half := 512) (by decide +kernel)]
  exact spectralSubbandCentroids_within_at_level (cs := centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed
    (by decide +kernel)

theorem spectral_subband_centroids_spectrum_512_bins_seed_4_over_65536 :
    EachWithin (spectralSubbandCentroids 1024 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (spectrum_512_bins_seed_4_over_65536.map (↑) : List ℝ))
    [((8493588794999041 / 35184372088832 : ℚ), (1 / 70368744177664 : ℚ)),
    ((2122065658976107 / 4398046511104 : ℚ), (1 / 35184372088832 : ℚ)),
    ((1806264145852867 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((2605239581644837 / 2199023255552 : ℚ), (1 / 8796093022208 : ℚ)),
    ((7713286586266339 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((5322539277483265 / 2199023255552 : ℚ), (1 / 4398046511104 : ℚ)),
    ((888723389089487 / 274877906944 : ℚ), (1 / 4398046511104 : ℚ)),
    ((4702823469760807 / 1099511627776 : ℚ), (1 / 2199023255552 : ℚ)),
    ((6264974920122247 / 1099511627776 : ℚ), (1 / 2199023255552 : ℚ)),
    ((4010414042005131 / 549755813888 : ℚ), (1 / 2199023255552 : ℚ)),
    ((5240575501485827 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ)),
    ((3429570553475263 / 274877906944 : ℚ), (1 / 1099511627776 : ℚ)),
    ((8730416773863385 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ))] := by
  rw [spectrum_512_bins_seed_4_over_65536, amplitudes_over (xs := spectrum_512_bins_seed_4) (half := 512) (by decide +kernel)]
  exact spectralSubbandCentroids_within_at_level (cs := centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz) rfl
    centroids_of_spectrum_512_bins_seed_4_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_1024_points_and_44100_hz_fixed
    (by decide +kernel)

end XtractSpec.Records
