/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Fixed

/-!
# Logarithms over natural numbers at a fixed scale

The logarithm of a natural number `n` above 0 is between two natural numbers
over `2 ^ fixedBits`. With `k` the count of the binary digits of `n` less one,
`n / 2 ^ k` is from 1 to 2, and its logarithm is twice the inverse hyperbolic
tangent of `z = (n - 2 ^ k) / (n + 2 ^ k)`, which is from 0 to 1/3: the sum of
`z ^ (2 j + 1) / (2 j + 1)`. The kernel sums `logTerms` terms over natural
numbers at `logBits` binary places, each product and quotient rounded down
for the lower bound and up for the upper, and the upper bound adds the next
power of `z`, which the rest of the series is below. The logarithm of 2 is the
same sum at `z = 1/3`, and `k` times it is added.
-/

namespace XtractSpec

/-- The binary places that the sums of a logarithm carry below the scale. -/
def logGuardBits : ℕ := 16

/-- The binary places of the sums of a logarithm. -/
def logBits : ℕ := fixedBits + logGuardBits

/-- The count of the terms of the series of a logarithm. -/
def logTerms : ℕ := 50

/-- The sum below and the sum above of `fuel` terms of the series from term `n`, at `bits`
places, from the bounds of the square of `z`, of the power of `z` of term `n` and of the sum
before it. The sum above adds the power of the term after the last. -/
def logSeries (bits zzLo zzHi : ℕ) : ℕ → ℕ → ℕ → ℕ → ℕ → ℕ → ℕ × ℕ
  | 0, _, _, pHi, lo, hi => (lo, hi + pHi)
  | fuel + 1, n, pLo, pHi, lo, hi =>
    logSeries bits zzLo zzHi fuel (n + 1) ((pLo * zzLo) >>> bits) ((pHi * zzHi) >>> bits + 1)
      (lo + pLo / (2 * n + 1)) (hi + pHi / (2 * n + 1) + 1)

/-- Natural numbers either side of the logarithm of `(den + num) / (den - num)` at `bits`
places, where `3 * num ≤ den`. -/
def logRatio (bits num den : ℕ) : ℕ × ℕ :=
  let zLo := (num <<< bits) / den
  let zHi := zLo + 1
  let sums := logSeries bits ((zLo * zLo) >>> bits) ((zHi * zHi) >>> bits + 1) logTerms 0
    zLo zHi 0 0
  (2 * sums.1, 2 * sums.2)

/-- The sum of the first `N` terms of the series of the inverse hyperbolic tangent. -/
noncomputable def atanhSum (z : ℝ) (N : ℕ) : ℝ :=
  ∑ j ∈ Finset.range N, z ^ (2 * j + 1) / (2 * j + 1)

theorem atanhSum_succ (z : ℝ) (N : ℕ) :
    atanhSum z (N + 1) = atanhSum z N + z ^ (2 * N + 1) / (2 * N + 1) := by
  unfold atanhSum
  rw [Finset.sum_range_succ]

