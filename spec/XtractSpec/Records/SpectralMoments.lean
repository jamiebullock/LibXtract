/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.SpectralMoments
import XtractSpec.Records.Series.spectrum_512_bins_seed_4
import XtractSpec.Records.Series.flat_spectrum_512_bins
import XtractSpec.Records.Series.spectrum_512_bins_seed_4_times_65536
import XtractSpec.Records.Series.spectrum_512_bins_seed_4_over_65536
import XtractSpec.Records.Series.spectrum_2048_bins_seed_5
import XtractSpec.Records.Series.spectrum_of_one_bin
import XtractSpec.Records.Series.spectrum_with_the_least_amplitude_sum
import XtractSpec.Records.Series.spectrum_with_a_small_standard_deviation
import XtractSpec.Records.Series.spectrum_with_small_third_and_fourth_moments

/-!
# Certified values of the spectral moments

Written by `tests/reference/generate/lean_spectral_moments.py` with the
records of `tests/reference/values/lean_spectral_moments.json`. Each list is
the series of that name in `tests/reference/series`, in the form it has there:
its prefix, then its cycle taken a number of times. Every value is the double
nearest the stored decimal. A series that other modules take too is in a
module of its name in `Series`. Each theorem is about the expected value of
one record.
-/

namespace XtractSpec.Records

def uneven_spectrum_with_a_zero : List ℚ :=
  [(4 : ℚ), (2 : ℚ),
    (0 : ℚ), (1 : ℚ),
    (1 / 2 : ℚ), (1 / 4 : ℚ),
    (1 / 4 : ℚ), (100 : ℚ),
    (250 : ℚ), (300 : ℚ),
    (450 : ℚ), (800 : ℚ),
    (1600 : ℚ), (3200 : ℚ)]

theorem spectral_centroid_uneven_spectrum_with_a_zero :
    spectralCentroid (uneven_spectrum_with_a_zero.map (↑) : List ℝ) = ((1475 / 4 : ℚ) : ℝ) :=
  eq_of_rat (spectralCentroid_cast _) (by decide +kernel)

