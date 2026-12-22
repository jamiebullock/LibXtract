/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Interval
import XtractSpec.SpectralMoments
import XtractSpec.Trigonometry

/-!
# Spectra from a complex spectrum

The definitions in `src/features.json` of `power_spectrum`,
`magnitude_spectrum` and `log_spectrum`. The data is the real parts of the
bins of a transform, then the imaginary parts of the same bins, which `bins`
pairs. The result has a coefficient for each bin, then the frequency of each
bin. The power spectrum is stated over any field: over ℝ it is the
specification, and over ℚ it computes, which gives its values at a spectrum
of doubles exactly. A magnitude is the square root of a power, and a
certificate places it by comparing squares.

A log coefficient is one more than the logarithm of a power over the
logarithm of 2 to the power 104, and 0 for a power that is not above 2 to
the power -104. A theorem about a record has a theorem for the logarithm of
each power above that floor and for the logarithm of 2, each placed between
two rationals by the bounds of `LogarithmBounds.lean`, which the kernel
computes, and `logSpectrum_within` takes those to the bounds of each
coefficient with the arithmetic of `Interval.lean`. A theorem is about the
exact power of each bin. The library compares the rounded power with the
floor, and the generator of the records asserts that the comparison agrees
with the exact one for the stored spectra.

A phase is the argument of the complex number of a bin, above -π and at
most π, and 0 for a bin of 0. For a real part above 0 it is the arctangent
of the imaginary part over the real part; below 0 that arctangent with π
added for an imaginary part at or above 0 and taken away for one below 0;
and for a real part of 0 it is π / 2, -π / 2 or 0 by the sign of the
imaginary part. A theorem about a record places the arctangent of each bin
between two decimals by comparing their sines and cosines, from their Taylor
enclosures in `Trigonometry.lean`, with the ratio. An imaginary part of 0 is
the rational 0 whatever the sign of the double: where the library is given
-0.0 with a real part below 0, it gives -π and the definition π.

The pairing leaves the last value of a list of odd length out, and the
library refuses such a list, and a bin spacing that is not above zero.
-/

namespace XtractSpec

section Field

variable {α : Type*} [Field α]

/-- The frequency of each of `count` bins from bin zero: the number of the bin times the bin
spacing. -/
def binFrequencies (count : ℕ) (spacing : α) : List α :=
  (List.range count).map fun (bin : ℕ) => (bin : α) * spacing

/-- The square of the real part plus the square of the imaginary part of each bin, then the
frequency of each bin. -/
def powerSpectrum (xs : List α) (spacing : α) : List α :=
  ((bins xs).map fun bin => bin.1 ^ 2 + bin.2 ^ 2) ++ binFrequencies (xs.length / 2) spacing

end Field

/-- The square root of the square of the real part plus the square of the imaginary part of
each bin, then the frequency of each bin. -/
noncomputable def magnitudeSpectrum (xs : List ℝ) (spacing : ℝ) : List ℝ :=
  ((bins xs).map fun bin => Real.sqrt (bin.1 ^ 2 + bin.2 ^ 2)) ++
    binFrequencies (xs.length / 2) spacing

/-! ## Evaluation over ℚ -/

theorem binFrequencies_cast (count : ℕ) (spacing : ℚ) :
    binFrequencies count (spacing : ℝ) = (binFrequencies count spacing).map (↑) := by
  simp [binFrequencies, List.map_map, Function.comp_def]

theorem powerSpectrum_cast (xs : List ℚ) (spacing : ℚ) :
    powerSpectrum (xs.map (↑) : List ℝ) (spacing : ℝ) = (powerSpectrum xs spacing).map (↑) := by
  unfold powerSpectrum
  rw [List.length_map, binFrequencies_cast, bins_map, List.map_append]
  simp [List.map_map, Function.comp_def]

