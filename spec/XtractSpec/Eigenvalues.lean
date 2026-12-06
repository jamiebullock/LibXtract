/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Multivariate

/-!
# The principal variances of a matrix

The definition in `src/features.json` of `principal_variances`. The data is a
square matrix of `C` rows stored by rows, and the feature reads its diagonal
and the values above it: the matrix is symmetric, with the value in row `i`
and column `j`, for `i ≤ j`, at place `i C + j`. The principal variances are
its eigenvalues from the largest, which are real since the matrix is
symmetric: `Matrix.IsHermitian.eigenvalues₀` of Mathlib.

An eigenvalue of a matrix of more than one row is in general no rational. A
certificate places each between two rationals: the characteristic polynomial
has a different sign at the two of each pair, and the pairs are apart and
ordered from the highest. There are as many pairs as eigenvalues, so each
pair holds one, in the order of the eigenvalues. The polynomial at a rational
is a determinant of rationals, which the kernel computes for a matrix of two
or three rows. For a matrix of more rows a certificate gives vectors near the
eigenvectors, and the kernel finds the sign of the polynomial from products of
whole numbers.

The library refuses a count of values that is not the square of a whole number
from 1.
-/

namespace XtractSpec

open Matrix Polynomial

/-- The symmetric matrix of `rows` rows whose value in row `i` and column `j` is the value of
the upper triangle of the list for the pair. -/
def upperSymmetric {α : Type*} [Zero α] (xs : List α) (rows : ℕ) :
    Matrix (Fin rows) (Fin rows) α :=
  Matrix.of fun i j => upperAt xs rows i j

theorem upperSymmetric_isHermitian (xs : List ℝ) (rows : ℕ) :
    (upperSymmetric xs rows).IsHermitian := by
  ext i j
  simp [upperSymmetric, upperAt, min_comm, max_comm]

/-- The eigenvalues of the symmetric matrix that the diagonal of the data and the values above it
give, from the largest. -/
noncomputable def principalVariances (xs : List ℝ) : List ℝ :=
  List.ofFn (upperSymmetric_isHermitian xs (Nat.sqrt xs.length)).eigenvalues₀

/-!
## Values placed by the sign of a product

The product of `t - e` over a list of values `e`, none of them `t`, has the sign of `-1` to the
power of the count of the values above `t`. A different sign at the two ends of an interval
says that a value is inside it.
-/

/-- The count of the values above `t`. -/
noncomputable def countAbove (es : List ℝ) (t : ℝ) : ℕ :=
  es.countP fun e => decide (t < e)

theorem countAbove_antitone (es : List ℝ) {s t : ℝ} (h : s ≤ t) :
    countAbove es t ≤ countAbove es s :=
  List.countP_mono_left fun e _ above => by
    simp only [decide_eq_true_eq] at above ⊢
    linarith

theorem prod_sign (t : ℝ) :
    ∀ es : List ℝ, (∀ e ∈ es, e ≠ t) → 0 < (-1) ^ countAbove es t * (es.map (t - ·)).prod
  | [] => by simp [countAbove]
  | e :: rest => by
    intro h
    have ih := prod_sign t rest fun x hx => h x (List.mem_cons_of_mem _ hx)
    have he := h e List.mem_cons_self
    simp only [countAbove, List.countP_cons, List.map_cons, List.prod_cons] at ih ⊢
    by_cases above : t < e
    · simp only [above, decide_true, ite_true, pow_succ]
      have : 0 < e - t := by linarith
      nlinarith
    · have below : e < t := lt_of_le_of_ne (not_lt.mp above) he
      simp only [above, decide_false]
      have : 0 < t - e := by linarith
      simp only [Bool.false_eq_true, ite_false, add_zero]
      nlinarith

theorem not_mem_of_prod_ne_zero {es : List ℝ} {t : ℝ} (h : (es.map (t - ·)).prod ≠ 0) :
    ∀ e ∈ es, e ≠ t := by
  intro e he same
  apply h
  rw [List.prod_eq_zero_iff]
  exact List.mem_map.mpr ⟨e, he, by rw [same, sub_self]⟩

/-- A product that changes sign between `lo` and `hi` has more values above `lo` than above
`hi`. -/
theorem countAbove_lt_of_sign {es : List ℝ} {lo hi : ℝ} (h : lo ≤ hi)
    (sign : (es.map (lo - ·)).prod * (es.map (hi - ·)).prod < 0) :
    countAbove es hi < countAbove es lo := by
  have atLo := prod_sign lo es (not_mem_of_prod_ne_zero (left_ne_zero_of_mul sign.ne))
  have atHi := prod_sign hi es (not_mem_of_prod_ne_zero (right_ne_zero_of_mul sign.ne))
  rcases (countAbove_antitone es h).lt_or_eq with lt | same
  · exact lt
  · exfalso
    rw [same] at atHi
    have both := mul_pos atLo atHi
    have square : ((-1 : ℝ) ^ countAbove es lo) * (-1) ^ countAbove es lo = 1 := by
      rw [← pow_add, ← two_mul, pow_mul]
      norm_num
    nlinarith

/-- Pairs that are apart and ordered from the highest, the second of a pair above its first, and
across each of which the product changes sign. -/
def SignPairs (es : List ℝ) (pairs : List (ℝ × ℝ)) : Prop :=
  pairs.IsChain (fun p q => q.2 < p.1) ∧
    ∀ p ∈ pairs, p.1 < p.2 ∧ (es.map (p.1 - ·)).prod * (es.map (p.2 - ·)).prod < 0

/-- Each pair after the first holds a value of its own below the first of the first pair. -/
theorem countAbove_add_length_le {es : List ℝ} :
    ∀ (p : ℝ × ℝ) (ps : List (ℝ × ℝ)), SignPairs es (p :: ps) →
      countAbove es p.1 + ps.length ≤ es.length
  | p, [], _ => by simpa [countAbove] using List.countP_le_length
  | p, q :: qs, ⟨chain, signs⟩ => by
    have rest : SignPairs es (q :: qs) :=
      ⟨(List.isChain_cons_cons.mp chain).2, fun r hr => signs r (List.mem_cons_of_mem _ hr)⟩
    have ih := countAbove_add_length_le q qs rest
    have inQ := signs q (by simp)
    have crossing := countAbove_lt_of_sign inQ.1.le inQ.2
    have apart : q.2 < p.1 := (List.isChain_cons_cons.mp chain).1
    have moved := countAbove_antitone es apart.le
    simp only [List.length_cons]
    omega

/-- The pairs after the first are below its first value. -/
theorem below_of_chain {p : ℝ × ℝ} :
    ∀ {ps : List (ℝ × ℝ)}, (p :: ps).IsChain (fun p q => q.2 < p.1) → (∀ q ∈ ps, q.1 < q.2) →
      ∀ q ∈ ps, q.2 < p.1
  | [], _, _ => by simp
  | r :: rs, chain, inside => by
    intro q hq
    have hr : r.2 < p.1 := (List.isChain_cons_cons.mp chain).1
    rcases List.mem_cons.mp hq with rfl | hq
    · exact hr
    · have below := below_of_chain (p := r) (List.isChain_cons_cons.mp chain).2
        (fun x hx => inside x (List.mem_cons_of_mem _ hx)) q hq
      linarith [inside r (by simp)]

