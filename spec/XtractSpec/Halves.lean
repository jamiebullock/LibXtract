/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib

/-!
# A list read through its halves

The kernel reads the value at a place of a list by walking the list to it,
so a definition that reads every place of a long list by its index costs the
square of the count. `Halves.of` is the first `2 ^ depth` values of a list as
a tree that halves them at each level, and `Halves.reader` reads a place
through it in `depth` steps. `Halves.reader_eq` says that the reader is the
list's own value at every place, so a definition stated on the value at each
place takes either.
-/

namespace XtractSpec

/-- Values as a tree: one value, or the values of a lower and of a higher half. -/
inductive Halves (α : Type*) where
  | leaf (value : α)
  | node (low high : Halves α)

namespace Halves

variable {α : Type*}

/-- The first `2 ^ depth` values of a list as a tree, with `default` where the list has none,
and the values after them. -/
def first (default : α) : ℕ → List α → Halves α × List α
  | 0, l => (leaf (l.headD default), l.tail)
  | depth + 1, l =>
    let low := first default depth l
    let high := first default depth low.2
    (node low.1 high.1, high.2)

/-- The first `2 ^ depth` values of a list, with `default` where the list has none. -/
def of (default : α) (depth : ℕ) (l : List α) : Halves α :=
  (first default depth l).1

/-- The value at a place below `2 ^ depth` of a tree of that depth. -/
def get (default : α) : ℕ → Halves α → ℕ → α
  | 0, leaf value, _ => value
  | depth + 1, node low high, place =>
    if place < 2 ^ depth then get default depth low place
    else get default depth high (place - 2 ^ depth)
  | _, _, _ => default

theorem first_snd (default : α) : ∀ (depth : ℕ) (l : List α),
    (first default depth l).2 = l.drop (2 ^ depth)
  | 0, [] => rfl
  | 0, _ :: _ => rfl
  | depth + 1, l => by
    rw [first]
    simp only [first_snd default depth]
    rw [List.drop_drop, pow_succ, mul_two]

theorem get_of (default : α) : ∀ (depth : ℕ) (l : List α) (place : ℕ), place < 2 ^ depth →
    get default depth (of default depth l) place = l.getD place default
  | 0, l, place, h => by
    obtain rfl : place = 0 := by simpa using h
    cases l <;> rfl
  | depth + 1, l, place, h => by
    have low := get_of default depth l
    have high := get_of default depth (l.drop (2 ^ depth))
    unfold of at low high ⊢
    rw [first]
    simp only [first_snd default depth, get]
    split_ifs with below
    · exact low place below
    · rw [high _ (by rw [pow_succ] at h; omega), List.getD_eq_getElem?_getD,
        List.getD_eq_getElem?_getD, List.getElem?_drop]
      congr 2
      omega

/-- The value at each place of a list of at most `2 ^ depth` values, read through its halves. -/
def reader (default : α) (depth : ℕ) (l : List α) : ℕ → α :=
  fun place => if place < 2 ^ depth then get default depth (of default depth l) place else default

theorem reader_eq (default : α) {depth : ℕ} {l : List α} (fits : l.length ≤ 2 ^ depth) :
    reader default depth l = fun place => l.getD place default := by
  funext place
  unfold reader
  split_ifs with below
  · exact get_of default depth l place below
  · rw [List.getD_eq_default _ _ (by omega)]

end Halves

end XtractSpec