/-- The magnitudes are within their bounds when the sums of the squares are between the squares
that the bounds give, and the frequencies are within theirs. -/
theorem magnitudeSpectrum_within {qs : List ℚ} {spacing : ℚ} {roots rest : List (ℚ × ℚ)}
    (hroots : EachSquareWithin ((bins qs).map fun bin => bin.1 ^ 2 + bin.2 ^ 2) roots)
    (hrest : EachWithin (binFrequencies (qs.length / 2) spacing) rest) :
    EachWithin (magnitudeSpectrum (qs.map (↑) : List ℝ) (spacing : ℝ)) (roots ++ rest) := by
  unfold magnitudeSpectrum
  rw [List.length_map]
  refine eachWithin_append (eachWithin_sqrt_of_rat ?_ hroots)
    (eachWithin_of_rat (binFrequencies_cast _ _) hrest)
  rw [bins_map, List.map_map, List.map_map]
  apply List.map_congr_left
  intro bin _
  simp

/-!
## The log spectrum
-/

/-- The power that the log coefficient is 0 at and below: 2 to the power -104, the square of
the step from 1 to the next double. -/
def logFloor : ℚ := 1 / 2 ^ 104

/-- The log coefficient of a power: one more than its logarithm over the opposite of the
logarithm of the floor, and 0 for a power that is not above the floor. -/
noncomputable def logCoefficient (power : ℝ) : ℝ :=
  if (logFloor : ℝ) < power then 1 + Real.log power / -Real.log (logFloor : ℝ) else 0

/-- The log coefficient of the power of each bin, then the frequency of each bin. -/
noncomputable def logSpectrum (xs : List ℝ) (spacing : ℝ) : List ℝ :=
  ((bins xs).map fun bin => logCoefficient (bin.1 ^ 2 + bin.2 ^ 2)) ++
    binFrequencies (xs.length / 2) spacing

theorem log_one_div_two_pow (k : ℕ) :
    Real.log ((1 / 2 ^ k : ℚ) : ℝ) = -((k : ℝ) * Real.log 2) := by
  push_cast
  rw [one_div, Real.log_inv, Real.log_pow]

/-- The log coefficient of a power above the floor is between the bounds that those of its
logarithm and of the logarithm of 2 give. -/
theorem logCoefficient_between {power : ℚ} {lp two : ℚ × ℚ} (above : logFloor < power)
    (hp : Between (Real.log (power : ℝ)) lp) (h2 : Between (Real.log ((2 : ℚ) : ℝ)) two)
    (positive : 0 < (Bounds.mul (Bounds.exactly 104) two).1) :
    Between (logCoefficient (power : ℝ))
      (Bounds.add (Bounds.exactly 1) (Bounds.div lp (Bounds.mul (Bounds.exactly 104) two))) := by
  have span : -Real.log (logFloor : ℝ) = ((104 : ℚ) : ℝ) * Real.log ((2 : ℚ) : ℝ) := by
    rw [logFloor, log_one_div_two_pow 104]
    push_cast
    ring
  have higher : (logFloor : ℝ) < (power : ℝ) := Rat.cast_lt.mpr above
  have value : logCoefficient (power : ℝ) =
      ((1 : ℚ) : ℝ) + Real.log (power : ℝ) / (((104 : ℚ) : ℝ) * Real.log ((2 : ℚ) : ℝ)) := by
    simp only [logCoefficient, higher, ↓reduceIte, span, Rat.cast_one]
  rw [value]
  exact between_add (between_exactly 1) (between_div hp (between_mul (between_exactly 104) h2) positive)

/-- The logarithm of a rational above 0 times a power of 2 is between the bounds that those of
its logarithm and of the logarithm of 2 give. -/
theorem between_log_mul_two_pow {q : ℚ} {b two : ℚ × ℚ} (k : ℕ) (positive : 0 < q)
    (hb : Between (Real.log (q : ℝ)) b) (h2 : Between (Real.log ((2 : ℚ) : ℝ)) two) :
    Between (Real.log ((q * 2 ^ k : ℚ) : ℝ))
      (Bounds.add b (Bounds.mul (Bounds.exactly k) two)) := by
  have nonzero : (q : ℝ) ≠ 0 := by exact_mod_cast positive.ne'
  have value : Real.log ((q * 2 ^ k : ℚ) : ℝ) =
      Real.log (q : ℝ) + ((k : ℚ) : ℝ) * Real.log ((2 : ℚ) : ℝ) := by
    push_cast
    rw [Real.log_mul nonzero (by positivity), Real.log_pow]
  rw [value]
  exact between_add hb (between_mul (between_exactly k) h2)

