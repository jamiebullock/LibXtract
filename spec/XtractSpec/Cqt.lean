/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import XtractSpec.Certificate
import XtractSpec.Filterbank
import XtractSpec.Fourier
import XtractSpec.Interval
import XtractSpec.SpectralMoments
import XtractSpec.Trigonometry

/-!
# The constant-Q transform

The definition in `src/features.json` of `cqt`: for each band, the magnitude
of the sum over the bins of a complex spectrum of each bin times the conjugate
of the kernel of the band at that bin, then the centre frequency of each band,
with the kernel as `xtract_init_cqt()` builds it for a transform size, a
sample rate, the lowest frequency, the bands to the octave, the count of the
bands and a threshold. A record gives those six numbers, and the theorems here
are about the kernel and the transform together.

Band `b` is centred at the lowest frequency times 2 to the power of `b` over
the bands to the octave. Its kernel at bin `j` is the sum over the `L` places
of a Hamming window of the window times the complex exponential of the band's
frequency at the place, times that of minus bin `j` at the place moved by the
start of the window, over `L`; a coefficient whose magnitude is below the
threshold times the largest magnitude of the band is 0.

A theorem about a record is at one band to the octave, where the quality is 1
and the centre frequencies are the lowest times powers of 2. A record has the
lowest frequency times the transform size over the sample rate 1, so every
angle of the kernel is a whole number of parts of a turn of the transform
size, which a table of the cosines and the sines of those parts places, and
every value of a window one of a table of the cosines of the parts of a turn
of its length.
-/

namespace XtractSpec

/-- The quality: 1 over one less than 2 to the power 1 over the bands to the octave. -/
noncomputable def cqtQuality (perOctave : ℕ) : ℝ := 1 / ((2 : ℝ) ^ ((1 : ℝ) / perOctave) - 1)

/-- The centre frequency of band `b`. -/
noncomputable def cqtFrequency (lowest : ℝ) (perOctave b : ℕ) : ℝ :=
  lowest * (2 : ℝ) ^ ((b : ℝ) / perOctave)

/-- The length of the window of band `b`: the whole number nearest the quality times the
sample rate over the centre frequency, and the higher of two that are as near. -/
noncomputable def cqtLength (rate lowest : ℝ) (perOctave b : ℕ) : ℕ :=
  ⌊cqtQuality perOctave * rate / cqtFrequency lowest perOctave b + 1 / 2⌋₊

/-- The place in a transform of `size` points at which a window of `length` places starts. -/
def cqtStart (size length : ℕ) : ℕ := (size - length) / 2

/-- The angle of the kernel of a band of centre `frequency` at bin `j` and place `n`. -/
noncomputable def cqtAngle (size : ℕ) (rate frequency : ℝ) (start j n : ℕ) : ℝ :=
  2 * Real.pi * frequency * n / rate - 2 * Real.pi * j * (n + start) / size

/-- The Hamming window of `L` places at place `n`: 25/46 less 21/46 times the cosine of
`2π n / L`. -/
noncomputable def cqtWindow (L n : ℕ) : ℝ := 25 / 46 - 21 / 46 * Real.cos (2 * Real.pi * n / L)

/-- The real and the imaginary part of the kernel of a band at bin `j`. -/
noncomputable def cqtKernel (size : ℕ) (rate frequency : ℝ) (length j : ℕ) : ℝ × ℝ :=
  (((List.range length).map fun n => cqtWindow length n *
      Real.cos (cqtAngle size rate frequency (cqtStart size length) j n)).sum / length,
    ((List.range length).map fun n => cqtWindow length n *
      Real.sin (cqtAngle size rate frequency (cqtStart size length) j n)).sum / length)

/-- The magnitude of a complex number of two parts. -/
noncomputable def magnitude (z : ℝ × ℝ) : ℝ := Real.sqrt (z.1 ^ 2 + z.2 ^ 2)

/-- The magnitude of the sum over the bins of each bin times the conjugate of the kernel, with
each coefficient of the kernel whose magnitude is below `threshold` times the largest left
out. -/
noncomputable def cqtBand (kernel : List (ℝ × ℝ)) (threshold : ℝ) (xs : List ℝ) : ℝ :=
  magnitude
    (((List.zip (bins xs) kernel).map fun p =>
        if magnitude p.2 < threshold * (kernel.map magnitude).foldr max 0 then 0
        else p.1.1 * p.2.1 + p.1.2 * p.2.2).sum,
      ((List.zip (bins xs) kernel).map fun p =>
        if magnitude p.2 < threshold * (kernel.map magnitude).foldr max 0 then 0
        else p.1.2 * p.2.1 - p.1.1 * p.2.2).sum)

