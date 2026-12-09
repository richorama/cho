module

public import Mathlib.Tactic

@[expose] public section

noncomputable section

namespace CHO

structure SignedPermutation3 where
  perm : Fin 3 ≃ Fin 3
  sign : Fin 3 → ℝ
  sign_sq : ∀ i, sign i ^ 2 = 1

def signedPermute3 (g : SignedPermutation3) (x : Fin 3 → ℝ) : Fin 3 → ℝ :=
  fun i => g.sign i * x (g.perm i)

def sphereNormSq3 (x : Fin 3 → ℝ) : ℝ :=
  ∑ i, x i ^ 2

def quarticPotential3 (x : Fin 3 → ℝ) : ℝ :=
  ∑ i, x i ^ 4

theorem sign_fourth_eq_one (g : SignedPermutation3) (i : Fin 3) :
    g.sign i ^ 4 = 1 := by
  nlinarith [g.sign_sq i]

theorem sphereNormSq3_signedPermute (g : SignedPermutation3)
    (x : Fin 3 → ℝ) :
    sphereNormSq3 (signedPermute3 g x) = sphereNormSq3 x := by
  unfold sphereNormSq3 signedPermute3
  calc
    (∑ i, (g.sign i * x (g.perm i)) ^ 2) =
        ∑ i, x (g.perm i) ^ 2 := by
          apply Finset.sum_congr rfl
          intro i hi
          rw [mul_pow, g.sign_sq]
          ring
    _ = ∑ i, x i ^ 2 := Equiv.sum_comp g.perm (fun i => x i ^ 2)

theorem quarticPotential3_signedPermute (g : SignedPermutation3)
    (x : Fin 3 → ℝ) :
    quarticPotential3 (signedPermute3 g x) = quarticPotential3 x := by
  unfold quarticPotential3 signedPermute3
  calc
    (∑ i, (g.sign i * x (g.perm i)) ^ 4) =
        ∑ i, x (g.perm i) ^ 4 := by
          apply Finset.sum_congr rfl
          intro i hi
          rw [mul_pow, sign_fourth_eq_one]
          ring
    _ = ∑ i, x i ^ 4 := Equiv.sum_comp g.perm (fun i => x i ^ 4)

def axisPoint3 : Fin 3 → ℝ := ![1, 0, 0]

def mixedPoint3 : Fin 3 → ℝ := ![3 / 5, 4 / 5, 0]

theorem axisPoint3_on_sphere : sphereNormSq3 axisPoint3 = 1 := by
  norm_num [sphereNormSq3, axisPoint3, Fin.sum_univ_succ]

theorem mixedPoint3_on_sphere : sphereNormSq3 mixedPoint3 = 1 := by
  norm_num [sphereNormSq3, mixedPoint3, Fin.sum_univ_succ]

theorem quarticPotential3_axis : quarticPotential3 axisPoint3 = 1 := by
  norm_num [quarticPotential3, axisPoint3, Fin.sum_univ_succ]

theorem quarticPotential3_mixed :
    quarticPotential3 mixedPoint3 = 337 / 625 := by
  norm_num [quarticPotential3, mixedPoint3, Fin.sum_univ_succ]

theorem quarticPotential3_not_constant_on_sphere :
    ∃ x y : Fin 3 → ℝ,
      sphereNormSq3 x = 1 ∧ sphereNormSq3 y = 1 ∧
        quarticPotential3 x ≠ quarticPotential3 y := by
  refine ⟨axisPoint3, mixedPoint3, axisPoint3_on_sphere, mixedPoint3_on_sphere, ?_⟩
  rw [quarticPotential3_axis, quarticPotential3_mixed]
  norm_num

end CHO