/-- The values of a list from the largest are each inside the pair at their place, when there are
as many pairs as values. -/
theorem forall₂_between {es : List ℝ} (sorted : es.Pairwise (· ≥ ·)) :
    ∀ {pairs : List (ℝ × ℝ)}, pairs.length = es.length → SignPairs es pairs →
      List.Forall₂ (fun e p => p.1 < e ∧ e < p.2) es pairs := by
  induction es with
  | nil =>
    intro pairs length _
    cases pairs with
    | nil => exact List.Forall₂.nil
    | cons _ _ => simp at length
  | cons e rest ih =>
    intro pairs length signs
    cases pairs with
    | nil => simp at length
    | cons p ps =>
      have room := countAbove_add_length_le p ps signs
      have inP := signs.2 p (by simp)
      have crossing := countAbove_lt_of_sign inP.1.le inP.2
      simp only [List.length_cons] at length room
      have one : countAbove (e :: rest) p.1 = 1 := by omega
      have none : countAbove (e :: rest) p.2 = 0 := by omega
      have restBelow : ∀ x ∈ rest, x ≤ e := fun x hx => (List.pairwise_cons.mp sorted).1 x hx
      have notLo := not_mem_of_prod_ne_zero (left_ne_zero_of_mul inP.2.ne)
      have notHi := not_mem_of_prod_ne_zero (right_ne_zero_of_mul inP.2.ne)
      have eAbove : p.1 < e := by
        by_contra hle
        have : countAbove (e :: rest) p.1 = 0 := by
          unfold countAbove
          rw [List.countP_eq_zero]
          intro x hx
          simp only [decide_eq_true_eq, not_lt]
          rcases List.mem_cons.mp hx with rfl | hx
          · exact not_lt.mp hle
          · exact (restBelow x hx).trans (not_lt.mp hle)
        omega
      have eBelow : e < p.2 := by
        rcases lt_or_ge e p.2 with lt | ge
        · exact lt
        · have : p.2 < e := lt_of_le_of_ne ge (notHi e (by simp)).symm
          have : 0 < countAbove (e :: rest) p.2 := by
            unfold countAbove
            rw [List.countP_pos_iff]
            exact ⟨e, by simp, by simpa using this⟩
          omega
      have restLow : ∀ x ∈ rest, x < p.1 := by
        intro x hx
        by_contra hge
        have hx' : p.1 < x := lt_of_le_of_ne (not_lt.mp hge) (notLo x (by simp [hx])).symm
        have : 2 ≤ countAbove (e :: rest) p.1 := by
          unfold countAbove
          rw [List.countP_cons]
          simp only [eAbove, decide_true, ite_true]
          have : 0 < rest.countP fun y => decide (p.1 < y) := by
            rw [List.countP_pos_iff]
            exact ⟨x, hx, by simpa using hx'⟩
          omega
        omega
      have chainRest := (List.isChain_cons.mp signs.1).2
      have insideRest : ∀ q ∈ ps, q.1 < q.2 := fun q hq => (signs.2 q (by simp [hq])).1
      have psBelow := below_of_chain signs.1 insideRest
      refine List.Forall₂.cons ⟨eAbove, eBelow⟩ (ih (List.pairwise_cons.mp sorted).2 (Nat.succ.inj length) ?_)
      refine ⟨chainRest, fun q hq => ⟨insideRest q hq, ?_⟩⟩
      have inQ := (signs.2 q (by simp [hq])).2
      have qLo : q.1 - e < 0 := by linarith [insideRest q hq, psBelow q hq]
      have qHi : q.2 - e < 0 := by linarith [psBelow q hq]
      simp only [List.map_cons, List.prod_cons] at inQ
      have factor : 0 < (q.1 - e) * (q.2 - e) := mul_pos_of_neg_of_neg qLo qHi
      have regrouped : (q.1 - e) * (rest.map (q.1 - ·)).prod * ((q.2 - e) * (rest.map (q.2 - ·)).prod) =
          ((q.1 - e) * (q.2 - e)) * ((rest.map (q.1 - ·)).prod * (rest.map (q.2 - ·)).prod) := by ring
      rw [regrouped] at inQ
      exact neg_of_mul_neg_right inQ factor.le

/-!
## The characteristic polynomial

At a value `t`, the polynomial is the product of `t` less each eigenvalue.
-/

theorem eval_charpoly_eq {n : ℕ} {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) (t : ℝ) :
    A.charpoly.eval t = ((List.ofFn hA.eigenvalues₀).map (t - ·)).prod := by
  rw [hA.charpoly_eq, Polynomial.eval_prod, List.map_ofFn, List.prod_ofFn]
  simp only [eval_sub, eval_X, eval_C, RCLike.ofReal_real_eq_id, id, Function.comp_def,
    Matrix.IsHermitian.eigenvalues]
  exact Equiv.prod_comp (Fintype.equivOfCardEq (Fintype.card_fin _)).symm (fun j => t - hA.eigenvalues₀ j)

theorem eigenvalues₀_pairwise {n : ℕ} {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) :
    (List.ofFn hA.eigenvalues₀).Pairwise (· ≥ ·) :=
  List.pairwise_ofFn.mpr fun _ _ h => hA.eigenvalues₀_antitone h.le

/-- The principal variances of the matrix of `r` rows that the data gives. -/
theorem principalVariances_rows {ys : List ℝ} {r : ℕ} (h : Nat.sqrt ys.length = r) :
    principalVariances ys = List.ofFn (upperSymmetric_isHermitian ys r).eigenvalues₀ := by
  subst h
  rfl

theorem length_principalVariances (xs : List ℝ) :
    (principalVariances xs).length = Nat.sqrt xs.length := by
  simp [principalVariances]

/-- The principal variances are each inside the pair at their place, when there are as many pairs
as rows, ordered from the highest and apart, and the characteristic polynomial changes sign across
each. -/
theorem principalVariances_forall₂ (xs : List ℝ) {pairs : List (ℝ × ℝ)}
    (length : pairs.length = Nat.sqrt xs.length)
    (chain : pairs.IsChain fun p q => q.2 < p.1)
    (signs : ∀ p ∈ pairs, p.1 < p.2 ∧
      (upperSymmetric xs (Nat.sqrt xs.length)).charpoly.eval p.1 *
        (upperSymmetric xs (Nat.sqrt xs.length)).charpoly.eval p.2 < 0) :
    List.Forall₂ (fun e p => p.1 < e ∧ e < p.2) (principalVariances xs) pairs := by
  have hA := upperSymmetric_isHermitian xs (Nat.sqrt xs.length)
  refine forall₂_between (eigenvalues₀_pairwise hA) (by simpa [principalVariances] using length)
    ⟨chain, fun p hp => ⟨(signs p hp).1, ?_⟩⟩
  have := (signs p hp).2
  rwa [eval_charpoly_eq hA, eval_charpoly_eq hA] at this

/-- The pairs of an expected value less its bound and the value plus its bound. -/
def boundPairs (expected : List (ℚ × ℚ)) : List (ℝ × ℝ) :=
  expected.map fun d => (((d.1 - d.2 : ℚ) : ℝ), ((d.1 + d.2 : ℚ) : ℝ))

theorem eachWithin_of_forall₂ {es : List ℝ} {expected : List (ℚ × ℚ)}
    (h : List.Forall₂ (fun e p => p.1 < e ∧ e < p.2) es (boundPairs expected)) :
    EachWithin es expected := by
  unfold boundPairs at h
  rw [List.forall₂_map_right_iff] at h
  refine ⟨h.length_eq, fun pair hpair => ?_⟩
  have inside := List.forall₂_iff_zip.mp h |>.2 hpair
  push_cast at inside
  rw [abs_le]
  constructor <;> linarith [inside.1, inside.2]

/-!
## Evaluation over ℚ

The polynomial of a matrix of two or three rows at a rational, by the determinant's terms.
-/

section Field

variable {α : Type*} [Field α]

/-- The characteristic polynomial at `t` of the symmetric matrix of two rows. -/
def characteristicTwo (xs : List α) (t : α) : α :=
  (t - upperAt xs 2 0 0) * (t - upperAt xs 2 1 1) - upperAt xs 2 0 1 * upperAt xs 2 0 1

/-- The characteristic polynomial at `t` of the symmetric matrix of three rows. -/
def characteristicThree (xs : List α) (t : α) : α :=
  let a := t - upperAt xs 3 0 0
  let b := t - upperAt xs 3 1 1
  let c := t - upperAt xs 3 2 2
  let d := upperAt xs 3 0 1
  let e := upperAt xs 3 0 2
  let f := upperAt xs 3 1 2
  a * b * c - a * f * f - d * d * c - d * f * e - e * d * f - e * b * e

end Field

theorem eval_charpoly_two (xs : List ℝ) (t : ℝ) :
    (upperSymmetric xs 2).charpoly.eval t = characteristicTwo xs t := by
  rw [eval_charpoly, det_fin_two]
  simp [upperSymmetric, characteristicTwo, upperAt, Matrix.scalar_apply, Matrix.sub_apply]

theorem eval_charpoly_three (xs : List ℝ) (t : ℝ) :
    (upperSymmetric xs 3).charpoly.eval t = characteristicThree xs t := by
  rw [eval_charpoly, det_fin_three]
  simp [upperSymmetric, characteristicThree, upperAt, Matrix.scalar_apply, Matrix.sub_apply]
  ring

