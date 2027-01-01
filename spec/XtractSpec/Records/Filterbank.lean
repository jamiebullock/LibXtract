/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Filterbank
import XtractSpec.Turns

/-!
# Certified values of the features of a filterbank

Written by `tests/reference/generate/lean_filterbank.py` with the records of
`tests/reference/values/lean_filterbank.json`. Each list is the series of that
name in `tests/reference/series`, in the form it has there: its prefix, then
its cycle taken a number of times. Every value is the double nearest the
stored decimal. A list of the cosines or of the sines of the parts of a turn
is the one that `Turns.lean` defines for its count, by the theorem that
follows it. Each theorem is about the expected value of one record.
-/

namespace XtractSpec.Records

def thirty_two_powers_for_the_mel_filterbank : List ℚ :=
  [(8106479329266893 / 9007199254740992 : ℚ), (4278419646001971 / 1125899906842624 : ℚ),
    (3 : ℚ), (2476979795053773 / 1125899906842624 : ℚ),
    (3152519739159347 / 2251799813685248 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (7 / 2 : ℚ), (3039929748475085 / 1125899906842624 : ℚ),
    (4278419646001971 / 2251799813685248 : ℚ), (2476979795053773 / 2251799813685248 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (3602879701896397 / 1125899906842624 : ℚ),
    (5404319552844595 / 2251799813685248 : ℚ), (3602879701896397 / 2251799813685248 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (4165829655317709 / 1125899906842624 : ℚ),
    (6530219459687219 / 2251799813685248 : ℚ), (4728779608739021 / 2251799813685248 : ℚ),
    (5854679515581645 / 4503599627370496 : ℚ), (1 / 2 : ℚ),
    (7656119366529843 / 2251799813685248 : ℚ), (5854679515581645 / 2251799813685248 : ℚ),
    (8106479329266893 / 4503599627370496 : ℚ), (1 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (6980579422424269 / 2251799813685248 : ℚ),
    (2589569785738035 / 1125899906842624 : ℚ), (3 / 2 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (8106479329266893 / 2251799813685248 : ℚ),
    (3152519739159347 / 1125899906842624 : ℚ), (2 : ℚ)]

def thirty_two_amplitudes_and_bins_at_44100_hz : List ℚ :=
  [(1 / 4 : ℚ), (8106479329266893 / 9007199254740992 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (5854679515581645 / 9007199254740992 : ℚ),
    (3152519739159347 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (3 / 4 : ℚ),
    (8106479329266893 / 18014398509481984 : ℚ), (5404319552844595 / 36028797018963968 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (1 / 2 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (7656119366529843 / 9007199254740992 : ℚ),
    (2476979795053773 / 4503599627370496 : ℚ), (1 / 4 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (4278419646001971 / 4503599627370496 : ℚ),
    (5854679515581645 / 9007199254740992 : ℚ), (3152519739159347 / 9007199254740992 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (3 / 4 : ℚ), (8106479329266893 / 18014398509481984 : ℚ),
    (0 : ℚ), (11025 / 16 : ℚ),
    (11025 / 8 : ℚ), (33075 / 16 : ℚ),
    (11025 / 4 : ℚ), (55125 / 16 : ℚ),
    (33075 / 8 : ℚ), (77175 / 16 : ℚ),
    (11025 / 2 : ℚ), (99225 / 16 : ℚ),
    (55125 / 8 : ℚ), (121275 / 16 : ℚ),
    (33075 / 4 : ℚ), (143325 / 16 : ℚ),
    (77175 / 8 : ℚ), (165375 / 16 : ℚ),
    (11025 : ℚ), (187425 / 16 : ℚ),
    (99225 / 8 : ℚ), (209475 / 16 : ℚ),
    (55125 / 4 : ℚ), (231525 / 16 : ℚ),
    (121275 / 8 : ℚ), (253575 / 16 : ℚ),
    (33075 / 2 : ℚ), (275625 / 16 : ℚ),
    (143325 / 8 : ℚ), (297675 / 16 : ℚ),
    (77175 / 4 : ℚ), (319725 / 16 : ℚ),
    (165375 / 8 : ℚ), (341775 / 16 : ℚ)]

def thirty_two_amplitudes_and_bins_at_16000_hz : List ℚ :=
  [(1 / 4 : ℚ), (8106479329266893 / 9007199254740992 : ℚ),
    (5404319552844595 / 9007199254740992 : ℚ), (5404319552844595 / 18014398509481984 : ℚ),
    (4278419646001971 / 4503599627370496 : ℚ), (5854679515581645 / 9007199254740992 : ℚ),
    (3152519739159347 / 9007199254740992 : ℚ), (3602879701896397 / 72057594037927936 : ℚ),
    (3152519739159347 / 4503599627370496 : ℚ), (3602879701896397 / 9007199254740992 : ℚ),
    (3602879701896397 / 36028797018963968 : ℚ), (3 / 4 : ℚ),
    (8106479329266893 / 18014398509481984 : ℚ), (5404319552844595 / 36028797018963968 : ℚ),
    (3602879701896397 / 4503599627370496 : ℚ), (1 / 2 : ℚ),
    (3602879701896397 / 18014398509481984 : ℚ), (7656119366529843 / 9007199254740992 : ℚ),
    (2476979795053773 / 4503599627370496 : ℚ), (1 / 4 : ℚ),
    (8106479329266893 / 9007199254740992 : ℚ), (5404319552844595 / 9007199254740992 : ℚ),
    (5404319552844595 / 18014398509481984 : ℚ), (4278419646001971 / 4503599627370496 : ℚ),
    (5854679515581645 / 9007199254740992 : ℚ), (3152519739159347 / 9007199254740992 : ℚ),
    (3602879701896397 / 72057594037927936 : ℚ), (3152519739159347 / 4503599627370496 : ℚ),
    (3602879701896397 / 9007199254740992 : ℚ), (3602879701896397 / 36028797018963968 : ℚ),
    (3 / 4 : ℚ), (8106479329266893 / 18014398509481984 : ℚ),
    (0 : ℚ), (250 : ℚ),
    (500 : ℚ), (750 : ℚ),
    (1000 : ℚ), (1250 : ℚ),
    (1500 : ℚ), (1750 : ℚ),
    (2000 : ℚ), (2250 : ℚ),
    (2500 : ℚ), (2750 : ℚ),
    (3000 : ℚ), (3250 : ℚ),
    (3500 : ℚ), (3750 : ℚ),
    (4000 : ℚ), (4250 : ℚ),
    (4500 : ℚ), (4750 : ℚ),
    (5000 : ℚ), (5250 : ℚ),
    (5500 : ℚ), (5750 : ℚ),
    (6000 : ℚ), (6250 : ℚ),
    (6500 : ℚ), (6750 : ℚ),
    (7000 : ℚ), (7250 : ℚ),
    (7500 : ℚ), (7750 : ℚ)]

def thirty_two_complex_bins_for_the_mel_filterbank : List ℚ :=
  [(-23 / 16 : ℚ), (-1 / 16 : ℚ),
    (21 / 16 : ℚ), (-15 / 16 : ℚ),
    (7 / 16 : ℚ), (-29 / 16 : ℚ),
    (-7 / 16 : ℚ), (15 / 16 : ℚ),
    (-21 / 16 : ℚ), (1 / 16 : ℚ),
    (23 / 16 : ℚ), (-13 / 16 : ℚ),
    (9 / 16 : ℚ), (-27 / 16 : ℚ),
    (-5 / 16 : ℚ), (17 / 16 : ℚ),
    (-19 / 16 : ℚ), (3 / 16 : ℚ),
    (25 / 16 : ℚ), (-11 / 16 : ℚ),
    (11 / 16 : ℚ), (-25 / 16 : ℚ),
    (-3 / 16 : ℚ), (19 / 16 : ℚ),
    (-17 / 16 : ℚ), (5 / 16 : ℚ),
    (27 / 16 : ℚ), (-9 / 16 : ℚ),
    (13 / 16 : ℚ), (-23 / 16 : ℚ),
    (-1 / 16 : ℚ), (21 / 16 : ℚ),
    (-13 / 16 : ℚ), (21 / 16 : ℚ),
    (-7 / 16 : ℚ), (27 / 16 : ℚ),
    (-1 / 16 : ℚ), (-29 / 16 : ℚ),
    (5 / 16 : ℚ), (-23 / 16 : ℚ),
    (11 / 16 : ℚ), (-17 / 16 : ℚ),
    (17 / 16 : ℚ), (-11 / 16 : ℚ),
    (23 / 16 : ℚ), (-5 / 16 : ℚ),
    (29 / 16 : ℚ), (1 / 16 : ℚ),
    (-27 / 16 : ℚ), (7 / 16 : ℚ),
    (-21 / 16 : ℚ), (13 / 16 : ℚ),
    (-15 / 16 : ℚ), (19 / 16 : ℚ),
    (-9 / 16 : ℚ), (25 / 16 : ℚ),
    (-3 / 16 : ℚ), (-31 / 16 : ℚ),
    (3 / 16 : ℚ), (-25 / 16 : ℚ),
    (9 / 16 : ℚ), (-19 / 16 : ℚ),
    (15 / 16 : ℚ), (-13 / 16 : ℚ)]

def thirty_two_powers_with_one_above_0 : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (1 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ)]

def thirty_two_powers_with_one_at_2_to_the_minus_1020 : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (1 / 11235582092889474423308157442431404585112356118389416079589380072358292237843810195794279832650471001320007117491962084853674360550901038905802964414967132773610493339054092829768888725077880882465817684505312860552384417646403930092119569408801702322709406917786643639996702871154982269052209770601514008576 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ)]

def thirty_two_powers_with_one_at_2_to_the_minus_950 : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (1 / 9516908214257811601907599988159363584840065290620124537956939899622020205826587990689077212775400643774711832257235027522909345571487396529861315719055325605011013378863743193233193022939505515969530853007049198118833591724018432564205433218231411731277088674906521042072098232413978624 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ)]

def thirty_two_complex_bins_with_two_parts_above_0 : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (1 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (1 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ)]

def thirty_two_complex_bins_with_two_parts_at_2_to_the_minus_507 : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (1 / 418993997810706159361688281193932691483730181893512293053861295116305125939798343025058571817715732115313495568327689089179808837873330310826051531440128 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (1 / 418993997810706159361688281193932691483730181893512293053861295116305125939798343025058571817715732115313495568327689089179808837873330310826051531440128 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ)]

def thirty_two_bins_with_one_amplitude_above_0 : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (1 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (11025 / 16 : ℚ),
    (11025 / 8 : ℚ), (33075 / 16 : ℚ),
    (11025 / 4 : ℚ), (55125 / 16 : ℚ),
    (33075 / 8 : ℚ), (77175 / 16 : ℚ),
    (11025 / 2 : ℚ), (99225 / 16 : ℚ),
    (55125 / 8 : ℚ), (121275 / 16 : ℚ),
    (33075 / 4 : ℚ), (143325 / 16 : ℚ),
    (77175 / 8 : ℚ), (165375 / 16 : ℚ),
    (11025 : ℚ), (187425 / 16 : ℚ),
    (99225 / 8 : ℚ), (209475 / 16 : ℚ),
    (55125 / 4 : ℚ), (231525 / 16 : ℚ),
    (121275 / 8 : ℚ), (253575 / 16 : ℚ),
    (33075 / 2 : ℚ), (275625 / 16 : ℚ),
    (143325 / 8 : ℚ), (297675 / 16 : ℚ),
    (77175 / 4 : ℚ), (319725 / 16 : ℚ),
    (165375 / 8 : ℚ), (341775 / 16 : ℚ)]

def thirty_two_bins_with_one_amplitude_at_2_to_the_minus_1020 : List ℚ :=
  [(0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (1 / 11235582092889474423308157442431404585112356118389416079589380072358292237843810195794279832650471001320007117491962084853674360550901038905802964414967132773610493339054092829768888725077880882465817684505312860552384417646403930092119569408801702322709406917786643639996702871154982269052209770601514008576 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (0 : ℚ),
    (0 : ℚ), (11025 / 16 : ℚ),
    (11025 / 8 : ℚ), (33075 / 16 : ℚ),
    (11025 / 4 : ℚ), (55125 / 16 : ℚ),
    (33075 / 8 : ℚ), (77175 / 16 : ℚ),
    (11025 / 2 : ℚ), (99225 / 16 : ℚ),
    (55125 / 8 : ℚ), (121275 / 16 : ℚ),
    (33075 / 4 : ℚ), (143325 / 16 : ℚ),
    (77175 / 8 : ℚ), (165375 / 16 : ℚ),
    (11025 : ℚ), (187425 / 16 : ℚ),
    (99225 / 8 : ℚ), (209475 / 16 : ℚ),
    (55125 / 4 : ℚ), (231525 / 16 : ℚ),
    (121275 / 8 : ℚ), (253575 / 16 : ℚ),
    (33075 / 2 : ℚ), (275625 / 16 : ℚ),
    (143325 / 8 : ℚ), (297675 / 16 : ℚ),
    (77175 / 4 : ℚ), (319725 / 16 : ℚ),
    (165375 / 8 : ℚ), (341775 / 16 : ℚ)]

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
filters of style 0 from 20 Hz to 20000 Hz passes of `thirty_two_powers_for_the_mel_filterbank`, for a transform
of 64 points at 44100 Hz. -/
def energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List FixedBounds :=
  [(0, 0),
    (1542355764370833509305870996115646797655720796, 1542355764370833509305870996115646797657609564),
    (3881185467911813785185495642146554421255666890, 3881185467911813785185495642146554421258594559),
    (2614561090346303313169143361316907775339353504, 2614561090346303313169143361316907775340660484),
    (2975592873951040537946807542992283820684213867, 2975592873951040537946807542992283820685882942),
    (2812647427256547792802148698478023555277267516, 2812647427256547792802148698478023555278340758),
    (1988306993670594571479150826530573239551931914, 1988306993670594571479150826530573239552797165),
    (7000834878973814690452484369332299333767918991, 7000834878973814690452484369332299333769536091),
    (5484358643022274300679208757104581434107071850, 5484358643022274300679208757104581434108059798),
    (6996532660692650749256008780853556245493931448, 6996532660692650749256008780853556245494829585),
    (10780218812909150432394206163906432488149171613, 10780218812909150432394206163906432488150472649),
    (13253571240011812235064409338446457099582482294, 13253571240011812235064409338446457099583741712),
    (14216235873113638324480325724891477497451036912, 14216235873113638324480325724891477497452150403)]

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2) (last := 3) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2) (last := 4) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 3) (last := 5) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 4) (last := 7) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 5) (last := 9) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 7) (last := 11) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 9) (last := 14) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 11) (last := 18) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 14) (last := 23) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 18) (last := 30) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12

