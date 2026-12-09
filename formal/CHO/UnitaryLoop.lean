module

public import Mathlib.Analysis.CStarAlgebra.Unitary.Connected
public import Mathlib.Analysis.CStarAlgebra.Matrix
public import Mathlib.Analysis.Normed.Module.Connected
public import Mathlib.AlgebraicTopology.FundamentalGroupoid.SimplyConnected
public import Mathlib.LinearAlgebra.UnitaryGroup
public import Mathlib.LinearAlgebra.Eigenspace.Matrix
public import Mathlib.Topology.Instances.Matrix
public import Mathlib.Topology.Covering.FundamentalGroupCircle
public import Mathlib.Topology.Homotopy.Product
public import Mathlib.Topology.Algebra.Star.Unitary
public import Mathlib.Analysis.Complex.Circle
public import Mathlib.Analysis.SpecialFunctions.Complex.Circle

@[expose] public section

noncomputable section

open unitInterval

namespace CHO

variable {A : Type*} [CStarAlgebra A]

/-- Rebase a loop in a topological group at the identity by right translation. -/
def basedLoop_normalize {G : Type*} [Group G] [TopologicalSpace G] [ContinuousMul G]
    {g : G} (γ : Path g g) : Path (1 : G) 1 :=
  (γ.mul (Path.refl g⁻¹)).cast (mul_inv_cancel g).symm (mul_inv_cancel g).symm

/-- Rebase a loop at the identity by left translation. -/
def basedLoop_normalizeLeft {G : Type*} [Group G] [TopologicalSpace G] [ContinuousMul G]
    {g : G} (γ : Path g g) : Path (1 : G) 1 :=
  ((Path.refl g⁻¹).mul γ).cast (inv_mul_cancel g).symm (inv_mul_cancel g).symm

/-- A periodic family of loops gives a based homotopy after normalizing each
loop at its possibly moving basepoint. -/
theorem basedLoop_homotopic_of_periodic_family
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (f : C(I × I, G)) (γ δ : Path (1 : G) 1)
    (hperiodic : ∀ u, f (u, 1) = f (u, 0))
    (hfirst : ∀ t, γ t = (f (0, 0))⁻¹ * f (0, t))
    (hlast : ∀ t, δ t = (f (1, 0))⁻¹ * f (1, t)) :
    Path.Homotopic γ δ := by
  have H : Path.Homotopy γ δ := {
    toFun z := (f (z.1, 0))⁻¹ * f z
    continuous_toFun := by fun_prop
    map_zero_left t := (hfirst t).symm
    map_one_left t := (hlast t).symm
    prop' u t ht := by
      rcases ht with ht | ht
      · subst t
        simp
      · subst t
        simp [hperiodic] }
  exact ⟨H⟩