/-- The kernel of band `b` at each of the `size / 2` bins. -/
noncomputable def cqtKernelOf (size : ℕ) (rate lowest : ℝ) (perOctave b : ℕ) : List (ℝ × ℝ) :=
  (List.range (size / 2)).map
    (cqtKernel size rate (cqtFrequency lowest perOctave b) (cqtLength rate lowest perOctave b))

/-- The constant-Q transform of a complex spectrum of real parts then imaginary parts, then the
centre frequencies of the bands. -/
noncomputable def cqt (size : ℕ) (rate lowest : ℝ) (perOctave count : ℕ) (threshold : ℝ)
    (xs : List ℝ) : List ℝ :=
  ((List.range count).map fun b => cqtBand (cqtKernelOf size rate lowest perOctave b) threshold xs) ++
    (List.range count).map (cqtFrequency lowest perOctave)

/-! ## One band to the octave -/

theorem cqtQuality_one : cqtQuality 1 = 1 := by
  norm_num [cqtQuality]

theorem cqtFrequency_one (lowest : ℝ) (b : ℕ) : cqtFrequency lowest 1 b = lowest * 2 ^ b := by
  rw [cqtFrequency, Nat.cast_one, div_one, Real.rpow_natCast]

/-- The length of a window at one band to the octave, for a rational sample rate and lowest
frequency. -/
theorem cqtLength_one (rate lowest : ℚ) (b : ℕ) :
    cqtLength (rate : ℝ) (lowest : ℝ) 1 b = ⌊rate / (lowest * 2 ^ b) + 1 / 2⌋₊ := by
  rw [cqtLength, cqtQuality_one, cqtFrequency_one, one_mul, ← Int.floor_toNat, ← Int.floor_toNat]
  congr 1
  rw [← Rat.floor_cast (α := ℝ)]
  push_cast
  rfl

/-- The angle of the kernel at one band to the octave is a whole number of parts of a turn of
the transform size, less whole turns, when the centre frequency over the sample rate is `p`
over the transform size. -/
theorem cqtAngle_turns {size p : ℕ} {rate frequency : ℝ} (hsize : 0 < size) (hrate : rate ≠ 0)
    (hf : frequency / rate = p / size) (start j n : ℕ) :
    cqtAngle size rate frequency start j n =
      2 * Real.pi * ((p * n + (size - 1) * j * (n + start) : ℕ) : ℝ) / (size : ℕ) -
        (j * (n + start) : ℕ) * (2 * Real.pi) := by
  have hs : (size : ℝ) ≠ 0 := by exact_mod_cast hsize.ne'
  have frequency_is : frequency = p / size * rate := by
    rw [← hf]
    field_simp
  unfold cqtAngle
  rw [frequency_is]
  push_cast [Nat.cast_sub (show 1 ≤ size by omega)]
  field_simp
  ring

theorem cos_cqtAngle {size p : ℕ} {rate frequency : ℝ} (hsize : 0 < size) (hrate : rate ≠ 0)
    (hf : frequency / rate = p / size) (start j n : ℕ) :
    Real.cos (cqtAngle size rate frequency start j n) =
      Real.cos (2 * Real.pi * (((p * n + (size - 1) * j * (n + start)) % size : ℕ) : ℝ) /
        (size : ℕ)) := by
  rw [cqtAngle_turns hsize hrate hf, Real.cos_sub_nat_mul_two_pi, cos_turn_mod _ _ hsize]

theorem sin_cqtAngle {size p : ℕ} {rate frequency : ℝ} (hsize : 0 < size) (hrate : rate ≠ 0)
    (hf : frequency / rate = p / size) (start j n : ℕ) :
    Real.sin (cqtAngle size rate frequency start j n) =
      Real.sin (2 * Real.pi * (((p * n + (size - 1) * j * (n + start)) % size : ℕ) : ℝ) /
        (size : ℕ)) := by
  rw [cqtAngle_turns hsize hrate hf, Real.sin_sub_nat_mul_two_pi, sin_turn_mod _ _ hsize]

/-! ## Bounds of the kernel -/

/-- The bounds of the Hamming window of `length` places at place `n`, from a table of the
cosines of the parts of a turn of the length. -/
def cqtWindowBounds (cosines : List (ℚ × ℚ)) (length n : ℕ) : ℚ × ℚ :=
  Bounds.sub (Bounds.exactly (25 / 46))
    (Bounds.mul (Bounds.exactly (21 / 46)) (cosines.getD (n % length) (0, 0)))