/-- The logarithm of a rational above 0 over a power of 2 is between the bounds that those of
its logarithm and of the logarithm of 2 give. -/
theorem between_log_div_two_pow {q : ℚ} {b two : ℚ × ℚ} (k : ℕ) (positive : 0 < q)
    (hb : Between (Real.log (q : ℝ)) b) (h2 : Between (Real.log ((2 : ℚ) : ℝ)) two) :
    Between (Real.log ((q / 2 ^ k : ℚ) : ℝ))
      (Bounds.sub b (Bounds.mul (Bounds.exactly k) two)) := by
  have nonzero : (q : ℝ) ≠ 0 := by exact_mod_cast positive.ne'
  have value : Real.log ((q / 2 ^ k : ℚ) : ℝ) =
      Real.log (q : ℝ) - ((k : ℚ) : ℝ) * Real.log ((2 : ℚ) : ℝ) := by
    push_cast
    rw [Real.log_div nonzero (by positivity), Real.log_pow]
  rw [value]
  exact between_sub hb (between_mul (between_exactly k) h2)

/-- The log coefficient of a power that is not above the floor is 0. -/
theorem logCoefficient_zero {power : ℚ} (below : power ≤ logFloor) :
    Between (logCoefficient (power : ℝ)) (0, 0) := by
  have lower : ¬(logFloor : ℝ) < (power : ℝ) := not_lt.mpr (Rat.cast_le.mpr below)
  simp only [logCoefficient, lower, ↓reduceIte]
  simp [Between]

/-- The log coefficients are within their bounds when the bounds of each are, and the
frequencies are within theirs. -/
theorem logSpectrum_within {qs : List ℚ} {spacing : ℚ} {powers : List ℚ}
    {bounds coefficients rest : List (ℚ × ℚ)}
    (hp : ((bins qs).map fun bin => bin.1 ^ 2 + bin.2 ^ 2) = powers)
    (h : List.Forall₂ (fun (power : ℚ) (b : ℚ × ℚ) => Between (logCoefficient (power : ℝ)) b)
      powers bounds)
    (hd : BoundsWithin bounds coefficients)
    (hrest : EachWithin (binFrequencies (qs.length / 2) spacing) rest) :
    EachWithin (logSpectrum (qs.map (↑) : List ℝ) (spacing : ℝ)) (coefficients ++ rest) := by
  have same : (bins (qs.map (↑) : List ℝ)).map (fun bin => logCoefficient (bin.1 ^ 2 + bin.2 ^ 2)) =
      powers.map fun (power : ℚ) => logCoefficient (power : ℝ) := by
    rw [bins_map, List.map_map, ← hp, List.map_map]
    apply List.map_congr_left
    intro bin _
    simp
  unfold logSpectrum
  rw [List.length_map, same]
  refine eachWithin_append (eachWithin_of_between ?_ hd)
    (eachWithin_of_rat (binFrequencies_cast _ _) hrest)
  rw [List.forall₂_map_left_iff]
  exact h

/-!
## The phase spectrum
-/

/-- The phase of a bin: the argument of the complex number of its real and imaginary parts,
above -π and at most π, and 0 for a bin of 0. -/
noncomputable def phase (re im : ℝ) : ℝ := Complex.arg ⟨re, im⟩

/-- The phase of each bin, then the frequency of each bin. -/
noncomputable def phaseSpectrum (xs : List ℝ) (spacing : ℝ) : List ℝ :=
  ((bins xs).map fun bin => phase bin.1 bin.2) ++ binFrequencies (xs.length / 2) spacing

