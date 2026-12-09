module

public import CHO.Albert
public import Mathlib.LinearAlgebra.Pi

@[expose] public section

noncomputable section

namespace CHO.Albert

instance : Zero Albert := ⟨zero⟩
instance : Add Albert := ⟨add⟩
instance : Neg Albert := ⟨fun x => sub zero x⟩
instance : SMul ℝ Albert := ⟨scale⟩

instance : AddCommGroup Albert where
  nsmul := nsmulRec
  zsmul := zsmulRec
  add_assoc a b c := by
    change add (add a b) c = add a (add b c)
    apply Albert.ext <;> (try apply Octonion.ext) <;> dsimp [add, Octonion.add] <;> ring
  zero_add a := by
    change add zero a = a
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      simp [add, zero, Octonion.add, Octonion.zero]
  add_zero a := by
    change add a zero = a
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      simp [add, zero, Octonion.add, Octonion.zero]
  neg_add_cancel a := by
    change add (sub zero a) a = zero
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      simp [add, sub, zero, Octonion.add, Octonion.neg, Octonion.zero]
  add_comm a b := by
    change add a b = add b a
    apply Albert.ext <;> (try apply Octonion.ext) <;> dsimp [add, Octonion.add] <;> ring

instance : Module ℝ Albert where
  one_smul a := by
    change scale 1 a = a
    apply Albert.ext <;> (try apply Octonion.ext) <;> simp [scale, Octonion.scale]
  mul_smul r s a := by
    change scale (r * s) a = scale r (scale s a)
    apply Albert.ext <;> (try apply Octonion.ext) <;> dsimp [scale, Octonion.scale] <;> ring
  smul_zero r := by
    change scale r zero = zero
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      simp [scale, zero, Octonion.scale, Octonion.zero]
  smul_add r a b := by
    change scale r (add a b) = add (scale r a) (scale r b)
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      dsimp [scale, add, Octonion.scale, Octonion.add] <;> ring
  add_smul r s a := by
    change scale (r + s) a = add (scale r a) (scale s a)
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      dsimp [scale, add, Octonion.scale, Octonion.add] <;> ring
  zero_smul a := by
    change scale 0 a = zero
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      simp [scale, zero, Octonion.scale, Octonion.zero]

def leftMul (x : Albert) : Albert →ₗ[ℝ] Albert where
  toFun := jordan x
  map_add' y z := by
    change jordan x (add y z) = add (jordan x y) (jordan x z)
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      dsimp [jordan, add, Octonion.scale, Octonion.add, Octonion.conj, Octonion.mul,
        Octonion.inner] <;> ring
  map_smul' r y := by
    change jordan x (scale r y) = scale r (jordan x y)
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      dsimp [jordan, scale, Octonion.scale, Octonion.add, Octonion.conj, Octonion.mul,
        Octonion.inner] <;> ring

theorem leftMul_apply (x y : Albert) : leftMul x y = jordan x y := rfl

theorem add_eq_add (x y : Albert) : add x y = x + y := rfl
theorem scale_eq_smul (r : ℝ) (x : Albert) : scale r x = r • x := rfl

theorem sub_eq_sub (x y : Albert) : sub x y = x - y := by
  change sub x y = add x (sub zero y)
  apply Albert.ext <;> (try apply Octonion.ext) <;>
    dsimp [sub, add, zero, Octonion.add, Octonion.neg, Octonion.zero] <;> ring

theorem jordan_one (x : Albert) : jordan x one = x := by
  apply Albert.ext <;> (try apply Octonion.ext) <;>
    simp [jordan, one, Octonion.scale, Octonion.add, Octonion.conj, Octonion.mul,
      Octonion.inner, Octonion.zero] <;> ring

end CHO.Albert
