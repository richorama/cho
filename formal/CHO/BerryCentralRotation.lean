module

public import CHO.BerryCartesianCurvature
public import CHO.BerryCentralProjected

@[expose] public section

noncomputable section
open scoped ContDiff Matrix Matrix.Norms.Frobenius Pointwise
open MeasureTheory
namespace CHO

local instance berryCentralRotationTopology (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _
          Matrix.frobeniusNormedAddCommGroup)))

/-- The cyclic rotation sends the outgoing `π` meridian and the returning
`0` meridian to the clockwise equator. -/
def berryMeridianRotation : (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) :=
  (show (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) from
    { toFun := fun p => (p.2.2, p.1, p.2.1)
      map_add' := fun _ _ => rfl
      map_smul' := fun _ _ => rfl }).toContinuousLinearMap

theorem berryMeridianRotation_paths (θ : ℝ) :
    berryMeridianRotation (berryTheta_sphere θ Real.pi) =
      berryTheta_sphere (Real.pi / 2) (-θ) ∧
    berryMeridianRotation (berryTheta_sphere θ 0) =
      berryTheta_sphere (Real.pi / 2) θ := by
  constructor <;> simp [berryMeridianRotation, berryTheta_sphere]

theorem berryMeridianRotation_tangents (θ : ℝ) :
    berryMeridianRotation (berryTheta_meridian θ Real.pi) =
      -berryTheta_longitude (Real.pi / 2) (-θ) ∧
    berryMeridianRotation (berryTheta_meridian θ 0) =
      berryTheta_longitude (Real.pi / 2) θ := by
  constructor <;> simp [berryMeridianRotation, berryTheta_meridian, berryTheta_longitude]

/-- The permutation sends the first basis vector to the second, the second
to the third, and the third to the first. -/
def berryMeridianPermutation : Equiv.Perm (Fin 3) :=
  (Equiv.swap 1 2).trans (Equiv.swap 0 1)

def berryMeridianEuclideanRotation :
    EuclideanSpace ℝ (Fin 3) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 3) :=
  LinearIsometryEquiv.piLpCongrLeft 2 ℝ ℝ berryMeridianPermutation

theorem berryMeridianEuclideanRotation_coords (p : EuclideanSpace ℝ (Fin 3)) :
    (berryMeridianEuclideanRotation p 0, berryMeridianEuclideanRotation p 1,
      berryMeridianEuclideanRotation p 2) = berryMeridianRotation (p 0, p 1, p 2) := by
  have h0 : berryMeridianPermutation.symm 0 = 2 := by decide
  have h1 : berryMeridianPermutation.symm 1 = 0 := by decide
  have h2 : berryMeridianPermutation.symm 2 = 1 := by decide
  simp [berryMeridianEuclideanRotation, Equiv.piCongrLeft'_apply, berryMeridianRotation, h0, h1, h2]

def berryMeridianRoundRotation : BerryRoundSphere ≃ₜ BerryRoundSphere :=
  berryMeridianEuclideanRotation.toHomeomorph.subtype fun p => by
    change dist p 0 = 1 ↔ dist (berryMeridianEuclideanRotation p) 0 = 1
    simp only [dist_zero_right, LinearIsometryEquiv.norm_map]

set_option maxHeartbeats 800000 in
theorem berryMeridianRoundRotation_area :
    MeasurePreserving berryMeridianRoundRotation berryRoundArea berryRoundArea := by
  let R := berryMeridianEuclideanRotation
  let S := berryMeridianRoundRotation
  have hR : MeasurePreserving R := by
    convert (PiLp.volume_preserving_toLp (Fin 3)).comp
      ((volume_measurePreserving_piCongrLeft (fun _ : Fin 3 => ℝ)
        berryMeridianPermutation).comp (PiLp.volume_preserving_ofLp (Fin 3))) using 1
    funext p
    ext i
    simp [R, berryMeridianEuclideanRotation, MeasurableEquiv.coe_piCongrLeft,
      Equiv.piCongrLeft, Equiv.piCongrLeft'_apply]
  refine ⟨S.measurable, Measure.ext fun s hs => ?_⟩
  rw [Measure.map_apply S.measurable hs, berryRoundArea_cone _ (S.measurable hs),
    berryRoundArea_cone _ hs]
  let cone (t : Set BerryRoundSphere) :=
    Set.Ioo (0 : ℝ) 1 • ((Subtype.val : BerryRoundSphere → EuclideanSpace ℝ (Fin 3)) '' t)
  have hc : R '' cone (S ⁻¹' s) = cone s := by
    ext p
    constructor
    · rintro ⟨_, ⟨r, hr, _, ⟨x, hx, rfl⟩, rfl⟩, rfl⟩
      exact ⟨r, hr, _, ⟨S x, hx, rfl⟩, (R.map_smul r x.1).symm⟩
    · rintro ⟨r, hr, _, ⟨x, hx, rfl⟩, rfl⟩
      refine ⟨r • (S.symm x).1, ⟨r, hr, _, ⟨S.symm x, ?_, rfl⟩, rfl⟩, ?_⟩
      · simpa only [Set.mem_preimage, S.apply_symm_apply] using hx
      · rw [R.map_smul]
        change r • (S (S.symm x)).1 = r • x.1
        rw [S.apply_symm_apply]
  change 3 * volume (cone (S ⁻¹' s)) = 3 * volume (cone s)
  congr 1
  have hm := R.toHomeomorph.measurableEmbedding.map_apply
    (volume : Measure (EuclideanSpace ℝ (Fin 3))) (R '' cone (S ⁻¹' s))
  change Measure.map R volume (R '' cone (S ⁻¹' s)) =
    volume (R ⁻¹' (R '' cone (S ⁻¹' s))) at hm
  rw [hR.map_eq, Set.preimage_image_eq _ R.injective, hc] at hm
  exact hm.symm

/-- The spin lift of the cyclic rotation on the Berry line's ambient
two-dimensional space. -/
def berryMeridianSpin : Matrix (Fin 2) (Fin 2) ℂ :=
  ![![(1 - Complex.I) / 2, (-1 - Complex.I) / 2],
    ![(1 - Complex.I) / 2, (1 + Complex.I) / 2]]

theorem berryMeridianSpin_unitary : berryMeridianSpin * berryMeridianSpinᴴ = 1 := by
  apply Matrix.ext
  intro i j
  simp only [Matrix.mul_apply, Fin.sum_univ_succ, Matrix.conjTranspose_apply]
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;>
    norm_num [berryMeridianSpin, Matrix.one_apply, Complex.div_re, Complex.div_im,
      Complex.star_def]

theorem berryMeridianSpin_intertwines (x y z : ℝ) :
    blochProjector z x y * berryMeridianSpin = berryMeridianSpin * blochProjector x y z := by
  apply Matrix.ext
  intro i j
  simp only [Matrix.mul_apply]
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;>
    norm_num [berryMeridianSpin, blochProjector, Fin.sum_univ_succ,
      Complex.div_re, Complex.div_im] <;> ring

def berryMeridianCarrierSpin : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  Matrix.fromBlocks berryMeridianSpin 0 0 1

theorem berryMeridianCarrierSpin_unitary :
    berryMeridianCarrierSpin * berryMeridianCarrierSpinᴴ = 1 := by
  simp [berryMeridianCarrierSpin, Matrix.fromBlocks_conjTranspose, Matrix.fromBlocks_multiply,
    berryMeridianSpin_unitary, Matrix.fromBlocks_one]

private theorem spin_projector_intertwines (p : ℝ × ℝ × ℝ) :
    berryCartesianCarrierProjector (berryMeridianRotation p) * berryMeridianCarrierSpin =
      berryMeridianCarrierSpin * berryCartesianCarrierProjector p := by
  simp [berryCartesianCarrierProjector, berryMeridianCarrierSpin, berryMeridianRotation,
    Matrix.fromBlocks_multiply, berryMeridianSpin_intertwines]

private theorem spin_deformation_commutes (a : ℝ) :
    berryCentralDeformationMatrix a * berryMeridianCarrierSpin =
      berryMeridianCarrierSpin * berryCentralDeformationMatrix a := by
  let k := (berrySmoothCentralCoefficient a 0 : ℂ) * Complex.I
  let D := Matrix.diagonal fun i : Fin 431 => (berrySmoothCentralCoefficient a i.succ : ℂ) * Complex.I
  have h : berryCentralDeformationMatrix a = Matrix.fromBlocks (k • (1 : Matrix (Fin 2) (Fin 2) ℂ)) 0 0 D := by
    apply Matrix.ext
    intro i j
    cases i <;> cases j <;> simp [berryCentralDeformationMatrix, k, D, Matrix.one_apply,
      Matrix.diagonal_apply]
  rw [h]
  simp [berryMeridianCarrierSpin, Matrix.fromBlocks_multiply, Matrix.mul_smul]

private def spinConj (M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :=
  berryMeridianCarrierSpin * M * berryMeridianCarrierSpinᴴ

private theorem spinConj_eq_of_intertwines
    (M N : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (h : N * berryMeridianCarrierSpin = berryMeridianCarrierSpin * M) :
    spinConj M = N := by
  rw [spinConj, ← h, Matrix.mul_assoc, berryMeridianCarrierSpin_unitary, Matrix.mul_one]

private theorem spinConj_mul (M N : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :
    spinConj (M * N) = spinConj M * spinConj N := by
  have hu := mul_eq_one_comm.mp berryMeridianCarrierSpin_unitary
  simp only [spinConj, Matrix.mul_assoc, ← Matrix.mul_assoc _ berryMeridianCarrierSpin,
    hu, Matrix.one_mul]

private theorem spinConj_sub (M N : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :
    spinConj (M - N) = spinConj M - spinConj N := by
  simp only [spinConj, Matrix.mul_sub, Matrix.sub_mul]

private theorem spinConj_add (M N : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :
    spinConj (M + N) = spinConj M + spinConj N := by
  simp only [spinConj, Matrix.mul_add, Matrix.add_mul]

private theorem spinConj_adjoint (M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :
    spinConj Mᴴ = (spinConj M)ᴴ := by
  simp only [spinConj, Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose, Matrix.mul_assoc]

private theorem spinConj_smul (c : ℝ) (M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :
    spinConj (c • M) = c • spinConj M := by
  simp only [spinConj, Matrix.mul_smul, Matrix.smul_mul]

private theorem spinConj_projector (p : ℝ × ℝ × ℝ) :
    spinConj (berryCartesianCarrierProjector p) =
      berryCartesianCarrierProjector (berryMeridianRotation p) :=
  spinConj_eq_of_intertwines _ _ (spin_projector_intertwines p)

private theorem spinConj_projectorDifferential (v : ℝ × ℝ × ℝ) :
    spinConj (berryCarrierProjectorDifferential v) =
      berryCarrierProjectorDifferential (berryMeridianRotation v) := by
  have he (p : ℝ × ℝ × ℝ) :
      berryCarrierProjectorDifferential p =
        berryCartesianCarrierProjector p - berryCartesianCarrierProjector 0 := by
    apply Matrix.ext
    intro i j
    cases i <;> cases j <;> simp [berryCartesianCarrierProjector, berryCarrierProjectorDifferential]
  rw [he, spinConj_sub, spinConj_projector, spinConj_projector, map_zero, he]

/-- The rotated deformation. The ambient coefficient matrix is scalar on
the spin block, so conjugation by the spin lift leaves it unchanged. -/
def berryRotatedCentralPotential (a : ℝ) (p : ℝ × ℝ × ℝ) :
    (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  (berryCentralAmbientPotential a (berryMeridianRotation p)).comp berryMeridianRotation

theorem berryRotatedCentralPotential_smooth (a : ℝ) (ha : 0 < a) :
    ContDiff ℝ ⊤ (berryRotatedCentralPotential a) := by
  let C := (ContinuousLinearMap.compL ℝ (ℝ × ℝ × ℝ) (ℝ × ℝ × ℝ)
    (Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)).flip berryMeridianRotation
  change ContDiff ℝ ⊤ (C ∘ berryCentralAmbientPotential a ∘ berryMeridianRotation)
  exact C.contDiff.comp ((berryCentralAmbientPotential_smooth a ha).comp
    berryMeridianRotation.contDiff)

theorem berryRotatedCentralPotential_skew (a : ℝ) (p v : ℝ × ℝ × ℝ) :
    (berryRotatedCentralPotential a p v)ᴴ = -berryRotatedCentralPotential a p v :=
  berryCentralAmbientPotential_skew a (berryMeridianRotation p) (berryMeridianRotation v)

private theorem spinConj_potential (a : ℝ) (p v : ℝ × ℝ × ℝ) :
    spinConj (berryCentralAmbientPotential a p v) = berryCentralAmbientPotential a p v := by
  rw [berryCentralAmbientPotential_apply, spinConj_smul,
    spinConj_eq_of_intertwines _ _ (spin_deformation_commutes a)]

private theorem spinConj_potential_deriv (a : ℝ) (ha : 0 < a) (p v w : ℝ × ℝ × ℝ) :
    spinConj (fderiv ℝ (berryCentralAmbientPotential a) p v w) =
      fderiv ℝ (berryCentralAmbientPotential a) p v w := by
  let C := (show Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ from
    { toFun := spinConj
      map_add' := spinConj_add
      map_smul' := spinConj_smul }).toContinuousLinearMap
  let E := (ContinuousLinearMap.compL ℝ (ℝ × ℝ × ℝ) _ _) C
  have he : E ∘ berryCentralAmbientPotential a = berryCentralAmbientPotential a := by
    funext p
    apply ContinuousLinearMap.ext
    exact spinConj_potential a p
  have hd := E.hasFDerivAt.comp p
    (((berryCentralAmbientPotential_smooth a ha).differentiable (by simp) p).hasFDerivAt)
  rw [he] at hd
  exact congrArg (fun D => D v w) hd.fderiv.symm

private theorem rotated_potential_deriv (a : ℝ) (ha : 0 < a) (p v w : ℝ × ℝ × ℝ) :
    fderiv ℝ (berryRotatedCentralPotential a) p v w =
      fderiv ℝ (berryCentralAmbientPotential a) (berryMeridianRotation p)
        (berryMeridianRotation v) (berryMeridianRotation w) := by
  let R := berryMeridianRotation
  let C := (ContinuousLinearMap.compL ℝ (ℝ × ℝ × ℝ) (ℝ × ℝ × ℝ)
    (Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)).flip R
  have hd := C.hasFDerivAt.comp p
    ((((berryCentralAmbientPotential_smooth a ha).differentiable (by simp) (R p)).hasFDerivAt).comp
      p R.hasFDerivAt)
  exact congrArg (fun D => D v w) hd.fderiv

private theorem rotated_form (a : ℝ) (ha : 0 < a) (p v w : ℝ × ℝ × ℝ) :
    spinConj (berryProjectedAmbientForm (berryCartesianCarrierProjector p)
      (berryRotatedCentralPotential a p) (fderiv ℝ (berryRotatedCentralPotential a) p) v w) =
    berryProjectedAmbientForm (berryCartesianCarrierProjector (berryMeridianRotation p))
      (berryCentralAmbientPotential a (berryMeridianRotation p))
      (fderiv ℝ (berryCentralAmbientPotential a) (berryMeridianRotation p))
      (berryMeridianRotation v) (berryMeridianRotation w) := by
  have hnorm (v : ℝ × ℝ × ℝ) :
      spinConj (berryProjectedNormalMap (berryCartesianCarrierProjector p)
        (berryRotatedCentralPotential a p) v) =
      berryProjectedNormalMap (berryCartesianCarrierProjector (berryMeridianRotation p))
        (berryCentralAmbientPotential a (berryMeridianRotation p)) (berryMeridianRotation v) := by
    change spinConj (berryCarrierProjectorDifferential v +
      (1 - berryCartesianCarrierProjector p) *
        berryCentralAmbientPotential a (berryMeridianRotation p) (berryMeridianRotation v)) = _
    rw [spinConj_add, spinConj_projectorDifferential, spinConj_mul, spinConj_sub,
      spinConj_projector, spinConj_potential]
    rw [show spinConj 1 = 1 by
      simp [spinConj, berryMeridianCarrierSpin_unitary]]
    rfl
  simp only [berryProjectedAmbientForm, LinearMap.mk₂_apply]
  simp only [spinConj_sub, spinConj_add, spinConj_mul, spinConj_adjoint, hnorm]
  simp only [
    rotated_potential_deriv a ha, spinConj_potential_deriv a ha, berryRotatedCentralPotential,
    ContinuousLinearMap.comp_apply, spinConj_potential]

private theorem spinConj_norm_sq (M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :
    ‖spinConj M‖ ^ 2 = ‖M‖ ^ 2 := by
  have hu := mul_eq_one_comm.mp berryMeridianCarrierSpin_unitary
  rw [berryFrobenius_norm_sq_trace_finite, berryFrobenius_norm_sq_trace_finite,
    ← spinConj_adjoint, ← spinConj_mul, spinConj, Matrix.trace_mul_comm,
    ← Matrix.mul_assoc, hu, Matrix.one_mul]

/-- The projected curvature density rotates pointwise and round area is
preserved, so the sharpness family's energy is unchanged. -/
theorem berryRotatedCentralPotential_energy (a : ℝ) (ha : 0 < a) :
    (∫ v, berryAmbientDensity
      (berryAmbientDual (berryProjectedSphereForm (berryRotatedCentralPotential a)
        (fderiv ℝ (berryRotatedCentralPotential a)))) v ∂berryRoundArea) =
    ∫ v, berryAmbientDensity
      (berryAmbientDual (berryProjectedSphereForm (berryCentralAmbientPotential a)
        (fderiv ℝ (berryCentralAmbientPotential a)))) v ∂berryRoundArea := by
  let A := berryCentralAmbientPotential a
  let B := berryRotatedCentralPotential a
  let S := berryMeridianRoundRotation
  have hcoords (v : BerryRoundSphere) :
      ((S v).1 0, (S v).1 1, (S v).1 2) = berryMeridianRotation (v.1 0, v.1 1, v.1 2) :=
    berryMeridianEuclideanRotation_coords v.1
  have hproj (v : BerryRoundSphere) : spinConj (berryCarrierProjector v) =
      berryCarrierProjector (S v) := by
    change spinConj (berryCartesianCarrierProjector (v.1 0, v.1 1, v.1 2)) =
      berryCartesianCarrierProjector ((S v).1 0, (S v).1 1, (S v).1 2)
    rw [hcoords, spinConj_projector]
  have hform (v : BerryRoundSphere) (x y : ℝ × ℝ × ℝ) :
      spinConj (berryProjectedSphereForm B (fderiv ℝ B) v x y) =
        berryProjectedSphereForm A (fderiv ℝ A) (S v) (berryMeridianRotation x) (berryMeridianRotation y) := by
    change _ = berryProjectedAmbientForm
      (berryCartesianCarrierProjector ((S v).1 0, (S v).1 1, (S v).1 2))
      (A ((S v).1 0, (S v).1 1, (S v).1 2))
      (fderiv ℝ A ((S v).1 0, (S v).1 1, (S v).1 2))
      (berryMeridianRotation x) (berryMeridianRotation y)
    rw [hcoords]
    exact rotated_form a ha _ x y
  have hdual (v : BerryRoundSphere) :
      spinConj (berryAmbientDual (berryProjectedSphereForm B (fderiv ℝ B)) v) =
        berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A)) (S v) := by
    have h₀ : (S v).1 0 = v.1 2 := congrArg Prod.fst (hcoords v)
    have h₁ : (S v).1 1 = v.1 0 := congrArg (fun p => p.2.1) (hcoords v)
    have h₂ : (S v).1 2 = v.1 1 := congrArg (fun p => p.2.2) (hcoords v)
    simp only [berryAmbientDual, spinConj_add, spinConj_smul, hform, h₀, h₁, h₂]
    simp only [show berryMeridianRotation (1, 0, 0) = (0, 1, 0) by rfl,
      show berryMeridianRotation (0, 1, 0) = (0, 0, 1) by rfl,
      show berryMeridianRotation (0, 0, 1) = (1, 0, 0) by rfl]
    abel
  calc
    _ = ∫ v, berryAmbientDensity
        (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) (S v) ∂berryRoundArea := by
      apply integral_congr_ae
      filter_upwards with v
      rw [berryAmbientDensity, berryAmbientDensity, ← spinConj_norm_sq,
        spinConj_mul, spinConj_mul, hproj, hdual]
    _ = _ := berryMeridianRoundRotation_area.integral_comp S.measurableEmbedding _

theorem berryRotatedCentralPotential_meridians (a θ : ℝ) (ha : 0 < a) :
    berryProjectedPolarMeridian (berryRotatedCentralPotential a) 0 θ =
      berrySmoothCorrection a 0 • berryCentralDeformationCarrier a ∧
    berryProjectedPolarMeridian (berryRotatedCentralPotential a) Real.pi θ =
      (-(Real.pi * Real.sin θ) : ℝ) • berrySparseCurvatureMatrix (n := 431) -
        berrySmoothCorrection a 0 • berryCentralDeformationCarrier a := by
  simp only [berryProjectedPolarMeridian, berryRotatedCentralPotential,
    ContinuousLinearMap.comp_apply, (berryMeridianRotation_paths θ).1,
    (berryMeridianRotation_paths θ).2, (berryMeridianRotation_tangents θ).1,
    (berryMeridianRotation_tangents θ).2, map_neg, berryCentralAmbientPotential_longitude a _ _ ha,
    Real.cos_pi_div_two, Matrix.mul_add, Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_neg,
    Matrix.neg_mul, ← Matrix.mul_assoc, berryCentralDeformationMatrix_compress,
    (BerryBundle.polarCarrierFrame_projected_coefficients θ 0).1,
    (BerryBundle.polarCarrierFrame_projected_coefficients θ Real.pi).1,
    zero_mul, neg_zero, zero_smul, zero_add, sub_eq_add_neg, and_self]

private theorem diagonal_phase_transport (f : ℝ → Fin 432 → ℝ)
    (d : Fin 432 → ℝ) (t : ℝ) (h : ∀ i, HasDerivAt (fun s => f s i) (d i) t) :
    HasDerivAt (fun s => Matrix.diagonal fun i => Complex.exp ((f s i : ℂ) * Complex.I))
      (Matrix.diagonal fun i => Complex.exp ((f t i : ℂ) * Complex.I) * ((d i : ℂ) * Complex.I)) t := by
  let D := (Matrix.diagonalLinearMap (Fin 432) ℂ ℂ).toContinuousLinearMap.restrictScalars ℝ
  apply D.hasFDerivAt.comp_hasDerivAt
  apply hasDerivAt_pi.mpr
  intro i
  exact (((Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt t (h i)).mul_const Complex.I).cexp)

/-- The rotated deformation has the target holonomy on the very loop used
by the lower bound. The two diagonal phases include the Berry reference. -/
theorem berryRotatedCentralPotential_holonomy (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    ∃ p₀ pπ : ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      p₀ 0 = 1 ∧ pπ 0 = 1 ∧
      (∀ θ, HasDerivAt p₀ (-(berryProjectedPolarMeridian
        (berryRotatedCentralPotential a) 0 θ * p₀ θ)) θ) ∧
      (∀ θ, HasDerivAt pπ (-(berryProjectedPolarMeridian
        (berryRotatedCentralPotential a) Real.pi θ * pπ θ)) θ) ∧
      (p₀ Real.pi)ᴴ * pπ Real.pi =
        Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 := by
  let k (i : Fin 432) := berrySmoothCentralCoefficient a i * berrySmoothCorrection a 0
  let w (i : Fin 432) := berrySparseWeight i
  let f₀ (θ : ℝ) (i : Fin 432) := -(θ * k i)
  let fπ (θ : ℝ) (i : Fin 432) := Real.pi / 2 * (1 - Real.cos θ) * w i + θ * k i
  let P (f : ℝ → Fin 432 → ℝ) (θ : ℝ) :=
    Matrix.diagonal fun i => Complex.exp ((f θ i : ℂ) * Complex.I)
  refine ⟨P f₀, P fπ, ?_, ?_, ?_, ?_, ?_⟩
  · simp [P, f₀, ← Matrix.diagonal_one]
  · simp [P, fπ, ← Matrix.diagonal_one]
  · intro θ
    rw [(berryRotatedCentralPotential_meridians a θ ha).1]
    have h := diagonal_phase_transport f₀ (fun i => -k i) θ
      (fun i => by simpa only [f₀, one_mul, mul_neg, id_eq] using
        (hasDerivAt_id θ).mul_const (-k i))
    rw [show -(berrySmoothCorrection a 0 • berryCentralDeformationCarrier a * P f₀ θ) =
      Matrix.diagonal (fun i => Complex.exp ((f₀ θ i : ℂ) * Complex.I) *
        (((-k i : ℝ) : ℂ) * Complex.I)) by
      dsimp only [P]
      rw [berryCentralDeformationCarrier, ← Matrix.diagonal_smul, Matrix.diagonal_mul_diagonal,
        Matrix.diagonal_neg]
      apply congrArg Matrix.diagonal
      funext i
      simp [k, Complex.real_smul]
      ring]
    exact h
  · intro θ
    rw [(berryRotatedCentralPotential_meridians a θ ha).2]
    have h := diagonal_phase_transport fπ (fun i => Real.pi / 2 * Real.sin θ * w i + k i) θ
      (fun i => by
        change HasDerivAt
          ((fun s => Real.pi / 2 * (1 - Real.cos s) * w i) + fun s => s * k i) _ θ
        simpa only [zero_sub, neg_neg, one_mul, Pi.sub_apply, id_eq] using
          (((((hasDerivAt_const θ (1 : ℝ)).sub (Real.hasDerivAt_cos θ)).const_mul
            (Real.pi / 2)).mul_const (w i)).add ((hasDerivAt_id θ).mul_const (k i))))
    have he :
        -((((-(Real.pi * Real.sin θ) : ℝ) • berrySparseCurvatureMatrix (n := 431)) -
          berrySmoothCorrection a 0 • berryCentralDeformationCarrier a) * P fπ θ) =
        Matrix.diagonal (fun i => Complex.exp ((fπ θ i : ℂ) * Complex.I) *
          (((Real.pi / 2 * Real.sin θ * w i + k i : ℝ) : ℂ) * Complex.I)) := by
      dsimp only [P]
      rw [berrySparseCurvatureMatrix, berryCentralDeformationCarrier,
        ← Matrix.diagonal_smul, ← Matrix.diagonal_smul, Matrix.diagonal_sub,
        Matrix.diagonal_mul_diagonal, Matrix.diagonal_neg]
      apply congrArg Matrix.diagonal
      funext i
      by_cases hi : i = 0 <;> simp [k, w, berrySparseWeight, hi, Complex.real_smul] <;> ring
    rw [he]
    exact h
  · simp only [P, Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal,
      ← Matrix.diagonal_one, ← Matrix.diagonal_smul]
    congr 1
    funext i
    have hphase : -f₀ Real.pi i + fπ Real.pi i = Real.pi / 432 := by
      simp only [f₀, fπ, Real.cos_pi]
      linear_combination 2 * Real.pi * (berrySmoothCentralCoefficient_equator a ha ha1 i)
    simp only [Pi.star_apply, Pi.smul_apply, Complex.star_def, smul_eq_mul, mul_one]
    rw [← Complex.exp_conj, map_mul, Complex.conj_ofReal, Complex.conj_I, ← Complex.exp_add,
      mul_neg, ← neg_mul, ← add_mul, ← Complex.ofReal_neg, ← Complex.ofReal_add, hphase]

/-- The two-meridian loop goes south at longitude `π` and returns at `0`.
Both solutions are normalized in the common north-pole frame. -/
def BerryStereographicConnection.HasCentralMeridianHolonomy (a : BerryStereographicConnection) : Prop :=
  ∃ p₀ pπ : ℝ → Matrix (Fin 432) (Fin 432) ℂ,
    p₀ 0 = 1 ∧ pπ 0 = 1 ∧
    (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt p₀ (-(a.polarMeridian 0 θ * p₀ θ)) θ) ∧
    (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt pπ (-(a.polarMeridian Real.pi θ * pπ θ)) θ) ∧
    (p₀ Real.pi)ᴴ * pπ Real.pi = Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1

theorem BerryStereographicConnection.energy_strict_of_centralMeridianHolonomy
    (a : BerryStereographicConnection) (h : a.HasCentralMeridianHolonomy) :
    Real.pi + Real.pi * (431 / 432) < a.energy := by
  obtain ⟨p₀, pπ, h₀, hπ, hd₀, hdπ, hloop⟩ := h
  exact a.central_energy_strict p₀ pπ h₀ hπ hd₀ hdπ hloop

/-- For every positive energy tolerance there is a smooth unitary
connection with the same two-meridian holonomy as in the strict bound. -/
theorem berryCentralMeridian_energy_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ a : BerryStereographicConnection, a.HasCentralMeridianHolonomy ∧
      a.energy < Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨t, ht, ht₁, he⟩ := berryCentralProjected_energy_approaches_bound ε hε
  let A := berryRotatedCentralPotential t
  have hA : ContDiff ℝ ∞ A := (berryRotatedCentralPotential_smooth t ht).of_le (by simp)
  let hs := berryRotatedCentralPotential_skew t
  let a := BerryStereographicConnection.ofAmbient A hA hs
  have hc (b : Bool) (x w : ℝ × ℝ) :
      berryStereographicProjectedCoefficient A b x w = a.coefficient b x w :=
    (BerryStereographicConnection.ofAmbient_coefficient A hA hs b x w).symm
  refine ⟨a, ?_, ?_⟩
  · obtain ⟨p₀, pπ, h₀, hπ, hd₀, hdπ, hloop⟩ := berryRotatedCentralPotential_holonomy t ht ht₁
    refine ⟨p₀, pπ, h₀, hπ, ?_, ?_, hloop⟩
    · intro θ _
      rw [a.polarMeridian_eq_projected A hc]
      exact hd₀ θ
    · intro θ _
      rw [a.polarMeridian_eq_projected A hc]
      exact hdπ θ
  · rw [a.energy_eq_projected A hA hs hc, berryRotatedCentralPotential_energy t ht]
    exact he

/-- The Yang--Mills threshold is the exact, unattained infimum for smooth
unitary chart connections with the prescribed central meridian holonomy. -/
theorem berryCentralMeridian_energy_infimum :
    let energies := {E : ℝ | ∃ a : BerryStereographicConnection,
      a.HasCentralMeridianHolonomy ∧ a.energy = E}
    let threshold := Real.pi + Real.pi * (431 / 432)
    IsGLB energies threshold ∧ threshold ∉ energies := by
  dsimp only
  constructor
  · constructor
    · rintro E ⟨a, ha, rfl⟩
      exact (a.energy_strict_of_centralMeridianHolonomy ha).le
    · intro L hL
      by_contra! h
      obtain ⟨a, ha, hE⟩ := berryCentralMeridian_energy_approaches_bound _ (sub_pos.mpr h)
      have hLE := hL (show a.energy ∈ _ from ⟨a, ha, rfl⟩)
      linarith
  · rintro ⟨a, ha, he⟩
    exact (ne_of_gt (a.energy_strict_of_centralMeridianHolonomy ha)) he

end CHO
