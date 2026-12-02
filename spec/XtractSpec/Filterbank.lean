/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Core.IntervalRat.Taylor
import XtractSpec.Certificate
import XtractSpec.Dct
import XtractSpec.Fractal
import XtractSpec.Interval
import XtractSpec.SpectralMoments

/-!
# The mel and the gammatone filterbank and the features on them

The definition in `src/features.json` of `mel_spectrogram`: the logarithm of
the energy that each filter of a filterbank passes of a power spectrum, each
energy taken as at least 2 to the power -52 of the largest, with the
filterbank as `xtract_init_mfcc()` builds it for a transform size, a sample
rate, a style, the lowest and the highest frequency and the count of the
filters. A record gives those six numbers, and the theorems here are about the
filterbank and the logarithms together. The library gives no result for a
spectrum whose largest energy is not above 0.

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
the filterbank that `xtract_init_gfcc()` builds: fourth-order gammatone
filters centred on points equally spaced on the ERB-rate scale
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

Each gain and each energy is between two rationals by the arithmetic of
`Interval.lean`, widened outward to 40 decimal places so that the fractions of
the sums stay short. The logarithm of a number between two rationals above 0
is between the bounds of LeanCert's Taylor enclosures of the logarithms of the
two, which the kernel computes: twice the inverse hyperbolic tangent of
`(m - 1) / (m + 1)`, for the rational `m` from 1/2 to 2 that a power of 2
divides it to, and that power times the logarithm of 2.
-/

namespace XtractSpec

open LeanCert.Core

/-! ## Bounds of a maximum, a minimum and a logarithm -/

namespace Bounds

def max (a b : ℚ × ℚ) : ℚ × ℚ := (Max.max a.1 b.1, Max.max a.2 b.2)

def min (a b : ℚ × ℚ) : ℚ × ℚ := (Min.min a.1 b.1, Min.min a.2 b.2)

/-- The bounds widened outward to `places` decimal places. -/
def outward (places : ℕ) (a : ℚ × ℚ) : ℚ × ℚ :=
  ((⌊a.1 * 10 ^ places⌋ : ℚ) / 10 ^ places, (⌈a.2 * 10 ^ places⌉ : ℚ) / 10 ^ places)

end Bounds

theorem between_max {x y : ℝ} {a b : ℚ × ℚ} (hx : Between x a) (hy : Between y b) :
    Between (max x y) (Bounds.max a b) := by
  simp only [Between, Bounds.max, Rat.cast_max]
  exact ⟨max_le_max hx.1 hy.1, max_le_max hx.2 hy.2⟩

theorem between_min {x y : ℝ} {a b : ℚ × ℚ} (hx : Between x a) (hy : Between y b) :
    Between (min x y) (Bounds.min a b) := by
  simp only [Between, Bounds.min, Rat.cast_min]
  exact ⟨min_le_min hx.1 hy.1, min_le_min hx.2 hy.2⟩

theorem between_outward {x : ℝ} {a : ℚ × ℚ} (places : ℕ) (hx : Between x a) :
    Between x (Bounds.outward places a) := by
  have scale : (0 : ℚ) < 10 ^ places := by positivity
  have below : (⌊a.1 * 10 ^ places⌋ : ℚ) / 10 ^ places ≤ a.1 := by
    rw [div_le_iff₀ scale]
    exact Int.floor_le _
  have above : a.2 ≤ (⌈a.2 * 10 ^ places⌉ : ℚ) / 10 ^ places := by
    rw [le_div_iff₀ scale]
    exact Int.le_ceil _
  have first : (Bounds.outward places a).1 ≤ a.1 := by
    simp only [Bounds.outward]
    exact below
  have second : a.2 ≤ (Bounds.outward places a).2 := by
    simp only [Bounds.outward]
    exact above
  exact ⟨le_trans (by exact_mod_cast first) hx.1, le_trans hx.2 (by exact_mod_cast second)⟩

/-- The degree of the Taylor sums of the logarithms. The enclosure of the logarithm of a
rational from 1/2 to 2, and that of the logarithm of 2, is within twice 3 to the power -70 of
it, which is below 10 to the power -33. -/
def logDegree : ℕ := 70

/-- The rational divided or multiplied by 2 until it is from 1/2 to 2, at most `fuel` times,
and `k` plus the power of 2 that it was divided by. -/
def halved : ℕ → ℚ → ℤ → ℚ × ℤ
  | 0, q, k => (q, k)
  | fuel + 1, q, k =>
    if 2 < q then halved fuel (q / 2) (k + 1)
    else if q < 1 / 2 then halved fuel (q * 2) (k - 1)
    else (q, k)

theorem halved_eq (fuel : ℕ) (q : ℚ) (k : ℤ) :
    q * 2 ^ k = (halved fuel q k).1 * 2 ^ (halved fuel q k).2 ∧
      (0 < q → 0 < (halved fuel q k).1) := by
  induction fuel generalizing q k with
  | zero => exact ⟨rfl, id⟩
  | succ fuel ih =>
    unfold halved
    split_ifs
    · obtain ⟨same, positive⟩ := ih (q / 2) (k + 1)
      refine ⟨?_, fun hq => positive (by positivity)⟩
      rw [← same, zpow_add_one₀ two_ne_zero]
      ring
    · obtain ⟨same, positive⟩ := ih (q * 2) (k - 1)
      refine ⟨?_, fun hq => positive (by positivity)⟩
      rw [← same, zpow_sub_one₀ two_ne_zero]
      field_simp
    · exact ⟨rfl, id⟩

/-- The bounds of the logarithm of a rational above 0. -/
def logBounds (q : ℚ) : ℚ × ℚ :=
  let m := (halved 1100 q 0).1
  let enclosure := IntervalRat.add
    (IntervalRat.scale 2 (IntervalRat.atanhPointComputable ((m - 1) / (m + 1)) logDegree))
    (IntervalRat.scale ((halved 1100 q 0).2 : ℚ) (IntervalRat.ln2Computable logDegree))
  (enclosure.lo, enclosure.hi)