/-- `level`: unit. -/
theorem phaseSpectrum_level (xs : List ℝ) (spacing : ℝ) {level : ℝ} (h : 0 < level) :
    phaseSpectrum (xs.map (level * ·)) spacing = phaseSpectrum xs spacing := by
  have same : ∀ re im : ℝ, phase (level * re) (level * im) = phase re im := by
    intro re im
    have scaled : (⟨level * re, level * im⟩ : ℂ) = (level : ℂ) * ⟨re, im⟩ := by
      apply Complex.ext <;> simp
    rw [phase, phase, scaled, Complex.arg_real_mul _ h]
  unfold phaseSpectrum
  rw [List.length_map, bins_map, List.map_map]
  congr 1
  apply List.map_congr_left
  intro bin _
  exact same bin.1 bin.2

theorem phase_of_pos {re im : ℝ} (h : 0 < re) : phase re im = Real.arctan (im / re) := by
  have inside := Complex.abs_arg_lt_pi_div_two_iff.mpr (Or.inl (show 0 < (⟨re, im⟩ : ℂ).re from h))
  rw [abs_lt] at inside
  have tangent : im / re = Real.tan (Complex.arg ⟨re, im⟩) := by rw [Complex.tan_arg]
  rw [phase, tangent, Real.arctan_tan inside.1 inside.2]

/-- The phase of a bin whose real part is below 0 is that of the opposite bin, taken from or
added to π. -/
theorem phase_of_opposite {re im : ℝ} (h : re < 0) :
    Complex.arg (-(⟨re, im⟩ : ℂ)) = Real.arctan (im / re) := by
  have opposite := phase_of_pos (re := -re) (im := -im) (by linarith)
  rw [neg_div_neg_eq] at opposite
  rw [← opposite]
  rfl

theorem phase_of_neg_of_nonneg {re im : ℝ} (h : re < 0) (him : 0 ≤ im) :
    phase re im = Real.arctan (im / re) + Real.pi := by
  rcases him.lt_or_eq with him | him
  · have turned : Complex.arg (-(⟨re, im⟩ : ℂ)) = phase re im - Real.pi :=
      Complex.arg_neg_eq_arg_sub_pi_of_im_pos him
    linarith [phase_of_opposite (im := im) h]
  · subst him
    rw [phase, zero_div, Real.arctan_zero, zero_add]
    exact Complex.arg_eq_pi_iff.mpr ⟨h, rfl⟩

theorem phase_of_neg_of_neg {re im : ℝ} (h : re < 0) (him : im < 0) :
    phase re im = Real.arctan (im / re) - Real.pi := by
  have turned : Complex.arg (-(⟨re, im⟩ : ℂ)) = phase re im + Real.pi :=
    Complex.arg_neg_eq_arg_add_pi_of_im_neg him
  linarith [phase_of_opposite (im := im) h]

/-- The bounds of the phase of a bin of rationals, from the bounds of the arctangent of its
imaginary part over its real part. -/
def phaseBounds (re im : ℚ) (arctan : ℚ × ℚ) : ℚ × ℚ :=
  if 0 < re then arctan
  else if re < 0 then
    if 0 ≤ im then Bounds.add arctan piBounds else Bounds.sub arctan piBounds
  else if 0 < im then Bounds.div piBounds (Bounds.exactly 2)
  else if im < 0 then Bounds.neg (Bounds.div piBounds (Bounds.exactly 2))
  else Bounds.exactly 0

