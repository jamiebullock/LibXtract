/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib

/-!
# Bark coefficients

The definition in `src/features.json` of `bark_coefficients`: the sum of the
coefficients of a spectrum in each of 26 bands, with the limits of the bands
as `xtract_init_bark()` gives them for a transform size and a sample rate. A
record of reference values gives those two numbers, and the theorems here are
about the limits and the sums together.

The coefficients are stated over any field: over ℝ they are the
specification, and over ℚ they compute, which gives their values at a
spectrum of doubles exactly. A limit is the ceiling of a real number, which the
kernel does not compute. A certificate gives each limit, and a comparison of
rationals places the edge of its band in bins above the limit less one and at
or below the limit.

A theorem about a record is about the exact limits. The library takes each
limit from a product and a quotient of doubles, each rounded, and the
generator of the records asserts that no rounding of them can move a stored
record's limit to another whole number.
-/

namespace XtractSpec

/-- The lower edge of each band in hertz. -/
def barkEdges : List ℚ :=
  [0, 100, 200, 300, 400, 510, 630, 770, 920, 1080, 1270, 1480, 1720, 2000, 2320, 2700, 3150,
    3700, 4400, 5300, 6400, 7700, 9500, 12000, 15500, 20500]

section Ceiling

variable {α : Type*} [Field α] [LinearOrder α] [FloorRing α]

/-- The bin at which each band starts on the grid of a transform of `size` points: the first
bin whose frequency is at or above the lower edge of the band. -/
def barkLimits (size : ℕ) (sampleRate : α) : List ℕ :=
  barkEdges.map fun (edge : ℚ) => ⌈(edge : α) * size / sampleRate⌉₊

end Ceiling

section Field

variable {α : Type*} [Field α]

/-- The sum of the coefficients from the limit of each band up to the limit of the next, or
to the last coefficient where that comes first, and for the last band to the last
coefficient. -/
def barkCoefficients (limits : List ℕ) (xs : List α) : List α :=
  (List.range limits.length).map fun band =>
    ((xs.take (if band + 1 < limits.length then limits.getD (band + 1) 0 else xs.length)).drop
      (limits.getD band 0)).sum

end Field

/-!
## The limits

What `bark_coefficients` requires of its limits holds for the ones the
function builds: the first is 0, and none is below the one before it.
-/

theorem barkLimits_length (size : ℕ) (sampleRate : ℝ) :
    (barkLimits size sampleRate).length = 26 := by
  simp [barkLimits, barkEdges]

/-- The first band starts at bin 0. -/
theorem barkLimits_head (size : ℕ) (sampleRate : ℝ) :
    (barkLimits size sampleRate).head? = some 0 := by
  simp [barkLimits, barkEdges]

/-- At a sample rate above 0 no band starts below the one before it, which is what
`bark_coefficients` requires of its limits. -/
theorem barkLimits_pairwise (size : ℕ) {sampleRate : ℝ} (h : 0 < sampleRate) :
    (barkLimits size sampleRate).Pairwise (· ≤ ·) := by
  unfold barkLimits
  rw [List.pairwise_map]
  have edges : barkEdges.Pairwise (· ≤ ·) := by decide +kernel
  refine edges.imp ?_
  intro a b hab
  apply Nat.ceil_le_ceil
  have cast : (a : ℝ) ≤ (b : ℝ) := by exact_mod_cast hab
  gcongr

/-! ## Evaluation over ℚ -/

/-- Each limit and the edge at its place: the edge in bins is at most the limit, which is less
than the edge in bins and one. -/
def AreBarkLimits (size : ℕ) (sampleRate : ℚ) (limits : List ℕ) : Prop :=
  limits.length = barkEdges.length ∧
    ∀ pair ∈ barkEdges.zip limits,
      pair.1 * size / sampleRate ≤ (pair.2 : ℚ) ∧ (pair.2 : ℚ) < pair.1 * size / sampleRate + 1

instance (size : ℕ) (sampleRate : ℚ) (limits : List ℕ) :
    Decidable (AreBarkLimits size sampleRate limits) := by
  unfold AreBarkLimits
  infer_instance

/-- The limits at a rational sample rate are the whole numbers that a comparison of rationals
places each edge at. -/
theorem barkLimits_eq_of_rat {size : ℕ} {sampleRate : ℚ} {limits : List ℕ}
    (h : AreBarkLimits size sampleRate limits) :
    barkLimits size (sampleRate : ℝ) = limits := by
  apply List.ext_getElem
  · simp [barkLimits, h.1]
  · intro i h₁ h₂
    have hi : i < barkEdges.length := by simpa [barkLimits] using h₁
    have member : (barkEdges[i], limits[i]) ∈ barkEdges.zip limits := by
      rw [List.mem_iff_getElem]
      exact ⟨i, by simpa [h.1] using hi, by simp⟩
    obtain ⟨upper, lower⟩ := h.2 _ member
    simp only at upper lower
    simp only [barkLimits, List.getElem_map]
    have value : (barkEdges[i] : ℝ) * (size : ℝ) / (sampleRate : ℝ) =
        ((barkEdges[i] * size / sampleRate : ℚ) : ℝ) := by
      push_cast
      rfl
    rw [value]
    apply le_antisymm
    · exact Nat.ceil_le.mpr (by exact_mod_cast upper)
    · have least : (limits[i] : ℝ) < ((barkEdges[i] * size / sampleRate : ℚ) : ℝ) + 1 := by
        exact_mod_cast lower
      have below : (limits[i] : ℝ) < (⌈((barkEdges[i] * size / sampleRate : ℚ) : ℝ)⌉₊ : ℝ) + 1 :=
        lt_of_lt_of_le least (by gcongr; exact Nat.le_ceil _)
      exact Nat.lt_succ_iff.mp (by exact_mod_cast below)

theorem barkCoefficients_cast (limits : List ℕ) (xs : List ℚ) :
    barkCoefficients limits (xs.map (↑) : List ℝ) = (barkCoefficients limits xs).map (↑) := by
  simp only [barkCoefficients, List.map_map, List.length_map]
  apply List.map_congr_left
  intro band _
  simp only [Function.comp_apply]
  rw [← List.map_take, ← List.map_drop]
  push_cast
  rfl

/-- The coefficients of the bands that the limits of a transform size and a rational sample
rate give, at rational coefficients. -/
theorem barkCoefficients_of_limits {size : ℕ} {sampleRate : ℚ} {limits : List ℕ} (xs : List ℚ)
    (h : AreBarkLimits size sampleRate limits) :
    barkCoefficients (barkLimits size (sampleRate : ℝ)) (xs.map (↑) : List ℝ) =
      (barkCoefficients limits xs).map (↑) := by
  rw [barkLimits_eq_of_rat h, barkCoefficients_cast]

/-! ## The level law -/

/-- `level`: unit. -/
theorem barkCoefficients_level (limits : List ℕ) (xs : List ℝ) (level : ℝ) :
    barkCoefficients limits (xs.map (level * ·)) =
      (barkCoefficients limits xs).map (level * ·) := by
  unfold barkCoefficients
  rw [List.map_map, List.length_map]
  apply List.map_congr_left
  intro band _
  simp only [Function.comp_apply]
  rw [← List.map_take, ← List.map_drop, List.sum_map_mul_left, List.map_id']

end XtractSpec
