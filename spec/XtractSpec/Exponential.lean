/- Part of LibXtract
 -
 - SPDX-FileCopyrightText: 2026 Jamie Bullock
 - SPDX-License-Identifier: Zlib
 -/
import LeanCert.Core.IntervalRat.Taylor
import XtractSpec.Interval

/-!
# Bounds of an exponential

Two rationals either side of the exponential of a rational: those of
LeanCert's Taylor enclosure, which the kernel computes over the rationals.
-/

namespace XtractSpec

/-- The degree of the Taylor sum that bounds an exponential. -/
def expDegree : ℕ := 70

/-- The bounds of the exponential of a rational. -/
def expBounds (q : ℚ) : ℚ × ℚ :=
  ((LeanCert.Core.IntervalRat.expPointComputable q expDegree).lo,
    (LeanCert.Core.IntervalRat.expPointComputable q expDegree).hi)

theorem between_exp_rat (q : ℚ) : Between (Real.exp (q : ℝ)) (expBounds q) :=
  LeanCert.Core.IntervalRat.mem_expPointComputable q expDegree

end XtractSpec
