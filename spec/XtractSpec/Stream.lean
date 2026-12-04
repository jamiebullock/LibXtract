/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib

/-!
# The last values of a stream

The definition in `src/features.json` of `last_n`. The feature is given one
value of a stream a call, with a state that is the stream's, and its result
after a call is the last `n` values given, the oldest first, with 0 in the
place of each value before the first call. The definition here takes the
values given up to a call as a list, in the order of the calls, and gives the
result of the last of them. It is stated over any type that has a zero: over ℝ
it is the specification, and over ℚ it computes, which gives its values at a
stream of doubles exactly.

The definition is the feature's only where the feature gives a result. The
library refuses an `n` of zero, where the result is empty here, and a call
before any value is given is not one the feature can make: the list has at
least the value of that call.
-/

namespace XtractSpec

/-- The last `n` values of the stream, the oldest first: the value at place `k` is the one
given `n - 1 - k` calls before the last, and 0 where the stream has no such call. -/
def lastN {α : Type*} [Zero α] (n : ℕ) (stream : List α) : List α :=
  (List.range n).map fun k =>
    if n ≤ stream.length + k then stream.getD (stream.length + k - n) 0 else 0

theorem length_lastN {α : Type*} [Zero α] (n : ℕ) (stream : List α) :
    (lastN n stream).length = n := by
  simp [lastN]

/-!
## The result as the end of the stream

The library keeps the last `n` values in a buffer and writes them out at each
call. The laws below say what that leaves in the result: the end of the
stream, after zeros while the stream is shorter than `n`, and from one call
to the next the oldest value gone and the new one last.
-/

/-- The result is the end of the stream with `n` zeros before its first value. -/
theorem lastN_eq_drop_padded {α : Type*} [Zero α] (n : ℕ) (stream : List α) :
    lastN n stream = (List.replicate n 0 ++ stream).drop stream.length := by
  apply List.ext_getElem
  · simp [lastN]
  · intro k h₁ h₂
    have hk : k < n := by simpa [lastN] using h₁
    simp only [lastN, List.getElem_map, List.getElem_range, List.getElem_drop]
    by_cases h : n ≤ stream.length + k
    · simp only [h, ↓reduceIte]
      rw [List.getElem_append_right (by simpa using h)]
      simp only [List.length_replicate]
      rw [List.getD_eq_getElem]
    · simp only [h, ↓reduceIte]
      rw [List.getElem_append_left (by simpa using Nat.lt_of_not_ge h)]
      simp

/-- A stream of at least `n` values gives its last `n`. -/
theorem lastN_eq_drop {α : Type*} [Zero α] {n : ℕ} {stream : List α} (h : n ≤ stream.length) :
    lastN n stream = stream.drop (stream.length - n) := by
  rw [lastN_eq_drop_padded, List.drop_append, List.length_replicate,
    List.drop_eq_nil_of_le (by simpa using h), List.nil_append]

/-- A stream of fewer than `n` values gives them after a zero for each value it lacks. -/
theorem lastN_eq_zeros_append {α : Type*} [Zero α] {n : ℕ} {stream : List α}
    (h : stream.length ≤ n) :
    lastN n stream = List.replicate (n - stream.length) 0 ++ stream := by
  rw [lastN_eq_drop_padded, List.drop_append_of_le_length (by simpa using h)]
  simp

/-- A call with one more value drops the oldest value of the result and puts the new one
last. -/
theorem lastN_concat {α : Type*} [Zero α] {n : ℕ} (hn : 0 < n) (stream : List α) (v : α) :
    lastN n (stream ++ [v]) = (lastN n stream).drop 1 ++ [v] := by
  rw [lastN_eq_drop_padded, lastN_eq_drop_padded, List.drop_drop, List.length_append,
    List.length_singleton, ← List.append_assoc,
    List.drop_append_of_le_length (by simp; omega)]

/-! ## Evaluation over ℚ -/

theorem lastN_map {α β : Type*} [Zero α] [Zero β] (f : α → β) (hf : f 0 = 0) (n : ℕ)
    (stream : List α) : lastN n (stream.map f) = (lastN n stream).map f := by
  simp only [lastN, List.length_map, List.map_map]
  apply List.map_congr_left
  intro k _
  simp only [Function.comp_apply]
  split_ifs
  · rw [← hf, List.getD_map]
  · exact hf.symm

theorem lastN_cast (n : ℕ) (stream : List ℚ) :
    lastN n (stream.map (↑) : List ℝ) = (lastN n stream).map (↑) :=
  lastN_map _ Rat.cast_zero n stream

/-- The last values of a stream of doubles that has at least `n` values: the stream less its
values before them. -/
theorem lastN_cast_drop (n : ℕ) (stream : List ℚ) (h : n ≤ stream.length) :
    lastN n (stream.map (↑) : List ℝ) = (stream.drop (stream.length - n)).map (↑) := by
  rw [lastN_cast, lastN_eq_drop h]

/-! ## The level law -/

/-- `level`: unit. -/
theorem lastN_level (n : ℕ) (stream : List ℝ) (level : ℝ) :
    lastN n (stream.map (level * ·)) = (lastN n stream).map (level * ·) :=
  lastN_map _ (mul_zero level) n stream

end XtractSpec
