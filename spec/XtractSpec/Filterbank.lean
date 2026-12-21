/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Dct
import XtractSpec.Fixed
import XtractSpec.FixedLogarithm
import XtractSpec.Fractal
import XtractSpec.Interval
import XtractSpec.LogarithmBounds
import XtractSpec.SpectralMoments

/-!
# The mel and the gammatone filterbank and the features on them

The definition in `src/features.json` of `filterbank_energies`: the energy
that each filter of a filterbank passes of a power spectrum, the sum of its
gain at each bin times the power of the bin, with the filterbank as
`xtract_init_mel_filterbank()` builds it for a transform size, a sample rate,
a style, the lowest and the highest frequency and the count of the filters, or
as `xtract_init_gammatone_filterbank()` builds it. A record gives the numbers
that its filterbank is built for, and the theorems here are about the
filterbank and the energies together.

The definition of `mel_spectrogram`: the logarithm of each of those energies
through the mel filterbank, each energy taken as at least 2 to the power -52
of the largest. The library gives no result for a spectrum whose largest
energy is not above 0.

The definition of `mfcc`: the cosine transform of those log energies, and 0
for each where no energy is above 0, where the library gives no result. The
transform of values that are each between two rationals is in `Dct.lean`.

The definition of `spectral_subband_centroids`: for each filter, the sum of
each frequency of a spectrum of amplitudes then frequencies times the gain and
the amplitude, over the sum of the gain times the amplitude, and 0 where that
sum is 0.

The definition of `mmbses`: for each filter, the logarithm of 2πe and half the
logarithm of the determinant of the covariance of the real and the imaginary
parts of the bins that it passes of a complex spectrum, each times the gain,
taken as at least 2 to the power -52 of the largest; 0 for a filter that
passes no bin, and for every filter where no determinant is above 0, where the
library gives no result. The kernel decides from the bounds of the gains which
bins a filter passes.

The definition of `gammatone_spectrogram` is that of `mel_spectrogram` with
the filterbank that `xtract_init_gammatone_filterbank()` builds: fourth-order
gammatone filters centred on points equally spaced on the ERB-rate scale
`ln(1 + 4.37 f / 1000)` from the lowest to the highest frequency. Centre `i` of
`s + 1` is 1000 / 4.37 times one less than the `s`-th root of
`a ^ (s - i) * b ^ i`, for `a` and `b` one more than 4.37 / 1000 times the
lowest and the highest frequency, and a certificate places it as it does a
point of the mel scale. A gain is never 0. The definition of `gfcc` is that of
`mfcc` on the gammatone filterbank.

The filters are triangles on points equally spaced on the mel scale. A point
is 700 times one less than the exponential of a mel over 1127, and a mel is
1127 times the logarithm of one more than a frequency over 700, so the
exponential cancels the logarithms: point `i` of `s + 1` points from `l` to
`h` is 700 times one less than the `s`-th root of `a ^ (s - i) * b ^ i`, for
`a` and `b` one more than `l` and `h` over 700. A certificate gives two
rationals for each root, whose `s`-th powers the kernel compares with that
product.

Each gain is between two natural numbers at the scale of `Fixed.lean`, and so
is what a filter passes of the values above 0 and of the opposites of those
below, whose difference is the energy. A theorem is about one filter: one for
its energy, its centroid or its determinant, and one for the logarithm of its
energy or of its determinant, between two integers at the scale. A filter of
the mel filterbank takes the gains from the first bin to the last that a
certificate leaves inside the triangle, and one of the gammatone filterbank
takes every bin. The logarithm of a number between two rationals above 0 is
between the bounds of the logarithms of the two that `LogarithmBounds.lean`
has the kernel compute. The cosine transform of log energies between integers
is in `Dct.lean`.
-/

namespace XtractSpec

/-! ## A filterbank -/

section Field

variable {α : Type*} [Field α]

/-- The energy that each filter passes: the sum of its gain at each bin times the power of
the bin. -/
def energies (gains : List (List α)) (ps : List α) : List α :=
  gains.map fun g => (List.zipWith (· * ·) g ps).sum

/-- The energy that a filter passes: the sum of its gain at each bin times the power of the
bin. -/
def filterEnergy (g ps : List α) : α := (List.zipWith (· * ·) g ps).sum

end Field

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The gain at `f` of a filter that rises from 0 at `lower` to `height` at `centre` and falls
to 0 at `upper`, and is 0 outside. -/
def triangleGain (lower centre upper height f : α) : α :=
  height * max 0 (min ((f - lower) / (centre - lower)) ((upper - f) / (upper - centre)))

/-- `count` triangles, filter `n` from `point n` through `point (n + 1)` to `point (n + 2)`,
each with a gain at each of the `size / 2` bins of a transform of `size` points at the sample
rate `rate`. The height is 1 for style 0, equal gain, and for style 1, equal area, the base
of the first filter over that of the filter. -/
def triangles (point : ℕ → α) (style size : ℕ) (rate : α) (count : ℕ) : List (List α) :=
  (List.range count).map fun n =>
    (List.range (size / 2)).map fun (k : ℕ) =>
      triangleGain (point n) (point (n + 1)) (point (n + 2))
        (if style = 1 then (point 2 - point 0) / (point (n + 2) - point n) else 1)
        ((k : α) * rate / (size : α))

/-- Filter `n` of `triangles`: its gain at each bin. -/
def triangleRow (point : ℕ → α) (style size : ℕ) (rate : α) (n : ℕ) : List α :=
  (List.range (size / 2)).map fun (k : ℕ) =>
    triangleGain (point n) (point (n + 1)) (point (n + 2))
      (if style = 1 then (point 2 - point 0) / (point (n + 2) - point n) else 1)
      ((k : α) * rate / (size : α))

theorem triangles_eq_map (point : ℕ → α) (style size : ℕ) (rate : α) (count : ℕ) :
    triangles point style size rate count =
      (List.range count).map (triangleRow point style size rate) :=
  rfl

end Ordered

/-- The logarithm of each energy, taken as at least 2 to the power -52 of the largest. -/
noncomputable def logEnergies (gains : List (List ℝ)) (ps : List ℝ) : List ℝ :=
  (energies gains ps).map fun e => Real.log (max e ((energies gains ps).foldr max 0 / 2 ^ 52))

/-- The log energies are the logarithms of the energies where each energy is at least 2 to the
power -52 of the largest. -/
theorem logEnergies_of_above_floor (gains : List (List ℝ)) (ps : List ℝ)
    (h : ∀ e ∈ energies gains ps, (energies gains ps).foldr max 0 / 2 ^ 52 ≤ e) :
    logEnergies gains ps = (energies gains ps).map Real.log := by
  unfold logEnergies
  exact List.map_congr_left fun e he => by rw [max_eq_left (h e he)]

/-! ## The mel filterbank -/

/-- A frequency in hertz on the mel scale. -/
noncomputable def melOfHertz (f : ℝ) : ℝ := 1127 * Real.log (1 + f / 700)

/-- A mel in hertz. -/
noncomputable def hertzOfMel (m : ℝ) : ℝ := 700 * (Real.exp (m / 1127) - 1)

/-- Point `i` of the points from `low` to `high` equally spaced on the mel scale, `steps`
steps apart. -/
noncomputable def melPoint (low high : ℝ) (steps i : ℕ) : ℝ :=
  hertzOfMel (melOfHertz low + i * ((melOfHertz high - melOfHertz low) / steps))

/-- The filterbank that `xtract_init_mel_filterbank()` builds: `count` triangles on `count + 2`
points equally spaced on the mel scale from `low` to `high`. -/
noncomputable def melFilterbank (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count : ℕ) :
    List (List ℝ) :=
  triangles (melPoint low high (count + 1)) style size rate count

/-- The log energies of a power spectrum that the mel filterbank passes. -/
noncomputable def melSpectrogram (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count : ℕ)
    (ps : List ℝ) : List ℝ :=
  logEnergies (melFilterbank size rate style low high count) ps

/-- A point of the mel scale is a root of a product of powers of rationals. -/
theorem melPoint_eq_root {low high : ℝ} (hlow : 0 ≤ low) (hhigh : 0 ≤ high) {steps i : ℕ}
    (hs : 0 < steps) (hi : i ≤ steps) :
    melPoint low high steps i =
      700 * (((1 + low / 700) ^ (steps - i) * (1 + high / 700) ^ i) ^ ((1 : ℝ) / steps) - 1) := by
  have ha : 0 < 1 + low / 700 := by positivity
  have hb : 0 < 1 + high / 700 := by positivity
  have hsr : (steps : ℝ) ≠ 0 := by exact_mod_cast hs.ne'
  unfold melPoint hertzOfMel melOfHertz
  rw [Real.rpow_def_of_pos (by positivity), Real.log_mul (by positivity) (by positivity),
    Real.log_pow, Real.log_pow, Nat.cast_sub hi]
  congr 2
  field_simp
  ring_nf

/-- Two rationals at or above 0 whose `steps`-th powers are either side of
`a ^ (steps - i) * b ^ i`. -/
def RootCertificate (a b : ℚ) (steps i : ℕ) (r : ℚ × ℚ) : Prop :=
  0 ≤ r.1 ∧ 0 ≤ r.2 ∧ r.1 ^ steps ≤ a ^ (steps - i) * b ^ i ∧ a ^ (steps - i) * b ^ i ≤ r.2 ^ steps

instance (a b : ℚ) (steps i : ℕ) (r : ℚ × ℚ) : Decidable (RootCertificate a b steps i r) := by
  unfold RootCertificate
  infer_instance