theorem between_log_rat {q : ℚ} (hq : 0 < q) : Between (Real.log q) (logBounds q) := by
  obtain ⟨same, positive⟩ := halved_eq 1100 q 0
  have hm : 0 < (halved 1100 q 0).1 := positive hq
  set m := (halved 1100 q 0).1
  set k := (halved 1100 q 0).2
  have split : Real.log q = Real.log m + (k : ℚ) * Real.log 2 := by
    have value : (q : ℝ) = m * 2 ^ k := by
      have cast := congrArg (fun r : ℚ => (r : ℝ)) same
      simpa using cast
    rw [value, Real.log_mul (by positivity) (by positivity), Real.log_zpow]
    push_cast
    ring
  have inside : |((m - 1) / (m + 1) : ℚ)| < 1 := by
    rw [abs_lt]
    constructor
    · rw [lt_div_iff₀ (by linarith)]
      linarith
    · rw [div_lt_one (by linarith)]
      linarith
  have hy : |(((m - 1) / (m + 1) : ℚ) : ℝ)| < 1 := by exact_mod_cast inside
  have atanh := IntervalRat.mem_atanhPointComputable ((m - 1) / (m + 1)) logDegree hy
  have sum := IntervalRat.mem_add (IntervalRat.mem_scale 2 atanh)
    (IntervalRat.mem_scale (k : ℚ) (IntervalRat.mem_ln2Computable logDegree))
  rw [split, LogReduction.log_via_atanh hm]
  simp only [IntervalRat.mem_def] at sum
  push_cast at sum ⊢
  exact sum

/-- The bounds of the logarithm of a number between two rationals above 0. -/
def Bounds.logarithm (a : ℚ × ℚ) : ℚ × ℚ := ((logBounds a.1).1, (logBounds a.2).2)

theorem between_logarithm {x : ℝ} {a : ℚ × ℚ} (hx : Between x a) (positive : 0 < a.1) :
    Between (Real.log x) (Bounds.logarithm a) := by
  have lower : (0 : ℝ) < a.1 := by exact_mod_cast positive
  have upper : (0 : ℚ) < a.2 := by
    have := lt_of_lt_of_le lower (le_trans hx.1 hx.2)
    exact_mod_cast this
  have hx0 : 0 < x := lt_of_lt_of_le lower hx.1
  exact ⟨le_trans (between_log_rat positive).1 (Real.log_le_log lower hx.1),
    le_trans (Real.log_le_log hx0 hx.2) (between_log_rat upper).2⟩

/-! ## A filterbank -/

section Field

variable {α : Type*} [Field α]

/-- The energy that each filter passes: the sum of its gain at each bin times the power of
the bin. -/
def energies (gains : List (List α)) (ps : List α) : List α :=
  gains.map fun g => (List.zipWith (· * ·) g ps).sum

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

end Ordered

/-- The logarithm of each energy, taken as at least 2 to the power -52 of the largest. -/
noncomputable def logEnergies (gains : List (List ℝ)) (ps : List ℝ) : List ℝ :=
  (energies gains ps).map fun e => Real.log (max e ((energies gains ps).foldr max 0 / 2 ^ 52))

/-! ## The mel filterbank -/

/-- A frequency in hertz on the mel scale. -/
noncomputable def melOfHertz (f : ℝ) : ℝ := 1127 * Real.log (1 + f / 700)

/-- A mel in hertz. -/
noncomputable def hertzOfMel (m : ℝ) : ℝ := 700 * (Real.exp (m / 1127) - 1)

/-- Point `i` of the points from `low` to `high` equally spaced on the mel scale, `steps`
steps apart. -/
noncomputable def melPoint (low high : ℝ) (steps i : ℕ) : ℝ :=
  hertzOfMel (melOfHertz low + i * ((melOfHertz high - melOfHertz low) / steps))

/-- The filterbank that `xtract_init_mfcc()` builds: `count` triangles on `count + 2` points
equally spaced on the mel scale from `low` to `high`. -/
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

/-- The bounds of a gain of a triangle, from those of its points and its height. -/
def triangleBounds (lower centre upper height : ℚ × ℚ) (f : ℚ) : ℚ × ℚ :=
  Bounds.outward 40 (Bounds.mul height (Bounds.max (Bounds.exactly 0) (Bounds.min
    (Bounds.div (Bounds.sub (Bounds.exactly f) lower) (Bounds.sub centre lower))
    (Bounds.div (Bounds.sub upper (Bounds.exactly f)) (Bounds.sub upper centre)))))

/-- The bounds of every gain of `triangles`, from the bounds of its points. -/
def trianglesBounds (point : ℕ → ℚ × ℚ) (style size : ℕ) (rate : ℚ) (count : ℕ) :
    List (List (ℚ × ℚ)) :=
  (List.range count).map fun n =>
    (List.range (size / 2)).map fun (k : ℕ) =>
      triangleBounds (point n) (point (n + 1)) (point (n + 2))
        (if style = 1 then Bounds.div (Bounds.sub (point 2) (point 0))
          (Bounds.sub (point (n + 2)) (point n)) else Bounds.exactly 1)
        ((k : ℚ) * rate / (size : ℚ))