theorem between_phase {re im : ℚ} {arctan : ℚ × ℚ}
    (h : re = 0 ∨ ArctanCertificate (im / re) arctan) :
    Between (phase re im) (phaseBounds re im arctan) := by
  rcases lt_trichotomy re 0 with hre | hre | hre
  · have ha := between_arctan (h.resolve_left hre.ne)
    have below : (re : ℝ) < 0 := by exact_mod_cast hre
    push_cast at ha
    simp only [phaseBounds, hre, not_lt.mpr hre.le, ↓reduceIte]
    split_ifs with him
    · rw [phase_of_neg_of_nonneg below (by exact_mod_cast him)]
      exact between_add ha between_pi
    · rw [phase_of_neg_of_neg below (by exact_mod_cast not_le.mp him)]
      exact between_sub ha between_pi
  · subst hre
    have half := between_div between_pi (between_exactly 2) (by norm_num [Bounds.exactly])
    push_cast at half
    rcases lt_trichotomy im 0 with him | him | him
    · have down : phase ((0 : ℚ) : ℝ) im = -(Real.pi / 2) :=
        Complex.arg_eq_neg_pi_div_two_iff.mpr ⟨by simp, show (im : ℝ) < 0 by exact_mod_cast him⟩
      simp only [phaseBounds, lt_irrefl, not_lt.mpr him.le, him, ↓reduceIte]
      rw [down]
      exact between_neg half
    · subst him
      have zero : phase ((0 : ℚ) : ℝ) ((0 : ℚ) : ℝ) = 0 := by
        rw [phase, Rat.cast_zero, show (⟨0, 0⟩ : ℂ) = 0 from rfl, Complex.arg_zero]
      simp only [phaseBounds, lt_irrefl, ↓reduceIte]
      rw [zero]
      exact_mod_cast between_exactly 0
    · have up : phase ((0 : ℚ) : ℝ) im = Real.pi / 2 :=
        Complex.arg_eq_pi_div_two_iff.mpr ⟨by simp, show (0 : ℝ) < im by exact_mod_cast him⟩
      simp only [phaseBounds, lt_irrefl, him, ↓reduceIte]
      rw [up]
      exact half
  · have ha := between_arctan (h.resolve_left hre.ne')
    push_cast at ha
    simp only [phaseBounds, hre, ↓reduceIte]
    rw [phase_of_pos (by exact_mod_cast hre)]
    exact ha

/-- The phases are within their bounds when the bounds of each are, and the frequencies are
within theirs. -/
theorem phaseSpectrum_within {qs : List ℚ} {spacing : ℚ} {parts : List (ℚ × ℚ)}
    {bounds phases rest : List (ℚ × ℚ)}
    (hp : bins qs = parts)
    (h : List.Forall₂ (fun (bin : ℚ × ℚ) (b : ℚ × ℚ) => Between (phase bin.1 bin.2) b)
      parts bounds)
    (hd : BoundsWithin bounds phases)
    (hrest : EachWithin (binFrequencies (qs.length / 2) spacing) rest) :
    EachWithin (phaseSpectrum (qs.map (↑) : List ℝ) (spacing : ℝ)) (phases ++ rest) := by
  have same : (bins (qs.map (↑) : List ℝ)).map (fun bin => phase bin.1 bin.2) =
      parts.map fun (bin : ℚ × ℚ) => phase (bin.1 : ℝ) (bin.2 : ℝ) := by
    rw [bins_map, hp, List.map_map]
    rfl
  unfold phaseSpectrum
  rw [List.length_map, same]
  refine eachWithin_append (eachWithin_of_between ?_ hd)
    (eachWithin_of_rat (binFrequencies_cast _ _) hrest)
  rw [List.forall₂_map_left_iff]
  exact h

/-!
## The level law

The level of the data moves the real and the imaginary part of each bin; the result keeps the
frequencies of its bins. `log_spectrum` states no level law.
-/

theorem length_bins {α : Type*} (xs : List α) : (bins xs).length = xs.length / 2 := by
  simp only [bins, List.length_zip, List.length_take, List.length_drop]
  omega

/-- `level`: unit. -/
theorem powerSpectrum_level (xs : List ℝ) (spacing level : ℝ) :
    powerSpectrum (xs.map (level * ·)) spacing = amplitudesTimes (level ^ 2) (powerSpectrum xs spacing) := by
  unfold powerSpectrum
  rw [amplitudesTimes_append _ (by simp [length_bins, binFrequencies]), bins_map, List.length_map,
    List.map_map, List.map_map]
  congr 1
  apply List.map_congr_left
  intro bin _
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd]
  ring