/-- A continuous periodic family that begins with a constant loop contracts
its normalized endpoint loop. -/
theorem basedLoop_nullhomotopic_of_periodic_family
    {G : Type*} [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
    (f : C(I × I, G)) (γ : Path (1 : G) 1)
    (hstart : ∀ t, f (0, t) = f (0, 0))
    (hperiodic : ∀ u, f (u, 1) = f (u, 0))
    (hend : ∀ t, γ t = (f (1, 0))⁻¹ * f (1, t)) :
    Path.Homotopic γ (Path.refl (1 : G)) := by
  have h := basedLoop_homotopic_of_periodic_family f (Path.refl (1 : G)) γ
    hperiodic (fun t => by simp [hstart]) hend
  exact h.symm

/-- Every based unitary loop inside the principal-logarithm ball is nullhomotopic. -/
theorem unitaryLoop_nullhomotopic_of_in_ball (γ : Path (1 : unitary A) 1)
    (hball : ∀ t, dist (γ t) (1 : unitary A) < 2) :
    Path.Homotopic γ (Path.refl (1 : unitary A)) := by
  let e := (Unitary.openPartialHomeomorph (A := A)).toHomeomorphSourceTarget
  let : ContractibleSpace (Metric.ball (0 : selfAdjoint A) Real.pi) :=
    Metric.contractibleSpace_ball Real.pi_pos
  have : SimplyConnectedSpace (Unitary.openPartialHomeomorph (A := A)).target := by
    change SimplyConnectedSpace (Metric.ball (0 : selfAdjoint A) Real.pi)
    infer_instance
  have hsc : IsSimplyConnected (Metric.ball (1 : unitary A) 2) := by
    change SimplyConnectedSpace (Unitary.openPartialHomeomorph (A := A)).source
    exact e.toHomotopyEquiv.simplyConnectedSpace
  have h := (isSimplyConnected_iff_exists_homotopy_refl_forall_mem.mp hsc).2
  obtain ⟨H, _⟩ := h 1 γ (fun t => hball t)
  exact ⟨H⟩

/-- A non-nullhomotopic unitary loop reaches the spectral cut at `-1`. -/
theorem unitaryLoop_nontrivial_meets_spectral_cut (γ : Path (1 : unitary A) 1)
    (hnontrivial : ¬ Path.Homotopic γ (Path.refl (1 : unitary A))) :
    ∃ t, (-1 : ℂ) ∈ spectrum ℂ (γ t : A) := by
  have hcut : ∃ t, (2 : ℝ) ≤ dist (γ t) (1 : unitary A) := by
    by_contra h
    apply hnontrivial
    apply unitaryLoop_nullhomotopic_of_in_ball γ
    intro t
    exact lt_of_not_ge (not_exists.mp h t)
  obtain ⟨t, ht⟩ := hcut
  refine ⟨t, ?_⟩
  by_contra h
  have hlt : ‖(γ t : A) - 1‖ < 2 :=
    (Unitary.norm_sub_one_lt_two_iff (γ t).2).2 h
  exact (not_lt_of_ge ht) (by simpa [Subtype.dist_eq, dist_eq_norm] using hlt)

open scoped Matrix.Norms.L2Operator

/-- Determinant of a unitary matrix, as a scalar unitary. -/
def unitaryMatrixDet {n : ℕ} (u : unitary (Matrix (Fin n) (Fin n) ℂ)) : unitary ℂ :=
  ⟨(u : Matrix (Fin n) (Fin n) ℂ).det, Matrix.det_of_mem_unitary u.2⟩

theorem continuous_unitaryMatrixDet {n : ℕ} : Continuous (unitaryMatrixDet (n := n)) := by
  exact continuous_subtype_val.matrix_det.subtype_mk _

@[simp] theorem unitaryMatrixDet_one {n : ℕ} :
    unitaryMatrixDet (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) = 1 := by
  apply Subtype.ext
  simp [unitaryMatrixDet]

/-- Embed a scalar unitary in the first diagonal entry, leaving all other
entries equal to one. -/
def unitaryMatrixFirstPhase {n : ℕ} (z : unitary ℂ) :
    unitary (Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ) :=
  ⟨Matrix.diagonal (fun i => if i = 0 then (z : ℂ) else 1), by
    rw [Matrix.diagonal_mem_unitary, Pi.mem_unitary_iff]
    intro i
    by_cases h : i = 0 <;> simp [h, z.property]⟩

theorem continuous_unitaryMatrixFirstPhase {n : ℕ} :
    Continuous (unitaryMatrixFirstPhase (n := n)) := by
  apply Continuous.subtype_mk
  apply Continuous.matrix_diagonal
  apply continuous_pi
  intro i
  by_cases h : i = 0
  · simpa [unitaryMatrixFirstPhase, h] using
      (continuous_subtype_val : Continuous (fun z : unitary ℂ => (z : ℂ)))
  · simpa [unitaryMatrixFirstPhase, h] using
      (continuous_const : Continuous (fun _ : unitary ℂ => (1 : ℂ)))

@[simp] theorem unitaryMatrixFirstPhase_one {n : ℕ} :
    unitaryMatrixFirstPhase (n := n) 1 = 1 := by
  apply Subtype.ext
  simp [unitaryMatrixFirstPhase]

@[simp] theorem unitaryMatrixFirstPhase_det {n : ℕ} (z : unitary ℂ) :
    unitaryMatrixDet (unitaryMatrixFirstPhase (n := n) z) = z := by
  apply Subtype.ext
  simp [unitaryMatrixDet, unitaryMatrixFirstPhase, Matrix.det_diagonal]

/-- A matrix-unitary loop with non-nullhomotopic determinant reaches the `-1` cut. -/
theorem unitaryMatrixLoop_nontrivial_det_meets_spectral_cut {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (h : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1))) :
    ∃ t, (-1 : ℂ) ∈ spectrum ℂ (γ t : Matrix (Fin n) (Fin n) ℂ) := by
  apply unitaryLoop_nontrivial_meets_spectral_cut γ
  intro hnull
  apply h
  have hm := hnull.map ⟨unitaryMatrixDet, continuous_unitaryMatrixDet⟩
  have hrefl : (Path.refl (1 : unitary (Matrix (Fin n) (Fin n) ℂ))).map
      continuous_unitaryMatrixDet = Path.refl (unitaryMatrixDet 1) := by
    ext t
    rfl
  rw [hrefl] at hm
  exact hm