/-- The bounds of a part of the kernel of a band at bin `j`, from the table `turn` of the
cosines or of the sines of the parts of a turn of the transform size. -/
def kernelPartBounds (size p length : ℕ) (window turn : List (ℚ × ℚ)) (j : ℕ) : ℚ × ℚ :=
  Bounds.outward 40 (Bounds.div (Bounds.sum ((List.range length).map fun n =>
      Bounds.mul (cqtWindowBounds window length n)
        (turn.getD ((p * n + (size - 1) * j * (n + cqtStart size length)) % size) (0, 0))))
    (Bounds.exactly length))

/-- A table of the values of a function at each part of a turn of `count`. -/
def TurnTable (f : ℝ → ℝ) (count : ℕ) (table : List (ℚ × ℚ)) : Prop :=
  List.Forall₂ (fun (k : ℕ) (b : ℚ × ℚ) => Between (f (2 * Real.pi * k / (count : ℕ))) b)
    (List.range count) table

theorem between_cqtWindow {window : List (ℚ × ℚ)} {length : ℕ} (hlength : 0 < length)
    (hw : TurnTable Real.cos length window) (n : ℕ) :
    Between (cqtWindow length n) (cqtWindowBounds window length n) := by
  have entry := between_of_table (f := fun k => Real.cos (2 * Real.pi * k / (length : ℕ))) hw
    (Nat.mod_lt n hlength)
  have value := between_sub (between_exactly (25 / 46))
    (between_mul (between_exactly (21 / 46)) entry)
  unfold cqtWindow cqtWindowBounds
  rw [cos_turn_mod _ _ hlength]
  push_cast at value ⊢
  exact value

theorem between_kernelPart {size p length : ℕ} {rate frequency : ℝ} {window turn : List (ℚ × ℚ)}
    {f : ℝ → ℝ} (hsize : 0 < size) (hlength : 0 < length)
    (periodic : ∀ start j n : ℕ, f (cqtAngle size rate frequency start j n) =
      f (2 * Real.pi * (((p * n + (size - 1) * j * (n + start)) % size : ℕ) : ℝ) / (size : ℕ)))
    (hw : TurnTable Real.cos length window) (ht : TurnTable f size turn) (j : ℕ) :
    Between (((List.range length).map fun n =>
        cqtWindow length n * f (cqtAngle size rate frequency (cqtStart size length) j n)).sum /
        (length : ℝ))
      (kernelPartBounds size p length window turn j) := by
  have total : Between (length : ℝ) (Bounds.exactly length) := by
    simpa using between_exactly (length : ℚ)
  have positive : 0 < (Bounds.exactly (length : ℚ)).1 := by
    simpa [Bounds.exactly] using hlength
  unfold kernelPartBounds
  refine between_outward 40 (between_div ?_ total positive)
  apply between_sum
  rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff, List.forall₂_same]
  intro n _
  rw [periodic]
  exact between_mul (between_cqtWindow hlength hw n)
    (between_of_table (f := fun k => f (2 * Real.pi * k / (size : ℕ))) ht (Nat.mod_lt _ hsize))

/-! ## Bounds of a band -/

/-- The bounds of the square of a number. -/
def Bounds.square (a : ℚ × ℚ) : ℚ × ℚ :=
  if 0 ≤ a.1 then (a.1 * a.1, a.2 * a.2)
  else if a.2 ≤ 0 then (a.2 * a.2, a.1 * a.1)
  else (0, Max.max (a.1 * a.1) (a.2 * a.2))

theorem between_square {x : ℝ} {a : ℚ × ℚ} (hx : Between x a) : Between (x ^ 2) (Bounds.square a) := by
  have lower : (a.1 : ℝ) ≤ x := hx.1
  have upper : x ≤ (a.2 : ℝ) := hx.2
  unfold Bounds.square
  split_ifs with h1 h2
  · have h1' : (0 : ℝ) ≤ a.1 := by exact_mod_cast h1
    constructor <;> push_cast <;> nlinarith
  · have h2' : (a.2 : ℝ) ≤ 0 := by exact_mod_cast h2
    constructor <;> push_cast <;> nlinarith
  · have h1' : (a.1 : ℝ) < 0 := by exact_mod_cast not_le.mp h1
    have h2' : (0 : ℝ) < a.2 := by exact_mod_cast not_le.mp h2
    constructor
    · push_cast
      positivity
    · push_cast
      rcases le_total 0 x with hx0 | hx0
      · exact le_trans (show x ^ 2 ≤ (a.2 : ℝ) * a.2 by nlinarith) (le_max_right _ _)
      · exact le_trans (show x ^ 2 ≤ (a.1 : ℝ) * a.1 by nlinarith) (le_max_left _ _)