theorem between_root {y : ℝ} {r : ℚ × ℚ} {n : ℕ} (hn : 0 < n) (hy : 0 ≤ y) (h1 : 0 ≤ r.1)
    (h2 : 0 ≤ r.2) (lower : (r.1 : ℝ) ^ n ≤ y) (upper : y ≤ (r.2 : ℝ) ^ n) :
    Between (y ^ ((1 : ℝ) / n)) r := by
  have hn' : n ≠ 0 := hn.ne'
  have r1 : (0 : ℝ) ≤ r.1 := by exact_mod_cast h1
  have r2 : (0 : ℝ) ≤ r.2 := by exact_mod_cast h2
  have inverse : (1 : ℝ) / n = (n : ℝ)⁻¹ := one_div _
  rw [inverse]
  constructor
  · calc (r.1 : ℝ) = ((r.1 : ℝ) ^ n) ^ (n : ℝ)⁻¹ := (Real.pow_rpow_inv_natCast r1 hn').symm
      _ ≤ y ^ (n : ℝ)⁻¹ := Real.rpow_le_rpow (by positivity) lower (by positivity)
  · calc y ^ (n : ℝ)⁻¹ ≤ ((r.2 : ℝ) ^ n) ^ (n : ℝ)⁻¹ := Real.rpow_le_rpow hy upper (by positivity)
      _ = r.2 := Real.pow_rpow_inv_natCast r2 hn'

/-- The bounds of point `i` that the bounds of its root give. -/
def pointAt (roots : List (ℚ × ℚ)) (i : ℕ) : ℚ × ℚ :=
  (700 * ((roots.getD i (0, 0)).1 - 1), 700 * ((roots.getD i (0, 0)).2 - 1))

/-- Each root of the points of a mel filterbank is between its two rationals. -/
def RootsCertificate (a b : ℚ) (steps : ℕ) (roots : List (ℚ × ℚ)) : Prop :=
  ∀ i < steps + 1, RootCertificate a b steps i (roots.getD i (0, 0))

instance (a b : ℚ) (steps : ℕ) (roots : List (ℚ × ℚ)) :
    Decidable (RootsCertificate a b steps roots) := by
  unfold RootsCertificate
  infer_instance

theorem between_melPoint {low high : ℚ} (hlow : 0 ≤ low) (hhigh : 0 ≤ high) {steps : ℕ}
    (hs : 0 < steps) {roots : List (ℚ × ℚ)}
    (h : RootsCertificate (1 + low / 700) (1 + high / 700) steps roots) {i : ℕ}
    (hi : i < steps + 1) :
    Between (melPoint low high steps i) (pointAt roots i) := by
  obtain ⟨h1, h2, lower, upper⟩ := h i hi
  have hl : (0 : ℝ) ≤ low := by exact_mod_cast hlow
  have hh : (0 : ℝ) ≤ high := by exact_mod_cast hhigh
  rw [melPoint_eq_root hl hh hs (by omega)]
  have product : (0 : ℝ) ≤ (1 + (low : ℝ) / 700) ^ (steps - i) * (1 + (high : ℝ) / 700) ^ i := by
    positivity
  have root := between_root hs product h1 h2 (by exact_mod_cast lower) (by exact_mod_cast upper)
  unfold pointAt
  constructor
  · push_cast
    linarith [root.1]
  · push_cast
    linarith [root.2]

/-! ## Bounds of the gains, the energies and their logarithms -/

/-- The bounds of 2 to the power -52 of the largest energy, and of 0 where no energy is above
0. -/
def floorBounds (es : List (ℚ × ℚ)) : ℚ × ℚ :=
  Bounds.div (es.foldr Bounds.max (Bounds.exactly 0)) (Bounds.exactly (2 ^ 52))

theorem between_foldr_max {xs : List ℝ} {bounds : List (ℚ × ℚ)} (h : List.Forall₂ Between xs bounds) :
    Between (xs.foldr max 0) (bounds.foldr Bounds.max (Bounds.exactly 0)) := by
  induction h with
  | nil =>
    have := between_exactly 0
    push_cast at this
    exact this
  | cons head _ ih => exact between_max head ih

/-! ## Bounds over natural numbers, a filter at a time -/

/-- The bounds of the height of a filter from those of its outer points and of the first and
the third point of the filterbank. -/
def heightNat (style : ℕ) (first third lower upper : NatBounds) : NatBounds :=
  if style = 1 then
    NatBounds.mul (NatBounds.sub third first) (NatBounds.inv (NatBounds.sub upper lower))
  else NatBounds.ofRat 1

/-- The bounds of a gain of a triangle, from those of its points, its height and the
frequency. -/
def triangleNat (lower centre upper height f : NatBounds) : NatBounds :=
  NatBounds.mul height (NatBounds.min
    (NatBounds.mul (NatBounds.sub f lower) (NatBounds.inv (NatBounds.sub centre lower)))
    (NatBounds.mul (NatBounds.sub upper f) (NatBounds.inv (NatBounds.sub upper centre))))

theorem max_zero_div {a d : ℝ} (positive : 0 < d) : max 0 (a / d) = max a 0 * (1 / d) := by
  rcases le_total 0 a with h | h
  · rw [max_eq_right (div_nonneg h positive.le), max_eq_left h, mul_one_div]
  · rw [max_eq_left (div_nonpos_of_nonpos_of_nonneg h positive.le), max_eq_right h, zero_mul]

/-- The reciprocal of a difference whose bounds are apart. -/
theorem fixedNat_inv_sub {x y : ℝ} {a b : NatBounds} (hx : FixedNat x a) (hy : FixedNat y b)
    (apart : b.2 < a.1) : FixedNat (1 / (x - y)) (NatBounds.inv (NatBounds.sub a b)) := by
  have difference := fixedNat_sub hx hy
  rw [max_eq_left (sub_nonneg.mpr (fixedNat_lt hy hx apart).le)] at difference
  exact fixedNat_inv difference (by simp only [NatBounds.sub]; omega)

theorem fixedNat_triangle {lower centre upper height f : ℝ} {l c u h b : NatBounds}
    (hl : FixedNat lower l) (hc : FixedNat centre c) (hu : FixedNat upper u)
    (hh : FixedNat height h) (hf : FixedNat f b) (rising : l.2 < c.1) (falling : c.2 < u.1) :
    FixedNat (triangleGain lower centre upper height f) (triangleNat l c u h b) := by
  unfold triangleGain triangleNat
  rw [max_min_distrib_left, max_zero_div (sub_pos.mpr (fixedNat_lt hl hc rising)),
    max_zero_div (sub_pos.mpr (fixedNat_lt hc hu falling))]
  exact fixedNat_mul hh (fixedNat_min
    (fixedNat_mul (fixedNat_sub hf hl) (fixedNat_inv_sub hc hl rising))
    (fixedNat_mul (fixedNat_sub hu hf) (fixedNat_inv_sub hu hc falling)))

theorem triangleGain_of_le {lower centre upper height f : ℝ} (rising : lower < centre)
    (below : f ≤ lower) : triangleGain lower centre upper height f = 0 := by
  have none : (f - lower) / (centre - lower) ≤ 0 :=
    div_nonpos_of_nonpos_of_nonneg (by linarith) (by linarith)
  unfold triangleGain
  rw [max_eq_left (le_trans (min_le_left _ _) none), mul_zero]

theorem triangleGain_of_ge {lower centre upper height f : ℝ} (falling : centre < upper)
    (above : upper ≤ f) : triangleGain lower centre upper height f = 0 := by
  have none : (upper - f) / (upper - centre) ≤ 0 :=
    div_nonpos_of_nonpos_of_nonneg (by linarith) (by linarith)
  unfold triangleGain
  rw [max_eq_left (le_trans (min_le_right _ _) none), mul_zero]

/-- The bounds of the gain of filter `n` of `triangles` at each bin from bin `first` to the bin
before bin `last`, from the bounds of its points. -/
def triangleRowNat (points : ℕ → NatBounds) (style size : ℕ) (rate : ℚ) (n first last : ℕ) :
    List NatBounds :=
  (List.range' first (last - first)).map fun (k : ℕ) =>
    triangleNat (points n) (points (n + 1)) (points (n + 2))
      (heightNat style (points 0) (points 2) (points n) (points (n + 2)))
      (NatBounds.ofRat ((k : ℚ) * rate / (size : ℚ)))

/-- Filter `n` is one of `count`, the bounds of its three points are apart, the third point of
the filterbank is at least the first, bin `first` is at most bin `last`, which is at most the
count of the bins, and the gain is 0 at each bin before bin `first` and from bin `last`: the
frequency of the bin before `first` is at most the lower point and that of bin `last` is at
least the upper point. -/
def TriangleRowCertificate (points : ℕ → NatBounds) (size : ℕ) (rate : ℚ)
    (count n first last : ℕ) : Prop :=
  n < count ∧ 0 ≤ rate ∧ (points 0).2 ≤ (points 2).1 ∧ (points n).2 < (points (n + 1)).1 ∧
    (points (n + 1)).2 < (points (n + 2)).1 ∧ first ≤ last ∧ last ≤ size / 2 ∧
    (first = 0 ∨
      (NatBounds.ofRat (((first - 1 : ℕ) : ℚ) * rate / (size : ℚ))).2 ≤ (points n).1) ∧
    (size / 2 ≤ last ∨
      (points (n + 2)).2 ≤ (NatBounds.ofRat ((last : ℚ) * rate / (size : ℚ))).1)

instance (points : ℕ → NatBounds) (size : ℕ) (rate : ℚ) (count n first last : ℕ) :
    Decidable (TriangleRowCertificate points size rate count n first last) := by
  unfold TriangleRowCertificate
  infer_instance

theorem fixedNat_frequency (k size : ℕ) {rate : ℚ} (hrate : 0 ≤ rate) :
    FixedNat ((k : ℝ) * (rate : ℝ) / (size : ℝ)) (NatBounds.ofRat ((k : ℚ) * rate / (size : ℚ))) := by
  have cast : (((k : ℚ) * rate / (size : ℚ) : ℚ) : ℝ) = (k : ℝ) * (rate : ℝ) / (size : ℝ) := by
    push_cast
    rfl
  exact cast ▸ fixedNat_ofRat_of_nonneg
    (div_nonneg (mul_nonneg (Nat.cast_nonneg k) hrate) (Nat.cast_nonneg size))

/-- The gains of filter `n` are 0 before bin `first` and from bin `last`, and each gain between
is between the bounds of `triangleRowNat`. -/
theorem fixedNat_triangleRow {point : ℕ → ℝ} {points : ℕ → NatBounds}
    {style size count n first last : ℕ} {rate : ℚ}
    (hp : ∀ i < count + 2, FixedNat (point i) (points i))
    (hd : TriangleRowCertificate points size rate count n first last) :
    (∀ x ∈ (triangleRow point style size (rate : ℝ) n).take first, x = 0) ∧
      (∀ x ∈ (triangleRow point style size (rate : ℝ) n).drop last, x = 0) ∧
      List.Forall₂ FixedNat
        (((triangleRow point style size (rate : ℝ) n).drop first).take (last - first))
        (triangleRowNat points style size rate n first last) := by
  obtain ⟨hn, hrate, third, rising, falling, ordered, within, before, after⟩ := hd
  have p0 := hp n (by omega)
  have p1 := hp (n + 1) (by omega)
  have p2 := hp (n + 2) (by omega)
  have positive : (0 : ℝ) ≤ rate := by exact_mod_cast hrate
  have frequency : ∀ k : ℕ, FixedNat ((k : ℝ) * (rate : ℝ) / (size : ℝ))
      (NatBounds.ofRat ((k : ℚ) * rate / (size : ℚ))) := fun k => fixedNat_frequency k size hrate
  have height : FixedNat (if style = 1 then (point 2 - point 0) / (point (n + 2) - point n) else 1)
      (heightNat style (points 0) (points 2) (points n) (points (n + 2))) := by
    unfold heightNat
    split_ifs
    · have ordered := fixedNat_ordered p1
      have difference := fixedNat_sub (hp 2 (by omega)) (hp 0 (by omega))
      rw [max_eq_left (sub_nonneg.mpr (fixedNat_le (hp 0 (by omega)) (hp 2 (by omega)) third))]
        at difference
      rw [div_eq_mul_one_div]
      exact fixedNat_mul difference (fixedNat_inv_sub p2 p0 (by omega))
    · exact Rat.cast_one (α := ℝ) ▸ fixedNat_ofRat_of_nonneg zero_le_one
  unfold triangleRow triangleRowNat
  refine ⟨fun x member => ?_, fun x member => ?_, ?_⟩
  · rw [← List.map_take, List.take_range] at member
    obtain ⟨k, hk, rfl⟩ := List.mem_map.mp member
    have early : k < first := lt_of_lt_of_le (List.mem_range.mp hk) (min_le_left _ _)
    rcases before with none | bound
    · omega
    · have edge := fixedNat_le (frequency (first - 1)) p0 bound
      have earlier : (k : ℝ) ≤ ((first - 1 : ℕ) : ℝ) := by exact_mod_cast (by omega : k ≤ first - 1)
      exact triangleGain_of_le (fixedNat_lt p0 p1 rising) (le_trans
        (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right earlier positive)
          (Nat.cast_nonneg size)) edge)
  · rw [← List.map_drop, List.range_eq_range', List.drop_range'] at member
    obtain ⟨k, hk, rfl⟩ := List.mem_map.mp member
    have late := List.mem_range'_1.mp hk
    rcases after with all | bound
    · omega
    · have edge := fixedNat_le p2 (frequency last) bound
      have later : ((last : ℕ) : ℝ) ≤ (k : ℝ) := by exact_mod_cast (by omega : last ≤ k)
      exact triangleGain_of_ge (fixedNat_lt p1 p2 falling) (le_trans edge
        (div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right later positive)
          (Nat.cast_nonneg size)))
  · rw [← List.map_drop, ← List.map_take, List.range_eq_range', List.drop_range',
      List.take_range'_of_length_ge (by omega), Nat.zero_add, Nat.mul_one,
      List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
    intro k _
    exact fixedNat_triangle p0 p1 p2 height (frequency k) rising falling

/-- The bounds of the sum of each gain times the larger of its value and 0. A gain with the
bounds of 0 leaves its value unread. -/
def passedNat (row : List NatBounds) (qs : List ℚ) : NatBounds :=
  NatBounds.sum (List.zipWith
    (fun g q => if g = (0, 0) then (0, 0) else NatBounds.mul g (NatBounds.ofRat q)) row qs)

theorem fixedNat_passed {g : List ℝ} {row : List NatBounds} (h : List.Forall₂ FixedNat g row)
    (qs : List ℚ) :
    FixedNat (List.zipWith (· * ·) g (qs.map fun (q : ℚ) => max (q : ℝ) 0)).sum (passedNat row qs) := by
  unfold passedNat
  refine fixedNat_sum ?_
  induction h generalizing qs with
  | nil => simp
  | cons head _ ih =>
    cases qs with
    | nil => simp
    | cons q rest =>
      refine List.Forall₂.cons ?_ (ih rest)
      dsimp only
      split_ifs with zero
      · rw [zero] at head
        rw [eq_zero_of_fixedNat head, zero_mul]
        exact fixedNat_zero
      · exact fixedNat_mul head (fixedNat_ofRat q)

/-- The bounds of the energy that a filter passes, from the bounds of its gains: what it
passes of the values above 0 less what it passes of the opposites of those below. -/
def energyFixed (row : List NatBounds) (qs : List ℚ) : FixedBounds :=
  NatBounds.difference (passedNat row qs) (passedNat row (qs.map fun q => -q))

theorem filterEnergy_eq_sub (g : List ℝ) (qs : List ℚ) :
    filterEnergy g (qs.map (↑) : List ℝ) =
      (List.zipWith (· * ·) g (qs.map fun (q : ℚ) => max (q : ℝ) 0)).sum -
        (List.zipWith (· * ·) g ((qs.map fun q => -q).map fun (q : ℚ) => max (q : ℝ) 0)).sum := by
  unfold filterEnergy
  induction g generalizing qs with
  | nil => simp
  | cons a rest ih =>
    cases qs with
    | nil => simp
    | cons q tail =>
      have split : (q : ℝ) = max (q : ℝ) 0 - max (((-q : ℚ) : ℝ)) 0 := by
        rw [Rat.cast_neg]
        rcases le_total 0 (q : ℝ) with h | h
        · rw [max_eq_left h, max_eq_right (neg_nonpos.mpr h), sub_zero]
        · rw [max_eq_right h, max_eq_left (neg_nonneg.mpr h), zero_sub, neg_neg]
      simp only [List.map_cons, List.zipWith_cons_cons, List.sum_cons]
      rw [ih tail]
      nth_rewrite 1 [split]
      ring

theorem fixed_filterEnergy {g : List ℝ} {row : List NatBounds} (h : List.Forall₂ FixedNat g row)
    (qs : List ℚ) : Fixed (filterEnergy g (qs.map (↑) : List ℝ)) (energyFixed row qs) := by
  rw [filterEnergy_eq_sub]
  exact fixed_difference (fixedNat_passed h qs) (fixedNat_passed h (qs.map fun q => -q))

theorem sum_zipWith_mul_eq_zero {g : List ℝ} (h : ∀ x ∈ g, x = 0) (ps : List ℝ) :
    (List.zipWith (· * ·) g ps).sum = 0 := by
  induction g generalizing ps with
  | nil => simp
  | cons a rest ih =>
    cases ps with
    | nil => simp
    | cons p tail =>
      rw [List.zipWith_cons_cons, List.sum_cons, h a List.mem_cons_self, zero_mul, zero_add]
      exact ih (fun x member => h x (List.mem_cons_of_mem a member)) tail

/-- What a filter passes is what its gains from bin `first` to the bin before bin `last` pass,
when its other gains are 0. -/
theorem filterEnergy_window {g : List ℝ} (ps : List ℝ) {first last : ℕ}
    (before : ∀ x ∈ g.take first, x = 0) (after : ∀ x ∈ g.drop last, x = 0)
    (ordered : first ≤ last) :
    filterEnergy g ps =
      filterEnergy ((g.drop first).take (last - first)) ((ps.drop first).take (last - first)) := by
  unfold filterEnergy
  have whole : last = first + (last - first) := by omega
  rw [← List.take_zipWith, ← List.drop_zipWith,
    ← List.sum_take_add_sum_drop (List.zipWith (· * ·) g ps) first,
    ← List.sum_take_add_sum_drop ((List.zipWith (· * ·) g ps).drop first) (last - first),
    List.drop_drop, ← whole, List.take_zipWith, List.drop_zipWith (i := last),
    sum_zipWith_mul_eq_zero before, sum_zipWith_mul_eq_zero after, zero_add, add_zero]

/-- A list of `count` values, each related to the value at its place of another list. -/
theorem forall₂_map_range {α β : Type*} {R : α → β → Prop} {f : ℕ → α} {bs : List β} (d : β)
    {count : ℕ} (length : bs.length = count) (h : ∀ n < count, R (f n) (bs.getD n d)) :
    List.Forall₂ R ((List.range count).map f) bs := by
  rw [List.forall₂_iff_get]
  refine ⟨by simp [length], fun i h₁ h₂ => ?_⟩
  have below : i < count := by simpa using h₁
  have := h i below
  rw [List.getD_eq_getElem _ _ h₂] at this
  simpa using this

/-- The natural numbers at the scale either side of a point of the mel filterbank, from the
bounds of its root. -/
def pointNat (roots : List (ℚ × ℚ)) (i : ℕ) : NatBounds :=
  NatBounds.ofFixed (FixedBounds.ofBounds (pointAt roots i))

/-- Each point of the mel filterbank is between the natural numbers that the bounds of its root
give, when the lower one of each is at least 0. -/
theorem fixedNat_melPoints {low high : ℚ} (hlow : 0 ≤ low) (hhigh : 0 ≤ high) {count : ℕ}
    {roots : List (ℚ × ℚ)}
    (hr : RootsCertificate (1 + low / 700) (1 + high / 700) (count + 1) roots)
    (positive : ∀ i < count + 2, 0 ≤ (FixedBounds.ofBounds (pointAt roots i)).1) :
    ∀ i < count + 2,
      FixedNat (melPoint (low : ℝ) (high : ℝ) (count + 1) i) (pointNat roots i) :=
  fun i hi =>
    fixedNat_ofFixed (fixed_ofBounds (between_melPoint hlow hhigh (by omega) hr hi))
      (positive i hi)

/-- The energy that filter `n` of the mel filterbank passes of a power spectrum. -/
noncomputable def melEnergy (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count n : ℕ)
    (ps : List ℝ) : ℝ :=
  filterEnergy (triangleRow (melPoint low high (count + 1)) style size rate n) ps

/-- The energy that a filter of the mel filterbank passes is between the bounds that the
bounds of its points and the certificate of its row give. -/
theorem melEnergy_fixed {size style count n first last : ℕ} {rate : ℚ} {low high : ℝ}
    {qs : List ℚ} {points : ℕ → NatBounds}
    (hp : ∀ i < count + 2, FixedNat (melPoint low high (count + 1) i) (points i))
    (hd : TriangleRowCertificate points size rate count n first last) :
    Fixed (melEnergy size (rate : ℝ) style low high count n (qs.map (↑)))
      (energyFixed (triangleRowNat points style size rate n first last)
        ((qs.drop first).take (last - first))) := by
  obtain ⟨before, after, between⟩ := fixedNat_triangleRow hp hd
  unfold melEnergy
  rw [filterEnergy_window _ before after hd.2.2.2.2.2.1, ← List.map_drop, ← List.map_take]
  exact fixed_filterEnergy between _

/-- The energies that the mel filterbank passes are between the bounds of each. -/
theorem between_melEnergies {size style count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds : List FixedBounds} (length : bounds.length = count)
    (h : ∀ n < count, Fixed (melEnergy size rate style low high count n ps) (bounds.getD n (0, 0))) :
    List.Forall₂ Between (energies (melFilterbank size rate style low high count) ps)
      (bounds.map FixedBounds.toRat) := by
  unfold energies melFilterbank
  rw [triangles_eq_map, List.map_map]
  refine forall₂_map_range (FixedBounds.toRat (0, 0)) (by simpa using length) fun n hn => ?_
  rw [List.getD_map]
  exact h n hn

/-- The energies of a power spectrum that the mel filterbank passes are within the expected
values when the integers either side of each are. -/
theorem melEnergies_within {size style count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds : List FixedBounds} {expected : List (ℚ × ℚ)} (length : bounds.length = count)
    (h : ∀ n < count, Fixed (melEnergy size rate style low high count n ps) (bounds.getD n (0, 0)))
    (hd : BoundsWithin (bounds.map FixedBounds.toRat) expected) :
    EachWithin (energies (melFilterbank size rate style low high count) ps) expected :=
  eachWithin_of_between (between_melEnergies length h) hd

/-- The lower bound of energy `n` taken as at least the floor is above 0, and the integers
either side of the bounds of its logarithm are between two integers. -/
def LogEnergyAtCertificate (es : List (ℚ × ℚ)) (n : ℕ) (l : FixedBounds) : Prop :=
  0 < (Bounds.max (es.getD n (0, 0)) (floorBounds es)).1 ∧
    l.1 ≤ (FixedBounds.logarithm (Bounds.max (es.getD n (0, 0)) (floorBounds es))).1 ∧
    (FixedBounds.logarithm (Bounds.max (es.getD n (0, 0)) (floorBounds es))).2 ≤ l.2

instance (es : List (ℚ × ℚ)) (n : ℕ) (l : FixedBounds) :
    Decidable (LogEnergyAtCertificate es n l) := by
  unfold LogEnergyAtCertificate
  infer_instance

/-- The logarithm of value `n` of a list, taken as at least 2 to the power -52 of the largest,
is between two integers at the scale that the bounds of the logarithm are between. -/
theorem fixed_logFloored_at {vs : List ℝ} {es : List (ℚ × ℚ)} (he : List.Forall₂ Between vs es)
    {n : ℕ} (hn : n < es.length) {l : FixedBounds} (hd : LogEnergyAtCertificate es n l) :
    Fixed (Real.log (max (vs.getD n 0) (vs.foldr max 0 / 2 ^ 52))) l := by
  obtain ⟨positive, lower, upper⟩ := hd
  have power : Between ((2 : ℝ) ^ 52) (Bounds.exactly (2 ^ 52)) := by
    have := between_exactly (2 ^ 52)
    push_cast at this
    exact this
  have floor : Between (vs.foldr max 0 / 2 ^ 52) (floorBounds es) :=
    between_div (between_foldr_max he) power (by norm_num [Bounds.exactly])
  have place : n < vs.length := he.length_eq ▸ hn
  have value : Between (vs.getD n 0) (es.getD n (0, 0)) := by
    rw [List.getD_eq_getElem _ _ hn, List.getD_eq_getElem _ _ place]
    exact (List.forall₂_iff_get.mp he).2 n place hn
  exact fixed_widen (fixed_logarithm (between_max value floor) positive) lower upper

/-- Log energy `n` is between two integers at the scale that the bounds of its logarithm are
between. -/
theorem fixed_logEnergy_at {gains : List (List ℝ)} {ps : List ℝ} {es : List (ℚ × ℚ)}
    (he : List.Forall₂ Between (energies gains ps) es) {n : ℕ} (hn : n < es.length)
    {l : FixedBounds} (hd : LogEnergyAtCertificate es n l) :
    Fixed ((logEnergies gains ps).getD n 0) l := by
  have place : n < (energies gains ps).length := he.length_eq ▸ hn
  have value : (logEnergies gains ps).getD n 0 =
      Real.log (max ((energies gains ps).getD n 0) ((energies gains ps).foldr max 0 / 2 ^ 52)) := by
    unfold logEnergies
    rw [List.getD_eq_getElem _ _ (by simpa using place), List.getElem_map,
      List.getD_eq_getElem _ _ place]
  rw [value]
  exact fixed_logFloored_at he hn hd

/-- Two lists of one length are related when the values at each place are. -/
theorem forall₂_of_getD {α β : Type*} {R : α → β → Prop} {xs : List α} {bs : List β} (dx : α)
    (db : β) (length : xs.length = bs.length)
    (h : ∀ n < bs.length, R (xs.getD n dx) (bs.getD n db)) : List.Forall₂ R xs bs := by
  rw [List.forall₂_iff_get]
  refine ⟨length, fun i h₁ h₂ => ?_⟩
  have := h i h₂
  rw [List.getD_eq_getElem _ _ h₁, List.getD_eq_getElem _ _ h₂] at this
  simpa using this

theorem melSpectrogram_length (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count : ℕ)
    (ps : List ℝ) : (melSpectrogram size rate style low high count ps).length = count := by
  simp [melSpectrogram, logEnergies, energies, melFilterbank, triangles]

/-- Log energy `n` of a power spectrum that the mel filterbank passes is between two integers at
the scale that the bounds of its logarithm are between. -/
theorem melSpectrogram_fixed_at {size style count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds : List FixedBounds} (length : bounds.length = count)
    (h : ∀ n < count, Fixed (melEnergy size rate style low high count n ps) (bounds.getD n (0, 0)))
    {n : ℕ} (hn : n < count) {l : FixedBounds}
    (hd : LogEnergyAtCertificate (bounds.map FixedBounds.toRat) n l) :
    Fixed ((melSpectrogram size rate style low high count ps).getD n 0) l :=
  fixed_logEnergy_at (between_melEnergies length h) (by simpa [length] using hn) hd

/-- The log energies of a power spectrum that the mel filterbank passes are within the
expected values when the integers either side of each are. -/
theorem melSpectrogram_within {size style count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {ls : List FixedBounds} {expected : List (ℚ × ℚ)} (length : ls.length = count)
    (h : ∀ n < count,
      Fixed ((melSpectrogram size rate style low high count ps).getD n 0) (ls.getD n (0, 0)))
    (hd : BoundsWithin (ls.map FixedBounds.toRat) expected) :
    EachWithin (melSpectrogram size rate style low high count ps) expected := by
  refine eachWithin_of_between ?_ hd
  rw [List.forall₂_map_right_iff]
  exact forall₂_of_getD (R := Fixed) 0 (0, 0) (by rw [melSpectrogram_length, length])
    (by rwa [length])

/-- Every number below `n + 1` has a property that every number below `n` and `n` have. -/
theorem below_succ {P : ℕ → Prop} {n : ℕ} (h : ∀ i < n, P i) (hn : P n) : ∀ i < n + 1, P i :=
  fun i hi => (Nat.lt_succ_iff_lt_or_eq.mp hi).elim (h i) fun same => same ▸ hn

theorem below_zero {P : ℕ → Prop} : ∀ i < 0, P i := fun _ hi => absurd hi (Nat.not_lt_zero _)

/-! ## Cepstral coefficients -/

/-- The cosine transform of the log energies, and 0 for each filter where no energy is above
0. -/
noncomputable def cepstrum (gains : List (List ℝ)) (ps : List ℝ) : List ℝ :=
  if 0 < (energies gains ps).foldr max 0 then dct (logEnergies gains ps)
  else List.replicate gains.length 0

/-- The cepstral coefficients of a power spectrum that the mel filterbank gives. -/
noncomputable def mfcc (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count : ℕ)
    (ps : List ℝ) : List ℝ :=
  cepstrum (melFilterbank size rate style low high count) ps

/-- The largest of a list of numbers is above 0 when the lower bound of the largest of their
bounds is. -/
theorem largest_pos {vs : List ℝ} {es : List (ℚ × ℚ)} (he : List.Forall₂ Between vs es)
    (hd : 0 < (es.foldr Bounds.max (Bounds.exactly 0)).1) : 0 < vs.foldr max 0 :=
  lt_of_lt_of_le (by exact_mod_cast hd) (between_foldr_max he).1

/-- The cepstral coefficients are within the expected values when the integers either side of
the cosine transform of the log energies are, and the largest energy is above 0. -/
theorem cepstrum_within_of_result {gains : List (List ℝ)} {ps : List ℝ}
    {ls table : List FixedBounds} {expected : List (ℚ × ℚ)} {count : ℕ}
    (above : 0 < (energies gains ps).foldr max 0)
    (hl : List.Forall₂ Fixed (logEnergies gains ps) ls) (hcount : ls.length = count)
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : FixedBounds) => Fixed (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : BoundsWithin ((List.range count).map fun k => (dctFixedOf ls table k).toRat) expected) :
    EachWithin (cepstrum gains ps) expected := by
  subst hcount
  unfold cepstrum
  simp only [above, ↓reduceIte]
  refine eachWithin_of_between ?_ hd
  unfold dct
  rw [hl.length_eq, List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  exact fun k _ => fixed_dctAt_of hl hcos k

/-- The cepstral coefficients are within the expected values when the integers either side of
the cosine transform of the log energies are, and the lower bound of the largest energy is
above 0. -/
theorem cepstrum_within_of_logs {gains : List (List ℝ)} {ps : List ℝ} {es : List (ℚ × ℚ)}
    {ls table : List FixedBounds} {expected : List (ℚ × ℚ)} {count : ℕ}
    (he : List.Forall₂ Between (energies gains ps) es)
    (hl : List.Forall₂ Fixed (logEnergies gains ps) ls) (hcount : ls.length = count)
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : FixedBounds) => Fixed (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : 0 < (es.foldr Bounds.max (Bounds.exactly 0)).1 ∧
      BoundsWithin ((List.range count).map fun k => (dctFixedOf ls table k).toRat) expected) :
    EachWithin (cepstrum gains ps) expected :=
  cepstrum_within_of_result (largest_pos he hd.1) hl hcount hcos hd.2

/-- The cepstral coefficients of a power spectrum that the mel filterbank gives are within the
expected values when the integers either side of the cosine transform of its log energies
are. -/
theorem mfcc_within {size style count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds ls table : List FixedBounds} {expected : List (ℚ × ℚ)}
    (length : bounds.length = count)
    (h : ∀ n < count, Fixed (melEnergy size rate style low high count n ps) (bounds.getD n (0, 0)))
    (logs : ls.length = count)
    (hl : ∀ n < count,
      Fixed ((melSpectrogram size rate style low high count ps).getD n 0) (ls.getD n (0, 0)))
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : FixedBounds) => Fixed (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : 0 < ((bounds.map FixedBounds.toRat).foldr Bounds.max (Bounds.exactly 0)).1 ∧
      BoundsWithin ((List.range count).map fun k => (dctFixedOf ls table k).toRat) expected) :
    EachWithin (mfcc size rate style low high count ps) expected :=
  cepstrum_within_of_logs (between_melEnergies length h)
    (forall₂_of_getD 0 (0, 0)
      ((melSpectrogram_length size rate style low high count ps).trans logs.symm) (by rwa [logs]))
    logs hcos hd