/-- The integers either side of each log energy of `thirty_two_powers_for_the_mel_filterbank` through the same filters. -/
def log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List FixedBounds :=
  [(-48162497090631010850347045268320679226456614549, -48162497090631010850347045268320679226456502756),
    (110701706223130758828328096011377765656887458, 110701706223130758828328096011377765658635267),
    (1427808230930628626407182522924130597963450973, 1427808230930628626407182522924130597964527582),
    (863982023104242795814284419622337153624087017, 863982023104242795814284419622337153624800480),
    (1048592321977392108206738140389183358100491777, 1048592321977392108206738140389183358101292354),
    (968213842729013104640497844259033057585866962, 968213842729013104640497844259033057586411570),
    (473183449305887641477531866075579209987983331, 473183449305887641477531866075579209988604428),
    (2269725617482540005115379858550630020265666989, 2269725617482540005115379858550630020265996666),
    (1921292704793970796023800516035944479650931796, 1921292704793970796023800516035944479651188902),
    (2268848262323969495565161762865110240946257010, 2268848262323969495565161762865110240946440227),
    (2885844829684966502670006089472217328359069532, 2885844829684966502670006089472217328359241785),
    (3180648807002421844093936121349265584435376249, 3180648807002421844093936121349265584435511876),
    (3280724045679801355762649559837059721297212372, 3280724045679801355762649559837059721297324164)]

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12

theorem log_filterbank_energies_of_mel_filters_of_equal_gain_at_44100_hz :
    EachWithin (logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((-4749188881577441 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((5589007883564125 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((4505368374135789 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5452493126725553 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((3308773953291553 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((6110288387381789 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((1493103696620173 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((3580995610421193 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((757816351149149 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7159222776104025 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4553060329345319 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1254544748541031 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((647008735113827 / 281474976710656 : ℚ), (1 / 4503599627370496 : ℚ))] :=
  melLogEnergies_within (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_mel_filters_of_equal_gain_at_44100_hz :
    EachWithin (energies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((4866816657817685 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6123430963095099 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((4125050056972441 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1173664444057105 / 562949953421312 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8875150382132601 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((6273990619537015 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1380671234982529 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4326396123691231 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((5519291088122379 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4252046585616047 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5227612102903443 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((5607316349849923 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ))] :=
  melEnergies_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 13 mel
filters of style 1 from 20 Hz to 20000 Hz passes of `thirty_two_powers_for_the_mel_filterbank`, for a transform
of 64 points at 44100 Hz. -/
def energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz : List FixedBounds :=
  [(0, 0),
    (1213378074712589876077394008332687593301158141, 1213378074712589876077394008332687593303329044),
    (2402080518691074456567627839781139716466262805, 2402080518691074456567627839781139716469303479),
    (1273015056870632597358681397537314641696330115, 1273015056870632597358681397537314641697565017),
    (1139776868500791632619833545905753169242347732, 1139776868500791632619833545905753169243485631),
    (847565375419659157184424070547406793110320841, 847565375419659157184424070547406793110993159),
    (471360225986207051919425706636487202445458080, 471360225986207051919425706636487202445847879),
    (1305662437267915459462023660197500379689544696, 1305662437267915459462023660197500379690339068),
    (804671287352516337548794072999367171047846144, 804671287352516337548794072999367171048284389),
    (807582883706166071855682553598530608982507256, 807582883706166071855682553598530608982898558),
    (978911427188030746704666676530800538812641829, 978911427188030746704666676530800538813099264),
    (946804516951134011278083974202802637605174390, 946804516951134011278083974202802637605588075),
    (798957369769223810994292943853658664602656675, 798957369769223810994292943853658664602989254)]

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_0 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_1 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_2 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_3 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2) (last := 3) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_4 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2) (last := 4) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_5 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 3) (last := 5) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_6 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 4) (last := 7) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_7 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 5) (last := 9) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_8 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 7) (last := 11) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_9 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 9) (last := 14) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_10 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 11) (last := 18) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_11 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 14) (last := 23) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_12 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 18) (last := 30) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_0)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_1)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_2)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_3)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_4)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_5)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_6)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_7)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_8)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_9)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_10)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_11)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_12

/-- The integers either side of each log energy of `thirty_two_powers_for_the_mel_filterbank` through the same filters. -/
def log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz : List FixedBounds :=
  [(-50700214048799209507006622183446124239257953209, -50700214048799209507006622183446124239256146524),
    (-231698865486382204823726843094880179077122726, -231698865486382204823726843094880179074569177),
    (743007087511602699103072644711614708495873712, 743007087511602699103072644711614708497680396),
    (-163219692024296095141880397696436680577057076, -163219692024296095141880397696436680575672556),
    (-321009964860659746401481616035848420834259050, -321009964860659746401481616035848420832834152),
    (-743789015818551713619776851272256666082549969, -743789015818551713619776851272256666081417824),
    (-1581219980951190140434797768561968458414066950, -1581219980951190140434797768561968458412886662),
    (-127078384484050740449004715193175592869998267, -127078384484050740449004715193175592869129918),
    (-817911868882132913192638996814119078218328624, -817911868882132913192638996814119078217551305),
    (-812756883061647177303332689091211261656635708, -812756883061647177303332689091211261655944154),
    (-538160887410163133850543301590362118977451977, -538160887410163133850543301590362118976785036),
    (-585757481802220756078668208819571807634780582, -585757481802220756078668208819571807634156976),
    (-828082814834354208062009709438035615506578331, -828082814834354208062009709438035615505984213)]

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_0 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_1 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_2 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_3 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_4 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_5 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_6 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_7 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_8 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_9 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_10 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_11 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_12 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_0)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_1)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_2)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_3)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_4)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_5)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_6)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_7)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_8)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_9)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_10)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_11)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_12