theorem between_triangles {point : ℕ → ℝ} {bounds : ℕ → ℚ × ℚ} {style size count : ℕ}
    {rate : ℚ} (hp : ∀ i < count + 2, Between (point i) (bounds i))
    (increasing : ∀ i < count + 1, (bounds i).2 < (bounds (i + 1)).1) :
    List.Forall₂ (List.Forall₂ Between) (triangles point style size (rate : ℝ) count)
      (trianglesBounds bounds style size rate count) := by
  unfold triangles trianglesBounds
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro n hn
  rw [List.mem_range] at hn
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro k _
  have p0 := hp n (by omega)
  have p1 := hp (n + 1) (by omega)
  have p2 := hp (n + 2) (by omega)
  have rising : 0 < (Bounds.sub (bounds (n + 1)) (bounds n)).1 := by
    simp only [Bounds.sub]
    linarith [increasing n (by omega)]
  have falling : 0 < (Bounds.sub (bounds (n + 2)) (bounds (n + 1))).1 := by
    simp only [Bounds.sub]
    linarith [increasing (n + 1) (by omega)]
  have frequency : Between ((k : ℝ) * (rate : ℝ) / (size : ℝ)) (Bounds.exactly ((k : ℚ) * rate / size)) := by
    have := between_exactly ((k : ℚ) * rate / size)
    push_cast at this
    exact this
  have height : Between (if style = 1 then (point 2 - point 0) / (point (n + 2) - point n) else 1)
      (if style = 1 then Bounds.div (Bounds.sub (bounds 2) (bounds 0))
        (Bounds.sub (bounds (n + 2)) (bounds n)) else Bounds.exactly 1) := by
    split_ifs
    · have base : 0 < (Bounds.sub (bounds (n + 2)) (bounds n)).1 := by
        simp only [Bounds.sub]
        linarith [increasing n (by omega), increasing (n + 1) (by omega),
          (le_trans p1.1 p1.2 : ((bounds (n + 1)).1 : ℝ) ≤ (bounds (n + 1)).2),
          show (bounds (n + 1)).1 ≤ (bounds (n + 1)).2 from by exact_mod_cast le_trans p1.1 p1.2]
      exact between_div (between_sub (hp 2 (by omega)) (hp 0 (by omega))) (between_sub p2 p0) base
    · have := between_exactly 1
      push_cast at this
      exact this
  unfold triangleGain triangleBounds
  refine between_outward 40 (between_mul height (between_max ?_ (between_min ?_ ?_)))
  · have := between_exactly 0
    push_cast at this
    exact this
  · exact between_div (between_sub frequency p0) (between_sub p1 p0) rising
  · exact between_div (between_sub p2 frequency) (between_sub p2 p1) falling

/-- The bounds of each energy, from the bounds of the gains and the powers of the bins. -/
def energyBounds (gains : List (List (ℚ × ℚ))) (qs : List ℚ) : List (ℚ × ℚ) :=
  gains.map fun g =>
    Bounds.outward 40 (Bounds.sum (List.zipWith (fun b q => Bounds.mul b (Bounds.exactly q)) g qs))

theorem between_zipWith {gs : List ℝ} {bounds : List (ℚ × ℚ)} (h : List.Forall₂ Between gs bounds)
    (qs : List ℚ) :
    List.Forall₂ Between (List.zipWith (· * ·) gs (qs.map (↑) : List ℝ))
      (List.zipWith (fun b q => Bounds.mul b (Bounds.exactly q)) bounds qs) := by
  induction h generalizing qs with
  | nil => simp
  | cons head _ ih =>
    cases qs with
    | nil => simp
    | cons q rest => exact List.Forall₂.cons (between_mul head (between_exactly q)) (ih rest)

theorem between_energies {gains : List (List ℝ)} {bounds : List (List (ℚ × ℚ))}
    (h : List.Forall₂ (List.Forall₂ Between) gains bounds) (qs : List ℚ) :
    List.Forall₂ Between (energies gains (qs.map (↑) : List ℝ)) (energyBounds bounds qs) := by
  unfold energies energyBounds
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
  exact h.imp fun _ _ row => between_outward 40 (between_sum (between_zipWith row qs))

/-- The bounds of 2 to the power -52 of the largest energy, and of 0 where no energy is above
0. -/
def floorBounds (es : List (ℚ × ℚ)) : ℚ × ℚ :=
  Bounds.div (es.foldr Bounds.max (Bounds.exactly 0)) (Bounds.exactly (2 ^ 52))

/-- The bounds of each log energy. -/
def logEnergyBounds (es : List (ℚ × ℚ)) : List (ℚ × ℚ) :=
  es.map fun e => Bounds.logarithm (Bounds.max e (floorBounds es))

/-- The lower bound of every energy taken as at least the floor is above 0, and the bounds of
the log energies are within the expected values. -/
def LogEnergyCertificate (es expected : List (ℚ × ℚ)) : Prop :=
  (∀ e ∈ es, 0 < (Bounds.max e (floorBounds es)).1) ∧ BoundsWithin (logEnergyBounds es) expected

instance (es expected : List (ℚ × ℚ)) : Decidable (LogEnergyCertificate es expected) := by
  unfold LogEnergyCertificate
  infer_instance

theorem between_foldr_max {xs : List ℝ} {bounds : List (ℚ × ℚ)} (h : List.Forall₂ Between xs bounds) :
    Between (xs.foldr max 0) (bounds.foldr Bounds.max (Bounds.exactly 0)) := by
  induction h with
  | nil =>
    have := between_exactly 0
    push_cast at this
    exact this
  | cons head _ ih => exact between_max head ih

theorem forall₂_of_mem_right {α β : Type*} {R S : α → β → Prop} {xs : List α} {ys : List β}
    (h : List.Forall₂ R xs ys) (f : ∀ x y, R x y → y ∈ ys → S x y) : List.Forall₂ S xs ys := by
  induction h with
  | nil => exact List.Forall₂.nil
  | cons head _ ih =>
    exact List.Forall₂.cons (f _ _ head (by simp))
      (ih fun x y hr member => f x y hr (List.mem_cons_of_mem _ member))

/-- Each log energy is between its bounds when the lower bound of every energy taken as at
least the floor is above 0. -/
theorem between_logEnergies {gains : List (List ℝ)} {bounds : List (List (ℚ × ℚ))} {qs : List ℚ}
    (h : List.Forall₂ (List.Forall₂ Between) gains bounds)
    (positive : ∀ e ∈ energyBounds bounds qs,
      0 < (Bounds.max e (floorBounds (energyBounds bounds qs))).1) :
    List.Forall₂ Between (logEnergies gains (qs.map (↑) : List ℝ))
      (logEnergyBounds (energyBounds bounds qs)) := by
  have he := between_energies h qs
  have power : Between ((2 : ℝ) ^ 52) (Bounds.exactly (2 ^ 52)) := by
    have := between_exactly (2 ^ 52)
    push_cast at this
    exact this
  have floor : Between ((energies gains (qs.map (↑) : List ℝ)).foldr max 0 / 2 ^ 52)
      (floorBounds (energyBounds bounds qs)) :=
    between_div (between_foldr_max he) power (by norm_num [Bounds.exactly])
  unfold logEnergies logEnergyBounds
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
  exact forall₂_of_mem_right he fun _ b hb member =>
    between_logarithm (between_max hb floor) (positive b member)

