module

public import Mathlib.Basic.Real.Basic
public import Mathlib.Tactic.Ext
public import Mathlib.Tactic.NormNum
public import Mathlib.Tactic.Ring

@[expose] public section

namespace CHO

@[ext]
structure Octonion where
  c0 : ℝ
  c1 : ℝ
  c2 : ℝ
  c3 : ℝ
  c4 : ℝ
  c5 : ℝ
  c6 : ℝ
  c7 : ℝ

namespace Octonion

def zero : Octonion := ⟨0, 0, 0, 0, 0, 0, 0, 0⟩
def ofReal (r : ℝ) : Octonion := ⟨r, 0, 0, 0, 0, 0, 0, 0⟩

def add (a b : Octonion) : Octonion :=
  ⟨a.c0 + b.c0, a.c1 + b.c1, a.c2 + b.c2, a.c3 + b.c3,
   a.c4 + b.c4, a.c5 + b.c5, a.c6 + b.c6, a.c7 + b.c7⟩

def neg (a : Octonion) : Octonion :=
  ⟨-a.c0, -a.c1, -a.c2, -a.c3, -a.c4, -a.c5, -a.c6, -a.c7⟩

def scale (r : ℝ) (a : Octonion) : Octonion :=
  ⟨r * a.c0, r * a.c1, r * a.c2, r * a.c3,
   r * a.c4, r * a.c5, r * a.c6, r * a.c7⟩

def conj (a : Octonion) : Octonion :=
  ⟨a.c0, -a.c1, -a.c2, -a.c3, -a.c4, -a.c5, -a.c6, -a.c7⟩

-- Oriented Fano lines: 123, 145, 176, 246, 257, 347, 365.
def mul (a b : Octonion) : Octonion :=
  ⟨a.c0 * b.c0 - a.c1 * b.c1 - a.c2 * b.c2 - a.c3 * b.c3
      - a.c4 * b.c4 - a.c5 * b.c5 - a.c6 * b.c6 - a.c7 * b.c7,
   a.c0 * b.c1 + a.c1 * b.c0 + a.c2 * b.c3 - a.c3 * b.c2
      + a.c4 * b.c5 - a.c5 * b.c4 + a.c7 * b.c6 - a.c6 * b.c7,
   a.c0 * b.c2 + a.c2 * b.c0 + a.c3 * b.c1 - a.c1 * b.c3
      + a.c4 * b.c6 - a.c6 * b.c4 + a.c5 * b.c7 - a.c7 * b.c5,
   a.c0 * b.c3 + a.c3 * b.c0 + a.c1 * b.c2 - a.c2 * b.c1
      + a.c4 * b.c7 - a.c7 * b.c4 + a.c6 * b.c5 - a.c5 * b.c6,
   a.c0 * b.c4 + a.c4 * b.c0 + a.c5 * b.c1 - a.c1 * b.c5
      + a.c6 * b.c2 - a.c2 * b.c6 + a.c7 * b.c3 - a.c3 * b.c7,
   a.c0 * b.c5 + a.c5 * b.c0 + a.c1 * b.c4 - a.c4 * b.c1
      + a.c7 * b.c2 - a.c2 * b.c7 + a.c3 * b.c6 - a.c6 * b.c3,
   a.c0 * b.c6 + a.c6 * b.c0 + a.c1 * b.c7 - a.c7 * b.c1
      + a.c2 * b.c4 - a.c4 * b.c2 + a.c5 * b.c3 - a.c3 * b.c5,
   a.c0 * b.c7 + a.c7 * b.c0 + a.c6 * b.c1 - a.c1 * b.c6
      + a.c2 * b.c5 - a.c5 * b.c2 + a.c3 * b.c4 - a.c4 * b.c3⟩

def inner (a b : Octonion) : ℝ :=
  a.c0 * b.c0 + a.c1 * b.c1 + a.c2 * b.c2 + a.c3 * b.c3
    + a.c4 * b.c4 + a.c5 * b.c5 + a.c6 * b.c6 + a.c7 * b.c7

def normSq (a : Octonion) : ℝ :=
  a.c0 ^ 2 + a.c1 ^ 2 + a.c2 ^ 2 + a.c3 ^ 2
    + a.c4 ^ 2 + a.c5 ^ 2 + a.c6 ^ 2 + a.c7 ^ 2

def basis (i : Fin 8) : Octonion :=
  ⟨if i = 0 then 1 else 0, if i = 1 then 1 else 0,
   if i = 2 then 1 else 0, if i = 3 then 1 else 0,
   if i = 4 then 1 else 0, if i = 5 then 1 else 0,
   if i = 6 then 1 else 0, if i = 7 then 1 else 0⟩

theorem conj_conj (a : Octonion) : conj (conj a) = a := by
  apply Octonion.ext <;> simp [conj]

theorem conj_mul (a b : Octonion) : conj (mul a b) = mul (conj b) (conj a) := by
  apply Octonion.ext <;> dsimp [conj, mul] <;> ring

theorem mul_conj (a : Octonion) : mul a (conj a) = ofReal (normSq a) := by
  apply Octonion.ext <;> dsimp [mul, conj, ofReal, normSq] <;> ring

theorem conj_mul_self (a : Octonion) : mul (conj a) a = ofReal (normSq a) := by
  apply Octonion.ext <;> dsimp [mul, conj, ofReal, normSq] <;> ring

theorem normSq_mul (a b : Octonion) : normSq (mul a b) = normSq a * normSq b := by
  dsimp [normSq, mul]
  ring

theorem real_mul_assoc (a b c : Octonion) :
    (mul (mul a b) c).c0 = (mul a (mul b c)).c0 := by
  dsimp [mul]
  ring

theorem left_alternative (a b : Octonion) : mul (mul a a) b = mul a (mul a b) := by
  apply Octonion.ext <;> dsimp [mul] <;> ring

theorem right_alternative (a b : Octonion) : mul (mul a b) b = mul a (mul b b) := by
  apply Octonion.ext <;> dsimp [mul] <;> ring

end Octonion
end CHO
