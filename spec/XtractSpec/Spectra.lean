/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Interval
import XtractSpec.SpectralMoments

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
two rationals by LeanCert, by interval arithmetic that the kernel checks,
and `logSpectrum_within` takes those to the bounds of each coefficient with
the arithmetic of `Interval.lean`. A theorem is about the exact power of
each bin. The library compares the rounded power with the floor, and the
generator of the records asserts that the comparison agrees with the exact
one for the stored spectra.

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

end XtractSpec