/-- The logarithm of `(1 + z) / (1 - z)` is between twice the sum of the first terms of the
series and twice that sum with the power of the next term, for `z` from 0 to 1/3. -/
theorem log_ratio_between {z : ℝ} (h0 : 0 ≤ z) (h1 : z ≤ 1 / 3) {N : ℕ} (hN : 1 ≤ N) :
    2 * atanhSum z N ≤ Real.log ((1 + z) / (1 - z)) ∧
      Real.log ((1 + z) / (1 - z)) ≤ 2 * (atanhSum z N + z ^ (2 * N + 1)) := by
  have hz : |z| < 1 := by
    rw [abs_of_nonneg h0]
    linarith
  have hs := Real.hasSum_log_sub_log_of_abs_lt_one hz
  rw [Real.log_div (by linarith) (by linarith)]
  have sums : 2 * atanhSum z N =
      ∑ j ∈ Finset.range N, 2 * (1 / (2 * (j : ℝ) + 1)) * z ^ (2 * j + 1) := by
    unfold atanhSum
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => by ring
  constructor
  · rw [sums]
    exact sum_le_hasSum (Finset.range N) (fun j _ => by positivity) hs
  · have tail := (hasSum_nat_add_iff' N).mpr hs
    have square : z ^ 2 < 1 := by nlinarith
    have geometric := (hasSum_geometric_of_lt_one (sq_nonneg z) square).mul_left
      (2 * z ^ (2 * N + 1) / (2 * N + 1))
    have each : ∀ j : ℕ, 2 * (1 / (2 * ((j + N : ℕ) : ℝ) + 1)) * z ^ (2 * (j + N) + 1) ≤
        2 * z ^ (2 * N + 1) / (2 * N + 1) * (z ^ 2) ^ j := by
      intro j
      have power : z ^ (2 * (j + N) + 1) = z ^ (2 * N + 1) * (z ^ 2) ^ j := by ring
      have nonneg : 0 ≤ z ^ (2 * N + 1) * (z ^ 2) ^ j := by positivity
      have smaller : 1 / (2 * ((j + N : ℕ) : ℝ) + 1) ≤ 1 / (2 * (N : ℝ) + 1) := by
        apply one_div_le_one_div_of_le (by positivity)
        push_cast
        have : (0 : ℝ) ≤ j := Nat.cast_nonneg j
        linarith
      rw [power]
      calc 2 * (1 / (2 * ((j + N : ℕ) : ℝ) + 1)) * (z ^ (2 * N + 1) * (z ^ 2) ^ j)
          ≤ 2 * (1 / (2 * (N : ℝ) + 1)) * (z ^ (2 * N + 1) * (z ^ 2) ^ j) := by gcongr
        _ = 2 * z ^ (2 * N + 1) / (2 * N + 1) * (z ^ 2) ^ j := by ring
    have bound := hasSum_le each tail geometric
    have count : (1 : ℝ) ≤ N := by exact_mod_cast hN
    have power : 0 ≤ z ^ (2 * N + 1) := by positivity
    have rest : 2 * z ^ (2 * N + 1) / (2 * N + 1) * (1 - z ^ 2)⁻¹ ≤ 2 * z ^ (2 * N + 1) := by
      have below : 0 < 1 - z ^ 2 := by linarith
      rw [← div_eq_mul_inv, div_div, div_le_iff₀ (by positivity)]
      have : 1 ≤ (2 * (N : ℝ) + 1) * (1 - z ^ 2) := by nlinarith
      nlinarith
    rw [← sums] at bound
    linarith

theorem cast_div_le_succ (m : ℕ) {d : ℕ} (positive : 0 < d) :
    (m : ℝ) / d ≤ ((m / d : ℕ) : ℝ) + 1 := by
  have below : (m : ℝ) ≤ d * (((m / d : ℕ) : ℝ) + 1) := by
    exact_mod_cast (Nat.lt_mul_div_succ m positive).le
  rw [div_le_iff₀ (by exact_mod_cast positive)]
  linarith

theorem logSeries_between {z : ℝ} (hz : 0 ≤ z) {bits zzLo zzHi : ℕ}
    (hzl : (zzLo : ℝ) ≤ z ^ 2 * 2 ^ bits) (hzh : z ^ 2 * 2 ^ bits ≤ zzHi) :
    ∀ (fuel n pLo pHi lo hi : ℕ), (pLo : ℝ) ≤ z ^ (2 * n + 1) * 2 ^ bits →
      z ^ (2 * n + 1) * 2 ^ bits ≤ pHi → (lo : ℝ) ≤ atanhSum z n * 2 ^ bits →
      atanhSum z n * 2 ^ bits ≤ hi →
      ((logSeries bits zzLo zzHi fuel n pLo pHi lo hi).1 : ℝ) ≤ atanhSum z (n + fuel) * 2 ^ bits ∧
        (atanhSum z (n + fuel) + z ^ (2 * (n + fuel) + 1)) * 2 ^ bits ≤
          (logSeries bits zzLo zzHi fuel n pLo pHi lo hi).2 := by
  intro fuel
  induction fuel with
  | zero =>
    intro n pLo pHi lo hi _ hph hl hh
    simp only [logSeries, Nat.add_zero, Nat.cast_add]
    exact ⟨hl, by linarith⟩
  | succ fuel ih =>
    intro n pLo pHi lo hi hpl hph hl hh
    have scale : (0 : ℝ) < 2 ^ bits := by positivity
    have odd : (0 : ℝ) < 2 * (n : ℝ) + 1 := by positivity
    have power : 0 ≤ z ^ (2 * n + 1) := by positivity
    rw [show n + (fuel + 1) = n + 1 + fuel by omega]
    unfold logSeries
    apply ih
    · rw [Nat.shiftRight_eq_div_pow]
      calc ((pLo * zzLo / 2 ^ bits : ℕ) : ℝ)
          ≤ ((pLo * zzLo : ℕ) : ℝ) / ((2 ^ bits : ℕ) : ℝ) := Nat.cast_div_le
        _ = (pLo : ℝ) * zzLo / 2 ^ bits := by push_cast; ring
        _ ≤ z ^ (2 * n + 1) * 2 ^ bits * (z ^ 2 * 2 ^ bits) / 2 ^ bits := by gcongr
        _ = z ^ (2 * (n + 1) + 1) * 2 ^ bits := by field_simp; ring
    · rw [Nat.shiftRight_eq_div_pow]
      have above := cast_div_le_succ (pHi * zzHi) (d := 2 ^ bits) (by positivity)
      push_cast at above ⊢
      calc z ^ (2 * (n + 1) + 1) * 2 ^ bits
          = z ^ (2 * n + 1) * 2 ^ bits * (z ^ 2 * 2 ^ bits) / 2 ^ bits := by
            field_simp; ring
        _ ≤ (pHi : ℝ) * zzHi / 2 ^ bits := by gcongr
        _ ≤ _ := above
    · rw [atanhSum_succ, add_mul]
      push_cast
      have floor : ((pLo / (2 * n + 1) : ℕ) : ℝ) ≤ (pLo : ℝ) / ((2 * n + 1 : ℕ) : ℝ) :=
        Nat.cast_div_le
      push_cast at floor
      have term : (pLo : ℝ) / (2 * n + 1) ≤ z ^ (2 * n + 1) / (2 * n + 1) * 2 ^ bits := by
        rw [div_mul_eq_mul_div]
        gcongr
      linarith
    · rw [atanhSum_succ, add_mul]
      have above := cast_div_le_succ pHi (d := 2 * n + 1) (by omega)
      push_cast at above ⊢
      have term : z ^ (2 * n + 1) / (2 * n + 1) * 2 ^ bits ≤ (pHi : ℝ) / (2 * n + 1) := by
        rw [div_mul_eq_mul_div]
        gcongr
      linarith

/-- The logarithm of `(den + num) / (den - num)` times `2 ^ bits` is between the two numbers of
`logRatio`. -/
theorem logRatio_between {bits num den : ℕ} (positive : 0 < den) (h : 3 * num ≤ den) :
    ((logRatio bits num den).1 : ℝ) ≤ Real.log (((den : ℝ) + num) / (den - num)) * 2 ^ bits ∧
      Real.log (((den : ℝ) + num) / (den - num)) * 2 ^ bits ≤ (logRatio bits num den).2 := by
  have den_pos : (0 : ℝ) < den := by exact_mod_cast positive
  have third : (3 : ℝ) * num ≤ den := by exact_mod_cast h
  have num_nonneg : (0 : ℝ) ≤ num := Nat.cast_nonneg num
  set z : ℝ := (num : ℝ) / den with hz
  have z0 : 0 ≤ z := by positivity
  have z1 : z ≤ 1 / 3 := by
    rw [hz, div_le_iff₀ den_pos]
    linarith
  have ratio : ((den : ℝ) + num) / (den - num) = (1 + z) / (1 - z) := by
    have apart : (den : ℝ) - num ≠ 0 := by linarith
    rw [hz]
    field_simp
  have scale : (0 : ℝ) < 2 ^ bits := by positivity
  set zLo := (num <<< bits) / den with hzLo
  have lower : (zLo : ℝ) ≤ z * 2 ^ bits := by
    rw [hzLo, Nat.shiftLeft_eq]
    calc ((num * 2 ^ bits / den : ℕ) : ℝ)
        ≤ ((num * 2 ^ bits : ℕ) : ℝ) / (den : ℝ) := Nat.cast_div_le
      _ = z * 2 ^ bits := by
        push_cast
        rw [hz]
        ring
  have upper : z * 2 ^ bits ≤ (zLo : ℝ) + 1 := by
    have above := cast_div_le_succ (num * 2 ^ bits) positive
    rw [hzLo, Nat.shiftLeft_eq]
    push_cast at above ⊢
    calc z * 2 ^ bits = (num : ℝ) * 2 ^ bits / den := by
          rw [hz]
          ring
      _ ≤ _ := above
  have squareLo : (((zLo * zLo) >>> bits : ℕ) : ℝ) ≤ z ^ 2 * 2 ^ bits := by
    rw [Nat.shiftRight_eq_div_pow]
    calc ((zLo * zLo / 2 ^ bits : ℕ) : ℝ)
        ≤ ((zLo * zLo : ℕ) : ℝ) / ((2 ^ bits : ℕ) : ℝ) := Nat.cast_div_le
      _ = (zLo : ℝ) * zLo / 2 ^ bits := by push_cast; ring
      _ ≤ z * 2 ^ bits * (z * 2 ^ bits) / 2 ^ bits := by gcongr
      _ = z ^ 2 * 2 ^ bits := by field_simp
  have squareHi : z ^ 2 * 2 ^ bits ≤ ((((zLo + 1) * (zLo + 1)) >>> bits + 1 : ℕ) : ℝ) := by
    rw [Nat.shiftRight_eq_div_pow]
    have above := cast_div_le_succ ((zLo + 1) * (zLo + 1)) (d := 2 ^ bits) (by positivity)
    push_cast at above ⊢
    calc z ^ 2 * 2 ^ bits = z * 2 ^ bits * (z * 2 ^ bits) / 2 ^ bits := by field_simp
      _ ≤ ((zLo : ℝ) + 1) * (zLo + 1) / 2 ^ bits := by gcongr
      _ ≤ _ := above
  have sums := logSeries_between z0 squareLo squareHi logTerms 0 zLo (zLo + 1) 0 0
    (by simpa using lower) (by simpa using upper) (by simp [atanhSum]) (by simp [atanhSum])
  have series := log_ratio_between z0 z1 (N := logTerms) (by decide)
  rw [zero_add] at sums
  have below := mul_le_mul_of_nonneg_right series.1 scale.le
  have above := mul_le_mul_of_nonneg_right series.2 scale.le
  rw [ratio]
  show ((2 * (logSeries bits ((zLo * zLo) >>> bits) (((zLo + 1) * (zLo + 1)) >>> bits + 1)
      logTerms 0 zLo (zLo + 1) 0 0).1 : ℕ) : ℝ) ≤ _ ∧
    _ ≤ ((2 * (logSeries bits ((zLo * zLo) >>> bits) (((zLo + 1) * (zLo + 1)) >>> bits + 1)
      logTerms 0 zLo (zLo + 1) 0 0).2 : ℕ) : ℝ)
  push_cast
  constructor
  · linarith [sums.1]
  · linarith [sums.2]

/-- Natural numbers either side of the logarithm of `n` at `bits` places less `guard`, from
those either side of the logarithm of 2 at `bits` places. -/
def logNatAt (bits guard : ℕ) (two : ℕ × ℕ) (n : ℕ) : NatBounds :=
  let k := n.log2
  let a := logRatio bits (n - 2 ^ k) (n + 2 ^ k)
  ((k * two.1 + a.1) >>> guard, (k * two.2 + a.2) >>> guard + 1)

theorem logNatAt_between {bits guard places : ℕ} (hbits : bits = places + guard) {two : ℕ × ℕ}
    (htwo : (two.1 : ℝ) ≤ Real.log 2 * 2 ^ bits ∧ Real.log 2 * 2 ^ bits ≤ two.2) {n : ℕ}
    (hn : 0 < n) :
    ((logNatAt bits guard two n).1 : ℝ) / 2 ^ places ≤ Real.log n ∧
      Real.log n ≤ ((logNatAt bits guard two n).2 : ℝ) / 2 ^ places := by
  set k := n.log2 with hk
  have least : 2 ^ k ≤ n := Nat.log2_self_le hn.ne'
  have most : n < 2 ^ (k + 1) := Nat.lt_log2_self
  have double : 2 ^ (k + 1) = 2 * 2 ^ k := by ring
  have ratio := logRatio_between (bits := bits) (num := n - 2 ^ k) (den := n + 2 ^ k)
    (by omega) (by omega)
  have n_pos : (0 : ℝ) < n := by exact_mod_cast hn
  have power : (0 : ℝ) < 2 ^ k := by positivity
  have value : (((n + 2 ^ k : ℕ) : ℝ) + ((n - 2 ^ k : ℕ) : ℝ)) /
      (((n + 2 ^ k : ℕ) : ℝ) - ((n - 2 ^ k : ℕ) : ℝ)) = (n : ℝ) / 2 ^ k := by
    rw [Nat.cast_sub least]
    push_cast
    field_simp
    ring
  rw [value, Real.log_div n_pos.ne' power.ne', Real.log_pow] at ratio
  have places_pos : (0 : ℝ) < 2 ^ places := by positivity
  have guard_pos : (0 : ℝ) < 2 ^ guard := by positivity
  have split : (2 : ℝ) ^ bits = 2 ^ places * 2 ^ guard := by rw [hbits, pow_add]
  have count : (0 : ℝ) ≤ k := Nat.cast_nonneg k
  show (((k * two.1 + (logRatio bits (n - 2 ^ k) (n + 2 ^ k)).1) >>> guard : ℕ) : ℝ) /
      2 ^ places ≤ _ ∧
    _ ≤ (((k * two.2 + (logRatio bits (n - 2 ^ k) (n + 2 ^ k)).2) >>> guard + 1 : ℕ) : ℝ) /
      2 ^ places
  constructor
  · rw [div_le_iff₀ places_pos, Nat.shiftRight_eq_div_pow]
    have floor : (((k * two.1 + (logRatio bits (n - 2 ^ k) (n + 2 ^ k)).1) / 2 ^ guard : ℕ) : ℝ) ≤
        ((k * two.1 + (logRatio bits (n - 2 ^ k) (n + 2 ^ k)).1 : ℕ) : ℝ) /
          ((2 ^ guard : ℕ) : ℝ) := Nat.cast_div_le
    push_cast at floor
    rw [le_div_iff₀ guard_pos] at floor
    have twos := mul_le_mul_of_nonneg_left htwo.1 count
    have whole : Real.log n * 2 ^ bits = Real.log n * 2 ^ places * 2 ^ guard := by
      rw [split]
      ring
    exact le_of_mul_le_mul_right (by linarith [ratio.1]) guard_pos
  · rw [le_div_iff₀ places_pos, Nat.shiftRight_eq_div_pow]
    have above := cast_div_le_succ (k * two.2 + (logRatio bits (n - 2 ^ k) (n + 2 ^ k)).2)
      (d := 2 ^ guard) (by positivity)
    push_cast at above ⊢
    rw [div_le_iff₀ guard_pos] at above
    have twos := mul_le_mul_of_nonneg_left htwo.2 count
    have whole : Real.log n * 2 ^ bits = Real.log n * 2 ^ places * 2 ^ guard := by
      rw [split]
      ring
    exact le_of_mul_le_mul_right (by linarith [ratio.2]) guard_pos

/-- The logarithm of 2 times `2 ^ bits` is between the two numbers of `logRatio` at 1 and 3. -/
theorem logRatio_two (bits : ℕ) :
    ((logRatio bits 1 3).1 : ℝ) ≤ Real.log 2 * 2 ^ bits ∧
      Real.log 2 * 2 ^ bits ≤ (logRatio bits 1 3).2 := by
  have ratio := logRatio_between (bits := bits) (num := 1) (den := 3) (by norm_num) (by norm_num)
  have value : (((3 : ℕ) : ℝ) + ((1 : ℕ) : ℝ)) / (((3 : ℕ) : ℝ) - ((1 : ℕ) : ℝ)) = 2 := by
    norm_num
  rwa [value] at ratio

/-- Natural numbers either side of the logarithm of 2 at `logBits` places. -/
def logTwo : ℕ × ℕ :=
  (64834287315178180552684710774195107301538361559402,
    64834287315178180552684710774195107301538361559632)

theorem logTwo_eq : logTwo = logRatio logBits 1 3 := by decide +kernel

/-- Natural numbers either side of the logarithm of a natural number above 0, at the scale. -/
def logNat (n : ℕ) : NatBounds := logNatAt logBits logGuardBits logTwo n

/-- The logarithm of a natural number above 0 is between the two numbers of `logNat` over the
scale. -/
theorem logNat_between {n : ℕ} (hn : 0 < n) :
    ((logNat n).1 : ℝ) / 2 ^ fixedBits ≤ Real.log n ∧
      Real.log n ≤ ((logNat n).2 : ℝ) / 2 ^ fixedBits :=
  logNatAt_between rfl (logTwo_eq ▸ logRatio_two logBits) hn

/-- Integers either side of the logarithm of a rational above 0, at the scale: the bounds of its
numerator less those of its denominator. -/
def logRat (q : ℚ) : FixedBounds := NatBounds.difference (logNat q.num.toNat) (logNat q.den)

theorem fixed_logRat {q : ℚ} (hq : 0 < q) : Fixed (Real.log q) (logRat q) := by
  have num_pos : 0 < q.num := Rat.num_pos.mpr hq
  have natural : 0 < q.num.toNat := by omega
  have numerator : ((q.num.toNat : ℕ) : ℝ) = (q.num : ℝ) := by
    have : ((q.num.toNat : ℕ) : ℤ) = q.num := Int.toNat_of_nonneg num_pos.le
    exact_mod_cast this
  have value : Real.log q = Real.log (q.num.toNat : ℝ) - Real.log (q.den : ℝ) := by
    rw [numerator, ← Real.log_div (by exact_mod_cast num_pos.ne')
      (by exact_mod_cast q.den_pos.ne'), ← Rat.cast_def]
  rw [value]
  have top := logNat_between natural
  have bottom := logNat_between q.den_pos
  have both := difference_of_scaled fixedBits top.1 top.2 bottom.1 bottom.2
  unfold logRat NatBounds.difference
  exact fixed_of both.1 both.2

/-- Integers either side of the logarithm of a number between two rationals above 0, at the
scale. -/
def FixedBounds.logarithm (a : ℚ × ℚ) : FixedBounds := ((logRat a.1).1, (logRat a.2).2)

theorem fixed_logarithm {x : ℝ} {a : ℚ × ℚ} (hx : Between x a) (positive : 0 < a.1) :
    Fixed (Real.log x) (FixedBounds.logarithm a) := by
  have lower : (0 : ℝ) < a.1 := by exact_mod_cast positive
  have upper : (0 : ℚ) < a.2 := by
    have := lt_of_lt_of_le lower (le_trans hx.1 hx.2)
    exact_mod_cast this
  have hx0 : 0 < x := lt_of_lt_of_le lower hx.1
  have below := fixed_lower (fixed_logRat positive)
  have above := fixed_upper (fixed_logRat upper)
  unfold FixedBounds.logarithm
  exact fixed_of (le_trans below (Real.log_le_log lower hx.1))
    (le_trans (Real.log_le_log hx0 hx.2) above)

end XtractSpec