/-! ## Subband centroids -/

/-- The centroid of the frequencies of a spectrum of amplitudes then frequencies that each
filter passes: the sum of each frequency times the gain times the amplitude, over the sum of
the gain times the amplitude, and 0 where that sum is 0. -/
noncomputable def subbandCentroids (gains : List (List ℝ)) (xs : List ℝ) : List ℝ :=
  gains.map fun g =>
    if (List.zipWith (fun w bin => w * bin.1) g (bins xs)).sum = 0 then 0
    else (List.zipWith (fun w bin => bin.2 * (w * bin.1)) g (bins xs)).sum /
      (List.zipWith (fun w bin => w * bin.1) g (bins xs)).sum

/-- The subband centroids of a spectrum that the mel filterbank gives. -/
noncomputable def spectralSubbandCentroids (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ)
    (count : ℕ) (xs : List ℝ) : List ℝ :=
  subbandCentroids (melFilterbank size rate style low high count) xs

/-- The bounds of a centroid from those of its two sums: 0 where the sum of the weights is 0,
and their quotient otherwise. -/
def centroidBounds (weighted weights : ℚ × ℚ) : ℚ × ℚ :=
  if weights = (0, 0) then (0, 0) else Bounds.div weighted weights

theorem between_centroid {weighted weights : ℝ} {wb ab : ℚ × ℚ} (hw : Between weighted wb)
    (ha : Between weights ab) (decided : ab = (0, 0) ∨ 0 < ab.1) :
    Between (if weights = 0 then 0 else weighted / weights) (centroidBounds wb ab) := by
  rcases decided with zero | positive
  · have none : weights = 0 := by
      have lower := ha.1
      have upper := ha.2
      rw [zero] at lower upper
      push_cast at lower upper
      linarith
    simp only [none, ↓reduceIte, centroidBounds, zero]
    simp [Between]
  · have above : 0 < weights := lt_of_lt_of_le (by exact_mod_cast positive) ha.1
    have some : ab ≠ (0, 0) := fun same => by simp [same] at positive
    simp only [above.ne', ↓reduceIte, centroidBounds, some]
    exact between_div hw ha positive

theorem sum_zipWith_eq_filterEnergy {β : Type*} (g : List ℝ) (bs : List β) {f : ℝ → β → ℝ}
    (s : ℝ → ℝ) (h : β → ℝ) (hf : ∀ w b, f w b = s w * h b) :
    (List.zipWith f g bs).sum = filterEnergy (g.map s) (bs.map h) := by
  have same : f = fun w b => s w * h b := funext fun w => funext fun b => hf w b
  rw [same, filterEnergy, List.zipWith_map]

/-- The centroid of filter `n` of the mel filterbank: what it passes of each frequency times
its amplitude over what it passes of the amplitudes, and 0 where that is 0. -/
noncomputable def melCentroid (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count n : ℕ)
    (xs : List ℝ) : ℝ :=
  if melEnergy size rate style low high count n ((bins xs).map Prod.fst) = 0 then 0
  else melEnergy size rate style low high count n ((bins xs).map fun bin => bin.2 * bin.1) /
    melEnergy size rate style low high count n ((bins xs).map Prod.fst)

theorem spectralSubbandCentroids_eq_map (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ)
    (count : ℕ) (xs : List ℝ) :
    spectralSubbandCentroids size rate style low high count xs =
      (List.range count).map fun n => melCentroid size rate style low high count n xs := by
  unfold spectralSubbandCentroids subbandCentroids melFilterbank
  rw [triangles_eq_map, List.map_map]
  refine List.map_congr_left fun n _ => ?_
  simp only [Function.comp, melCentroid, melEnergy]
  rw [sum_zipWith_eq_filterEnergy (f := fun w (bin : ℝ × ℝ) => w * bin.1) _ _ id Prod.fst
      (fun _ _ => rfl),
    sum_zipWith_eq_filterEnergy (f := fun w (bin : ℝ × ℝ) => bin.2 * (w * bin.1)) _ _ id
      (fun bin => bin.2 * bin.1) (fun w bin => by simp only [id]; ring), List.map_id]
  rfl

/-- The integers either side of what a row of gains passes of the amplitudes of some bins. -/
def weightsFixed (row : List NatBounds) (bs : List (ℚ × ℚ)) : FixedBounds :=
  energyFixed row (bs.map Prod.fst)

/-- The integers either side of what a row of gains passes of each frequency times its
amplitude. -/
def weightedFixed (row : List NatBounds) (bs : List (ℚ × ℚ)) : FixedBounds :=
  energyFixed row (bs.map fun bin => bin.2 * bin.1)

/-- What the row passes of the amplitudes has the bounds of 0 or a lower bound above 0, and
`c` is the integers either side of the bounds of the centroid. -/
def CentroidCertificate (row : List NatBounds) (bs : List (ℚ × ℚ)) (c : FixedBounds) : Prop :=
  ((weightsFixed row bs).toRat = (0, 0) ∨ 0 < (weightsFixed row bs).toRat.1) ∧
    FixedBounds.ofBounds
      (centroidBounds (weightedFixed row bs).toRat (weightsFixed row bs).toRat) = c

instance (row : List NatBounds) (bs : List (ℚ × ℚ)) (c : FixedBounds) :
    Decidable (CentroidCertificate row bs c) := by
  unfold CentroidCertificate
  infer_instance

theorem map_fst_bins (qs : List ℚ) :
    (bins (qs.map (↑) : List ℝ)).map Prod.fst = ((bins qs).map Prod.fst).map (↑) := by
  rw [bins_map, List.map_map, List.map_map]
  rfl

theorem map_mul_bins (qs : List ℚ) (first second : ℚ × ℚ → ℚ) (f s : ℝ × ℝ → ℝ)
    (hf : ∀ p : ℚ × ℚ, f ((p.1 : ℝ), (p.2 : ℝ)) = (first p : ℝ))
    (hs : ∀ p : ℚ × ℚ, s ((p.1 : ℝ), (p.2 : ℝ)) = (second p : ℝ)) :
    (bins (qs.map (↑) : List ℝ)).map (fun p => f p * s p) =
      ((bins qs).map fun p => first p * second p).map (↑) := by
  rw [bins_map, List.map_map, List.map_map]
  refine List.map_congr_left fun p _ => ?_
  simp only [Function.comp, Prod.map]
  rw [hf, hs]
  push_cast
  rfl

/-- The centroid of a filter of the mel filterbank is between the integers that the
certificates of its row give. -/
theorem melCentroid_fixed {size style count n first last : ℕ} {rate : ℚ} {low high : ℝ}
    {qs : List ℚ} {points : ℕ → NatBounds} {c : FixedBounds}
    (hp : ∀ i < count + 2, FixedNat (melPoint low high (count + 1) i) (points i))
    (hd : TriangleRowCertificate points size rate count n first last)
    (hc : CentroidCertificate (triangleRowNat points style size rate n first last)
      (((bins qs).drop first).take (last - first)) c) :
    Fixed (melCentroid size (rate : ℝ) style low high count n (qs.map (↑))) c := by
  have weights := melEnergy_fixed (style := style) (qs := (bins qs).map Prod.fst) hp hd
  have weighted := melEnergy_fixed (style := style)
    (qs := (bins qs).map fun bin => bin.2 * bin.1) hp hd
  rw [← List.map_drop, ← List.map_take] at weights weighted
  unfold melCentroid
  rw [map_fst_bins, map_mul_bins qs Prod.snd Prod.fst Prod.snd Prod.fst (fun _ => rfl) (fun _ => rfl)]
  exact fixed_eq (fixed_ofBounds (between_centroid weighted weights hc.1)) hc.2

/-- The subband centroids of a spectrum that the mel filterbank gives are within the expected
values when the integers either side of each are. -/
theorem spectralSubbandCentroids_within {size style count : ℕ} {rate low high : ℝ}
    {xs : List ℝ} {cs : List FixedBounds} {expected : List (ℚ × ℚ)} (length : cs.length = count)
    (h : ∀ n < count,
      Fixed (melCentroid size rate style low high count n xs) (cs.getD n (0, 0)))
    (hd : BoundsWithin (cs.map FixedBounds.toRat) expected) :
    EachWithin (spectralSubbandCentroids size rate style low high count xs) expected := by
  refine eachWithin_of_between ?_ hd
  rw [spectralSubbandCentroids_eq_map, List.forall₂_map_right_iff]
  exact forall₂_map_range (R := Fixed) (0, 0) length h

/-! ## Band entropies of a complex spectrum -/

/-- The count of the bins that a filter passes: those where its gain is not 0. -/
noncomputable def passed (g : List ℝ) : ℕ := g.countP fun w => w ≠ 0

/-- The determinant of the covariance of the real and the imaginary parts of the bins that a
filter passes, each times the gain: each second moment is a sum over the bins over their
count. -/
noncomputable def determinant (g : List ℝ) (ps : List (ℝ × ℝ)) : ℝ :=
  (List.zipWith (fun w p => w * p.1 * (w * p.1)) g ps).sum / passed g *
      ((List.zipWith (fun w p => w * p.2 * (w * p.2)) g ps).sum / passed g) -
    (List.zipWith (fun w p => w * p.1 * (w * p.2)) g ps).sum / passed g *
      ((List.zipWith (fun w p => w * p.1 * (w * p.2)) g ps).sum / passed g)

/-- The largest determinant of the filters, or 0. -/
noncomputable def largestDeterminant (gains : List (List ℝ)) (xs : List ℝ) : ℝ :=
  (gains.map fun g => determinant g (bins xs)).foldr max 0

/-- The entropy of the bins that each filter passes of a complex spectrum, of real parts then
imaginary parts, taken as a Gaussian of two variables: the logarithm of 2πe and half the
logarithm of the determinant, taken as at least 2 to the power -52 of the largest; 0 for a
filter that passes no bin, and for every filter where no determinant is above 0. -/
noncomputable def bandEntropies (gains : List (List ℝ)) (xs : List ℝ) : List ℝ :=
  if 0 < largestDeterminant gains xs then
    gains.map fun g =>
      if passed g = 0 then 0
      else Real.log (2 * Real.pi * Real.exp 1) + 1 / 2 * Real.log
        (max (determinant g (bins xs)) (largestDeterminant gains xs / 2 ^ 52))
  else List.replicate gains.length 0

/-- The band entropies of a complex spectrum that the mel filterbank gives. -/
noncomputable def mmbses (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count : ℕ)
    (xs : List ℝ) : List ℝ :=
  bandEntropies (melFilterbank size rate style low high count) xs

/-- The determinant of filter `n` of the mel filterbank. -/
noncomputable def melDeterminant (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ)
    (count n : ℕ) (xs : List ℝ) : ℝ :=
  determinant (triangleRow (melPoint low high (count + 1)) style size rate n) (bins xs)

/-- The count of the bins that filter `n` of the mel filterbank passes. -/
noncomputable def melPassed (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count n : ℕ) : ℕ :=
  passed (triangleRow (melPoint low high (count + 1)) style size rate n)

/-- The logarithm of the determinant of filter `n` of the mel filterbank, taken as at least 2
to the power -52 of the largest. -/
noncomputable def melLogDeterminant (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ)
    (count n : ℕ) (xs : List ℝ) : ℝ :=
  Real.log (max (melDeterminant size rate style low high count n xs)
    (largestDeterminant (melFilterbank size rate style low high count) xs / 2 ^ 52))

/-- The count of the bounds that are not those of 0. -/
def passedCount (row : List NatBounds) : ℕ := row.countP fun b => b ≠ (0, 0)

theorem passed_eq_count {g : List ℝ} {row : List NatBounds} (h : List.Forall₂ FixedNat g row)
    (decided : ∀ b ∈ row, b = (0, 0) ∨ 0 < b.1) : passed g = passedCount row := by
  induction h with
  | nil => rfl
  | @cons w b rest bs head _ ih =>
    have tail := ih fun c member => decided c (List.mem_cons_of_mem _ member)
    unfold passed passedCount at *
    rw [List.countP_cons, List.countP_cons, tail]
    rcases decided b List.mem_cons_self with zero | positive
    · have none : w = 0 := eq_zero_of_fixedNat (zero ▸ head)
      simp [none, zero]
    · have some : w ≠ 0 := (fixedNat_lt fixedNat_zero head positive).ne'
      have other : b ≠ (0, 0) := fun same => by simp [same] at positive
      simp [some, other]

/-- The count of the bins that a filter passes is that of its gains from bin `first` to the
bin before bin `last`, when its other gains are 0. -/
theorem passed_window {g : List ℝ} {first last : ℕ} (before : ∀ x ∈ g.take first, x = 0)
    (after : ∀ x ∈ g.drop last, x = 0) (ordered : first ≤ last) :
    passed g = passed ((g.drop first).take (last - first)) := by
  have whole : last = first + (last - first) := by omega
  have none : ∀ l : List ℝ, (∀ x ∈ l, x = 0) → passed l = 0 := fun l zero =>
    List.countP_eq_zero.mpr fun x member => by simp [zero x member]
  have tail : passed ((g.drop first).drop (last - first)) = 0 := by
    rw [List.drop_drop, ← whole]
    exact none _ after
  have split : ∀ (l : List ℝ) (k : ℕ), passed l = passed (l.take k) + passed (l.drop k) :=
    fun l k => by
      unfold passed
      rw [← List.countP_append, List.take_append_drop]
  rw [split g first, none _ before, zero_add, split (g.drop first) (last - first), tail, add_zero]

/-- The bounds of the square of each gain. -/
def squareNat (row : List NatBounds) : List NatBounds := row.map fun b => NatBounds.mul b b

/-- What the squares of the gains of a filter of the mel filterbank pass is between the bounds
that the bounds of its points and the certificate of its row give. -/
theorem melSquareEnergy_fixed {size style count n first last : ℕ} {rate : ℚ} {low high : ℝ}
    (qs : List ℚ) {points : ℕ → NatBounds}
    (hp : ∀ i < count + 2, FixedNat (melPoint low high (count + 1) i) (points i))
    (hd : TriangleRowCertificate points size rate count n first last) :
    Fixed (filterEnergy
        ((triangleRow (melPoint low high (count + 1)) style size (rate : ℝ) n).map fun w => w * w)
        (qs.map (↑)))
      (energyFixed (squareNat (triangleRowNat points style size rate n first last))
        ((qs.drop first).take (last - first))) := by
  obtain ⟨before, after, between⟩ := fixedNat_triangleRow (style := style) hp hd
  have squares : ∀ l : List ℝ, (∀ x ∈ l, x = 0) → ∀ x ∈ l.map fun w => w * w, x = 0 :=
    fun l zero x member => by
      obtain ⟨w, hw, rfl⟩ := List.mem_map.mp member
      rw [zero w hw, zero_mul]
  rw [filterEnergy_window _ (by rw [← List.map_take]; exact squares _ before)
    (by rw [← List.map_drop]; exact squares _ after) hd.2.2.2.2.2.1,
    ← List.map_drop, ← List.map_take, ← List.map_drop, ← List.map_take]
  refine fixed_filterEnergy ?_ _
  unfold squareNat
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
  exact between.imp fun _ _ h => fixedNat_mul h h

/-- The bounds of a determinant from the count of the bins and the bounds of the three sums. -/
def determinantOf (c : ℕ) (xx yy xy : ℚ × ℚ) : ℚ × ℚ :=
  if c = 0 then Bounds.exactly 0
  else
    Bounds.sub
      (Bounds.mul (Bounds.div xx (Bounds.exactly c)) (Bounds.div yy (Bounds.exactly c)))
      (Bounds.mul (Bounds.div xy (Bounds.exactly c)) (Bounds.div xy (Bounds.exactly c)))

/-- The integers either side of the determinant of a row of gains, from the bounds of the
gains. -/
def determinantFixed (row : List NatBounds) (ps : List (ℚ × ℚ)) : FixedBounds :=
  FixedBounds.ofBounds (determinantOf (passedCount row)
    (energyFixed (squareNat row) (ps.map fun p => p.1 * p.1)).toRat
    (energyFixed (squareNat row) (ps.map fun p => p.2 * p.2)).toRat
    (energyFixed (squareNat row) (ps.map fun p => p.1 * p.2)).toRat)

/-- Each gain has the bounds of 0 or a lower bound above 0, `c` of them do not have the bounds
of 0, and `d` is the integers either side of the bounds of the determinant. -/
def DeterminantCertificate (row : List NatBounds) (ps : List (ℚ × ℚ)) (c : ℕ)
    (d : FixedBounds) : Prop :=
  (∀ b ∈ row, b = (0, 0) ∨ 0 < b.1) ∧ passedCount row = c ∧ determinantFixed row ps = d

instance (row : List NatBounds) (ps : List (ℚ × ℚ)) (c : ℕ) (d : FixedBounds) :
    Decidable (DeterminantCertificate row ps c d) := by
  unfold DeterminantCertificate
  infer_instance

theorem between_determinantOf {g : List ℝ} {ps : List (ℝ × ℝ)} {c : ℕ} {xx yy xy : ℚ × ℚ}
    (count : passed g = c)
    (hxx : Between (filterEnergy (g.map fun w => w * w) (ps.map fun p => p.1 * p.1)) xx)
    (hyy : Between (filterEnergy (g.map fun w => w * w) (ps.map fun p => p.2 * p.2)) yy)
    (hxy : Between (filterEnergy (g.map fun w => w * w) (ps.map fun p => p.1 * p.2)) xy) :
    Between (determinant g ps) (determinantOf c xx yy xy) := by
  unfold determinant determinantOf
  rw [count, sum_zipWith_eq_filterEnergy g ps (fun w => w * w) (fun p => p.1 * p.1)
      (fun w p => by ring),
    sum_zipWith_eq_filterEnergy g ps (fun w => w * w) (fun p => p.2 * p.2) (fun w p => by ring),
    sum_zipWith_eq_filterEnergy g ps (fun w => w * w) (fun p => p.1 * p.2) (fun w p => by ring)]
  by_cases none : c = 0
  · simp only [none, ↓reduceIte, Nat.cast_zero, div_zero, mul_zero, sub_zero]
    have := between_exactly 0
    push_cast at this
    exact this
  · simp only [none, ↓reduceIte]
    have positive : 0 < (Bounds.exactly (c : ℚ)).1 := by
      simp only [Bounds.exactly]
      exact_mod_cast Nat.pos_of_ne_zero none
    have scale : Between ((c : ℕ) : ℝ) (Bounds.exactly (c : ℚ)) := by
      have := between_exactly (c : ℚ)
      push_cast at this
      exact this
    exact between_sub
      (between_mul (between_div hxx scale positive) (between_div hyy scale positive))
      (between_mul (between_div hxy scale positive) (between_div hxy scale positive))

/-- The count of the bins that a filter of the mel filterbank passes is `c`, and its
determinant is between the integers `d`, by the certificates of its row. -/
theorem melDeterminant_fixed {size style count n first last : ℕ} {rate : ℚ} {low high : ℝ}
    {qs : List ℚ} {points : ℕ → NatBounds} {c : ℕ} {d : FixedBounds}
    (hp : ∀ i < count + 2, FixedNat (melPoint low high (count + 1) i) (points i))
    (hd : TriangleRowCertificate points size rate count n first last)
    (hc : DeterminantCertificate (triangleRowNat points style size rate n first last)
      (((bins qs).drop first).take (last - first)) c d) :
    melPassed size (rate : ℝ) style low high count n = c ∧
      Fixed (melDeterminant size (rate : ℝ) style low high count n (qs.map (↑))) d := by
  obtain ⟨decided, counted, same⟩ := hc
  obtain ⟨before, after, between⟩ := fixedNat_triangleRow (style := style) hp hd
  have count : melPassed size (rate : ℝ) style low high count n = c := by
    unfold melPassed
    rw [passed_window before after hd.2.2.2.2.2.1, passed_eq_count between decided, counted]
  have xx := melSquareEnergy_fixed (style := style) ((bins qs).map fun p => p.1 * p.1) hp hd
  have yy := melSquareEnergy_fixed (style := style) ((bins qs).map fun p => p.2 * p.2) hp hd
  have xy := melSquareEnergy_fixed (style := style) ((bins qs).map fun p => p.1 * p.2) hp hd
  rw [← List.map_drop, ← List.map_take] at xx yy xy
  rw [← map_mul_bins qs Prod.fst Prod.fst Prod.fst Prod.fst (fun _ => rfl) (fun _ => rfl)] at xx
  rw [← map_mul_bins qs Prod.snd Prod.snd Prod.snd Prod.snd (fun _ => rfl) (fun _ => rfl)] at yy
  rw [← map_mul_bins qs Prod.fst Prod.snd Prod.fst Prod.snd (fun _ => rfl) (fun _ => rfl)] at xy
  exact ⟨count,
    fixed_eq (fixed_ofBounds (between_determinantOf (count.trans counted.symm) xx yy xy)) same⟩

theorem largestDeterminant_mel (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count : ℕ)
    (xs : List ℝ) :
    largestDeterminant (melFilterbank size rate style low high count) xs =
      ((List.range count).map fun n =>
        melDeterminant size rate style low high count n xs).foldr max 0 := by
  unfold largestDeterminant melFilterbank
  rw [triangles_eq_map, List.map_map]
  rfl

/-- The log determinant of a filter of the mel filterbank is between two integers at the scale
that the bounds of its logarithm are between. -/
theorem melLogDeterminant_fixed_at {size style count : ℕ} {rate low high : ℝ} {xs : List ℝ}
    {cs : List ℕ} {ds : List FixedBounds} (length : ds.length = count)
    (h : ∀ n < count, melPassed size rate style low high count n = cs.getD n 0 ∧
      Fixed (melDeterminant size rate style low high count n xs) (ds.getD n (0, 0)))
    {n : ℕ} (hn : n < count) {l : FixedBounds}
    (hd : LogEnergyAtCertificate (ds.map FixedBounds.toRat) n l) :
    Fixed (melLogDeterminant size rate style low high count n xs) l := by
  have he : List.Forall₂ Between
      ((List.range count).map fun n => melDeterminant size rate style low high count n xs)
      (ds.map FixedBounds.toRat) := by
    rw [List.forall₂_map_right_iff]
    exact forall₂_map_range (R := Fixed) (0, 0) length fun n hn => (h n hn).2
  have := fixed_logFloored_at he (by simpa [length] using hn) hd
  rw [List.getD_eq_getElem _ _ (by simpa using hn), List.getElem_map, List.getElem_range,
    ← largestDeterminant_mel] at this
  exact this

/-- The bounds of 2π. -/
def twoPiBounds : ℚ × ℚ := Bounds.mul (Bounds.exactly 2) piBounds

/-- Two rationals either side of the logarithm of 2π. -/
def logTwoPiBounds : ℚ × ℚ :=
  (18378770664093454835606594728112328827481 / 10 ^ 40,
    18378770664093454835606594728112376766975 / 10 ^ 40)

theorem between_logTwoPi : Between (Real.log (2 * Real.pi)) logTwoPiBounds := by
  have two : Between (2 : ℝ) (Bounds.exactly 2) := by
    have := between_exactly 2
    push_cast at this
    exact this
  have inner := between_logarithm (between_mul two between_pi)
    (by decide +kernel : 0 < twoPiBounds.1)
  have below : logTwoPiBounds.1 ≤ (Bounds.logarithm twoPiBounds).1 := by decide +kernel
  have above : (Bounds.logarithm twoPiBounds).2 ≤ logTwoPiBounds.2 := by decide +kernel
  exact ⟨le_trans (by exact_mod_cast below) inner.1, le_trans inner.2 (by exact_mod_cast above)⟩

theorem log_two_pi_e : Real.log (2 * Real.pi * Real.exp 1) = Real.log (2 * Real.pi) + 1 := by
  rw [Real.log_mul (by positivity) (Real.exp_pos 1).ne', Real.log_exp]


/-- The bounds of each band entropy from the count of the bins that its filter passes and the
integers either side of its log determinant. -/
def bandEntropiesOf (cs : List ℕ) (ls : List FixedBounds) : List (ℚ × ℚ) :=
  List.zipWith (fun c l =>
    if c = 0 then Bounds.exactly 0
    else Bounds.add (Bounds.add logTwoPiBounds (Bounds.exactly 1))
      (Bounds.mul (Bounds.exactly (1 / 2)) l.toRat)) cs ls

theorem getD_zipWith {α β γ : Type*} (f : α → β → γ) {as : List α} {bs : List β} {n : ℕ}
    (ha : n < as.length) (hb : n < bs.length) (da : α) (db : β) (d : γ) :
    (List.zipWith f as bs).getD n d = f (as.getD n da) (bs.getD n db) := by
  rw [List.getD_eq_getElem _ _ (by simp [ha, hb]), List.getD_eq_getElem _ _ ha,
    List.getD_eq_getElem _ _ hb, List.getElem_zipWith]

/-- The largest determinant of a complex spectrum through the mel filterbank is above 0 when the
lower bound of the largest of the integers either side of each determinant is. -/
theorem largestDeterminant_pos {size style count : ℕ} {rate low high : ℝ} {xs : List ℝ}
    {ds : List FixedBounds} (determinants : ds.length = count)
    (h : ∀ n < count,
      Fixed (melDeterminant size rate style low high count n xs) (ds.getD n (0, 0)))
    (hd : 0 < ((ds.map FixedBounds.toRat).foldr Bounds.max (Bounds.exactly 0)).1) :
    0 < largestDeterminant (melFilterbank size rate style low high count) xs := by
  have he : List.Forall₂ Between
      ((List.range count).map fun n => melDeterminant size rate style low high count n xs)
      (ds.map FixedBounds.toRat) := by
    rw [List.forall₂_map_right_iff]
    exact forall₂_map_range (R := Fixed) (0, 0) determinants h
  rw [largestDeterminant_mel]
  exact lt_of_lt_of_le (by exact_mod_cast hd) (between_foldr_max he).1

/-- Each band entropy of a complex spectrum that the mel filterbank gives is between the bounds
that the count of the bins and the integers either side of the log determinant of its filter
give, where the largest determinant is above 0. -/
theorem between_mmbses {size style count : ℕ} {rate low high : ℝ} {xs : List ℝ} {cs : List ℕ}
    {ls : List FixedBounds} (counts : cs.length = count)
    (h : ∀ n < count, melPassed size rate style low high count n = cs.getD n 0)
    (logs : ls.length = count)
    (hl : ∀ n < count,
      Fixed (melLogDeterminant size rate style low high count n xs) (ls.getD n (0, 0)))
    (above : 0 < largestDeterminant (melFilterbank size rate style low high count) xs) :
    List.Forall₂ Between (mmbses size rate style low high count xs) (bandEntropiesOf cs ls) := by
  have constant : Between (Real.log (2 * Real.pi * Real.exp 1))
      (Bounds.add logTwoPiBounds (Bounds.exactly 1)) := by
    rw [log_two_pi_e]
    have one := between_exactly 1
    push_cast at one
    exact between_add between_logTwoPi one
  have half : Between (1 / 2 : ℝ) (Bounds.exactly (1 / 2)) := by
    have := between_exactly (1 / 2)
    push_cast at this
    exact this
  unfold mmbses bandEntropies
  simp only [above, ↓reduceIte]
  unfold melFilterbank
  rw [triangles_eq_map, List.map_map]
  refine forall₂_map_range (Bounds.exactly 0) (by simp [bandEntropiesOf, counts, logs])
    fun n hn => ?_
  unfold bandEntropiesOf
  rw [getD_zipWith _ (counts ▸ hn) (logs ▸ hn) 0 (0, 0)]
  have count := h n hn
  unfold melPassed at count
  simp only [Function.comp, count]
  by_cases none : cs.getD n 0 = 0
  · simp only [none, ↓reduceIte]
    have := between_exactly 0
    push_cast at this
    exact this
  · simp only [none, ↓reduceIte]
    exact between_add constant (between_mul half (hl n hn))

/-- The band entropies of a complex spectrum that the mel filterbank gives are within the
expected values when the bounds that the count of the bins and the integers either side of
the log determinant of each filter give are, and the lower bound of the largest determinant
is above 0. -/
theorem mmbses_within {size style count : ℕ} {rate low high : ℝ} {xs : List ℝ} {cs : List ℕ}
    {ds ls : List FixedBounds} {expected : List (ℚ × ℚ)} (counts : cs.length = count)
    (determinants : ds.length = count)
    (h : ∀ n < count, melPassed size rate style low high count n = cs.getD n 0 ∧
      Fixed (melDeterminant size rate style low high count n xs) (ds.getD n (0, 0)))
    (logs : ls.length = count)
    (hl : ∀ n < count,
      Fixed (melLogDeterminant size rate style low high count n xs) (ls.getD n (0, 0)))
    (hd : 0 < ((ds.map FixedBounds.toRat).foldr Bounds.max (Bounds.exactly 0)).1 ∧
      BoundsWithin (bandEntropiesOf cs ls) expected) :
    EachWithin (mmbses size rate style low high count xs) expected :=
  eachWithin_of_between
    (between_mmbses counts (fun n hn => (h n hn).1) logs hl
      (largestDeterminant_pos determinants (fun n hn => (h n hn).2) hd.1))
    hd.2

/-! ## The gammatone filterbank -/

/-- A frequency in hertz on the ERB-rate scale of Glasberg and Moore. -/
noncomputable def erbRateOfHertz (f : ℝ) : ℝ := Real.log (1 + 437 / 100000 * f)

/-- An ERB rate in hertz. -/
noncomputable def hertzOfErbRate (e : ℝ) : ℝ := (Real.exp e - 1) * (100000 / 437)

/-- Centre `i` of the centres from `low` to `high` equally spaced on the ERB-rate scale,
`steps` steps apart. -/
noncomputable def gammatoneCentre (low high : ℝ) (steps i : ℕ) : ℝ :=
  hertzOfErbRate (erbRateOfHertz low + i * ((erbRateOfHertz high - erbRateOfHertz low) / steps))

section Field

variable {α : Type*} [Field α]

/-- The equivalent rectangular bandwidth at a frequency. -/
def erbBandwidth (f : α) : α := 247 / 10 * (437 / 100000 * f + 1)

/-- The power response at `f` of a fourth-order gammatone filter centred at `centre`, whose
bandwidth parameter is 1.019 times the equivalent rectangular bandwidth there. -/
def gammatoneGain (centre f : α) : α :=
  1 / (1 + ((f - centre) / (1019 / 1000 * erbBandwidth centre)) ^ 2) ^ 4

/-- `count` gammatone filters, filter `n` centred at `centre n`, each with a gain at each of the
`size / 2` bins of a transform of `size` points at the sample rate `rate`. -/
def gammatones (centre : ℕ → α) (size : ℕ) (rate : α) (count : ℕ) : List (List α) :=
  (List.range count).map fun n =>
    (List.range (size / 2)).map fun (k : ℕ) => gammatoneGain (centre n) ((k : α) * rate / (size : α))

end Field

/-- The filterbank that `xtract_init_gammatone_filterbank()` builds: `count` gammatone filters
centred on points equally spaced on the ERB-rate scale from `low` to `high`. -/
noncomputable def gammatoneFilterbank (size : ℕ) (rate low high : ℝ) (count : ℕ) :
    List (List ℝ) :=
  gammatones (gammatoneCentre low high (count - 1)) size rate count

/-- The log energies of a power spectrum that the gammatone filterbank passes. -/
noncomputable def gammatoneSpectrogram (size : ℕ) (rate low high : ℝ) (count : ℕ)
    (ps : List ℝ) : List ℝ :=
  logEnergies (gammatoneFilterbank size rate low high count) ps

/-- The cepstral coefficients of a power spectrum that the gammatone filterbank gives. -/
noncomputable def gfcc (size : ℕ) (rate low high : ℝ) (count : ℕ) (ps : List ℝ) : List ℝ :=
  cepstrum (gammatoneFilterbank size rate low high count) ps

/-- A centre on the ERB-rate scale is a root of a product of powers of rationals. -/
theorem gammatoneCentre_eq_root {low high : ℝ} (hlow : 0 ≤ low) (hhigh : 0 ≤ high) {steps i : ℕ}
    (hs : 0 < steps) (hi : i ≤ steps) :
    gammatoneCentre low high steps i =
      (((1 + 437 / 100000 * low) ^ (steps - i) * (1 + 437 / 100000 * high) ^ i) ^
        ((1 : ℝ) / steps) - 1) * (100000 / 437) := by
  have ha : 0 < 1 + 437 / 100000 * low := by positivity
  have hb : 0 < 1 + 437 / 100000 * high := by positivity
  have hsr : (steps : ℝ) ≠ 0 := by exact_mod_cast hs.ne'
  unfold gammatoneCentre hertzOfErbRate erbRateOfHertz
  rw [Real.rpow_def_of_pos (by positivity), Real.log_mul (by positivity) (by positivity),
    Real.log_pow, Real.log_pow, Nat.cast_sub hi]
  congr 3
  field_simp
  ring

/-- The bounds of centre `i` that the bounds of its root give. -/
def centreAt (roots : List (ℚ × ℚ)) (i : ℕ) : ℚ × ℚ :=
  (((roots.getD i (0, 0)).1 - 1) * (100000 / 437), ((roots.getD i (0, 0)).2 - 1) * (100000 / 437))

theorem between_gammatoneCentre {low high : ℚ} (hlow : 0 ≤ low) (hhigh : 0 ≤ high) {steps : ℕ}
    (hs : 0 < steps) {roots : List (ℚ × ℚ)}
    (h : RootsCertificate (1 + 437 / 100000 * low) (1 + 437 / 100000 * high) steps roots) {i : ℕ}
    (hi : i < steps + 1) :
    Between (gammatoneCentre low high steps i) (centreAt roots i) := by
  obtain ⟨h1, h2, lower, upper⟩ := h i hi
  have hl : (0 : ℝ) ≤ low := by exact_mod_cast hlow
  have hh : (0 : ℝ) ≤ high := by exact_mod_cast hhigh
  rw [gammatoneCentre_eq_root hl hh hs (by omega)]
  have product : (0 : ℝ) ≤ (1 + 437 / 100000 * (low : ℝ)) ^ (steps - i) *
      (1 + 437 / 100000 * (high : ℝ)) ^ i := by positivity
  have lower' := (Rat.cast_le (K := ℝ)).mpr lower
  have upper' := (Rat.cast_le (K := ℝ)).mpr upper
  push_cast at lower' upper'
  have root := between_root hs product h1 h2 lower' upper'
  unfold centreAt
  constructor
  · push_cast
    linarith [root.1]
  · push_cast
    linarith [root.2]

/-- The gain of a gammatone filter centred at `centre` at each bin. -/
def gammatoneRow {α : Type*} [Field α] (centre : α) (size : ℕ) (rate : α) : List α :=
  (List.range (size / 2)).map fun (k : ℕ) => gammatoneGain centre ((k : α) * rate / (size : α))

theorem gammatones_eq_map {α : Type*} [Field α] (centre : ℕ → α) (size : ℕ) (rate : α) (count : ℕ) :
    gammatones centre size rate count =
      (List.range count).map fun n => gammatoneRow (centre n) size rate :=
  rfl

/-- The distance of a frequency from a centre over the width of the filter there. -/
noncomputable def gammatoneRatio (c f : ℝ) : ℝ :=
  (max (f - c) 0 + max (c - f) 0) * (1 / (1019 / 1000 * erbBandwidth c))

theorem gammatoneGain_eq_ratio (c f : ℝ) :
    gammatoneGain c f =
      1 / ((1 + gammatoneRatio c f * gammatoneRatio c f) *
          (1 + gammatoneRatio c f * gammatoneRatio c f) *
        ((1 + gammatoneRatio c f * gammatoneRatio c f) *
          (1 + gammatoneRatio c f * gammatoneRatio c f))) := by
  have distance : max (f - c) 0 + max (c - f) 0 = |f - c| := by
    rcases le_total c f with h | h
    · rw [max_eq_left (sub_nonneg.mpr h), max_eq_right (sub_nonpos.mpr h), add_zero,
        abs_of_nonneg (sub_nonneg.mpr h)]
    · rw [max_eq_right (sub_nonpos.mpr h), max_eq_left (sub_nonneg.mpr h), zero_add,
        abs_of_nonpos (sub_nonpos.mpr h), neg_sub]
  have square : gammatoneRatio c f * gammatoneRatio c f =
      ((f - c) / (1019 / 1000 * erbBandwidth c)) ^ 2 := by
    unfold gammatoneRatio
    rw [distance, div_pow, ← sq_abs (f - c)]
    ring
  rw [square]
  unfold gammatoneGain
  ring

theorem width_cast (c : ℝ) :
    1019 / 1000 * erbBandwidth c =
      ((1019 / 1000 : ℚ) : ℝ) *
        (((247 / 10 : ℚ) : ℝ) * (((437 / 100000 : ℚ) : ℝ) * c + ((1 : ℚ) : ℝ))) := by
  unfold erbBandwidth
  push_cast
  ring

/-- The bounds of the width of a filter from those of its centre. -/
def widthNat (centre : NatBounds) : NatBounds :=
  NatBounds.mul (NatBounds.ofRat (1019 / 1000)) (NatBounds.mul (NatBounds.ofRat (247 / 10))
    (NatBounds.add (NatBounds.mul (NatBounds.ofRat (437 / 100000)) centre) (NatBounds.ofRat 1)))

/-- The bounds of the distance of a frequency from a centre over the width, from the bounds
of 1 over the width. -/
def ratioNat (centre inverse f : NatBounds) : NatBounds :=
  NatBounds.mul (NatBounds.add (NatBounds.sub f centre) (NatBounds.sub centre f)) inverse

/-- The bounds of one more than the square of a number. -/
def spreadNat (ratio : NatBounds) : NatBounds :=
  NatBounds.add (NatBounds.ofRat 1) (NatBounds.mul ratio ratio)

/-- The bounds of the fourth power of a number. -/
def fourthNat (s : NatBounds) : NatBounds := NatBounds.mul (NatBounds.mul s s) (NatBounds.mul s s)

/-- The bounds of a gain of a gammatone filter, from those of its centre, of 1 over its width
and of the frequency. -/
def gammatoneNat (centre inverse f : NatBounds) : NatBounds :=
  NatBounds.inv (fourthNat (spreadNat (ratioNat centre inverse f)))

theorem scale_le_mul {a b : NatBounds} (ha : 2 ^ fixedBits ≤ a.1) (hb : 2 ^ fixedBits ≤ b.1) :
    2 ^ fixedBits ≤ (NatBounds.mul a b).1 := by
  unfold NatBounds.mul
  dsimp only
  rw [Nat.shiftRight_eq_div_pow]
  exact (Nat.le_div_iff_mul_le (Nat.two_pow_pos _)).mpr (Nat.mul_le_mul ha hb)

theorem scale_le_spread (ratio : NatBounds) : 2 ^ fixedBits ≤ (spreadNat ratio).1 := by
  have one : (NatBounds.ofRat 1).1 = 2 ^ fixedBits := by decide +kernel
  unfold spreadNat NatBounds.add
  dsimp only
  rw [one]
  exact Nat.le_add_right _ _

theorem fixedNat_one : FixedNat (1 : ℝ) (NatBounds.ofRat 1) :=
  Rat.cast_one (α := ℝ) ▸ fixedNat_ofRat_of_nonneg zero_le_one

theorem fixedNat_gammatone {c f : ℝ} {centre inverse fb : NatBounds} (hc : FixedNat c centre)
    (hf : FixedNat f fb) (hi : FixedNat (1 / (1019 / 1000 * erbBandwidth c)) inverse) :
    FixedNat (gammatoneGain c f) (gammatoneNat centre inverse fb) := by
  rw [gammatoneGain_eq_ratio]
  have ratio : FixedNat (gammatoneRatio c f) (ratioNat centre inverse fb) :=
    fixedNat_mul (fixedNat_add (fixedNat_sub hf hc) (fixedNat_sub hc hf)) hi
  have spread := fixedNat_add fixedNat_one (fixedNat_mul ratio ratio)
  have least := scale_le_spread (ratioNat centre inverse fb)
  exact fixedNat_inv (fixedNat_mul (fixedNat_mul spread spread) (fixedNat_mul spread spread))
    (lt_of_lt_of_le (Nat.two_pow_pos _)
      (scale_le_mul (scale_le_mul least least) (scale_le_mul least least)))

theorem fixedNat_width {c : ℝ} {centre : NatBounds} (hc : FixedNat c centre) :
    FixedNat (1019 / 1000 * erbBandwidth c) (widthNat centre) :=
  width_cast c ▸ fixedNat_mul (fixedNat_ofRat_of_nonneg (by norm_num))
    (fixedNat_mul (fixedNat_ofRat_of_nonneg (by norm_num))
      (fixedNat_add (fixedNat_mul (fixedNat_ofRat_of_nonneg (by norm_num)) hc)
        (fixedNat_ofRat_of_nonneg (by norm_num))))

/-- The bounds of the gain of a gammatone filter at each bin, from the bounds of its centre. -/
def gammatoneRowNat (centre : NatBounds) (size : ℕ) (rate : ℚ) : List NatBounds :=
  (List.range (size / 2)).map fun (k : ℕ) =>
    gammatoneNat centre (NatBounds.inv (widthNat centre))
      (NatBounds.ofRat ((k : ℚ) * rate / (size : ℚ)))

theorem fixedNat_gammatoneRow {c : ℝ} {centre : NatBounds} {size : ℕ} {rate : ℚ}
    (hc : FixedNat c centre) (hrate : 0 ≤ rate) (wide : 0 < (widthNat centre).1) :
    List.Forall₂ FixedNat (gammatoneRow c size (rate : ℝ)) (gammatoneRowNat centre size rate) := by
  unfold gammatoneRow gammatoneRowNat
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro k _
  exact fixedNat_gammatone hc (fixedNat_frequency k size hrate)
    (fixedNat_inv (fixedNat_width hc) wide)

/-- The natural numbers either side of centre `i` of the gammatone filterbank. -/
def centreNat (roots : List (ℚ × ℚ)) (i : ℕ) : NatBounds :=
  NatBounds.ofFixed (FixedBounds.ofBounds (centreAt roots i))

theorem fixedNat_gammatoneCentres {low high : ℚ} (hlow : 0 ≤ low) (hhigh : 0 ≤ high) {count : ℕ}
    (hs : 0 < count - 1) {roots : List (ℚ × ℚ)}
    (hr : RootsCertificate (1 + 437 / 100000 * low) (1 + 437 / 100000 * high) (count - 1) roots)
    (positive : ∀ i < count, 0 ≤ (FixedBounds.ofBounds (centreAt roots i)).1) :
    ∀ i < count,
      FixedNat (gammatoneCentre (low : ℝ) (high : ℝ) (count - 1) i) (centreNat roots i) :=
  fun i hi =>
    fixedNat_ofFixed (fixed_ofBounds (between_gammatoneCentre hlow hhigh hs hr (by omega)))
      (positive i hi)

/-- The energy that filter `n` of the gammatone filterbank passes. -/
noncomputable def gammatoneEnergy (size : ℕ) (rate low high : ℝ) (count n : ℕ) (ps : List ℝ) : ℝ :=
  filterEnergy (gammatoneRow (gammatoneCentre low high (count - 1) n) size rate) ps

/-- Filter `n` is one of `count`, the sample rate is at least 0 and the lower bound of the
width of the filter is above 0. -/
def GammatoneRowCertificate (centres : ℕ → NatBounds) (rate : ℚ) (count n : ℕ) : Prop :=
  n < count ∧ 0 ≤ rate ∧ 0 < (widthNat (centres n)).1

instance (centres : ℕ → NatBounds) (rate : ℚ) (count n : ℕ) :
    Decidable (GammatoneRowCertificate centres rate count n) := by
  unfold GammatoneRowCertificate
  infer_instance

theorem gammatoneEnergy_fixed {size count n : ℕ} {rate : ℚ} {low high : ℝ} {qs : List ℚ}
    {centres : ℕ → NatBounds}
    (hp : ∀ i < count, FixedNat (gammatoneCentre low high (count - 1) i) (centres i))
    (hd : GammatoneRowCertificate centres rate count n) :
    Fixed (gammatoneEnergy size (rate : ℝ) low high count n (qs.map (↑)))
      (energyFixed (gammatoneRowNat (centres n) size rate) qs) :=
  fixed_filterEnergy (fixedNat_gammatoneRow (hp n hd.1) hd.2.1 hd.2.2) qs

theorem between_gammatoneEnergies {size count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds : List FixedBounds} (length : bounds.length = count)
    (h : ∀ n < count, Fixed (gammatoneEnergy size rate low high count n ps) (bounds.getD n (0, 0))) :
    List.Forall₂ Between (energies (gammatoneFilterbank size rate low high count) ps)
      (bounds.map FixedBounds.toRat) := by
  unfold energies gammatoneFilterbank
  rw [gammatones_eq_map, List.map_map]
  refine forall₂_map_range (FixedBounds.toRat (0, 0)) (by simpa using length) fun n hn => ?_
  rw [List.getD_map]
  exact h n hn

/-- The energies of a power spectrum that the gammatone filterbank passes are within the
expected values when the integers either side of each are. -/
theorem gammatoneEnergies_within {size count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds : List FixedBounds} {expected : List (ℚ × ℚ)} (length : bounds.length = count)
    (h : ∀ n < count, Fixed (gammatoneEnergy size rate low high count n ps) (bounds.getD n (0, 0)))
    (hd : BoundsWithin (bounds.map FixedBounds.toRat) expected) :
    EachWithin (energies (gammatoneFilterbank size rate low high count) ps) expected :=
  eachWithin_of_between (between_gammatoneEnergies length h) hd

theorem gammatoneSpectrogram_length (size : ℕ) (rate low high : ℝ) (count : ℕ) (ps : List ℝ) :
    (gammatoneSpectrogram size rate low high count ps).length = count := by
  simp [gammatoneSpectrogram, logEnergies, energies, gammatoneFilterbank, gammatones]

/-- A log energy of the gammatone filterbank is between two integers at the scale that the
bounds of its logarithm are between. -/
theorem gammatoneSpectrogram_fixed_at {size count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds : List FixedBounds} (length : bounds.length = count)
    (h : ∀ n < count,
      Fixed (gammatoneEnergy size rate low high count n ps) (bounds.getD n (0, 0)))
    {n : ℕ} (hn : n < count) {l : FixedBounds}
    (hd : LogEnergyAtCertificate (bounds.map FixedBounds.toRat) n l) :
    Fixed ((gammatoneSpectrogram size rate low high count ps).getD n 0) l :=
  fixed_logEnergy_at (between_gammatoneEnergies length h) (by simpa [length] using hn) hd

/-- The log energies that the gammatone filterbank passes of a power spectrum are within the
expected values when the integers either side of each are. -/
theorem gammatoneSpectrogram_within {size count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {ls : List FixedBounds} {expected : List (ℚ × ℚ)} (length : ls.length = count)
    (h : ∀ n < count,
      Fixed ((gammatoneSpectrogram size rate low high count ps).getD n 0) (ls.getD n (0, 0)))
    (hd : BoundsWithin (ls.map FixedBounds.toRat) expected) :
    EachWithin (gammatoneSpectrogram size rate low high count ps) expected := by
  refine eachWithin_of_between ?_ hd
  rw [List.forall₂_map_right_iff]
  exact forall₂_of_getD (R := Fixed) 0 (0, 0) (by rw [gammatoneSpectrogram_length, length])
    (by rwa [length])

/-- The cepstral coefficients of a power spectrum that the gammatone filterbank gives are within
the expected values when the cosine transform of the integers either side of each log energy
is. -/
theorem gfcc_within {size count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds ls table : List FixedBounds} {expected : List (ℚ × ℚ)}
    (length : bounds.length = count)
    (h : ∀ n < count,
      Fixed (gammatoneEnergy size rate low high count n ps) (bounds.getD n (0, 0)))
    (logs : ls.length = count)
    (hl : ∀ n < count,
      Fixed ((gammatoneSpectrogram size rate low high count ps).getD n 0) (ls.getD n (0, 0)))
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : FixedBounds) => Fixed (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : 0 < ((bounds.map FixedBounds.toRat).foldr Bounds.max (Bounds.exactly 0)).1 ∧
      BoundsWithin ((List.range count).map fun k => (dctFixedOf ls table k).toRat) expected) :
    EachWithin (gfcc size rate low high count ps) expected :=
  cepstrum_within_of_logs (between_gammatoneEnergies length h)
    (forall₂_of_getD 0 (0, 0)
      ((gammatoneSpectrogram_length size rate low high count ps).trans logs.symm) (by rwa [logs]))
    logs hcos hd

/-!
## Invariance

The laws that `invariance` states for `filterbank_energies`,
`mel_spectrogram`, `gammatone_spectrogram`, `mfcc`, `gfcc`,
`spectral_subband_centroids` and `mmbses` in `src/features.json`: the data
times a level times every energy by it; a level above 0 times the floor by it
too, which adds the logarithm of the level to each log energy, and to each
cepstral coefficient the logarithm times that coefficient of the cosine
transform of ones; the amplitudes of a spectrum times a level
other than 0 times both sums of a centroid by it, and leave the centroid; a
complex spectrum times a level other than 0 times every determinant and the
floor by the fourth power of the level, which adds twice the logarithm of its
magnitude to the entropy of each filter that passes a bin. They hold for any
gains, and all but the energies and the centroids for data that has a result.
-/

/-- `level`: unit. -/
theorem energies_level (gains : List (List ℝ)) (ps : List ℝ) (level : ℝ) :
    energies gains (ps.map (level * ·)) = (energies gains ps).map (level * ·) := by
  have row : ∀ (g ps : List ℝ),
      (List.zipWith (· * ·) g (ps.map (level * ·))).sum = level * (List.zipWith (· * ·) g ps).sum := by
    intro g
    induction g with
    | nil => simp
    | cons a g ih =>
      intro ps
      cases ps with
      | nil => simp
      | cons p rest =>
        simp only [List.map_cons, List.zipWith_cons_cons, List.sum_cons, ih]
        ring
  unfold energies
  rw [List.map_map]
  exact List.map_congr_left fun g _ => row g ps

/-- `level`: log. -/
theorem logEnergies_level (gains : List (List ℝ)) (ps : List ℝ) {level : ℝ} (h : 0 < level)
    (result : 0 < (energies gains ps).foldr max 0) :
    logEnergies gains (ps.map (level * ·)) = (logEnergies gains ps).map (Real.log level + ·) := by
  unfold logEnergies
  rw [energies_level, foldr_max_scale _ h.le, List.map_map, List.map_map]
  apply List.map_congr_left
  intro e _
  have floor : 0 < (energies gains ps).foldr max 0 / 2 ^ 52 := by positivity
  have taken : 0 < max e ((energies gains ps).foldr max 0 / 2 ^ 52) :=
    lt_of_lt_of_le floor (le_max_right _ _)
  simp only [Function.comp_apply]
  rw [mul_div_assoc, ← mul_max_of_nonneg _ _ h.le, Real.log_mul h.ne' taken.ne']

/-- `level`: log. -/
theorem melSpectrogram_level (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count : ℕ)
    (ps : List ℝ) {level : ℝ} (h : 0 < level)
    (result : 0 < (energies (melFilterbank size rate style low high count) ps).foldr max 0) :
    melSpectrogram size rate style low high count (ps.map (level * ·)) =
      (melSpectrogram size rate style low high count ps).map (Real.log level + ·) :=
  logEnergies_level _ _ h result

theorem dctSum_shift (xs : List ℝ) (c : ℝ) (f : ℕ → ℝ) (start : ℕ) :
    (((xs.map (c + ·)).zipIdx start).map fun p => p.1 * f p.2).sum =
      ((xs.zipIdx start).map fun p => p.1 * f p.2).sum +
        c * (((List.replicate xs.length (1 : ℝ)).zipIdx start).map fun p => p.1 * f p.2).sum := by
  induction xs generalizing start with
  | nil => simp
  | cons x rest ih =>
    simp only [List.map_cons, List.zipIdx_cons, List.sum_cons, List.length_cons,
      List.replicate_succ, ih]
    ring

theorem dct_shift (xs : List ℝ) (c : ℝ) :
    dct (xs.map (c + ·)) =
      List.zipWith (· + ·) (dct xs) ((dct (List.replicate xs.length 1)).map (c * ·)) := by
  unfold dct
  rw [List.length_map, List.length_replicate, List.map_map, List.zipWith_map,
    List.zipWith_self]
  apply List.map_congr_left
  intro k _
  unfold dctAt
  rw [List.length_map, List.length_replicate, Function.comp_apply]
  exact dctSum_shift xs c
    (fun (n : ℕ) => Real.cos (Real.pi * k * (2 * n + 1) / (2 * xs.length))) 0

/-- `level`: log. -/
theorem cepstrum_level (gains : List (List ℝ)) (ps : List ℝ) {level : ℝ} (h : 0 < level)
    (result : 0 < (energies gains ps).foldr max 0) :
    cepstrum gains (ps.map (level * ·)) =
      List.zipWith (· + ·) (cepstrum gains ps)
        ((dct (List.replicate gains.length 1)).map (Real.log level * ·)) := by
  have scaled : 0 < (energies gains (ps.map (level * ·))).foldr max 0 := by
    rw [energies_level, foldr_max_scale _ h.le]
    positivity
  have count : (logEnergies gains ps).length = gains.length := by
    simp [logEnergies, energies]
  unfold cepstrum
  simp only [scaled, result, ↓reduceIte]
  rw [logEnergies_level gains ps h result, dct_shift, count]

/-- `level`: log. -/
theorem mfcc_level (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count : ℕ) (ps : List ℝ)
    {level : ℝ} (h : 0 < level)
    (result : 0 < (energies (melFilterbank size rate style low high count) ps).foldr max 0) :
    mfcc size rate style low high count (ps.map (level * ·)) =
      List.zipWith (· + ·) (mfcc size rate style low high count ps)
        ((dct (List.replicate (melFilterbank size rate style low high count).length 1)).map
          (Real.log level * ·)) :=
  cepstrum_level _ _ h result

theorem binSum_scale (g : List ℝ) (bs : List (ℝ × ℝ)) (level : ℝ) (f : ℝ → ℝ → ℝ → ℝ)
    (linear : ∀ w a x, f w (level * a) x = level * f w a x) :
    (List.zipWith (fun w bin => f w bin.1 bin.2) g (bs.map (Prod.map (level * ·) id))).sum =
      level * (List.zipWith (fun w bin => f w bin.1 bin.2) g bs).sum := by
  induction g generalizing bs with
  | nil => simp
  | cons w rest ih =>
    cases bs with
    | nil => simp
    | cons bin others =>
      simp only [List.map_cons, List.zipWith_cons_cons, List.sum_cons, ih, Prod.map_fst,
        Prod.map_snd, id, linear]
      ring

/-- `level`: unit. -/
theorem subbandCentroids_level (gains : List (List ℝ)) (xs : List ℝ) {level : ℝ}
    (h : level ≠ 0) :
    subbandCentroids gains (amplitudesTimes level xs) = subbandCentroids gains xs := by
  unfold subbandCentroids
  rw [bins_amplitudesTimes]
  apply List.map_congr_left
  intro g _
  have weights := binSum_scale g (bins xs) level (fun w a _ => w * a) (fun _ _ _ => by ring)
  have weighted := binSum_scale g (bins xs) level (fun w a x => x * (w * a)) (fun _ _ _ => by ring)
  beta_reduce at weights weighted
  rw [weights, weighted, mul_div_mul_left _ _ h]
  simp only [mul_eq_zero, h, false_or]

/-- `level`: unit. -/
theorem spectralSubbandCentroids_level (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ)
    (count : ℕ) (xs : List ℝ) {level : ℝ} (h : level ≠ 0) :
    spectralSubbandCentroids size rate style low high count (amplitudesTimes level xs) =
      spectralSubbandCentroids size rate style low high count xs :=
  subbandCentroids_level _ _ h

theorem pairSum_scale (g : List ℝ) (ps : List (ℝ × ℝ)) (level : ℝ) (f : ℝ → ℝ × ℝ → ℝ)
    (quadratic : ∀ w (p : ℝ × ℝ), f w (level * p.1, level * p.2) = level ^ 2 * f w p) :
    (List.zipWith f g (ps.map (Prod.map (level * ·) (level * ·)))).sum =
      level ^ 2 * (List.zipWith f g ps).sum := by
  induction g generalizing ps with
  | nil => simp
  | cons w rest ih =>
    cases ps with
    | nil => simp
    | cons p others =>
      simp only [List.map_cons, List.zipWith_cons_cons, List.sum_cons, ih]
      rw [show Prod.map (level * ·) (level * ·) p = (level * p.1, level * p.2) from rfl,
        quadratic]
      ring

theorem determinant_scale (g : List ℝ) (ps : List (ℝ × ℝ)) (level : ℝ) :
    determinant g (ps.map (Prod.map (level * ·) (level * ·))) = level ^ 4 * determinant g ps := by
  unfold determinant
  rw [pairSum_scale g ps level (fun w p => w * p.1 * (w * p.1)) (fun _ _ => by ring),
    pairSum_scale g ps level (fun w p => w * p.2 * (w * p.2)) (fun _ _ => by ring),
    pairSum_scale g ps level (fun w p => w * p.1 * (w * p.2)) (fun _ _ => by ring)]
  ring

/-- `level`: log. -/
theorem bandEntropies_level (gains : List (List ℝ)) (xs : List ℝ) {level : ℝ} (h : level ≠ 0)
    (result : 0 < largestDeterminant gains xs) :
    bandEntropies gains (xs.map (level * ·)) =
      List.zipWith (fun e g => if passed g = 0 then e else e + 2 * Real.log |level|)
        (bandEntropies gains xs) gains := by
  have pairs : bins (xs.map (level * ·)) = (bins xs).map (Prod.map (level * ·) (level * ·)) :=
    bins_map _ _
  have power : 0 < level ^ 4 := by positivity
  have largest : largestDeterminant gains (xs.map (level * ·)) =
      level ^ 4 * largestDeterminant gains xs := by
    unfold largestDeterminant
    have each : (gains.map fun g => determinant g (bins (xs.map (level * ·)))) =
        (gains.map fun g => determinant g (bins xs)).map (level ^ 4 * ·) := by
      rw [List.map_map]
      apply List.map_congr_left
      intro g _
      rw [pairs, determinant_scale]
      rfl
    rw [each, foldr_max_scale _ power.le]
  have scaled : 0 < largestDeterminant gains (xs.map (level * ·)) := by
    rw [largest]
    positivity
  unfold bandEntropies
  simp only [scaled, result, ↓reduceIte]
  rw [List.zipWith_map_left, List.zipWith_self]
  apply List.map_congr_left
  intro g _
  by_cases none : passed g = 0
  · simp [none]
  · have floor : 0 < largestDeterminant gains xs / 2 ^ 52 := by positivity
    have taken : 0 < max (determinant g (bins xs)) (largestDeterminant gains xs / 2 ^ 52) :=
      lt_of_lt_of_le floor (le_max_right _ _)
    simp only [none, ↓reduceIte]
    rw [pairs, determinant_scale, largest, mul_div_assoc, ← mul_max_of_nonneg _ _ power.le,
      Real.log_mul power.ne' taken.ne', Real.log_pow, Real.log_abs]
    push_cast
    ring

/-- `level`: log. -/
theorem mmbses_level (size : ℕ) (rate : ℝ) (style : ℕ) (low high : ℝ) (count : ℕ) (xs : List ℝ)
    {level : ℝ} (h : level ≠ 0)
    (result : 0 < largestDeterminant (melFilterbank size rate style low high count) xs) :
    mmbses size rate style low high count (xs.map (level * ·)) =
      List.zipWith (fun e g => if passed g = 0 then e else e + 2 * Real.log |level|)
        (mmbses size rate style low high count xs) (melFilterbank size rate style low high count) :=
  bandEntropies_level _ _ h result

/-- `level`: log. -/
theorem gammatoneSpectrogram_level (size : ℕ) (rate low high : ℝ) (count : ℕ) (ps : List ℝ)
    {level : ℝ} (h : 0 < level)
    (result : 0 < (energies (gammatoneFilterbank size rate low high count) ps).foldr max 0) :
    gammatoneSpectrogram size rate low high count (ps.map (level * ·)) =
      (gammatoneSpectrogram size rate low high count ps).map (Real.log level + ·) :=
  logEnergies_level _ _ h result

/-- `level`: log. -/
theorem gfcc_level (size : ℕ) (rate low high : ℝ) (count : ℕ) (ps : List ℝ) {level : ℝ}
    (h : 0 < level)
    (result : 0 < (energies (gammatoneFilterbank size rate low high count) ps).foldr max 0) :
    gfcc size rate low high count (ps.map (level * ·)) =
      List.zipWith (· + ·) (gfcc size rate low high count ps)
        ((dct (List.replicate (gammatoneFilterbank size rate low high count).length 1)).map
          (Real.log level * ·)) :=
  cepstrum_level _ _ h result

/-!
## Records at a level

A record of a series times a level takes the integers either side of each log energy of the
series and adds those either side of the logarithm of the level, by the law of the level.
-/

/-- The level is above 0, and the integers either side of the bounds of its logarithm are
between two integers. -/
def LevelCertificate (level : ℚ) (l : FixedBounds) : Prop :=
  0 < level ∧ l.1 ≤ (FixedBounds.logarithm (Bounds.exactly level)).1 ∧
    (FixedBounds.logarithm (Bounds.exactly level)).2 ≤ l.2

instance (level : ℚ) (l : FixedBounds) : Decidable (LevelCertificate level l) := by
  unfold LevelCertificate
  infer_instance

theorem fixed_logLevel {level : ℚ} {l : FixedBounds} (hd : LevelCertificate level l) :
    Fixed (Real.log (level : ℝ)) l :=
  fixed_widen (fixed_logarithm (between_exactly level) hd.1) hd.2.1 hd.2.2

theorem largest_pos_level (gains : List (List ℝ)) (ps : List ℝ) {level : ℝ} (h : 0 < level)
    (result : 0 < (energies gains ps).foldr max 0) :
    0 < (energies gains (ps.map (level * ·))).foldr max 0 := by
  rw [energies_level, foldr_max_scale _ h.le]
  exact mul_pos h result

/-- Each log energy of a power spectrum times a level is between the sums of the integers
either side of the log energy of the spectrum and of the logarithm of the level. -/
theorem fixed_logEnergies_level {gains : List (List ℝ)} {ps : List ℝ} {ls : List FixedBounds}
    {level : ℚ} {shift : FixedBounds} (result : 0 < (energies gains ps).foldr max 0)
    (hl : List.Forall₂ Fixed (logEnergies gains ps) ls) (hs : LevelCertificate level shift) :
    List.Forall₂ Fixed (logEnergies gains (ps.map ((level : ℝ) * ·)))
      (ls.map (FixedBounds.add shift)) := by
  rw [logEnergies_level gains ps (by exact_mod_cast hs.1) result, List.forall₂_map_left_iff,
    List.forall₂_map_right_iff]
  exact hl.imp fun _ _ h => fixed_add (fixed_logLevel hs) h

/-- The log energies of a power spectrum times a level are within the expected values when
the sums of the integers either side of each log energy of the spectrum and of the logarithm
of the level are, and the lower bound of the largest energy of the spectrum is above 0. -/
theorem logEnergies_within_at_level {gains : List (List ℝ)} {ps : List ℝ} {es : List (ℚ × ℚ)}
    {ls : List FixedBounds} {level : ℚ} {shift : FixedBounds} {expected : List (ℚ × ℚ)}
    (he : List.Forall₂ Between (energies gains ps) es)
    (hl : List.Forall₂ Fixed (logEnergies gains ps) ls)
    (hd : LevelCertificate level shift ∧ 0 < (es.foldr Bounds.max (Bounds.exactly 0)).1 ∧
      BoundsWithin ((ls.map (FixedBounds.add shift)).map FixedBounds.toRat) expected) :
    EachWithin (logEnergies gains (ps.map ((level : ℝ) * ·))) expected := by
  refine eachWithin_of_between ?_ hd.2.2
  rw [List.forall₂_map_right_iff]
  exact fixed_logEnergies_level (largest_pos he hd.2.1) hl hd.1

/-- The cepstral coefficients of a power spectrum times a level are within the expected values
when the integers either side of the cosine transform of those sums are. -/
theorem cepstrum_within_at_level {gains : List (List ℝ)} {ps : List ℝ} {es : List (ℚ × ℚ)}
    {ls table : List FixedBounds} {level : ℚ} {shift : FixedBounds} {expected : List (ℚ × ℚ)}
    {count : ℕ} (he : List.Forall₂ Between (energies gains ps) es)
    (hl : List.Forall₂ Fixed (logEnergies gains ps) ls) (hcount : ls.length = count)
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : FixedBounds) => Fixed (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : LevelCertificate level shift ∧ 0 < (es.foldr Bounds.max (Bounds.exactly 0)).1 ∧
      BoundsWithin ((List.range count).map fun k =>
        (dctFixedOf (ls.map (FixedBounds.add shift)) table k).toRat) expected) :
    EachWithin (cepstrum gains (ps.map ((level : ℝ) * ·))) expected :=
  cepstrum_within_of_result
    (largest_pos_level gains ps (by exact_mod_cast hd.1.1) (largest_pos he hd.2.1))
    (fixed_logEnergies_level (largest_pos he hd.2.1) hl hd.1)
    (by rw [List.length_map]; exact hcount) hcos hd.2.2

theorem melSpectrogram_within_at_level {size style count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds ls : List FixedBounds} {level : ℚ} {shift : FixedBounds} {expected : List (ℚ × ℚ)}
    (length : bounds.length = count)
    (h : ∀ n < count, Fixed (melEnergy size rate style low high count n ps) (bounds.getD n (0, 0)))
    (logs : ls.length = count)
    (hl : ∀ n < count,
      Fixed ((melSpectrogram size rate style low high count ps).getD n 0) (ls.getD n (0, 0)))
    (hd : LevelCertificate level shift ∧
      0 < ((bounds.map FixedBounds.toRat).foldr Bounds.max (Bounds.exactly 0)).1 ∧
      BoundsWithin ((ls.map (FixedBounds.add shift)).map FixedBounds.toRat) expected) :
    EachWithin (melSpectrogram size rate style low high count (ps.map ((level : ℝ) * ·)))
      expected :=
  logEnergies_within_at_level (between_melEnergies length h)
    (forall₂_of_getD 0 (0, 0)
      ((melSpectrogram_length size rate style low high count ps).trans logs.symm) (by rwa [logs]))
    hd

theorem mfcc_within_at_level {size style count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds ls table : List FixedBounds} {level : ℚ} {shift : FixedBounds}
    {expected : List (ℚ × ℚ)} (length : bounds.length = count)
    (h : ∀ n < count, Fixed (melEnergy size rate style low high count n ps) (bounds.getD n (0, 0)))
    (logs : ls.length = count)
    (hl : ∀ n < count,
      Fixed ((melSpectrogram size rate style low high count ps).getD n 0) (ls.getD n (0, 0)))
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : FixedBounds) => Fixed (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : LevelCertificate level shift ∧
      0 < ((bounds.map FixedBounds.toRat).foldr Bounds.max (Bounds.exactly 0)).1 ∧
      BoundsWithin ((List.range count).map fun k =>
        (dctFixedOf (ls.map (FixedBounds.add shift)) table k).toRat) expected) :
    EachWithin (mfcc size rate style low high count (ps.map ((level : ℝ) * ·))) expected :=
  cepstrum_within_at_level (between_melEnergies length h)
    (forall₂_of_getD 0 (0, 0)
      ((melSpectrogram_length size rate style low high count ps).trans logs.symm) (by rwa [logs]))
    logs hcos hd