theorem spectral_variance_uneven_spectrum_with_a_zero :
    spectralVariance (uneven_spectrum_with_a_zero.map (↑) : List ℝ) ((1475 / 4 : ℚ) : ℝ) = ((5599375 / 16 : ℚ) : ℝ) :=
  eq_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_standard_deviation_uneven_spectrum_with_a_zero :
    |spectralStandardDeviation ((5599375 / 16 : ℚ) : ℝ) - ((5203548409001175 / 8796093022208 : ℚ) : ℝ)| ≤ ((1 / 17592186044416 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem spectral_skewness_uneven_spectrum_with_a_zero :
    |spectralSkewness (uneven_spectrum_with_a_zero.map (↑) : List ℝ) ((1475 / 4 : ℚ) : ℝ) ((5203548409001175 / 8796093022208 : ℚ) : ℝ) - ((8293668383497409 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  within_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_uneven_spectrum_with_a_zero :
    |spectralKurtosis (uneven_spectrum_with_a_zero.map (↑) : List ℝ) ((1475 / 4 : ℚ) : ℝ) ((5203548409001175 / 8796093022208 : ℚ) : ℝ) - ((7893271298029755 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) :=
  within_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

def decaying_spectrum_128_bins : List ℚ :=
  [(1 : ℚ), (1 / 2 : ℚ),
    (6004199023210345 / 18014398509481984 : ℚ), (1 / 4 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (6002397583359397 / 36028797018963968 : ℚ),
    (5144912214308055 / 36028797018963968 : ℚ), (1 / 8 : ℚ),
    (4002799348806897 / 36028797018963968 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (6550035298047649 / 72057594037927936 : ℚ), (6002397583359397 / 72057594037927936 : ℚ),
    (2770614490758329 / 36028797018963968 : ℚ), (5144912214308055 / 72057594037927936 : ℚ),
    (4799035762926001 / 72057594037927936 : ℚ), (1 / 16 : ℚ),
    (8473973058860325 / 144115188075855872 : ℚ), (7998392938210001 / 144115188075855872 : ℚ),
    (7580458892790019 / 144115188075855872 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (1714970738102685 / 36028797018963968 : ℚ), (6542829538643857 / 144115188075855872 : ℚ),
    (6254599162492145 / 144115188075855872 : ℚ), (1498797955988901 / 36028797018963968 : ℚ),
    (5764607523034235 / 144115188075855872 : ℚ), (5534023222112865 / 144115188075855872 : ℚ),
    (5332261958806667 / 144115188075855872 : ℚ), (5144912214308055 / 144115188075855872 : ℚ),
    (2478781234904721 / 72057594037927936 : ℚ), (4799035762926001 / 144115188075855872 : ℚ),
    (4640509056042559 / 144115188075855872 : ℚ), (4496393867966703 / 144115188075855872 : ℚ),
    (4366690198698433 / 144115188075855872 : ℚ), (8473973058860325 / 288230376151711744 : ℚ),
    (8214565720323785 / 288230376151711744 : ℚ), (7983981419402415 / 288230376151711744 : ℚ),
    (7782220156096217 / 288230376151711744 : ℚ), (7580458892790019 / 288230376151711744 : ℚ),
    (7378697629483821 / 288230376151711744 : ℚ), (3602879701896397 / 144115188075855872 : ℚ),
    (7003998140486595 / 288230376151711744 : ℚ), (1714970738102685 / 72057594037927936 : ℚ),
    (208967022709991 / 9007199254740992 : ℚ), (6542829538643857 / 288230376151711744 : ℚ),
    (6398714350568001 / 288230376151711744 : ℚ), (6254599162492145 / 288230376151711744 : ℚ),
    (6110483974416289 / 288230376151711744 : ℚ), (1498797955988901 / 72057594037927936 : ℚ),
    (734987459186865 / 36028797018963968 : ℚ), (5764607523034235 / 288230376151711744 : ℚ),
    (2824657686286775 / 144115188075855872 : ℚ), (5534023222112865 / 288230376151711744 : ℚ),
    (5418731071652181 / 288230376151711744 : ℚ), (5332261958806667 / 288230376151711744 : ℚ),
    (5216969808345983 / 288230376151711744 : ℚ), (5130500695500469 / 288230376151711744 : ℚ),
    (1261007895663739 / 72057594037927936 : ℚ), (2478781234904721 / 144115188075855872 : ℚ),
    (608886669620491 / 36028797018963968 : ℚ), (4784624244118415 / 288230376151711744 : ℚ),
    (4698155131272901 / 288230376151711744 : ℚ), (4640509056042559 / 288230376151711744 : ℚ),
    (2277019971598523 / 144115188075855872 : ℚ), (4496393867966703 / 288230376151711744 : ℚ),
    (8819849510242379 / 576460752303423488 : ℚ), (8704557359781695 / 576460752303423488 : ℚ),
    (4294632604660505 / 288230376151711744 : ℚ), (8473973058860325 / 576460752303423488 : ℚ),
    (4150517416584649 / 288230376151711744 : ℚ), (4092871341354307 / 288230376151711744 : ℚ),
    (8070450532247929 / 576460752303423488 : ℚ), (1988789595446811 / 144115188075855872 : ℚ),
    (7839866231326559 / 576460752303423488 : ℚ), (7782220156096217 / 576460752303423488 : ℚ),
    (1916732001408883 / 144115188075855872 : ℚ), (117994310237107 / 9007199254740992 : ℚ),
    (7436343704714163 / 576460752303423488 : ℚ), (7378697629483821 / 576460752303423488 : ℚ),
    (226981421219473 / 18014398509481984 : ℚ), (3602879701896397 / 288230376151711744 : ℚ),
    (7090467253332109 / 576460752303423488 : ℚ), (54493555491183 / 4503599627370496 : ℚ),
    (3458764513820541 / 288230376151711744 : ℚ), (1714970738102685 / 144115188075855872 : ℚ),
    (6744590801950055 / 576460752303423488 : ℚ), (208967022709991 / 18014398509481984 : ℚ),
    (1642913144064757 / 144115188075855872 : ℚ), (6514006501028685 / 576460752303423488 : ℚ),
    (6456360425798343 / 576460752303423488 : ℚ), (6398714350568001 / 576460752303423488 : ℚ),
    (1570855550026829 / 144115188075855872 : ℚ), (3112888062438487 / 288230376151711744 : ℚ),
    (6168130049646631 / 576460752303423488 : ℚ), (6110483974416289 / 576460752303423488 : ℚ),
    (6052837899185947 / 576460752303423488 : ℚ), (1498797955988901 / 144115188075855872 : ℚ),
    (2968772874362631 / 288230376151711744 : ℚ), (734987459186865 / 72057594037927936 : ℚ),
    (5822253598264577 / 576460752303423488 : ℚ), (5764607523034235 / 576460752303423488 : ℚ),
    (5706961447803893 / 576460752303423488 : ℚ), (2824657686286775 / 288230376151711744 : ℚ),
    (698958662167901 / 72057594037927936 : ℚ), (5534023222112865 / 576460752303423488 : ℚ),
    (5476377146882523 / 576460752303423488 : ℚ), (5418731071652181 / 576460752303423488 : ℚ),
    (2680542498210919 / 288230376151711744 : ℚ), (662929865148937 / 72057594037927936 : ℚ),
    (2622896422980577 / 288230376151711744 : ℚ), (5188146770730811 / 576460752303423488 : ℚ),
    (5188146770730811 / 576460752303423488 : ℚ), (5130500695500469 / 576460752303423488 : ℚ),
    (5072854620270127 / 576460752303423488 : ℚ), (626901068129973 / 72057594037927936 : ℚ),
    (2478781234904721 / 288230376151711744 : ℚ), (2478781234904721 / 288230376151711744 : ℚ),
    (1224979098644775 / 144115188075855872 : ℚ), (4842270319348757 / 576460752303423488 : ℚ),
    (4842270319348757 / 576460752303423488 : ℚ), (4784624244118415 / 576460752303423488 : ℚ),
    (4726978168888073 / 576460752303423488 : ℚ), (2334666046828865 / 288230376151711744 : ℚ),
    (2334666046828865 / 288230376151711744 : ℚ), (1152921504606847 / 144115188075855872 : ℚ),
    (1152921504606847 / 144115188075855872 : ℚ), (2277019971598523 / 288230376151711744 : ℚ),
    (4496393867966703 / 576460752303423488 : ℚ), (4496393867966703 / 576460752303423488 : ℚ),
    (0 : ℚ), (11025 / 64 : ℚ),
    (11025 / 32 : ℚ), (33075 / 64 : ℚ),
    (11025 / 16 : ℚ), (55125 / 64 : ℚ),
    (33075 / 32 : ℚ), (77175 / 64 : ℚ),
    (11025 / 8 : ℚ), (99225 / 64 : ℚ),
    (55125 / 32 : ℚ), (121275 / 64 : ℚ),
    (33075 / 16 : ℚ), (143325 / 64 : ℚ),
    (77175 / 32 : ℚ), (165375 / 64 : ℚ),
    (11025 / 4 : ℚ), (187425 / 64 : ℚ),
    (99225 / 32 : ℚ), (209475 / 64 : ℚ),
    (55125 / 16 : ℚ), (231525 / 64 : ℚ),
    (121275 / 32 : ℚ), (253575 / 64 : ℚ),
    (33075 / 8 : ℚ), (275625 / 64 : ℚ),
    (143325 / 32 : ℚ), (297675 / 64 : ℚ),
    (77175 / 16 : ℚ), (319725 / 64 : ℚ),
    (165375 / 32 : ℚ), (341775 / 64 : ℚ),
    (11025 / 2 : ℚ), (363825 / 64 : ℚ),
    (187425 / 32 : ℚ), (385875 / 64 : ℚ),
    (99225 / 16 : ℚ), (407925 / 64 : ℚ),
    (209475 / 32 : ℚ), (429975 / 64 : ℚ),
    (55125 / 8 : ℚ), (452025 / 64 : ℚ),
    (231525 / 32 : ℚ), (474075 / 64 : ℚ),
    (121275 / 16 : ℚ), (496125 / 64 : ℚ),
    (253575 / 32 : ℚ), (518175 / 64 : ℚ),
    (33075 / 4 : ℚ), (540225 / 64 : ℚ),
    (275625 / 32 : ℚ), (562275 / 64 : ℚ),
    (143325 / 16 : ℚ), (584325 / 64 : ℚ),
    (297675 / 32 : ℚ), (606375 / 64 : ℚ),
    (77175 / 8 : ℚ), (628425 / 64 : ℚ),
    (319725 / 32 : ℚ), (650475 / 64 : ℚ),
    (165375 / 16 : ℚ), (672525 / 64 : ℚ),
    (341775 / 32 : ℚ), (694575 / 64 : ℚ),
    (11025 : ℚ), (716625 / 64 : ℚ),
    (363825 / 32 : ℚ), (738675 / 64 : ℚ),
    (187425 / 16 : ℚ), (760725 / 64 : ℚ),
    (385875 / 32 : ℚ), (782775 / 64 : ℚ),
    (99225 / 8 : ℚ), (804825 / 64 : ℚ),
    (407925 / 32 : ℚ), (826875 / 64 : ℚ),
    (209475 / 16 : ℚ), (848925 / 64 : ℚ),
    (429975 / 32 : ℚ), (870975 / 64 : ℚ),
    (55125 / 4 : ℚ), (893025 / 64 : ℚ),
    (452025 / 32 : ℚ), (915075 / 64 : ℚ),
    (231525 / 16 : ℚ), (937125 / 64 : ℚ),
    (474075 / 32 : ℚ), (959175 / 64 : ℚ),
    (121275 / 8 : ℚ), (981225 / 64 : ℚ),
    (496125 / 32 : ℚ), (1003275 / 64 : ℚ),
    (253575 / 16 : ℚ), (1025325 / 64 : ℚ),
    (518175 / 32 : ℚ), (1047375 / 64 : ℚ),
    (33075 / 2 : ℚ), (1069425 / 64 : ℚ),
    (540225 / 32 : ℚ), (1091475 / 64 : ℚ),
    (275625 / 16 : ℚ), (1113525 / 64 : ℚ),
    (562275 / 32 : ℚ), (1135575 / 64 : ℚ),
    (143325 / 8 : ℚ), (1157625 / 64 : ℚ),
    (584325 / 32 : ℚ), (1179675 / 64 : ℚ),
    (297675 / 16 : ℚ), (1201725 / 64 : ℚ),
    (606375 / 32 : ℚ), (1223775 / 64 : ℚ),
    (77175 / 4 : ℚ), (1245825 / 64 : ℚ),
    (628425 / 32 : ℚ), (1267875 / 64 : ℚ),
    (319725 / 16 : ℚ), (1289925 / 64 : ℚ),
    (650475 / 32 : ℚ), (1311975 / 64 : ℚ),
    (165375 / 8 : ℚ), (1334025 / 64 : ℚ),
    (672525 / 32 : ℚ), (1356075 / 64 : ℚ),
    (341775 / 16 : ℚ), (1378125 / 64 : ℚ),
    (694575 / 32 : ℚ), (1400175 / 64 : ℚ)]

theorem spectral_centroid_decaying_spectrum_128_bins :
    |spectralCentroid (decaying_spectrum_128_bins.map (↑) : List ℝ) - ((66636477807493 / 17179869184 : ℚ) : ℝ)| ≤ ((1 / 4398046511104 : ℚ) : ℝ) :=
  within_of_rat (spectralCentroid_cast _) (by decide +kernel)

theorem spectral_variance_decaying_spectrum_128_bins :
    |spectralVariance (decaying_spectrum_128_bins.map (↑) : List ℝ) ((66636477807493 / 17179869184 : ℚ) : ℝ) - ((119787202329249 / 4194304 : ℚ) : ℝ)| ≤ ((1 / 536870912 : ℚ) : ℝ) :=
  within_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_standard_deviation_decaying_spectrum_128_bins :
    |spectralStandardDeviation ((119787202329249 / 4194304 : ℚ) : ℝ) - ((5875909324140447 / 1099511627776 : ℚ) : ℝ)| ≤ ((1 / 2199023255552 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem spectral_skewness_decaying_spectrum_128_bins :
    |spectralSkewness (decaying_spectrum_128_bins.map (↑) : List ℝ) ((66636477807493 / 17179869184 : ℚ) : ℝ) ((5875909324140447 / 1099511627776 : ℚ) : ℝ) - ((3685357510334703 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_decaying_spectrum_128_bins :
    |spectralKurtosis (decaying_spectrum_128_bins.map (↑) : List ℝ) ((66636477807493 / 17179869184 : ℚ) : ℝ) ((5875909324140447 / 1099511627776 : ℚ) : ℝ) - ((7918571995180693 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

def uneven_spectrum_with_a_zero_times_2_1021 : List ℚ :=
  [(89884656743115795386465259539451236680898848947115328636715040578866337902750481566354238661203768010560056939935696678829394884407208311246423715319737062188883946712432742638151109800623047059726541476042502884419075341171231440736956555270413618581675255342293149119973622969239858152417678164812112068608 : ℚ), (44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ),
    (0 : ℚ), (22471164185778948846616314884862809170224712236778832159178760144716584475687620391588559665300942002640014234983924169707348721101802077811605928829934265547220986678108185659537777450155761764931635369010625721104768835292807860184239138817603404645418813835573287279993405742309964538104419541203028017152 : ℚ),
    (11235582092889474423308157442431404585112356118389416079589380072358292237843810195794279832650471001320007117491962084853674360550901038905802964414967132773610493339054092829768888725077880882465817684505312860552384417646403930092119569408801702322709406917786643639996702871154982269052209770601514008576 : ℚ), (5617791046444737211654078721215702292556178059194708039794690036179146118921905097897139916325235500660003558745981042426837180275450519452901482207483566386805246669527046414884444362538940441232908842252656430276192208823201965046059784704400851161354703458893321819998351435577491134526104885300757004288 : ℚ),
    (5617791046444737211654078721215702292556178059194708039794690036179146118921905097897139916325235500660003558745981042426837180275450519452901482207483566386805246669527046414884444362538940441232908842252656430276192208823201965046059784704400851161354703458893321819998351435577491134526104885300757004288 : ℚ), (100 : ℚ),
    (250 : ℚ), (300 : ℚ),
    (450 : ℚ), (800 : ℚ),
    (1600 : ℚ), (3200 : ℚ)]

theorem spectral_centroid_uneven_spectrum_with_a_zero_times_2_1021 :
    spectralCentroid (uneven_spectrum_with_a_zero_times_2_1021.map (↑) : List ℝ) = ((1475 / 4 : ℚ) : ℝ) :=
  eq_of_rat (spectralCentroid_cast _) (by decide +kernel)

theorem spectral_variance_uneven_spectrum_with_a_zero_times_2_1021 :
    spectralVariance (uneven_spectrum_with_a_zero_times_2_1021.map (↑) : List ℝ) ((1475 / 4 : ℚ) : ℝ) = ((5599375 / 16 : ℚ) : ℝ) :=
  eq_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_skewness_uneven_spectrum_with_a_zero_times_2_1021 :
    |spectralSkewness (uneven_spectrum_with_a_zero_times_2_1021.map (↑) : List ℝ) ((1475 / 4 : ℚ) : ℝ) ((5203548409001175 / 8796093022208 : ℚ) : ℝ) - ((8293668383497409 / 2251799813685248 : ℚ) : ℝ)| ≤ ((1 / 4503599627370496 : ℚ) : ℝ) :=
  within_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_uneven_spectrum_with_a_zero_times_2_1021 :
    |spectralKurtosis (uneven_spectrum_with_a_zero_times_2_1021.map (↑) : List ℝ) ((1475 / 4 : ℚ) : ℝ) ((5203548409001175 / 8796093022208 : ℚ) : ℝ) - ((7893271298029755 / 562949953421312 : ℚ) : ℝ)| ≤ ((1 / 1125899906842624 : ℚ) : ℝ) :=
  within_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

def spectrum_whose_amplitudes_sum_past_the_range : List ℚ :=
  [(89884656743115795386465259539451236680898848947115328636715040578866337902750481566354238661203768010560056939935696678829394884407208311246423715319737062188883946712432742638151109800623047059726541476042502884419075341171231440736956555270413618581675255342293149119973622969239858152417678164812112068608 : ℚ), (44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ),
    (44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ), (0 : ℚ),
    (1 / 2 : ℚ), (3 / 4 : ℚ)]

theorem spectral_centroid_spectrum_whose_amplitudes_sum_past_the_range :
    spectralCentroid (spectrum_whose_amplitudes_sum_past_the_range.map (↑) : List ℝ) = ((5 / 16 : ℚ) : ℝ) :=
  eq_of_rat (spectralCentroid_cast _) (by decide +kernel)

theorem spectral_variance_spectrum_whose_amplitudes_sum_past_the_range :
    spectralVariance (spectrum_whose_amplitudes_sum_past_the_range.map (↑) : List ℝ) ((5 / 16 : ℚ) : ℝ) = ((27 / 256 : ℚ) : ℝ) :=
  eq_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_standard_deviation_spectrum_whose_amplitudes_sum_past_the_range :
    |spectralStandardDeviation ((27 / 256 : ℚ) : ℝ) - ((45705840067699 / 140737488355328 : ℚ) : ℝ)| ≤ ((1 / 36028797018963968 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem spectral_skewness_spectrum_whose_amplitudes_sum_past_the_range :
    |spectralSkewness (spectrum_whose_amplitudes_sum_past_the_range.map (↑) : List ℝ) ((5 / 16 : ℚ) : ℝ) ((45705840067699 / 140737488355328 : ℚ) : ℝ) - ((7704161354621197 / 36028797018963968 : ℚ) : ℝ)| ≤ ((1 / 72057594037927936 : ℚ) : ℝ) :=
  within_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_spectrum_whose_amplitudes_sum_past_the_range :
    |spectralKurtosis (spectrum_whose_amplitudes_sum_past_the_range.map (↑) : List ℝ) ((5 / 16 : ℚ) : ℝ) ((45705840067699 / 140737488355328 : ℚ) : ℝ) - ((-7746932692349249 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

theorem spectral_centroid_spectrum_512_bins_seed_4 :
    |spectralCentroid (spectrum_512_bins_seed_4.map (↑) : List ℝ) - ((6041191212864357 / 549755813888 : ℚ) : ℝ)| ≤ ((1 / 1099511627776 : ℚ) : ℝ) :=
  within_of_rat (spectralCentroid_cast _) (by decide +kernel)

theorem spectral_variance_spectrum_512_bins_seed_4 :
    |spectralVariance (spectrum_512_bins_seed_4.map (↑) : List ℝ) ((6041191212864357 / 549755813888 : ℚ) : ℝ) - ((5697111374729743 / 134217728 : ℚ) : ℝ)| ≤ ((1 / 268435456 : ℚ) : ℝ) :=
  within_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_standard_deviation_spectrum_512_bins_seed_4 :
    |spectralStandardDeviation ((5697111374729743 / 134217728 : ℚ) : ℝ) - ((7163450099542969 / 1099511627776 : ℚ) : ℝ)| ≤ ((1 / 2199023255552 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem spectral_skewness_spectrum_512_bins_seed_4 :
    |spectralSkewness (spectrum_512_bins_seed_4.map (↑) : List ℝ) ((6041191212864357 / 549755813888 : ℚ) : ℝ) ((7163450099542969 / 1099511627776 : ℚ) : ℝ) - ((1345261461521273 / 1152921504606846976 : ℚ) : ℝ)| ≤ ((1 / 9223372036854775808 : ℚ) : ℝ) :=
  within_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_spectrum_512_bins_seed_4 :
    |spectralKurtosis (spectrum_512_bins_seed_4.map (↑) : List ℝ) ((6041191212864357 / 549755813888 : ℚ) : ℝ) ((7163450099542969 / 1099511627776 : ℚ) : ℝ) - ((-5755665971067117 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

theorem spectral_centroid_flat_spectrum_512_bins :
    spectralCentroid (flat_spectrum_512_bins.map (↑) : List ℝ) = ((5633775 / 512 : ℚ) : ℝ) :=
  eq_of_rat (spectralCentroid_cast _) (by decide +kernel)

theorem spectral_variance_flat_spectrum_512_bins :
    spectralVariance (flat_spectrum_512_bins.map (↑) : List ℝ) ((5633775 / 512 : ℚ) : ℝ) = ((10621215163125 / 262144 : ℚ) : ℝ) :=
  eq_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_standard_deviation_flat_spectrum_512_bins :
    |spectralStandardDeviation ((10621215163125 / 262144 : ℚ) : ℝ) - ((1749673352844977 / 274877906944 : ℚ) : ℝ)| ≤ ((1 / 2199023255552 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

theorem spectral_kurtosis_flat_spectrum_512_bins :
    |spectralKurtosis (flat_spectrum_512_bins.map (↑) : List ℝ) ((5633775 / 512 : ℚ) : ℝ) ((1749673352844977 / 274877906944 : ℚ) : ℝ) - ((-5404360784687925 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

theorem spectral_centroid_spectrum_512_bins_seed_4_times_65536 :
    |spectralCentroid (spectrum_512_bins_seed_4_times_65536.map (↑) : List ℝ) - ((6041191212864357 / 549755813888 : ℚ) : ℝ)| ≤ ((1 / 1099511627776 : ℚ) : ℝ) :=
  within_of_rat (spectralCentroid_cast _) (by decide +kernel)

theorem spectral_variance_spectrum_512_bins_seed_4_times_65536 :
    |spectralVariance (spectrum_512_bins_seed_4_times_65536.map (↑) : List ℝ) ((6041191212864357 / 549755813888 : ℚ) : ℝ) - ((5697111374729743 / 134217728 : ℚ) : ℝ)| ≤ ((1 / 268435456 : ℚ) : ℝ) :=
  within_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_skewness_spectrum_512_bins_seed_4_times_65536 :
    |spectralSkewness (spectrum_512_bins_seed_4_times_65536.map (↑) : List ℝ) ((6041191212864357 / 549755813888 : ℚ) : ℝ) ((7163450099542969 / 1099511627776 : ℚ) : ℝ) - ((1345261461521273 / 1152921504606846976 : ℚ) : ℝ)| ≤ ((1 / 9223372036854775808 : ℚ) : ℝ) :=
  within_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_spectrum_512_bins_seed_4_times_65536 :
    |spectralKurtosis (spectrum_512_bins_seed_4_times_65536.map (↑) : List ℝ) ((6041191212864357 / 549755813888 : ℚ) : ℝ) ((7163450099542969 / 1099511627776 : ℚ) : ℝ) - ((-5755665971067117 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

theorem spectral_centroid_spectrum_512_bins_seed_4_over_65536 :
    |spectralCentroid (spectrum_512_bins_seed_4_over_65536.map (↑) : List ℝ) - ((6041191212864357 / 549755813888 : ℚ) : ℝ)| ≤ ((1 / 1099511627776 : ℚ) : ℝ) :=
  within_of_rat (spectralCentroid_cast _) (by decide +kernel)

theorem spectral_variance_spectrum_512_bins_seed_4_over_65536 :
    |spectralVariance (spectrum_512_bins_seed_4_over_65536.map (↑) : List ℝ) ((6041191212864357 / 549755813888 : ℚ) : ℝ) - ((5697111374729743 / 134217728 : ℚ) : ℝ)| ≤ ((1 / 268435456 : ℚ) : ℝ) :=
  within_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_skewness_spectrum_512_bins_seed_4_over_65536 :
    |spectralSkewness (spectrum_512_bins_seed_4_over_65536.map (↑) : List ℝ) ((6041191212864357 / 549755813888 : ℚ) : ℝ) ((7163450099542969 / 1099511627776 : ℚ) : ℝ) - ((1345261461521273 / 1152921504606846976 : ℚ) : ℝ)| ≤ ((1 / 9223372036854775808 : ℚ) : ℝ) :=
  within_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_spectrum_512_bins_seed_4_over_65536 :
    |spectralKurtosis (spectrum_512_bins_seed_4_over_65536.map (↑) : List ℝ) ((6041191212864357 / 549755813888 : ℚ) : ℝ) ((7163450099542969 / 1099511627776 : ℚ) : ℝ) - ((-5755665971067117 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem spectral_centroid_spectrum_2048_bins_seed_5 :
    |spectralCentroid (spectrum_2048_bins_seed_5.map (↑) : List ℝ) - ((6020343911974187 / 549755813888 : ℚ) : ℝ)| ≤ ((1 / 1099511627776 : ℚ) : ℝ) :=
  within_of_rat (spectralCentroid_cast _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem spectral_variance_spectrum_2048_bins_seed_5 :
    |spectralVariance (spectrum_2048_bins_seed_5.map (↑) : List ℝ) ((6020343911974187 / 549755813888 : ℚ) : ℝ) - ((5406513241610847 / 134217728 : ℚ) : ℝ)| ≤ ((1 / 268435456 : ℚ) : ℝ) :=
  within_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_standard_deviation_spectrum_2048_bins_seed_5 :
    |spectralStandardDeviation ((5406513241610847 / 134217728 : ℚ) : ℝ) - ((3489181209130035 / 549755813888 : ℚ) : ℝ)| ≤ ((1 / 2199023255552 : ℚ) : ℝ) :=
  sqrt_within_of_rat rfl (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem spectral_skewness_spectrum_2048_bins_seed_5 :
    |spectralSkewness (spectrum_2048_bins_seed_5.map (↑) : List ℝ) ((6020343911974187 / 549755813888 : ℚ) : ℝ) ((3489181209130035 / 549755813888 : ℚ) : ℝ) - ((4257824964283119 / 144115188075855872 : ℚ) : ℝ)| ≤ ((1 / 576460752303423488 : ℚ) : ℝ) :=
  within_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

set_option maxRecDepth 32768 in
theorem spectral_kurtosis_spectrum_2048_bins_seed_5 :
    |spectralKurtosis (spectrum_2048_bins_seed_5.map (↑) : List ℝ) ((6020343911974187 / 549755813888 : ℚ) : ℝ) ((3489181209130035 / 549755813888 : ℚ) : ℝ) - ((-5433644801506935 / 4503599627370496 : ℚ) : ℝ)| ≤ ((1 / 9007199254740992 : ℚ) : ℝ) :=
  within_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

theorem spectral_centroid_spectrum_of_one_bin :
    spectralCentroid (spectrum_of_one_bin.map (↑) : List ℝ) = ((100 : ℚ) : ℝ) :=
  eq_of_rat (spectralCentroid_cast _) (by decide +kernel)

theorem spectral_variance_spectrum_of_one_bin :
    spectralVariance (spectrum_of_one_bin.map (↑) : List ℝ) ((100 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_standard_deviation_spectrum_of_one_bin :
    spectralStandardDeviation ((0 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  sqrt_eq_of_rat rfl (by decide +kernel) (by decide +kernel)

theorem spectral_skewness_spectrum_of_one_bin :
    spectralSkewness (spectrum_of_one_bin.map (↑) : List ℝ) ((99 : ℚ) : ℝ) ((1 : ℚ) : ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_spectrum_of_one_bin :
    spectralKurtosis (spectrum_of_one_bin.map (↑) : List ℝ) ((99 : ℚ) : ℝ) ((1 : ℚ) : ℝ) = ((-2 : ℚ) : ℝ) :=
  eq_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

theorem spectral_centroid_spectrum_with_the_least_amplitude_sum :
    spectralCentroid (spectrum_with_the_least_amplitude_sum.map (↑) : List ℝ) = ((100 : ℚ) : ℝ) :=
  eq_of_rat (spectralCentroid_cast _) (by decide +kernel)

theorem spectral_variance_spectrum_with_the_least_amplitude_sum :
    spectralVariance (spectrum_with_the_least_amplitude_sum.map (↑) : List ℝ) ((100 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_skewness_spectrum_with_the_least_amplitude_sum :
    spectralSkewness (spectrum_with_the_least_amplitude_sum.map (↑) : List ℝ) ((99 : ℚ) : ℝ) ((1 : ℚ) : ℝ) = ((1 : ℚ) : ℝ) :=
  eq_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_spectrum_with_the_least_amplitude_sum :
    spectralKurtosis (spectrum_with_the_least_amplitude_sum.map (↑) : List ℝ) ((99 : ℚ) : ℝ) ((1 : ℚ) : ℝ) = ((-2 : ℚ) : ℝ) :=
  eq_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

theorem spectral_centroid_spectrum_with_a_small_standard_deviation :
    |spectralCentroid (spectrum_with_a_small_standard_deviation.map (↑) : List ℝ) - ((100 : ℚ) : ℝ)| ≤ ((1 / 140737488355328 : ℚ) : ℝ) :=
  within_of_rat (spectralCentroid_cast _) (by decide +kernel)

theorem spectral_variance_spectrum_with_a_small_standard_deviation :
    |spectralVariance (spectrum_with_a_small_standard_deviation.map (↑) : List ℝ) ((100 : ℚ) : ℝ) - ((1 / 353001744838527187118638605275578482918919238981447190585425241357836728795149812488234240124403749621362233187285499572265412108234798868453319136060868263303849511435339515071579009061587940965469669934854316295716864 : ℚ) : ℝ)| ≤ ((1 / 3179557053031851899185109992371205233166102563054994659612778573877352351101699863205638981281067986842598872467724437926239395930347139873677900339284338973090723790890700606566943304973513615002138622348731328001828550356615286489088 : ℚ) : ℝ) :=
  within_of_rat (spectralVariance_cast _ _) (by decide +kernel)

theorem spectral_standard_deviation_spectrum_with_a_small_standard_deviation :
    spectralStandardDeviation ((1 / 353001744838527187118638605275578482918919238981447190585425241357836728795149812488234240124403749621362233187285499572265412108234798868453319136060868263303849511435339515071579009061587940965469669934854316295716864 : ℚ) : ℝ) = ((1 / 18788340662190665823115844774314696219005460391266558965658327772257672200916867547709591987078149624255479808 : ℚ) : ℝ) :=
  sqrt_eq_of_rat rfl (by decide +kernel) (by decide +kernel)

theorem spectral_skewness_spectrum_with_a_small_standard_deviation :
    |spectralSkewness (spectrum_with_a_small_standard_deviation.map (↑) : List ℝ) ((100 : ℚ) : ℝ) ((1 / 18788340662190665823115844774314696219005460391266558965658327772257672200916867547709591987078149624255479808 : ℚ) : ℝ) - ((2404907604760405225358828131112281116032698930082119547604265954848982041717359046106827774346003151904701415424 : ℚ) : ℝ)| ≤ ((266998379490113760299377713271194014325338065294581596243380200977777465722580068752870260867072 : ℚ) : ℝ) :=
  within_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_spectrum_with_a_small_standard_deviation :
    |spectralKurtosis (spectrum_with_a_small_standard_deviation.map (↑) : List ℝ) ((100 : ℚ) : ℝ) ((1 / 18788340662190665823115844774314696219005460391266558965658327772257672200916867547709591987078149624255479808 : ℚ) : ℝ) - ((5783580587434429433751774908835077864143572811472030770551607154406796964579734527807229790198231033796398828540485624991996511981318944660739180725221265625970270395356602614932750484465056824778255072212653118189025099776 : ℚ) : ℝ)| ≤ ((642106433294479187895628647812515706243937964211813215270786243050382343053842873793172184604197808987668819440451442591921317413352515120010719576495590924066799764542046459740193329819863612948155914518528 : ℚ) : ℝ) :=
  within_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

theorem spectral_skewness_spectrum_of_one_bin_at_the_least_standard_deviation :
    spectralSkewness (spectrum_of_one_bin.map (↑) : List ℝ) ((100 : ℚ) : ℝ) ((1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ) : ℝ) = ((0 : ℚ) : ℝ) :=
  eq_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_spectrum_of_one_bin_at_the_least_standard_deviation :
    spectralKurtosis (spectrum_of_one_bin.map (↑) : List ℝ) ((100 : ℚ) : ℝ) ((1 / 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304 : ℚ) : ℝ) = ((-3 : ℚ) : ℝ) :=
  eq_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

theorem spectral_skewness_spectrum_with_small_third_and_fourth_moments :
    |spectralSkewness (spectrum_with_small_third_and_fourth_moments.map (↑) : List ℝ) ((0 : ℚ) : ℝ) ((1 / 2839213766779714416208296124562517712318911565184836172974571090549372219192960637992933791850638927971728600024477257552869537611776 : ℚ) : ℝ) - ((1766847064778384329583297500742918515827483896875618958121606201292619776 : ℚ) : ℝ)| ≤ ((196159429230833773869868419475239575503198607639501078528 : ℚ) : ℝ) :=
  within_of_rat (spectralSkewness_cast _ _ _) (by decide +kernel)

theorem spectral_kurtosis_spectrum_with_small_third_and_fourth_moments :
    |spectralKurtosis (spectrum_with_small_third_and_fourth_moments.map (↑) : List ℝ) ((0 : ℚ) : ℝ) ((1 / 2839213766779714416208296124562517712318911565184836172974571090549372219192960637992933791850638927971728600024477257552869537611776 : ℚ) : ℝ) - ((3121748550315992231381597229793166305748598142664971150859156959625371738819765620120306103063491971159826931121406622895447975679288285306290176 : ℚ) : ℝ)| ≤ ((346583711765101857447301773017885462929554634421977071896309947576827663475703202879996800763017447262173901370175446478621769728 : ℚ) : ℝ) :=
  within_of_rat (spectralKurtosis_cast _ _ _) (by decide +kernel)

end XtractSpec.Records