/-- `level`: unit. -/
theorem magnitudeSpectrum_level (xs : List ℝ) (spacing : ℝ) {level : ℝ} (h : 0 < level) :
    magnitudeSpectrum (xs.map (level * ·)) spacing =
      amplitudesTimes level (magnitudeSpectrum xs spacing) := by
  unfold magnitudeSpectrum
  rw [amplitudesTimes_append _ (by simp [length_bins, binFrequencies]), bins_map, List.length_map,
    List.map_map, List.map_map]
  congr 1
  apply List.map_congr_left
  intro bin _
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd]
  rw [show (level * bin.1) ^ 2 + (level * bin.2) ^ 2 = level ^ 2 * (bin.1 ^ 2 + bin.2 ^ 2) by ring,
    Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq h.le]

/-!
## The sign law

The opposite of a bin has the power of the bin, and so its magnitude and its log coefficient.
Its phase is half a turn from that of the bin, π more or π less as keeps it above -π and at
most π, and a bin of 0 stays at 0. No effect of `invariance` is a half turn, so `phase_spectrum`
states no `sign` law, and `phaseSpectrum_neg` with `phase_neg` proves what the negated data
gives.
-/

/-- `sign`: unchanged. -/
theorem powerSpectrum_neg (xs : List ℝ) (spacing : ℝ) :
    powerSpectrum (xs.map (-·)) spacing = powerSpectrum xs spacing := by
  unfold powerSpectrum
  rw [bins_map, List.length_map, List.map_map]
  congr 1
  apply List.map_congr_left
  intro bin _
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd, neg_sq]

/-- `sign`: unchanged. -/
theorem magnitudeSpectrum_neg (xs : List ℝ) (spacing : ℝ) :
    magnitudeSpectrum (xs.map (-·)) spacing = magnitudeSpectrum xs spacing := by
  unfold magnitudeSpectrum
  rw [bins_map, List.length_map, List.map_map]
  congr 1
  apply List.map_congr_left
  intro bin _
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd, neg_sq]

/-- `sign`: unchanged. -/
theorem logSpectrum_neg (xs : List ℝ) (spacing : ℝ) :
    logSpectrum (xs.map (-·)) spacing = logSpectrum xs spacing := by
  unfold logSpectrum
  rw [bins_map, List.length_map, List.map_map]
  congr 1
  apply List.map_congr_left
  intro bin _
  simp only [Function.comp_apply, Prod.map_fst, Prod.map_snd, neg_sq]

/-- The phase of the opposite of a bin that is not 0 is the phase of the bin and half a turn,
as angles. -/
theorem phase_neg {re im : ℝ} (h : re ≠ 0 ∨ im ≠ 0) :
    ((phase (-re) (-im) : ℝ) : Real.Angle) = (phase re im : ℝ) + (Real.pi : Real.Angle) := by
  have opposite : (⟨-re, -im⟩ : ℂ) = -⟨re, im⟩ := by
    apply Complex.ext <;> simp
  have nonzero : (⟨re, im⟩ : ℂ) ≠ 0 := by
    intro zero
    have real := congrArg Complex.re zero
    have imaginary := congrArg Complex.im zero
    simp only [Complex.zero_re, Complex.zero_im] at real imaginary
    rcases h with h | h
    · exact h real
    · exact h imaginary
  rw [phase, phase, opposite, Complex.arg_neg_coe_angle nonzero]

/-- The phase spectrum of the negated values has the phase of the opposite of each bin, and the
frequencies as they were. -/
theorem phaseSpectrum_neg (xs : List ℝ) (spacing : ℝ) :
    phaseSpectrum (xs.map (-·)) spacing =
      ((bins xs).map fun bin => phase (-bin.1) (-bin.2)) ++
        binFrequencies (xs.length / 2) spacing := by
  unfold phaseSpectrum
  rw [bins_map, List.length_map, List.map_map]
  rfl

end XtractSpec