theorem gammatoneSpectrogram_within_at_level {size count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds ls : List FixedBounds} {level : ℚ} {shift : FixedBounds} {expected : List (ℚ × ℚ)}
    (length : bounds.length = count)
    (h : ∀ n < count,
      Fixed (gammatoneEnergy size rate low high count n ps) (bounds.getD n (0, 0)))
    (logs : ls.length = count)
    (hl : ∀ n < count,
      Fixed ((gammatoneSpectrogram size rate low high count ps).getD n 0) (ls.getD n (0, 0)))
    (hd : LevelCertificate level shift ∧
      0 < ((bounds.map FixedBounds.toRat).foldr Bounds.max (Bounds.exactly 0)).1 ∧
      BoundsWithin ((ls.map (FixedBounds.add shift)).map FixedBounds.toRat) expected) :
    EachWithin (gammatoneSpectrogram size rate low high count (ps.map ((level : ℝ) * ·)))
      expected :=
  logEnergies_within_at_level (between_gammatoneEnergies length h)
    (forall₂_of_getD 0 (0, 0)
      ((gammatoneSpectrogram_length size rate low high count ps).trans logs.symm)
      (by rwa [logs]))
    hd

theorem gfcc_within_at_level {size count : ℕ} {rate low high : ℝ} {ps : List ℝ}
    {bounds ls table : List FixedBounds} {level : ℚ} {shift : FixedBounds}
    {expected : List (ℚ × ℚ)} (length : bounds.length = count)
    (h : ∀ n < count,
      Fixed (gammatoneEnergy size rate low high count n ps) (bounds.getD n (0, 0)))
    (logs : ls.length = count)
    (hl : ∀ n < count,
      Fixed ((gammatoneSpectrogram size rate low high count ps).getD n 0) (ls.getD n (0, 0)))
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : FixedBounds) => Fixed (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : LevelCertificate level shift ∧
      0 < ((bounds.map FixedBounds.toRat).foldr Bounds.max (Bounds.exactly 0)).1 ∧
      BoundsWithin ((List.range count).map fun k =>
        (dctFixedOf (ls.map (FixedBounds.add shift)) table k).toRat) expected) :
    EachWithin (gfcc size rate low high count (ps.map ((level : ℝ) * ·))) expected :=
  cepstrum_within_at_level (between_gammatoneEnergies length h)
    (forall₂_of_getD 0 (0, 0)
      ((gammatoneSpectrogram_length size rate low high count ps).trans logs.symm)
      (by rwa [logs]))
    logs hcos hd

