/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import Mathlib

/-!
# The sums of the products at every lag by one product

The sum of the products of each whole number of a list and the one a lag
after it, at every lag, is a coefficient of the product of two polynomials:
the one whose coefficients are the list from its last value, and the one
whose coefficients are the list. A polynomial at a base `B` is one integer,
its coefficients packed as digits, and the product of two such integers is
the product of the polynomials at `B`. Where every coefficient of the
product is below half the base in magnitude, each is a digit of that integer
once half the base is added at every place, so one product of two integers
gives the sums at every lag.

`lagSums_eq_packed` is that statement, for a list whose values are at most
`M` in magnitude and a half base `H` above the count of the values times
`M` squared.

`packedInt` is what the proof reads. The kernel carries every partial result of
a definition that it evaluates, and the partial sums of `packedInt` add up to
the size of the integer times the count of the values. `lagSumsPacked` packs
its lists and takes its digits by halves, `packedFirst` and `digitsOnto`,
where they add up to the size of the integer times the depth.
-/

namespace XtractSpec

/-- The integer whose digits in base `B` are the values, lowest first. A value may be any
integer. -/
def packedInt (B : ℤ) : List ℤ → ℤ
  | [] => 0
  | a :: l => a + B * packedInt B l

/-- The sum of two lists place by place, the longer one kept past the end of the other. -/
def addLists : List ℤ → List ℤ → List ℤ
  | [], ys => ys
  | a :: xs, [] => a :: xs
  | a :: xs, b :: ys => (a + b) :: addLists xs ys

/-- The coefficients of the product of two polynomials given by their coefficients. -/
def mulLists : List ℤ → List ℤ → List ℤ
  | [], _ => []
  | a :: xs, ys => addLists (ys.map (a * ·)) (0 :: mulLists xs ys)

theorem packedInt_addLists (B : ℤ) : ∀ xs ys : List ℤ,
    packedInt B (addLists xs ys) = packedInt B xs + packedInt B ys
  | [], ys => by simp [addLists, packedInt]
  | a :: xs, [] => by simp [addLists, packedInt]
  | a :: xs, b :: ys => by
    rw [addLists, packedInt, packedInt, packedInt, packedInt_addLists B xs ys]
    ring

theorem packedInt_map_mul (B a : ℤ) (ys : List ℤ) : packedInt B (ys.map (a * ·)) = a * packedInt B ys := by
  induction ys with
  | nil => simp [packedInt]
  | cons b ys ih => rw [List.map_cons, packedInt, packedInt, ih]; ring

theorem packedInt_mulLists (B : ℤ) (xs ys : List ℤ) :
    packedInt B (mulLists xs ys) = packedInt B xs * packedInt B ys := by
  induction xs with
  | nil => simp [mulLists, packedInt]
  | cons a xs ih =>
    rw [mulLists, packedInt_addLists, packedInt_map_mul, packedInt, packedInt, ih]
    ring

theorem getD_addLists : ∀ (xs ys : List ℤ) (m : ℕ),
    (addLists xs ys).getD m 0 = xs.getD m 0 + ys.getD m 0
  | [], ys, m => by simp [addLists]
  | a :: xs, [], m => by simp [addLists]
  | a :: xs, b :: ys, 0 => by simp [addLists]
  | a :: xs, b :: ys, m + 1 => by
    rw [addLists, List.getD_cons_succ, List.getD_cons_succ, List.getD_cons_succ, getD_addLists xs ys m]

theorem getD_map_mul (a : ℤ) (ys : List ℤ) (m : ℕ) :
    (ys.map (a * ·)).getD m 0 = a * ys.getD m 0 := by
  induction ys generalizing m with
  | nil => simp
  | cons b ys ih =>
    cases m with
    | zero => simp
    | succ m => rw [List.map_cons, List.getD_cons_succ, List.getD_cons_succ, ih]