theorem characteristicTwo_cast (xs : List ℚ) (t : ℚ) :
    characteristicTwo (xs.map (↑) : List ℝ) (t : ℝ) = ((characteristicTwo xs t : ℚ) : ℝ) := by
  simp only [characteristicTwo, upperAt_cast]
  push_cast
  ring

theorem characteristicThree_cast (xs : List ℚ) (t : ℚ) :
    characteristicThree (xs.map (↑) : List ℝ) (t : ℝ) = ((characteristicThree xs t : ℚ) : ℝ) := by
  simp only [characteristicThree, upperAt_cast]
  push_cast
  ring

/-!
## A certificate

A record states each expected value with a bound. The pairs of each expected value less its
bound and plus it are apart, and ordered from the highest, when each pair is below the one before
it; the kernel decides that, and the sign of the polynomial at each end, over ℚ.
-/

/-- Each pair of an expected value and its bound is below the one before it. -/
def Apart (expected : List (ℚ × ℚ)) : Prop :=
  ∀ pair ∈ expected.zip expected.tail, pair.2.1 + pair.2.2 < pair.1.1 - pair.1.2

instance (expected : List (ℚ × ℚ)) : Decidable (Apart expected) := by
  unfold Apart
  infer_instance

theorem isChain_boundPairs : ∀ {expected : List (ℚ × ℚ)}, Apart expected →
    (boundPairs expected).IsChain fun p q => q.2 < p.1
  | [], _ => List.IsChain.nil
  | [_], _ => List.IsChain.singleton _
  | d :: d' :: rest, apart => by
    have here : d'.1 + d'.2 < d.1 - d.2 := apart (d, d') (by simp)
    have later : Apart (d' :: rest) := fun pair hpair =>
      apart pair (by simp only [List.tail_cons, List.zip_cons_cons]; exact List.mem_cons_of_mem _ hpair)
    refine List.IsChain.cons_cons ?_ (isChain_boundPairs later)
    show ((d'.1 + d'.2 : ℚ) : ℝ) < ((d.1 - d.2 : ℚ) : ℝ)
    exact_mod_cast here

/-- The principal variances are within the bounds of the expected values when the pairs that the
bounds give are apart and the characteristic polynomial changes sign across each. -/
theorem principalVariances_within_of_signs {rows : ℕ} {xs : List ℚ} {expected : List (ℚ × ℚ)}
    (length : Nat.sqrt xs.length = rows) (count : expected.length = rows) (apart : Apart expected)
    (signs : ∀ d ∈ expected, 0 < d.2 ∧
      (upperSymmetric (xs.map (↑) : List ℝ) rows).charpoly.eval ((d.1 - d.2 : ℚ) : ℝ) *
        (upperSymmetric (xs.map (↑) : List ℝ) rows).charpoly.eval ((d.1 + d.2 : ℚ) : ℝ) < 0) :
    EachWithin (principalVariances (xs.map (↑) : List ℝ)) expected := by
  apply eachWithin_of_forall₂
  refine principalVariances_forall₂ _ (by simpa [boundPairs, length] using count)
    (isChain_boundPairs apart) ?_
  intro p hp
  obtain ⟨d, hd, rfl⟩ := List.mem_map.mp hp
  obtain ⟨positive, crossing⟩ := signs d hd
  refine ⟨show ((d.1 - d.2 : ℚ) : ℝ) < ((d.1 + d.2 : ℚ) : ℝ) by
    exact_mod_cast (by linarith : d.1 - d.2 < d.1 + d.2), ?_⟩
  rw [List.length_map, length]
  exact crossing

/-- The principal variances of a matrix of `rows` rows are within the bounds of the expected values
when the pairs that the bounds give are apart and the characteristic polynomial, whose value at a
rational `value` gives, changes sign across each. -/
theorem principalVariances_within {rows : ℕ} {xs : List ℚ} {expected : List (ℚ × ℚ)}
    (value : List ℚ → ℚ → ℚ)
    (evaluated : ∀ t : ℚ,
      (upperSymmetric (xs.map (↑) : List ℝ) rows).charpoly.eval (t : ℝ) = ((value xs t : ℚ) : ℝ))
    (length : Nat.sqrt xs.length = rows) (count : expected.length = rows) (apart : Apart expected)
    (signs : ∀ d ∈ expected, 0 < d.2 ∧ value xs (d.1 - d.2) * value xs (d.1 + d.2) < 0) :
    EachWithin (principalVariances (xs.map (↑) : List ℝ)) expected :=
  principalVariances_within_of_signs length count apart fun d hd =>
    ⟨(signs d hd).1, by rw [evaluated, evaluated]; exact_mod_cast (signs d hd).2⟩

theorem principalVariances_two_within {xs : List ℚ} {expected : List (ℚ × ℚ)}
    (length : Nat.sqrt xs.length = 2) (count : expected.length = 2) (apart : Apart expected)
    (signs : ∀ d ∈ expected,
      0 < d.2 ∧ characteristicTwo xs (d.1 - d.2) * characteristicTwo xs (d.1 + d.2) < 0) :
    EachWithin (principalVariances (xs.map (↑) : List ℝ)) expected :=
  principalVariances_within characteristicTwo
    (fun t => by rw [eval_charpoly_two, characteristicTwo_cast]) length count apart signs

theorem principalVariances_three_within {xs : List ℚ} {expected : List (ℚ × ℚ)}
    (length : Nat.sqrt xs.length = 3) (count : expected.length = 3) (apart : Apart expected)
    (signs : ∀ d ∈ expected,
      0 < d.2 ∧ characteristicThree xs (d.1 - d.2) * characteristicThree xs (d.1 + d.2) < 0) :
    EachWithin (principalVariances (xs.map (↑) : List ℝ)) expected :=
  principalVariances_within characteristicThree
    (fun t => by rw [eval_charpoly_three, characteristicThree_cast]) length count apart signs

/-!
## A certificate by vectors near the eigenvectors

For a matrix of more rows the determinant is out of the kernel's reach. A record then gives
vectors near the eigenvectors, as whole numbers. With the vectors as the rows of `V`, the matrix
`t V Vᵀ - V A Vᵀ` has the determinant of `t I - A` times the square of that of `V`, and each
of its diagonal values is above the sum of the others of its row in magnitude, at a `t` that is
away from the eigenvalues. A matrix with rows like that has a determinant with the sign of the
product of its diagonal: the values off its diagonal times a factor from 0 to 1 leave every row
as it is in that respect, so the determinant is never 0 on the way (Gershgorin) and keeps the
sign it has at the factor 0. The kernel computes the products of the vectors with themselves and
with the matrix, over the integers.
-/

section Dominant

variable {n : ℕ}

/-- Each diagonal value is above the sum of the others of its row, in magnitude. -/
def Dominant (M : Matrix (Fin n) (Fin n) ℝ) : Prop :=
  ∀ k, ∑ j ∈ Finset.univ.erase k, |M k j| < |M k k|

theorem det_ne_zero_of_dominant {M : Matrix (Fin n) (Fin n) ℝ} (h : Dominant M) : M.det ≠ 0 :=
  det_ne_zero_of_sum_row_lt_diag (by simpa [Dominant, Real.norm_eq_abs] using h)

theorem det_mul_prod_diag_pos {M : Matrix (Fin n) (Fin n) ℝ} (h : Dominant M) :
    0 < M.det * ∏ i, M i i := by
  let N : ℝ → Matrix (Fin n) (Fin n) ℝ := fun s =>
    Matrix.of fun i j => if i = j then M i i else s * M i j
  have hcont : Continuous fun s => (N s).det := by
    apply Continuous.matrix_det
    apply continuous_matrix
    intro i j
    by_cases hij : i = j <;> simp only [N, Matrix.of_apply, hij, ite_true, ite_false] <;> fun_prop
  have hne : ∀ s ∈ Set.Icc (0 : ℝ) 1, (N s).det ≠ 0 := by
    intro s hs
    apply det_ne_zero_of_dominant
    intro k
    have each : ∀ j ∈ Finset.univ.erase k, |N s k j| = s * |M k j| := by
      intro j hj
      have hkj : k ≠ j := (Finset.ne_of_mem_erase hj).symm
      simp [N, hkj, abs_mul, abs_of_nonneg hs.1]
    rw [Finset.sum_congr rfl each, ← Finset.mul_sum]
    have diag : |N s k k| = |M k k| := by simp [N]
    rw [diag]
    exact lt_of_le_of_lt
      (mul_le_of_le_one_left (Finset.sum_nonneg fun _ _ => abs_nonneg _) hs.2) (h k)
  have h0 : (N 0).det = ∏ i, M i i := by
    have : N 0 = Matrix.diagonal fun i => M i i := by
      ext i j
      by_cases hij : i = j <;> simp [N, hij, Matrix.diagonal]
    rw [this, Matrix.det_diagonal]
  have h1 : N 1 = M := by
    ext i j
    by_cases hij : i = j <;> simp [N, hij]
  have ne0 := hne 0 ⟨le_refl _, zero_le_one⟩
  have ne1 := hne 1 ⟨zero_le_one, le_refl _⟩
  rw [← h0, ← h1]
  rcases lt_or_gt_of_ne ne0 with neg0 | pos0 <;> rcases lt_or_gt_of_ne ne1 with neg1 | pos1
  · exact mul_pos_of_neg_of_neg neg1 neg0
  · exfalso
    obtain ⟨s, hs, zero⟩ := intermediate_value_Icc (f := fun s => (N s).det) zero_le_one
      hcont.continuousOn ⟨neg0.le, pos1.le⟩
    exact hne s hs zero
  · exfalso
    obtain ⟨s, hs, zero⟩ := intermediate_value_Icc' (f := fun s => (N s).det) zero_le_one
      hcont.continuousOn ⟨neg1.le, pos0.le⟩
    exact hne s hs zero
  · exact mul_pos pos1 pos0

/-- With the rows of `V` near the eigenvectors of `A`, the characteristic polynomial of `A` at
`t` has the sign of the product of the diagonal of `t V Vᵀ - V A Vᵀ`. -/
theorem charpoly_mul_prod_pos {A V : Matrix (Fin n) (Fin n) ℝ} {t : ℝ}
    (hG : Dominant (V * Vᵀ)) (hM : Dominant (t • (V * Vᵀ) - V * A * Vᵀ)) :
    0 < A.charpoly.eval t * ∏ i, (t • (V * Vᵀ) - V * A * Vᵀ) i i := by
  have hV : V.det ≠ 0 := by
    have := det_ne_zero_of_dominant hG
    rw [det_mul, det_transpose] at this
    exact fun h => this (by simp [h])
  have key : (t • (V * Vᵀ) - V * A * Vᵀ).det = V.det ^ 2 * A.charpoly.eval t := by
    have : t • (V * Vᵀ) - V * A * Vᵀ = V * (Matrix.scalar (Fin n) t - A) * Vᵀ := by
      rw [Matrix.mul_sub, Matrix.sub_mul]
      congr 1
      rw [Matrix.scalar_apply, ← Matrix.smul_eq_mul_diagonal, Matrix.smul_mul]
    rw [this, det_mul, det_mul, det_transpose, eval_charpoly]
    ring
  have pos := det_mul_prod_diag_pos hM
  rw [key] at pos
  have hsq : 0 < V.det ^ 2 := by positivity
  by_contra hneg
  rw [not_lt] at hneg
  nlinarith [mul_nonpos_of_nonneg_of_nonpos hsq.le hneg]

end Dominant

/-- A list of values, none of them 0, has a product with the sign of -1 to the power of the
count of those below 0. -/
theorem prod_sign_of_ne_zero : ∀ l : List ℝ, (∀ x ∈ l, x ≠ 0) →
    0 < (-1 : ℝ) ^ l.countP (fun x => decide (x < 0)) * l.prod
  | [] => by simp
  | x :: rest => by
    intro h
    have ih := prod_sign_of_ne_zero rest fun y hy => h y (List.mem_cons_of_mem _ hy)
    have hx := h x List.mem_cons_self
    simp only [List.countP_cons, List.prod_cons]
    by_cases below : x < 0
    · simp only [below, decide_true, ite_true, pow_succ]
      nlinarith
    · have above : 0 < x := lt_of_le_of_ne (not_lt.mp below) (Ne.symm hx)
      simp only [below, decide_false, Bool.false_eq_true, ite_false, add_zero]
      nlinarith

/-- Two values with the signs of two products whose counts of values below 0 add to an odd
number have a product below 0. -/
theorem mul_neg_of_odd_counts {a b : ℝ} {l m : List ℝ} (hl : ∀ x ∈ l, x ≠ 0)
    (hm : ∀ x ∈ m, x ≠ 0) (ha : 0 < a * l.prod) (hb : 0 < b * m.prod)
    (odd : (l.countP (fun x => decide (x < 0)) + m.countP (fun x => decide (x < 0))) % 2 = 1) :
    a * b < 0 := by
  have sl := prod_sign_of_ne_zero l hl
  have sm := prod_sign_of_ne_zero m hm
  have signs : (-1 : ℝ) ^ l.countP (fun x => decide (x < 0)) *
      (-1) ^ m.countP (fun x => decide (x < 0)) = -1 := by
    rw [← pow_add]
    exact Odd.neg_one_pow (Nat.odd_iff.mpr odd)
  have both := mul_pos (mul_pos ha sl) (mul_pos hb sm)
  have hlp : 0 < l.prod ^ 2 := by
    have : l.prod ≠ 0 := right_ne_zero_of_mul ha.ne'
    positivity
  have hmp : 0 < m.prod ^ 2 := by
    have : m.prod ≠ 0 := right_ne_zero_of_mul hb.ne'
    positivity
  have regrouped : a * l.prod * ((-1) ^ l.countP (fun x => decide (x < 0)) * l.prod) *
      (b * m.prod * ((-1) ^ m.countP (fun x => decide (x < 0)) * m.prod)) =
      -(a * b) * (l.prod ^ 2 * m.prod ^ 2) := by
    have : a * l.prod * ((-1) ^ l.countP (fun x => decide (x < 0)) * l.prod) *
        (b * m.prod * ((-1) ^ m.countP (fun x => decide (x < 0)) * m.prod)) =
        ((-1 : ℝ) ^ l.countP (fun x => decide (x < 0)) *
          (-1) ^ m.countP (fun x => decide (x < 0))) * (a * b) * (l.prod ^ 2 * m.prod ^ 2) := by
      ring
    rw [this, signs]
    ring
  rw [regrouped] at both
  have : 0 < -(a * b) := pos_of_mul_pos_left both (mul_pos hlp hmp).le
  linarith

/-! ### Tables of whole numbers -/

/-- The sum of the products of the values of two lists at each place. -/
def dotInt (a b : List ℤ) : ℤ := (List.zipWith (· * ·) a b).sum

/-- The value of a table at a row and a place in it. -/
def entry (T : List (List ℤ)) (i j : ℕ) : ℤ := (T.getD i []).getD j 0

/-- A table of `n` rows of `n` values. -/
def Square (n : ℕ) (T : List (List ℤ)) : Prop := T.length = n ∧ ∀ row ∈ T, row.length = n

instance (n : ℕ) (T : List (List ℤ)) : Decidable (Square n T) := by unfold Square; infer_instance

/-- The first `n` columns of a table, as rows. -/
def columns : ℕ → List (List ℤ) → List (List ℤ)
  | 0, _ => []
  | n + 1, T => T.map (·.headD 0) :: columns n (T.map List.tail)

/-- Each row of a table from its diagonal value, as rationals. -/
def upperPart (T : List (List ℤ)) : List (List ℚ) :=
  T.zipIdx.map fun a => (a.1.drop a.2).map fun z : ℤ => (z : ℚ)

/-- Each row of rationals from its diagonal value, times the scale. -/
def scaledUpper (scale : ℚ) (R : List (List ℚ)) : List (List ℚ) :=
  R.zipIdx.map fun r => (r.1.drop r.2).map (scale * ·)

/-- The products of a table, row by row, with each of the vectors. -/
def images (A X : List (List ℤ)) : List (List ℤ) := X.map fun v => A.map fun row => dotInt row v

/-- The value of a list at a place and the sum of the magnitudes of the others. -/
def rowSummary (i : ℕ) (r : List ℤ) : ℤ × ℤ := (r.getD i 0, (r.map (|·|)).sum - |r.getD i 0|)

/-- For vector `i`, the summary of its products with every vector and that of its products with
every image. -/
def summariseRow (i : ℕ) (W X : List (List ℤ)) : (ℤ × ℤ) × (ℤ × ℤ) :=
  (rowSummary i (X.map (dotInt (X.getD i []))), rowSummary i (W.map (dotInt (X.getD i []))))

/-- The diagonal value of the row of a summary at `t` is above the rest of the row, in
magnitude. -/
def Above (scale t : ℚ) (r : (ℤ × ℤ) × (ℤ × ℤ)) : Prop :=
  |t| * scale * r.1.2 + r.2.2 < |t * scale * r.1.1 - r.2.1|

instance (scale t : ℚ) (r : (ℤ × ℤ) × (ℤ × ℤ)) : Decidable (Above scale t r) := by
  unfold Above; infer_instance

/-- The count of the rows of a summary whose diagonal value at `t` is below 0. -/
def negatives (scale t : ℚ) (S : List ((ℤ × ℤ) × (ℤ × ℤ))) : ℕ :=
  S.countP fun r => decide (t * scale * r.1.1 - r.2.1 < 0)

/-- Every row is dominant at the two ends of the pair of an expected value and its bound, and
the counts of the diagonal values below 0 at the two differ by an odd number. -/
def Crossing (scale : ℚ) (S : List ((ℤ × ℤ) × (ℤ × ℤ))) (d : ℚ × ℚ) : Prop :=
  (∀ r ∈ S, Above scale (d.1 - d.2) r) ∧ (∀ r ∈ S, Above scale (d.1 + d.2) r) ∧
    (negatives scale (d.1 - d.2) S + negatives scale (d.1 + d.2) S) % 2 = 1

instance (scale : ℚ) (S : List ((ℤ × ℤ) × (ℤ × ℤ))) (d : ℚ × ℚ) : Decidable (Crossing scale S d) := by
  unfold Crossing; infer_instance

theorem dotInt_nil_right (a : List ℤ) : dotInt a [] = 0 := by simp [dotInt]

theorem dotInt_nil_left (b : List ℤ) : dotInt [] b = 0 := by simp [dotInt]

theorem sum_fin_getD {α : Type*} (f : α → ℝ) (d : α) : ∀ {n : ℕ} {l : List α}, l.length = n →
    ∑ j : Fin n, f (l.getD j d) = (l.map f).sum
  | 0, [], _ => by simp
  | n + 1, x :: l, h => by
    rw [Fin.sum_univ_succ, List.map_cons, List.sum_cons,
      ← sum_fin_getD f d (l := l) (by simpa using h)]
    simp

theorem prod_fin_getD {α : Type*} (f : α → ℝ) (d : α) : ∀ {n : ℕ} {l : List α}, l.length = n →
    ∏ j : Fin n, f (l.getD j d) = (l.map f).prod
  | 0, [], _ => by simp
  | n + 1, x :: l, h => by
    rw [Fin.prod_univ_succ, List.map_cons, List.prod_cons,
      ← prod_fin_getD f d (l := l) (by simpa using h)]
    simp

theorem sum_fin_mul : ∀ {n : ℕ} {a b : List ℤ}, a.length = n → b.length = n →
    ∑ k : Fin n, ((a.getD k 0 : ℤ) : ℝ) * ((b.getD k 0 : ℤ) : ℝ) = ((dotInt a b : ℤ) : ℝ)
  | 0, [], [], _, _ => by simp [dotInt]
  | n + 1, x :: a, y :: b, ha, hb => by
    have ih := sum_fin_mul (a := a) (b := b) (n := n) (by simpa using ha) (by simpa using hb)
    rw [Fin.sum_univ_succ]
    simp only [Fin.val_zero, List.getD_cons_zero, Fin.val_succ, List.getD_cons_succ]
    rw [ih]
    simp [dotInt]

theorem length_getD_of_square {n : ℕ} {T : List (List ℤ)} (h : Square n T) {i : ℕ} (hi : i < n) :
    (T.getD i []).length = n := by
  have : i < T.length := h.1 ▸ hi
  rw [List.getD_eq_getElem _ _ this]
  exact h.2 _ (List.getElem_mem this)

theorem getD_map_dotInt (u : List ℤ) (T : List (List ℤ)) (i : ℕ) :
    (T.map (dotInt u)).getD i 0 = dotInt u (T.getD i []) := by
  simp only [List.getD_eq_getElem?_getD, List.getElem?_map]
  cases T[i]? <;> simp [dotInt]

theorem getD_drop_add {α : Type*} (l : List α) (i k : ℕ) (d : α) :
    (l.drop i).getD k d = l.getD (i + k) d := by
  simp [List.getD_eq_getElem?_getD, List.getElem?_drop]

theorem zipIdx_getD {α : Type*} (l : List (List α)) (i : ℕ) :
    l.zipIdx.getD i ([], i) = (l.getD i [], i) := by
  simp only [List.getD_eq_getElem?_getD, List.getElem?_zipIdx]
  cases l[i]? <;> simp

theorem columns_getD : ∀ (n : ℕ) (T : List (List ℤ)) (j : ℕ), j < n →
    (columns n T).getD j [] = T.map (·.getD j 0)
  | 0, _, _, h => absurd h (Nat.not_lt_zero _)
  | n + 1, T, 0, _ => by
    simp only [columns, List.getD_cons_zero]
    apply List.map_congr_left
    intro r _
    cases r <;> simp
  | n + 1, T, j + 1, h => by
    simp only [columns, List.getD_cons_succ]
    rw [columns_getD n _ j (Nat.lt_of_succ_lt_succ h), List.map_map]
    apply List.map_congr_left
    intro r _
    cases r <;> simp

/-- A table that is its own columns has the same value for a pair either way round. -/
theorem entry_comm {n : ℕ} {T : List (List ℤ)} (h : columns n T = T) {i j : ℕ} (hj : j < n) :
    entry T j i = entry T i j := by
  have := columns_getD n T j hj
  rw [h] at this
  unfold entry
  rw [this]
  simp only [List.getD_eq_getElem?_getD, List.getElem?_map]
  cases T[i]? <;> simp

theorem entry_upper {scale : ℚ} {R : List (List ℚ)} {T : List (List ℤ)}
    (h : upperPart T = scaledUpper scale R) {i j : ℕ} (hij : i ≤ j) :
    ((entry T i j : ℤ) : ℚ) = scale * (R.getD i []).getD j 0 := by
  have at_row := congrArg (fun L : List (List ℚ) => (L.getD i []).getD (j - i) 0) h
  have left : ((upperPart T).getD i []).getD (j - i) 0 = ((entry T i j : ℤ) : ℚ) := by
    unfold upperPart entry
    have row : (T.zipIdx.map fun a => (a.1.drop a.2).map fun z : ℤ => (z : ℚ)).getD i [] =
        ((T.getD i []).drop i).map fun z : ℤ => (z : ℚ) := by
      have := List.getD_map (l := T.zipIdx) (n := i) (d := (([] : List ℤ), i))
        (f := fun a : List ℤ × ℕ => (a.1.drop a.2).map fun z : ℤ => (z : ℚ))
      simp only [List.drop_nil, List.map_nil] at this
      rw [this, zipIdx_getD]
    rw [row]
    have := List.getD_map (l := (T.getD i []).drop i) (n := j - i) (d := (0 : ℤ))
      (f := fun z : ℤ => (z : ℚ))
    simp only [Int.cast_zero] at this
    rw [this, getD_drop_add, Nat.add_sub_cancel' hij]
  have right : ((scaledUpper scale R).getD i []).getD (j - i) 0 = scale * (R.getD i []).getD j 0 := by
    unfold scaledUpper
    have row : (R.zipIdx.map fun r => (r.1.drop r.2).map (scale * ·)).getD i [] =
        ((R.getD i []).drop i).map (scale * ·) := by
      have := List.getD_map (l := R.zipIdx) (n := i) (d := (([] : List ℚ), i))
        (f := fun r : List ℚ × ℕ => (r.1.drop r.2).map (scale * ·))
      simp only [List.drop_nil, List.map_nil] at this
      rw [this, zipIdx_getD]
    rw [row]
    have := List.getD_map (l := (R.getD i []).drop i) (n := j - i) (d := (0 : ℚ))
      (f := fun x : ℚ => scale * x)
    simp only [mul_zero] at this
    rw [this, getD_drop_add, Nat.add_sub_cancel' hij]
  rw [← left, ← right]
  exact at_row

theorem upperAt_comm {α : Type*} [Zero α] (xs : List α) (rows i j : ℕ) :
    upperAt xs rows i j = upperAt xs rows j i := by
  simp [upperAt, min_comm, max_comm]

/-- The values of a table that is its own columns, and whose rows from the diagonal are those of
the data times the scale, are those of the symmetric matrix of the data times the scale. -/
theorem entry_eq_upperAt {rows : ℕ} {xs : List ℚ} {scale : ℚ} {A : List (List ℤ)}
    (symmetric : columns rows A = A) (upper : upperPart A = scaledUpper scale (rowsOf xs rows))
    {i j : ℕ} (hi : i < rows) (hj : j < rows) :
    ((entry A i j : ℤ) : ℝ) = (scale : ℝ) * upperAt (xs.map (↑) : List ℝ) rows i j := by
  have ordered : ∀ {i j : ℕ}, i ≤ j → i < rows → j < rows →
      ((entry A i j : ℤ) : ℝ) = (scale : ℝ) * upperAt (xs.map (↑) : List ℝ) rows i j := by
    intro i j hij hi hj
    have h := entry_upper upper hij
    rw [upperAt_cast, upperAt_eq_upperOf xs hi hj]
    unfold upperOf
    rw [min_eq_left hij, max_eq_right hij]
    exact_mod_cast h
  rcases le_total i j with hij | hji
  · exact ordered hij hi hj
  · rw [← entry_comm symmetric (i := i) hj, upperAt_comm]
    exact ordered hji hj hi

theorem images_getD {A X W : List (List ℤ)} (h : images A X = W) {j : ℕ} (hj : j < X.length) :
    W.getD j [] = A.map fun row => dotInt row (X.getD j []) := by
  subst h
  unfold images
  rw [List.getD_eq_getElem _ _ (by simpa using hj), List.getElem_map,
    List.getD_eq_getElem _ _ hj]

/-- The products of every row of the matrix `A` with the vector at place `i` of `X`. -/
def imageRow (A X : List (List ℤ)) (i : ℕ) : List ℤ := A.map fun row => dotInt row (X.getD i [])

/-- The images of the vectors are the table whose row at each place is the image of the vector
at that place, which lets a record state each image in a theorem of its own. -/
theorem images_of_rows {A X W : List (List ℤ)} {rows : ℕ} (length : X.length = rows)
    (h : List.Forall₂ (fun i w => imageRow A X i = w) (List.range rows) W) : images A X = W := by
  have hW : W.length = rows := by rw [← h.length_eq, List.length_range]
  apply List.ext_getElem
  · simp [images, length, hW]
  · intro i h₁ h₂
    have hi : i < X.length := by simpa [images] using h₁
    have row := (List.forall₂_iff_get.mp h).2 i (by simpa [length] using hi) h₂
    simp only [List.get_eq_getElem, List.getElem_range] at row
    rw [← row]
    simp [images, imageRow, List.getElem?_eq_getElem hi]

theorem images_entry {A X W : List (List ℤ)} (h : images A X = W) {j : ℕ} (hj : j < X.length)
    (l : ℕ) : entry W j l = dotInt (A.getD l []) (X.getD j []) := by
  unfold entry
  rw [images_getD h hj]
  simp only [List.getD_eq_getElem?_getD, List.getElem?_map]
  cases A[l]? <;> simp [dotInt]

theorem rowSummary_fst (u : List ℤ) (T : List (List ℤ)) (i : ℕ) :
    (rowSummary i (T.map (dotInt u))).1 = dotInt u (T.getD i []) := by
  exact getD_map_dotInt u T i

theorem rowSummary_snd {n : ℕ} (u : List ℤ) {T : List (List ℤ)} (hT : T.length = n) (i : Fin n) :
    (((rowSummary i (T.map (dotInt u))).2 : ℤ) : ℝ) =
      ∑ j ∈ Finset.univ.erase i, |((dotInt u (T.getD j []) : ℤ) : ℝ)| := by
  rw [Finset.sum_erase_eq_sub (Finset.mem_univ i),
    sum_fin_getD (fun v => |((dotInt u v : ℤ) : ℝ)|) [] hT]
  simp only [rowSummary, getD_map_dotInt]
  push_cast
  congr 1
  rw [List.map_map, List.map_map]
  congr 1
  apply List.map_congr_left
  intro v _
  simp

/-! ### The sign of the characteristic polynomial from a summary -/

/-- The diagonal value of the row of a summary at `t`, over the scale. -/
noncomputable def diagonalAt (scale t : ℚ) (r : (ℤ × ℤ) × (ℤ × ℤ)) : ℝ :=
  (t : ℝ) * ((r.1.1 : ℤ) : ℝ) - ((r.2.1 : ℤ) : ℝ) / (scale : ℝ)

theorem diagonalAt_neg_iff {scale : ℚ} (positive : 0 < scale) (t : ℚ) (r : (ℤ × ℤ) × (ℤ × ℤ)) :
    diagonalAt scale t r < 0 ↔ t * scale * r.1.1 - r.2.1 < 0 := by
  have hs : (0 : ℝ) < scale := by exact_mod_cast positive
  have : diagonalAt scale t r = ((t * scale * r.1.1 - r.2.1 : ℚ) : ℝ) / scale := by
    unfold diagonalAt
    push_cast
    field_simp
  rw [this, div_lt_iff₀ hs, zero_mul]
  exact_mod_cast Iff.rfl

theorem countP_diagonalAt {scale : ℚ} (positive : 0 < scale) (t : ℚ)
    (S : List ((ℤ × ℤ) × (ℤ × ℤ))) :
    (S.map (diagonalAt scale t)).countP (fun x => decide (x < 0)) = negatives scale t S := by
  unfold negatives
  rw [List.countP_map]
  apply List.countP_congr
  intro r _
  simp [diagonalAt_neg_iff positive]

theorem sign_of_summary {n : ℕ} {V B : Matrix (Fin n) (Fin n) ℝ}
    {S : List ((ℤ × ℤ) × (ℤ × ℤ))} {scale : ℚ} (positive : 0 < scale) (lengthS : S.length = n)
    (g_diag : ∀ i : Fin n, (V * Vᵀ) i i = (((S.getD i default).1.1 : ℤ) : ℝ))
    (g_rest : ∀ i : Fin n,
      ∑ j ∈ Finset.univ.erase i, |(V * Vᵀ) i j| = (((S.getD i default).1.2 : ℤ) : ℝ))
    (k_diag : ∀ i : Fin n, (V * B * Vᵀ) i i = (((S.getD i default).2.1 : ℤ) : ℝ) / (scale : ℝ))
    (k_rest : ∀ i : Fin n, ∑ j ∈ Finset.univ.erase i, |(V * B * Vᵀ) i j| =
      (((S.getD i default).2.2 : ℤ) : ℝ) / (scale : ℝ))
    (gram : ∀ r ∈ S, r.1.2 < |r.1.1|) {t : ℚ} (above : ∀ r ∈ S, Above scale t r) :
    (∀ x ∈ S.map (diagonalAt scale t), x ≠ 0) ∧
      0 < B.charpoly.eval (t : ℝ) * (S.map (diagonalAt scale t)).prod := by
  have hs : (0 : ℝ) < scale := by exact_mod_cast positive
  have member : ∀ i : Fin n, S.getD i default ∈ S := by
    intro i
    rw [List.getD_eq_getElem _ _ (by rw [lengthS]; exact i.isLt)]
    exact List.getElem_mem _
  have hG : Dominant (V * Vᵀ) := by
    intro i
    rw [g_rest, g_diag]
    exact_mod_cast gram _ (member i)
  have diag : ∀ i : Fin n,
      ((t : ℝ) • (V * Vᵀ) - V * B * Vᵀ) i i = diagonalAt scale t (S.getD i default) := by
    intro i
    simp only [Matrix.sub_apply, Matrix.smul_apply, smul_eq_mul, diagonalAt]
    rw [g_diag, k_diag]
  have hM : Dominant ((t : ℝ) • (V * Vᵀ) - V * B * Vᵀ) := by
    intro i
    have ab := (Rat.cast_lt (K := ℝ)).mpr (above _ (member i))
    push_cast at ab
    calc ∑ j ∈ Finset.univ.erase i, |((t : ℝ) • (V * Vᵀ) - V * B * Vᵀ) i j|
        ≤ ∑ j ∈ Finset.univ.erase i, (|(t : ℝ)| * |(V * Vᵀ) i j| + |(V * B * Vᵀ) i j|) := by
          apply Finset.sum_le_sum
          intro j _
          simp only [Matrix.sub_apply, Matrix.smul_apply, smul_eq_mul]
          rw [← abs_mul]
          exact abs_sub _ _
      _ = |(t : ℝ)| * (((S.getD i default).1.2 : ℤ) : ℝ) +
            (((S.getD i default).2.2 : ℤ) : ℝ) / (scale : ℝ) := by
          rw [Finset.sum_add_distrib, ← Finset.mul_sum, g_rest, k_rest]
      _ < |((t : ℝ) • (V * Vᵀ) - V * B * Vᵀ) i i| := by
          rw [diag]
          have whole : diagonalAt scale t (S.getD i default) =
              ((t : ℝ) * scale * (((S.getD i default).1.1 : ℤ) : ℝ) -
                (((S.getD i default).2.1 : ℤ) : ℝ)) / scale := by
            unfold diagonalAt
            field_simp
          rw [whole, abs_div, abs_of_pos hs, lt_div_iff₀ hs]
          calc (|(t : ℝ)| * (((S.getD i default).1.2 : ℤ) : ℝ) +
                (((S.getD i default).2.2 : ℤ) : ℝ) / (scale : ℝ)) * scale
              = |(t : ℝ)| * scale * (((S.getD i default).1.2 : ℤ) : ℝ) +
                (((S.getD i default).2.2 : ℤ) : ℝ) := by field_simp
            _ < _ := ab
  have pos := charpoly_mul_prod_pos hG hM
  rw [Finset.prod_congr rfl (fun i _ => diag i), prod_fin_getD _ default lengthS] at pos
  refine ⟨?_, pos⟩
  intro x hx
  obtain ⟨k, hk, rfl⟩ := List.mem_iff_getElem.mp hx
  rw [List.length_map, lengthS] at hk
  have row := hM ⟨k, hk⟩
  rw [diag] at row
  have at_k : (S.map (diagonalAt scale t))[k] = diagonalAt scale t (S.getD (⟨k, hk⟩ : Fin n) default) := by
    rw [List.getElem_map, List.getD_eq_getElem _ _ (by rw [lengthS]; exact hk)]
  rw [at_k]
  intro zero
  rw [zero, abs_zero] at row
  exact absurd row (not_lt.mpr (Finset.sum_nonneg fun _ _ => abs_nonneg _))

/-! ### The matrices of the tables -/

/-- The matrix whose rows are the vectors of a table. -/
def vectorsMatrix (rows : ℕ) (X : List (List ℤ)) : Matrix (Fin rows) (Fin rows) ℝ :=
  Matrix.of fun i k => ((entry X i k : ℤ) : ℝ)

section Tables

variable {rows : ℕ} {xs : List ℚ} {scale : ℚ} {A X W : List (List ℤ)}

theorem gram_apply (squareX : Square rows X) (i j : Fin rows) :
    (vectorsMatrix rows X * (vectorsMatrix rows X)ᵀ) i j =
      ((dotInt (X.getD i []) (X.getD j []) : ℤ) : ℝ) := by
  simp only [Matrix.mul_apply, Matrix.transpose_apply, vectorsMatrix, Matrix.of_apply, entry]
  exact sum_fin_mul (length_getD_of_square squareX i.isLt) (length_getD_of_square squareX j.isLt)

theorem image_apply (squareA : Square rows A) (squareX : Square rows X)
    (symmetric : columns rows A = A) (upper : upperPart A = scaledUpper scale (rowsOf xs rows))
    (image : images A X = W) (l j : Fin rows) :
    (scale : ℝ) * (upperSymmetric (xs.map (↑) : List ℝ) rows * (vectorsMatrix rows X)ᵀ) l j =
      ((entry W j l : ℤ) : ℝ) := by
  rw [images_entry image (by rw [squareX.1]; exact j.isLt), Matrix.mul_apply, Finset.mul_sum,
    ← sum_fin_mul (length_getD_of_square squareA l.isLt) (length_getD_of_square squareX j.isLt)]
  apply Finset.sum_congr rfl
  intro k _
  have value := entry_eq_upperAt symmetric upper l.isLt k.isLt
  unfold entry at value
  rw [value, ← mul_assoc]
  simp only [upperSymmetric, Matrix.of_apply, Matrix.transpose_apply, vectorsMatrix, entry]

theorem quadratic_apply (squareA : Square rows A) (squareX : Square rows X)
    (symmetric : columns rows A = A) (upper : upperPart A = scaledUpper scale (rowsOf xs rows))
    (image : images A X = W) (i j : Fin rows) :
    (scale : ℝ) * (vectorsMatrix rows X * upperSymmetric (xs.map (↑) : List ℝ) rows *
      (vectorsMatrix rows X)ᵀ) i j = ((dotInt (X.getD i []) (W.getD j []) : ℤ) : ℝ) := by
  have lengthW : (W.getD j []).length = rows := by
    rw [images_getD image (by rw [squareX.1]; exact j.isLt), List.length_map, squareA.1]
  rw [Matrix.mul_assoc, Matrix.mul_apply, Finset.mul_sum,
    ← sum_fin_mul (length_getD_of_square squareX i.isLt) lengthW]
  apply Finset.sum_congr rfl
  intro l _
  rw [mul_left_comm, image_apply squareA squareX symmetric upper image l j]
  simp only [vectorsMatrix, Matrix.of_apply, entry]

/-- The sign of the characteristic polynomial of the matrix of the data at `t` is that of the
product of the diagonal values of a summary at `t`, where every row is dominant there. The
vectors `X` are near the eigenvectors, `A` is the matrix times the scale, `W` has its products
with the vectors, and `S` is the summary of the products of the vectors with themselves and with
`W`. -/
theorem charpoly_sign_of_vectors {S : List ((ℤ × ℤ) × (ℤ × ℤ))} (positive : 0 < scale)
    (squareA : Square rows A) (squareX : Square rows X) (symmetric : columns rows A = A)
    (upper : upperPart A = scaledUpper scale (rowsOf xs rows)) (image : images A X = W)
    (summary : List.Forall₂ (fun i s => summariseRow i W X = s) (List.range rows) S)
    (gram : ∀ r ∈ S, r.1.2 < |r.1.1|) {t : ℚ} (above : ∀ r ∈ S, Above scale t r) :
    (∀ x ∈ S.map (diagonalAt scale t), x ≠ 0) ∧
      0 < (upperSymmetric (xs.map (↑) : List ℝ) rows).charpoly.eval (t : ℝ) *
        (S.map (diagonalAt scale t)).prod := by
  have hs : (0 : ℝ) < scale := by exact_mod_cast positive
  have rowsEq : (List.range rows).map (fun i => summariseRow i W X) = S := by
    rw [← List.forall₂_eq_eq_eq, List.forall₂_map_left_iff]
    exact summary
  have lengthS : S.length = rows := by rw [← rowsEq]; simp
  have atRow : ∀ i : Fin rows, S.getD i default = summariseRow i W X := by
    intro i
    subst rowsEq
    rw [List.getD_eq_getElem _ _ (by simp), List.getElem_map, List.getElem_range]
  have lengthW : W.length = rows := by rw [← image]; simp [images, squareX.1]
  refine sign_of_summary (V := vectorsMatrix rows X) positive lengthS ?_ ?_ ?_ ?_ gram above
  · intro i
    rw [gram_apply squareX, atRow]
    simp only [summariseRow]
    rw [rowSummary_fst]
  · intro i
    rw [atRow]
    simp only [summariseRow]
    rw [rowSummary_snd _ squareX.1 i]
    apply Finset.sum_congr rfl
    intro j _
    rw [gram_apply squareX]
  · intro i
    rw [eq_div_iff hs.ne', mul_comm, quadratic_apply squareA squareX symmetric upper image, atRow]
    simp only [summariseRow]
    rw [rowSummary_fst]
  · intro i
    rw [atRow]
    simp only [summariseRow]
    rw [rowSummary_snd _ lengthW i, Finset.sum_div]
    apply Finset.sum_congr rfl
    intro j _
    rw [← quadratic_apply squareA squareX symmetric upper image i j, abs_mul, abs_of_pos hs,
      mul_div_cancel_left₀ _ hs.ne']

end Tables

/-! ### The certificate -/

/-- The principal variances of a matrix of any count of rows are within the bounds of the
expected values when the pairs that the bounds give are apart and every row of the summary of
vectors near the eigenvectors is dominant at the two ends of each pair, with counts of diagonal
values below 0 that differ by an odd number. -/
theorem principalVariances_within_of_vectors {rows : ℕ} {xs : List ℚ} {expected : List (ℚ × ℚ)}
    {scale : ℚ} {A X W : List (List ℤ)} {S : List ((ℤ × ℤ) × (ℤ × ℤ))} (positive : 0 < scale)
    (squareA : Square rows A) (squareX : Square rows X) (symmetric : columns rows A = A)
    (upper : upperPart A = scaledUpper scale (rowsOf xs rows)) (image : images A X = W)
    (summary : List.Forall₂ (fun i s => summariseRow i W X = s) (List.range rows) S)
    (gram : ∀ r ∈ S, r.1.2 < |r.1.1|) (length : Nat.sqrt xs.length = rows)
    (count : expected.length = rows) (apart : Apart expected)
    (crossings : ∀ d ∈ expected, 0 < d.2 ∧ Crossing scale S d) :
    EachWithin (principalVariances (xs.map (↑) : List ℝ)) expected := by
  refine principalVariances_within_of_signs length count apart fun d hd => ?_
  obtain ⟨bound, low, high, odd⟩ := crossings d hd
  have atLow := charpoly_sign_of_vectors positive squareA squareX symmetric upper image summary
    gram low
  have atHigh := charpoly_sign_of_vectors positive squareA squareX symmetric upper image summary
    gram high
  refine ⟨bound, mul_neg_of_odd_counts atLow.1 atHigh.1 atLow.2 atHigh.2 ?_⟩
  rw [countP_diagonalAt positive, countP_diagonalAt positive]
  exact odd

/-!
## The level law

The level of the data multiplies the matrix, and with it each eigenvalue, whose order a level
of 0 or above keeps.
-/

theorem charpoly_smul_eq {n : ℕ} {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) (c : ℝ) :
    (c • A).charpoly = ∏ i, (X - C (c * hA.eigenvalues i)) := by
  have scaled : c • A =
      Unitary.conjStarAlgAut ℝ _ hA.eigenvectorUnitary (diagonal fun i => c * hA.eigenvalues i) := by
    conv_lhs => rw [hA.spectral_theorem]
    rw [← map_smul, ← diagonal_smul]
    congr 2
  rw [scaled, Unitary.conjStarAlgAut_apply, charpoly_mul_comm, ← mul_assoc]
  simp [charpoly_diagonal]

/-- The eigenvalues from the largest are the list of values from the largest whose factors are
those of the characteristic polynomial. -/
theorem ofFn_eigenvalues₀_eq {n : ℕ} {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    {es : List ℝ} (sorted : es.Pairwise (· ≥ ·))
    (factors : A.charpoly = (es.map fun e => X - C e).prod) :
    List.ofFn hA.eigenvalues₀ = es := by
  rw [← hA.sort_roots_charpoly_eq_eigenvalues₀, factors]
  have roots : (es.map fun e => X - C e).prod.roots = (es : Multiset ℝ) := by
    rw [← Multiset.prod_coe, ← Multiset.map_coe, roots_multiset_prod_X_sub_C]
  rw [roots]
  simp only [RCLike.re_to_real, Multiset.map_id', Multiset.coe_sort]
  apply List.mergeSort_of_pairwise
  simpa using sorted

theorem upperSymmetric_scale (xs : List ℝ) (rows : ℕ) (level : ℝ) :
    upperSymmetric (xs.map (level * ·)) rows = level • upperSymmetric xs rows := by
  ext i j
  simp only [upperSymmetric, of_apply, Matrix.smul_apply, smul_eq_mul, upperAt_scale]

/-- `level`: unit. -/
theorem principalVariances_level (xs : List ℝ) {level : ℝ} (h : 0 ≤ level) :
    principalVariances (xs.map (level * ·)) = (principalVariances xs).map (level * ·) := by
  have hA := upperSymmetric_isHermitian xs (Nat.sqrt xs.length)
  have hB := upperSymmetric_isHermitian (xs.map (level * ·)) (Nat.sqrt xs.length)
  have sorted : ((List.ofFn hA.eigenvalues₀).map (level * ·)).Pairwise (· ≥ ·) :=
    List.Pairwise.map _ (fun a b hab => mul_le_mul_of_nonneg_left hab h) (eigenvalues₀_pairwise hA)
  have factors : (upperSymmetric (xs.map (level * ·)) (Nat.sqrt xs.length)).charpoly =
      (((List.ofFn hA.eigenvalues₀).map (level * ·)).map fun e => X - C e).prod := by
    rw [upperSymmetric_scale, charpoly_smul_eq hA, List.map_map, List.map_ofFn, List.prod_ofFn]
    simp only [Function.comp_def, Matrix.IsHermitian.eigenvalues]
    exact Equiv.prod_comp (Fintype.equivOfCardEq (Fintype.card_fin _)).symm
      (fun j => X - C (level * hA.eigenvalues₀ j))
  rw [principalVariances_rows (r := Nat.sqrt xs.length) (by simp), principalVariances_rows rfl]
  exact ofFn_eigenvalues₀_eq hB sorted factors

/-!
## A constant matrix

A matrix of `C` rows whose every value is `c` is the product of a column of `c` and a row of 1.
Its characteristic polynomial is `X ^ (C - 1) (X - C c)`: one eigenvalue is `C c` and the others
are 0.
-/

theorem upperSymmetric_replicate (c : ℝ) (rows : ℕ) :
    upperSymmetric (List.replicate (rows * rows) c) rows =
      Matrix.vecMulVec (fun _ => c) (fun _ => 1) := by
  ext i j
  have inside : min (i : ℕ) j * rows + max (i : ℕ) j < rows * rows := by
    have least : min (i : ℕ) j + 1 ≤ rows := lt_of_le_of_lt (min_le_left _ _) i.isLt
    have most : max (i : ℕ) j < rows := max_lt i.isLt j.isLt
    calc min (i : ℕ) j * rows + max (i : ℕ) j < min (i : ℕ) j * rows + rows := by omega
      _ = (min (i : ℕ) j + 1) * rows := by ring
      _ ≤ rows * rows := Nat.mul_le_mul_right rows least
  simp only [upperSymmetric, Matrix.of_apply, upperAt, Matrix.vecMulVec_apply, mul_one]
  rw [List.getD_eq_getElem _ _ (by simpa using inside), List.getElem_replicate]

/-- The principal variances of a matrix of `rows` rows whose every value is `c`, at or above 0:
`rows` times `c`, then 0 for every other row. -/
theorem principalVariances_constant {xs : List ℚ} {c : ℚ} {rows : ℕ}
    (h : xs = List.replicate (rows * rows) c) (positive : 0 < rows) (nonneg : 0 ≤ c) :
    principalVariances (xs.map (↑) : List ℝ) =
      ((rows * c :: List.replicate (rows - 1) 0 : List ℚ).map (↑)) := by
  subst h
  obtain ⟨k, rfl⟩ : ∃ k, rows = k + 1 := ⟨rows - 1, by omega⟩
  have hc : (0 : ℝ) ≤ c := by exact_mod_cast nonneg
  rw [List.map_replicate,
    principalVariances_rows (r := k + 1) (by rw [List.length_replicate, Nat.sqrt_eq])]
  apply ofFn_eigenvalues₀_eq
  · simp only [List.map_cons, List.map_replicate, Nat.add_sub_cancel]
    push_cast
    refine List.pairwise_cons.mpr ⟨fun x hx => ?_, List.pairwise_replicate.mpr (Or.inr le_rfl)⟩
    rw [List.eq_of_mem_replicate hx]
    positivity
  · rw [upperSymmetric_replicate, Matrix.charpoly_vecMulVec]
    simp only [List.map_cons, List.map_replicate, Nat.add_sub_cancel, List.prod_cons,
      List.prod_replicate, Fintype.card_fin, dotProduct, mul_one, Finset.sum_const,
      Finset.card_univ, nsmul_eq_mul, Polynomial.smul_eq_C_mul]
    push_cast
    simp only [map_zero, sub_zero, map_mul, map_add, map_natCast, map_one]
    ring

end XtractSpec
