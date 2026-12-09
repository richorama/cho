module

public import CHO.AlbertLinear
public import Mathlib.Algebra.Jordan.Basic
public import Mathlib.Tactic.Module

public section

noncomputable section

namespace CHO.Albert

theorem trace_associative (x y z : Albert) :
    trace (jordan (jordan x y) z) = trace (jordan x (jordan y z)) := by
  dsimp [trace, jordan, Octonion.scale, Octonion.add, Octonion.conj, Octonion.mul,
    Octonion.inner]
  ring

theorem trace_adjoint (x y : Albert) :
    trace (jordan (adjoint x) y) =
      trace (jordan (square x) y) - trace x * trace (jordan x y) + quadratic x * trace y := by
  dsimp [trace, adjoint, square, jordan, quadratic, Octonion.scale, Octonion.add,
    Octonion.conj, Octonion.mul, Octonion.inner, Octonion.normSq]
  ring

theorem trace_adjoint_product (x y : Albert) :
    trace (jordan (adjoint x) (jordan x y)) = determinant x * trace y := by
  rw [← trace_associative, jordan_comm (adjoint x) x, jordan_adjoint]
  dsimp [trace, jordan, scale, one, Octonion.scale, Octonion.inner, Octonion.zero]
  ring

def cubicLinearization (x y : Albert) : Albert :=
    (2 : ℝ) • jordan x (jordan x y) + jordan (square x) y
      - trace y • square x - (2 * trace x) • jordan x y
      + (trace x * trace y - trace (jordan x y)) • x
      + quadratic x • y - trace (jordan (adjoint x) y) • one

set_option maxHeartbeats 2000000 in
theorem linearized_cubic (x y : Albert) : cubicLinearization x y = 0 := by
  unfold cubicLinearization
  simp only [← sub_eq_sub, ← add_eq_add, ← scale_eq_smul]
  change sub
    (add (add
      (sub (sub (add (scale 2 (jordan x (jordan x y))) (jordan (square x) y))
        (scale (trace y) (square x))) (scale (2 * trace x) (jordan x y)))
      (scale (trace x * trace y - trace (jordan x y)) x))
      (scale (quadratic x) y))
    (scale (trace (jordan (adjoint x) y)) one) = zero
  apply Albert.ext <;> (try apply Octonion.ext) <;>
    dsimp [sub, add, scale, zero, trace, adjoint, square, jordan, quadratic, one,
      Octonion.scale, Octonion.add, Octonion.neg, Octonion.conj, Octonion.mul,
      Octonion.inner, Octonion.normSq, Octonion.zero] <;> ring

theorem jordan_identity (x y : Albert) :
    jordan (jordan x y) (square x) = jordan x (jordan y (square x)) := by
  have h1 := congrArg (leftMul x) (linearized_cubic x y)
  rw [map_zero] at h1
  have h2 := linearized_cubic x (jordan x y)
  have h3 := cayley_hamilton x
  simp only [sub_eq_sub, add_eq_add, scale_eq_smul] at h3
  change cube x - trace x • square x + quadratic x • x - determinant x • one = 0 at h3
  have ht : trace (jordan x (jordan x y)) = trace (jordan (square x) y) :=
    (trace_associative x x y).symm
  apply sub_eq_zero.mp
  calc
    jordan (jordan x y) (square x) - jordan x (jordan y (square x)) =
        cubicLinearization x (jordan x y) - leftMul x (cubicLinearization x y) - trace y •
          (cube x - trace x • square x + quadratic x • x - determinant x • one) := by
      rw [jordan_comm (jordan x y) (square x), jordan_comm y (square x)]
      simp only [cubicLinearization, map_add, map_sub, map_smul, leftMul_apply,
        jordan_one]
      rw [trace_adjoint_product, trace_adjoint, ht]
      dsimp only [cube, square]
      module
    _ = 0 := by rw [h1, h2, h3]; simp

instance : CommMagma Albert where
  mul := jordan
  mul_comm := jordan_comm

instance : IsCommJordan Albert where
  lmul_comm_rmul_rmul := jordan_identity

theorem fourth_power_associative (x : Albert) :
    jordan (square x) (square x) = jordan x (cube x) :=
  jordan_identity x x

end CHO.Albert
