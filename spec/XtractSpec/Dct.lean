/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Fourier
import XtractSpec.Interval
import XtractSpec.Trigonometry

/-!
# The cosine transform of a series

The definition in `src/features.json` of `dct`: for each `k` below the count
`N` of the values, the sum of each value `x_n` times the cosine of
`π k (2n + 1) / (2N)`. That angle is `k (2n + 1)` parts of a turn of `4N`,
and whole turns less, the part that the remainder of `k (2n + 1)` after
division by `4N` gives.

A theorem about a record has a theorem for the cosine of each part of a turn
of `4N`, which places it between two decimals by the Taylor enclosure of
`Trigonometry.lean`, and `dct_within` carries those through the sums. The
feature takes the table of the cosines that `xtract_init_dct` builds, or no
table, and gives the same values either way.

The library refuses a series of no values.
-/

namespace XtractSpec

/-- Coefficient `k` of the cosine transform: the sum of each value `x_n` times the cosine of
`π k (2n + 1) / (2N)`, for the count `N` of the values. -/
noncomputable def dctAt (xs : List ℝ) (k : ℕ) : ℝ :=
  (xs.zipIdx.map fun p => p.1 * Real.cos (Real.pi * k * (2 * p.2 + 1) / (2 * xs.length))).sum

/-- Every coefficient of the cosine transform, from 0. -/
noncomputable def dct (xs : List ℝ) : List ℝ :=
  (List.range xs.length).map (dctAt xs)

theorem dct_angle (k n count : ℕ) :
    Real.pi * k * (2 * n + 1) / (2 * count) = 2 * Real.pi * (k * (2 * n + 1) : ℕ) / (4 * count : ℕ) := by
  push_cast
  rcases Nat.eq_zero_or_pos count with rfl | positive
  · simp
  · have hc : (count : ℝ) ≠ 0 := by exact_mod_cast positive.ne'
    field_simp
    ring

/-! ## Evaluation over ℚ -/

/-- The bounds of coefficient `k`: the bounds of each value times those of the cosine at the
remainder of `k (2n + 1)` after division by `4N`, which `table` gives, summed. -/
def dctBounds (qs : List ℚ) (table : List (ℚ × ℚ)) (k : ℕ) : ℚ × ℚ :=
  Bounds.sum (qs.zipIdx.map fun p =>
    Bounds.mul (Bounds.exactly p.1) (table.getD (k * (2 * p.2 + 1) % (4 * qs.length)) (0, 0)))

/-- A coefficient is between the bounds that the table of the cosines of the parts of a turn of
`4N` gives. -/
theorem between_dctAt {qs : List ℚ} {table : List (ℚ × ℚ)}
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * j / (4 * qs.length : ℕ))) b)
      (List.range (4 * qs.length)) table) (k : ℕ) :
    Between (dctAt (qs.map (↑) : List ℝ) k) (dctBounds qs table k) := by
  unfold dctAt dctBounds
  apply between_sum
  rw [List.length_map, List.zipIdx_map, List.map_map, List.forall₂_map_left_iff,
    List.forall₂_map_right_iff, List.forall₂_same]
  intro p hp
  have inside := List.mem_zipIdx' (x := p.1) (i := p.2) hp
  have positive : 0 < 4 * qs.length := by omega
  have entry := between_of_table (f := fun j => Real.cos (2 * Real.pi * j / (4 * qs.length : ℕ)))
    hcos (Nat.mod_lt (k * (2 * p.2 + 1)) positive)
  simp only [Function.comp_apply, Prod.map, id]
  rw [dct_angle, cos_turn_mod _ _ positive]
  exact between_mul (between_exactly p.1) entry

/-- The cosine transform is within the expected values when the bounds that the table of the
cosines gives are. -/
theorem dct_within {qs : List ℚ} {count : ℕ} {table expected : List (ℚ × ℚ)}
    (hcount : qs.length = count)
    (hcos : List.Forall₂
      (fun (j : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * j / (4 * count : ℕ))) b)
      (List.range (4 * count)) table)
    (hd : BoundsWithin ((List.range count).map (dctBounds qs table)) expected) :
    EachWithin (dct (qs.map (↑) : List ℝ)) expected := by
  subst hcount
  refine eachWithin_of_between ?_ hd
  unfold dct
  rw [List.length_map, List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro k _
  exact between_dctAt hcos k

/-!
## Invariance

The law that `invariance` states for `dct` in `src/features.json`, and the
level law: each coefficient is a sum of the values times fixed cosines.
-/

theorem dctAt_scale (xs : List ℝ) (level : ℝ) (k : ℕ) :
    dctAt (xs.map (level * ·)) k = level * dctAt xs k := by
  unfold dctAt
  rw [List.length_map, List.zipIdx_map, List.map_map, ← List.sum_map_mul_left]
  congr 1
  apply List.map_congr_left
  intro p _
  simp only [Function.comp_apply, Prod.map, id]
  ring

/-- `level`: unit. -/
theorem dct_level (xs : List ℝ) (level : ℝ) :
    dct (xs.map (level * ·)) = (dct xs).map (level * ·) := by
  unfold dct
  rw [List.length_map, List.map_map]
  apply List.map_congr_left
  intro k _
  exact dctAt_scale xs level k

/-- `sign`: negated. -/
theorem dct_neg (xs : List ℝ) : dct (xs.map (-·)) = (dct xs).map (-·) := by
  have negated : (xs.map (-·)) = xs.map ((-1 : ℝ) * ·) := by
    apply List.map_congr_left
    intro x _
    ring
  rw [negated, dct_level]
  apply List.map_congr_left
  intro x _
  ring

end XtractSpec