/-- A nontrivial determinant loop sends some nonzero vector to its antipode. -/
theorem unitaryMatrixLoop_nontrivial_det_has_antipode {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (h : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1))) :
    ∃ t v, v ≠ 0 ∧ (γ t : Matrix (Fin n) (Fin n) ℂ).mulVec v = -v := by
  obtain ⟨t, ht⟩ := unitaryMatrixLoop_nontrivial_det_meets_spectral_cut γ h
  have ht' : (-1 : ℂ) ∈ spectrum ℂ (γ t : Matrix (Fin n) (Fin n) ℂ).toLin' := by
    simpa using ht
  obtain ⟨v, hv⟩ := (Module.End.hasEigenvalue_iff_mem_spectrum.mpr ht').exists_hasEigenvector
  refine ⟨t, v, hv.2, ?_⟩
  simpa using hv.apply_eq_smul

/-- Regard a complex unitary as a point of the unit circle. -/
def unitaryComplexToCircle (z : unitary ℂ) : Circle :=
  ⟨z, mem_sphere_zero_iff_norm.mpr (CStarRing.norm_coe_unitary z)⟩

theorem continuous_unitaryComplexToCircle : Continuous unitaryComplexToCircle :=
  continuous_subtype_val.subtype_mk _

/-- The unit circle and the complex unitary group are homeomorphic. -/
def unitaryComplexCircleHomeomorph : unitary ℂ ≃ₜ Circle where
  toFun := unitaryComplexToCircle
  invFun z := ⟨z, by
    have h : star (z : ℂ) = ((z⁻¹ : Circle) : ℂ) := by
      simpa using (Circle.coe_inv_eq_conj z).symm
    rw [Unitary.mem_iff, h, ← Circle.coe_mul, ← Circle.coe_mul]
    simp⟩
  left_inv _ := Subtype.ext rfl
  right_inv _ := Subtype.ext rfl
  continuous_toFun := continuous_unitaryComplexToCircle
  continuous_invFun := by fun_prop

/-- The unitary phase expressed in the additive `2π`-circle. -/
def unitaryComplexToAngle (z : unitary ℂ) : AddCircle (2 * Real.pi) :=
  AddCircle.homeomorphCircle'.symm (unitaryComplexToCircle z)

theorem continuous_unitaryComplexToAngle : Continuous unitaryComplexToAngle :=
  AddCircle.homeomorphCircle'.symm.continuous.comp
    continuous_unitaryComplexToCircle

theorem unitaryComplexToAngle_one : unitaryComplexToAngle 1 = 0 := by
  let e := AddCircle.homeomorphCircle'
  apply e.injective
  change e (e.symm (unitaryComplexToCircle 1)) = e 0
  rw [e.apply_symm_apply]
  have he : e 0 = 1 := by
    change AddCircle.homeomorphCircle' ((0 : ℝ) : AddCircle (2 * Real.pi)) = 1
    rw [AddCircle.homeomorphCircle'_apply_mk, Circle.exp_zero]
  rw [he]
  exact Subtype.ext rfl

/-- Convert an additive angle to the corresponding complex unitary. -/
def angleToUnitaryComplex (x : AddCircle (2 * Real.pi)) : unitary ℂ :=
  unitaryComplexCircleHomeomorph.symm (AddCircle.homeomorphCircle' x)

theorem continuous_angleToUnitaryComplex : Continuous angleToUnitaryComplex :=
  unitaryComplexCircleHomeomorph.symm.continuous.comp AddCircle.homeomorphCircle'.continuous

@[simp] theorem angleToUnitaryComplex_zero : angleToUnitaryComplex 0 = 1 := by
  apply Subtype.ext
  change (AddCircle.homeomorphCircle' ((0 : ℝ) : AddCircle (2 * Real.pi)) : ℂ) = 1
  rw [AddCircle.homeomorphCircle'_apply_mk, Circle.exp_zero]
  rfl

local instance : Fact (0 < 2 * Real.pi) := ⟨by positivity⟩

/-- The winding of a based complex-unitary loop. -/
def unitaryComplexLoopWinding (γ : Path (1 : unitary ℂ) 1) : ℤ :=
  let p : Path (0 : AddCircle (2 * Real.pi)) 0 :=
    (γ.map continuous_unitaryComplexToAngle).cast
      unitaryComplexToAngle_one.symm unitaryComplexToAngle_one.symm
  AddCircle.windingNumber (FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk p))

/-- Winding is invariant under based homotopy. -/
theorem unitaryComplexLoopWinding_eq_of_homotopic
    (γ δ : Path (1 : unitary ℂ) 1) (h : Path.Homotopic γ δ) :
    unitaryComplexLoopWinding γ = unitaryComplexLoopWinding δ := by
  obtain ⟨H⟩ := h.map ⟨unitaryComplexToAngle, continuous_unitaryComplexToAngle⟩
  have hcast := H.pathCast unitaryComplexToAngle_one.symm unitaryComplexToAngle_one.symm
  have hq := Path.Homotopic.Quotient.eq.mpr ⟨hcast⟩
  exact congrArg (fun q => AddCircle.windingNumber (FundamentalGroup.fromPath q)) hq

/-- Multiplication by a nullhomotopic based scalar loop does not change the
homotopy class. -/
theorem unitaryComplexLoop_mul_nullhomotopic
    (α β : Path (1 : unitary ℂ) 1)
    (hα : Path.Homotopic α (Path.refl (1 : unitary ℂ))) :
    Path.Homotopic ((α.mul β).cast (one_mul (1 : unitary ℂ)).symm
      (one_mul (1 : unitary ℂ)).symm) β := by
  obtain ⟨H⟩ := hα
  let Hβ : Path.Homotopy β β := Path.Homotopy.refl β
  have Hprod := Path.Homotopic.prodHomotopy H Hβ
  have Hmul := Hprod.map (⟨fun p : unitary ℂ × unitary ℂ => p.1 * p.2,
    continuous_mul⟩ : C(unitary ℂ × unitary ℂ, unitary ℂ))
  have Hcast := Hmul.pathCast (one_mul (1 : unitary ℂ)).symm
    (one_mul (1 : unitary ℂ)).symm
  change Path.Homotopy ((α.mul β).cast (one_mul (1 : unitary ℂ)).symm
      (one_mul (1 : unitary ℂ)).symm)
    (((Path.refl (1 : unitary ℂ)).mul β).cast
      (one_mul (1 : unitary ℂ)).symm (one_mul (1 : unitary ℂ)).symm) at Hcast
  have hr : (((Path.refl (1 : unitary ℂ)).mul β).cast
      (one_mul (1 : unitary ℂ)).symm (one_mul (1 : unitary ℂ)).symm) = β := by
    apply Path.ext
    funext t
    exact one_mul _
  rw [hr] at Hcast
  exact ⟨Hcast⟩

/-- The product of two simply connected spaces is simply connected. -/
theorem simplyConnectedSpace_product {X Y : Type*}
    [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] :
    SimplyConnectedSpace (X × Y) := by
  apply simply_connected_iff_loops_nullhomotopic.mpr
  constructor
  · infer_instance
  · intro ⟨x, y⟩ p
    obtain ⟨Hx⟩ := SimplyConnectedSpace.paths_homotopic
      (p.map continuous_fst) (Path.refl x)
    obtain ⟨Hy⟩ := SimplyConnectedSpace.paths_homotopic
      (p.map continuous_snd) (Path.refl y)
    have H := Path.Homotopic.prodHomotopy Hx Hy
    have hp : (p.map continuous_fst).prod (p.map continuous_snd) = p := by
      apply Path.ext
      funext t
      exact Prod.eta _
    have hr : (Path.refl x).prod (Path.refl y) = Path.refl (x, y) := by
      apply Path.ext
      rfl
    rw [hp, hr] at H
    exact ⟨H⟩

/-- A based scalar loop that extends over a simply connected space is
nullhomotopic. -/
theorem unitaryComplexLoop_nullhomotopic_of_extension
    {X : Type*} [TopologicalSpace X] [SimplyConnectedSpace X] {x : X}
    (p : Path x x) (f : C(X, unitary ℂ)) (hf : f x = 1)
    (γ : Path (1 : unitary ℂ) 1) (hγ : ∀ t, γ t = f (p t)) :
    Path.Homotopic γ (Path.refl (1 : unitary ℂ)) := by
  obtain ⟨H⟩ := (SimplyConnectedSpace.paths_homotopic p (Path.refl x)).map f
  have Hcast := H.pathCast hf.symm hf.symm
  have hl : (p.map f.continuous).cast hf.symm hf.symm = γ := by
    apply Path.ext
    funext t
    exact (hγ t).symm
  have hr : ((Path.refl x).map f.continuous).cast hf.symm hf.symm =
      Path.refl (1 : unitary ℂ) := by
    apply Path.ext
    funext t
    exact hf
  rw [hl, hr] at Hcast
  exact ⟨Hcast⟩

/-- A continuous real phase lift computes winding as the phase change divided
by `2π`. -/
theorem unitaryComplexLoopWinding_eq_phase_change
    (γ : Path (1 : unitary ℂ) 1) (phase : C(I, ℝ))
    (hphase : ∀ t, ((γ t : unitary ℂ) : ℂ) = Circle.exp (phase t)) :
    (unitaryComplexLoopWinding γ : ℝ) =
      (phase 1 - phase 0) / (2 * Real.pi) := by
  let p : Path (0 : AddCircle (2 * Real.pi)) 0 :=
    (γ.map continuous_unitaryComplexToAngle).cast
      unitaryComplexToAngle_one.symm unitaryComplexToAngle_one.symm
  have hp : (↑) ∘ phase = p := by
    funext t
    apply AddCircle.homeomorphCircle'.injective
    change AddCircle.homeomorphCircle' (phase t : AddCircle (2 * Real.pi)) =
      AddCircle.homeomorphCircle' (unitaryComplexToAngle (γ t))
    rw [AddCircle.homeomorphCircle'_apply_mk]
    change Circle.exp (phase t) =
      AddCircle.homeomorphCircle' (AddCircle.homeomorphCircle'.symm
        (unitaryComplexToCircle (γ t)))
    rw [Homeomorph.apply_symm_apply]
    exact Subtype.ext (hphase t).symm
  exact AddCircle.windingNumber_eq_div p phase hp

/-- A continuous square starting at the identity has equal winding along its
normalized endpoint loop and its right-to-left seam ratio. -/
theorem unitaryComplexLoopWinding_eq_of_seam_family
    (f : C(I × I, unitary ℂ))
    (γ δ : Path (1 : unitary ℂ) 1)
    (hstart : ∀ t, f (0, t) = 1)
    (hend : ∀ t, γ t = (f (1, 0))⁻¹ * f (1, t))
    (hseam : ∀ t, δ t = f (t, 1) * (f (t, 0))⁻¹) :
    unitaryComplexLoopWinding γ = unitaryComplexLoopWinding δ := by
  let c : C(I × I, Circle) :=
    ⟨fun z => unitaryComplexToCircle (f z), continuous_unitaryComplexToCircle.comp f.continuous⟩
  have hc (t : I) : c (0, t) = Circle.exp 0 := by
    change unitaryComplexToCircle (f (0, t)) = _
    rw [hstart, Circle.exp_zero]
    apply Subtype.ext
    rfl
  let ψ := Circle.isCoveringMap_exp.liftHomotopy c (ContinuousMap.const I (0 : ℝ)) hc
  have he (u t : I) : (Circle.exp (ψ (u, t)) : ℂ) = (f (u, t) : ℂ) :=
    congrArg (fun z : Circle => (z : ℂ))
      (congrFun (Circle.isCoveringMap_exp.liftHomotopy_lifts c
        (ContinuousMap.const I (0 : ℝ)) hc) (u, t))
  have hbottom (t : I) : ψ (0, t) = 0 :=
    Circle.isCoveringMap_exp.liftHomotopy_zero c (ContinuousMap.const I (0 : ℝ)) hc t
  let α : C(I, ℝ) := ⟨fun t => ψ (1, t) - ψ (1, 0), by fun_prop⟩
  let β : C(I, ℝ) := ⟨fun t => ψ (t, 1) - ψ (t, 0), by fun_prop⟩
  have hα (t : I) : (γ t : ℂ) = Circle.exp (α t) := by
    rw [hend]
    simp only [Submonoid.coe_mul, Unitary.coe_inv]
    change (↑(f (1, 0)) : ℂ)⁻¹ * (f (1, t) : ℂ) =
      (Circle.exp (ψ (1, t) - ψ (1, 0)) : ℂ)
    rw [Circle.exp_sub, Circle.coe_div, he, he]
    simp [div_eq_mul_inv, mul_comm]
  have hβ (t : I) : (δ t : ℂ) = Circle.exp (β t) := by
    rw [hseam]
    simp only [Submonoid.coe_mul, Unitary.coe_inv]
    change (f (t, 1) : ℂ) * (↑(f (t, 0)) : ℂ)⁻¹ =
      (Circle.exp (ψ (t, 1) - ψ (t, 0)) : ℂ)
    rw [Circle.exp_sub, Circle.coe_div, he, he, div_eq_mul_inv]
  have ha := unitaryComplexLoopWinding_eq_phase_change γ α hα
  have hb := unitaryComplexLoopWinding_eq_phase_change δ β hβ
  have hreal : (unitaryComplexLoopWinding γ : ℝ) =
      (unitaryComplexLoopWinding δ : ℝ) := by
    rw [ha, hb]
    simp [α, β, hbottom]
  exact_mod_cast hreal

/-- Every based complex-unitary loop has a continuous real phase lift starting
at zero; its endpoint is `2π` times its winding. -/
theorem unitaryComplexLoop_exists_phase_lift (γ : Path (1 : unitary ℂ) 1) :
    ∃ phase : C(I, ℝ), phase 0 = 0 ∧
      (∀ t, ((γ t : unitary ℂ) : ℂ) = Circle.exp (phase t)) ∧
      phase 1 = 2 * Real.pi * (unitaryComplexLoopWinding γ : ℝ) := by
  let c : C(I, Circle) :=
    ⟨fun t => unitaryComplexToCircle (γ t), continuous_unitaryComplexToCircle.comp γ.continuous⟩
  have hc : c 0 = Circle.exp 0 := by
    rw [Circle.exp_zero]
    apply Subtype.ext
    change (γ 0 : ℂ) = 1
    rw [γ.source]
    rfl
  obtain ⟨phase, hp, hp0⟩ := Circle.isCoveringMap_exp.exists_path_lifts c 0 hc
  have hphase : ∀ t, ((γ t : unitary ℂ) : ℂ) = Circle.exp (phase t) := by
    intro t
    exact congrArg (fun z : Circle => (z : ℂ)) (congrFun hp t).symm
  refine ⟨phase, hp0, hphase, ?_⟩
  have hw := unitaryComplexLoopWinding_eq_phase_change γ phase hphase
  rw [hp0, sub_zero, eq_div_iff (by positivity : 2 * Real.pi ≠ 0)] at hw
  linarith

/-- Nonzero phase winding implies that the complex-unitary loop is not
nullhomotopic. -/
theorem unitaryComplexLoop_nontrivial_of_winding
    (γ : Path (1 : unitary ℂ) 1) (hwind : unitaryComplexLoopWinding γ ≠ 0) :
    ¬ Path.Homotopic γ (Path.refl (1 : unitary ℂ)) := by
  intro hnull
  apply hwind
  obtain ⟨H⟩ := hnull.map ⟨unitaryComplexToAngle, continuous_unitaryComplexToAngle⟩
  have hcast := H.pathCast unitaryComplexToAngle_one.symm unitaryComplexToAngle_one.symm
  have hrefl : ((Path.refl (1 : unitary ℂ)).map continuous_unitaryComplexToAngle).cast
      unitaryComplexToAngle_one.symm unitaryComplexToAngle_one.symm =
        Path.refl (0 : AddCircle (2 * Real.pi)) := by
    ext t
    exact unitaryComplexToAngle_one
  rw [hrefl] at hcast
  have hq := Path.Homotopic.Quotient.eq.mpr ⟨hcast⟩
  have hw := congrArg (fun q => AddCircle.windingNumber (FundamentalGroup.fromPath q)) hq
  change unitaryComplexLoopWinding γ =
    AddCircle.windingNumber (1 : FundamentalGroup (AddCircle (2 * Real.pi)) 0) at hw
  simpa [AddCircle.windingNumber] using hw

/-- Winding completely classifies based complex-unitary loops up to homotopy. -/
theorem unitaryComplexLoop_winding_eq_iff_homotopic
    (γ δ : Path (1 : unitary ℂ) 1) :
    unitaryComplexLoopWinding γ = unitaryComplexLoopWinding δ ↔
      Path.Homotopic γ δ := by
  constructor
  · intro hw
    let p (ξ : Path (1 : unitary ℂ) 1) : Path (0 : AddCircle (2 * Real.pi)) 0 :=
      (ξ.map continuous_unitaryComplexToAngle).cast
        unitaryComplexToAngle_one.symm unitaryComplexToAngle_one.symm
    have hg : FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk (p γ)) =
        FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk (p δ)) := by
      apply (AddCircle.windingNumberIso 0).injective
      apply Multiplicative.toAdd.injective
      simpa [unitaryComplexLoopWinding, p, AddCircle.windingNumber] using hw
    have hq := congrArg FundamentalGroup.toPath hg
    have hp : Path.Homotopic (p γ) (p δ) :=
      Path.Homotopic.Quotient.eq.mp hq
    let f : C(AddCircle (2 * Real.pi), unitary ℂ) :=
      ⟨angleToUnitaryComplex, continuous_angleToUnitaryComplex⟩
    have hf : f 0 = 1 := angleToUnitaryComplex_zero
    obtain ⟨H⟩ := hp.map f
    have H' := H.pathCast hf.symm hf.symm
    have hback (ξ : Path (1 : unitary ℂ) 1) :
        ((p ξ).map f.continuous).cast hf.symm hf.symm = ξ := by
      apply Path.ext
      funext t
      apply Subtype.ext
      change (f (unitaryComplexToAngle (ξ t)) : ℂ) = (ξ t : ℂ)
      dsimp [f, angleToUnitaryComplex, unitaryComplexToAngle]
      rw [Homeomorph.apply_symm_apply]
      rfl
    rw [hback γ, hback δ] at H'
    exact ⟨H'⟩
  · exact unitaryComplexLoopWinding_eq_of_homotopic γ δ

/-- Zero winding exactly characterizes nullhomotopic complex-unitary loops. -/
theorem unitaryComplexLoop_winding_eq_zero_iff
    (γ : Path (1 : unitary ℂ) 1) :
    unitaryComplexLoopWinding γ = 0 ↔
      Path.Homotopic γ (Path.refl (1 : unitary ℂ)) := by
  have hzero : unitaryComplexLoopWinding (Path.refl (1 : unitary ℂ)) = 0 := by
    by_contra h
    exact unitaryComplexLoop_nontrivial_of_winding _ h (Path.Homotopic.refl _)
  simpa [hzero] using
    unitaryComplexLoop_winding_eq_iff_homotopic γ (Path.refl (1 : unitary ℂ))

/-- The determinant loop, based at the scalar identity. -/
def unitaryMatrixDetLoop {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1) :
    Path (1 : unitary ℂ) 1 :=
  (γ.map continuous_unitaryMatrixDet).cast unitaryMatrixDet_one.symm unitaryMatrixDet_one.symm

/-- Left- and right-normalized matrix loops have the same determinant loop. -/
theorem unitaryMatrixDetLoop_normalizeLeft_eq_right {n : ℕ}
    {g : unitary (Matrix (Fin n) (Fin n) ℂ)} (γ : Path g g) :
    unitaryMatrixDetLoop (basedLoop_normalizeLeft γ) =
      unitaryMatrixDetLoop (basedLoop_normalize γ) := by
  apply Path.ext
  funext t
  apply Subtype.ext
  change ((g⁻¹ : unitary (Matrix (Fin n) (Fin n) ℂ)) *
    γ t : Matrix (Fin n) (Fin n) ℂ).det =
      (γ t * g⁻¹ : Matrix (Fin n) (Fin n) ℂ).det
  rw [Matrix.det_mul, Matrix.det_mul, mul_comm]

/-- Winding number of the determinant of a based unitary matrix loop. -/
def unitaryMatrixDetLoopWinding {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1) : ℤ :=
  unitaryComplexLoopWinding (unitaryMatrixDetLoop γ)

/-- The determinant winding of the normalized endpoint loop equals that of
the seam ratio for a continuous unitary matrix transport square. -/
theorem unitaryMatrixDetLoopWinding_eq_of_seam_family {n : ℕ}
    (f : C(I × I, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (γ δ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hstart : ∀ t, f (0, t) = 1)
    (hend : ∀ t, γ t = (f (1, 0))⁻¹ * f (1, t))
    (hseam : ∀ t, δ t = f (t, 1) * (f (t, 0))⁻¹) :
    unitaryMatrixDetLoopWinding γ = unitaryMatrixDetLoopWinding δ := by
  let det : unitary (Matrix (Fin n) (Fin n) ℂ) →* unitary ℂ := {
    toFun := unitaryMatrixDet
    map_one' := unitaryMatrixDet_one
    map_mul' := by
      intro a b
      apply Subtype.ext
      simp [unitaryMatrixDet, Matrix.det_mul] }
  let fdet : C(I × I, unitary ℂ) :=
    ⟨fun z => det (f z), continuous_unitaryMatrixDet.comp f.continuous⟩
  apply unitaryComplexLoopWinding_eq_of_seam_family fdet
    (unitaryMatrixDetLoop γ) (unitaryMatrixDetLoop δ)
  · intro t
    change det (f (0, t)) = 1
    rw [hstart, map_one]
  · intro t
    change det (γ t) = (det (f (1, 0)))⁻¹ * det (f (1, t))
    rw [hend, map_mul, map_inv]
  · intro t
    change det (δ t) = det (f (t, 1)) * (det (f (t, 0)))⁻¹
    rw [hseam, map_mul, map_inv]

/-- Periodic deformations preserve determinant winding even if the
transition's basepoint moves during the deformation. -/
theorem unitaryMatrixDetLoopWinding_eq_of_periodic_family {n : ℕ}
    (f : C(I × I, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (γ δ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hperiodic : ∀ u, f (u, 1) = f (u, 0))
    (hfirst : ∀ t, γ t = (f (0, 0))⁻¹ * f (0, t))
    (hlast : ∀ t, δ t = (f (1, 0))⁻¹ * f (1, t)) :
    unitaryMatrixDetLoopWinding γ = unitaryMatrixDetLoopWinding δ := by
  obtain ⟨H⟩ := (basedLoop_homotopic_of_periodic_family f γ δ hperiodic hfirst hlast).map
    ⟨unitaryMatrixDet, continuous_unitaryMatrixDet⟩
  have h := H.pathCast unitaryMatrixDet_one.symm unitaryMatrixDet_one.symm
  exact unitaryComplexLoopWinding_eq_of_homotopic _ _ ⟨h⟩

/-- A nullhomotopic scalar factor does not change a matrix determinant loop's
based homotopy class. -/
theorem unitaryMatrixDetLoop_homotopic_of_null_factor {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (δ α : Path (1 : unitary ℂ) 1)
    (hα : Path.Homotopic α (Path.refl (1 : unitary ℂ)))
    (hdet : ∀ t, (γ t : Matrix (Fin n) (Fin n) ℂ).det = (α t : ℂ) * (δ t : ℂ)) :
    Path.Homotopic (unitaryMatrixDetLoop γ) δ := by
  have hloop : unitaryMatrixDetLoop γ =
      ((α.mul δ).cast (one_mul (1 : unitary ℂ)).symm
        (one_mul (1 : unitary ℂ)).symm) := by
    apply Path.ext
    funext t
    apply Subtype.ext
    exact hdet t
  rw [hloop]
  exact unitaryComplexLoop_mul_nullhomotopic α δ hα

/-- A real lift of the determinant phase computes the matrix-loop winding. -/
theorem unitaryMatrixDetLoopWinding_eq_phase_change {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1) (phase : C(I, ℝ))
    (hphase : ∀ t, (γ t : Matrix (Fin n) (Fin n) ℂ).det = Circle.exp (phase t)) :
    (unitaryMatrixDetLoopWinding γ : ℝ) =
      (phase 1 - phase 0) / (2 * Real.pi) := by
  apply unitaryComplexLoopWinding_eq_phase_change
  exact hphase

/-- Every determinant loop admits a real phase lift whose endpoint records its
winding number. -/
theorem unitaryMatrixDetLoop_exists_phase_lift {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1) :
    ∃ phase : C(I, ℝ), phase 0 = 0 ∧
      (∀ t, (γ t : Matrix (Fin n) (Fin n) ℂ).det = Circle.exp (phase t)) ∧
      phase 1 = 2 * Real.pi * (unitaryMatrixDetLoopWinding γ : ℝ) :=
  unitaryComplexLoop_exists_phase_lift (unitaryMatrixDetLoop γ)

/-- Nonzero determinant winding supplies the topological hypothesis of the
matrix-loop length and energy estimates. -/
theorem unitaryMatrixLoop_nontrivial_det_of_winding {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hwind : unitaryMatrixDetLoopWinding γ ≠ 0) :
    ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)) := by
  intro hnull
  apply unitaryComplexLoop_nontrivial_of_winding (unitaryMatrixDetLoop γ) hwind
  obtain ⟨H⟩ := hnull
  have hcast := H.pathCast unitaryMatrixDet_one.symm unitaryMatrixDet_one.symm
  have hrefl : (Path.refl (unitaryMatrixDet (1 : unitary
      (Matrix (Fin n) (Fin n) ℂ)))).cast
      unitaryMatrixDet_one.symm unitaryMatrixDet_one.symm =
        Path.refl (1 : unitary ℂ) := by
    apply Path.ext
    funext t
    exact unitaryMatrixDet_one
  rw [hrefl] at hcast
  exact ⟨hcast⟩

/-- Nonzero determinant winding requires a longitude seam in any continuous
family of meridian transport matrices starting at a fixed initial matrix. -/
theorem unitaryMatrixLoop_nonzero_winding_requires_seam {n : ℕ}
    (f : C(I × I, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hstart : ∀ t, f (0, t) = f (0, 0))
    (hend : ∀ t, γ t = (f (1, 0))⁻¹ * f (1, t))
    (hwind : unitaryMatrixDetLoopWinding γ ≠ 0) :
    ∃ u, f (u, 1) ≠ f (u, 0) := by
  by_contra h
  have hperiodic : ∀ u, f (u, 1) = f (u, 0) := by
    push Not at h
    exact h
  have hnull := basedLoop_nullhomotopic_of_periodic_family f γ hstart hperiodic hend
  have hdet := unitaryMatrixLoop_nontrivial_det_of_winding γ hwind
  apply hdet
  have hm := hnull.map ⟨unitaryMatrixDet, continuous_unitaryMatrixDet⟩
  have hrefl : (Path.refl (1 : unitary (Matrix (Fin n) (Fin n) ℂ))).map
      continuous_unitaryMatrixDet = Path.refl (unitaryMatrixDet 1) := by
    ext t
    rfl
  rwa [hrefl] at hm

end CHO
