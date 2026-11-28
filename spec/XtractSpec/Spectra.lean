/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.SpectralMoments

/-!
# Spectra from a complex spectrum

The definitions in `src/features.json` of `power_spectrum` and
`magnitude_spectrum`. The data is the real parts of the bins of a transform,
then the imaginary parts of the same bins, which `bins` pairs. The result
has a coefficient for each bin, then the frequency of each bin. The power
spectrum is stated over any field: over ℝ it is the specification, and over
ℚ it computes, which gives its values at a spectrum of doubles exactly. A
magnitude is the square root of a power, and a certificate places it by
comparing squares.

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

end XtractSpec
