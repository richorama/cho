module

public import CHO.Octonion
public import CHO.Cubic
public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.Tactic.FinCases

@[expose] public section

noncomputable section

namespace CHO

-- Matrix layout: [[d1, z3, conj z2], [conj z3, d2, z1], [z2, conj z1, d3]].
@[ext]
structure Albert where
  d1 : ℝ
  d2 : ℝ
  d3 : ℝ
  z1 : Octonion
  z2 : Octonion
  z3 : Octonion

namespace Albert

def zero : Albert := ⟨0, 0, 0, Octonion.zero, Octonion.zero, Octonion.zero⟩
def one : Albert := ⟨1, 1, 1, Octonion.zero, Octonion.zero, Octonion.zero⟩

def add (x y : Albert) : Albert :=
  ⟨x.d1 + y.d1, x.d2 + y.d2, x.d3 + y.d3,
   Octonion.add x.z1 y.z1, Octonion.add x.z2 y.z2, Octonion.add x.z3 y.z3⟩

def sub (x y : Albert) : Albert :=
  ⟨x.d1 - y.d1, x.d2 - y.d2, x.d3 - y.d3,
   Octonion.add x.z1 (Octonion.neg y.z1),
   Octonion.add x.z2 (Octonion.neg y.z2),
   Octonion.add x.z3 (Octonion.neg y.z3)⟩

def scale (r : ℝ) (x : Albert) : Albert :=
  ⟨r * x.d1, r * x.d2, r * x.d3,
   Octonion.scale r x.z1, Octonion.scale r x.z2, Octonion.scale r x.z3⟩

def jordan (x y : Albert) : Albert :=
  ⟨x.d1 * y.d1 + Octonion.inner x.z2 y.z2 + Octonion.inner x.z3 y.z3,
   x.d2 * y.d2 + Octonion.inner x.z3 y.z3 + Octonion.inner x.z1 y.z1,
   x.d3 * y.d3 + Octonion.inner x.z1 y.z1 + Octonion.inner x.z2 y.z2,
   Octonion.scale (1 / 2)
     (Octonion.add
       (Octonion.add (Octonion.scale (x.d2 + x.d3) y.z1)
         (Octonion.scale (y.d2 + y.d3) x.z1))
       (Octonion.conj (Octonion.add (Octonion.mul x.z2 y.z3) (Octonion.mul y.z2 x.z3)))),
   Octonion.scale (1 / 2)
     (Octonion.add
       (Octonion.add (Octonion.scale (x.d3 + x.d1) y.z2)
         (Octonion.scale (y.d3 + y.d1) x.z2))
       (Octonion.conj (Octonion.add (Octonion.mul x.z3 y.z1) (Octonion.mul y.z3 x.z1)))),
   Octonion.scale (1 / 2)
     (Octonion.add
       (Octonion.add (Octonion.scale (x.d1 + x.d2) y.z3)
         (Octonion.scale (y.d1 + y.d2) x.z3))
       (Octonion.conj (Octonion.add (Octonion.mul x.z1 y.z2) (Octonion.mul y.z1 x.z2))))⟩

def trace (x : Albert) : ℝ := x.d1 + x.d2 + x.d3

def quadratic (x : Albert) : ℝ :=
  x.d1 * x.d2 + x.d2 * x.d3 + x.d3 * x.d1
    - Octonion.normSq x.z1 - Octonion.normSq x.z2 - Octonion.normSq x.z3

def determinant (x : Albert) : ℝ :=
  x.d1 * x.d2 * x.d3
    - x.d1 * Octonion.normSq x.z1
    - x.d2 * Octonion.normSq x.z2
    - x.d3 * Octonion.normSq x.z3
    + 2 * (Octonion.mul x.z1 (Octonion.mul x.z2 x.z3)).c0

def square (x : Albert) : Albert := jordan x x
def cube (x : Albert) : Albert := jordan x (square x)

def adjoint (x : Albert) : Albert :=
  ⟨x.d2 * x.d3 - Octonion.normSq x.z1,
   x.d3 * x.d1 - Octonion.normSq x.z2,
   x.d1 * x.d2 - Octonion.normSq x.z3,
   Octonion.add (Octonion.conj (Octonion.mul x.z2 x.z3)) (Octonion.scale (-x.d1) x.z1),
   Octonion.add (Octonion.conj (Octonion.mul x.z3 x.z1)) (Octonion.scale (-x.d2) x.z2),
   Octonion.add (Octonion.conj (Octonion.mul x.z1 x.z2)) (Octonion.scale (-x.d3) x.z3)⟩

