/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Fourier
import XtractSpec.Peaks
import XtractSpec.Pitch

/-!
# The fundamental frequency of a series, with a spectral fallback

The definition in `src/features.json` of `failsafe_f0`: the value of `f0`
where `f0` has a result, and otherwise the lowest frequency among the peaks
of the magnitudes of the spectrum. A bin `k` is a peak when it has a bin on
either side, its magnitude is above the magnitudes of both and is at least
1/10 of the largest magnitude after bin 0; its frequency is the sample rate
over the count of the values, times `k` and the offset of the vertex of the
parabola through the three magnitudes. The definition is zero where neither
gives a result, where the library gives no result. Where `f0` has no result,
the library refuses a count of values that is not a power of two of at least
2, and the definition here takes the spectrum of any count: it is the
feature's on the counts the library accepts.

A theorem about a record of the spectral path places the real and the
imaginary part of each bin by the tables of `Fourier.lean`, each magnitude
between two rationals whose squares are on either side of the bounds of its
square, and decides each comparison that makes a bin a peak or not by those
bounds; the kernel carries the bounds through the vertex of each peak and the
least of their frequencies. The library compares rounded magnitudes, with
1/10 of the largest by way of the double nearest 0.01, and the generator of
the reference values asserts that every comparison of a record is decided
by the bound it carries through the library's operations, on the side the
definition takes. It asserts the same of the comparisons of `f0`, which
has no result on that record.
-/

namespace XtractSpec

section Ordered

variable {α : Type*} [Field α] [LinearOrder α]

/-- The bins that are peaks of the magnitudes: each has a bin on either side, its magnitude is
at least 1/10 of the largest after bin 0 and above the magnitudes of both. -/
def magnitudePeaks (magnitudes : List α) : List ℕ :=
  (List.range magnitudes.length).filter fun k =>
    decide (IsPeakAt magnitudes (peakLimit magnitudes 10) k)

/-- The frequency of the vertex of the parabola through the magnitude of bin `k` and of the bins
either side of it, with the bins `spacing` apart. -/
def vertexFrequency (magnitudes : List α) (spacing : α) (k : ℕ) : α :=
  spacing * ((k : α) +
    vertexOffset (magnitudes.getD (k - 1) 0) (magnitudes.getD k 0) (magnitudes.getD (k + 1) 0))

/-- The least value of `f` at the indices given, or zero for none. -/
def lowestOf (f : ℕ → α) : List ℕ → α
  | [] => 0
  | k :: rest => rest.foldl (fun lowest j => min lowest (f j)) (f k)

/-- The lowest frequency of a peak of the magnitudes, or zero where there is no peak. -/
def lowestPeakFrequency (magnitudes : List α) (spacing : α) : α :=
  lowestOf (vertexFrequency magnitudes spacing) (magnitudePeaks magnitudes)

end Ordered

/-- The magnitude of each bin below half the count of the values. -/
noncomputable def binMagnitudes (xs : List ℝ) : List ℝ :=
  (List.range (xs.length / 2)).map fun m => Real.sqrt (binReal xs m ^ 2 + binImaginary xs m ^ 2)

/-- The frequency of `f0` where it has a result, and otherwise the lowest frequency of a peak of
the magnitudes of the spectrum. -/
noncomputable def failsafeF0 (xs : List ℝ) (sampleRate : ℝ) : ℝ :=
  if (firstLagBelow (clipped (largestMagnitude xs) xs)).isSome then f0 xs sampleRate
  else lowestPeakFrequency (binMagnitudes xs) (sampleRate / xs.length)

/-! ## The level law -/

theorem magnitudePeaks_scale (magnitudes : List ℝ) {level : ℝ} (h : 0 < level) :
    magnitudePeaks (magnitudes.map (level * ·)) = magnitudePeaks magnitudes := by
  unfold magnitudePeaks
  rw [List.length_map]
  apply List.filter_congr
  intro k _
  rw [peakLimit_scale magnitudes 10 h]
  unfold IsPeakAt
  simp only [getD_scale, mul_le_mul_iff_of_pos_left h, mul_lt_mul_iff_of_pos_left h,
    List.length_map]