theorem logEnergies_within {gains : List (List ℝ)} {bounds : List (List (ℚ × ℚ))} {qs : List ℚ}
    {expected : List (ℚ × ℚ)} (h : List.Forall₂ (List.Forall₂ Between) gains bounds)
    (hd : LogEnergyCertificate (energyBounds bounds qs) expected) :
    EachWithin (logEnergies gains (qs.map (↑) : List ℝ)) expected :=
  eachWithin_of_between (between_logEnergies h hd.1) hd.2

/-- The log energies of a power spectrum that the mel filterbank passes are within the
expected values when the bounds that the certificate of its points gives are. -/
theorem melSpectrogram_within {size : ℕ} {rate low high : ℚ} {style count : ℕ} {qs : List ℚ}
    {roots expected : List (ℚ × ℚ)} (hlow : 0 ≤ low) (hhigh : 0 ≤ high)
    (hr : RootsCertificate (1 + low / 700) (1 + high / 700) (count + 1) roots)
    (increasing : ∀ i < count + 1, (pointAt roots i).2 < (pointAt roots (i + 1)).1)
    (hd : LogEnergyCertificate
      (energyBounds (trianglesBounds (pointAt roots) style size rate count) qs) expected) :
    EachWithin (melSpectrogram size (rate : ℝ) style (low : ℝ) (high : ℝ) count (qs.map (↑)))
      expected :=
  logEnergies_within
    (between_triangles (fun _ hi => between_melPoint hlow hhigh (by omega) hr hi) increasing) hd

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

/-- The lower bound of the largest energy is above 0, so is that of every energy taken as at
least the floor, and the bounds of the cosine transform of the log energies are within the
expected values. -/
def CepstrumCertificate (es table expected : List (ℚ × ℚ)) : Prop :=
  0 < (es.foldr Bounds.max (Bounds.exactly 0)).1 ∧
    (∀ e ∈ es, 0 < (Bounds.max e (floorBounds es)).1) ∧
    BoundsWithin ((List.range es.length).map (dctBoundsOf (logEnergyBounds es) table)) expected

instance (es table expected : List (ℚ × ℚ)) :
    Decidable (CepstrumCertificate es table expected) := by
  unfold CepstrumCertificate
  infer_instance

theorem cepstrum_within {gains : List (List ℝ)} {bounds : List (List (ℚ × ℚ))} {qs : List ℚ}
    {table expected : List (ℚ × ℚ)} {count : ℕ}
    (h : List.Forall₂ (List.Forall₂ Between) gains bounds) (hcount : bounds.length = count)
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : CepstrumCertificate (energyBounds bounds qs) table expected) :
    EachWithin (cepstrum gains (qs.map (↑) : List ℝ)) expected := by
  obtain ⟨largest, positive, within⟩ := hd
  have top := between_foldr_max (between_energies h qs)
  have above : 0 < (energies gains (qs.map (↑) : List ℝ)).foldr max 0 :=
    lt_of_lt_of_le (by exact_mod_cast largest) top.1
  have logs := between_logEnergies h positive
  have lengths : (logEnergyBounds (energyBounds bounds qs)).length = count := by
    simp [logEnergyBounds, energyBounds, hcount]
  rw [← lengths] at hcos
  unfold cepstrum
  simp only [above, ↓reduceIte]
  refine eachWithin_of_between ?_ within
  unfold dct
  have same : (energyBounds bounds qs).length = (logEnergies gains (qs.map (↑) : List ℝ)).length := by
    rw [logs.length_eq]
    simp [logEnergyBounds]
  rw [same, List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  exact fun k _ => between_dctAt_of logs hcos k

theorem trianglesBounds_length (point : ℕ → ℚ × ℚ) (style size : ℕ) (rate : ℚ) (count : ℕ) :
    (trianglesBounds point style size rate count).length = count := by
  simp [trianglesBounds]

/-- The cepstral coefficients of a power spectrum that the mel filterbank gives are within the
expected values when the bounds that the certificates of its points and of the cosines give
are. -/
theorem mfcc_within {size : ℕ} {rate low high : ℚ} {style count : ℕ} {qs : List ℚ}
    {roots table expected : List (ℚ × ℚ)} (hlow : 0 ≤ low) (hhigh : 0 ≤ high)
    (hr : RootsCertificate (1 + low / 700) (1 + high / 700) (count + 1) roots)
    (increasing : ∀ i < count + 1, (pointAt roots i).2 < (pointAt roots (i + 1)).1)
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : CepstrumCertificate
      (energyBounds (trianglesBounds (pointAt roots) style size rate count) qs) table expected) :
    EachWithin (mfcc size (rate : ℝ) style (low : ℝ) (high : ℝ) count (qs.map (↑))) expected :=
  cepstrum_within
    (between_triangles (fun _ hi => between_melPoint hlow hhigh (by omega) hr hi) increasing)
    (trianglesBounds_length _ _ _ _ _) hcos hd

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

/-- The bounds of the two sums of each filter, from the bounds of its gains. -/
def subbandSums (gains : List (List (ℚ × ℚ))) (qs : List ℚ) : List ((ℚ × ℚ) × (ℚ × ℚ)) :=
  gains.map fun g =>
    (Bounds.outward 40 (Bounds.sum (List.zipWith (fun b bin =>
        Bounds.mul (Bounds.exactly bin.2) (Bounds.mul b (Bounds.exactly bin.1))) g (bins qs))),
      Bounds.outward 40 (Bounds.sum (List.zipWith (fun b bin =>
        Bounds.mul b (Bounds.exactly bin.1)) g (bins qs))))

