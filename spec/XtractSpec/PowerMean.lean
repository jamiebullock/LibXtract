/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Flatness
import XtractSpec.Norms
import XtractSpec.Statistics

/-!
# The power mean

The definition in `src/features.json` of `power_mean`, stated over ℝ for any
order: the mean of the powers of the values, to the power of one over the
order. At an order of 0 it is the geometric mean, and at an order below 0 it
is 0 when a value is 0. The library takes values at or above 0 and gives no
result for a value below 0, where the definition here is of no use.
-/

namespace XtractSpec

/-- The mean of the powers `order` of the values, to the power `1 / order`: the geometric mean at
an order of 0, and 0 at an order below 0 when a value is 0. -/
noncomputable def powerMean (xs : List ℝ) (order : ℝ) : ℝ :=
  if order = 0 then xs.prod ^ ((xs.length : ℝ)⁻¹)
  else if order < 0 ∧ (0 : ℝ) ∈ xs then 0
  else ((xs.map (· ^ order)).sum / xs.length) ^ order⁻¹

theorem powerMean_zero (xs : List ℝ) : powerMean xs 0 = xs.prod ^ ((xs.length : ℝ)⁻¹) := by
  simp only [powerMean, ↓reduceIte]

theorem powerMean_of_pos (xs : List ℝ) {order : ℝ} (h : 0 < order) :
    powerMean xs order = ((xs.map (· ^ order)).sum / xs.length) ^ order⁻¹ := by
  simp only [powerMean, h.ne', not_lt.mpr h.le, false_and, ↓reduceIte]

theorem powerMean_of_neg {xs : List ℝ} {order : ℝ} (h : order < 0) (present : (0 : ℝ) ∉ xs) :
    powerMean xs order = ((xs.map (· ^ order)).sum / xs.length) ^ order⁻¹ := by
  simp only [powerMean, h.ne, present, and_false, ↓reduceIte]

theorem powerMean_of_neg_of_zero {xs : List ℝ} {order : ℝ} (h : order < 0) (absent : (0 : ℝ) ∈ xs) :
    powerMean xs order = 0 := by
  simp only [powerMean, h.ne, h, absent, and_self, ↓reduceIte]

/-!
## The means it holds

The mean at an order of 1, the root mean square at 2, the harmonic mean at
-1, and at 0 the geometric mean that the flatness is taken from.
-/

theorem powerMean_one (xs : List ℝ) : powerMean xs 1 = mean xs := by
  simp [powerMean_of_pos xs zero_lt_one, mean]

theorem powerMean_two (xs : List ℝ) : powerMean xs 2 = rmsAmplitude xs := by
  have squares : (fun x : ℝ => x ^ (2 : ℝ)) = fun x => x ^ 2 := by
    funext x
    exact Real.rpow_two x
  rw [powerMean_of_pos xs (by norm_num), squares, rmsAmplitude, meanSquare, Real.sqrt_eq_rpow]
  norm_num

/-- The count over the sum of the reciprocals. -/
theorem powerMean_neg_one {xs : List ℝ} (present : (0 : ℝ) ∉ xs) :
    powerMean xs (-1) = xs.length / (xs.map (·⁻¹)).sum := by
  have reciprocals : (fun x : ℝ => x ^ (-1 : ℝ)) = fun x => x⁻¹ := by
    funext x
    exact Real.rpow_neg_one x
  rw [powerMean_of_neg (by norm_num) present, reciprocals, inv_neg, inv_one, Real.rpow_neg_one,
    inv_div]

/-- The flatness is the power mean of order 0 over that of order 1. -/
theorem flatness_eq_powerMean {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) :
    flatness xs = powerMean xs 0 / powerMean xs 1 := by
  rw [flatness_of_pos h, powerMean_zero, powerMean_one, mean]

/-- The norm of an order above 0 is the power mean of the magnitudes times the count to the
power of one over the order. -/
theorem lnorm_eq_powerMean (xs : List ℝ) {order : ℝ} (h : 0 < order) :
    lnorm xs order 0 = (xs.length : ℝ) ^ (1 / order) * powerMean (xs.map (|·|)) order := by
  have powers : ((xs.map (|·|)).map (· ^ order)).sum = (xs.map fun x => |x| ^ order).sum := by
    rw [List.map_map]
    rfl
  have nonneg : 0 ≤ (xs.map fun x => |x| ^ order).sum :=
    List.sum_nonneg fun y hy => by
      obtain ⟨x, _, rfl⟩ := List.mem_map.mp hy
      exact Real.rpow_nonneg (abs_nonneg x) _
  rw [powerMean_of_pos _ h, powers, List.length_map, ← one_div,
    ← Real.mul_rpow (Nat.cast_nonneg _) (div_nonneg nonneg (Nat.cast_nonneg _))]
  simp only [lnorm, selected, h, ↓reduceIte]
  rcases eq_or_ne xs [] with rfl | hne
  · simp
  · rw [mul_div_cancel₀ _ (by simpa using hne)]

/-!
## Invariance

The laws that `invariance` states for the feature in `src/features.json`.
-/

/-- `order`: unchanged. -/
theorem powerMean_perm {xs ys : List ℝ} (order : ℝ) (h : xs.Perm ys) :
    powerMean xs order = powerMean ys order := by
  simp only [powerMean, h.prod_eq, h.length_eq, (h.map _).sum_eq, h.mem_iff]

/-- `reversal`: unchanged. -/
theorem powerMean_reverse (xs : List ℝ) (order : ℝ) :
    powerMean xs.reverse order = powerMean xs order :=
  powerMean_perm order (List.reverse_perm xs)

/-- `level`: unit. -/
theorem powerMean_level {xs : List ℝ} (order : ℝ) (hne : xs ≠ []) (hx : ∀ x ∈ xs, 0 ≤ x)
    {level : ℝ} (h : 0 < level) :
    powerMean (xs.map (level * ·)) order = level * powerMean xs order := by
  have zero : (0 : ℝ) ∈ xs.map (level * ·) ↔ (0 : ℝ) ∈ xs := by
    simp only [List.mem_map, mul_eq_zero, h.ne', false_or]
    exact ⟨fun ⟨x, hx, zero⟩ => zero ▸ hx, fun hx => ⟨0, hx, rfl⟩⟩
  have powers : ∀ p : ℝ, ((xs.map (level * ·)).map (· ^ p)).sum =
      level ^ p * (xs.map (· ^ p)).sum := by
    intro p
    rw [List.map_map, ← List.sum_map_mul_left]
    refine congrArg List.sum (List.map_congr_left fun x mem => ?_)
    simp only [Function.comp_apply]
    exact Real.mul_rpow h.le (hx x mem)
  rcases lt_trichotomy order 0 with negative | rfl | positive
  · by_cases absent : (0 : ℝ) ∈ xs
    · rw [powerMean_of_neg_of_zero negative (zero.mpr absent),
        powerMean_of_neg_of_zero negative absent, mul_zero]
    · have each : ∀ x ∈ xs, 0 < x := fun x mem =>
        lt_of_le_of_ne (hx x mem) fun eq => absent (eq ▸ mem)
      rw [powerMean_of_neg negative (fun mem => absent (zero.mp mem)),
        powerMean_of_neg negative absent, powers, List.length_map, mul_div_assoc,
        Real.mul_rpow (Real.rpow_nonneg h.le _) (div_nonneg (List.sum_nonneg fun y hy => by
          obtain ⟨x, mem, rfl⟩ := List.mem_map.mp hy
          exact Real.rpow_nonneg (each x mem).le _) (Nat.cast_nonneg _)),
        Real.rpow_rpow_inv h.le negative.ne]
  · have product : (xs.map (level * ·)).prod = level ^ xs.length * xs.prod := by
      rw [List.prod_map_mul, List.map_const', List.prod_replicate, List.map_id']
    rw [powerMean_zero, powerMean_zero, product, List.length_map,
      Real.mul_rpow (pow_nonneg h.le _) (List.prod_nonneg hx),
      Real.pow_rpow_inv_natCast h.le (by simpa using hne)]
  · rw [powerMean_of_pos _ positive, powerMean_of_pos _ positive, powers, List.length_map,
      mul_div_assoc,
      Real.mul_rpow (Real.rpow_nonneg h.le _) (div_nonneg (List.sum_nonneg fun y hy => by
        obtain ⟨x, mem, rfl⟩ := List.mem_map.mp hy
        exact Real.rpow_nonneg (hx x mem) _) (Nat.cast_nonneg _)),
      Real.rpow_rpow_inv h.le positive.ne']

/-!
## Values above 0

The rest is of values above 0, where the power mean of every order is the
root of a mean of powers or the geometric mean.
-/

theorem powerMean_of_ne_zero {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) {order : ℝ} (ho : order ≠ 0) :
    powerMean xs order = ((xs.map (· ^ order)).sum / xs.length) ^ order⁻¹ := by
  have present : (0 : ℝ) ∉ xs := fun mem => lt_irrefl _ (h 0 mem)
  simp only [powerMean, ho, present, and_false, ↓reduceIte]

theorem meanPower_pos {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) (hne : xs ≠ []) (order : ℝ) :
    0 < (xs.map (· ^ order)).sum / xs.length := by
  have count : (0 : ℝ) < xs.length := by exact_mod_cast List.length_pos_iff.mpr hne
  refine div_pos (List.sum_pos _ (fun y hy => ?_) (by simpa using hne)) count
  obtain ⟨x, mem, rfl⟩ := List.mem_map.mp hy
  exact Real.rpow_pos_of_pos (h x mem) _

theorem powerMean_pos {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) (hne : xs ≠ []) (order : ℝ) :
    0 < powerMean xs order := by
  rcases eq_or_ne order 0 with rfl | ho
  · rw [powerMean_zero]
    exact Real.rpow_pos_of_pos (List.prod_pos h) _
  · rw [powerMean_of_ne_zero h ho]
    exact Real.rpow_pos_of_pos (meanPower_pos h hne order) _

theorem prod_map_rpow {xs : List ℝ} (h : ∀ x ∈ xs, 0 ≤ x) (p : ℝ) :
    (xs.map (· ^ p)).prod = xs.prod ^ p := by
  induction xs with
  | nil => simp
  | cons a rest ih =>
    have rest_nonneg : ∀ x ∈ rest, 0 ≤ x := fun x hx => h x (List.mem_cons_of_mem _ hx)
    rw [List.map_cons, List.prod_cons, List.prod_cons, ih rest_nonneg,
      Real.mul_rpow (h a List.mem_cons_self) (List.prod_nonneg rest_nonneg)]

/-- The power mean of the reciprocals is the reciprocal of the power mean of the order
negated. -/
theorem powerMean_inv {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) (order : ℝ) :
    powerMean (xs.map (·⁻¹)) order = (powerMean xs (-order))⁻¹ := by
  have nonneg : ∀ x ∈ xs, 0 ≤ x := fun x mem => (h x mem).le
  have inverse : ∀ y ∈ xs.map (·⁻¹), 0 < y := by
    intro y hy
    obtain ⟨x, mem, rfl⟩ := List.mem_map.mp hy
    exact inv_pos.mpr (h x mem)
  rcases eq_or_ne order 0 with rfl | ho
  · have reciprocals : (fun x : ℝ => x⁻¹) = fun x => x ^ (-1 : ℝ) := by
      funext x
      exact (Real.rpow_neg_one x).symm
    rw [neg_zero, powerMean_zero, powerMean_zero, List.length_map, reciprocals,
      prod_map_rpow nonneg, Real.rpow_neg_one, Real.inv_rpow (List.prod_nonneg nonneg)]
  · have powers : (xs.map (·⁻¹)).map (· ^ order) = xs.map (· ^ (-order)) := by
      rw [List.map_map]
      refine List.map_congr_left fun x mem => ?_
      simp only [Function.comp_apply]
      rw [Real.inv_rpow (nonneg x mem), Real.rpow_neg (nonneg x mem)]
    have mean_nonneg : 0 ≤ (xs.map (· ^ (-order))).sum / xs.length :=
      div_nonneg (List.sum_nonneg fun y hy => by
        obtain ⟨x, mem, rfl⟩ := List.mem_map.mp hy
        exact Real.rpow_nonneg (nonneg x mem) _) (Nat.cast_nonneg _)
    rw [powerMean_of_ne_zero inverse ho, powerMean_of_ne_zero h (neg_ne_zero.mpr ho), powers,
      List.length_map, inv_neg, Real.rpow_neg mean_nonneg, inv_inv]

/-!
## The order

The power mean does not fall as the order rises, and at every order it is
between the smallest value and the largest.
-/

theorem meanPower_root_mono {xs : List ℝ} (h : ∀ x ∈ xs, 0 ≤ x) (hne : xs ≠ []) {r s : ℝ}
    (hr : 0 < r) (hrs : r ≤ s) :
    ((xs.map (· ^ r)).sum / xs.length) ^ r⁻¹ ≤ ((xs.map (· ^ s)).sum / xs.length) ^ s⁻¹ := by
  have count : (0 : ℝ) < xs.length := by exact_mod_cast List.length_pos_iff.mpr hne
  have mean_nonneg : ∀ p : ℝ, 0 ≤ (xs.map (· ^ p)).sum / xs.length := fun p =>
    div_nonneg (List.sum_nonneg fun y hy => by
      obtain ⟨x, mem, rfl⟩ := List.mem_map.mp hy
      exact Real.rpow_nonneg (h x mem) _) count.le
  have means := Real.arith_mean_le_rpow_mean (Finset.univ : Finset (Fin xs.length))
    (fun _ => (xs.length : ℝ)⁻¹) (fun i => xs[i.1] ^ r) (fun _ _ => inv_nonneg.mpr count.le)
    (by simp [count.ne']) (fun i _ => Real.rpow_nonneg (h _ (List.getElem_mem i.2)) _)
    ((one_le_div hr).mpr hrs)
  have powers : ∀ i : Fin xs.length, (xs[i.1] ^ r) ^ (s / r) = xs[i.1] ^ s := fun i => by
    rw [← Real.rpow_mul (h _ (List.getElem_mem i.2))]
    congr 1
    field_simp
  have sum_r : ∑ i : Fin xs.length, xs[i.1] ^ r = (xs.map (· ^ r)).sum :=
    Fin.sum_univ_fun_getElem xs (· ^ r)
  have sum_s : ∑ i : Fin xs.length, xs[i.1] ^ s = (xs.map (· ^ s)).sum :=
    Fin.sum_univ_fun_getElem xs (· ^ s)
  simp only [powers, ← Finset.mul_sum] at means
  rw [sum_r, sum_s, inv_mul_eq_div, inv_mul_eq_div] at means
  calc ((xs.map (· ^ r)).sum / xs.length) ^ r⁻¹
      ≤ (((xs.map (· ^ s)).sum / xs.length) ^ (1 / (s / r))) ^ r⁻¹ :=
        Real.rpow_le_rpow (mean_nonneg r) means (inv_nonneg.mpr hr.le)
    _ = ((xs.map (· ^ s)).sum / xs.length) ^ s⁻¹ := by
        rw [← Real.rpow_mul (mean_nonneg s)]
        congr 1
        field_simp

theorem geometric_le_meanPower_root {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) (hne : xs ≠ []) {s : ℝ}
    (hs : 0 < s) :
    xs.prod ^ ((xs.length : ℝ)⁻¹) ≤ ((xs.map (· ^ s)).sum / xs.length) ^ s⁻¹ := by
  have nonneg : ∀ x ∈ xs, 0 ≤ x := fun x mem => (h x mem).le
  have positive : ∀ y ∈ xs.map (· ^ s), 0 < y := by
    intro y hy
    obtain ⟨x, mem, rfl⟩ := List.mem_map.mp hy
    exact Real.rpow_pos_of_pos (h x mem) _
  have root_nonneg : 0 ≤ xs.prod ^ ((xs.length : ℝ)⁻¹) :=
    Real.rpow_nonneg (List.prod_nonneg nonneg) _
  have means := geometric_le_arithmetic positive (by simpa using hne)
  rw [List.length_map, prod_map_rpow nonneg, ← Real.rpow_mul (List.prod_nonneg nonneg), mul_comm,
    Real.rpow_mul (List.prod_nonneg nonneg)] at means
  calc xs.prod ^ ((xs.length : ℝ)⁻¹) = ((xs.prod ^ ((xs.length : ℝ)⁻¹)) ^ s) ^ s⁻¹ :=
        (Real.rpow_rpow_inv root_nonneg hs.ne').symm
    _ ≤ ((xs.map (· ^ s)).sum / xs.length) ^ s⁻¹ :=
        Real.rpow_le_rpow (Real.rpow_nonneg root_nonneg _) means (inv_nonneg.mpr hs.le)

theorem powerMean_mono_of_nonneg {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) (hne : xs ≠ []) {r s : ℝ}
    (hr : 0 ≤ r) (hrs : r ≤ s) : powerMean xs r ≤ powerMean xs s := by
  rcases hr.eq_or_lt with rfl | positive
  · rcases hrs.eq_or_lt with rfl | hs
    · exact le_rfl
    · rw [powerMean_zero, powerMean_of_pos xs hs]
      exact geometric_le_meanPower_root h hne hs
  · rw [powerMean_of_pos xs positive, powerMean_of_pos xs (positive.trans_le hrs)]
    exact meanPower_root_mono (fun x mem => (h x mem).le) hne positive hrs

/-- The power mean of values above 0 does not fall as the order rises. -/
theorem powerMean_mono {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) (hne : xs ≠ []) {r s : ℝ}
    (hrs : r ≤ s) : powerMean xs r ≤ powerMean xs s := by
  have inverse : ∀ y ∈ xs.map (·⁻¹), 0 < y := by
    intro y hy
    obtain ⟨x, mem, rfl⟩ := List.mem_map.mp hy
    exact inv_pos.mpr (h x mem)
  have nonpos : ∀ {a b : ℝ}, a ≤ b → b ≤ 0 → powerMean xs a ≤ powerMean xs b := by
    intro a b hab hb
    have reciprocals := powerMean_mono_of_nonneg inverse (by simpa using hne) (neg_nonneg.mpr hb)
      (neg_le_neg hab)
    rw [powerMean_inv h, powerMean_inv h, neg_neg, neg_neg] at reciprocals
    exact (inv_le_inv₀ (powerMean_pos h hne b) (powerMean_pos h hne a)).mp reciprocals
  rcases le_total 0 r with hr | hr
  · exact powerMean_mono_of_nonneg h hne hr hrs
  · rcases le_total s 0 with hs | hs
    · exact nonpos hrs hs
    · exact (nonpos hr le_rfl).trans (powerMean_mono_of_nonneg h hne le_rfl hs)

theorem sum_between {ys : List ℝ} {lo hi : ℝ} (h : ∀ y ∈ ys, lo ≤ y ∧ y ≤ hi) :
    ys.length * lo ≤ ys.sum ∧ ys.sum ≤ ys.length * hi := by
  induction ys with
  | nil => simp
  | cons a rest ih =>
    have first := h a List.mem_cons_self
    have others := ih fun y hy => h y (List.mem_cons_of_mem _ hy)
    simp only [List.length_cons, List.sum_cons, Nat.cast_add, Nat.cast_one]
    constructor <;> linarith [first.1, first.2, others.1, others.2]

theorem powerMean_between_of_pos {xs : List ℝ} (hne : xs ≠ []) {lo hi : ℝ} (hlo : 0 < lo)
    (h : ∀ x ∈ xs, lo ≤ x ∧ x ≤ hi) {order : ℝ} (ho : 0 < order) :
    lo ≤ powerMean xs order ∧ powerMean xs order ≤ hi := by
  have positive : ∀ x ∈ xs, 0 < x := fun x mem => hlo.trans_le (h x mem).1
  have count : (0 : ℝ) < xs.length := by exact_mod_cast List.length_pos_iff.mpr hne
  have hhi : 0 < hi := by
    obtain ⟨x, mem⟩ := List.exists_mem_of_ne_nil xs hne
    exact (positive x mem).trans_le (h x mem).2
  have each : ∀ y ∈ xs.map (· ^ order), lo ^ order ≤ y ∧ y ≤ hi ^ order := by
    intro y hy
    obtain ⟨x, mem, rfl⟩ := List.mem_map.mp hy
    exact ⟨Real.rpow_le_rpow hlo.le (h x mem).1 ho.le,
      Real.rpow_le_rpow (positive x mem).le (h x mem).2 ho.le⟩
  have sums := sum_between each
  rw [List.length_map] at sums
  rw [powerMean_of_pos xs ho]
  constructor
  · calc lo = (lo ^ order) ^ order⁻¹ := (Real.rpow_rpow_inv hlo.le ho.ne').symm
      _ ≤ ((xs.map (· ^ order)).sum / xs.length) ^ order⁻¹ :=
        Real.rpow_le_rpow (Real.rpow_nonneg hlo.le _)
          ((le_div_iff₀ count).mpr (by linarith [sums.1])) (inv_nonneg.mpr ho.le)
  · calc ((xs.map (· ^ order)).sum / xs.length) ^ order⁻¹ ≤ (hi ^ order) ^ order⁻¹ :=
        Real.rpow_le_rpow (meanPower_pos positive hne order).le
          ((div_le_iff₀ count).mpr (by linarith [sums.2])) (inv_nonneg.mpr ho.le)
      _ = hi := Real.rpow_rpow_inv hhi.le ho.ne'

/-- The power mean of values between two bounds above 0 is between them, at every order. -/
theorem powerMean_between {xs : List ℝ} (hne : xs ≠ []) {lo hi : ℝ} (hlo : 0 < lo)
    (h : ∀ x ∈ xs, lo ≤ x ∧ x ≤ hi) (order : ℝ) :
    lo ≤ powerMean xs order ∧ powerMean xs order ≤ hi := by
  have positive : ∀ x ∈ xs, 0 < x := fun x mem => hlo.trans_le (h x mem).1
  have hhi : 0 < hi := by
    obtain ⟨x, mem⟩ := List.exists_mem_of_ne_nil xs hne
    exact (positive x mem).trans_le (h x mem).2
  have below : ∀ p : ℝ, p < 0 → lo ≤ powerMean xs p ∧ powerMean xs p ≤ hi := by
    intro p hp
    have inverse : ∀ y ∈ xs.map (·⁻¹), hi⁻¹ ≤ y ∧ y ≤ lo⁻¹ := by
      intro y hy
      obtain ⟨x, mem, rfl⟩ := List.mem_map.mp hy
      exact ⟨(inv_le_inv₀ hhi (positive x mem)).mpr (h x mem).2,
        (inv_le_inv₀ (positive x mem) hlo).mpr (h x mem).1⟩
    have bounds := powerMean_between_of_pos (by simpa using hne) (inv_pos.mpr hhi) inverse
      (neg_pos.mpr hp)
    rw [powerMean_inv positive, neg_neg] at bounds
    exact ⟨(inv_le_inv₀ (powerMean_pos positive hne p) hlo).mp bounds.2,
      (inv_le_inv₀ hhi (powerMean_pos positive hne p)).mp bounds.1⟩
  rcases lt_trichotomy order 0 with negative | rfl | above
  · exact below order negative
  · exact ⟨(below (-1) (by norm_num)).1.trans (powerMean_mono positive hne (by norm_num)),
      (powerMean_mono positive hne zero_le_one).trans
        (powerMean_between_of_pos hne hlo h zero_lt_one).2⟩
  · exact powerMean_between_of_pos hne hlo h above

/-!
## The order of 0

The geometric mean is the limit of the power mean as the order tends to 0,
which is why the power mean of order 0 is defined as it.
-/

theorem log_prod_of_pos {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) :
    Real.log xs.prod = (xs.map Real.log).sum := by
  induction xs with
  | nil => simp
  | cons a rest ih =>
    have rest_pos : ∀ x ∈ rest, 0 < x := fun x hx => h x (List.mem_cons_of_mem _ hx)
    rw [List.prod_cons, List.map_cons, List.sum_cons,
      Real.log_mul (h a List.mem_cons_self).ne' (List.prod_pos rest_pos).ne', ih rest_pos]

theorem hasDerivAt_sum_rpow {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) (p : ℝ) :
    HasDerivAt (fun q : ℝ => (xs.map (· ^ q)).sum) (xs.map fun x => x ^ p * Real.log x).sum p := by
  induction xs with
  | nil =>
    simp only [List.map_nil, List.sum_nil]
    exact hasDerivAt_const p 0
  | cons a rest ih =>
    simp only [List.map_cons, List.sum_cons]
    exact (Real.hasStrictDerivAt_const_rpow (h a List.mem_cons_self) p).hasDerivAt.add
      (ih fun x hx => h x (List.mem_cons_of_mem _ hx))

/-- The geometric mean is the limit of the power mean as the order tends to 0. -/
theorem powerMean_tendsto_zero {xs : List ℝ} (h : ∀ x ∈ xs, 0 < x) (hne : xs ≠ []) :
    Filter.Tendsto (powerMean xs) (nhdsWithin (0 : ℝ) {0}ᶜ) (nhds (powerMean xs 0)) := by
  have count : (0 : ℝ) < xs.length := by exact_mod_cast List.length_pos_iff.mpr hne
  have at_zero : (xs.map (· ^ (0 : ℝ))).sum / xs.length = 1 := by
    simp [count.ne']
  have derivative : HasDerivAt (fun q : ℝ => (xs.map (· ^ q)).sum / xs.length)
      ((xs.map Real.log).sum / xs.length) 0 := by
    simpa using (hasDerivAt_sum_rpow h 0).div_const (xs.length : ℝ)
  have logarithm : HasDerivAt (fun q : ℝ => Real.log ((xs.map (· ^ q)).sum / xs.length))
      ((xs.map Real.log).sum / xs.length) 0 := by
    have composed := derivative.log (by
      rw [at_zero]
      exact one_ne_zero)
    rwa [at_zero, div_one] at composed
  have slope := hasDerivAt_iff_tendsto_slope_zero.mp logarithm
  simp only [zero_add, at_zero, Real.log_one, sub_zero, smul_eq_mul] at slope
  have exponent : Filter.Tendsto
      (fun t : ℝ => Real.exp (t⁻¹ * Real.log ((xs.map (· ^ t)).sum / xs.length)))
      (nhdsWithin (0 : ℝ) {0}ᶜ) (nhds (Real.exp ((xs.map Real.log).sum / xs.length))) :=
    (Real.continuous_exp.tendsto _).comp slope
  have geometric : Real.exp ((xs.map Real.log).sum / xs.length) = powerMean xs 0 := by
    rw [powerMean_zero, Real.rpow_def_of_pos (List.prod_pos h), log_prod_of_pos h, div_eq_mul_inv]
  rw [← geometric]
  refine exponent.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with t ht
  rw [powerMean_of_ne_zero h (Set.mem_compl_singleton_iff.mp ht),
    Real.rpow_def_of_pos (meanPower_pos h hne t), mul_comm]

/-!
## Evaluation over ℚ

A theorem about a record compares powers of rationals, which takes no root.
At an order of a whole number above 0 the mean of the powers is a rational,
at an order of -1 the power mean is one, and at an order of 0 the product of
the values is.
-/

/-- The mean of the powers `k` of the values, a whole number. -/
def meanOfPowers (xs : List ℚ) (k : ℕ) : ℚ :=
  (xs.map (· ^ k)).sum / xs.length

/-- The root `k` of a rational is within a bound of an expected value when the rational is
between the powers `k` of the expected value less the bound and of the expected value and the
bound. -/
theorem root_within_of_rat {v d ε : ℚ} {k : ℕ} (hk : k ≠ 0) (hε : 0 ≤ ε) (hd : 0 ≤ d - ε)
    (lower : (d - ε) ^ k ≤ v) (upper : v ≤ (d + ε) ^ k) :
    |(v : ℝ) ^ ((k : ℝ)⁻¹) - (d : ℝ)| ≤ (ε : ℝ) := by
  have low : (d : ℝ) - ε ≤ (v : ℝ) ^ ((k : ℝ)⁻¹) := by
    have base : (0 : ℝ) ≤ (d : ℝ) - ε := by exact_mod_cast hd
    rw [← Real.pow_rpow_inv_natCast base hk]
    exact Real.rpow_le_rpow (pow_nonneg base _) (by exact_mod_cast lower) (by positivity)
  have high : (v : ℝ) ^ ((k : ℝ)⁻¹) ≤ (d : ℝ) + ε := by
    have base : (0 : ℝ) ≤ (d : ℝ) + ε := by exact_mod_cast (by linarith : (0 : ℚ) ≤ d + ε)
    have value : (0 : ℝ) ≤ (v : ℝ) := by exact_mod_cast (pow_nonneg hd k).trans lower
    rw [← Real.pow_rpow_inv_natCast base hk]
    exact Real.rpow_le_rpow value (by exact_mod_cast upper) (by positivity)
  rw [abs_le]
  constructor <;> linarith

theorem powerMean_one_cast (xs : List ℚ) :
    powerMean (xs.map (↑) : List ℝ) 1 = ((mean xs : ℚ) : ℝ) := by
  rw [powerMean_one, mean_cast]

theorem powerMean_natCast_cast (xs : List ℚ) {k : ℕ} (hk : k ≠ 0) :
    powerMean (xs.map (↑) : List ℝ) (k : ℝ) = ((meanOfPowers xs k : ℚ) : ℝ) ^ ((k : ℝ)⁻¹) := by
  have positive : (0 : ℝ) < k := by exact_mod_cast Nat.pos_of_ne_zero hk
  rw [powerMean_of_pos _ positive]
  simp [meanOfPowers, List.map_map, Function.comp_def, Rat.cast_list_sum, Real.rpow_natCast]

/-- The power mean at an order that is a whole number above 0 is within a bound of an expected
value when the mean of the powers is between two powers: of the expected value less the bound,
and of the expected value and the bound. -/
theorem powerMean_within_of_rat {xs : List ℚ} {order : ℝ} {k : ℕ} {d ε : ℚ} (ho : order = k)
    (hk : k ≠ 0) (hε : 0 ≤ ε) (hd : 0 ≤ d - ε) (lower : (d - ε) ^ k ≤ meanOfPowers xs k)
    (upper : meanOfPowers xs k ≤ (d + ε) ^ k) :
    |powerMean (xs.map (↑) : List ℝ) order - (d : ℝ)| ≤ (ε : ℝ) := by
  subst ho
  rw [powerMean_natCast_cast xs hk]
  exact root_within_of_rat hk hε hd lower upper

/-- The power mean at an order that is a whole number above 0 is an expected value whose power
is the mean of the powers. -/
theorem powerMean_eq_of_rat {xs : List ℚ} {order : ℝ} {k : ℕ} {d : ℚ} (ho : order = k)
    (hk : k ≠ 0) (hd : 0 ≤ d) (h : d ^ k = meanOfPowers xs k) :
    powerMean (xs.map (↑) : List ℝ) order = (d : ℝ) := by
  have within := powerMean_within_of_rat (ε := 0) ho hk le_rfl (by simpa using hd)
    (by simpa using h.le) (by simpa using h.ge)
  have : |powerMean (xs.map (↑) : List ℝ) order - (d : ℝ)| = 0 :=
    le_antisymm (by simpa using within) (abs_nonneg _)
  exact sub_eq_zero.mp (abs_eq_zero.mp this)

/-- The power mean at an order of 0 is within a bound of an expected value when the product of
the values is between two powers of the count: of the expected value less the bound, and of the
expected value and the bound. -/
theorem powerMean_zero_within_of_rat {xs : List ℚ} {d ε : ℚ} (hne : xs ≠ []) (hε : 0 ≤ ε)
    (hd : 0 ≤ d - ε) (lower : (d - ε) ^ xs.length ≤ xs.prod)
    (upper : xs.prod ≤ (d + ε) ^ xs.length) :
    |powerMean (xs.map (↑) : List ℝ) 0 - (d : ℝ)| ≤ (ε : ℝ) := by
  have count : xs.length ≠ 0 := by simpa using hne
  rw [powerMean_zero, ← Rat.cast_list_prod, List.length_map]
  exact root_within_of_rat count hε hd lower upper

/-- The power mean at an order of 0 is an expected value whose power of the count is the
product of the values. -/
theorem powerMean_zero_eq_of_rat {xs : List ℚ} {d : ℚ} (hne : xs ≠ []) (hd : 0 ≤ d)
    (h : d ^ xs.length = xs.prod) : powerMean (xs.map (↑) : List ℝ) 0 = (d : ℝ) := by
  have within := powerMean_zero_within_of_rat (ε := 0) hne le_rfl (by simpa using hd)
    (by simpa using h.le) (by simpa using h.ge)
  have : |powerMean (xs.map (↑) : List ℝ) 0 - (d : ℝ)| = 0 :=
    le_antisymm (by simpa using within) (abs_nonneg _)
  exact sub_eq_zero.mp (abs_eq_zero.mp this)

/-- A value of 0 among rationals gives a power mean of 0 at an order of 0. -/
theorem powerMean_zero_of_zero_cast {xs : List ℚ} (present : (0 : ℚ) ∈ xs) :
    powerMean (xs.map (↑) : List ℝ) 0 = ((0 : ℚ) : ℝ) := by
  have count : (xs.length : ℝ)⁻¹ ≠ 0 := by
    have : xs.length ≠ 0 := List.length_pos_iff.mpr (List.ne_nil_of_mem present) |>.ne'
    exact inv_ne_zero (by exact_mod_cast this)
  rw [powerMean_zero, ← Rat.cast_list_prod, List.prod_eq_zero present, List.length_map,
    Rat.cast_zero, Real.zero_rpow count]

/-- The count over the sum of the reciprocals, a rational. -/
theorem powerMean_neg_one_cast {xs : List ℚ} (present : (0 : ℚ) ∉ xs) :
    powerMean (xs.map (↑) : List ℝ) (-1) = ((xs.length / (xs.map (·⁻¹)).sum : ℚ) : ℝ) := by
  have absent : (0 : ℝ) ∉ (xs.map (↑) : List ℝ) := by
    intro h
    obtain ⟨q, hq, zero⟩ := List.mem_map.mp h
    exact present (by rwa [Rat.cast_eq_zero.mp zero] at hq)
  rw [powerMean_neg_one absent]
  simp [List.map_map, Function.comp_def, Rat.cast_list_sum]

/-- A value of 0 among rationals gives a power mean of 0 at an order below 0. -/
theorem powerMean_of_neg_of_zero_cast {xs : List ℚ} {order : ℝ} (h : order < 0)
    (present : (0 : ℚ) ∈ xs) : powerMean (xs.map (↑) : List ℝ) order = ((0 : ℚ) : ℝ) := by
  rw [powerMean_of_neg_of_zero h (List.mem_map.mpr ⟨0, present, Rat.cast_zero⟩), Rat.cast_zero]

/-- At an order of a half, the power mean of squares is the square of the mean of their
roots. -/
theorem powerMean_half_cast {xs roots : List ℚ} (squares : xs = roots.map (· ^ 2))
    (nonneg : ∀ r ∈ roots, 0 ≤ r) :
    powerMean (xs.map (↑) : List ℝ) (1 / 2) = ((mean roots ^ 2 : ℚ) : ℝ) := by
  subst squares
  have each : (((roots.map (· ^ 2)).map (↑) : List ℝ).map (· ^ (1 / 2 : ℝ))) = roots.map (↑) := by
    rw [List.map_map, List.map_map]
    refine List.map_congr_left fun r hr => ?_
    have positive : (0 : ℝ) ≤ r := by exact_mod_cast nonneg r hr
    simp only [Function.comp_apply, Rat.cast_pow]
    rw [← Real.sqrt_eq_rpow, Real.sqrt_sq positive]
  rw [powerMean_of_pos _ (by norm_num), each, show ((1 / 2 : ℝ))⁻¹ = (2 : ℕ) by norm_num,
    Real.rpow_natCast]
  simp [mean, Rat.cast_list_sum]

end XtractSpec
