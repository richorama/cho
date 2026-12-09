module

public import CHO.Jordan
public import Mathlib.Tactic.Positivity

@[expose] public section

noncomputable section

namespace CHO.Octonion

theorem normSq_nonneg (z : Octonion) : 0 ≤ normSq z := by
  dsimp [normSq]
  positivity

theorem eq_zero_of_normSq_eq_zero (z : Octonion) (h : normSq z = 0) : z = zero := by
  dsimp [normSq] at h
  have h0 := sq_nonneg z.c0
  have h1 := sq_nonneg z.c1
  have h2 := sq_nonneg z.c2
  have h3 := sq_nonneg z.c3
  have h4 := sq_nonneg z.c4
  have h5 := sq_nonneg z.c5
  have h6 := sq_nonneg z.c6
  have h7 := sq_nonneg z.c7
  apply Octonion.ext <;> dsimp [zero] <;> nlinarith

end CHO.Octonion

namespace CHO.Albert

def traceLinear : Albert →ₗ[ℝ] ℝ where
  toFun := trace
  map_add' x y := by
    change trace (add x y) = trace x + trace y
    dsimp [trace, add]
    ring
  map_smul' r x := by
    change trace (scale r x) = r * trace x
    dsimp [trace, scale]
    ring

@[simp] theorem traceLinear_apply (x : Albert) : traceLinear x = trace x := rfl

theorem trace_square_formula (x : Albert) :
    trace (square x) = x.d1 ^ 2 + x.d2 ^ 2 + x.d3 ^ 2 +
      2 * (Octonion.normSq x.z1 + Octonion.normSq x.z2 + Octonion.normSq x.z3) := by
  dsimp [trace, square, jordan, Octonion.inner, Octonion.normSq]
  ring

theorem trace_square_nonneg (x : Albert) : 0 ≤ trace (square x) := by
  rw [trace_square_formula]
  have h1 := Octonion.normSq_nonneg x.z1
  have h2 := Octonion.normSq_nonneg x.z2
  have h3 := Octonion.normSq_nonneg x.z3
  positivity

theorem eq_zero_of_trace_square_eq_zero (x : Albert) (h : trace (square x) = 0) :
    x = 0 := by
  rw [trace_square_formula] at h
  have hn1 := Octonion.normSq_nonneg x.z1
  have hn2 := Octonion.normSq_nonneg x.z2
  have hn3 := Octonion.normSq_nonneg x.z3
  have hd1 := sq_nonneg x.d1
  have hd2 := sq_nonneg x.d2
  have hd3 := sq_nonneg x.d3
  have hz1 : x.z1 = Octonion.zero := Octonion.eq_zero_of_normSq_eq_zero _ (by nlinarith)
  have hz2 : x.z2 = Octonion.zero := Octonion.eq_zero_of_normSq_eq_zero _ (by nlinarith)
  have hz3 : x.z3 = Octonion.zero := Octonion.eq_zero_of_normSq_eq_zero _ (by nlinarith)
  apply Albert.ext
  · change x.d1 = 0; nlinarith
  · change x.d2 = 0; nlinarith
  · change x.d3 = 0; nlinarith
  · exact hz1
  · exact hz2
  · exact hz3

theorem trace_square_pos {x : Albert} (hx : x ≠ 0) : 0 < trace (square x) := by
  exact lt_of_le_of_ne (trace_square_nonneg x) (Ne.symm (fun h => hx
    (eq_zero_of_trace_square_eq_zero x h)))

theorem sum_squares_eq_zero {ι : Type*} [DecidableEq ι] (s : Finset ι)
    (f : ι → Albert) (h : ∑ i ∈ s, square (f i) = 0) (i : ι) (hi : i ∈ s) :
    f i = 0 := by
  have htrace : ∑ i ∈ s, trace (square (f i)) = 0 := by
    have h' := congrArg traceLinear h
    simpa only [map_sum, map_zero, traceLinear_apply] using h'
  have hzero := (Finset.sum_eq_zero_iff_of_nonneg
    (fun j _ => trace_square_nonneg (f j))).mp htrace i hi
  exact eq_zero_of_trace_square_eq_zero (f i) hzero

end CHO.Albert