def toMatrix (x : Albert) : Fin 3 → Fin 3 → Octonion :=
  ![![Octonion.ofReal x.d1, x.z3, Octonion.conj x.z2],
    ![Octonion.conj x.z3, Octonion.ofReal x.d2, x.z1],
    ![x.z2, Octonion.conj x.z1, Octonion.ofReal x.d3]]

def matrixMul (A B : Fin 3 → Fin 3 → Octonion) : Fin 3 → Fin 3 → Octonion :=
  fun i j => Octonion.add
    (Octonion.add (Octonion.mul (A i 0) (B 0 j)) (Octonion.mul (A i 1) (B 1 j)))
    (Octonion.mul (A i 2) (B 2 j))

def matrixJordan (A B : Fin 3 → Fin 3 → Octonion) : Fin 3 → Fin 3 → Octonion :=
  fun i j => Octonion.scale (1 / 2) (Octonion.add (matrixMul A B i j) (matrixMul B A i j))

theorem toMatrix_injective : Function.Injective toMatrix := by
  intro x y h
  apply Albert.ext
  · exact congrArg (fun M => (M 0 0).c0) h
  · exact congrArg (fun M => (M 1 1).c0) h
  · exact congrArg (fun M => (M 2 2).c0) h
  · exact congrArg (fun M => M 1 2) h
  · exact congrArg (fun M => M 2 0) h
  · exact congrArg (fun M => M 0 1) h

theorem toMatrix_hermitian (x : Albert) (i j : Fin 3) :
    toMatrix x i j = Octonion.conj (toMatrix x j i) := by
  fin_cases i <;> fin_cases j <;> apply Octonion.ext <;> simp [toMatrix, Octonion.conj,
    Octonion.ofReal]

set_option maxHeartbeats 1600000 in
theorem toMatrix_jordan (x y : Albert) :
    toMatrix (jordan x y) = matrixJordan (toMatrix x) (toMatrix y) := by
  funext i j
  fin_cases i <;> fin_cases j <;>
    simp only [toMatrix, matrixJordan, matrixMul, Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.cons_val_succ', Matrix.cons_val_zero', Matrix.cons_val_fin_one] <;>
    apply Octonion.ext <;>
    dsimp [jordan, Octonion.scale, Octonion.add,
      Octonion.mul, Octonion.conj, Octonion.ofReal, Octonion.inner] <;> ring

theorem jordan_comm (x y : Albert) : jordan x y = jordan y x := by
  ext <;>
    dsimp [jordan, Octonion.scale, Octonion.add, Octonion.conj, Octonion.mul,
      Octonion.inner] <;> ring

theorem quadratic_trace (x : Albert) :
    2 * quadratic x = trace x ^ 2 - trace (square x) := by
  dsimp [quadratic, trace, square, jordan, Octonion.inner, Octonion.normSq]
  ring

set_option maxHeartbeats 800000 in
theorem adjoint_eq (x : Albert) :
    adjoint x = add (sub (square x) (scale (trace x) x)) (scale (quadratic x) one) := by
  ext <;>
    dsimp [adjoint, add, sub, square, jordan, scale, trace, quadratic, one,
      Octonion.scale, Octonion.add, Octonion.neg, Octonion.conj, Octonion.mul,
      Octonion.inner, Octonion.normSq, Octonion.zero] <;> ring

set_option maxHeartbeats 1600000 in
theorem jordan_adjoint (x : Albert) :
    jordan x (adjoint x) = scale (determinant x) one := by
  ext <;>
    dsimp [jordan, adjoint, scale, determinant, one, Octonion.scale, Octonion.add,
      Octonion.conj, Octonion.mul, Octonion.inner, Octonion.normSq, Octonion.zero] <;> ring

set_option maxHeartbeats 1600000 in
theorem cayley_hamilton (x : Albert) :
    sub (add (sub (cube x) (scale (trace x) (square x))) (scale (quadratic x) x))
      (scale (determinant x) one) = zero := by
  ext <;>
    dsimp [sub, add, cube, square, jordan, scale, trace, quadratic, determinant, one, zero,
      Octonion.scale, Octonion.add, Octonion.neg, Octonion.conj, Octonion.mul,
      Octonion.inner, Octonion.normSq, Octonion.zero] <;> ring

end Albert
end CHO