/-- The bounds of the square of the magnitude of a complex number of two parts. -/
def squareBounds (z : (ℚ × ℚ) × (ℚ × ℚ)) : ℚ × ℚ :=
  Bounds.add (Bounds.square z.1) (Bounds.square z.2)

/-- The coefficient is kept: its squared magnitude is at least the square of the threshold
times the largest squared magnitude of the band, by the bounds. -/
def kept (threshold : ℚ) (largest z : ℚ × ℚ) : Bool :=
  decide (threshold ^ 2 * largest.2 ≤ z.1)

/-- The coefficient is kept or left out by the bounds. -/
def Decided (threshold : ℚ) (largest z : ℚ × ℚ) : Prop :=
  threshold ^ 2 * largest.2 ≤ z.1 ∨ z.2 < threshold ^ 2 * largest.1

instance (threshold : ℚ) (largest z : ℚ × ℚ) : Decidable (Decided threshold largest z) := by
  unfold Decided
  infer_instance

/-- The bounds of the two sums of a band, from the bounds of its kernel. -/
def bandSums (threshold : ℚ) (qs : List ℚ) (kernel : List ((ℚ × ℚ) × (ℚ × ℚ))) :
    (ℚ × ℚ) × (ℚ × ℚ) :=
  let largest := (kernel.map squareBounds).foldr Bounds.max (Bounds.exactly 0)
  (Bounds.sum ((List.zip (bins qs) kernel).map fun p =>
      if kept threshold largest (squareBounds p.2) then
        Bounds.add (Bounds.mul (Bounds.exactly p.1.1) p.2.1) (Bounds.mul (Bounds.exactly p.1.2) p.2.2)
      else Bounds.exactly 0),
    Bounds.sum ((List.zip (bins qs) kernel).map fun p =>
      if kept threshold largest (squareBounds p.2) then
        Bounds.sub (Bounds.mul (Bounds.exactly p.1.2) p.2.1) (Bounds.mul (Bounds.exactly p.1.1) p.2.2)
      else Bounds.exactly 0))

/-- Every coefficient is decided, and the square of the expected value less its bound and of it
plus its bound are either side of the bounds of the squared magnitude of the sum. -/
def BandCertificate (threshold : ℚ) (qs : List ℚ) (kernel : List ((ℚ × ℚ) × (ℚ × ℚ)))
    (expected : ℚ × ℚ) : Prop :=
  0 ≤ threshold ∧ 0 ≤ expected.2 ∧
    (∀ z ∈ kernel, Decided threshold ((kernel.map squareBounds).foldr Bounds.max (Bounds.exactly 0))
      (squareBounds z)) ∧
    0 ≤ expected.1 - expected.2 ∧
    (expected.1 - expected.2) ^ 2 ≤ (squareBounds (bandSums threshold qs kernel)).1 ∧
    (squareBounds (bandSums threshold qs kernel)).2 ≤ (expected.1 + expected.2) ^ 2

instance (threshold : ℚ) (qs : List ℚ) (kernel : List ((ℚ × ℚ) × (ℚ × ℚ))) (expected : ℚ × ℚ) :
    Decidable (BandCertificate threshold qs kernel expected) := by
  unfold BandCertificate
  infer_instance

theorem sqrt_foldr_max {ys : List ℝ} (h : ∀ y ∈ ys, 0 ≤ y) :
    (ys.map Real.sqrt).foldr max 0 = Real.sqrt (ys.foldr max 0) := by
  induction ys with
  | nil => simp
  | cons y rest ih =>
    simp only [List.map_cons, List.foldr_cons]
    rw [ih (fun z hz => h z (List.mem_cons_of_mem _ hz))]
    rcases le_total y (rest.foldr max 0) with hle | hle
    · rw [max_eq_right hle, max_eq_right (Real.sqrt_le_sqrt hle)]
    · rw [max_eq_left hle, max_eq_left (Real.sqrt_le_sqrt hle)]

theorem foldr_max_nonneg (ys : List ℝ) : 0 ≤ ys.foldr max 0 := by
  induction ys with
  | nil => simp
  | cons y rest ih => exact le_trans ih (le_max_right _ _)

theorem below_threshold_iff {m T θ : ℝ} (hm : 0 ≤ m) (hθ : 0 ≤ θ) :
    Real.sqrt m < θ * Real.sqrt T ↔ m < θ ^ 2 * T := by
  rw [show θ * Real.sqrt T = Real.sqrt (θ ^ 2 * T) by
    rw [Real.sqrt_mul (by positivity), Real.sqrt_sq hθ], Real.sqrt_lt_sqrt_iff hm]

