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
or three rows.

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

/-- The principal variances of a matrix of `rows` rows are within the bounds of the expected values
when the pairs that the bounds give are apart and the characteristic polynomial, whose value at a
rational `value` gives, changes sign across each. -/
theorem principalVariances_within {rows : ℕ} {xs : List ℚ} {expected : List (ℚ × ℚ)}
    (value : List ℚ → ℚ → ℚ)
    (evaluated : ∀ t : ℚ,
      (upperSymmetric (xs.map (↑) : List ℝ) rows).charpoly.eval (t : ℝ) = ((value xs t : ℚ) : ℝ))
    (length : Nat.sqrt xs.length = rows) (count : expected.length = rows) (apart : Apart expected)
    (signs : ∀ d ∈ expected, 0 < d.2 ∧ value xs (d.1 - d.2) * value xs (d.1 + d.2) < 0) :
    EachWithin (principalVariances (xs.map (↑) : List ℝ)) expected := by
  apply eachWithin_of_forall₂
  refine principalVariances_forall₂ _ (by simpa [boundPairs, length] using count)
    (isChain_boundPairs apart) ?_
  intro p hp
  obtain ⟨d, hd, rfl⟩ := List.mem_map.mp hp
  obtain ⟨positive, crossing⟩ := signs d hd
  refine ⟨show ((d.1 - d.2 : ℚ) : ℝ) < ((d.1 + d.2 : ℚ) : ℝ) by
    exact_mod_cast (by linarith : d.1 - d.2 < d.1 + d.2), ?_⟩
  rw [List.length_map, length, evaluated, evaluated]
  exact_mod_cast crossing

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

end XtractSpec