/-- The amplitudes of a spectrum of doubles times a factor, as reals: the amplitudes of the reals
times the factor. -/
theorem map_cast_amplitudesTimes (factor : ℚ) (xs : List ℚ) :
    ((amplitudesTimes factor xs).map (↑) : List ℝ) = amplitudesTimes (factor : ℝ) (xs.map (↑)) := by
  simp [amplitudesTimes, List.map_take, List.map_drop, Function.comp_def]

/-- The first half of a spectrum times a factor, then its second half: its amplitudes times the
factor. -/
theorem amplitudes_times {xs : List ℚ} {half : ℕ} (h : xs.length / 2 = half) (factor : ℚ) :
    (xs.take half).map (factor * ·) ++ xs.drop half = amplitudesTimes factor xs := by
  subst h
  rfl

/-- The first half of a spectrum over a divisor, then its second half: its amplitudes times the
reciprocal of the divisor. -/
theorem amplitudes_over {xs : List ℚ} {half : ℕ} (h : xs.length / 2 = half) (divisor : ℚ) :
    (xs.take half).map (· / divisor) ++ xs.drop half = amplitudesTimes (1 / divisor) xs := by
  subst h
  simp [amplitudesTimes, div_eq_inv_mul]

/-- The subband centroids of a spectrum whose amplitudes are those of another times a level are
within the expected values when the integers either side of each centroid of the other are. -/
theorem spectralSubbandCentroids_within_at_level {size style count : ℕ} {rate low high : ℝ}
    {qs : List ℚ} {level : ℚ} {cs : List FixedBounds} {expected : List (ℚ × ℚ)}
    (length : cs.length = count)
    (h : ∀ n < count,
      Fixed (melCentroid size rate style low high count n (qs.map (↑))) (cs.getD n (0, 0)))
    (hd : level ≠ 0 ∧ BoundsWithin (cs.map FixedBounds.toRat) expected) :
    EachWithin (spectralSubbandCentroids size rate style low high count
      ((amplitudesTimes level qs).map (↑))) expected := by
  rw [map_cast_amplitudesTimes,
    spectralSubbandCentroids_level _ _ _ _ _ _ _ (Rat.cast_ne_zero.mpr hd.1)]
  exact spectralSubbandCentroids_within length h hd.2

