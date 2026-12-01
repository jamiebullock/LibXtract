/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Tactic
import XtractSpec.Interval

/-!
# The loudness and the sharpness of the Bark bands of a spectrum

The definitions in `src/features.json` of `loudness` and `sharpness`. The
data is the energies of the Bark bands of a spectrum. The loudness of a band
is its energy to the power of 0.23, and zero for an energy of zero or below.
The loudness is the sum over the bands. The sharpness is 0.11 times the sum
over the bands of the number of the band, numbered from 1, its weight and
its loudness, over the loudness: the weight is one below band 15, and from
there 0.066 times the exponential of 0.171 times the number of the band.

A power of 0.23 has no rational value to compute. A theorem about a record
compares powers: an energy to the power of 0.23 is between two rationals of
zero or more when the 23rd power of the energy is between their 100th
powers. Those are rationals, which the kernel compares. The loudness is then
between the sums of those rationals, which the kernel compares with the
expected value.

The exponential in the weight of each band from 15 to 26 is between two
rationals 25 decimal places apart, which LeanCert proves by interval
arithmetic that the kernel checks. With those and the rationals of each
power the kernel has two rationals that the sharpness is between, and
compares them with the expected value.

A definition is the feature's only where the feature gives a result. The
library refuses a list of no energies and one of more than
`XTRACT_BARK_BANDS`, and gives no sharpness when no energy is above zero,
where the definition here is a division by zero.
-/

namespace XtractSpec

/-- The sum of the energies above zero, each to the power of 0.23. -/
noncomputable def loudness (xs : List ℝ) : ℝ :=
  ((xs.filter fun x => decide (0 < x)).map fun x => x ^ ((23 : ℝ) / 100)).sum

/-! ## A power of 0.23 between two rationals -/

/-- A rational of zero or more to the power of 0.23 is between two rationals of zero or more
when its 23rd power is between their 100th powers. -/
theorem between_power {q : ℚ} {bounds : ℚ × ℚ} (base : 0 ≤ q) (least : 0 ≤ bounds.1)
    (most : 0 ≤ bounds.2) (lower : bounds.1 ^ 100 ≤ q ^ 23) (upper : q ^ 23 ≤ bounds.2 ^ 100) :
    Between ((q : ℝ) ^ ((23 : ℝ) / 100)) bounds := by
  have baseR : (0 : ℝ) ≤ (q : ℝ) := by exact_mod_cast base
  have leastR : (0 : ℝ) ≤ (bounds.1 : ℝ) := by exact_mod_cast least
  have mostR : (0 : ℝ) ≤ (bounds.2 : ℝ) := by exact_mod_cast most
  have hundred : (100 : ℕ) ≠ 0 := by norm_num
  have power : (q : ℝ) ^ ((23 : ℝ) / 100) = ((q : ℝ) ^ 23) ^ (((100 : ℕ) : ℝ)⁻¹) := by
    rw [← Real.rpow_natCast, ← Real.rpow_mul baseR]
    norm_num
  rw [Between, power]
  constructor
  · calc (bounds.1 : ℝ) = ((bounds.1 : ℝ) ^ 100) ^ (((100 : ℕ) : ℝ)⁻¹) :=
        (Real.pow_rpow_inv_natCast leastR hundred).symm
      _ ≤ ((q : ℝ) ^ 23) ^ (((100 : ℕ) : ℝ)⁻¹) :=
        Real.rpow_le_rpow (pow_nonneg leastR _) (by exact_mod_cast lower) (by positivity)
  · calc ((q : ℝ) ^ 23) ^ (((100 : ℕ) : ℝ)⁻¹) ≤ ((bounds.2 : ℝ) ^ 100) ^ (((100 : ℕ) : ℝ)⁻¹) :=
        Real.rpow_le_rpow (pow_nonneg baseR _) (by exact_mod_cast upper) (by positivity)
      _ = (bounds.2 : ℝ) := Real.pow_rpow_inv_natCast mostR hundred

/-- There are as many pairs of bounds as rationals, each rational and both of its bounds are
zero or more, and the 23rd power of each rational is between the 100th powers of its
bounds. -/
def PowersBetween (qs : List ℚ) (bounds : List (ℚ × ℚ)) : Prop :=
  qs.length = bounds.length ∧
    ∀ pair ∈ qs.zip bounds,
      0 ≤ pair.1 ∧ 0 ≤ pair.2.1 ∧ 0 ≤ pair.2.2 ∧
        pair.2.1 ^ 100 ≤ pair.1 ^ 23 ∧ pair.1 ^ 23 ≤ pair.2.2 ^ 100