/-- The magnitude of a coefficient is below the threshold times the largest exactly where the
bounds do not keep it. -/
theorem below_iff_not_kept {z : ℝ × ℝ} {b : (ℚ × ℚ) × (ℚ × ℚ)} {θ : ℚ} {T : ℝ} {Tb : ℚ × ℚ}
    (hz : Between (z.1 ^ 2 + z.2 ^ 2) (squareBounds b)) (hT : Between T Tb)
    (hθ : 0 ≤ θ) (decided : Decided θ Tb (squareBounds b)) :
    magnitude z < (θ : ℝ) * Real.sqrt T ↔ kept θ Tb (squareBounds b) = false := by
  have hθ' : (0 : ℝ) ≤ θ := by exact_mod_cast hθ
  have square : (0 : ℝ) ≤ (θ : ℝ) ^ 2 := by positivity
  have nonneg : 0 ≤ z.1 ^ 2 + z.2 ^ 2 := by positivity
  unfold magnitude
  rw [below_threshold_iff nonneg hθ']
  have lower := hz.1
  have upper := hz.2
  have tlower := hT.1
  have tupper := hT.2
  unfold kept
  rcases decided with keep | drop
  · have keep' : (θ : ℝ) ^ 2 * Tb.2 ≤ (squareBounds b).1 := by exact_mod_cast keep
    simp only [keep, decide_true, Bool.true_eq_false, iff_false, not_lt]
    nlinarith
  · have drop' : ((squareBounds b).2 : ℝ) < (θ : ℝ) ^ 2 * Tb.1 := by exact_mod_cast drop
    have notKeep : ¬(θ ^ 2 * Tb.2 ≤ (squareBounds b).1) := by
      intro keep
      have keep' : (θ : ℝ) ^ 2 * Tb.2 ≤ (squareBounds b).1 := by exact_mod_cast keep
      nlinarith
    simp only [notKeep, decide_false, iff_true]
    nlinarith

theorem within_sqrt_of_between {y : ℝ} {a : ℚ × ℚ} {d e : ℚ} (hy : Between y a) (he : 0 ≤ e)
    (below : 0 ≤ d - e) (lower : (d - e) ^ 2 ≤ a.1) (upper : a.2 ≤ (d + e) ^ 2) :
    |Real.sqrt y - d| ≤ e := by
  have below' : (0 : ℝ) ≤ d - e := by exact_mod_cast below
  have he' : (0 : ℝ) ≤ e := by exact_mod_cast he
  have lower' : ((d - e : ℚ) : ℝ) ^ 2 ≤ y := le_trans (by exact_mod_cast lower) hy.1
  have upper' : y ≤ ((d + e : ℚ) : ℝ) ^ 2 := le_trans hy.2 (by exact_mod_cast upper)
  push_cast at lower' upper'
  have first : (d : ℝ) - e ≤ Real.sqrt y := by
    rw [← Real.sqrt_sq below']
    exact Real.sqrt_le_sqrt lower'
  have second : Real.sqrt y ≤ (d : ℝ) + e := by
    rw [← Real.sqrt_sq (show (0 : ℝ) ≤ d + e by linarith)]
    exact Real.sqrt_le_sqrt upper'
  rw [abs_le]
  constructor <;> linarith

theorem forall₂_zip_map {α β γ δ ε ζ : Type*} {R : α → β → Prop} {S : γ → δ → Prop}
    {xs : List α} {ys : List β} (h : List.Forall₂ R xs ys) (ps : List ε) (c : ε → ζ)
    (f : ζ × α → γ) (g : ε × β → δ) (hf : ∀ p x y, R x y → y ∈ ys → S (f (c p, x)) (g (p, y))) :
    List.Forall₂ S ((List.zip (ps.map c) xs).map f) ((List.zip ps ys).map g) := by
  induction h generalizing ps with
  | nil => simp
  | cons head _ ih =>
    cases ps with
    | nil => simp
    | cons p rest =>
      simp only [List.map_cons, List.zip_cons_cons]
      exact List.Forall₂.cons (hf p _ _ head (by simp))
        (ih rest fun p x y r member => hf p x y r (List.mem_cons_of_mem _ member))

/-- A band is within its expected value when the bounds of its kernel give the certificate. -/
theorem cqtBand_within {kernel : List (ℝ × ℝ)} {kb : List ((ℚ × ℚ) × (ℚ × ℚ))} {θ : ℚ}
    {qs : List ℚ} {expected : ℚ × ℚ}
    (hk : List.Forall₂ (fun (z : ℝ × ℝ) (b : (ℚ × ℚ) × (ℚ × ℚ)) => Between z.1 b.1 ∧ Between z.2 b.2)
      kernel kb)
    (hd : BandCertificate θ qs kb expected) :
    |cqtBand kernel θ (qs.map (↑)) - expected.1| ≤ expected.2 := by
  obtain ⟨hθ, he, decided, below, lower, upper⟩ := hd
  have squares : List.Forall₂ (fun (m : ℝ) (b : ℚ × ℚ) => Between m b)
      (kernel.map fun z => z.1 ^ 2 + z.2 ^ 2) (kb.map squareBounds) := by
    rw [List.forall₂_map_left_iff, List.forall₂_map_right_iff]
    exact hk.imp fun _ _ h => between_add (between_square h.1) (between_square h.2)
  have hT := between_foldr_max squares
  have top : (kernel.map magnitude).foldr max 0 =
      Real.sqrt ((kernel.map fun z => z.1 ^ 2 + z.2 ^ 2).foldr max 0) := by
    rw [← sqrt_foldr_max (fun y hy => by
      obtain ⟨z, _, rfl⟩ := List.mem_map.mp hy
      positivity), List.map_map]
    rfl
  have pairs : bins (qs.map (↑) : List ℝ) = (bins qs).map (Prod.map (↑) (↑)) := bins_map _ _
  have each : ∀ (x : ℚ × ℚ) (z : ℝ × ℝ) (b : (ℚ × ℚ) × (ℚ × ℚ)), Between z.1 b.1 ∧ Between z.2 b.2 →
      b ∈ kb →
      Between (if magnitude z < (θ : ℝ) * (kernel.map magnitude).foldr max 0 then 0
          else (x.1 : ℝ) * z.1 + (x.2 : ℝ) * z.2)
        (if kept θ ((kb.map squareBounds).foldr Bounds.max (Bounds.exactly 0)) (squareBounds b) then
          Bounds.add (Bounds.mul (Bounds.exactly x.1) b.1) (Bounds.mul (Bounds.exactly x.2) b.2)
        else Bounds.exactly 0) ∧
      Between (if magnitude z < (θ : ℝ) * (kernel.map magnitude).foldr max 0 then 0
          else (x.2 : ℝ) * z.1 - (x.1 : ℝ) * z.2)
        (if kept θ ((kb.map squareBounds).foldr Bounds.max (Bounds.exactly 0)) (squareBounds b) then
          Bounds.sub (Bounds.mul (Bounds.exactly x.2) b.1) (Bounds.mul (Bounds.exactly x.1) b.2)
        else Bounds.exactly 0) := by
    intro x z b hz member
    have condition := below_iff_not_kept (between_add (between_square hz.1) (between_square hz.2))
      hT hθ (decided b member)
    rw [top]
    have zero : Between (0 : ℝ) (Bounds.exactly 0) := by
      have := between_exactly 0
      push_cast at this
      exact this
    by_cases keep : kept θ ((kb.map squareBounds).foldr Bounds.max (Bounds.exactly 0))
        (squareBounds b) = true
    · have notBelow : ¬ magnitude z < (θ : ℝ) *
          Real.sqrt ((kernel.map fun z => z.1 ^ 2 + z.2 ^ 2).foldr max 0) := by
        rw [condition, keep]
        decide
      simp only [notBelow, keep, ↓reduceIte]
      exact ⟨between_add (between_mul (between_exactly _) hz.1) (between_mul (between_exactly _) hz.2),
        between_sub (between_mul (between_exactly _) hz.1) (between_mul (between_exactly _) hz.2)⟩
    · have isBelow : magnitude z < (θ : ℝ) *
          Real.sqrt ((kernel.map fun z => z.1 ^ 2 + z.2 ^ 2).foldr max 0) := by
        rw [condition]
        simpa using keep
      simp only [isBelow, keep, ↓reduceIte, Bool.false_eq_true]
      exact ⟨zero, zero⟩
  have re := forall₂_zip_map hk (bins qs) (Prod.map (fun q : ℚ => (q : ℝ)) (fun q : ℚ => (q : ℝ)))
    (fun p => if magnitude p.2 < (θ : ℝ) * (kernel.map magnitude).foldr max 0 then 0
      else p.1.1 * p.2.1 + p.1.2 * p.2.2)
    (fun p => if kept θ ((kb.map squareBounds).foldr Bounds.max (Bounds.exactly 0)) (squareBounds p.2)
      then Bounds.add (Bounds.mul (Bounds.exactly p.1.1) p.2.1) (Bounds.mul (Bounds.exactly p.1.2) p.2.2)
      else Bounds.exactly 0)
    (S := Between) fun x z b h member => (each x z b h member).1
  have im := forall₂_zip_map hk (bins qs) (Prod.map (fun q : ℚ => (q : ℝ)) (fun q : ℚ => (q : ℝ)))
    (fun p => if magnitude p.2 < (θ : ℝ) * (kernel.map magnitude).foldr max 0 then 0
      else p.1.2 * p.2.1 - p.1.1 * p.2.2)
    (fun p => if kept θ ((kb.map squareBounds).foldr Bounds.max (Bounds.exactly 0)) (squareBounds p.2)
      then Bounds.sub (Bounds.mul (Bounds.exactly p.1.2) p.2.1) (Bounds.mul (Bounds.exactly p.1.1) p.2.2)
      else Bounds.exactly 0)
    (S := Between) fun x z b h member => (each x z b h member).2
  have total := between_add (between_square (between_sum re)) (between_square (between_sum im))
  unfold cqtBand magnitude
  rw [pairs]
  exact within_sqrt_of_between total he below lower upper

/-! ## A record -/

/-- The bounds of the kernel of a band at each of the `size / 2` bins. -/
def cqtKernelBounds (size p length : ℕ) (window cosines sines : List (ℚ × ℚ)) :
    List ((ℚ × ℚ) × (ℚ × ℚ)) :=
  (List.range (size / 2)).map fun j =>
    (kernelPartBounds size p length window cosines j, kernelPartBounds size p length window sines j)

/-- A band at one band to the octave is within its expected value when its centre frequency
over the sample rate is `p` over the transform size, its window has `length` places, and the
bounds of its kernel give the certificate. -/
theorem cqtBand_one_within {size b p length : ℕ} {rate lowest θ : ℚ} {qs : List ℚ}
    {window cosines sines : List (ℚ × ℚ)} {expected : ℚ × ℚ} (hsize : 0 < size) (hrate : rate ≠ 0)
    (hp : lowest * 2 ^ b / rate = p / size) (hlength : ⌊rate / (lowest * 2 ^ b) + 1 / 2⌋₊ = length)
    (hl : 0 < length) (hw : TurnTable Real.cos length window)
    (hc : TurnTable Real.cos size cosines) (hs : TurnTable Real.sin size sines)
    (hd : BandCertificate θ qs (cqtKernelBounds size p length window cosines sines) expected) :
    |cqtBand (cqtKernelOf size (rate : ℝ) (lowest : ℝ) 1 b) (θ : ℝ) (qs.map (↑)) - expected.1| ≤
      expected.2 := by
  have hrate' : (rate : ℝ) ≠ 0 := by exact_mod_cast hrate
  have hf : (lowest : ℝ) * 2 ^ b / (rate : ℝ) = (p : ℝ) / (size : ℝ) := by
    have := congrArg (fun r : ℚ => (r : ℝ)) hp
    push_cast at this
    exact this
  apply cqtBand_within _ hd
  unfold cqtKernelOf cqtKernelBounds
  rw [cqtFrequency_one, cqtLength_one, hlength, List.forall₂_map_left_iff,
    List.forall₂_map_right_iff, List.forall₂_same]
  intro j _
  exact ⟨between_kernelPart hsize hl (cos_cqtAngle hsize hrate' hf) hw hc j,
    between_kernelPart hsize hl (sin_cqtAngle hsize hrate' hf) hw hs j⟩

theorem eachWithin_of_forall₂_abs {xs : List ℝ} {expected : List (ℚ × ℚ)}
    (h : List.Forall₂ (fun (x : ℝ) (e : ℚ × ℚ) => |x - e.1| ≤ e.2) xs expected) :
    EachWithin xs expected :=
  ⟨h.length_eq, fun _ hpair => List.forall₂_iff_zip.mp h |>.2 hpair⟩

/-- The constant-Q transform at one band to the octave is within the expected values when each
band is within its own and the centre frequencies, the lowest times powers of 2, are within
theirs. -/
theorem cqt_within {size count : ℕ} {rate lowest θ : ℚ} {qs : List ℚ} {bands frequencies : List (ℚ × ℚ)}
    (hbands : List.Forall₂ (fun (b : ℕ) (e : ℚ × ℚ) =>
      |cqtBand (cqtKernelOf size (rate : ℝ) (lowest : ℝ) 1 b) (θ : ℝ) (qs.map (↑)) - e.1| ≤ e.2)
      (List.range count) bands)
    (hfrequencies : EachWithin ((List.range count).map fun b => lowest * 2 ^ b) frequencies) :
    EachWithin (cqt size (rate : ℝ) (lowest : ℝ) 1 count (θ : ℝ) (qs.map (↑))) (bands ++ frequencies) := by
  refine eachWithin_append (eachWithin_of_forall₂_abs ?_) (eachWithin_of_rat ?_ hfrequencies)
  · rw [List.forall₂_map_left_iff]
    exact hbands
  · rw [List.map_map]
    apply List.map_congr_left
    intro b _
    simp [cqtFrequency_one]

/-!
## Invariance

The laws that `invariance` states for `cqt` in `src/features.json`. `level`,
by default: the data times a level above 0 times each term of the sum of a
band by it, and so its magnitude, and leaves the kernel, which decides the
coefficients left out, and the centre frequencies. `sign`: the negated data
negates the sum of a band and leaves its magnitude.
-/

theorem keptSum_scale (ps : List (ℝ × ℝ)) (kernel : List (ℝ × ℝ)) (level : ℝ)
    (out : ℝ × ℝ → Prop) [DecidablePred out] (term : ℝ × ℝ → ℝ × ℝ → ℝ)
    (linear : ∀ x z, term (level * x.1, level * x.2) z = level * term x z) :
    ((List.zip (ps.map (Prod.map (level * ·) (level * ·))) kernel).map fun p =>
        if out p.2 then 0 else term p.1 p.2).sum =
      level * ((List.zip ps kernel).map fun p => if out p.2 then 0 else term p.1 p.2).sum := by
  induction ps generalizing kernel with
  | nil => simp
  | cons x rest ih =>
    cases kernel with
    | nil => simp
    | cons z others =>
      simp only [List.map_cons, List.zip_cons_cons, List.sum_cons, ih]
      rw [show Prod.map (level * ·) (level * ·) x = (level * x.1, level * x.2) from rfl, linear]
      split_ifs <;> ring

theorem cqtBand_scale (kernel : List (ℝ × ℝ)) (θ : ℝ) (xs : List ℝ) {level : ℝ} (h : 0 < level) :
    cqtBand kernel θ (xs.map (level * ·)) = level * cqtBand kernel θ xs := by
  unfold cqtBand
  rw [bins_map,
    keptSum_scale _ _ level (fun z => magnitude z < θ * (kernel.map magnitude).foldr max 0)
      (fun x z => x.1 * z.1 + x.2 * z.2) (fun _ _ => by ring),
    keptSum_scale _ _ level (fun z => magnitude z < θ * (kernel.map magnitude).foldr max 0)
      (fun x z => x.2 * z.1 - x.1 * z.2) (fun _ _ => by ring)]
  unfold magnitude
  simp only
  rw [mul_pow, mul_pow, ← mul_add, Real.sqrt_mul (by positivity), Real.sqrt_sq h.le]

/-- `level`: unit. -/
theorem cqt_level (size : ℕ) (rate lowest : ℝ) (perOctave count : ℕ) (θ : ℝ) (xs : List ℝ)
    {level : ℝ} (h : 0 < level) :
    cqt size rate lowest perOctave count θ (xs.map (level * ·)) =
      amplitudesTimes level (cqt size rate lowest perOctave count θ xs) := by
  unfold cqt
  rw [amplitudesTimes_append _ (by simp), List.map_map]
  congr 1
  apply List.map_congr_left
  intro b _
  exact cqtBand_scale _ θ xs h

theorem cqtBand_neg (kernel : List (ℝ × ℝ)) (θ : ℝ) (xs : List ℝ) :
    cqtBand kernel θ (xs.map (-·)) = cqtBand kernel θ xs := by
  have negated : (fun x : ℝ => -x) = fun x => -1 * x := by
    funext x
    ring
  unfold cqtBand
  rw [negated, bins_map,
    keptSum_scale _ _ (-1) (fun z => magnitude z < θ * (kernel.map magnitude).foldr max 0)
      (fun x z => x.1 * z.1 + x.2 * z.2) (fun _ _ => by ring),
    keptSum_scale _ _ (-1) (fun z => magnitude z < θ * (kernel.map magnitude).foldr max 0)
      (fun x z => x.2 * z.1 - x.1 * z.2) (fun _ _ => by ring)]
  unfold magnitude
  simp only [neg_one_mul, neg_sq]

/-- `sign`: unchanged. -/
theorem cqt_neg (size : ℕ) (rate lowest : ℝ) (perOctave count : ℕ) (θ : ℝ) (xs : List ℝ) :
    cqt size rate lowest perOctave count θ (xs.map (-·)) =
      cqt size rate lowest perOctave count θ xs := by
  unfold cqt
  congr 1
  apply List.map_congr_left
  intro b _
  exact cqtBand_neg _ θ xs

end XtractSpec