/-- A coefficient of the product is the sum of the products of the coefficients whose places
sum to its place. -/
theorem getD_mulLists (ys : List ℤ) : ∀ (xs : List ℤ) (m : ℕ),
    (mulLists xs ys).getD m 0 = ∑ i ∈ Finset.range (m + 1), xs.getD i 0 * ys.getD (m - i) 0 := by
  intro xs
  induction xs with
  | nil => intro m; simp [mulLists]
  | cons a xs ih =>
    intro m
    rw [mulLists, getD_addLists, getD_map_mul, Finset.sum_range_succ']
    cases m with
    | zero => simp
    | succ m =>
      rw [List.getD_cons_succ, ih m, add_comm]
      simp

/-- The sum of the products of two lists place by place, by the places. -/
theorem sum_zip_mul : ∀ xs ys : List ℤ,
    ((xs.zip ys).map fun p => p.1 * p.2).sum =
      ∑ n ∈ Finset.range xs.length, xs.getD n 0 * ys.getD n 0
  | [], ys => by simp
  | a :: xs, [] => by simp
  | a :: xs, b :: ys => by
    rw [List.zip_cons_cons, List.map_cons, List.sum_cons, sum_zip_mul xs ys, List.length_cons,
      Finset.sum_range_succ', add_comm]
    simp

theorem getD_drop (xs : List ℤ) (k n : ℕ) : (xs.drop k).getD n 0 = xs.getD (k + n) 0 := by
  simp [List.getD_eq_getElem?_getD, List.getElem?_drop]

theorem getD_reverse (xs : List ℤ) {i : ℕ} (h : i < xs.length) :
    xs.reverse.getD i 0 = xs.getD (xs.length - 1 - i) 0 := by
  simp [List.getD_eq_getElem?_getD, List.getElem?_reverse h]

/-- The lag sum of a list is a coefficient of the product of the list from its last value and
the list: the one at the place of the count less 1 plus the lag. -/
theorem lagSum_eq_getD_mulLists (xs : List ℤ) (k : ℕ) :
    ((xs.zip (xs.drop k)).map fun p => p.1 * p.2).sum =
      (mulLists xs.reverse xs).getD (xs.length - 1 + k) 0 := by
  rcases Nat.eq_zero_or_pos xs.length with empty | positive
  · rw [List.length_eq_zero_iff] at empty
    subst empty
    simp [mulLists]
  rw [sum_zip_mul, getD_mulLists, show xs.length - 1 + k + 1 = xs.length + k by omega,
    Finset.sum_range_add]
  have past : ∑ i ∈ Finset.range k, xs.reverse.getD (xs.length + i) 0 *
      xs.getD (xs.length - 1 + k - (xs.length + i)) 0 = 0 := by
    refine Finset.sum_eq_zero fun i _ => ?_
    rw [List.getD_eq_default _ _ (by rw [List.length_reverse]; omega), zero_mul]
  rw [past, add_zero, ← Finset.sum_range_reflect]
  refine Finset.sum_congr rfl fun n hn => ?_
  rw [Finset.mem_range] at hn
  rw [getD_reverse xs (by omega), getD_drop]
  congr 2
  omega

theorem length_addLists : ∀ xs ys : List ℤ, (addLists xs ys).length = max xs.length ys.length
  | [], ys => by simp [addLists]
  | a :: xs, [] => by simp [addLists]
  | a :: xs, b :: ys => by
    rw [addLists, List.length_cons, List.length_cons, List.length_cons, length_addLists xs ys]
    omega

theorem length_mulLists_le (ys : List ℤ) : ∀ xs : List ℤ,
    (mulLists xs ys).length ≤ xs.length + ys.length
  | [] => by simp [mulLists]
  | a :: xs => by
    have ih := length_mulLists_le ys xs
    rw [mulLists, length_addLists, List.length_map, List.length_cons, List.length_cons]
    omega

theorem abs_le_of_mem_addLists {b₁ b₂ : ℤ} (h₁ : 0 ≤ b₁) (h₂ : 0 ≤ b₂) : ∀ xs ys : List ℤ,
    (∀ c ∈ xs, |c| ≤ b₁) → (∀ c ∈ ys, |c| ≤ b₂) → ∀ c ∈ addLists xs ys, |c| ≤ b₁ + b₂
  | [], ys, _, hy => fun c hc => by
    rw [addLists] at hc
    linarith [hy c hc]
  | a :: xs, [], hx, _ => fun c hc => by
    rw [addLists] at hc
    linarith [hx c hc]
  | a :: xs, b :: ys, hx, hy => fun c hc => by
    rw [addLists, List.mem_cons] at hc
    rcases hc with rfl | hc
    · exact (abs_add_le a b).trans (add_le_add (hx a (by simp)) (hy b (by simp)))
    · exact abs_le_of_mem_addLists h₁ h₂ xs ys (fun c hc => hx c (by simp [hc]))
        (fun c hc => hy c (by simp [hc])) c hc

/-- No coefficient of a product is above the count of the first values times the bounds of
the two. -/
theorem abs_le_of_mem_mulLists {M M' : ℤ} (hM : 0 ≤ M) (hM' : 0 ≤ M') (ys : List ℤ)
    (hy : ∀ y ∈ ys, |y| ≤ M') : ∀ xs : List ℤ, (∀ x ∈ xs, |x| ≤ M) →
      ∀ c ∈ mulLists xs ys, |c| ≤ xs.length * (M * M')
  | [], _ => fun c hc => by simp [mulLists] at hc
  | a :: xs, hx => fun c hc => by
    have ih := abs_le_of_mem_mulLists hM hM' ys hy xs fun x hx' => hx x (by simp [hx'])
    have product : 0 ≤ M * M' := mul_nonneg hM hM'
    have count : (0 : ℤ) ≤ xs.length * (M * M') := mul_nonneg (by positivity) product
    have first : ∀ c ∈ ys.map (a * ·), |c| ≤ M * M' := by
      intro c hc
      obtain ⟨y, hy', rfl⟩ := List.mem_map.mp hc
      rw [abs_mul]
      exact mul_le_mul (hx a (by simp)) (hy y hy') (abs_nonneg _) hM
    have rest : ∀ c ∈ (0 : ℤ) :: mulLists xs ys, |c| ≤ xs.length * (M * M') := by
      intro c hc
      rcases List.mem_cons.mp hc with rfl | hc
      · simpa using count
      · exact ih c hc
    have bound := abs_le_of_mem_addLists product count _ _ first rest c hc
    rw [List.length_cons]
    push_cast
    linarith

/-- Coefficients below `H` in magnitude, each plus `H`, are digits in base `2 H`. -/
theorem digit_of_mem_addLists_replicate {H : ℤ} (hH : 0 < H) : ∀ (cs : List ℤ) (n : ℕ),
    cs.length ≤ n → (∀ c ∈ cs, |c| < H) →
      ∀ d ∈ addLists cs (List.replicate n H), 0 ≤ d ∧ d < 2 * H
  | [], n, _, _ => fun d hd => by
    rw [addLists] at hd
    rw [List.eq_of_mem_replicate hd]
    constructor <;> linarith
  | c :: cs, 0, hlen, _ => by simp at hlen
  | c :: cs, n + 1, hlen, hcs => fun d hd => by
    rw [List.replicate_succ, addLists, List.mem_cons] at hd
    rcases hd with rfl | hd
    · have := abs_lt.mp (hcs c (by simp))
      constructor <;> linarith
    · exact digit_of_mem_addLists_replicate hH cs n (by simpa using hlen)
        (fun c hc => hcs c (by simp [hc])) d hd

/-- A digit of a packed integer whose values are digits is the value at its place. -/
theorem packedInt_digit {B : ℤ} (hB : 0 < B) : ∀ (ds : List ℤ) (m : ℕ),
    (∀ d ∈ ds, 0 ≤ d ∧ d < B) → packedInt B ds / B ^ m % B = ds.getD m 0
  | [], m, _ => by simp [packedInt]
  | a :: ds, 0, h => by
    have ha := h a (by simp)
    rw [packedInt, pow_zero, Int.ediv_one, Int.add_mul_emod_self_left, List.getD_cons_zero]
    exact Int.emod_eq_of_lt ha.1 ha.2
  | a :: ds, m + 1, h => by
    have ha := h a (by simp)
    rw [packedInt, pow_succ', ← Int.ediv_ediv_of_nonneg hB.le, Int.add_mul_ediv_left _ _ hB.ne',
      Int.ediv_eq_zero_of_lt ha.1 ha.2, zero_add, List.getD_cons_succ]
    exact packedInt_digit hB ds m fun d hd => h d (by simp [hd])

theorem packedInt_take_add_drop (B : ℤ) : ∀ (k : ℕ) (l : List ℤ),
    packedInt B (l.take k) + B ^ k * packedInt B (l.drop k) = packedInt B l
  | 0, l => by simp [packedInt]
  | k + 1, [] => by simp [packedInt]
  | k + 1, a :: l => by
    rw [List.take_succ_cons, List.drop_succ_cons, packedInt, packedInt, ← packedInt_take_add_drop B k l]
    ring

/-- The integer of `packedInt` of the first `2 ^ depth` values of a list, as the integer of their
first half plus the integer of their second half at the place of the half, and the values after
them. -/
def packedFirst (B : ℤ) : ℕ → List ℤ → ℤ × List ℤ
  | 0, l => (l.headD 0, l.tail)
  | depth + 1, l =>
    let low := packedFirst B depth l
    let high := packedFirst B depth low.2
    (low.1 + B ^ 2 ^ depth * high.1, high.2)

theorem packedFirst_eq (B : ℤ) : ∀ (depth : ℕ) (l : List ℤ),
    packedFirst B depth l = (packedInt B (l.take (2 ^ depth)), l.drop (2 ^ depth))
  | 0, [] => rfl
  | 0, a :: l => by
    have one : packedInt B [a] = a := by rw [packedInt, packedInt, mul_zero, add_zero]
    rw [packedFirst, pow_zero]
    exact Prod.ext one.symm rfl
  | depth + 1, l => by
    rw [packedFirst]
    simp only [packedFirst_eq B depth]
    rw [← packedInt_take_add_drop B (2 ^ depth) (l.take (2 ^ (depth + 1))), List.take_take,
      List.drop_take, List.drop_drop, pow_succ, mul_two, Nat.add_sub_cancel,
      Nat.min_eq_left (Nat.le_add_right _ _)]

theorem packedFirst_fst (B : ℤ) {depth : ℕ} {l : List ℤ} (fits : l.length ≤ 2 ^ depth) :
    (packedFirst B depth l).1 = packedInt B l := by
  rw [packedFirst_eq, List.take_of_length_le fits]

/-- The `2 ^ depth` lowest digits of an integer in base `B`, lowest first, as the digits of its
remainder by the place of the half and then the digits of its quotient by it. -/
def digitsHalves (B : ℤ) : ℕ → ℤ → List ℤ
  | 0, n => [n % B]
  | depth + 1, n =>
    digitsHalves B depth (n % B ^ 2 ^ depth) ++ digitsHalves B depth (n / B ^ 2 ^ depth)

theorem length_digitsHalves (B : ℤ) : ∀ (depth : ℕ) (n : ℤ),
    (digitsHalves B depth n).length = 2 ^ depth
  | 0, _ => rfl
  | depth + 1, n => by
    rw [digitsHalves, List.length_append, length_digitsHalves B depth, length_digitsHalves B depth,
      pow_succ, mul_two]

/-- A digit of the remainder by a higher place is that digit of the integer. -/
theorem digit_emod {B : ℤ} (hB : 0 < B) (n : ℤ) {m h : ℕ} (lt : m < h) :
    n % B ^ h / B ^ m % B = n / B ^ m % B := by
  have split : B ^ h = B ^ m * (B * B ^ (h - m - 1)) := by
    rw [← pow_succ', ← pow_add]
    congr 1
    omega
  have whole : n / B ^ m = n % B ^ h / B ^ m + B * (B ^ (h - m - 1) * (n / B ^ h)) := by
    conv_lhs => rw [← Int.emod_add_mul_ediv n (B ^ h)]
    rw [show B ^ h * (n / B ^ h) = B ^ m * (B * (B ^ (h - m - 1) * (n / B ^ h))) by
      rw [split]; ring]
    exact Int.add_mul_ediv_left _ _ (pow_pos hB m).ne'
  rw [whole, Int.add_mul_emod_self_left]

theorem getD_digitsHalves {B : ℤ} (hB : 0 < B) : ∀ (depth : ℕ) (n : ℤ) (m : ℕ), m < 2 ^ depth →
    (digitsHalves B depth n).getD m 0 = n / B ^ m % B
  | 0, n, m, h => by
    obtain rfl : m = 0 := by simpa using h
    simp [digitsHalves]
  | depth + 1, n, m, h => by
    rw [digitsHalves]
    rcases Nat.lt_or_ge m (2 ^ depth) with low | high
    · rw [List.getD_append _ _ _ _ (by rwa [length_digitsHalves]),
        getD_digitsHalves hB depth _ m low, digit_emod hB n low]
    · rw [List.getD_append_right _ _ _ _ (by rwa [length_digitsHalves]), length_digitsHalves,
        getD_digitsHalves hB depth _ _ (by rw [pow_succ] at h; omega),
        Int.ediv_ediv_of_nonneg (pow_pos hB _).le, ← pow_add]
      congr 3
      omega

/-- The digits of `digitsHalves`, before the values of `rest`. -/
def digitsOnto (B : ℤ) : ℕ → ℤ → List ℤ → List ℤ
  | 0, n, rest => n % B :: rest
  | depth + 1, n, rest =>
    digitsOnto B depth (n % B ^ 2 ^ depth) (digitsOnto B depth (n / B ^ 2 ^ depth) rest)

theorem digitsOnto_eq (B : ℤ) : ∀ (depth : ℕ) (n : ℤ) (rest : List ℤ),
    digitsOnto B depth n rest = digitsHalves B depth n ++ rest
  | 0, _, _ => rfl
  | depth + 1, n, rest => by
    rw [digitsOnto, digitsOnto_eq B depth, digitsOnto_eq B depth, digitsHalves,
      List.append_assoc]

/-- The sum at every lag of the products of each value and the value that lag after it, for at
most `2 ^ depth` values, from one product of two packed integers: the digits of the product
from the place of the count less 1, each less the `H` that the sum of the packed `H`s adds to
it. -/
def lagSumsPacked (H : ℤ) (depth : ℕ) (xs : List ℤ) : List ℤ :=
  (((digitsOnto (2 * H) (depth + 1)
      ((packedFirst (2 * H) depth xs.reverse).1 * (packedFirst (2 * H) depth xs).1 +
        (packedFirst (2 * H) (depth + 1) (List.replicate (2 * xs.length) H)).1) []).drop
    (xs.length - 1)).take xs.length).map (· - H)

theorem lagSums_eq_packed (xs : List ℤ) {H M : ℤ} {depth : ℕ} (fits : xs.length ≤ 2 ^ depth)
    (hM : ∀ x ∈ xs, |x| ≤ M) (hH : xs.length * (M * M) < H) :
    ((List.range xs.length).map fun k => ((xs.zip (xs.drop k)).map fun p => p.1 * p.2).sum) =
      lagSumsPacked H depth xs := by
  rcases Nat.eq_zero_or_pos xs.length with empty | positive
  · rw [List.length_eq_zero_iff] at empty
    subst empty
    simp [lagSumsPacked]
  have hM0 : 0 ≤ M := by
    obtain ⟨x, hx⟩ := List.exists_mem_of_length_pos positive
    exact (abs_nonneg x).trans (hM x hx)
  have hH0 : 0 < H := lt_of_le_of_lt (mul_nonneg (by positivity) (mul_nonneg hM0 hM0)) hH
  have hB : (0 : ℤ) < 2 * H := by linarith
  have coefficients : ∀ c ∈ mulLists xs.reverse xs, |c| < H := by
    intro c hc
    have := abs_le_of_mem_mulLists hM0 hM0 xs hM xs.reverse (fun x hx => hM x (List.mem_reverse.mp hx))
      c hc
    rw [List.length_reverse] at this
    exact lt_of_le_of_lt this hH
  have digits := digit_of_mem_addLists_replicate hH0 (mulLists xs.reverse xs) (2 * xs.length)
    (by have := length_mulLists_le xs xs.reverse; rw [List.length_reverse] at this; omega)
    coefficients
  have double : 2 * xs.length ≤ 2 ^ (depth + 1) := by
    rw [pow_succ]
    omega
  have whole : (packedFirst (2 * H) depth xs.reverse).1 * (packedFirst (2 * H) depth xs).1 +
      (packedFirst (2 * H) (depth + 1) (List.replicate (2 * xs.length) H)).1 =
      packedInt (2 * H) (addLists (mulLists xs.reverse xs) (List.replicate (2 * xs.length) H)) := by
    rw [packedFirst_fst _ (by rwa [List.length_reverse]), packedFirst_fst _ fits,
      packedFirst_fst _ (by rwa [List.length_replicate]), packedInt_addLists, packedInt_mulLists]
  refine List.ext_getElem ?_ fun k h₁ h₂ => ?_
  · simp only [lagSumsPacked, digitsOnto_eq, List.append_nil, List.length_map, List.length_range,
      List.length_take, List.length_drop, length_digitsHalves]
    omega
  · have hk : k < xs.length := by simpa using h₁
    simp only [lagSumsPacked, digitsOnto_eq, List.append_nil, List.getElem_map,
      List.getElem_range, List.getElem_take, List.getElem_drop]
    rw [← List.getD_eq_getElem _ 0, getD_digitsHalves hB _ _ _ (by omega), whole,
      packedInt_digit hB _ _ digits, getD_addLists, lagSum_eq_getD_mulLists,
      List.getD_eq_getElem _ 0 (show xs.length - 1 + k < (List.replicate (2 * xs.length) H).length by
        rw [List.length_replicate]; omega),
      List.getElem_replicate]
    ring

end XtractSpec