/-- Two lists zipped are related item by item to two others zipped when each pair of lists is,
each by a relation of its own. -/
theorem forall₂_zipWith_of_each {α β γ δ ε ζ : Type*} {R : α → β → Prop} {S : γ → δ → Prop}
    {T : ε → ζ → Prop} {f : α → γ → ε} {g : β → δ → ζ} {as : List α} {bs : List β}
    {cs : List γ} {ds : List δ} (h₁ : List.Forall₂ R as bs) (h₂ : List.Forall₂ S cs ds)
    (h : ∀ a b c d, R a b → S c d → T (f a c) (g b d)) :
    List.Forall₂ T (List.zipWith f as cs) (List.zipWith g bs ds) := by
  induction h₁ generalizing cs ds with
  | nil => simp
  | cons hab _ ih =>
    cases h₂ with
    | nil => simp
    | cons hcd rest =>
      simp only [List.zipWith_cons_cons]
      exact List.Forall₂.cons (h _ _ _ _ hab hcd) (ih rest)

/-- The bounds of each band entropy of a complex spectrum at a level, from those of the spectrum
and the integers either side of the logarithm of the level: twice the logarithm more where the
filter passes a bin. -/
def bandEntropiesAtLevel (cs : List ℕ) (ls : List FixedBounds) (shift : FixedBounds) :
    List (ℚ × ℚ) :=
  List.zipWith
    (fun b c => if c = 0 then b else Bounds.add b (Bounds.mul (Bounds.exactly 2) shift.toRat))
    (bandEntropiesOf cs ls) cs