/-- The sum of the weights of each filter is 0 or has a lower bound above 0, and the bounds of
the centroids are within the expected values. -/
def SubbandCertificate (sums : List ((ℚ × ℚ) × (ℚ × ℚ))) (expected : List (ℚ × ℚ)) : Prop :=
  (∀ s ∈ sums, s.2 = (0, 0) ∨ 0 < s.2.1) ∧
    BoundsWithin (sums.map fun s => centroidBounds s.1 s.2) expected

instance (sums : List ((ℚ × ℚ) × (ℚ × ℚ))) (expected : List (ℚ × ℚ)) :
    Decidable (SubbandCertificate sums expected) := by
  unfold SubbandCertificate
  infer_instance

theorem between_zipWith_bins {gs : List ℝ} {bs : List (ℚ × ℚ)} (h : List.Forall₂ Between gs bs)
    (ps : List (ℚ × ℚ)) {f : ℝ → ℝ × ℝ → ℝ} {F : ℚ × ℚ → ℚ × ℚ → ℚ × ℚ}
    (hf : ∀ (g : ℝ) (b p : ℚ × ℚ), Between g b → Between (f g ((p.1 : ℝ), (p.2 : ℝ))) (F b p)) :
    List.Forall₂ Between (List.zipWith f gs (ps.map (Prod.map (↑) (↑)))) (List.zipWith F bs ps) := by
  induction h generalizing ps with
  | nil => simp
  | cons head _ ih =>
    cases ps with
    | nil => simp
    | cons p rest => exact List.Forall₂.cons (hf _ _ p head) (ih rest)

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

theorem between_subbandCentroids {gains : List (List ℝ)} {bounds : List (List (ℚ × ℚ))}
    (h : List.Forall₂ (List.Forall₂ Between) gains bounds) (qs : List ℚ)
    (decided : ∀ s ∈ subbandSums bounds qs, s.2 = (0, 0) ∨ 0 < s.2.1) :
    List.Forall₂ Between (subbandCentroids gains (qs.map (↑) : List ℝ))
      ((subbandSums bounds qs).map fun s => centroidBounds s.1 s.2) := by
  have weights : ∀ (g : ℝ) (b p : ℚ × ℚ), Between g b →
      Between (g * ((p.1 : ℝ), (p.2 : ℝ)).1) (Bounds.mul b (Bounds.exactly p.1)) :=
    fun _ _ p hg => between_mul hg (between_exactly p.1)
  have weighted : ∀ (g : ℝ) (b p : ℚ × ℚ), Between g b →
      Between (((p.1 : ℝ), (p.2 : ℝ)).2 * (g * ((p.1 : ℝ), (p.2 : ℝ)).1))
        (Bounds.mul (Bounds.exactly p.2) (Bounds.mul b (Bounds.exactly p.1))) :=
    fun _ _ p hg => between_mul (between_exactly p.2) (between_mul hg (between_exactly p.1))
  unfold subbandCentroids subbandSums
  rw [bins_map, List.map_map, List.forall₂_map_left_iff, List.forall₂_map_right_iff]
  refine forall₂_of_mem_right h fun g b hg member => ?_
  apply between_centroid
  · exact between_outward 40 (between_sum (between_zipWith_bins hg (bins qs) weighted))
  · exact between_outward 40 (between_sum (between_zipWith_bins hg (bins qs) weights))
  · exact decided _ (List.mem_map_of_mem member)

/-- The subband centroids of a spectrum that the mel filterbank gives are within the expected
values when the bounds that the certificate of its points gives are. -/
theorem spectralSubbandCentroids_within {size : ℕ} {rate low high : ℚ} {style count : ℕ}
    {qs : List ℚ} {roots expected : List (ℚ × ℚ)} (hlow : 0 ≤ low) (hhigh : 0 ≤ high)
    (hr : RootsCertificate (1 + low / 700) (1 + high / 700) (count + 1) roots)
    (increasing : ∀ i < count + 1, (pointAt roots i).2 < (pointAt roots (i + 1)).1)
    (hd : SubbandCertificate
      (subbandSums (trianglesBounds (pointAt roots) style size rate count) qs) expected) :
    EachWithin
      (spectralSubbandCentroids size (rate : ℝ) style (low : ℝ) (high : ℝ) count (qs.map (↑)))
      expected :=
  eachWithin_of_between (between_subbandCentroids
    (between_triangles (fun _ hi => between_melPoint hlow hhigh (by omega) hr hi) increasing) qs
    hd.1) hd.2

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

/-- The count of the bounds that are not those of 0. -/
def passedBounds (gb : List (ℚ × ℚ)) : ℕ := gb.countP fun b => b ≠ (0, 0)

theorem passed_eq {g : List ℝ} {gb : List (ℚ × ℚ)} (h : List.Forall₂ Between g gb)
    (decided : ∀ b ∈ gb, b = (0, 0) ∨ 0 < b.1) : passed g = passedBounds gb := by
  induction h with
  | nil => rfl
  | @cons w b rest bs head _ ih =>
    have tail := ih fun c member => decided c (List.mem_cons_of_mem _ member)
    unfold passed passedBounds at *
    rw [List.countP_cons, List.countP_cons, tail]
    rcases decided b (by simp) with zero | positive
    · have none : w = 0 := by
        have lower := head.1
        have upper := head.2
        rw [zero] at lower upper
        push_cast at lower upper
        linarith
      simp [none, zero]
    · have some : w ≠ 0 := (lt_of_lt_of_le (by exact_mod_cast positive) head.1).ne'
      have other : b ≠ (0, 0) := fun same => by simp [same] at positive
      simp [some, other]

/-- The bounds of a second moment's sum, from the bounds of the gains. -/
def momentBounds (gb : List (ℚ × ℚ)) (ps : List (ℚ × ℚ)) (first second : ℚ × ℚ → ℚ) : ℚ × ℚ :=
  Bounds.outward 40 (Bounds.sum (List.zipWith (fun b p =>
    Bounds.mul (Bounds.mul b (Bounds.exactly (first p))) (Bounds.mul b (Bounds.exactly (second p))))
    gb ps))

