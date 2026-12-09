module

public import Mathlib.Basic.Real.Basic
public import Mathlib.LinearAlgebra.Matrix.Trace
public import Mathlib.Tactic.NormNum

public section

namespace CHO

theorem normalized_scalar (d w : ℝ) (hd : d ≠ 0) (hnormalized : d * w = 1) :
    w = 1 / d := by
  apply (eq_div_iff hd).2
  simpa only [mul_comm] using hnormalized

-- Scalarity is a hypothesis; no irreducibility or Haar averaging is assumed proved.
theorem scalar_mean_weight {n : Type*} [Fintype n] [DecidableEq n] [Nonempty n]
    (M : Matrix n n ℝ) (w : ℝ)
    (hscalar : M = w • (1 : Matrix n n ℝ)) (htrace : Matrix.trace M = 1) :
    w = 1 / (Fintype.card n : ℝ) := by
  apply normalized_scalar
  · exact_mod_cast Fintype.card_ne_zero
  · simpa [hscalar, Matrix.trace, Matrix.diag, nsmul_eq_mul, mul_comm] using htrace

theorem weight_16 (w : ℝ) (h : (16 : ℝ) * w = 1) : w = 1 / 16 :=
  normalized_scalar 16 w (by norm_num) h

theorem weight_27 (w : ℝ) (h : (27 : ℝ) * w = 1) : w = 1 / 27 :=
  normalized_scalar 27 w (by norm_num) h

theorem product_weight (u v : ℝ)
    (hu : (16 : ℝ) * u = 1) (hv : (27 : ℝ) * v = 1) :
    u * v = 1 / 432 := by
  rw [weight_16 u hu, weight_27 v hv]
  norm_num

end CHO
