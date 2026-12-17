module

public import CHO.BerryDeterminant
public import Mathlib.Analysis.Matrix.Normed
public import Mathlib.LinearAlgebra.Matrix.Trace

@[expose] public section

noncomputable section
open scoped Matrix Matrix.Norms.Frobenius

namespace CHO

/-- The kernel of a normalized ray; the normalized link score can also use
this matrix for unnormalized representatives. -/
def berryRayKernel {n : ℕ} (v : Fin n → ℂ) : Matrix (Fin n) (Fin n) ℂ :=
  Matrix.vecMulVec v (star v)

theorem berryRayKernel_phase {n : ℕ} (z : Circle) (v : Fin n → ℂ) :
    berryRayKernel ((z : ℂ) • v) = berryRayKernel v := by
  have hz : (z : ℂ) * star (z : ℂ) = 1 := by
    rw [Complex.star_def, Complex.mul_conj, ← Complex.sq_norm, Circle.norm_coe]
    norm_num
  ext i j
  change ((z : ℂ) * v i) * star ((z : ℂ) * v j) = v i * star (v j)
  rw [star_mul]
  calc
    _ = ((z : ℂ) * star (z : ℂ)) * (v i * star (v j)) := by ring
    _ = _ := by rw [hz, one_mul]

/-- The normalized trace-alignment score of the projector link action. -/
def berryInformationLink {n : ℕ} (P K : Matrix (Fin n) (Fin n) ℂ) : ℝ :=
  Real.log ((Matrix.trace (P * K)).re / (‖P‖ * ‖K‖))

theorem berryInformationLink_central_twist {n : ℕ}
    (P T : Matrix (Fin n) (Fin n) ℂ) (v : Fin n → ℂ) (z : Circle) :
    berryInformationLink P (berryRayKernel (((z : ℂ) • T).mulVec v)) =
      berryInformationLink P (berryRayKernel (T.mulVec v)) := by
  rw [Matrix.smul_mulVec, berryRayKernel_phase]

/-- Link normalization also cancels a positive rescaling of the transition
operator; fixing its trace is a separate constraint. -/
theorem berryInformationLink_positive_scale {n : ℕ}
    (P K : Matrix (Fin n) (Fin n) ℂ) (a : ℝ) (ha : 0 < a) :
    berryInformationLink (a • P) K = berryInformationLink P K := by
  have ha0 : a ≠ 0 := ne_of_gt ha
  simp only [berryInformationLink, Matrix.smul_mul, Matrix.trace_smul, norm_smul,
    Real.norm_eq_abs, abs_of_pos ha, Complex.real_smul, Complex.mul_re,
    Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero, mul_assoc]
  rw [mul_div_mul_left _ _ ha0]

/-- The constant north-chart equatorial propagator for an angle increment `t`. -/
def berryEquatorPropagator (w : Fin 432 → ℝ) (c t : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => (Circle.exp (t * ((w i + c) / 2)) : ℂ)

theorem berryEquatorPropagator_parallel (w : Fin 432 → ℝ) (c t : ℝ) (i : Fin 432) :
    HasDerivAt (fun s => berryEquatorPropagator w c s i i)
      (-(berryEquatorCentralShiftRate w c i t : ℂ) * Complex.I *
        berryEquatorPropagator w c t i i) t := by
  simpa only [berryEquatorPropagator, Matrix.diagonal_apply_eq, berryEquatorRate_eq,
    berryEquatorCentralShiftRate, neg_div] using berryEquator_parallel (fun i => w i + c) i t

theorem berryEquatorPropagator_endpoint (w : Fin 432 → ℝ) (c : ℝ) :
    berryEquatorPropagator w c (2 * Real.pi) = berryEquatorCentralShiftHolonomy w c := by
  simp only [berryEquatorPropagator, berryEquatorCentralShiftHolonomy,
    berryEquatorCentralShiftIntegral]
  congr 1
  funext i
  congr 2
  ring

theorem berryEquatorPropagator_central_twist (w : Fin 432 → ℝ) (c t : ℝ) :
    berryEquatorPropagator w c t =
      (Circle.exp (t * (c / 2)) : ℂ) • berryEquatorPropagator w 0 t := by
  rw [berryEquatorPropagator, berryEquatorPropagator, ← Matrix.diagonal_smul]
  congr 1
  funext i
  have h : t * ((w i + c) / 2) = t * (c / 2) + t * ((w i + 0) / 2) := by ring
  rw [h, Circle.exp_add, Circle.coe_mul]
  rfl

/-- Every transported-projector link score is the same for two equatorial
connections with opposite determinant holonomy. -/
theorem berryInformationLink_det_nonselection :
    (∀ (P : Matrix (Fin 432) (Fin 432) ℂ) (v : Fin 432 → ℂ) (t : ℝ),
      berryInformationLink P (berryRayKernel ((berryEquatorPropagator
        berrySparseWeight (1 / 432) t).mulVec v)) =
      berryInformationLink P (berryRayKernel ((berryEquatorPropagator
        berrySparseWeight 0 t).mulVec v))) ∧
      (berryEquatorPropagator berrySparseWeight 0 (2 * Real.pi)).det = -1 ∧
      (berryEquatorPropagator berrySparseWeight (1 / 432) (2 * Real.pi)).det = 1 := by
  refine ⟨?_, ?_⟩
  · intro P v t
    rw [berryEquatorPropagator_central_twist]
    exact berryInformationLink_central_twist P _ v _
  · simp only [berryEquatorPropagator_endpoint]
    exact berryEquatorCentralShift_det_switch

/-- The same clutching family even admits identity holonomy, so minimizing
distance to the identity without a determinant constraint cannot select a
nonzero phase. -/
theorem berryEquatorPropagator_can_be_identity :
    berryEquatorPropagator (fun _ => 1 / 432) (-(1 / 432)) (2 * Real.pi) = 1 := by
  simp [berryEquatorPropagator]

/-- The projected reference form is exchanged between charts by the Albert
half-turn `(x,y,z) ↦ (x,-y,-z)`. -/
theorem berryProjectedReference_halfTurn (x y z dx dy : ℝ) :
    berrySouthForm x (-y) (-z) dx (-dy) = berryNorthForm x y z dx dy := by
  have h : berryAzimuth x (-y) dx (-dy) = -berryAzimuth x y dx dy := by
    unfold berryAzimuth
    ring
  rw [berrySouthForm, berryNorthForm, h, neg_neg, sub_neg_eq_add]

/-- Projecting the trivial ambient derivative gives the sparse Berry
holonomy, not a phase shared by all carrier modes. -/
theorem berryProjectedReference_equator :
    berryEquatorHolonomy berrySparseWeight =
      Matrix.diagonal (fun i => if i = 0 then (-1 : ℂ) else 1) ∧
      (berryEquatorHolonomy berrySparseWeight).det = -1 ∧
      berryEquatorRms berrySparseWeight = Real.pi / Real.sqrt 432 := by
  refine ⟨?_, berryEquatorHolonomy_det _ berrySparseWeight_sum, berryEquator_sparse_rms⟩
  rw [berryEquatorHolonomy_eq]
  congr 1
  funext i
  by_cases hi : i = 0 <;>
    simp [berrySparseWeight, hi, Circle.coe_exp, Complex.exp_pi_mul_I]

end CHO