/-- The bounds of the determinant of a filter, from the bounds of its gains. -/
def determinantBounds (gb : List (ℚ × ℚ)) (ps : List (ℚ × ℚ)) : ℚ × ℚ :=
  if passedBounds gb = 0 then Bounds.exactly 0
  else
    Bounds.sub
      (Bounds.mul (Bounds.div (momentBounds gb ps Prod.fst Prod.fst) (Bounds.exactly (passedBounds gb)))
        (Bounds.div (momentBounds gb ps Prod.snd Prod.snd) (Bounds.exactly (passedBounds gb))))
      (Bounds.mul (Bounds.div (momentBounds gb ps Prod.fst Prod.snd) (Bounds.exactly (passedBounds gb)))
        (Bounds.div (momentBounds gb ps Prod.fst Prod.snd) (Bounds.exactly (passedBounds gb))))

theorem between_moment {g : List ℝ} {gb : List (ℚ × ℚ)} (h : List.Forall₂ Between g gb)
    (ps : List (ℚ × ℚ)) (first second : ℚ × ℚ → ℚ) (f s : ℝ × ℝ → ℝ)
    (hf : ∀ p : ℚ × ℚ, f ((p.1 : ℝ), (p.2 : ℝ)) = (first p : ℝ))
    (hs : ∀ p : ℚ × ℚ, s ((p.1 : ℝ), (p.2 : ℝ)) = (second p : ℝ)) :
    Between (List.zipWith (fun w p => w * f p * (w * s p)) g (ps.map (Prod.map (↑) (↑)))).sum
      (momentBounds gb ps first second) := by
  refine between_outward 40 (between_sum (between_zipWith_bins h ps fun _ _ p hg => ?_))
  rw [hf, hs]
  exact between_mul (between_mul hg (between_exactly _)) (between_mul hg (between_exactly _))

theorem between_determinant {g : List ℝ} {gb : List (ℚ × ℚ)} (h : List.Forall₂ Between g gb)
    (decided : ∀ b ∈ gb, b = (0, 0) ∨ 0 < b.1) (ps : List (ℚ × ℚ)) :
    Between (determinant g (ps.map (Prod.map (↑) (↑)))) (determinantBounds gb ps) := by
  have count := passed_eq h decided
  unfold determinant determinantBounds
  rw [count]
  by_cases none : passedBounds gb = 0
  · simp only [none, ↓reduceIte, Nat.cast_zero, div_zero, mul_zero, sub_zero]
    have := between_exactly 0
    push_cast at this
    exact this
  · simp only [none, ↓reduceIte]
    have positive : 0 < (Bounds.exactly (passedBounds gb : ℚ)).1 := by
      simp only [Bounds.exactly]
      exact_mod_cast Nat.pos_of_ne_zero none
    have scale : Between ((passedBounds gb : ℕ) : ℝ) (Bounds.exactly (passedBounds gb : ℚ)) := by
      have := between_exactly (passedBounds gb : ℚ)
      push_cast at this
      exact this
    have xx := between_moment h ps Prod.fst Prod.fst Prod.fst Prod.fst (fun _ => rfl) (fun _ => rfl)
    have yy := between_moment h ps Prod.snd Prod.snd Prod.snd Prod.snd (fun _ => rfl) (fun _ => rfl)
    have xy := between_moment h ps Prod.fst Prod.snd Prod.fst Prod.snd (fun _ => rfl) (fun _ => rfl)
    exact between_sub (between_mul (between_div xx scale positive) (between_div yy scale positive))
      (between_mul (between_div xy scale positive) (between_div xy scale positive))

/-- The bounds of 2π. -/
def twoPiBounds : ℚ × ℚ := Bounds.mul (Bounds.exactly 2) piBounds

/-- The bounds of 2 to the power -52 of the largest determinant. -/
def determinantFloor (gains : List (List (ℚ × ℚ))) (ps : List (ℚ × ℚ)) : ℚ × ℚ :=
  Bounds.div ((gains.map fun gb => determinantBounds gb ps).foldr Bounds.max (Bounds.exactly 0))
    (Bounds.exactly (2 ^ 52))

/-- The bounds of each band entropy, from the bounds of the gains. -/
def bandEntropyBounds (gains : List (List (ℚ × ℚ))) (ps : List (ℚ × ℚ)) : List (ℚ × ℚ) :=
  gains.map fun gb =>
    if passedBounds gb = 0 then Bounds.exactly 0
    else Bounds.add (Bounds.add (Bounds.logarithm twoPiBounds) (Bounds.exactly 1))
      (Bounds.mul (Bounds.exactly (1 / 2))
        (Bounds.logarithm (Bounds.max (determinantBounds gb ps) (determinantFloor gains ps))))

/-- Each gain is 0 or has a lower bound above 0, the lower bounds of the largest determinant,
of every determinant taken as at least the floor and of 2π are above 0, and the bounds of the
band entropies are within the expected values. -/
def BandEntropyCertificate (gains : List (List (ℚ × ℚ))) (ps : List (ℚ × ℚ))
    (expected : List (ℚ × ℚ)) : Prop :=
  (∀ gb ∈ gains, ∀ b ∈ gb, b = (0, 0) ∨ 0 < b.1) ∧
    0 < ((gains.map fun gb => determinantBounds gb ps).foldr Bounds.max (Bounds.exactly 0)).1 ∧
    (∀ gb ∈ gains, 0 < (Bounds.max (determinantBounds gb ps) (determinantFloor gains ps)).1) ∧
    0 < twoPiBounds.1 ∧ BoundsWithin (bandEntropyBounds gains ps) expected

instance (gains : List (List (ℚ × ℚ))) (ps : List (ℚ × ℚ)) (expected : List (ℚ × ℚ)) :
    Decidable (BandEntropyCertificate gains ps expected) := by
  unfold BandEntropyCertificate
  infer_instance