instance (qs : List ℚ) (bounds : List (ℚ × ℚ)) : Decidable (PowersBetween qs bounds) := by
  unfold PowersBetween
  infer_instance

/-- Each rational to the power of 0.23 is between the bounds at its place. -/
theorem powers_between {qs : List ℚ} {bounds : List (ℚ × ℚ)} (h : PowersBetween qs bounds) :
    List.Forall₂ Between (qs.map fun q : ℚ => (q : ℝ) ^ ((23 : ℝ) / 100)) bounds := by
  induction qs generalizing bounds with
  | nil =>
    cases bounds with
    | nil => exact .nil
    | cons _ _ => simp [PowersBetween] at h
  | cons q rest ih =>
    cases bounds with
    | nil => simp [PowersBetween] at h
    | cons pair others =>
      obtain ⟨count, each⟩ := h
      obtain ⟨base, least, most, lower, upper⟩ := each (q, pair) (by simp)
      exact .cons (between_power base least most lower upper)
        (ih ⟨by simpa using count, fun other hp => each other (by simp [hp])⟩)

/-! ## The loudness within a bound of an expected value -/

/-- The loudness is within a bound of an expected value when the energies above zero have
powers between rationals whose sums the expected value less the bound and the expected value
and the bound have between them. -/
theorem loudness_within {xs : List ℚ} {bounds : List (ℚ × ℚ)} {d ε : ℚ}
    (powers : PowersBetween (xs.filter fun x => decide (0 < x)) bounds)
    (hd : d - ε ≤ (Bounds.sum bounds).1 ∧ (Bounds.sum bounds).2 ≤ d + ε) :
    |loudness (xs.map (↑) : List ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  have above : (xs.map (↑) : List ℝ).filter (fun x => decide (0 < x)) =
      (xs.filter fun x => decide (0 < x)).map (↑) := by
    rw [List.filter_map]
    congr 1
    apply List.filter_congr
    intro x _
    simp
  have value : loudness (xs.map (↑) : List ℝ) =
      ((xs.filter fun x => decide (0 < x)).map fun q : ℚ => (q : ℝ) ^ ((23 : ℝ) / 100)).sum := by
    unfold loudness
    rw [above, List.map_map]
    rfl
  rw [value]
  exact within_of_bounds (between_sum (powers_between powers)) hd

/-! ## The sharpness -/

/-- The loudness of a band: its energy to the power of 0.23, and zero for an energy of zero or
below. -/
noncomputable def specificLoudness (x : ℝ) : ℝ :=
  if 0 < x then x ^ ((23 : ℝ) / 100) else 0

/-- The weight of the band `z`, numbered from 1: one below band 15, and from there 0.066 times
the exponential of 0.171 times the number of the band. -/
noncomputable def sharpnessWeight (z : ℕ) : ℝ :=
  if z < 15 then 1 else 33 / 500 * Real.exp (171 / 1000 * z)

/-- The number of a band times its weight. -/
noncomputable def bandWeight (z : ℕ) : ℝ :=
  z * sharpnessWeight z

/-- 0.11 times the sum over the bands of the number of the band, its weight and its loudness,
over the sum of the loudness of the bands. -/
noncomputable def sharpness (xs : List ℝ) : ℝ :=
  11 / 100 *
      (List.zipWith (· * ·) ((List.range xs.length).map fun k => bandWeight (k + 1))
        (xs.map specificLoudness)).sum /
    loudness xs

theorem loudness_eq_sum (xs : List ℝ) : loudness xs = (xs.map specificLoudness).sum := by
  unfold loudness
  induction xs with
  | nil => simp
  | cons x rest ih =>
    by_cases h : 0 < x
    · simp only [List.filter_cons, h, decide_true, ↓reduceIte, List.map_cons, List.sum_cons, ih,
        specificLoudness]
    · simp only [List.filter_cons, h, decide_false, Bool.false_eq_true, ↓reduceIte, List.map_cons,
        List.sum_cons, ih, specificLoudness, zero_add]

theorem specificLoudness_scale (x : ℝ) {level : ℝ} (h : 0 < level) :
    specificLoudness (level * x) = level ^ ((23 : ℝ) / 100) * specificLoudness x := by
  unfold specificLoudness
  by_cases hx : 0 < x
  · have scaled : 0 < level * x := mul_pos h hx
    simp only [scaled, hx, ↓reduceIte]
    rw [Real.mul_rpow h.le hx.le]
  · have scaled : ¬0 < level * x := fun e => hx ((mul_pos_iff_of_pos_left h).mp e)
    simp only [scaled, hx, ↓reduceIte, mul_zero]

/-- `level`: unit. -/
theorem sharpness_level (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    sharpness (xs.map (level * ·)) = sharpness xs := by
  have loudnesses : (xs.map (level * ·)).map specificLoudness =
      (xs.map specificLoudness).map (level ^ ((23 : ℝ) / 100) * ·) := by
    rw [List.map_map, List.map_map]
    apply List.map_congr_left
    intro x _
    exact specificLoudness_scale x h
  have weighted : ∀ (ws ys : List ℝ) (c : ℝ),
      (List.zipWith (· * ·) ws (ys.map (c * ·))).sum = c * (List.zipWith (· * ·) ws ys).sum := by
    intro ws
    induction ws with
    | nil => intro ys c; simp
    | cons w ws ih =>
      intro ys c
      cases ys with
      | nil => simp
      | cons y ys =>
        simp only [List.map_cons, List.zipWith_cons_cons, List.sum_cons, ih]
        ring
  have positive : 0 < level ^ ((23 : ℝ) / 100) := Real.rpow_pos_of_pos h _
  unfold sharpness
  rw [loudness_eq_sum, loudness_eq_sum, List.length_map, loudnesses, weighted, List.sum_map_mul_left,
    List.map_id', mul_left_comm, mul_div_mul_left _ _ positive.ne']

/-- The loudness of a band with a rational energy is the power of the energy, or of zero for
an energy below zero. -/
theorem specificLoudness_cast (q : ℚ) :
    specificLoudness (q : ℝ) = ((max q 0 : ℚ) : ℝ) ^ ((23 : ℝ) / 100) := by
  unfold specificLoudness
  by_cases h : 0 < q
  · have above : (0 : ℝ) < (q : ℝ) := by exact_mod_cast h
    simp only [above, ↓reduceIte, max_eq_left h.le]
  · have below : ¬(0 : ℝ) < (q : ℝ) := by exact_mod_cast h
    simp only [below, ↓reduceIte, max_eq_right (not_lt.mp h), Rat.cast_zero]
    exact (Real.zero_rpow (by norm_num)).symm

/-! ### The weights between two rationals -/

/-- Two rationals 25 decimal places apart for each band from 15 to 26, which have the
exponential of 0.171 times the number of the band between them. -/
def weightExponentials : List (ℚ × ℚ) :=
  [(130006583696706374072243339 / 10000000000000000000000000,
      130006583696706374072243340 / 10000000000000000000000000),
    (154251608868059004511446450 / 10000000000000000000000000,
      154251608868059004511446451 / 10000000000000000000000000),
    (183018106943667442169275142 / 10000000000000000000000000,
      183018106943667442169275143 / 10000000000000000000000000),
    (217149290792127726892142206 / 10000000000000000000000000,
      217149290792127726892142207 / 10000000000000000000000000),
    (257645624681485120199360936 / 10000000000000000000000000,
      257645624681485120199360937 / 10000000000000000000000000),
    (305694150210502103022812411 / 10000000000000000000000000,
      305694150210502103022812412 / 10000000000000000000000000),
    (362703281254814301581980434 / 10000000000000000000000000,
      362703281254814301581980435 / 10000000000000000000000000),
    (430344087848657202005238383 / 10000000000000000000000000,
      430344087848657202005238384 / 10000000000000000000000000),
    (510599279128618603719317278 / 10000000000000000000000000,
      510599279128618603719317279 / 10000000000000000000000000),
    (605821321143260756247189585 / 10000000000000000000000000,
      605821321143260756247189586 / 10000000000000000000000000),
    (718801393096590429543483298 / 10000000000000000000000000,
      718801393096590429543483299 / 10000000000000000000000000),
    (852851203293023441266263797 / 10000000000000000000000000,
      852851203293023441266263798 / 10000000000000000000000000)]

set_option maxHeartbeats 0 in
theorem exponential_of_band_15 :
    Between (Real.exp (171 / 1000 * ((15 : ℕ) : ℝ))) (weightExponentials.getD 0 (0, 0)) := by
  have lower :
      (130006583696706374072243339 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 15) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 15) ≤
        (130006583696706374072243340 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_zero]
    push_cast
    exact upper

set_option maxHeartbeats 0 in
theorem exponential_of_band_16 :
    Between (Real.exp (171 / 1000 * ((16 : ℕ) : ℝ))) (weightExponentials.getD 1 (0, 0)) := by
  have lower :
      (154251608868059004511446450 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 16) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 16) ≤
        (154251608868059004511446451 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact upper

set_option maxHeartbeats 0 in
theorem exponential_of_band_17 :
    Between (Real.exp (171 / 1000 * ((17 : ℕ) : ℝ))) (weightExponentials.getD 2 (0, 0)) := by
  have lower :
      (183018106943667442169275142 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 17) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 17) ≤
        (183018106943667442169275143 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact upper

set_option maxHeartbeats 0 in
theorem exponential_of_band_18 :
    Between (Real.exp (171 / 1000 * ((18 : ℕ) : ℝ))) (weightExponentials.getD 3 (0, 0)) := by
  have lower :
      (217149290792127726892142206 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 18) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 18) ≤
        (217149290792127726892142207 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact upper

set_option maxHeartbeats 0 in
theorem exponential_of_band_19 :
    Between (Real.exp (171 / 1000 * ((19 : ℕ) : ℝ))) (weightExponentials.getD 4 (0, 0)) := by
  have lower :
      (257645624681485120199360936 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 19) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 19) ≤
        (257645624681485120199360937 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact upper

set_option maxHeartbeats 0 in
theorem exponential_of_band_20 :
    Between (Real.exp (171 / 1000 * ((20 : ℕ) : ℝ))) (weightExponentials.getD 5 (0, 0)) := by
  have lower :
      (305694150210502103022812411 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 20) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 20) ≤
        (305694150210502103022812412 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact upper

set_option maxHeartbeats 0 in
theorem exponential_of_band_21 :
    Between (Real.exp (171 / 1000 * ((21 : ℕ) : ℝ))) (weightExponentials.getD 6 (0, 0)) := by
  have lower :
      (362703281254814301581980434 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 21) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 21) ≤
        (362703281254814301581980435 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact upper

set_option maxHeartbeats 0 in
theorem exponential_of_band_22 :
    Between (Real.exp (171 / 1000 * ((22 : ℕ) : ℝ))) (weightExponentials.getD 7 (0, 0)) := by
  have lower :
      (430344087848657202005238383 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 22) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 22) ≤
        (430344087848657202005238384 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact upper

set_option maxHeartbeats 0 in
theorem exponential_of_band_23 :
    Between (Real.exp (171 / 1000 * ((23 : ℕ) : ℝ))) (weightExponentials.getD 8 (0, 0)) := by
  have lower :
      (510599279128618603719317278 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 23) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 23) ≤
        (510599279128618603719317279 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact upper

set_option maxHeartbeats 0 in
theorem exponential_of_band_24 :
    Between (Real.exp (171 / 1000 * ((24 : ℕ) : ℝ))) (weightExponentials.getD 9 (0, 0)) := by
  have lower :
      (605821321143260756247189585 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 24) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 24) ≤
        (605821321143260756247189586 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact upper

set_option maxHeartbeats 0 in
theorem exponential_of_band_25 :
    Between (Real.exp (171 / 1000 * ((25 : ℕ) : ℝ))) (weightExponentials.getD 10 (0, 0)) := by
  have lower :
      (718801393096590429543483298 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 25) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 25) ≤
        (718801393096590429543483299 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact upper

set_option maxHeartbeats 0 in
theorem exponential_of_band_26 :
    Between (Real.exp (171 / 1000 * ((26 : ℕ) : ℝ))) (weightExponentials.getD 11 (0, 0)) := by
  have lower :
      (852851203293023441266263797 / 10000000000000000000000000 : ℝ) ≤
        Real.exp (171 / 1000 * 26) := by
    leancert (taylorDepth := 70) (trust := kernel)
  have upper :
      Real.exp (171 / 1000 * 26) ≤
        (852851203293023441266263798 / 10000000000000000000000000 : ℝ) := by
    leancert (taylorDepth := 70) (trust := kernel)
  constructor
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact lower
  · simp only [weightExponentials, List.getD_cons_succ, List.getD_cons_zero]
    push_cast
    exact upper


/-- The two rationals that the number of a band times its weight is between: the number
itself below band 15, and from there the number times 0.066 times each of the two that the
exponential is between. -/
def bandWeightBounds (z : ℕ) : ℚ × ℚ :=
  if z < 15 then Bounds.exactly z
  else Bounds.mul (Bounds.exactly (z * (33 / 500))) (weightExponentials.getD (z - 15) (0, 0))

private theorem weight_of_band {z : ℕ} {bounds : ℚ × ℚ}
    (h : Between (Real.exp (171 / 1000 * (z : ℝ))) bounds) :
    Between ((z : ℝ) * (33 / 500 * Real.exp (171 / 1000 * (z : ℝ))))
      (Bounds.mul (Bounds.exactly (z * (33 / 500))) bounds) := by
  have product := between_mul (between_exactly ((z : ℚ) * (33 / 500))) h
  have factor : (((z : ℚ) * (33 / 500) : ℚ) : ℝ) = (z : ℝ) * (33 / 500) := by
    push_cast
    ring
  rw [factor] at product
  rw [← mul_assoc]
  exact product

theorem bandWeight_between {z : ℕ} (most : z ≤ 26) :
    Between (bandWeight z) (bandWeightBounds z) := by
  unfold bandWeight sharpnessWeight bandWeightBounds
  by_cases below : z < 15
  · simp only [below, ↓reduceIte, mul_one]
    exact_mod_cast between_exactly (z : ℚ)
  · simp only [below, ↓reduceIte]
    have least : 15 ≤ z := not_lt.mp below
    interval_cases z
    · exact weight_of_band exponential_of_band_15
    · exact weight_of_band exponential_of_band_16
    · exact weight_of_band exponential_of_band_17
    · exact weight_of_band exponential_of_band_18
    · exact weight_of_band exponential_of_band_19
    · exact weight_of_band exponential_of_band_20
    · exact weight_of_band exponential_of_band_21
    · exact weight_of_band exponential_of_band_22
    · exact weight_of_band exponential_of_band_23
    · exact weight_of_band exponential_of_band_24
    · exact weight_of_band exponential_of_band_25
    · exact weight_of_band exponential_of_band_26

/-- The number of each of the first `count` bands times its weight is between the two
rationals of the band. -/
theorem bandWeights_between {count : ℕ} (most : count ≤ 26) :
    List.Forall₂ Between ((List.range count).map fun k => bandWeight (k + 1))
      ((List.range count).map fun k => bandWeightBounds (k + 1)) := by
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro k hk
  exact bandWeight_between (by have := List.mem_range.mp hk; omega)

/-! ### The sharpness within a bound of an expected value -/

/-- The products of numbers that are each between two rationals are between the products of
those. -/
theorem between_products {xs ys : List ℝ} {as bs : List (ℚ × ℚ)}
    (hx : List.Forall₂ Between xs as) (hy : List.Forall₂ Between ys bs) :
    List.Forall₂ Between (List.zipWith (· * ·) xs ys) (List.zipWith Bounds.mul as bs) := by
  induction hx generalizing ys bs with
  | nil => simp
  | cons head _ ih =>
    cases hy with
    | nil => simp
    | cons other rest => exact .cons (between_mul head other) (ih rest)

/-- The two rationals that the sharpness of `count` bands is between when the loudness of each
band is between the two rationals at its place. -/
def sharpnessBounds (count : ℕ) (powers : List (ℚ × ℚ)) : ℚ × ℚ :=
  Bounds.div
    (Bounds.mul (Bounds.exactly (11 / 100))
      (Bounds.sum
        (List.zipWith Bounds.mul ((List.range count).map fun k => bandWeightBounds (k + 1))
          powers)))
    (Bounds.sum powers)

/-- The sharpness is within a bound of an expected value when the energies, with zero in the
place of one below zero, have powers between rationals that give the sharpness two rationals
that the expected value less the bound and the expected value and the bound have between
them. -/
theorem sharpness_within {xs : List ℚ} {powers : List (ℚ × ℚ)} {d ε : ℚ}
    (most : xs.length ≤ 26) (between : PowersBetween (xs.map fun q => max q 0) powers)
    (positive : 0 < (Bounds.sum powers).1)
    (hd : d - ε ≤ (sharpnessBounds xs.length powers).1 ∧
      (sharpnessBounds xs.length powers).2 ≤ d + ε) :
    |sharpness (xs.map (↑) : List ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  have bands : List.Forall₂ Between ((xs.map (↑) : List ℝ).map specificLoudness) powers := by
    have each := powers_between between
    rw [List.map_map] at each
    rw [List.map_map]
    have same : (specificLoudness ∘ fun q : ℚ => (q : ℝ)) =
        ((fun q : ℚ => (q : ℝ) ^ ((23 : ℝ) / 100)) ∘ fun q : ℚ => max q 0) := by
      funext q
      exact specificLoudness_cast q
    rw [same]
    exact each
  have weighted := between_products (bandWeights_between most) bands
  have value := between_div
    (between_mul (between_exactly (11 / 100)) (between_sum weighted)) (between_sum bands) positive
  unfold sharpness
  rw [loudness_eq_sum, List.length_map]
  refine within_of_bounds ?_ hd
  have eleven : (((11 / 100 : ℚ) : ℚ) : ℝ) = 11 / 100 := by norm_num
  rw [eleven] at value
  exact value

end XtractSpec