/-- The band entropies of a complex spectrum times a level are within the expected values when
the bounds that the spectrum and the integers either side of the logarithm of the level give
are. -/
theorem mmbses_within_at_level {size style count : ℕ} {rate low high : ℝ} {xs : List ℝ}
    {cs : List ℕ} {ds ls : List FixedBounds} {level : ℚ} {shift : FixedBounds}
    {expected : List (ℚ × ℚ)} (counts : cs.length = count) (determinants : ds.length = count)
    (h : ∀ n < count, melPassed size rate style low high count n = cs.getD n 0 ∧
      Fixed (melDeterminant size rate style low high count n xs) (ds.getD n (0, 0)))
    (logs : ls.length = count)
    (hl : ∀ n < count,
      Fixed (melLogDeterminant size rate style low high count n xs) (ls.getD n (0, 0)))
    (hd : LevelCertificate level shift ∧
      0 < ((ds.map FixedBounds.toRat).foldr Bounds.max (Bounds.exactly 0)).1 ∧
      BoundsWithin (bandEntropiesAtLevel cs ls shift) expected) :
    EachWithin (mmbses size rate style low high count (xs.map ((level : ℝ) * ·))) expected := by
  have positive : (0 : ℝ) < level := by exact_mod_cast hd.1.1
  have above := largestDeterminant_pos determinants (fun n hn => (h n hn).2) hd.2.1
  have shifted := fixed_logLevel hd.1
  have two : Between (2 : ℝ) (Bounds.exactly 2) := by
    have := between_exactly 2
    push_cast at this
    exact this
  have passing : List.Forall₂ (fun g c => passed g = c)
      (melFilterbank size rate style low high count) cs := by
    unfold melFilterbank
    rw [triangles_eq_map]
    exact forall₂_map_range 0 counts fun n hn => (h n hn).1
  rw [mmbses_level _ _ _ _ _ _ _ positive.ne' above, abs_of_pos positive]
  refine eachWithin_of_between ?_ hd.2.2
  refine forall₂_zipWith_of_each (between_mmbses counts (fun n hn => (h n hn).1) logs hl above) passing ?_
  intro e b g c he hc
  subst hc
  by_cases none : passed g = 0
  · simp only [none, ↓reduceIte]
    exact he
  · simp only [none, ↓reduceIte]
    exact between_add he (between_mul two shifted)

end XtractSpec