theorem log_filterbank_energies_of_mel_filters_of_equal_area_at_44100_hz :
    EachWithin (logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((-4999427093679351 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5848901656520605 / 36028797018963968 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((1172258487280061 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-8240488576011583 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-1012928845859781 / 4503599627370496 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-4693968610496545 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-1247362625526707 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((-6415818842759171 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((-5161749578218951 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-641152130496619 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-6792545356750789 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-7393298837351683 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-5225937271265537 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ))] :=
  melLogEnergies_within (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_mel_filters_of_equal_area_at_44100_hz :
    EachWithin (energies (melFilterbank 64 ((44100 : ℚ) : ℝ) 1 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((7657492211144817 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((3789814824776797 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1004231810122945 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((7193003297884037 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((668611189287539 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((92959413639165 / 281474976710656 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((8239888417409923 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((634773720146263 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((2548282258725765 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((1544449909165485 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((5975176546475315 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((1260532467898297 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ))] :=
  melEnergies_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_1_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

/-- Two rationals either side of the root that each point of 6 mel filters from 0 Hz
to 8000 Hz is 700 times one less than. -/
private def roots_of_6_mel_filters_from_0_hz_to_8000_hz : List (ℚ × ℚ) :=
  [((1 : ℚ), (1 : ℚ)),
      ((3583322497032041003694242504414826032449 / 2500000000000000000000000000000000000000 : ℚ), (14333289988128164014776970017659304129797 / 10000000000000000000000000000000000000000 : ℚ)),
      ((20544320188377506412366568282886832554637 / 10000000000000000000000000000000000000000 : ℚ), (10272160094188753206183284141443416277319 / 5000000000000000000000000000000000000000 : ℚ)),
      ((5889353977379412583619711014874037938533 / 2000000000000000000000000000000000000000 : ℚ), (14723384943448531459049277537185094846333 / 5000000000000000000000000000000000000000 : ℚ)),
      ((42206909200257558056150639435216277544181 / 10000000000000000000000000000000000000000 : ℚ), (21103454600128779028075319717608138772091 / 5000000000000000000000000000000000000000 : ℚ)),
      ((60496386906988615084198474349756650970629 / 10000000000000000000000000000000000000000 : ℚ), (6049638690698861508419847434975665097063 / 1000000000000000000000000000000000000000 : ℚ)),
      ((86711225677186766364182835376718067944541 / 10000000000000000000000000000000000000000 : ℚ), (43355612838593383182091417688359033972271 / 5000000000000000000000000000000000000000 : ℚ)),
      ((24857142857142857142857142857142857142857 / 2000000000000000000000000000000000000000 : ℚ), (62142857142857142857142857142857142857143 / 5000000000000000000000000000000000000000 : ℚ))]

private theorem points_of_6_mel_filters_from_0_hz_to_8000_hz :
    ∀ i < 6 + 2, FixedNat (melPoint ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) (6 + 1) i)
      (pointNat roots_of_6_mel_filters_from_0_hz_to_8000_hz i) :=
  fixedNat_melPoints (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 6 mel
filters of style 1 from 0 Hz to 8000 Hz passes of `thirty_two_powers_for_the_mel_filterbank`, for a transform
of 64 points at 16000 Hz. -/
def energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz : List FixedBounds :=
  [(6814887604652405396672675943883206171780055456, 6814887604652405396672675943883206171783828023),
    (4415004000878744196905553483705999081807062637, 4415004000878744196905553483705999081810146929),
    (4273514595906761894192291806932706266120070671, 4273514595906761894192291806932706266122430896),
    (3759107526256635564169273785870838213932451287, 3759107526256635564169273785870838213934133948),
    (4419067106665580779288198662465667924521481848, 4419067106665580779288198662465667924522863684),
    (4003244979022025411204478533752567140612587459, 4003244979022025411204478533752567140613636083)]

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_0 :
    Fixed (melEnergy 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 0
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 3) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_1 :
    Fixed (melEnergy 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 1
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2) (last := 6) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_2 :
    Fixed (melEnergy 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 2
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 2 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 3) (last := 10) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_3 :
    Fixed (melEnergy 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 3
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 3 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 6) (last := 15) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_4 :
    Fixed (melEnergy 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 4
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 4 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 10) (last := 22) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_5 :
    Fixed (melEnergy 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 5
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 5 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 15) (last := 32) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed :
    ∀ n < 6, Fixed (melEnergy 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 n
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_0)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_1)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_2)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_3)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_4)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_5

/-- The integers either side of each log energy of `thirty_two_powers_for_the_mel_filterbank` through the same filters. -/
def log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz : List FixedBounds :=
  [(2231304341232708073327421088568758065785161214, 2231304341232708073327421088568758065785951308),
    (1611734929776264506772890658441363631205003564, 1611734929776264506772890658441363631206000632),
    (1565246387866947274406843786512943948529096687, 1565246387866947274406843786512943948529884947),
    (1382194720945760213033779401639243666425217327, 1382194720945760213033779401639243666425856198),
    (1613047814560142504010687465001691679195222240, 1613047814560142504010687465001691679195668541),
    (1472002437726814837373922922752120010103769205, 1472002437726814837373922922752120010104143066)]

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_0 :
    Fixed ((logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_1 :
    Fixed ((logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_2 :
    Fixed ((logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 2 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_3 :
    Fixed ((logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 3 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_4 :
    Fixed ((logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 4 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_5 :
    Fixed ((logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 5 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed :
    ∀ n < 6, Fixed ((logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_0)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_1)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_2)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_3)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_4)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_5

theorem log_filterbank_energies_of_mel_filters_of_six_filters_at_16000_hz :
    EachWithin (logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((3520377524896815 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((317858668919907 / 281474976710656 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1234761682426639 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4361437515027905 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((5089881436634755 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4644820702050845 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  melLogEnergies_within (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_mel_filters_of_six_filters_at_16000_hz :
    EachWithin (energies (melFilterbank 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((5375998404785549 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3482824052687595 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6742417185204429 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((370676620748241 / 140737488355328 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6972058555993215 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((6316006915945571 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ))] :=
  melEnergies_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

/-- Two rationals either side of the root that each point of 2 mel filters from 300 Hz
to 8000 Hz is 700 times one less than. -/
private def roots_of_2_mel_filters_from_300_hz_to_8000_hz : List (ℚ × ℚ) :=
  [((2857142857142857142857142857142857142857 / 2000000000000000000000000000000000000000 : ℚ), (7142857142857142857142857142857142857143 / 5000000000000000000000000000000000000000 : ℚ)),
      ((14690786544328309510360358426095780387799 / 5000000000000000000000000000000000000000 : ℚ), (29381573088656619020720716852191560775599 / 10000000000000000000000000000000000000000 : ℚ)),
      ((30214689300742479933434461202832402674893 / 5000000000000000000000000000000000000000 : ℚ), (60429378601484959866868922405664805349787 / 10000000000000000000000000000000000000000 : ℚ)),
      ((24857142857142857142857142857142857142857 / 2000000000000000000000000000000000000000 : ℚ), (62142857142857142857142857142857142857143 / 5000000000000000000000000000000000000000 : ℚ))]

private theorem points_of_2_mel_filters_from_300_hz_to_8000_hz :
    ∀ i < 2 + 2, FixedNat (melPoint ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) (2 + 1) i)
      (pointNat roots_of_2_mel_filters_from_300_hz_to_8000_hz i) :=
  fixedNat_melPoints (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 2 mel
filters of style 0 from 300 Hz to 8000 Hz passes of `thirty_two_powers_for_the_mel_filterbank`, for a transform
of 64 points at 16000 Hz. -/
def energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz : List FixedBounds :=
  [(17884745608501291487997397687040246602724465225, 17884745608501291487997397687040246602727429784),
    (37491692456356508162277650403456292545802991059, 37491692456356508162277650403456292545806249531)]

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_0 :
    Fixed (melEnergy 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 0
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2) (last := 15) points_of_2_mel_filters_from_300_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_1 :
    Fixed (melEnergy 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 1
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 6) (last := 32) points_of_2_mel_filters_from_300_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed :
    ∀ n < 2, Fixed (melEnergy 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 n
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ below_zero
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_0)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_1

/-- The integers either side of each log energy of `thirty_two_powers_for_the_mel_filterbank` through the same filters. -/
def log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz : List FixedBounds :=
  [(3608367972961898807765001444670651891151414075, 3608367972961898807765001444670651891151650658),
    (4664775646138828416942658672607463535452961203, 4664775646138828416942658672607463535453085251)]

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_0 :
    Fixed ((logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_1 :
    Fixed ((logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed :
    ∀ n < 2, Fixed ((logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ below_zero
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_0)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_1

theorem log_filterbank_energies_of_mel_filters_of_two_filters_from_300_hz_at_16000_hz :
    EachWithin (logEnergies (melFilterbank 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((2846500425521231 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((7359718277732013 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ))] :=
  melLogEnergies_within (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_mel_filters_of_two_filters_from_300_hz_at_16000_hz :
    EachWithin (energies (melFilterbank 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((3527144152592461 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((3696966306173647 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ))] :=
  melEnergies_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

def cepstrum_fixed_cosines_of_52 : List FixedBounds :=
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
theorem cepstrum_fixed_cosines_of_52_hold :
    fixedCosines 52 = cepstrum_fixed_cosines_of_52 :=
  by decide +kernel

theorem filterbank_cepstrum_of_mel_filters_of_equal_gain_at_44100_hz :
    EachWithin (cepstrum (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((-5416108201354653 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-5599647095597053 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-8872571233949127 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-4564784085298661 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-8747543005691789 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-8144518854290131 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-891233141085747 / 35184372088832 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-3070588472123485 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-5580307889837929 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-8842141097096471 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-2924409444167301 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-8170593323908187 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-5137469735373659 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  melCepstrum_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (fixedCosines_of_eq cepstrum_fixed_cosines_of_52_hold)
    (by decide +kernel)

def cepstrum_fixed_cosines_of_24 : List FixedBounds :=
  [(1427247692705959881058285969449495136382746624, 1427247692705959881058285969449495136382746624),
    (1378615406896170518532122405922049359945331212, 1378615406896170518532122405922049359945349895),
    (1236032759376087315158243551732635595457186764, 1236032759376087315158243551732635595457260222),
    (1009216521945237994791381332037992686769562671, 1009216521945237994791381332037992686769724494),
    (713623846352979940529142984724747568191261226, 713623846352979940529142984724747568191542586),
    (369398884950932523740741073884056673175537298, 369398884950932523740741073884056673175967122),
    (-253162, 352213),
    (-369398884950932523740741073884056673176059997, -369398884950932523740741073884056673175253071),
    (-713623846352979940529142984724747568191838256, -713623846352979940529142984724747568190793993),
    (-1009216521945237994791381332037992686770237484, -1009216521945237994791381332037992686768909599),
    (-1236032759376087315158243551732635595458008614, -1236032759376087315158243551732635595456339319),
    (-1378615406896170518532122405922049359946355760, -1378615406896170518532122405922049359944274073),
    (-1427247692705959881058285969449495136384036970, -1427247692705959881058285969449495136381456276),
    (-1378615406896170518532122405922049359946958803, -1378615406896170518532122405922049359943773574),
    (-1236032759376087315158243551732635595459250921, -1236032759376087315158243551732635595455295113),
    (-1009216521945237994791381332037992686772173439, -1009216521945237994791381332037992686767253802),
    (-713623846352979940529142984724747568194542954, -713623846352979940529142984724747568188432417),
    (-369398884950932523740741073884056673179633156, -369398884950932523740741073884056673172062615),
    (-4824559, 4527406),
    (369398884950932523740741073884056673169800858, 369398884950932523740741073884056673181320857),
    (713623846352979940529142984724747568184147563, 713623846352979940529142984724747568198313124),
    (1009216521945237994791381332037992686760804255, 1009216521945237994791381332037992686778202749),
    (1236032759376087315158243551732635595446448466, 1236032759376087315158243551732635595467800415),
    (1378615406896170518532122405922049359932195230, 1378615406896170518532122405922049359958383329)]

set_option maxHeartbeats 0 in
theorem cepstrum_fixed_cosines_of_24_hold :
    fixedCosines 24 = cepstrum_fixed_cosines_of_24 :=
  by decide +kernel

theorem filterbank_cepstrum_of_mel_filters_of_six_filters_at_16000_hz :
    EachWithin (cepstrum (melFilterbank 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((7790420033983051 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4921723549437055 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8262199342031141 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((161084923404551 / 562949953421312 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((5078557742979215 / 72057594037927936 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((4723881812866407 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ))] :=
  melCepstrum_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed
    (fixedCosines_of_eq cepstrum_fixed_cosines_of_24_hold)
    (by decide +kernel)

def cepstrum_fixed_cosines_of_8 : List FixedBounds :=
  [(1427247692705959881058285969449495136382746624, 1427247692705959881058285969449495136382746624),
    (1009216521945237994791381332037992686769559421, 1009216521945237994791381332037992686769727743),
    (-236932, 335982),
    (-1009216521945237994791381332037992686770097048, -1009216521945237994791381332037992686769050038),
    (-1427247692705959881058285969449495136383605995, -1427247692705959881058285969449495136381887253),
    (-1009216521945237994791381332037992686771013117, -1009216521945237994791381332037992686768414125),
    (-2153774, 1856624),
    (1009216521945237994791381332037992686766549329, 1009216521945237994791381332037992686772457679)]

set_option maxHeartbeats 0 in
theorem cepstrum_fixed_cosines_of_8_hold :
    fixedCosines 8 = cepstrum_fixed_cosines_of_8 :=
  by decide +kernel

theorem filterbank_cepstrum_of_mel_filters_of_two_filters_from_300_hz_at_16000_hz :
    EachWithin (cepstrum (melFilterbank 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((6526359564387237 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-589273597366987 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ))] :=
  melCepstrum_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed
    (fixedCosines_of_eq cepstrum_fixed_cosines_of_8_hold)
    (by decide +kernel)

theorem thirty_two_powers_with_one_at_2_to_the_minus_1020_eq :
    thirty_two_powers_with_one_at_2_to_the_minus_1020 = thirty_two_powers_with_one_above_0.map (1 / 11235582092889474423308157442431404585112356118389416079589380072358292237843810195794279832650471001320007117491962084853674360550901038905802964414967132773610493339054092829768888725077880882465817684505312860552384417646403930092119569408801702322709406917786643639996702871154982269052209770601514008576 * ·) :=
  by decide +kernel

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 13 mel
filters of style 0 from 20 Hz to 20000 Hz passes of `thirty_two_powers_with_one_above_0`, for a transform
of 64 points at 44100 Hz. -/
def energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List FixedBounds :=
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
    (741069935850678391416586011270779727643746826, 741069935850678391416586011270779727643808053),
    (686177756855281489641699958178715408738939669, 686177756855281489641699958178715408738998492)]

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2) (last := 3) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 2) (last := 4) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 3) (last := 5) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 4) (last := 7) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 5) (last := 9) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 7) (last := 11) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 9) (last := 14) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 11) (last := 18) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 14) (last := 23) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12 :
    Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (melEnergy_fixed (first := 18) (last := 30) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melEnergy 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11)
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12

/-- The integers either side of each log energy of `thirty_two_powers_with_one_above_0` through the same filters. -/
def log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List FixedBounds :=
  [(-52378650944763278323213930858029883333498495027, -52378650944763278323213930858029883333498377105),
    (-52378650944763278323213930858029883333498495027, -52378650944763278323213930858029883333498377105),
    (-52378650944763278323213930858029883333498495027, -52378650944763278323213930858029883333498377105),
    (-52378650944763278323213930858029883333498495027, -52378650944763278323213930858029883333498377105),
    (-52378650944763278323213930858029883333498495027, -52378650944763278323213930858029883333498377105),
    (-52378650944763278323213930858029883333498495027, -52378650944763278323213930858029883333498377105),
    (-52378650944763278323213930858029883333498495027, -52378650944763278323213930858029883333498377105),
    (-52378650944763278323213930858029883333498495027, -52378650944763278323213930858029883333498377105),
    (-52378650944763278323213930858029883333498495027, -52378650944763278323213930858029883333498377105),
    (-52378650944763278323213930858029883333498495027, -52378650944763278323213930858029883333498377105),
    (-52378650944763278323213930858029883333498495027, -52378650944763278323213930858029883333498377105),
    (-935429808452466117104236029872144385744668106, -935429808452466117104236029872144385744550185),
    (-1045268344962560846731498804692081940715271094, -1045268344962560846731498804692081940715148740)]

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12 :
    Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12

theorem log_filterbank_energies_of_mel_filters_thirty_two_powers_with_one_above_0 :
    EachWithin (logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    [((-5164933749817671 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5164933749817671 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5164933749817671 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5164933749817671 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5164933749817671 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5164933749817671 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5164933749817671 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5164933749817671 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5164933749817671 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5164933749817671 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5164933749817671 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5903392043732241 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-6596570662448277 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ))] :=
  melLogEnergies_within (ls := log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_cepstrum_of_mel_filters_thirty_two_powers_with_one_above_0 :
    EachWithin (cepstrum (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    [((-3563098947829903 / 8796093022208 : ℚ), (1 / 35184372088832 : ℚ)),
    ((-4884003119874193 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((4355869616263079 / 70368744177664 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-1772580399334509 / 35184372088832 : ℚ), (1 / 281474976710656 : ℚ)),
    ((2546751054089089 / 70368744177664 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5903712153937487 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((7257921250887669 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3272436378453953 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-1024912229126265 / 70368744177664 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((5366685768103055 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-2696685682841123 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((269054360625017 / 17592186044416 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-4754646940221159 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ))] :=
  melCepstrum_within (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ls := log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed rfl
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (fixedCosines_of_eq cepstrum_fixed_cosines_of_52_hold)
    (by decide +kernel)

theorem log_filterbank_energies_of_mel_filters_thirty_two_powers_with_one_at_2_to_the_minus_1020 :
    EachWithin (logEnergies (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_at_2_to_the_minus_1020.map (↑) : List ℝ))
    [((-3270867589607909 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3270867589607909 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3270867589607909 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3270867589607909 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3270867589607909 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3270867589607909 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3270867589607909 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3270867589607909 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3270867589607909 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3270867589607909 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3270867589607909 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-6224691851144921 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-97271387240465 / 137438953472 : ℚ), (1 / 17592186044416 : ℚ))] := by
  rw [thirty_two_powers_with_one_at_2_to_the_minus_1020_eq, map_cast_times]
  exact melLogEnergies_within_at_level (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ls := log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz)
    (shift := (-1009078568443019777889074783167709494744401989607, -1009078568443019777889074783167709494744401989601)) rfl
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed rfl
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_cepstrum_of_mel_filters_thirty_two_powers_with_one_at_2_to_the_minus_1020 :
    EachWithin (cepstrum (melFilterbank 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_at_2_to_the_minus_1020.map (↑) : List ℝ))
    [((-1318892931342323 / 137438953472 : ℚ), (1 / 1099511627776 : ℚ)),
    ((-4884003119874193 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((4355869616263079 / 70368744177664 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-1772580399334509 / 35184372088832 : ℚ), (1 / 281474976710656 : ℚ)),
    ((2546751054089089 / 70368744177664 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5903712153937487 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((7257921250887669 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((3272436378453953 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-1024912229126265 / 70368744177664 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((5366685768103055 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-2696685682841123 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((269054360625017 / 17592186044416 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-4754646940221159 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ))] := by
  rw [thirty_two_powers_with_one_at_2_to_the_minus_1020_eq, map_cast_times]
  exact melCepstrum_within_at_level (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ls := log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz)
    (shift := (-1009078568443019777889074783167709494744401989607, -1009078568443019777889074783167709494744401989601)) rfl
    energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed rfl
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (fixedCosines_of_eq cepstrum_fixed_cosines_of_52_hold)
    (by decide +kernel)

/-- The integers either side of the centroid, at the scale of `Fixed.lean`, of what each of 13
mel filters of style 0 from 20 Hz to 20000 Hz passes of `thirty_two_amplitudes_and_bins_at_44100_hz`, for a
transform of 64 points at 44100 Hz. -/
def centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List FixedBounds :=
  [(-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (983462863255200480541725175823792742412531995609, 983462863255200480541725175823792742414940694499),
    (983462863255200480541725175823792742412994496544, 983462863255200480541725175823792742414478195196),
    (1966925726510400961083450351647585484826489454412, 1966925726510400961083450351647585484828455931704),
    (2309735215876113461997268705550475309811993281844, 2309735215876113461997268705550475309814614481454),
    (3665559055282384390564903087063207755484323496526, 3665559055282384390564903087063207755486949136227),
    (4457038598774423691552947040760781997134112058100, 4457038598774423691552947040760781997136812817472),
    (5677093817583424600455627832563806557330870949342, 5677093817583424600455627832563806557334696718301),
    (8130385851425800385545192836714736836166559696170, 8130385851425800385545192836714736836169197335267),
    (10728232651583568992382404827479267538220763253849, 10728232651583568992382404827479267538223485702100),
    (13729115370503853313674143932199245220522383487032, 13729115370503853313674143932199245220525567111779),
    (17714869358444401000127305668154094571299601837849, 17714869358444401000127305668154094571302859987562),
    (22413001269907656845619669755599816035833991401215, 22413001269907656845619669755599816035837135945490)]

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  melCentroid_fixed (first := 2) (last := 3) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  melCentroid_fixed (first := 2) (last := 4) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  melCentroid_fixed (first := 3) (last := 5) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  melCentroid_fixed (first := 4) (last := 7) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  melCentroid_fixed (first := 5) (last := 9) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  melCentroid_fixed (first := 7) (last := 11) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  melCentroid_fixed (first := 9) (last := 14) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  melCentroid_fixed (first := 11) (last := 18) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  melCentroid_fixed (first := 14) (last := 23) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  melCentroid_fixed (first := 18) (last := 30) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11)
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12

theorem spectral_subband_centroids_of_equal_gain_at_44100_hz :
    EachWithin (spectralSubbandCentroids 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (thirty_two_amplitudes_and_bins_at_44100_hz.map (↑) : List ℝ))
    [((-1 : ℚ), (0 : ℚ)),
    ((11025 / 16 : ℚ), (1 / 17592186044416 : ℚ)),
    ((11025 / 16 : ℚ), (1 / 17592186044416 : ℚ)),
    ((11025 / 8 : ℚ), (1 / 8796093022208 : ℚ)),
    ((7117421145378437 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((5647687957990505 / 2199023255552 : ℚ), (1 / 4398046511104 : ℚ)),
    ((858394410066939 / 274877906944 : ℚ), (1 / 4398046511104 : ℚ)),
    ((2186736996075913 / 549755813888 : ℚ), (1 / 4398046511104 : ℚ)),
    ((782927678534163 / 137438953472 : ℚ), (1 / 2199023255552 : ℚ)),
    ((2066182451403767 / 274877906944 : ℚ), (1 / 2199023255552 : ℚ)),
    ((2644131440200043 / 274877906944 : ℚ), (1 / 1099511627776 : ℚ)),
    ((6823519471667195 / 549755813888 : ℚ), (1 / 1099511627776 : ℚ)),
    ((2158293514465215 / 137438953472 : ℚ), (1 / 1099511627776 : ℚ))] :=
  spectralSubbandCentroids_within (cs := centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    centroids_of_thirty_two_amplitudes_and_bins_at_44100_hz_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

/-- The integers either side of the centroid, at the scale of `Fixed.lean`, of what each of 6
mel filters of style 1 from 0 Hz to 8000 Hz passes of `thirty_two_amplitudes_and_bins_at_16000_hz`, for a
transform of 64 points at 16000 Hz. -/
def centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz : List FixedBounds :=
  [(466349950090352113123628137631116307351700635677, 466349950090352113123628137631116307352232874643),
    (1218506984024308150194165417780409388048883503054, 1218506984024308150194165417780409388050651089315),
    (1917538433217474074877152523301139084752357208112, 1917538433217474074877152523301139084754711543696),
    (3434330501287723579528368388582398332557788231104, 3434330501287723579528368388582398332560778726083),
    (5396886632673773766681474311355528946914897751111, 5396886632673773766681474311355528946918345343929),
    (7917152413994208214217679285792763918205995312309, 7917152413994208214217679285792763918209972654745)]

theorem centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_0 :
    Fixed (melCentroid 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 0
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 3) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_1 :
    Fixed (melCentroid 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 1
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  melCentroid_fixed (first := 2) (last := 6) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_2 :
    Fixed (melCentroid 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 2
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 2 (0, 0)) :=
  melCentroid_fixed (first := 3) (last := 10) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_3 :
    Fixed (melCentroid 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 3
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 3 (0, 0)) :=
  melCentroid_fixed (first := 6) (last := 15) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_4 :
    Fixed (melCentroid 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 4
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 4 (0, 0)) :=
  melCentroid_fixed (first := 10) (last := 22) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_5 :
    Fixed (melCentroid 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 5
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 5 (0, 0)) :=
  melCentroid_fixed (first := 15) (last := 32) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed :
    ∀ n < 6, Fixed (melCentroid 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 n
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_0)
    centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_1)
    centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_2)
    centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_3)
    centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_4)
    centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_5

theorem spectral_subband_centroids_of_six_filters_at_16000_hz :
    EachWithin (spectralSubbandCentroids 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    [((5748206934032013 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((3754814540763831 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((1477217875218767 / 1099511627776 : ℚ), (1 / 8796093022208 : ℚ)),
    ((5291423961081963 / 2199023255552 : ℚ), (1 / 4398046511104 : ℚ)),
    ((4157610228931847 / 1099511627776 : ℚ), (1 / 4398046511104 : ℚ)),
    ((3049576181677827 / 549755813888 : ℚ), (1 / 2199023255552 : ℚ))] :=
  spectralSubbandCentroids_within (cs := centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl
    centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

/-- The integers either side of the centroid, at the scale of `Fixed.lean`, of what each of 2
mel filters of style 0 from 300 Hz to 8000 Hz passes of `thirty_two_amplitudes_and_bins_at_16000_hz`, for a
transform of 64 points at 16000 Hz. -/
def centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz : List FixedBounds :=
  [(2315327239090163249371944155897595324047852876026, 2315327239090163249371944155897595324048727979570),
    (6235430252268807496118897567517396518578776794009, 6235430252268807496118897567517396518579788665929)]

theorem centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_0 :
    Fixed (melCentroid 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 0
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  melCentroid_fixed (first := 2) (last := 15) points_of_2_mel_filters_from_300_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_1 :
    Fixed (melCentroid 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 1
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  melCentroid_fixed (first := 6) (last := 32) points_of_2_mel_filters_from_300_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed :
    ∀ n < 2, Fixed (melCentroid 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 n
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    (centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ below_zero
    centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_0)
    centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_1

theorem spectral_subband_centroids_of_two_filters_from_300_hz_at_16000_hz :
    EachWithin (spectralSubbandCentroids 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2
      (thirty_two_amplitudes_and_bins_at_16000_hz.map (↑) : List ℝ))
    [((7134652897310673 / 4398046511104 : ℚ), (1 / 8796093022208 : ℚ)),
    ((4803600735593021 / 1099511627776 : ℚ), (1 / 2199023255552 : ℚ))] :=
  spectralSubbandCentroids_within (cs := centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) rfl
    centroids_of_thirty_two_amplitudes_and_bins_at_16000_hz_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

theorem thirty_two_bins_with_one_amplitude_at_2_to_the_minus_1020_eq :
    thirty_two_bins_with_one_amplitude_at_2_to_the_minus_1020 = amplitudesTimes (1 / 11235582092889474423308157442431404585112356118389416079589380072358292237843810195794279832650471001320007117491962084853674360550901038905802964414967132773610493339054092829768888725077880882465817684505312860552384417646403930092119569408801702322709406917786643639996702871154982269052209770601514008576) thirty_two_bins_with_one_amplitude_above_0 :=
  by decide +kernel

/-- The integers either side of the centroid, at the scale of `Fixed.lean`, of what each of 13
mel filters of style 0 from 20 Hz to 20000 Hz passes of `thirty_two_bins_with_one_amplitude_above_0`, for a
transform of 64 points at 44100 Hz. -/
def centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List FixedBounds :=
  [(-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (-1427247692705959881058285969449495136382746624, -1427247692705959881058285969449495136382746624),
    (19669257265104009610834503516475854848273101843221, 19669257265104009610834503516475854848276351980779),
    (19669257265104009610834503516475854848273040753116, 19669257265104009610834503516475854848276413070884)]

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  melCentroid_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  melCentroid_fixed (first := 2) (last := 3) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  melCentroid_fixed (first := 2) (last := 4) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  melCentroid_fixed (first := 3) (last := 5) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  melCentroid_fixed (first := 4) (last := 7) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  melCentroid_fixed (first := 5) (last := 9) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  melCentroid_fixed (first := 7) (last := 11) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  melCentroid_fixed (first := 9) (last := 14) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  melCentroid_fixed (first := 11) (last := 18) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  melCentroid_fixed (first := 14) (last := 23) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12 :
    Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  melCentroid_fixed (first := 18) (last := 30) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melCentroid 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    (centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11)
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12

theorem spectral_subband_centroids_thirty_two_bins_with_one_amplitude_above_0 :
    EachWithin (spectralSubbandCentroids 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (thirty_two_bins_with_one_amplitude_above_0.map (↑) : List ℝ))
    [((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((55125 / 4 : ℚ), (1 / 1099511627776 : ℚ)),
    ((55125 / 4 : ℚ), (1 / 1099511627776 : ℚ))] :=
  spectralSubbandCentroids_within (cs := centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

theorem spectral_subband_centroids_thirty_two_bins_with_one_amplitude_at_2_to_the_minus_1020 :
    EachWithin (spectralSubbandCentroids 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (thirty_two_bins_with_one_amplitude_at_2_to_the_minus_1020.map (↑) : List ℝ))
    [((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((-1 : ℚ), (0 : ℚ)),
    ((55125 / 4 : ℚ), (1 / 1099511627776 : ℚ)),
    ((55125 / 4 : ℚ), (1 / 1099511627776 : ℚ))] := by
  rw [thirty_two_bins_with_one_amplitude_at_2_to_the_minus_1020_eq]
  exact spectralSubbandCentroids_within_at_level (cs := centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    centroids_of_thirty_two_bins_with_one_amplitude_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

/-- The count of the bins that each of 13 mel filters of style 0 from 20 Hz to
20000 Hz passes, for a transform of 64 points at 44100 Hz. -/
def passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List ℕ :=
  [0, 1, 1, 1, 2, 2, 3, 4, 4, 5, 7, 9, 12]

/-- The integers either side of the determinant, at the scale of `Fixed.lean`, of what each of
those filters passes of `thirty_two_complex_bins_for_the_mel_filterbank`. -/
def determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List FixedBounds :=
  [(0, 0),
    (-308, 308),
    (-7600, 7601),
    (-130828, 130828),
    (30592320892538464314280198136104833347081476, 30592320892538464314280198136104833347340401),
    (13521581383668527774335893511993196354359640, 13521581383668527774335893511993196354719674),
    (18636269496019074447481381907004217661209594, 18636269496019074447481381907004217662097147),
    (48376705731104564455508746791050848436329689, 48376705731104564455508746791050848436405350),
    (122122502859587947595222052422144410673976738, 122122502859587947595222052422144410674231558),
    (56226045223025687131910031574837237995772280, 56226045223025687131910031574837237995955818),
    (285929416078343221819507423549393281048455154, 285929416078343221819507423549393281048578000),
    (155189899528087630346641906429338064484442701, 155189899528087630346641906429338064484533064),
    (195504669628762877797234175587168451657639069, 195504669628762877797234175587168451657695213)]

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  melDeterminant_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  melDeterminant_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  melDeterminant_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  melDeterminant_fixed (first := 2) (last := 3) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  melDeterminant_fixed (first := 2) (last := 4) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  melDeterminant_fixed (first := 3) (last := 5) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  melDeterminant_fixed (first := 4) (last := 7) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  melDeterminant_fixed (first := 5) (last := 9) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  melDeterminant_fixed (first := 7) (last := 11) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  melDeterminant_fixed (first := 9) (last := 14) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  melDeterminant_fixed (first := 11) (last := 18) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  melDeterminant_fixed (first := 14) (last := 23) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  melDeterminant_fixed (first := 18) (last := 30) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12

/-- The integers either side of the logarithm of each of those determinants, taken as at least
2 to the power -52 of the largest. -/
def log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List FixedBounds :=
  [(-53737890310282867257127073047411931222807610683, -53737890310282867257127073047411931222806997480),
    (-53737890310282867257127073047411931222807610683, -53737890310282867257127073047411931222806997480),
    (-53737890310282867257127073047411931222807610683, -53737890310282867257127073047411931222806997480),
    (-53737890310282867257127073047411931222807610683, -53737890310282867257127073047411931222806997480),
    (-5484561997080107526983371265229277604197403637, -5484561997080107526983371265229277604185323802),
    (-6649855497364496321083008193471777791459261221, -6649855497364496321083008193471777791421258437),
    (-6191962146248515279047113009439794557299331101, -6191962146248515279047113009439794557231358376),
    (-4830498074588268297502979310532405026046824006, -4830498074588268297502979310532405026044591793),
    (-3508857788817112094141403369013365519924351564, -3508857788817112094141403369013365519921373476),
    (-4615894718935089503427395914052824187944614008, -4615894718935089503427395914052824187939955058),
    (-2294669173972055051017378219254192275053783762, -2294669173972055051017378219254192275053170559),
    (-3166853756654819073653046178221530764699862540, -3166853756654819073653046178221530764699031488),
    (-2837252682625932363124320451041233498193390007, -2837252682625932363124320451041233498192980135)]

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12

theorem filterbank_entropies_of_equal_gain_at_44100_hz :
    EachWithin (filterbankEntropies 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((-9000347436358745 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-9000347436358745 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-9000347436358745 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((4127549015289657 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((286130005540581 / 562949953421312 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((3011468371236719 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((5159479931228293 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((7244660635648275 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((687258040754545 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((286259765477491 / 140737488355328 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((486515491028115 / 281474976710656 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((4152133329845165 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  filterbankEntropies_within (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz)
    (ls := log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed rfl
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

/-- The count of the bins that each of 6 mel filters of style 1 from 0 Hz to
8000 Hz passes, for a transform of 64 points at 16000 Hz. -/
def passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz : List ℕ :=
  [2, 4, 7, 9, 12, 17]

/-- The integers either side of the determinant, at the scale of `Fixed.lean`, of what each of
those filters passes of `thirty_two_complex_bins_for_the_mel_filterbank`. -/
def determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz : List FixedBounds :=
  [(208925547665477493924163800728253779116071337, 208925547665477493924163800728253779116689779),
    (32977205237168285153589134499600397955053389, 32977205237168285153589134499600397955410829),
    (9464698272482602206752478316080133563309620, 9464698272482602206752478316080133563355291),
    (1946309621956278503250976401806125379532169, 1946309621956278503250976401806125379535822),
    (824076854461697233328150922938940810070802, 824076854461697233328150922938940810071930),
    (170652452761556685256941000609995889617190, 170652452761556685256941000609995889617377)]

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_0 :
    melPassed 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 0 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 0 0 ∧
      Fixed (melDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 0
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  melDeterminant_fixed (first := 1) (last := 3) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_1 :
    melPassed 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 1 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 1 0 ∧
      Fixed (melDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 1
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  melDeterminant_fixed (first := 2) (last := 6) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_2 :
    melPassed 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 2 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 2 0 ∧
      Fixed (melDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 2
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 2 (0, 0)) :=
  melDeterminant_fixed (first := 3) (last := 10) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_3 :
    melPassed 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 3 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 3 0 ∧
      Fixed (melDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 3
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 3 (0, 0)) :=
  melDeterminant_fixed (first := 6) (last := 15) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_4 :
    melPassed 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 4 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 4 0 ∧
      Fixed (melDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 4
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 4 (0, 0)) :=
  melDeterminant_fixed (first := 10) (last := 22) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_5 :
    melPassed 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 5 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 5 0 ∧
      Fixed (melDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 5
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 5 (0, 0)) :=
  melDeterminant_fixed (first := 15) (last := 32) points_of_6_mel_filters_from_0_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed :
    ∀ n < 6, melPassed 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 n =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD n 0 ∧
      Fixed (melDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 n
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_0)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_1)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_2)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_3)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_4)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_5

/-- The integers either side of the logarithm of each of those determinants, taken as at least
2 to the power -52 of the largest. -/
def log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz : List FixedBounds :=
  [(-2742492438160198302741173935668974398176849354, -2742492438160198302741173935668974398172624546),
    (-5377422015027436002895675456625226669051377223, -5377422015027436002895675456625226669035907280),
    (-7158980616942254414466546716323843679853975864, -7158980616942254414466546716323843679847088814),
    (-9416363848581894394313328075488359992744195115, -9416363848581894394313328075488359992741516332),
    (-10642978425412187606148757513985520291468654388, -10642978425412187606148757513985520291466700763),
    (-12890372235258111091905114458897524471913829126, -12890372235258111091905114458897524471912265154)]

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_0 :
    Fixed (melLogDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 0
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_1 :
    Fixed (melLogDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 1
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_2 :
    Fixed (melLogDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 2
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 2 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_3 :
    Fixed (melLogDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 3
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 3 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_4 :
    Fixed (melLogDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 4
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 4 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_5 :
    Fixed (melLogDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 5
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD 5 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed :
    ∀ n < 6, Fixed (melLogDeterminant 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 n
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_0)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_1)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_2)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_3)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_4)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_5

theorem filterbank_entropies_of_six_filters_at_16000_hz :
    EachWithin (filterbankEntropies 64 ((16000 : ℚ) : ℝ) 1 ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    [((8453771964146737 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8593172203489047 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((371445559730729 / 1125899906842624 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-8302962080644171 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-8021994182064619 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-7556759321478617 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  filterbankEntropies_within (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz)
    (ls := log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz) rfl rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed rfl
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_6_mel_filters_from_0_hz_to_8000_hz_of_style_1_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

/-- The count of the bins that each of 2 mel filters of style 0 from 300 Hz to
8000 Hz passes, for a transform of 64 points at 16000 Hz. -/
def passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz : List ℕ :=
  [13, 26]

/-- The integers either side of the determinant, at the scale of `Fixed.lean`, of what each of
those filters passes of `thirty_two_complex_bins_for_the_mel_filterbank`. -/
def determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz : List FixedBounds :=
  [(235876447009603638223502899754534340177532268, 235876447009603638223502899754534340177747471),
    (233045711037533422911026316202671840271392564, 233045711037533422911026316202671840271470327)]

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_0 :
    melPassed 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 0 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 0 0 ∧
      Fixed (melDeterminant 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 0
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  melDeterminant_fixed (first := 2) (last := 15) points_of_2_mel_filters_from_300_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_1 :
    melPassed 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 1 =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 1 0 ∧
      Fixed (melDeterminant 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 1
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  melDeterminant_fixed (first := 6) (last := 32) points_of_2_mel_filters_from_300_hz_to_8000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed :
    ∀ n < 2, melPassed 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 n =
        passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD n 0 ∧
      Fixed (melDeterminant 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 n
        (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ below_zero
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_0)
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_1

/-- The integers either side of the logarithm of each of those determinants, taken as at least
2 to the power -52 of the largest. -/
def log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz : List FixedBounds :=
  [(-2569324217155199422156695112032276903313858489, -2569324217155199422156695112032276903312556331),
    (-2586556119692368663696297229400725374721552042, -2586556119692368663696297229400725374721075794)]

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_0 :
    Fixed (melLogDeterminant 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 0
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_1 :
    Fixed (melLogDeterminant 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 1
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed :
    ∀ n < 2, Fixed (melLogDeterminant 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 n
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ below_zero
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_0)
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_1

theorem filterbank_entropies_of_two_filters_from_300_hz_at_16000_hz :
    EachWithin (filterbankEntropies 64 ((16000 : ℚ) : ℝ) 0 ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2
      (thirty_two_complex_bins_for_the_mel_filterbank.map (↑) : List ℝ))
    [((1090872905412721 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((8699796094833465 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  filterbankEntropies_within (cs := passed_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) (ds := determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz)
    (ls := log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz) rfl rfl
    determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed rfl
    log_determinants_of_thirty_two_complex_bins_for_the_mel_filterbank_through_2_mel_filters_from_300_hz_to_8000_hz_of_style_0_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

theorem thirty_two_complex_bins_with_two_parts_at_2_to_the_minus_507_eq :
    thirty_two_complex_bins_with_two_parts_at_2_to_the_minus_507 = thirty_two_complex_bins_with_two_parts_above_0.map (1 / 418993997810706159361688281193932691483730181893512293053861295116305125939798343025058571817715732115313495568327689089179808837873330310826051531440128 * ·) :=
  by decide +kernel

/-- The count of the bins that each of 13 mel filters of style 0 from 20 Hz to
20000 Hz passes, for a transform of 64 points at 44100 Hz. -/
def passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List ℕ :=
  [0, 1, 1, 1, 2, 2, 3, 4, 4, 5, 7, 9, 12]

/-- The integers either side of the determinant, at the scale of `Fixed.lean`, of what each of
those filters passes of `thirty_two_complex_bins_with_two_parts_above_0`. -/
def determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List FixedBounds :=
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
    (489037477141210428220969322006859889565930, 489037477141210428220969322006859889566116),
    (1056673788077046610573933331924529271735562, 1056673788077046610573933331924529271735899)]

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  melDeterminant_fixed (first := 1) (last := 1) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  melDeterminant_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  melDeterminant_fixed (first := 1) (last := 2) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  melDeterminant_fixed (first := 2) (last := 3) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  melDeterminant_fixed (first := 2) (last := 4) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  melDeterminant_fixed (first := 3) (last := 5) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  melDeterminant_fixed (first := 4) (last := 7) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  melDeterminant_fixed (first := 5) (last := 9) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  melDeterminant_fixed (first := 7) (last := 11) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  melDeterminant_fixed (first := 9) (last := 14) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  melDeterminant_fixed (first := 11) (last := 18) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  melDeterminant_fixed (first := 14) (last := 23) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12 :
    melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12 =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  melDeterminant_fixed (first := 18) (last := 30) points_of_13_mel_filters_from_20_hz_to_20000_hz (by decide +kernel)
    (by decide +kernel)

theorem determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, melPassed 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n =
        passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n 0 ∧
      Fixed (melDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
        (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
      (determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11)
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12

/-- The integers either side of the logarithm of each of those determinants, taken as at least
2 to the power -52 of the largest. -/
def log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz : List FixedBounds :=
  [(-61731360776871404971086605636787854301464076126, -61731360776871404971086605636787854301463620937),
    (-61731360776871404971086605636787854301464076126, -61731360776871404971086605636787854301463620937),
    (-61731360776871404971086605636787854301464076126, -61731360776871404971086605636787854301463620937),
    (-61731360776871404971086605636787854301464076126, -61731360776871404971086605636787854301463620937),
    (-61731360776871404971086605636787854301464076126, -61731360776871404971086605636787854301463620937),
    (-61731360776871404971086605636787854301464076126, -61731360776871404971086605636787854301463620937),
    (-61731360776871404971086605636787854301464076126, -61731360776871404971086605636787854301463620937),
    (-61731360776871404971086605636787854301464076126, -61731360776871404971086605636787854301463620937),
    (-61731360776871404971086605636787854301464076126, -61731360776871404971086605636787854301463620937),
    (-61731360776871404971086605636787854301464076126, -61731360776871404971086605636787854301463620937),
    (-61731360776871404971086605636787854301464076126, -61731360776871404971086605636787854301463620937),
    (-11387751479710213043710856819026460731099648073, -11387751479710213043710856819026460731099105233),
    (-10288139640560592764976910808630115353710249205, -10288139640560592764976910808630115353709794017)]

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12 :
    Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  melLogDeterminant_fixed_at (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (melLogDeterminant 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    (log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_0)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_1)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_2)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_3)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_4)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_5)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_6)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_7)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_8)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_9)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_10)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_11)
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_12

theorem filterbank_entropies_thirty_two_complex_bins_with_two_parts_above_0 :
    EachWithin (filterbankEntropies 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (thirty_two_complex_bins_with_two_parts_above_0.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((-82631105651495 / 4398046511104 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-82631105651495 / 4398046511104 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-82631105651495 / 4398046511104 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-82631105651495 / 4398046511104 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-82631105651495 / 4398046511104 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-82631105651495 / 4398046511104 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-82631105651495 / 4398046511104 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-82631105651495 / 4398046511104 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-82631105651495 / 4398046511104 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-82631105651495 / 4398046511104 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-2593020891313913 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((-862790050245301 / 1125899906842624 : ℚ), (1 / 18014398509481984 : ℚ))] :=
  filterbankEntropies_within (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz)
    (ls := log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) rfl rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed rfl
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_entropies_thirty_two_complex_bins_with_two_parts_at_2_to_the_minus_507 :
    EachWithin (filterbankEntropies 64 ((44100 : ℚ) : ℝ) 0 ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13
      (thirty_two_complex_bins_with_two_parts_at_2_to_the_minus_507.map (↑) : List ℝ))
    [((0 : ℚ), (0 : ℚ)),
    ((-1586901777171371 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1586901777171371 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1586901777171371 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1586901777171371 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1586901777171371 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1586901777171371 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1586901777171371 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1586901777171371 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1586901777171371 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1586901777171371 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-6192473885239189 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1547271361162509 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ))] := by
  rw [thirty_two_complex_bins_with_two_parts_at_2_to_the_minus_507_eq, map_cast_times]
  exact filterbankEntropies_within_at_level (cs := passed_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (ds := determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz)
    (ls := log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz) (shift := (-501571406079030419009569524574537954740599812481, -501571406079030419009569524574537954740599812477)) rfl rfl
    determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed rfl
    log_determinants_of_thirty_two_complex_bins_with_two_parts_above_0_through_13_mel_filters_from_20_hz_to_20000_hz_of_style_0_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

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
gammatone filters from 20 Hz to 20000 Hz passes of `thirty_two_powers_for_the_mel_filterbank`, for a transform of
64 points at 44100 Hz. -/
def energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz : List FixedBounds :=
  [(231976227053902504166183527877329606259292707, 231976227053902504166183527877329606259292822),
    (64802941035659849549220473854046671720807, 64802941035659849549220473854046671721013),
    (3355160340511481520653561743244552252646, 3355160340511481520653561743244552252740),
    (6795400892613145714302835995726253704828434, 6795400892613145714302835995726253704835796),
    (85514680127422112565618330038029969231528540, 85514680127422112565618330038029969231601247),
    (3013471202504127745340030567114612772859462420, 3013471202504127745340030567114612772860387929),
    (2632684416305207717802834261545412072661156998, 2632684416305207717802834261545412072661564132),
    (417665095710766077641322526371340297257223554, 417665095710766077641322526371340297257333710),
    (2141959754367473541061714999445193277693852387, 2141959754367473541061714999445193277694224594),
    (1099908021618135351407206328024308553856827558, 1099908021618135351407206328024308553856936056),
    (2933469144681767452300185660564576450284423126, 2933469144681767452300185660564576450284606484),
    (7540353953536263710178200540766269879870391542, 7540353953536263710178200540766269879870537124),
    (10383506534695956817344957429586716067458097761, 10383506534695956817344957429586716067458268974)]

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_0 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_1 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_2 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_3 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_4 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_5 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_6 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_7 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_8 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_9 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_10 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_11 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_12 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_0)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_1)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_2)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_3)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_4)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_5)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_6)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_7)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_8)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_9)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_10)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_11)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_12

/-- The integers either side of each log energy of `thirty_two_powers_for_the_mel_filterbank` through the same filters. -/
def log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz : List FixedBounds :=
  [(-2593121062609026321031537161493327960374014728, -2593121062609026321031537161493327960374014018),
    (-14272344861751006657133539371475493750743417284, -14272344861751006657133539371475493750738880249),
    (-18498213230653254121342618641588940552476799982, -18498213230653254121342618641588940552436813431),
    (-7631860407095332389220689491709442902500307106, -7631860407095332389220689491709442902498760852),
    (-4017438384901074209976462179873242792354055181, -4017438384901074209976462179873242792352841693),
    (1066646053641530347785573886470718206547788479, 1066646053641530347785573886470718206548226823),
    (873841130318803071006833743283925602118346001, 873841130318803071006833743283925602118566722),
    (-1753835181543844436068204924452031444535378252, -1753835181543844436068204924452031444535001824),
    (579424432573270429200190545045166691095388894, 579424432573270429200190545045166691095636908),
    (-371828480933646047682466996303882614227195310, -371828480933646047682466996303882614227054519),
    (1028243233185852135627278927347361671412278113, 1028243233185852135627278927347361671412367327),
    (2375684077981415220783840445703817248282974790, 2375684077981415220783840445703817248283002349),
    (2832331281875402789489805952903133890176601808, 2832331281875402789489805952903133890176625345)]

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_0 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_1 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_2 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_3 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_4 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_5 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_6 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_7 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_8 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_9 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_10 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_11 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_12 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_0)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_1)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_2)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_3)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_4)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_5)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_6)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_7)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_8)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_9)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_10)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_11)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_12

theorem log_filterbank_energies_of_gammatone_filters_at_44100_hz :
    EachWithin (logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((-4091223657594857 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((-2814723721816839 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-1824064654263053 / 140737488355328 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-752559538657703 / 140737488355328 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-3169200080982701 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1682870742852155 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((5514712840661145 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-5534128035684539 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1828341129547685 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((-1173283808225079 / 4503599627370496 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((3244563550873485 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((468521073068891 / 281474976710656 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((2234315418906019 / 1125899906842624 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  gammatoneLogEnergies_within (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_gammatone_filters_at_44100_hz :
    EachWithin (energies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((365993952926993 / 2251799813685248 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((1675116764409839 / 36893488147419103232 : ℚ), (1 / 295147905179352825856 : ℚ)),
    ((346915448209739 / 147573952589676412928 : ℚ), (1 / 4722366482869645213696 : ℚ)),
    ((5489281125874153 / 1152921504606846976 : ℚ), (1 / 2305843009213693952 : ℚ)),
    ((8634776060800445 / 144115188075855872 : ℚ), (1 / 288230376151711744 : ℚ)),
    ((2377209620664857 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((8307287247231109 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((5271674647705847 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6758833243109205 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((1735348875187069 / 2251799813685248 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4628198249823133 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((1487072611368363 / 281474976710656 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((255973198885267 / 35184372088832 : ℚ), (1 / 2251799813685248 : ℚ))] :=
  gammatoneEnergies_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

/-- Two rationals either side of the root that each centre of 6 gammatone filters from
0 Hz to 8000 Hz is 100000 / 437 times one less than. -/
private def roots_of_6_gammatone_filters_from_0_hz_to_8000_hz : List (ℚ × ℚ) :=
  [((1 : ℚ), (1 : ℚ)),
      ((4094434540738464867283839981456966181761 / 2000000000000000000000000000000000000000 : ℚ), (10236086351846162168209599953642415454403 / 5000000000000000000000000000000000000000 : ℚ)),
      ((20955492760490254648640338960041578892277 / 5000000000000000000000000000000000000000 : ℚ), (8382197104196101859456135584016631556911 / 2000000000000000000000000000000000000000 : ℚ)),
      ((21450223344186535286757868326441345759369 / 2500000000000000000000000000000000000000 : ℚ), (85800893376746141147031473305765383037477 / 10000000000000000000000000000000000000000 : ℚ)),
      ((35130614146796757846441462677016634700759 / 2000000000000000000000000000000000000000 : ℚ), (43913267683495947308051828346270793375949 / 2500000000000000000000000000000000000000 : ℚ)),
      ((899 / 25 : ℚ), (899 / 25 : ℚ))]

private theorem centres_of_6_gammatone_filters_from_0_hz_to_8000_hz :
    ∀ i < 6, FixedNat (gammatoneCentre ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) (6 - 1) i)
      (centreNat roots_of_6_gammatone_filters_from_0_hz_to_8000_hz i) :=
  fixedNat_gammatoneCentres (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 6
gammatone filters from 0 Hz to 8000 Hz passes of `thirty_two_powers_for_the_mel_filterbank`, for a transform of
64 points at 16000 Hz. -/
def energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz : List FixedBounds :=
  [(1284522978596548991279671166892149902694439456, 1284522978596548991279671166892149902694439546),
    (4628207149148873744005460471509341328649522267, 4628207149148873744005460471509341328652771056),
    (2739429725786121685669636968744618880046592251, 2739429725786121685669636968744618880047473311),
    (4066951427808880317615806332986469440912605248, 4066951427808880317615806332986469440912972428),
    (7466169016969457787488906984386911978454831102, 7466169016969457787488906984386911978455450533),
    (4237606640424915723954418001621848253848338676, 4237606640424915723954418001621848253848342819)]

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_0 :
    Fixed (gammatoneEnergy 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 0
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_6_gammatone_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_1 :
    Fixed (gammatoneEnergy 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 1
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_6_gammatone_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_2 :
    Fixed (gammatoneEnergy 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 2
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 2 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_6_gammatone_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_3 :
    Fixed (gammatoneEnergy 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 3
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 3 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_6_gammatone_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_4 :
    Fixed (gammatoneEnergy 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 4
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 4 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_6_gammatone_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_5 :
    Fixed (gammatoneEnergy 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 5
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 5 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_6_gammatone_filters_from_0_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed :
    ∀ n < 6, Fixed (gammatoneEnergy 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6 n
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_0)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_1)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_2)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_3)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_4)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_5

/-- The integers either side of each log energy of `thirty_two_powers_for_the_mel_filterbank` through the same filters. -/
def log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz : List FixedBounds :=
  [(-150375491584738398448508762964285721084309117, -150375491584738398448508762964285721084309014),
    (1679045112789001623796884924777872496844221788, 1679045112789001623796884924777872496845223654),
    (930568164887483461176218734761152976814913114, 930568164887483461176218734761152976815372150),
    (1494536404985048091142240676158425623776212360, 1494536404985048091142240676158425623776341220),
    (2361572728899255745437925823949537186601733743, 2361572728899255745437925823949537186601852157),
    (1553203356340658987033937606122477357247765795, 1553203356340658987033937606122477357247767193)]

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_0 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_1 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_2 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 2 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_3 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 3 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_4 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 4 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_5 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD 5 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed :
    ∀ n < 6, Fixed ((logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_0)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_1)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_2)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_3)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_4)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_5

theorem log_filterbank_energies_of_gammatone_filters_of_six_filters_at_16000_hz :
    EachWithin (logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((-949002771316731 / 9007199254740992 : ℚ), (1 / 144115188075855872 : ℚ)),
    ((5298132190326591 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((183522211230749 / 281474976710656 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((4715925365289047 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((931476200332361 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((612630702837603 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  gammatoneLogEnergies_within (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz) rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_gammatone_filters_of_six_filters_at_16000_hz :
    EachWithin (energies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((31665936239777 / 35184372088832 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((3651011681227939 / 1125899906842624 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((540257253318247 / 281474976710656 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((100258093275975 / 35184372088832 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((2944884424629799 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((6685764420672339 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ))] :=
  gammatoneEnergies_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

/-- Two rationals either side of the root that each centre of 2 gammatone filters from
300 Hz to 8000 Hz is 100000 / 437 times one less than. -/
private def roots_of_2_gammatone_filters_from_300_hz_to_8000_hz : List (ℚ × ℚ) :=
  [((2311 / 1000 : ℚ), (2311 / 1000 : ℚ)),
      ((899 / 25 : ℚ), (899 / 25 : ℚ))]

private theorem centres_of_2_gammatone_filters_from_300_hz_to_8000_hz :
    ∀ i < 2, FixedNat (gammatoneCentre ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) (2 - 1) i)
      (centreNat roots_of_2_gammatone_filters_from_300_hz_to_8000_hz i) :=
  fixedNat_gammatoneCentres (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel) (by decide +kernel)

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 2
gammatone filters from 300 Hz to 8000 Hz passes of `thirty_two_powers_for_the_mel_filterbank`, for a transform of
64 points at 16000 Hz. -/
def energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz : List FixedBounds :=
  [(593309849574893817719229811235805907623764814, 593309849574893817719229811235805907623765154),
    (4237606640424915723954418001621848253848338676, 4237606640424915723954418001621848253848342819)]

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_0 :
    Fixed (gammatoneEnergy 64 ((16000 : ℚ) : ℝ) ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 0
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_2_gammatone_filters_from_300_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_1 :
    Fixed (gammatoneEnergy 64 ((16000 : ℚ) : ℝ) ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 1
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_2_gammatone_filters_from_300_hz_to_8000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_fixed :
    ∀ n < 2, Fixed (gammatoneEnergy 64 ((16000 : ℚ) : ℝ) ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2 n
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ below_zero
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_0)
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_1

/-- The integers either side of each log energy of `thirty_two_powers_for_the_mel_filterbank` through the same filters. -/
def log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz : List FixedBounds :=
  [(-1252818619476954558475201073108486556231687402, -1252818619476954558475201073108486556231686582),
    (1553203356340658987033937606122477357247765795, 1553203356340658987033937606122477357247767193)]

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_0 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz.getD 0 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_1 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz.getD 1 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz) rfl energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_fixed :
    ∀ n < 2, Fixed ((logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz.getD n (0, 0)) :=
  below_succ (below_succ below_zero
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_0)
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_1

theorem log_filterbank_energies_of_gammatone_filters_of_two_filters_from_300_hz_at_16000_hz :
    EachWithin (logEnergies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((-3953198520953315 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((612630702837603 / 562949953421312 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  gammatoneLogEnergies_within (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz) rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

theorem filterbank_energies_of_gammatone_filters_of_two_filters_from_300_hz_at_16000_hz :
    EachWithin (energies (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((7488623120195089 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((6685764420672339 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ))] :=
  gammatoneEnergies_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_fixed
    (by decide +kernel)

theorem filterbank_cepstrum_of_gammatone_filters_at_44100_hz :
    EachWithin (cepstrum (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((-7964038235898835 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-8538947122949081 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-4817995099419593 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((6705780351781295 / 18014398509481984 : ℚ), (1 / 36028797018963968 : ℚ)),
    ((4206208800601491 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((8624607565117447 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((6089511917291793 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((6696995068707837 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((4879166027504183 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((146402464705411 / 35184372088832 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-4371423197053111 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((-2525559204168447 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-7503188302859611 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ))] :=
  gammatoneCepstrum_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed
    (fixedCosines_of_eq cepstrum_fixed_cosines_of_52_hold)
    (by decide +kernel)

theorem filterbank_cepstrum_of_gammatone_filters_of_six_filters_at_16000_hz :
    EachWithin (cepstrum (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((0 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 6)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((3103595846876121 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-7175846192918881 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((-2793569761789707 / 4503599627370496 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((-63741239689853 / 281474976710656 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-3355264650986867 / 2251799813685248 : ℚ), (1 / 9007199254740992 : ℚ)),
    ((-3174693299271685 / 9007199254740992 : ℚ), (1 / 36028797018963968 : ℚ))] :=
  gammatoneCepstrum_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz) (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_6_gammatone_filters_from_0_hz_to_8000_hz_at_64_points_and_16000_hz_fixed
    (fixedCosines_of_eq cepstrum_fixed_cosines_of_24_hold)
    (by decide +kernel)

theorem filterbank_cepstrum_of_gammatone_filters_of_two_filters_from_300_hz_at_16000_hz :
    EachWithin (cepstrum (gammatoneFilterbank 64 ((16000 : ℚ) : ℝ) ((300 : ℚ) : ℝ) ((8000 : ℚ) : ℝ) 2)
      (thirty_two_powers_for_the_mel_filterbank.map (↑) : List ℝ))
    [((3791388406990037 / 18014398509481984 : ℚ), (1 / 72057594037927936 : ℚ)),
    ((-6260896076259117 / 4503599627370496 : ℚ), (1 / 9007199254740992 : ℚ))] :=
  gammatoneCepstrum_within (bounds := energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz) (ls := log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz) rfl
    energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_fixed rfl
    log_energies_of_thirty_two_powers_for_the_mel_filterbank_through_2_gammatone_filters_from_300_hz_to_8000_hz_at_64_points_and_16000_hz_fixed
    (fixedCosines_of_eq cepstrum_fixed_cosines_of_8_hold)
    (by decide +kernel)

theorem thirty_two_powers_with_one_at_2_to_the_minus_950_eq :
    thirty_two_powers_with_one_at_2_to_the_minus_950 = thirty_two_powers_with_one_above_0.map (1 / 9516908214257811601907599988159363584840065290620124537956939899622020205826587990689077212775400643774711832257235027522909345571487396529861315719055325605011013378863743193233193022939505515969530853007049198118833591724018432564205433218231411731277088674906521042072098232413978624 * ·) :=
  by decide +kernel

/-- The integers either side of the energy, at the scale of `Fixed.lean`, that each of 13
gammatone filters from 20 Hz to 20000 Hz passes of `thirty_two_powers_with_one_above_0`, for a transform of
64 points at 44100 Hz. -/
def energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz : List FixedBounds :=
  [(349392137563818493045999, 349392137563818493046000),
    (6992040057057375418309905, 6992040057057375418309906),
    (144094267222945069430581241, 144094267222945069430581242),
    (3101221533490582422480845873, 3101221533490582422480845874),
    (71215559513188573671493640488, 71215559513188573671493640489),
    (1804662264462227299960030889995, 1804662264462227299960030889996),
    (53319774104074345242785407692408, 53319774104074345242785407692409),
    (2020777741309938350047162812988924, 2020777741309938350047162812988925),
    (117869109760847535634062136846111862, 117869109760847535634062136846111863),
    (15892425694049082459531254584857057886, 15892425694049082459531254584857057887),
    (16645385172479363607871552985797832884558, 16645385172479363607871552985797832884560),
    (1426926961103711895936748544774900838887959641, 1426926961103711895936748544774900838887960920),
    (236707204872389397409905069569858787550046, 236707204872389397409905069569858787550058)]

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_0 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 0
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_1 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 1
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_2 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 2
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_3 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 3
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_4 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 4
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_5 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 5
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_6 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 6
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_7 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 7
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_8 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 8
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_9 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 9
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_10 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 10
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_11 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 11
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_12 :
    Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 12
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  fixed_eq (gammatoneEnergy_fixed centres_of_13_gammatone_filters_from_20_hz_to_20000_hz (by decide +kernel))
    (by decide +kernel)

theorem energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed (gammatoneEnergy 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13 n
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    (energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_0)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_1)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_2)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_3)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_4)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_5)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_6)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_7)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_8)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_9)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_10)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_11)
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_12

/-- The integers either side of each log energy of `thirty_two_powers_with_one_above_0` through the same filters. -/
def log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz : List FixedBounds :=
  [(-51443541903955919093793803597924663915873794309, -51443541903955919093793803597924663915873793027),
    (-51443541903955919093793803597924663915873794309, -51443541903955919093793803597924663915873793027),
    (-51443541903955919093793803597924663915873794309, -51443541903955919093793803597924663915873793027),
    (-51443541903955919093793803597924663915873794309, -51443541903955919093793803597924663915873793027),
    (-51443541903955919093793803597924663915873794309, -51443541903955919093793803597924663915873793027),
    (-48960520123773860683749919622207125938260907851, -48960520123773860683749919622206335071337599477),
    (-44127953926466152204249914202945686358753699381, -44127953926466152204249914202945659591054160365),
    (-38940007788521882191287789426357259904341437251, -38940007788521882191287789426357259198055108214),
    (-33136686918279591724301489659919717305155819559, -33136686918279591724301489659919717293047068625),
    (-26137431215623456486171672991705986084891781011, -26137431215623456486171672991705986084801974221),
    (-16212285584008784051569504029237477331665513451, -16212285584008784051569504029237477331665341959),
    (-320767645106887684108769766924968119967388, -320767645106887684108769766924968119966106),
    (-12423384059763092233303827011062419102510131738, -12423384059763092233303827011062419102510059381)]

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_0 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 0 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 0 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_1 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 1 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 1 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_2 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 2 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 2 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_3 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 3 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 3 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_4 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 4 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 4 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_5 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 5 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 5 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_6 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 6 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 6 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_7 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 7 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 7 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_8 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 8 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 8 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_9 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 9 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 9 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_10 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 10 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 10 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_11 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 11 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 11 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_12 :
    Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD 12 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD 12 (0, 0)) :=
  gammatoneLogEnergies_fixed_at (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed (by decide +kernel) (by decide +kernel)

theorem log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed :
    ∀ n < 13, Fixed ((logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ)).getD n 0)
    (log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz.getD n (0, 0)) :=
  below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ (below_succ below_zero
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_0)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_1)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_2)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_3)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_4)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_5)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_6)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_7)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_8)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_9)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_10)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_11)
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_12

theorem log_filterbank_energies_of_gammatone_filters_thirty_two_powers_with_one_above_0 :
    EachWithin (logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    [((-5072724879266215 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5072724879266215 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5072724879266215 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5072724879266215 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-5072724879266215 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-4827880028116477 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-4351352209997899 / 140737488355328 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-959945306042707 / 35184372088832 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-6535059209594825 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-5154699412227163 / 281474976710656 : ℚ), (1 / 562949953421312 : ℚ)),
    ((-6394619140751365 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-8291649286459611 / 36893488147419103232 : ℚ), (1 / 73786976294838206464 : ℚ)),
    ((-4900160997646501 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ))] :=
  gammatoneLogEnergies_within (ls := log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_cepstrum_of_gammatone_filters_thirty_two_powers_with_one_above_0 :
    EachWithin (cepstrum (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_above_0.map (↑) : List ℝ))
    [((-5881405479282325 / 17592186044416 : ℚ), (1 / 35184372088832 : ℚ)),
    ((-7075954154592693 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((5408624117314975 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-4981830000509079 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-5383719051388827 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8557394250345615 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((-5358439124252537 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((2906810682517857 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-5060498283603255 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((1221379964164281 / 140737488355328 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-4017912397339555 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5163372526656589 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-5510176477781235 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ))] :=
  gammatoneCepstrum_within (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) (ls := log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) rfl
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed rfl
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed
    (fixedCosines_of_eq cepstrum_fixed_cosines_of_52_hold)
    (by decide +kernel)

theorem log_filterbank_energies_of_gammatone_filters_thirty_two_powers_with_one_at_2_to_the_minus_950 :
    EachWithin (logEnergies (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_at_2_to_the_minus_950.map (↑) : List ℝ))
    [((-3054591514663149 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3054591514663149 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3054591514663149 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3054591514663149 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-3054591514663149 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-6093880226129439 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1516024309374257 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-1508031012720709 / 2199023255552 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-2998179162335999 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-2976611040502129 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-5892053648446399 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-5792139701255401 / 8796093022208 : ℚ), (1 / 17592186044416 : ℚ)),
    ((-2934351369980193 / 4398046511104 : ℚ), (1 / 17592186044416 : ℚ))] := by
  rw [thirty_two_powers_with_one_at_2_to_the_minus_950_eq, map_cast_times]
  exact gammatoneLogEnergies_within_at_level (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) (ls := log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz)
    (shift := (-939828078451832146073157886283651000007041068751, -939828078451832146073157886283651000007041068746)) rfl
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed rfl
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed
    (by decide +kernel)

theorem filterbank_cepstrum_of_gammatone_filters_thirty_two_powers_with_one_at_2_to_the_minus_950 :
    EachWithin (cepstrum (gammatoneFilterbank 64 ((44100 : ℚ) : ℝ) ((20 : ℚ) : ℝ) ((20000 : ℚ) : ℝ) 13)
      (thirty_two_powers_with_one_at_2_to_the_minus_950.map (↑) : List ℝ))
    [((-305619113892497 / 34359738368 : ℚ), (1 / 1099511627776 : ℚ)),
    ((-7075954154592693 / 70368744177664 : ℚ), (1 / 140737488355328 : ℚ)),
    ((5408624117314975 / 140737488355328 : ℚ), (1 / 281474976710656 : ℚ)),
    ((-4981830000509079 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-5383719051388827 / 9007199254740992 : ℚ), (1 / 18014398509481984 : ℚ)),
    ((8557394250345615 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ)),
    ((-5358439124252537 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((2906810682517857 / 281474976710656 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-5060498283603255 / 562949953421312 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((1221379964164281 / 140737488355328 : ℚ), (1 / 1125899906842624 : ℚ)),
    ((-4017912397339555 / 562949953421312 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((5163372526656589 / 1125899906842624 : ℚ), (1 / 2251799813685248 : ℚ)),
    ((-5510176477781235 / 2251799813685248 : ℚ), (1 / 4503599627370496 : ℚ))] := by
  rw [thirty_two_powers_with_one_at_2_to_the_minus_950_eq, map_cast_times]
  exact gammatoneCepstrum_within_at_level (bounds := energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz) (ls := log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz)
    (shift := (-939828078451832146073157886283651000007041068751, -939828078451832146073157886283651000007041068746)) rfl
    energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed rfl
    log_energies_of_thirty_two_powers_with_one_above_0_through_13_gammatone_filters_from_20_hz_to_20000_hz_at_64_points_and_44100_hz_fixed
    (fixedCosines_of_eq cepstrum_fixed_cosines_of_52_hold)
    (by decide +kernel)

end XtractSpec.Records