theorem log_two_pi_e : Real.log (2 * Real.pi * Real.exp 1) = Real.log (2 * Real.pi) + 1 := by
  rw [Real.log_mul (by positivity) (Real.exp_pos 1).ne', Real.log_exp]

theorem bandEntropies_within {gains : List (List ℝ)} {bounds : List (List (ℚ × ℚ))}
    {qs : List ℚ} {expected : List (ℚ × ℚ)}
    (h : List.Forall₂ (List.Forall₂ Between) gains bounds)
    (hd : BandEntropyCertificate bounds (bins qs) expected) :
    EachWithin (bandEntropies gains (qs.map (↑) : List ℝ)) expected := by
  obtain ⟨decided, largest, positive, twoPi, within⟩ := hd
  have pairs : bins (qs.map (↑) : List ℝ) = (bins qs).map (Prod.map (↑) (↑)) := bins_map _ _
  have dets : List.Forall₂ Between (gains.map fun g => determinant g (bins (qs.map (↑) : List ℝ)))
      (bounds.map fun gb => determinantBounds gb (bins qs)) := by
    rw [pairs, List.forall₂_map_left_iff, List.forall₂_map_right_iff]
    exact forall₂_of_mem_right h fun _ gb hg member =>
      between_determinant hg (decided gb member) (bins qs)
  have top := between_foldr_max dets
  have above : 0 < largestDeterminant gains (qs.map (↑) : List ℝ) :=
    lt_of_lt_of_le (by exact_mod_cast largest) top.1
  have power : Between ((2 : ℝ) ^ 52) (Bounds.exactly (2 ^ 52)) := by
    have := between_exactly (2 ^ 52)
    push_cast at this
    exact this
  have floor : Between (largestDeterminant gains (qs.map (↑) : List ℝ) / 2 ^ 52)
      (determinantFloor bounds (bins qs)) :=
    between_div top power (by norm_num [Bounds.exactly])
  have constant : Between (Real.log (2 * Real.pi * Real.exp 1))
      (Bounds.add (Bounds.logarithm twoPiBounds) (Bounds.exactly 1)) := by
    rw [log_two_pi_e]
    have one := between_exactly 1
    push_cast at one
    exact between_add (between_logarithm (between_mul (by
      have := between_exactly 2
      push_cast at this
      exact this) between_pi) twoPi) one
  have half : Between (1 / 2 : ℝ) (Bounds.exactly (1 / 2)) := by
    have := between_exactly (1 / 2)
    push_cast at this
    exact this
  unfold bandEntropies
  simp only [above, ↓reduceIte]
  refine eachWithin_of_between ?_ within
  unfold bandEntropyBounds
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
  refine forall₂_of_mem_right h fun g gb hg member => ?_
  rw [passed_eq hg (decided gb member)]
  by_cases none : passedBounds gb = 0
  · simp only [none, ↓reduceIte]
    have := between_exactly 0
    push_cast at this
    exact this
  · simp only [none, ↓reduceIte]
    have det := between_determinant hg (decided gb member) (bins qs)
    rw [← pairs] at det
    exact between_add constant (between_mul half
      (between_logarithm (between_max det floor) (positive gb member)))

/-- The band entropies of a complex spectrum that the mel filterbank gives are within the
expected values when the bounds that the certificate of its points gives are. -/
theorem mmbses_within {size : ℕ} {rate low high : ℚ} {style count : ℕ} {qs : List ℚ}
    {roots expected : List (ℚ × ℚ)} (hlow : 0 ≤ low) (hhigh : 0 ≤ high)
    (hr : RootsCertificate (1 + low / 700) (1 + high / 700) (count + 1) roots)
    (increasing : ∀ i < count + 1, (pointAt roots i).2 < (pointAt roots (i + 1)).1)
    (hd : BandEntropyCertificate (trianglesBounds (pointAt roots) style size rate count) (bins qs)
      expected) :
    EachWithin (mmbses size (rate : ℝ) style (low : ℝ) (high : ℝ) count (qs.map (↑))) expected :=
  bandEntropies_within
    (between_triangles (fun _ hi => between_melPoint hlow hhigh (by omega) hr hi) increasing) hd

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

/-- The filterbank that `xtract_init_gfcc()` builds: `count` gammatone filters centred on points
equally spaced on the ERB-rate scale from `low` to `high`. -/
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

/-- The bounds of 1.019 times the equivalent rectangular bandwidth at a centre. -/
def widthBounds (centre : ℚ × ℚ) : ℚ × ℚ :=
  Bounds.mul (Bounds.exactly (1019 / 1000)) (Bounds.mul (Bounds.exactly (247 / 10))
    (Bounds.add (Bounds.mul (Bounds.exactly (437 / 100000)) centre) (Bounds.exactly 1)))

/-- The bounds of one more than the square of the distance of `f` from a centre over the
width there, which is at least 1. -/
def spreadBounds (centre : ℚ × ℚ) (f : ℚ) : ℚ × ℚ :=
  let ratio := Bounds.div (Bounds.sub (Bounds.exactly f) centre) (widthBounds centre)
  (max 1 (1 + (Bounds.mul ratio ratio).1), 1 + (Bounds.mul ratio ratio).2)

/-- The bounds of the fourth power of the spread. -/
def spreadPowerBounds (centre : ℚ × ℚ) (f : ℚ) : ℚ × ℚ :=
  Bounds.mul (Bounds.mul (spreadBounds centre f) (spreadBounds centre f))
    (Bounds.mul (spreadBounds centre f) (spreadBounds centre f))

/-- The bounds of every gain of `gammatones`, from the bounds of its centres. -/
def gammatonesBounds (centre : ℕ → ℚ × ℚ) (size : ℕ) (rate : ℚ) (count : ℕ) :
    List (List (ℚ × ℚ)) :=
  (List.range count).map fun n =>
    (List.range (size / 2)).map fun (k : ℕ) =>
      Bounds.outward 40 (Bounds.div (Bounds.exactly 1)
        (spreadPowerBounds (centre n) ((k : ℚ) * rate / (size : ℚ))))

/-- The lower bounds of each width and of each fourth power of a spread are above 0. -/
def GammatoneCertificate (centre : ℕ → ℚ × ℚ) (size : ℕ) (rate : ℚ) (count : ℕ) : Prop :=
  ∀ n < count, 0 < (widthBounds (centre n)).1 ∧
    ∀ k < size / 2, 0 < (spreadPowerBounds (centre n) ((k : ℚ) * rate / (size : ℚ))).1

instance (centre : ℕ → ℚ × ℚ) (size : ℕ) (rate : ℚ) (count : ℕ) :
    Decidable (GammatoneCertificate centre size rate count) := by
  unfold GammatoneCertificate
  infer_instance

theorem between_gammatones {centre : ℕ → ℝ} {bounds : ℕ → ℚ × ℚ} {size count : ℕ} {rate : ℚ}
    (hc : ∀ n < count, Between (centre n) (bounds n))
    (positive : GammatoneCertificate bounds size rate count) :
    List.Forall₂ (List.Forall₂ Between) (gammatones centre size (rate : ℝ) count)
      (gammatonesBounds bounds size rate count) := by
  unfold gammatones gammatonesBounds
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro n hn
  rw [List.mem_range] at hn
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro k hk
  rw [List.mem_range] at hk
  obtain ⟨wide, powers⟩ := positive n hn
  have c := hc n hn
  have constant : ∀ q : ℚ, Between (q : ℝ) (Bounds.exactly q) := between_exactly
  have width : Between (1019 / 1000 * erbBandwidth (centre n)) (widthBounds (bounds n)) := by
    have w := between_mul (constant (1019 / 1000)) (between_mul (constant (247 / 10))
      (between_add (between_mul (constant (437 / 100000)) c) (constant 1)))
    push_cast at w
    exact w
  have frequency : Between ((k : ℝ) * (rate : ℝ) / (size : ℝ))
      (Bounds.exactly ((k : ℚ) * rate / size)) := by
    have := constant ((k : ℚ) * rate / size)
    push_cast at this
    exact this
  have ratio := between_div (between_sub frequency c) width wide
  set r := ((k : ℝ) * (rate : ℝ) / (size : ℝ) - centre n) / (1019 / 1000 * erbBandwidth (centre n))
    with hr
  have square := between_mul ratio ratio
  have spread : Between (1 + r * r) (spreadBounds (bounds n) ((k : ℚ) * rate / size)) := by
    unfold spreadBounds
    simp only
    constructor
    · push_cast
      exact max_le (by nlinarith [mul_self_nonneg r]) (by linarith [square.1])
    · push_cast
      linarith [square.2]
  have power := between_mul (between_mul spread spread) (between_mul spread spread)
  have gain := between_div (constant 1) power (powers k hk)
  have form : gammatoneGain (centre n) ((k : ℝ) * (rate : ℝ) / (size : ℝ)) =
      ((1 : ℚ) : ℝ) / ((1 + r * r) * (1 + r * r) * ((1 + r * r) * (1 + r * r))) := by
    rw [hr]
    unfold gammatoneGain
    push_cast
    ring
  rw [form]
  exact between_outward 40 gain

/-- The log energies of a power spectrum that the gammatone filterbank passes are within the
expected values when the bounds that the certificate of its centres gives are. -/
theorem gammatoneSpectrogram_within {size : ℕ} {rate low high : ℚ} {count : ℕ} {qs : List ℚ}
    {roots expected : List (ℚ × ℚ)} (hlow : 0 ≤ low) (hhigh : 0 ≤ high) (hs : 0 < count - 1)
    (hr : RootsCertificate (1 + 437 / 100000 * low) (1 + 437 / 100000 * high) (count - 1) roots)
    (hg : GammatoneCertificate (centreAt roots) size rate count)
    (hd : LogEnergyCertificate
      (energyBounds (gammatonesBounds (centreAt roots) size rate count) qs) expected) :
    EachWithin (gammatoneSpectrogram size (rate : ℝ) (low : ℝ) (high : ℝ) count (qs.map (↑)))
      expected :=
  logEnergies_within
    (between_gammatones (fun _ hn => between_gammatoneCentre hlow hhigh hs hr (by omega)) hg) hd

theorem gammatonesBounds_length (centre : ℕ → ℚ × ℚ) (size : ℕ) (rate : ℚ) (count : ℕ) :
    (gammatonesBounds centre size rate count).length = count := by
  simp [gammatonesBounds]

/-- The cepstral coefficients of a power spectrum that the gammatone filterbank gives are within
the expected values when the bounds that the certificates of its centres and of the cosines
give are. -/
theorem gfcc_within {size : ℕ} {rate low high : ℚ} {count : ℕ} {qs : List ℚ}
    {roots table expected : List (ℚ × ℚ)} (hlow : 0 ≤ low) (hhigh : 0 ≤ high) (hs : 0 < count - 1)
    (hr : RootsCertificate (1 + 437 / 100000 * low) (1 + 437 / 100000 * high) (count - 1) roots)
    (hg : GammatoneCertificate (centreAt roots) size rate count)
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : CepstrumCertificate
      (energyBounds (gammatonesBounds (centreAt roots) size rate count) qs) table expected) :
    EachWithin (gfcc size (rate : ℝ) (low : ℝ) (high : ℝ) count (qs.map (↑))) expected :=
  cepstrum_within
    (between_gammatones (fun _ hn => between_gammatoneCentre hlow hhigh hs hr (by omega)) hg)
    (gammatonesBounds_length _ _ _ _) hcos hd

/-!
## Invariance

The laws that `invariance` states for `mel_spectrogram`,
`gammatone_spectrogram`, `mfcc`, `gfcc`, `spectral_subband_centroids` and
`mmbses` in `src/features.json`: the data times a level above 0 times every
energy and the floor by it, which adds the logarithm of the level to each log
energy, and to each cepstral coefficient the logarithm times that coefficient
of the cosine transform of ones; the amplitudes of a spectrum times a level
other than 0 times both sums of a centroid by it, and leave the centroid; a
complex spectrum times a level other than 0 times every determinant and the
floor by the fourth power of the level, which adds twice the logarithm of its
magnitude to the entropy of each filter that passes a bin. They hold for any
gains, and all but the centroids for data that has a result.
-/

theorem energies_scale (gains : List (List ℝ)) (ps : List ℝ) (level : ℝ) :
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
  rw [energies_scale, foldr_max_scale _ h.le, List.map_map, List.map_map]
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
    rw [energies_scale, foldr_max_scale _ h.le]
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

end XtractSpec