theorem vertexFrequency_scale (magnitudes : List ℝ) (spacing : ℝ) {level : ℝ} (h : 0 < level)
    (k : ℕ) :
    vertexFrequency (magnitudes.map (level * ·)) spacing k = vertexFrequency magnitudes spacing k := by
  unfold vertexFrequency vertexOffset
  simp only [getD_scale]
  rw [show level * magnitudes.getD (k - 1) 0 - level * magnitudes.getD (k + 1) 0 =
      level * (magnitudes.getD (k - 1) 0 - magnitudes.getD (k + 1) 0) by ring,
    show level * magnitudes.getD (k - 1) 0 - 2 * (level * magnitudes.getD k 0) +
        level * magnitudes.getD (k + 1) 0 =
      level * (magnitudes.getD (k - 1) 0 - 2 * magnitudes.getD k 0 + magnitudes.getD (k + 1) 0) by
      ring,
    mul_div_mul_left _ _ h.ne']

theorem lowestOf_congr {f g : ℕ → ℝ} (same : ∀ k, f k = g k) (ks : List ℕ) :
    lowestOf f ks = lowestOf g ks := by
  rw [show f = g from funext same]

theorem lowestPeakFrequency_scale (magnitudes : List ℝ) (spacing : ℝ) {level : ℝ}
    (h : 0 < level) :
    lowestPeakFrequency (magnitudes.map (level * ·)) spacing =
      lowestPeakFrequency magnitudes spacing := by
  unfold lowestPeakFrequency
  rw [magnitudePeaks_scale _ h]
  exact lowestOf_congr (vertexFrequency_scale magnitudes spacing h) _

theorem binMagnitudes_scale (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    binMagnitudes (xs.map (level * ·)) = (binMagnitudes xs).map (level * ·) := by
  unfold binMagnitudes
  rw [List.length_map, List.map_map]
  apply List.map_congr_left
  intro m _
  simp only [Function.comp_apply, binReal_scale, binImaginary_scale]
  rw [show (level * binReal xs m) ^ 2 + (level * binImaginary xs m) ^ 2 =
      level ^ 2 * (binReal xs m ^ 2 + binImaginary xs m ^ 2) by ring,
    Real.sqrt_mul (sq_nonneg level), Real.sqrt_sq h.le]

/-- `level`: unit. -/
theorem failsafeF0_level (xs : List ℝ) (sampleRate : ℝ) {level : ℝ} (h : 0 < level) :
    failsafeF0 (xs.map (level * ·)) sampleRate = failsafeF0 xs sampleRate := by
  unfold failsafeF0
  rw [largestMagnitude_scale xs h, clipped_scale _ xs h, firstLagBelow_scale _ h, f0_scale xs _ h,
    binMagnitudes_scale xs h, lowestPeakFrequency_scale _ _ h, List.length_map]

/-! ## The path of `f0` at a series of rationals -/

/-- Where `f0` has a result at a series of rationals whose largest magnitude is given, the value
is the rational that the definition of `f0` gives. -/
theorem failsafeF0_of_f0 {qs : List ℚ} {c : ℚ} (sampleRate : ℚ) (hmem : c ∈ qs.map fun q => |q|)
    (hub : ∀ q ∈ qs, |q| ≤ c) (found : (firstLagBelow (clipped c qs)).isSome) :
    failsafeF0 (qs.map (↑) : List ℝ) (sampleRate : ℝ) =
      ((periodFrequency (clipped c qs) sampleRate : ℚ) : ℝ) := by
  unfold failsafeF0
  rw [largestMagnitude_eq_of_rat hmem hub, clipped_cast, firstLagBelow_cast]
  simp only [found, ↓reduceIte]
  exact f0_eq_of_rat sampleRate hmem hub

/-! ## Bounds of the spectral path -/

/-- The bounds of the largest of a list of values from the bounds of each: the largest of the
lower bounds and the largest of the upper ones. -/
def highestBounds (bounds : List (ℚ × ℚ)) : ℚ × ℚ :=
  (highestValue (bounds.map Prod.fst), highestValue (bounds.map Prod.snd))

theorem between_foldl_max {xs : List ℝ} {bounds : List (ℚ × ℚ)}
    (h : List.Forall₂ Between xs bounds) {x : ℝ} {b : ℚ × ℚ} (hx : Between x b) :
    Between (xs.foldl max x) ((bounds.map Prod.fst).foldl max b.1, (bounds.map Prod.snd).foldl max b.2) := by
  induction h generalizing x b with
  | nil => exact hx
  | cons head _ ih =>
    apply ih (b := (max b.1 _, max b.2 _))
    constructor
    · rw [Rat.cast_max]
      exact max_le_max hx.1 head.1
    · rw [Rat.cast_max]
      exact max_le_max hx.2 head.2

theorem between_highestValue {xs : List ℝ} {bounds : List (ℚ × ℚ)}
    (h : List.Forall₂ Between xs bounds) : Between (highestValue xs) (highestBounds bounds) := by
  cases h with
  | nil => exact ⟨by simp [highestValue, highestBounds], by simp [highestValue, highestBounds]⟩
  | cons head rest => exact between_foldl_max rest head

/-- The bounds of the limit of a peak: 1/10 of the larger of 0 and the largest magnitude after
bin 0. -/
def limitBounds (bounds : List (ℚ × ℚ)) : ℚ × ℚ :=
  (10 / 100 * max 0 (highestBounds (bounds.drop 1)).1, 10 / 100 * max 0 (highestBounds (bounds.drop 1)).2)

theorem between_peakLimit {magnitudes : List ℝ} {bounds : List (ℚ × ℚ)}
    (h : List.Forall₂ Between magnitudes bounds) :
    Between (peakLimit magnitudes 10) (limitBounds bounds) := by
  have highest := between_highestValue (List.forall₂_drop 1 h)
  unfold peakLimit limitBounds
  constructor
  · push_cast
    exact mul_le_mul_of_nonneg_left (max_le_max le_rfl highest.1) (by norm_num)
  · push_cast
    exact mul_le_mul_of_nonneg_left (max_le_max le_rfl highest.2) (by norm_num)

theorem between_getD {xs : List ℝ} {bounds : List (ℚ × ℚ)} (h : List.Forall₂ Between xs bounds)
    (k : ℕ) : Between (xs.getD k 0) (bounds.getD k (0, 0)) := by
  induction h generalizing k with
  | nil => exact ⟨by simp, by simp⟩
  | cons head _ ih =>
    cases k with
    | zero => simpa using head
    | succ k => simpa using ih k

/-- The bin `k` is a peak whatever the magnitudes between their bounds. -/
def SurelyPeak (bounds : List (ℚ × ℚ)) (k : ℕ) : Prop :=
  1 ≤ k ∧ k + 1 < bounds.length ∧ (limitBounds bounds).2 ≤ (bounds.getD k (0, 0)).1 ∧
    (bounds.getD (k - 1) (0, 0)).2 < (bounds.getD k (0, 0)).1 ∧
    (bounds.getD (k + 1) (0, 0)).2 < (bounds.getD k (0, 0)).1

instance (bounds : List (ℚ × ℚ)) (k : ℕ) : Decidable (SurelyPeak bounds k) := by
  unfold SurelyPeak
  infer_instance

/-- The bin `k` is no peak whatever the magnitudes between their bounds. -/
def SurelyNoPeak (bounds : List (ℚ × ℚ)) (k : ℕ) : Prop :=
  ¬(1 ≤ k ∧ k + 1 < bounds.length) ∨ (bounds.getD k (0, 0)).2 < (limitBounds bounds).1 ∨
    (bounds.getD k (0, 0)).2 ≤ (bounds.getD (k - 1) (0, 0)).1 ∨
    (bounds.getD k (0, 0)).2 ≤ (bounds.getD (k + 1) (0, 0)).1

/-- The bounds of the bins below the count decide of each whether it is a peak. -/
def PeaksDecided (bounds : List (ℚ × ℚ)) : Prop :=
  ∀ k ∈ List.range bounds.length, SurelyPeak bounds k ∨ SurelyNoPeak bounds k

instance (bounds : List (ℚ × ℚ)) : Decidable (PeaksDecided bounds) := by
  unfold PeaksDecided SurelyNoPeak
  infer_instance

/-- The peaks that the bounds decide. -/
def boundPeaks (bounds : List (ℚ × ℚ)) : List ℕ :=
  (List.range bounds.length).filter fun k => decide (SurelyPeak bounds k)

theorem magnitudePeaks_eq {magnitudes : List ℝ} {bounds : List (ℚ × ℚ)}
    (h : List.Forall₂ Between magnitudes bounds) (decided : PeaksDecided bounds) :
    magnitudePeaks magnitudes = boundPeaks bounds := by
  have lengths := h.length_eq
  have limit := between_peakLimit h
  unfold magnitudePeaks boundPeaks
  rw [lengths]
  apply List.filter_congr
  intro k hk
  have here := between_getD h k
  have below := between_getD h (k - 1)
  have above := between_getD h (k + 1)
  rcases decided k hk with sure | none
  · obtain ⟨h1, h2, h3, h4, h5⟩ := sure
    have peak : IsPeakAt magnitudes (peakLimit magnitudes 10) k := by
      refine ⟨h1, by omega, ?_, ?_, ?_⟩
      · exact le_trans limit.2 (le_trans (by exact_mod_cast h3) here.1)
      · exact lt_of_le_of_lt below.2 (lt_of_lt_of_le (by exact_mod_cast h4) here.1)
      · exact lt_of_le_of_lt above.2 (lt_of_lt_of_le (by exact_mod_cast h5) here.1)
    have sure' : SurelyPeak bounds k := ⟨h1, h2, h3, h4, h5⟩
    simp only [decide_eq_true peak, decide_eq_true sure']
  · have nopeak : ¬IsPeakAt magnitudes (peakLimit magnitudes 10) k := by
      rintro ⟨h1, h2, h3, h4, h5⟩
      rcases none with n | n | n | n
      · exact n ⟨h1, by omega⟩
      · have : (bounds.getD k (0, 0)).2 < (limitBounds bounds).1 := n
        have cast : ((bounds.getD k (0, 0)).2 : ℝ) < (limitBounds bounds).1 := by exact_mod_cast this
        linarith [here.2, limit.1]
      · have cast : ((bounds.getD k (0, 0)).2 : ℝ) ≤ (bounds.getD (k - 1) (0, 0)).1 := by
          exact_mod_cast n
        linarith [here.2, below.1]
      · have cast : ((bounds.getD k (0, 0)).2 : ℝ) ≤ (bounds.getD (k + 1) (0, 0)).1 := by
          exact_mod_cast n
        linarith [here.2, above.1]
    have unsure : ¬SurelyPeak bounds k := by
      rintro ⟨h1, h2, h3, h4, h5⟩
      apply nopeak
      refine ⟨h1, by omega, ?_, ?_, ?_⟩
      · exact le_trans limit.2 (le_trans (by exact_mod_cast h3) here.1)
      · exact lt_of_le_of_lt below.2 (lt_of_lt_of_le (by exact_mod_cast h4) here.1)
      · exact lt_of_le_of_lt above.2 (lt_of_lt_of_le (by exact_mod_cast h5) here.1)
    simp only [decide_eq_false nopeak, decide_eq_false unsure]

/-- The bounds of the second difference of the magnitudes at bin `k`, which is below zero at a
peak. -/
def curvatureBounds (bounds : List (ℚ × ℚ)) (k : ℕ) : ℚ × ℚ :=
  Bounds.add (Bounds.sub (bounds.getD (k - 1) (0, 0))
    (Bounds.mul (Bounds.exactly 2) (bounds.getD k (0, 0)))) (bounds.getD (k + 1) (0, 0))

/-- The bounds of the frequency of the vertex at bin `k`, between which the frequency is where
the upper bound of the second difference at `k` is below zero. -/
def vertexFrequencyBounds (bounds : List (ℚ × ℚ)) (spacing : ℚ) (k : ℕ) : ℚ × ℚ :=
  Bounds.mul (Bounds.exactly spacing) (Bounds.add (Bounds.exactly k)
    (Bounds.mul (Bounds.exactly (1 / 2))
      (Bounds.div (Bounds.sub (bounds.getD (k + 1) (0, 0)) (bounds.getD (k - 1) (0, 0)))
        (Bounds.neg (curvatureBounds bounds k)))))

/-- At a bin that is surely a peak, the upper bound of the second difference is below zero,
where each magnitude is between its bounds. -/
theorem curvature_below_of_surelyPeak {magnitudes : List ℝ} {bounds : List (ℚ × ℚ)}
    (h : List.Forall₂ Between magnitudes bounds) {k : ℕ} (sure : SurelyPeak bounds k) :
    (curvatureBounds bounds k).2 < 0 := by
  obtain ⟨_, _, _, below, above⟩ := sure
  have here := between_getD h k
  have ordered : (bounds.getD k (0, 0)).1 ≤ (bounds.getD k (0, 0)).2 := by
    have real := le_trans here.1 here.2
    exact_mod_cast real
  have twice : (Bounds.mul (Bounds.exactly 2) (bounds.getD k (0, 0))).1 =
      2 * (bounds.getD k (0, 0)).1 := by
    simp only [Bounds.mul, Bounds.exactly, min_self]
    exact min_eq_left (by linarith)
  unfold curvatureBounds
  simp only [Bounds.add, Bounds.sub] at twice ⊢
  rw [twice]
  linarith

theorem between_vertexFrequency {magnitudes : List ℝ} {bounds : List (ℚ × ℚ)}
    (h : List.Forall₂ Between magnitudes bounds) (spacing : ℚ) {k : ℕ}
    (down : (curvatureBounds bounds k).2 < 0) :
    Between (vertexFrequency magnitudes (spacing : ℝ) k) (vertexFrequencyBounds bounds spacing k) := by
  have below := between_getD h (k - 1)
  have here := between_getD h k
  have above := between_getD h (k + 1)
  have two : Between (2 : ℝ) (Bounds.exactly 2) := by
    have exact := between_exactly (2 : ℚ)
    push_cast at exact
    exact exact
  have half : Between (1 / 2 : ℝ) (Bounds.exactly (1 / 2)) := by
    have exact := between_exactly (1 / 2 : ℚ)
    push_cast at exact
    exact exact
  have lag : Between (k : ℝ) (Bounds.exactly (k : ℚ)) := by
    have exact := between_exactly (k : ℚ)
    push_cast at exact
    exact exact
  have curvature : Between (magnitudes.getD (k - 1) 0 - 2 * magnitudes.getD k 0 +
      magnitudes.getD (k + 1) 0) (curvatureBounds bounds k) :=
    between_add (between_sub below (between_mul two here)) above
  have positive : 0 < (Bounds.neg (curvatureBounds bounds k)).1 := by
    show 0 < -(curvatureBounds bounds k).2
    linarith
  have quotient := between_div (between_sub above below) (between_neg curvature) positive
  have flipped : (magnitudes.getD (k - 1) 0 - magnitudes.getD (k + 1) 0) /
      (magnitudes.getD (k - 1) 0 - 2 * magnitudes.getD k 0 + magnitudes.getD (k + 1) 0) =
      (magnitudes.getD (k + 1) 0 - magnitudes.getD (k - 1) 0) /
        -(magnitudes.getD (k - 1) 0 - 2 * magnitudes.getD k 0 + magnitudes.getD (k + 1) 0) := by
    rw [div_neg, ← neg_div, neg_sub]
  unfold vertexFrequency vertexOffset vertexFrequencyBounds
  rw [flipped]
  exact between_mul (between_exactly spacing) (between_add lag (between_mul half quotient))

theorem between_foldl_min {f : ℕ → ℝ} {g : ℕ → ℚ × ℚ} (ks : List ℕ)
    (h : ∀ k ∈ ks, Between (f k) (g k)) {x : ℝ} {lo hi : ℚ} (hx : Between x (lo, hi)) :
    Between (ks.foldl (fun lowest j => min lowest (f j)) x)
      (ks.foldl (fun lowest j => min lowest (g j).1) lo,
        ks.foldl (fun lowest j => min lowest (g j).2) hi) := by
  induction ks generalizing x lo hi with
  | nil => exact hx
  | cons k rest ih =>
    have hk := h k List.mem_cons_self
    refine ih (fun j hj => h j (List.mem_cons_of_mem k hj)) ?_
    constructor
    · rw [Rat.cast_min]
      exact min_le_min hx.1 hk.1
    · rw [Rat.cast_min]
      exact min_le_min hx.2 hk.2

theorem between_lowestOf {f : ℕ → ℝ} {g : ℕ → ℚ × ℚ} (ks : List ℕ)
    (h : ∀ k ∈ ks, Between (f k) (g k)) :
    Between (lowestOf f ks) (lowestOf (fun k => (g k).1) ks, lowestOf (fun k => (g k).2) ks) := by
  cases ks with
  | nil => exact ⟨by simp [lowestOf], by simp [lowestOf]⟩
  | cons k rest =>
    exact between_foldl_min rest (fun j hj => h j (List.mem_cons_of_mem k hj)) (h k List.mem_cons_self)

/-- The bounds of the lowest frequency of a peak that the bounds decide. -/
def lowestPeakBounds (bounds : List (ℚ × ℚ)) (spacing : ℚ) : ℚ × ℚ :=
  (lowestOf (fun k => (vertexFrequencyBounds bounds spacing k).1) (boundPeaks bounds),
    lowestOf (fun k => (vertexFrequencyBounds bounds spacing k).2) (boundPeaks bounds))

theorem between_lowestPeakFrequency {magnitudes : List ℝ} {bounds : List (ℚ × ℚ)}
    (h : List.Forall₂ Between magnitudes bounds) (spacing : ℚ) (decided : PeaksDecided bounds) :
    Between (lowestPeakFrequency magnitudes (spacing : ℝ)) (lowestPeakBounds bounds spacing) := by
  unfold lowestPeakFrequency lowestPeakBounds
  rw [magnitudePeaks_eq h decided]
  exact between_lowestOf _ fun k hk => between_vertexFrequency h spacing
    (curvature_below_of_surelyPeak h (of_decide_eq_true (List.mem_filter.mp hk).2))

/-! ## The magnitudes of a spectrum of rationals -/

/-- The bounds of the square of the magnitude of each bin below half the count, from the tables
of the cosines and the sines. -/
def powerBounds (qs : List ℚ) (cosines sines : List (ℚ × ℚ)) : List (ℚ × ℚ) :=
  (List.range (qs.length / 2)).map fun m =>
    Bounds.add
      (Bounds.mul (Bounds.mul (turnSumBounds qs cosines m) (Bounds.exactly (1 / qs.length)))
        (Bounds.mul (turnSumBounds qs cosines m) (Bounds.exactly (1 / qs.length))))
      (Bounds.mul (Bounds.neg (Bounds.mul (turnSumBounds qs sines m) (Bounds.exactly (1 / qs.length))))
        (Bounds.neg (Bounds.mul (turnSumBounds qs sines m) (Bounds.exactly (1 / qs.length)))))

/-- Two rationals at or above zero whose squares are on either side of the bounds of a square,
the lower one being zero or its square at most the lower bound. -/
def RootBounds (square root : ℚ × ℚ) : Prop :=
  0 ≤ root.1 ∧ (root.1 = 0 ∨ root.1 ^ 2 ≤ square.1) ∧ 0 ≤ root.2 ∧ square.2 ≤ root.2 ^ 2

/-- The bounds of each magnitude, as roots of the bounds of its square. -/
def RootsOf (squares roots : List (ℚ × ℚ)) : Prop :=
  squares.length = roots.length ∧ ∀ pair ∈ squares.zip roots, RootBounds pair.1 pair.2

instance (squares roots : List (ℚ × ℚ)) : Decidable (RootsOf squares roots) := by
  unfold RootsOf RootBounds
  infer_instance

theorem between_sqrt {x : ℝ} {square root : ℚ × ℚ} (hx : Between x square)
    (hr : RootBounds square root) : Between (Real.sqrt x) root := by
  obtain ⟨h0, hlow, h2, hhigh⟩ := hr
  constructor
  · rcases hlow with zero | low
    · rw [zero]
      simp
    · apply Real.le_sqrt_of_sq_le
      exact le_trans (by exact_mod_cast low) hx.1
  · rw [Real.sqrt_le_left (by exact_mod_cast h2)]
    exact le_trans hx.2 (by exact_mod_cast hhigh)

theorem forall₂_sqrt {xs : List ℝ} {squares roots : List (ℚ × ℚ)}
    (h : List.Forall₂ Between xs squares) (hr : RootsOf squares roots) :
    List.Forall₂ Between (xs.map Real.sqrt) roots := by
  obtain ⟨lengths, each⟩ := hr
  induction h generalizing roots with
  | nil =>
    cases roots with
    | nil => exact .nil
    | cons => simp at lengths
  | @cons x b xs' bs' head rest ih =>
    cases roots with
    | nil => simp at lengths
    | cons r rs =>
      simp only [List.map_cons]
      have first : (b, r) ∈ (b :: bs').zip (r :: rs) := by
        rw [List.zip_cons_cons]
        exact List.mem_cons_self
      refine .cons (between_sqrt head (each (b, r) first)) (ih (by simpa using lengths) ?_)
      intro pair hp
      apply each pair
      rw [List.zip_cons_cons]
      exact List.mem_cons_of_mem _ hp

theorem between_binMagnitudes {qs : List ℚ} {cosines sines roots : List (ℚ × ℚ)}
    (hcos : List.Forall₂
      (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * k / qs.length)) b)
      (List.range qs.length) cosines)
    (hsin : List.Forall₂
      (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.sin (2 * Real.pi * k / qs.length)) b)
      (List.range qs.length) sines)
    (hroots : RootsOf (powerBounds qs cosines sines) roots) :
    List.Forall₂ Between (binMagnitudes (qs.map (↑) : List ℝ)) roots := by
  have squares : List.Forall₂ Between
      ((List.range (qs.length / 2)).map fun m =>
        binReal (qs.map (↑) : List ℝ) m ^ 2 + binImaginary (qs.map (↑) : List ℝ) m ^ 2)
      (powerBounds qs cosines sines) := by
    unfold powerBounds
    rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
    intro m _
    rw [sq, sq]
    exact between_add (between_mul (between_binReal hcos m) (between_binReal hcos m))
      (between_mul (between_binImaginary hsin m) (between_binImaginary hsin m))
  have mapped : binMagnitudes (qs.map (↑) : List ℝ) =
      ((List.range (qs.length / 2)).map fun m =>
        binReal (qs.map (↑) : List ℝ) m ^ 2 + binImaginary (qs.map (↑) : List ℝ) m ^ 2).map
        Real.sqrt := by
    unfold binMagnitudes
    rw [List.length_map, List.map_map]
    rfl
  rw [mapped]
  exact forall₂_sqrt squares hroots

/-- Where `f0` has no result at a series of rationals whose largest magnitude is given, and the
bounds of the magnitudes decide the peaks, the value is within the bounds of the lowest frequency
of a peak. -/
theorem failsafeF0_spectral_within {qs : List ℚ} {c sampleRate d ε : ℚ} {count : ℕ}
    {cosines sines roots : List (ℚ × ℚ)}
    (hmem : c ∈ qs.map fun q => |q|) (hub : ∀ q ∈ qs, |q| ≤ c)
    (missing : firstLagBelow (clipped c qs) = none) (hcount : qs.length = count)
    (hcos : List.Forall₂
      (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.cos (2 * Real.pi * k / count)) b)
      (List.range count) cosines)
    (hsin : List.Forall₂
      (fun (k : ℕ) (b : ℚ × ℚ) => Between (Real.sin (2 * Real.pi * k / count)) b)
      (List.range count) sines)
    (hroots : RootsOf (powerBounds qs cosines sines) roots) (decided : PeaksDecided roots)
    (hd : d - ε ≤ (lowestPeakBounds roots (sampleRate / count)).1 ∧
      (lowestPeakBounds roots (sampleRate / count)).2 ≤ d + ε) :
    |failsafeF0 (qs.map (↑) : List ℝ) (sampleRate : ℝ) - (d : ℝ)| ≤ (ε : ℝ) := by
  subst hcount
  have magnitudes := between_binMagnitudes hcos hsin hroots
  unfold failsafeF0
  rw [largestMagnitude_eq_of_rat hmem hub, clipped_cast, firstLagBelow_cast, missing]
  simp only [Option.isSome_none, Bool.false_eq_true, ↓reduceIte, List.length_map]
  have spacing : (sampleRate : ℝ) / (qs.length : ℝ) = ((sampleRate / qs.length : ℚ) : ℝ) := by
    push_cast
    rfl
  rw [spacing]
  exact within_of_bounds (between_lowestPeakFrequency magnitudes _ decided) hd

end XtractSpec
