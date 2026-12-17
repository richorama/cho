module

public import CHO.Cubic
public import CHO.Normalization
public import CHO.Albert
public import CHO.BerrySlice
public import CHO.BerryDeterminant
public import CHO.BerryHalfTurnSymmetry
public import CHO.BerrySelectionPrinciple
public import CHO.BerryBundle
public import CHO.BerryBundleRealization
public import CHO.BerryOverlapGauge
public import CHO.BerryChartCurvature
public import CHO.BerryLatitudeEnergy
public import CHO.BerryYangMills
public import CHO.BerryYangMillsBounds
public import CHO.BerryYangMillsSharpness
public import CHO.BerryLuneSharpness
public import CHO.BerryHolonomyEstimate
public import CHO.BerryHolonomyVariation
public import CHO.UnitaryLoop
public import CHO.SphereLength
public import CHO.BerryPolarEnergy
public import CHO.BerrySphereArea
public import CHO.BerryPolarFrame
public import CHO.BerryPolarProjected
public import CHO.BerryAmbientDensity
public import CHO.BerryProjectedCurvature
public import CHO.BerryProjectedRegularity
public import CHO.BerryProjectedLift
public import CHO.BerryCartesianFrames
public import CHO.BerryCartesianCoordinates
public import CHO.BerryCartesianCurvature
public import CHO.BerryCentralProjected
public import CHO.BerryCentralRotation
public import CHO.BerrySmoothBundle
public import CHO.BerryBundledConnection
public import CHO.BerryBundledCurvature
public import CHO.BerryBundledTransport
public import CHO.BerryBundledRealization
public import CHO.BlochProjector
public import CHO.BoundaryFrame
public import CHO.CubicNormSymmetry
public import CHO.Gibbs
public import CHO.Jordan
public import CHO.JordanMinimal
public import CHO.TraceGram
public import CHO.Spectral
public import CHO.DiagonalSpectral
public import CHO.SpectralCompletion
public import CHO.WZLevel
public import CHO.WZMatrixHolonomy
public import Mathlib.Tactic.NormNum
public import Mathlib.Analysis.Analytic.Uniqueness

public section

open scoped Interval
open scoped NNReal
open unitInterval

namespace CHO

example :
    (fderiv ℝ berrySphericalMap ![(2 : ℝ), Real.pi / 2, 0]).det = 4 := by
  rw [(berrySphericalMap_hasFDerivAt _).fderiv, berrySphericalDerivative_det]
  norm_num

example :
    (fderiv ℝ berrySphericalMap ![(2 : ℝ), 0, 0]).det = 0 := by
  rw [(berrySphericalMap_hasFDerivAt _).fderiv, berrySphericalDerivative_det]
  norm_num

/-- A nonconstant density, odd between the two hemispheres, has zero integral. -/
example : (∫ v : BerryRoundSphere, v.1 2 ∂berryRoundArea) = 0 := by
  have hc : Continuous (fun v : BerryRoundSphere => v.1 2) :=
    (PiLp.continuous_apply 2 (fun _ : Fin 3 => ℝ) 2).comp continuous_subtype_val
  rw [berryRoundArea_integral_polar _ hc]
  simp [berrySphericalUnit, berrySphericalUnitVector, berrySphericalMap,
    integral_sin_mul_cos₁]

example (θ φ : ℝ) :
    ((berrySphericalUnit θ (φ + 2 * Real.pi)).1 0,
      (berrySphericalUnit θ (φ + 2 * Real.pi)).1 1,
      (berrySphericalUnit θ (φ + 2 * Real.pi)).1 2) = berryTheta_sphere θ φ := by
  rw [berrySphericalUnit_longitude_periodic, berrySphericalUnit_eq_berryTheta_sphere]

/-- The Cartesian `dx ∧ dy` form has polar-frame coefficient `cos θ`. -/
example (θ φ : ℝ) :
    ∃ Ω : (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ] ℝ,
      (∀ x, Ω x x = 0) ∧
      Ω (berryTheta_meridian θ φ) (berryTheta_unit_longitude φ) = Real.cos θ := by
  let Ω : (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ] ℝ := {
    toFun := fun x => {
      toFun := fun y => x.1 * y.2.1 - x.2.1 * y.1
      map_add' := by intro y z; dsimp; ring
      map_smul' := by intro c y; dsimp; ring }
    map_add' := by intro x y; apply LinearMap.ext; intro z; dsimp; ring
    map_smul' := by intro c x; apply LinearMap.ext; intro z; dsimp; ring }
  have halt : ∀ x, Ω x x = 0 := by intro x; dsimp [Ω]; ring
  refine ⟨Ω, halt, ?_⟩
  simpa [Ω] using berryPolar_alternating_dual Ω halt θ φ

section
open scoped ContDiff Matrix Matrix.Norms.Frobenius

example :
    ∃ M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      Mᴴ = -M ∧
      ((BerryBundle.polarCarrierFrame 0 0)ᴴ * M *
        BerryBundle.polarCarrierFrame 0 0) 0 1 = 1 ∧
      berryAmbientDensity (fun _ => M) (berrySphericalUnit 0 0) =
        ‖(Matrix.single 0 1 1 - Matrix.single 1 0 1 :
          Matrix (Fin 432) (Fin 432) ℂ)‖ ^ 2 := by
  let S : Matrix (Fin 432) (Fin 432) ℂ := Matrix.single 0 1 1 - Matrix.single 1 0 1
  have hs : Sᴴ = -S := by
    simp [S, Matrix.conjTranspose_sub, Matrix.conjTranspose_single, neg_sub]
  obtain ⟨M, hM, hc⟩ :=
    BerryBundle.polarCarrierFrame_compressed_surjective_skew 0 0 S hs
  refine ⟨M, hM, ?_, ?_⟩
  · rw [hc]
    norm_num [S, Matrix.single_apply]
  · rw [berryAmbientDensity_polar, hc]

example (a φ : ℝ) (ha : 0 < a) :
    berryCentralSphereDensity a (berrySphericalUnit (Real.pi / 2) φ) =
        ‖BerryBundle.northLatitudeCurvature a 0 φ‖ ^ 2 ∧
      berryCentralSphereDensity a (berrySphericalUnit (Real.pi / 2) φ) =
        ‖BerryBundle.southLatitudeCurvature a 0 φ‖ ^ 2 := by
  constructor
  · simpa using berryCentralSphereDensity_eq_north a (Real.pi / 2) φ ha (by simp)
  · simpa using berryCentralSphereDensity_eq_south a (Real.pi / 2) φ ha (by simp)

example (a θ φ : ℝ) :
    (BerryBundle.polarCarrierFrame θ φ)ᴴ *
        berryAmbientAreaForm (berryCentralAmbientMatrix a) (berrySphericalUnit θ φ)
          (berryTheta_meridian θ φ) (berryTheta_unit_longitude φ) *
            BerryBundle.polarCarrierFrame θ φ =
      BerryBundle.centralCurvatureMatrix a (Real.cos θ) := by
  rw [berryAmbientAreaForm_polar, berryCentralAmbientMatrix_compress]

example :
    (∫ _ : BerryRoundSphere, ‖berrySparseCurvatureMatrix (n := 431)‖ ^ 2
      ∂berryRoundArea) = Real.pi := by
  exact berryRoundArea_sparse_energy

end

section
open scoped ContDiff Matrix Matrix.Norms.Frobenius

noncomputable local instance (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

/-- A concrete parameter gives the actual central equatorial holonomy
and the central-profile curvature in the same projected connection. -/
example :
    ∃ p : ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      p 0 = 1 ∧
      (∀ t ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
        HasDerivAt p
        (-((-berryProjectedPolarLongitude (berryCentralAmbientPotential (1 / 2))
          (-t) (Real.pi / 2)) * p t)) t) ∧
      berryCentralEquatorGauge (2 * Real.pi) * p (2 * Real.pi) =
        Matrix.diagonal (fun _ => (Circle.exp (Real.pi / 432) : ℂ)) ∧
      berryPolarAmbientCurvature
        (berryProjectedSphereForm (berryCentralAmbientPotential (1 / 2))
        (fderiv ℝ (berryCentralAmbientPotential (1 / 2)))) 0 (Real.pi / 2) =
        BerryBundle.centralCurvatureMatrix (1 / 2) 0 := by
  obtain ⟨p, hp0, hp, hhol⟩ :=
    berryCentralEquator_holonomy (1 / 2) (by norm_num) (by norm_num)
  refine ⟨p, hp0, fun t ht => (hp t ht).1, hhol, ?_⟩
  simpa using berryCentralProjected_curvature (1 / 2) (Real.pi / 2) 0
    (by norm_num) (by simp)

example :
    berryCentralAmbientPotential (1 / 2) (1, 0, 0) (0, 1, 0) (Sum.inl 0) (Sum.inl 0) ≠ 0 := by
  have hc : berrySmoothCentralCoefficient (1 / 2) 0 ≠ 0 :=
    ne_of_lt (berrySmoothCentralCoefficient_zero_neg (1 / 2) (by norm_num) (by norm_num))
  rw [berryCentralAmbientPotential_apply]
  simp only [berryAzimuth, mul_one, mul_zero, sub_zero,
    Matrix.smul_apply, Complex.real_smul, berryCentralDeformationMatrix,
    Matrix.diagonal_apply_eq]
  norm_num only [zero_pow, zero_add]
  have hr : (0 : ℝ) < 1 / (Real.sqrt (17 / 16) + 1 / 4) := by positivity
  exact mul_ne_zero (by exact_mod_cast (ne_of_gt hr))
    (mul_ne_zero (by exact_mod_cast hc) Complex.I_ne_zero)

/-- A bump-dependent, non-analytic connection exercises the genuine
`C∞` version of the projected transport theorem. -/
example :
    ∃ A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      ContDiff ℝ ∞ A ∧ ¬ContDiff ℝ ⊤ A ∧
      (∀ θ φ v, (A (berryTheta_sphere θ φ) v)ᴴ = -A (berryTheta_sphere θ φ) v) ∧
      ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ, p 0 0 = 1 ∧
        ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
            Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
          Real.pi + Real.pi * (431 / 432) <
            ∫ v, berryAmbientDensity
              (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v
                ∂berryRoundArea) := by
  let f : ContDiffBump (0 : ℝ) := ⟨1, 2, by norm_num, by norm_num⟩
  have hf : ContDiff ℝ ∞ f := f.contDiff
  have hfnot : ¬ContDiff ℝ ⊤ f := by
    intro ha
    have heq : (f : ℝ → ℝ) = fun _ => 1 :=
      ha.analyticOnNhd.eq_of_eventuallyEq analyticOnNhd_const f.eventuallyEq_one
    have hz : f 3 = 0 := f.zero_of_le_dist (by norm_num [f, Real.dist_eq])
    rw [heq] at hz
    norm_num at hz
  let M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
    Matrix.single (Sum.inl 0) (Sum.inr 0) 1 - Matrix.single (Sum.inr 0) (Sum.inl 0) 1
  let L : (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
    (ContinuousLinearMap.fst ℝ ℝ (ℝ × ℝ)).smulRight M
  let A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ := fun x => f x.1 • L
  have hm : Mᴴ = -M := by
    simp [M, Matrix.conjTranspose_sub, Matrix.conjTranspose_single, neg_sub]
  have hs : ContDiff ℝ ∞ A := (hf.comp contDiff_fst).smul contDiff_const
  have hu : ∀ θ φ v, (A (berryTheta_sphere θ φ) v)ᴴ =
      -A (berryTheta_sphere θ φ) v := by
    intro θ φ v
    simp [A, L, hm, Matrix.conjTranspose_smul]
  have hn : ¬ContDiff ℝ ⊤ A := by
    intro ha
    let e : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ →ₗ[ℝ] ℂ := {
      toFun := fun N => N (Sum.inl 0) (Sum.inr 0)
      map_add' := by intro N P; rfl
      map_smul' := by intro c N; rfl }
    have hline : ContDiff ℝ ⊤ (fun t : ℝ => A (t, 0, 0)) := ha.comp (by fun_prop)
    have hv := hline.clm_apply
      (contDiff_const : ContDiff ℝ ⊤ (fun _ : ℝ => ((1, 0, 0) : ℝ × ℝ × ℝ)))
    have he := e.toContinuousLinearMap.contDiff.comp hv
    have hr := Complex.reCLM.contDiff.comp he
    apply hfnot
    convert hr using 1
    funext t
    simp only [Function.comp_apply, Complex.reCLM_apply, LinearMap.coe_toContinuousLinearMap',
      A, L, smul_apply, ContinuousLinearMap.smulRight_apply]
    rw [show (ContinuousLinearMap.fst ℝ ℝ (ℝ × ℝ)) (1, 0, 0) = 1 from rfl, one_smul]
    change f t = ((f t • M) (Sum.inl 0) (Sum.inr 0)).re
    simp [M, Matrix.sub_apply, Complex.real_smul]
  refine ⟨A, hs, hn, hu, ?_⟩
  obtain ⟨p, _, hp, hbound⟩ := berryProjectedSmooth_transport_and_central_bound A hs hu
  exact ⟨p, (hp 0 ⟨by norm_num, by positivity⟩).1, hbound⟩

/-- A non-skew ambient matrix can have a skew carrier compression. -/
example :
    ∃ (U : Matrix (Fin 2) (Fin 1) ℂ) (M : Matrix (Fin 2) (Fin 2) ℂ),
      Uᴴ * U = 1 ∧ Mᴴ ≠ -M ∧
      (Uᴴ * M * U)ᴴ = -(Uᴴ * M * U) ∧
      Uᴴ * ((1 / 2 : ℝ) • (M - Mᴴ)) * U = Uᴴ * M * U := by
  let U : Matrix (Fin 2) (Fin 1) ℂ := ![![1], ![0] ]
  let M : Matrix (Fin 2) (Fin 2) ℂ := ![![Complex.I, 0], ![0, 1] ]
  have hu : Uᴴ * U = 1 := by
    ext i j
    fin_cases i
    fin_cases j
    simp only [Matrix.mul_apply, Matrix.conjTranspose_apply, Fin.sum_univ_two]
    norm_num [U]
  have hm : Mᴴ ≠ -M := by
    intro h
    have h' := congrFun (congrFun h 1) 1
    simp only [Matrix.conjTranspose_apply, Matrix.neg_apply] at h'
    norm_num [M] at h'
  have hc : (Uᴴ * M * U)ᴴ = -(Uᴴ * M * U) := by
    ext i j
    fin_cases i
    fin_cases j
    simp only [Matrix.conjTranspose_apply, Matrix.neg_apply, Matrix.mul_apply, Fin.sum_univ_two]
    norm_num [U, M]
  exact ⟨U, M, hu, hm, hc, berryAmbientSkewPart_compress U M hc⟩

/-- A varying carrier frame lifts an off-diagonal skew one-form smoothly
and recovers its nonzero carrier coefficient. -/
example :
    ∃ (M : Matrix (Fin 432) (Fin 432) ℂ)
      (A : ℝ × ℝ → ℝ →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ),
      M 0 1 = 1 ∧ ContDiff ℝ ∞ A ∧
      ∀ θ φ v, (BerryBundle.polarCarrierFrame θ φ)ᴴ * A (θ, φ) v *
          BerryBundle.polarCarrierFrame θ φ = v • M ∧
        (A (θ, φ) v)ᴴ = -A (θ, φ) v := by
  let M : Matrix (Fin 432) (Fin 432) ℂ :=
    Matrix.single 0 1 1 - Matrix.single 1 0 1
  let D : ℝ →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    (ContinuousLinearMap.id ℝ ℝ).smulRight M
  let F : ℝ × ℝ → Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
    fun z => BerryBundle.polarCarrierFrame z.1 z.2
  let A := fun z => berryLocalFrameLift (F z) D
  have hm : Mᴴ = -M := by
    simp [M, Matrix.conjTranspose_sub, Matrix.conjTranspose_single, neg_sub]
  have hs : ContDiff ℝ ∞ A := contDiffOn_univ.mp
    (berryLocalFrameLift_smoothOn F (fun _ => D)
      (BerryBundle.polarCarrierFrame_smooth.of_le le_top).contDiffOn contDiffOn_const)
  refine ⟨M, A, ?_, hs, ?_⟩
  · norm_num [M, Matrix.sub_apply, Matrix.single_apply]
  · intro θ φ v
    constructor
    · simpa [A, D, F] using berryLocalFrameLift_compress (F (θ, φ)) D v
        (BerryBundle.polarCarrierFrame_orthonormal θ φ)
    · apply berryLocalFrameLift_skew
      simp [D, Matrix.conjTranspose_smul, hm]

/-- A nontrivial unitary frame change alters local coefficients but not
their ambient lift. -/
example :
    ∃ (W : Matrix (Fin 2) (Fin 2) ℂ)
      (D : ℝ →L[ℝ] Matrix (Fin 2) (Fin 2) ℂ),
      W * Wᴴ = 1 ∧ berryLocalFrameLift Wᴴ D 1 ≠ D 1 ∧
      ∀ F : Matrix (Fin 3) (Fin 2) ℂ, ∀ v,
        berryLocalFrameLift (F * W) (berryLocalFrameLift Wᴴ D) v =
          berryLocalFrameLift F D v := by
  let W : Matrix (Fin 2) (Fin 2) ℂ := Matrix.diagonal ![(1 : ℂ), -1]
  let M : Matrix (Fin 2) (Fin 2) ℂ :=
    Matrix.single 0 1 1 - Matrix.single 1 0 1
  let D : ℝ →L[ℝ] Matrix (Fin 2) (Fin 2) ℂ :=
    (ContinuousLinearMap.id ℝ ℝ).smulRight M
  have hW : W * Wᴴ = 1 := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      norm_num [W, Matrix.mul_apply, Matrix.conjTranspose_apply, Fin.sum_univ_two]
  have hne : berryLocalFrameLift Wᴴ D 1 ≠ D 1 := by
    intro h
    have h' := congrFun (congrFun h 0) 1
    norm_num [berryLocalFrameLift_apply, D, M, W, Matrix.mul_apply,
      Matrix.conjTranspose_apply, Fin.sum_univ_two, Matrix.single_apply] at h'
  exact ⟨W, D, hW, hne, fun F v => berryLocalFrameLift_unitary_change F W D v hW⟩

/-- The two smooth Cartesian frames reconstruct the carrier at their
respective poles, where longitude coordinates are singular. -/
example :
    berryCartesianCarrierFrame false (0, 0, 1) *
        (berryCartesianCarrierFrame false (0, 0, 1))ᴴ =
      berryCartesianCarrierProjector (0, 0, 1) ∧
    berryCartesianCarrierFrame true (0, 0, -1) *
        (berryCartesianCarrierFrame true (0, 0, -1))ᴴ =
      berryCartesianCarrierProjector (0, 0, -1) := by
  constructor
  · exact berryCartesianCarrierFrame_projector false
      ⟨(0, 0, 1), by norm_num⟩ (by norm_num [berryCartesianChart])
  · exact berryCartesianCarrierFrame_projector true
      ⟨(0, 0, -1), by norm_num⟩ (by norm_num [berryCartesianChart])

/-- A nonzero chart one-form pulls back to a nonzero tangent coefficient
while its radial extension vanishes at the north pole. -/
example :
    ∃ a : (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ,
      (berryStereographicPullback false a (0, 0, 1) (1, 0, 0)) 1 2 = 1 / 2 ∧
      berryStereographicPullback false a (0, 0, 1) (0, 0, 1) = 0 := by
  let M : Matrix (Fin 432) (Fin 432) ℂ := Matrix.single 1 2 1 - Matrix.single 2 1 1
  let a : (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    fun _ => (ContinuousLinearMap.fst ℝ ℝ ℝ).smulRight M
  have hp : (0, 0, 1) ∈ berryCartesianChart false := by
    norm_num [berryCartesianChart]
  have hdiff := (berryStereographicCoordinates_smooth false).contDiffAt
    ((berryCartesianChart_open false).mem_nhds hp)
  have hline := (hdiff.differentiableAt (by simp)).hasFDerivAt.comp_hasDerivAt 0
    ((hasDerivAt_id (0 : ℝ)).prodMk
      ((hasDerivAt_const 0 (0 : ℝ)).prodMk (hasDerivAt_const 0 (1 : ℝ))))
  have hline' : HasDerivAt (fun t : ℝ => berryStereographicCoordinates false (t, 0, 1))
      (fderiv ℝ (berryStereographicCoordinates false) (0, 0, 1) (1, 0, 0)) 0 := by
    simpa only [Function.comp_def, id_eq] using hline
  have hexp : HasDerivAt (fun t : ℝ => berryStereographicCoordinates false (t, 0, 1))
      ((1 / 2 : ℝ), 0) 0 := by
    convert ((hasDerivAt_id (0 : ℝ)).div_const 2).prodMk (hasDerivAt_const 0 (0 : ℝ)) using 1
    funext t
    norm_num [berryStereographicCoordinates, berryStereographicDenominator]
  have hd := hline'.unique hexp
  have hv : berryCartesianDot (0, 0, 1) (1, 0, 0) = 0 := by
    norm_num [berryCartesianDot_apply]
  refine ⟨a, ?_, ?_⟩
  · rw [berryStereographicPullback_tangent false a _ _ hv, hd]
    norm_num [a, M, Matrix.sub_apply, Matrix.single_apply]
  · exact berryStereographicPullback_radial false a _
      (berryCartesianSphere_of_equation _ (by norm_num))

/-- Two smooth stereographic chart one-forms give transport and the strict
bound when their midpoint is central. -/
example :
    ∃ (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
      (p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ),
      ContDiff ℝ ∞ A ∧ p 0 0 = 1 ∧
      ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
          Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
        Real.pi + Real.pi * (431 / 432) <
          ∫ v, berryAmbientDensity
            (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v
              ∂berryRoundArea) := by
  let a : Bool → (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    fun _ _ => 0
  obtain ⟨A, hA, _, _, p, _, hp, hbound⟩ :=
    berryStereographic_transport_and_bound a (by intros; exact contDiff_const)
      (by intros; simp [a]) (by intros; simp [a])
  exact ⟨A, p, hA, (hp 0 ⟨by norm_num, by positivity⟩).1, hbound⟩

/-- The chart reference is recovered by the lift, with the same sphere energy
as the undeformed ambient connection. -/
example :
    ∃ A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      (∀ b x w, berryStereographicProjectedCoefficient A b x w =
        berryStereographicReference b x w) ∧
      BerryStereographicConnection.reference.energy =
        (∫ v, berryAmbientDensity
          (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v ∂berryRoundArea) ∧
      (∫ v, berryAmbientDensity
        (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v ∂berryRoundArea) =
      ∫ v, berryAmbientDensity
        (berryAmbientDual (berryProjectedSphereForm (fun _ => 0) (fderiv ℝ (fun _ => 0))))
          v ∂berryRoundArea := by
  obtain ⟨A, hA, hskew, hcoeff⟩ := BerryStereographicConnection.reference.ambient_realization
  refine ⟨A, hcoeff, BerryStereographicConnection.reference.energy_eq_projected A hA hskew hcoeff,
    berryStereographicProjectedCoefficient_energy_unique A (fun _ => 0)
      hA contDiff_const hskew (by intros; simp) ?_⟩
  intro b x w
  rw [hcoeff]
  simp [BerryStereographicConnection.reference, berryStereographicProjectedCoefficient]

/-- The two Cartesian charts support a nonzero off-diagonal carrier
one-form, and the resulting projected connection has the conditional bound. -/
example :
    ∃ (D : Bool → (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 432) (Fin 432) ℂ),
      D false (0, 0, 1) (1, 0, 0) 1 2 = 1 ∧
      ∃ (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
          Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
        (p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ),
        ContDiff ℝ ∞ A ∧ p 0 0 = 1 ∧
        ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
            Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
          Real.pi + Real.pi * (431 / 432) <
            ∫ v, berryAmbientDensity
              (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v
                ∂berryRoundArea) := by
  let M : Matrix (Fin 432) (Fin 432) ℂ :=
    Matrix.single 1 2 1 - Matrix.single 2 1 1
  let C : (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    (ContinuousLinearMap.fst ℝ ℝ (ℝ × ℝ)).smulRight M
  let D : Bool → (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 432) (Fin 432) ℂ := fun _ _ => C
  have hm : Mᴴ = -M := by
    simp [M, Matrix.conjTranspose_sub, Matrix.conjTranspose_single, neg_sub]
  have hM (q : BlochSphere) :
      (berryCartesianCarrierGauge q)ᴴ * M * berryCartesianCarrierGauge q = M := by
    rw [berryCartesianCarrierGauge, Matrix.diagonal_conjTranspose]
    ext i j
    rw [Matrix.mul_diagonal, Matrix.diagonal_mul]
    by_cases hi1 : i = 1 <;> by_cases hi2 : i = 2 <;>
      by_cases hj1 : j = 1 <;> by_cases hj2 : j = 2 <;>
      simp [M, hi1, hi2, hj1, hj2, eq_comm]
  have ht (q : BlochSphere) (_ : q ∈ BerryBundle.north ∩ BerryBundle.south)
      (v : ℝ × ℝ × ℝ) :
      D false q.1 v =
        (berryCartesianCarrierGauge q)ᴴ * D true q.1 v * berryCartesianCarrierGauge q := by
    change v.1 • M =
      (berryCartesianCarrierGauge q)ᴴ * (v.1 • M) * berryCartesianCarrierGauge q
    rw [Matrix.mul_smul, Matrix.smul_mul, hM]
  obtain ⟨A, hA, _, _, p, _, hp, hbound⟩ :=
    berryCartesianFrame_transport_and_bound D (fun _ => contDiffOn_const)
      (by intros b x _ _ v; simp [D, C, Matrix.conjTranspose_smul, hm]) ht
  refine ⟨D, ?_, A, p, hA, (hp 0 ⟨by norm_num, by positivity⟩).1, hbound⟩
  norm_num [D, C, M, Matrix.sub_apply, Matrix.single_apply]

/-- Gluing observes only the first coordinate, even across a genuine
two-patch cover whose representatives differ on the overlap. -/
example :
    ∃ C : ℝ → ℝ × ℝ, ContDiff ℝ ∞ C ∧
      ∀ x ∈ Set.Icc (-1 : ℝ) 1, (C x).1 = x := by
  let U : Bool → Set ℝ := fun i =>
    if i then Set.Ioi (-(1 / 2 : ℝ)) else Set.Iio (1 / 2 : ℝ)
  let localB : Bool → ℝ → ℝ × ℝ := fun i x => (x, if i then 1 else 0)
  let L : (ℝ × ℝ) →ₗ[ℝ] ℝ := LinearMap.fst ℝ ℝ ℝ
  have hU (i : Bool) : IsOpen (U i) := by
    cases i <;> simp [U, isOpen_Ioi, isOpen_Iio]
  have hcover : Set.Icc (-1 : ℝ) 1 ⊆ ⋃ i, U i := by
    intro x _
    by_cases h : x < (1 / 2 : ℝ)
    · exact Set.mem_iUnion.mpr ⟨false, by simpa [U] using h⟩
    · have hx : -(1 / 2 : ℝ) < x := by linarith
      exact Set.mem_iUnion.mpr ⟨true, by simpa [U] using hx⟩
  have hlocal (i : Bool) : ContDiffOn ℝ ∞ (localB i) (U i) := by
    cases i <;> exact (show ContDiff ℝ ∞ (localB _) by
      dsimp [localB]
      fun_prop).contDiffOn
  obtain ⟨C, hC, hmatch⟩ :=
    berrySmooth_glue_linear_observations isClosed_Icc U hU hcover
      (fun x => (x, 0)) localB hlocal (fun _ => {L}) (by
        intro i x _ _ T hT
        have : T = L := hT
        subst T
        simp [L, localB])
  exact ⟨C, hC, fun x hx => hmatch x hx L rfl⟩

/-- A nonzero radial ambient perturbation changes neither the projected
connection nor its curvature energy. -/
example :
    ∃ B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      ContDiff ℝ ∞ B ∧
      B (1, 0, 0) (1, 0, 0) (Sum.inl 0) (Sum.inr 0) = 1 ∧
      (∀ θ φ v, (B (berryTheta_sphere θ φ) v)ᴴ = -B (berryTheta_sphere θ φ) v) ∧
      (∫ v, berryAmbientDensity
        (berryAmbientDual (berryProjectedSphereForm B (fderiv ℝ B))) v ∂berryRoundArea) =
      ∫ v, berryAmbientDensity
        (berryAmbientDual (berryProjectedSphereForm (fun _ => 0)
          (fderiv ℝ (fun _ => 0)))) v ∂berryRoundArea ∧
      ∃ localB : Bool → (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
          Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
        localB false (1, 0, 0) (1, 0, 0) (Sum.inl 0) (Sum.inr 0) = 0 ∧
        localB true (1, 0, 0) (1, 0, 0) (Sum.inl 0) (Sum.inr 0) = 1 ∧
        ∃ (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
            Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
          (p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ),
          ContDiff ℝ ∞ A ∧ p 0 0 = 1 ∧
          ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
              Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
            Real.pi + Real.pi * (431 / 432) <
              ∫ v, berryAmbientDensity
                (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v
                  ∂berryRoundArea) := by
  let M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
    Matrix.single (Sum.inl 0) (Sum.inr 0) 1 - Matrix.single (Sum.inr 0) (Sum.inl 0) 1
  let X := (ContinuousLinearMap.fst ℝ ℝ (ℝ × ℝ)).smulRight M
  let Y := ((ContinuousLinearMap.fst ℝ ℝ ℝ).comp
    (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ))).smulRight M
  let Z := ((ContinuousLinearMap.snd ℝ ℝ ℝ).comp
    (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ))).smulRight M
  let B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
    fun p => p.1 • X + p.2.1 • Y + p.2.2 • Z
  have happ (p v : ℝ × ℝ × ℝ) :
      B p v = (p.1 * v.1 + p.2.1 * v.2.1 + p.2.2 * v.2.2) • M := by
    simp only [B, X, Y, Z, add_apply, smul_apply, ContinuousLinearMap.smulRight_apply,
      ContinuousLinearMap.comp_apply, smul_smul]
    rw [← add_smul, ← add_smul]
    rfl
  have hm : Mᴴ = -M := by
    simp [M, Matrix.conjTranspose_sub, Matrix.conjTranspose_single, neg_sub]
  have hs : ContDiff ℝ ∞ B := by
    dsimp [B]
    fun_prop
  have hu : ∀ θ φ v, (B (berryTheta_sphere θ φ) v)ᴴ =
      -B (berryTheta_sphere θ φ) v := by
    intro θ φ v
    rw [happ]
    simp [Matrix.conjTranspose_smul, hm]
  have hmer (θ φ : ℝ) :
      B (berryTheta_sphere θ φ) (berryTheta_meridian θ φ) = 0 := by
    rw [happ]
    have hc : Real.cos φ ^ 2 + Real.sin φ ^ 2 = 1 := by
      linarith [Real.sin_sq_add_cos_sq φ]
    have hh : (berryTheta_sphere θ φ).1 * (berryTheta_meridian θ φ).1 +
        (berryTheta_sphere θ φ).2.1 * (berryTheta_meridian θ φ).2.1 +
        (berryTheta_sphere θ φ).2.2 * (berryTheta_meridian θ φ).2.2 = 0 := by
      simp only [berryTheta_sphere, berryTheta_meridian]
      calc
        _ = Real.sin θ * Real.cos θ * (Real.cos φ ^ 2 + Real.sin φ ^ 2 - 1) := by ring
        _ = 0 := by rw [hc]; ring
    rw [hh]
    exact zero_smul ℝ M
  have hlon (θ φ : ℝ) :
      B (berryTheta_sphere θ φ) (berryTheta_longitude θ φ) = 0 := by
    rw [happ]
    have hh : (berryTheta_sphere θ φ).1 * (berryTheta_longitude θ φ).1 +
        (berryTheta_sphere θ φ).2.1 * (berryTheta_longitude θ φ).2.1 +
        (berryTheta_sphere θ φ).2.2 * (berryTheta_longitude θ φ).2.2 = 0 := by
      simp only [berryTheta_sphere, berryTheta_longitude]
      ring
    rw [hh]
    exact zero_smul ℝ M
  have heq (φ θ : ℝ) :
      berryProjectedPolarMeridian B φ θ = berryProjectedPolarMeridian (fun _ => 0) φ θ ∧
        berryProjectedPolarLongitude B φ θ =
          berryProjectedPolarLongitude (fun _ => 0) φ θ := by
    simp [berryProjectedPolarMeridian, berryProjectedPolarLongitude, hmer, hlon]
  have hnonzero : B (1, 0, 0) (1, 0, 0) (Sum.inl 0) (Sum.inr 0) = 1 := by
    rw [happ]
    norm_num [M, Matrix.sub_apply, Matrix.single_apply]
  refine ⟨B, hs, hnonzero, hu, ?_, ?_⟩
  · exact berryProjectedSmooth_energy_eq_of_coefficients B (fun _ => 0) hs contDiff_const hu
      (by intros; simp) heq
  · let localB : Bool → (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
      fun i => if i then B else fun _ => 0
    have hlocal (i : Bool) : ContDiffOn ℝ ∞ (localB i) Set.univ := by
      cases i
      · exact contDiff_const.contDiffOn
      · exact hs.contDiffOn
    have hmatch (i : Bool) (θ φ : ℝ) (_ : berryTheta_sphere θ φ ∈ Set.univ) :
        berryProjectedPolarMeridian (localB i) φ θ =
            berryProjectedPolarMeridian (fun _ => 0) φ θ ∧
        berryProjectedPolarLongitude (localB i) φ θ =
            berryProjectedPolarLongitude (fun _ => 0) φ θ := by
      cases i
      · exact ⟨rfl, rfl⟩
      · exact heq φ θ
    have hcompat (i j : Bool) (θ φ : ℝ)
        (hi : berryTheta_sphere θ φ ∈ Set.univ) (hj : berryTheta_sphere θ φ ∈ Set.univ) :
        berryProjectedPolarMeridian (localB i) φ θ =
            berryProjectedPolarMeridian (localB j) φ θ ∧
        berryProjectedPolarLongitude (localB i) φ θ =
            berryProjectedPolarLongitude (localB j) φ θ :=
      ⟨(hmatch i θ φ hi).1.trans (hmatch j θ φ hj).1.symm,
        (hmatch i θ φ hi).2.trans (hmatch j θ φ hj).2.symm⟩
    have hlocalunitary (i : Bool) (θ φ : ℝ) (_ : berryTheta_sphere θ φ ∈ Set.univ) :
        (let F := BerryBundle.polarCarrierFrame θ φ
         let N := localB i (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
         (Fᴴ * N * F)ᴴ = -(Fᴴ * N * F)) ∧
        (let F := BerryBundle.polarCarrierFrame θ φ
         let N := localB i (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
         (Fᴴ * N * F)ᴴ = -(Fᴴ * N * F)) := by
      cases i <;> simp [localB, hmer, hlon]
    obtain ⟨A, hA, _, _, p, _, hp, hbound⟩ :=
      berryProjected_compatible_local_transport_and_bound (fun _ : Bool => Set.univ)
        (fun _ => isOpen_univ) (by intro x _; exact Set.mem_iUnion.mpr ⟨false, trivial⟩)
        localB hlocal hcompat hlocalunitary
    exact ⟨localB, by simp [localB], by simpa [localB] using hnonzero,
      A, p, hA, (hp 0 ⟨by norm_num, by positivity⟩).1, hbound⟩

/-- A smooth off-diagonal ambient connection satisfies the regularity and
transport theorem without diagonalizing the coefficients. -/
example :
    ∃ A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      ContDiff ℝ ⊤ A ∧
      (∀ θ φ v, (A (berryTheta_sphere θ φ) v)ᴴ = -A (berryTheta_sphere θ φ) v) ∧
      A (0, 0, 0) (1, 0, 0) (Sum.inl 0) (Sum.inr 0) = 1 ∧
      ContDiff ℝ ⊤ (fun z : ℝ × ℝ => berryProjectedPolarMeridian A z.1 z.2) ∧
      ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ, p 0 0 = 1 ∧
        ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
            Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
          Real.pi + Real.pi * (431 / 432) <
            ∫ v, berryAmbientDensity
              (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v
                ∂berryRoundArea) := by
  let M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
    Matrix.single (Sum.inl 0) (Sum.inr 0) 1 - Matrix.single (Sum.inr 0) (Sum.inl 0) 1
  let A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
    fun _ => (ContinuousLinearMap.fst ℝ ℝ (ℝ × ℝ)).smulRight M
  have hm : Mᴴ = -M := by
    simp [M, Matrix.conjTranspose_sub, Matrix.conjTranspose_single, neg_sub]
  have hs : ContDiff ℝ ⊤ A := contDiff_const
  have hu : ∀ θ φ v, (A (berryTheta_sphere θ φ) v)ᴴ =
      -A (berryTheta_sphere θ φ) v := by
    intro θ φ v
    simp [A, hm, Matrix.conjTranspose_smul]
  refine ⟨A, hs, hu, ?_, (berryProjectedPolar_coefficients_smooth A hs).1, ?_⟩
  · norm_num [A, M, Matrix.sub_apply, Matrix.single_apply]
  · obtain ⟨p, _, hp, hbound⟩ :=
      berryProjectedSmooth_transport_and_central_bound A (hs.of_le le_top) hu
    exact ⟨p, (hp 0 ⟨by norm_num, by positivity⟩).1, hbound⟩

end

section
open scoped Matrix

example :
    berryCarrierProjectorDifferential (0, 1, 0) (Sum.inl 0) (Sum.inl 1) =
      -Complex.I / 2 := by
  change (blochProjector 0 1 0 - blochProjector 0 0 0) 0 1 = _
  simp only [Matrix.sub_apply]
  norm_num [blochProjector]
  ring

/-- The normal term can cancel an off-diagonal ambient commutator even
when the projected connection coefficients vanish. -/
example :
    ∃ U : Matrix (Fin 3) (Fin 2) ℂ, ∃ B C : Matrix (Fin 3) (Fin 3) ℂ,
      Uᴴ * U = 1 ∧ Bᴴ = -B ∧ Cᴴ = -C ∧
      (Uᴴ * (B * C - C * B) * U) 0 1 = -1 ∧
      (((B * U)ᴴ * (1 - U * Uᴴ) * (C * U) -
        (C * U)ᴴ * (1 - U * Uᴴ) * (B * U) : Matrix (Fin 2) (Fin 2) ℂ) 0 1) = 1 := by
  let U : Matrix (Fin 3) (Fin 2) ℂ := ![![1, 0], ![0, 1], ![0, 0] ]
  let B : Matrix (Fin 3) (Fin 3) ℂ := Matrix.single 0 2 1 - Matrix.single 2 0 1
  let C : Matrix (Fin 3) (Fin 3) ℂ := Matrix.single 1 2 1 - Matrix.single 2 1 1
  refine ⟨U, B, C, ?_, ?_, ?_, ?_, ?_⟩
  · ext i j
    simp only [Matrix.mul_apply, Matrix.conjTranspose_apply, Matrix.one_apply]
    fin_cases i <;> fin_cases j <;>
      norm_num [U, Fin.sum_univ_three]
  · simp [B, Matrix.conjTranspose_sub, Matrix.conjTranspose_single, neg_sub]
  · simp [C, Matrix.conjTranspose_sub, Matrix.conjTranspose_single, neg_sub]
  · simp only [Matrix.mul_apply, Matrix.conjTranspose_apply, Matrix.sub_apply]
    norm_num [U, B, C, Fin.sum_univ_three, Fin.sum_univ_two, Matrix.single_apply]
  · simp only [Matrix.mul_apply, Matrix.conjTranspose_apply, Matrix.sub_apply, Matrix.one_apply]
    norm_num [U, B, C, Fin.sum_univ_three, Fin.sum_univ_two, Matrix.single_apply]

example :
    ∃ M : ℝ × ℝ → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      (∀ i j, ContDiff ℝ ⊤ (fun z => M z i j)) ∧
      (∀ z, (M z)ᴴ = -M z) ∧
      ((BerryBundle.polarCarrierFrame 0 0)ᴴ * M (0, 0) *
        BerryBundle.polarCarrierFrame 0 0) 0 0 = Complex.I ∧
      (∀ θ, M (θ, 2 * Real.pi) = M (θ, 0)) := by
  let S : ℝ × ℝ → Matrix (Fin 432) (Fin 432) ℂ :=
    fun _ => Complex.I • (1 : Matrix (Fin 432) (Fin 432) ℂ)
  have hs : ∀ z, (S z)ᴴ = -S z := by
    intro z
    simp [S, Matrix.conjTranspose_smul]
  have hg (θ : ℝ) : S (θ, 2 * Real.pi) =
      BerryBundle.polarCarrierCoordinateGauge θ * S (θ, 0) *
        (BerryBundle.polarCarrierCoordinateGauge θ)ᴴ := by
    simp [S, BerryBundle.polarCarrierCoordinateGauge_unitary]
  obtain ⟨M, hm, hskew, hcompress, hseam⟩ :=
    BerryBundle.polarCarrierFrame_smooth_skew_lift S (fun _ _ => contDiff_const) hs hg
  refine ⟨M, hm, hskew, ?_, hseam⟩
  have h := hcompress (0, 0)
  change (BerryBundle.polarCarrierFrame 0 0)ᴴ * M (0, 0) *
    BerryBundle.polarCarrierFrame 0 0 = S (0, 0) at h
  rw [h]
  simp [S]

example :
    ∃ M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      Mᴴ = -M ∧
      ((BerryBundle.polarCarrierFrame 0 0)ᴴ * M *
        BerryBundle.polarCarrierFrame 0 0) 0 1 = 1 ∧
      ∀ θ : ℝ,
        (BerryBundle.polarCarrierFrame θ (2 * Real.pi))ᴴ *
            BerryBundle.polarCarrierTheta θ (2 * Real.pi) +
          (BerryBundle.polarCarrierFrame θ (2 * Real.pi))ᴴ * M *
            BerryBundle.polarCarrierFrame θ (2 * Real.pi) =
        BerryBundle.polarCarrierCoordinateGauge θ *
          ((BerryBundle.polarCarrierFrame θ 0)ᴴ * BerryBundle.polarCarrierTheta θ 0 +
            (BerryBundle.polarCarrierFrame θ 0)ᴴ * M * BerryBundle.polarCarrierFrame θ 0) *
              (BerryBundle.polarCarrierCoordinateGauge θ)ᴴ -
          BerryBundle.polarCarrierCoordinateGaugeDeriv θ *
            (BerryBundle.polarCarrierCoordinateGauge θ)ᴴ := by
  let S : Matrix (Fin 432) (Fin 432) ℂ := Matrix.single 0 1 1 - Matrix.single 1 0 1
  have hs : Sᴴ = -S := by
    simp [S, Matrix.conjTranspose_sub, Matrix.conjTranspose_single, neg_sub]
  obtain ⟨M, hM, hc⟩ :=
    BerryBundle.polarCarrierFrame_compressed_surjective_skew 0 0 S hs
  refine ⟨M, hM, ?_, fun θ => BerryBundle.polarCarrierFrame_perturbed_meridian_seam θ M⟩
  · rw [hc]
    norm_num [S, Matrix.single_apply]

example (θ : ℝ) (S : Matrix (Fin 432) (Fin 432) ℂ) :
    BerryBundle.polarCarrierFrame θ (2 * Real.pi) *
        (BerryBundle.polarCarrierCoordinateGauge θ * S *
          (BerryBundle.polarCarrierCoordinateGauge θ)ᴴ) *
            (BerryBundle.polarCarrierFrame θ (2 * Real.pi))ᴴ =
      BerryBundle.polarCarrierFrame θ 0 * S * (BerryBundle.polarCarrierFrame θ 0)ᴴ :=
  BerryBundle.polarCarrierFrame_lift_seam θ S _ rfl

end

example :
    ContDiff ℝ ⊤ (fun z : ℝ × ℝ => Real.sin z.1) ∧
      (Real.sin 0 = 0 ∧ Real.sin Real.pi = 0) ∧
      ¬ ∃ F : ℝ × ℝ × ℝ → ℝ,
        DifferentiableAt ℝ F (0, 0, 1) ∧
        ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, ∀ φ,
          F (berryTheta_sphere θ φ) = Real.sin θ := by
  refine ⟨by fun_prop, ⟨Real.sin_zero, Real.sin_pi⟩, ?_⟩
  rintro ⟨F, hF, hpolar⟩
  exact berryTheta_sin_no_differentiable_north_extension F hpolar hF

example :
    BerryBundle.spinorPair
        (BerryBundle.polarCutFrame (Real.pi / 2) Real.pi)
        (BerryBundle.polarCutTheta (Real.pi / 2) Real.pi) =
      ((-(Real.pi / 2) : ℝ) : ℂ) * Complex.I := by
  rw [BerryBundle.polarCutPair_theta]
  simp

example (θ φ : ℝ) :
    BerryBundle.spinorPair
      (BerryBundle.polarCutFrame θ φ) (BerryBundle.polarCutPhi θ φ) = 0 :=
  BerryBundle.polarCutPair_phi θ φ

example {V : Type*} [AddCommGroup V] [Module ℝ V]
    (Ω : (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ] V)
    (halt : ∀ x, Ω x x = 0) :
    Ω (berryTheta_meridian 0 0) (berryTheta_unit_longitude 0) =
      Ω (berryTheta_meridian 0 (Real.pi / 2)) (berryTheta_unit_longitude (Real.pi / 2)) :=
  (BerryBundle.polarAlternating_pole_longitude_independent Ω halt 0 (Real.pi / 2)).1

example (φ : ℝ) :
    BerryBundle.polarBundleFrame (0, φ) = BerryBundle.polarBundleFrame (0, 0) :=
  BerryBundle.polarBundleFrame_north φ

example (φ : ℝ) :
    BerryBundle.polarBundleFrame (Real.pi, φ) = BerryBundle.polarBundleFrame (Real.pi, 0) :=
  BerryBundle.polarBundleFrame_south φ

example (z : ℝ × ℝ) :
    BerryBundle.fiberCoordinate (BerryBundle.polarBundleFrame z) ≠ 0 :=
  BerryBundle.polarBundleFrame_nonzero z

example (t : I) (a b : Fin 432 → ℂ)
    (hline : a 0 * BerryBundle.fiberCoordinate
        (BerryBundle.polarBundleFrame (Real.pi * t, 0)) =
      b 0 * BerryBundle.fiberCoordinate
        (BerryBundle.polarBundleFrame (Real.pi * t, 2 * Real.pi)))
    (htrivial : ∀ i, i ≠ 0 → b i = a i) :
    b = (BerryBundle.polarCarrierCoordinateSeamLoop t :
      Matrix (Fin 432) (Fin 432) ℂ).mulVec a :=
  BerryBundle.polarCarrier_coordinate_seam t a b hline htrivial

example : unitaryMatrixDetLoopWinding BerryBundle.polarCarrierSeamLoop = -1 ∧
    unitaryMatrixDetLoopWinding BerryBundle.polarCarrierCoordinateSeamLoop = 1 :=
  ⟨BerryBundle.polarCarrierSeamLoop_winding, BerryBundle.polarCarrierCoordinateSeamLoop_winding⟩

example : BerryBundle.polarCarrierCoordinateGauge 0 = 1 ∧
    BerryBundle.polarCarrierCoordinateGauge Real.pi = 1 := by
  constructor <;>
    simp [BerryBundle.polarCarrierCoordinateGauge, BerryBundle.polarCutWeight, Circle.exp_two_pi]

example : BerryBundle.polarCarrierCoordinateGaugeDeriv 0 = 0 ∧
    BerryBundle.polarCarrierCoordinateGaugeDeriv Real.pi = 0 := by
  constructor <;> simp [BerryBundle.polarCarrierCoordinateGaugeDeriv]

example : (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ) = 2 := by
  calc
    (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ) = ∫ _ in (-1 : ℝ)..1, (1 : ℝ) := by
      simpa only [smul_eq_mul, mul_one] using
        berryTheta_integral_substitution (fun _ : ℝ => (1 : ℝ)) continuous_const
    _ = 2 := by norm_num [intervalIntegral.integral_const]

example : (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * Real.cos θ) = 0 := by
  calc
    (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * Real.cos θ) =
        ∫ u in (-1 : ℝ)..1, Real.cos (Real.arccos u) := by
      simpa only [smul_eq_mul] using
        berryTheta_integral_substitution Real.cos Real.continuous_cos
    _ = ∫ u in (-1 : ℝ)..1, u := by
      apply intervalIntegral.integral_congr
      intro u hu
      rw [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] at hu
      exact Real.cos_arccos hu.1 hu.2
    _ = 0 := by rw [integral_id]; norm_num

example : VectorBundle ℂ BerryBundle.CarrierModel BerryBundle.CarrierFiber := inferInstance

example (p : BlochSphere) (c : ℂ) :
    (BerryBundle.realizationHomeomorph ⟨p, c⟩).1 =
      (p, (BerryBundle.fiberRealizationEquiv p c).1) :=
  BerryBundle.realizationHomeomorph_fiber p c

example (p : BlochSphere) (c : ℂ) :
    (∑ i, Complex.normSq (BerryBundle.eigenvector ⟨p, c⟩ i)) = Complex.normSq c :=
  BerryBundle.eigenvector_normSq_sum p c

example (y : BerryBundle.EigenTotal) :
    BerryBundle.realizationHomeomorph (BerryBundle.realizationHomeomorph.symm y) = y :=
  BerryBundle.realizationHomeomorph.apply_symm_apply y

example (p : BlochSphere) (c : ℂ) :
    (BerryBundle.albertCornerRealization ⟨p, c⟩).1 =
      (p, (BerryBundle.fiberRealizationEquiv p c).1) :=
  BerryBundle.albertCornerRealization_fiber p c

example (s : C(BlochSphere, BerryBundle.core.TotalSpace))
    (hproj : ∀ p, (s p).1 = p) : ∃ p, (s p).2 = 0 := by
  by_contra h
  push Not at h
  exact BerryBundle.no_nonzero_section s hproj h

example (t : I) (v : BerryBundle.CarrierModel) :
    let p := blochUpper (blochDiskBoundaryPath t)
    let w := (Bundle.Trivialization.coordChangeL ℂ
      ((BerryBundle.core.localTriv false).prod
        (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((BerryBundle.core.localTriv true).prod
        (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))) p) v
    Fin.cons w.1 w.2 =
      (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ).mulVec
        (Fin.cons v.1 v.2) :=
  BerryBundle.carrier_transition_matches_matrix t v

example (t : ℝ) (v : BerryBundle.CarrierModel) :
    let w := (Bundle.Trivialization.coordChangeL ℂ
      ((BerryBundle.core.localTriv true).prod
        (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((BerryBundle.core.localTriv false).prod
        (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      (BerryBundle.clockwiseEquator t)) v
    Fin.cons w.1 w.2 = (berrySmoothEquatorTransition t).mulVec (Fin.cons v.1 v.2) :=
  BerryBundle.carrier_clockwise_gauge t v

example (t : ℝ) :
    BerryBundle.planarGauge (Real.cos t) (-Real.sin t) = berrySmoothEquatorTransition t :=
  BerryBundle.planarGauge_clockwiseEquator t

example (p : BlochSphere) (hp : p ∈ BerryBundle.north ∩ BerryBundle.south) :
    BerryBundle.planarGauge p.1.1 p.1.2.1 *
      Matrix.conjTranspose (BerryBundle.planarGauge p.1.1 p.1.2.1) = 1 :=
  BerryBundle.planarGauge_unitary p hp

example (a : ℝ) (i : Fin 432) (ha : 0 < a) :
    BerryBundle.northChartCurvature (berrySparseWeight i)
        (berrySmoothCentralCoefficient a i) a 0 0 1 1 0 0 0 1 0 =
      berrySmoothCentralProfile a i 1 := by
  have h := BerryBundle.northCentralCurvature_eq a 0 0 1 1 0 0 0 1 0 i ha
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  simpa [BerryBundle.tangentArea] using h

example (ε : ℝ) (hε : 0 < ε) :
    ∃ a : ℝ, 0 < a ∧ a < 1 ∧
      BerryBundle.latitudeChartEnergy a < Real.pi + Real.pi * (431 / 432) + ε ∧
      berrySmoothEquatorHolonomy a =
        Matrix.diagonal (fun _ => (Circle.exp (Real.pi / 432) : ℂ)) := by
  obtain ⟨a, ha, ha1, he⟩ := BerryBundle.latitudeChartEnergy_approaches_bound ε hε
  exact ⟨a, ha, ha1, he, berrySmoothEquatorHolonomy_eq a ha ha1⟩

example (a : ℝ) (i : Fin 432) (ha : 0 < a) :
    BerryBundle.southChartCurvature (berrySparseWeight i)
        (berrySmoothCentralCoefficient a i) a 0 0 (-1) 0 1 0 1 0 0 =
      berrySmoothCentralProfile a i (-1) := by
  have h := BerryBundle.southCentralCurvature_eq a 0 0 (-1) 0 1 0 1 0 0 i ha
    (by norm_num) (by norm_num) (by norm_num) (by norm_num)
  simpa [BerryBundle.tangentArea] using h

-- Signed eigenvalues invalidate b*c = |N3|/a without positivity assumptions.
example : (-3 : ℝ) * 5 = (-30 : ℝ) / 2 :=
  signed_seesaw 2 (-3) 5 (-30) (by norm_num) (by norm_num)
example : |(-3 : ℝ)| * |(5 : ℝ)| = |(30 : ℝ)| / |(-2 : ℝ)| :=
  magnitude_seesaw (-2) (-3) 5 30 (by norm_num) (by norm_num)
example : (-3 : ℝ) * 5 ≠ |(-30 : ℝ)| / 2 := by norm_num

example {x : AddCircle (2 * Real.pi)} (γ : Path x x)
    (h : ∀ t, 27 • γ t = blochEquatorLoop t) : False :=
  blochEquatorLoop_no_closed_root 27 (by norm_num) γ h

example (r : C(Circle, Circle)) (h : ∀ z, r z ^ 432 = z) : False :=
  blochCirclePhase_no_global_root 432 (by norm_num) r h

example : ∃ r : C(Circle, Circle), ∀ z, r z ^ 1 = z :=
  ⟨ContinuousMap.id Circle, by simp⟩

example :
    berryEquatorHolonomy berrySparseWeight =
      Matrix.diagonal (fun i : Fin 432 => if i = 0 then (-1 : ℂ) else 1) := by
  rw [berryEquatorHolonomy_eq]
  congr 1
  funext i
  by_cases hi : i = 0 <;> simp [berrySparseWeight, hi, Circle.coe_exp, Complex.exp_pi_mul_I]

example :
    berryEquatorHolonomy (fun _ => 1 / 432) =
      Matrix.diagonal (fun _ : Fin 432 => (Circle.exp (Real.pi / 432) : ℂ)) := by
  simp only [berryEquatorHolonomy_eq, div_eq_mul_inv, one_mul]

example :
    berryYangMillsEnergy berrySparseWeight = Real.pi ∧
      berryYangMillsEnergy (fun _ => 1 / 432) =
        Real.pi + (4 * Real.pi / 3) * (431 / 432) ∧
      Real.pi < berryYangMillsEnergy (fun _ => 1 / 432) := by
  exact ⟨berryYangMills_sparse_minimum, berryYangMills_uniform_energy,
    berryYangMills_uniform_not_minimal⟩

example (f : Fin 432 → ℝ → ℝ) (hf : ∀ i, Continuous (f i))
    (hflux : ∀ i, (∫ u in (-1 : ℝ)..0, f i u) +
      (∫ u in (0 : ℝ)..1, f i u) = berrySparseWeight i)
    (hhol : ∀ i, Circle.exp (2 * Real.pi * (∫ u in (0 : ℝ)..1, f i u)) =
      Circle.exp (Real.pi / 432)) :
    Real.pi + Real.pi * (431 / 432) ≤
      2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (f i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (f i u) ^ 2) :=
  berryUniform_holonomy_energy_bound f hf hflux hhol

example :
    Real.pi + Real.pi * (431 / 432) <
      2 * Real.pi * ∑ i : Fin 432, (∫ u in (-1 : ℝ)..0,
        (berryCurvatureProfile (fun _ => 1 / 432) i u) ^ 2) +
        2 * Real.pi * ∑ i : Fin 432, (∫ u in (0 : ℝ)..1,
          (berryCurvatureProfile (fun _ => 1 / 432) i u) ^ 2) := by
  let w : Fin 432 → ℝ := fun _ => 1 / 432
  have hf (i : Fin 432) : Continuous (berryCurvatureProfile w i) := by
    unfold berryCurvatureProfile
    fun_prop
  have hflux (i : Fin 432) :
      (∫ u in (-1 : ℝ)..0, berryCurvatureProfile w i u) +
        (∫ u in (0 : ℝ)..1, berryCurvatureProfile w i u) = berrySparseWeight i := by
    rw [intervalIntegral.integral_add_adjacent_intervals
      ((hf i).intervalIntegrable (-1) 0) ((hf i).intervalIntegrable 0 1)]
    exact berryCurvatureProfile_integral w i
  have hNorth (i : Fin 432) :
      (∫ u in (0 : ℝ)..1, berryCurvatureProfile w i u) = (1 / 432 : ℝ) / 2 := by
    change (∫ u in (0 : ℝ)..1, berrySparseWeight i / 2 +
      ((1 / 432 : ℝ) - berrySparseWeight i) * u) = _
    rw [intervalIntegral.integral_add
      (f := fun _ : ℝ => berrySparseWeight i / 2)
      (g := fun u : ℝ => ((1 / 432 : ℝ) - berrySparseWeight i) * u)
      (continuous_const.intervalIntegrable _ _)
      ((continuous_const.mul continuous_id).intervalIntegrable _ _),
      intervalIntegral.integral_const, intervalIntegral.integral_const_mul, integral_id]
    norm_num
    ring
  have hhol (i : Fin 432) :
      Circle.exp (2 * Real.pi * (∫ u in (0 : ℝ)..1, berryCurvatureProfile w i u)) =
        Circle.exp (Real.pi / 432) := by
    rw [hNorth i]
    congr 1
    ring
  exact berryUniform_holonomy_energy_strict _ hf hflux hhol

example (a b : Fin 432 → ℤ) (h : (∑ i, a i) + (∑ i, b i) = 1) :
    (863 / 864 : ℝ) ≤
      ∑ i, (((a i : ℝ) + 1 / 864) ^ 2 + ((b i : ℝ) - 1 / 864) ^ 2) :=
  berryCentral_midpoint_branch_bound a b h

example :
    (∫ x in (0 : ℝ)..1, x) ^ 2 < ∫ x in (0 : ℝ)..1, x ^ 2 := by
  have h := berryIntegral_square_lt_interval (fun x : ℝ => x) continuous_id
    (by norm_num : (0 : ℝ) < 1) (show (0 : ℝ) ∈ Set.Icc 0 1 by norm_num) (by
      rw [integral_id]
      norm_num)
  simpa using h

example :
    (2 * Real.pi - Real.pi / 432) ^ 2 + 3 * (Real.pi / 432) ^ 2 <
      ∑ i : Fin 2,
        ((if i = 0 then 2 * Real.pi - Real.pi / 432 else Real.pi / 432) ^ 2 +
          (if i = 0 then 2 * Real.pi - Real.pi / 432 else Real.pi / 432) ^ 2) := by
  let length : Fin 2 → ℝ :=
    fun i => if i = 0 then 2 * Real.pi - Real.pi / 432 else Real.pi / 432
  have h := sphere_frame_split_square_bound_strict 0 length length (Real.pi / 432)
    (by positivity) (by linarith [Real.pi_pos])
    (by
      intro i
      fin_cases i
      · simp [length]; linarith [Real.pi_pos]
      · simp [length])
    (by
      intro i
      fin_cases i
      · simp [length]; linarith [Real.pi_pos]
      · simp [length])
    (Or.inl (by simp [length])) rfl
  norm_num [length, Fin.sum_univ_two] at h ⊢
  exact h

example {A : Type*} [CStarAlgebra A] (γ : Path (1 : unitary A) 1)
    (h : ¬ Path.Homotopic γ (Path.refl (1 : unitary A))) :
    ∃ t, (-1 : ℂ) ∈ spectrum ℂ (γ t : A) :=
  unitaryLoop_nontrivial_meets_spectral_cut γ h

section
open scoped Matrix Matrix.Norms.L2Operator

example (n : ℤ) :
    ∃ γ : Path (1 : unitary ℂ) 1, unitaryComplexLoopWinding γ = n := by
  let e : AddCircle (2 * Real.pi) → unitary ℂ :=
    fun z => unitaryComplexCircleHomeomorph.symm (AddCircle.homeomorphCircle' z)
  have he : Continuous e :=
    unitaryComplexCircleHomeomorph.symm.continuous.comp AddCircle.homeomorphCircle'.continuous
  have he0 : e 0 = 1 := by
    apply Subtype.ext
    change (AddCircle.homeomorphCircle' ((0 : ℝ) : AddCircle (2 * Real.pi)) : ℂ) = 1
    rw [AddCircle.homeomorphCircle'_apply_mk, Circle.exp_zero]
    rfl
  let γ : Path (1 : unitary ℂ) 1 :=
    ((AddCircle.zsmulLoop (2 * Real.pi) 0 n).map he).cast he0.symm he0.symm
  let phase : C(I, ℝ) :=
    ⟨fun t => (n : ℝ) * ((t : ℝ) * (2 * Real.pi)), by fun_prop⟩
  have hphase : ∀ t, ((γ t : unitary ℂ) : ℂ) = Circle.exp (phase t) := by
    intro t
    change (AddCircle.homeomorphCircle' (AddCircle.zsmulLoop (2 * Real.pi) 0 n t) : ℂ) =
      Circle.exp (phase t)
    rw [AddCircle.zsmulLoop_apply]
    simpa [phase, zsmul_eq_mul] using
      congrArg (fun z : Circle => (z : ℂ))
        (AddCircle.homeomorphCircle'_apply_mk ((n : ℝ) * ((t : ℝ) * (2 * Real.pi))))
  refine ⟨γ, ?_⟩
  have h := unitaryComplexLoopWinding_eq_phase_change γ phase hphase
  have hp : (2 * Real.pi : ℝ) ≠ 0 := by positivity
  have h' : (unitaryComplexLoopWinding γ : ℝ) = n := by
    simpa [phase, hp] using h
  exact_mod_cast h'

example (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (h : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1))) :
    ∃ t v, v ≠ 0 ∧ (γ t : Matrix (Fin 432) (Fin 432) ℂ).mulVec v = -v :=
  unitaryMatrixLoop_nontrivial_det_has_antipode γ h

example {n : ℕ} (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hphase : ∀ t, (γ t : Matrix (Fin n) (Fin n) ℂ).det =
      Circle.exp ((t : ℝ) * (2 * Real.pi))) :
    ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)) := by
  let phase : C(I, ℝ) := ⟨fun t => (t : ℝ) * (2 * Real.pi), by fun_prop⟩
  have hw := unitaryMatrixDetLoopWinding_eq_phase_change γ phase hphase
  have hp : (2 * Real.pi : ℝ) ≠ 0 := by positivity
  have hw' : unitaryMatrixDetLoopWinding γ = 1 := by
    have hr : (unitaryMatrixDetLoopWinding γ : ℝ) = 1 := by
      simpa [phase, hp] using hw
    exact_mod_cast hr
  apply unitaryMatrixLoop_nontrivial_det_of_winding γ
  rw [hw']
  norm_num

example
    (f : C(I × I, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hperiodic : ∀ u, f (u, 1) = f (u, 0))
    (hfirst : ∀ t, γ t = (f (0, 0))⁻¹ * f (0, t))
    (hlast : ∀ t, berryCarrierTransitionLoop t = (f (1, 0))⁻¹ * f (1, t)) :
    unitaryMatrixDetLoopWinding γ = 1 ∧
      ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
        (Path.refl (unitaryMatrixDet 1)) := by
  have hw := unitaryMatrixDetLoopWinding_eq_of_periodic_family
    f γ berryCarrierTransitionLoop hperiodic hfirst hlast
  rw [berryCarrierTransitionLoop_winding] at hw
  refine ⟨hw, unitaryMatrixLoop_nontrivial_det_of_winding γ ?_⟩
  rw [hw]
  norm_num

example {n : ℕ} (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hphase : ∀ t, (γ t : Matrix (Fin n) (Fin n) ℂ).det =
      ((AddCircle.toCircle (blochEquatorLoop t) : Circle) : ℂ)) :
    ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)) := by
  apply berryMatrix_nontrivial_det_of_bloch_transition γ
  have h : unitaryMatrixDetLoop γ = blochTransitionUnitaryLoop := by
    apply Path.ext
    funext t
    apply Subtype.ext
    change (γ t : Matrix (Fin n) (Fin n) ℂ).det =
      ((blochTransitionUnitaryLoop t : unitary ℂ) : ℂ)
    rw [blochTransitionUnitaryLoop_phase]
    exact hphase t
  rw [h]

example {n : ℕ} (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (f : C(BlochDisk, unitary ℂ)) (hf : f blochDiskBase = 1)
    (hdet : ∀ t, (γ t : Matrix (Fin n) (Fin n) ℂ).det =
      (f (blochDiskBoundaryPath t) : ℂ) * (blochTransitionUnitaryLoop t : ℂ)) :
    ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)) := by
  let : SimplyConnectedSpace BlochDisk := blochDisk_simplyConnected
  let α : Path (1 : unitary ℂ) 1 :=
    (blochDiskBoundaryPath.map f.continuous).cast hf.symm hf.symm
  have hα : Path.Homotopic α (Path.refl (1 : unitary ℂ)) :=
    unitaryComplexLoop_nullhomotopic_of_extension blochDiskBoundaryPath f hf α (fun _ => rfl)
  exact berryMatrix_nontrivial_det_of_bloch_with_null_factor γ α hα hdet

example (u : unitary (Matrix (Fin 432) (Fin 432) ℂ)) :
    ∃ γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1,
      unitaryMatrixDetLoopWinding γ = 1 ∧
      ∀ t, γ t = u * berryCarrierTransitionLoop t * u⁻¹ := by
  let : SimplyConnectedSpace BlochDisk := blochDisk_simplyConnected
  let north : C(BlochDisk, unitary (Matrix (Fin 432) (Fin 432) ℂ)) :=
    ContinuousMap.const _ u
  let south : C(BlochDisk, unitary (Matrix (Fin 432) (Fin 432) ℂ)) :=
    ContinuousMap.const _ 1
  let γ := basedLoop_normalize
    (((blochDiskBoundaryPath.map north.continuous).mul berryCarrierTransitionLoop).mul
      (blochDiskBoundaryPath.map south.continuous))
  refine ⟨γ, ?_, ?_⟩
  · exact berryCarrier_detWinding_of_normalized_transport blochDiskBoundaryPath
      blochDiskBoundaryPath north south
  · intro t
    change u * berryCarrierTransitionLoop t * 1 * (u * 1 * 1)⁻¹ =
      u * berryCarrierTransitionLoop t * u⁻¹
    simp

example :
    ∃ f : C(I × I, unitary (Matrix (Fin 432) (Fin 432) ℂ)),
      (∀ t, f (0, t) = 1) ∧
      (∀ t, f (1, t) = berryCarrierTransitionLoop t) ∧
      ∃ u, f (u, 1) ≠ f (u, 0) := by
  let phase : I × I → AddCircle (2 * Real.pi) :=
    fun z => ((z.1 : ℝ) * (z.2 : ℝ) * (2 * Real.pi) : ℝ)
  have hphase : Continuous phase :=
    QuotientAddGroup.continuous_mk.comp (by fun_prop)
  let f : C(I × I, unitary (Matrix (Fin 432) (Fin 432) ℂ)) :=
    ⟨fun z => unitaryMatrixFirstPhase (angleToUnitaryComplex (phase z)),
      continuous_unitaryMatrixFirstPhase.comp (continuous_angleToUnitaryComplex.comp hphase)⟩
  have hzero (t : I) : f (0, t) = 1 := by
    simp [f, phase]
  have hone (t : I) : f (1, t) = berryCarrierTransitionLoop t := by
    change unitaryMatrixFirstPhase (angleToUnitaryComplex (phase (1, t))) =
      unitaryMatrixFirstPhase (angleToUnitaryComplex (blochEquatorLoop t))
    congr 2
    rw [blochEquatorLoop, AddCircle.zsmulLoop_apply]
    simp [phase]
  refine ⟨f, hzero, hone, ?_⟩
  apply unitaryMatrixLoop_nonzero_winding_requires_seam f berryCarrierTransitionLoop
  · intro t
    rw [hzero, hzero]
  · intro t
    rw [hone, hone, berryCarrierTransitionLoop.source]
    simp
  · rw [berryCarrierTransitionLoop_winding]
    norm_num

private theorem conjugated_seam_winding
    (q : C(I, unitary (Matrix (Fin 2) (Fin 2) ℂ)))
    (hq0 : q 0 = 1) :
    ∃ δ : Path (1 : unitary (Matrix (Fin 2) (Fin 2) ℂ)) 1,
      (∀ t, δ t = q t *
        (unitaryMatrixFirstPhase (n := 1) (blochTransitionUnitaryLoop t)) * (q t)⁻¹) ∧
      unitaryMatrixDetLoopWinding δ = 1 := by
  let γ : Path (1 : unitary (Matrix (Fin 2) (Fin 2) ℂ)) 1 :=
    (blochTransitionUnitaryLoop.map (continuous_unitaryMatrixFirstPhase (n := 1))).cast
      (unitaryMatrixFirstPhase_one (n := 1)).symm
      (unitaryMatrixFirstPhase_one (n := 1)).symm
  let β : I × I → unitary (Matrix (Fin 2) (Fin 2) ℂ) :=
    fun z => unitaryMatrixFirstPhase (angleToUnitaryComplex
      (((z.1 : ℝ) * (z.2 : ℝ) * (2 * Real.pi) : ℝ) : AddCircle (2 * Real.pi)))
  have hβ : Continuous β := by
    apply continuous_unitaryMatrixFirstPhase.comp
    apply continuous_angleToUnitaryComplex.comp
    apply QuotientAddGroup.continuous_mk.comp
    fun_prop
  have hβ0 (u : I) : β (u, 0) = 1 := by simp [β]
  have hβbottom (t : I) : β (0, t) = 1 := by simp [β]
  have hβtop (t : I) : β (1, t) = γ t := by
    change unitaryMatrixFirstPhase (angleToUnitaryComplex _) =
      unitaryMatrixFirstPhase (angleToUnitaryComplex (blochEquatorLoop t))
    congr 2
    rw [blochEquatorLoop, AddCircle.zsmulLoop_apply]
    simp
  have hβright (t : I) : β (t, 1) = γ t := by
    change unitaryMatrixFirstPhase (angleToUnitaryComplex _) =
      unitaryMatrixFirstPhase (angleToUnitaryComplex (blochEquatorLoop t))
    congr 2
    rw [blochEquatorLoop, AddCircle.zsmulLoop_apply]
    simp
  let f : C(I × I, unitary (Matrix (Fin 2) (Fin 2) ℂ)) :=
    ⟨fun z => q z.1 * β z, (q.continuous.comp continuous_fst).mul hβ⟩
  let δ : Path (1 : unitary (Matrix (Fin 2) (Fin 2) ℂ)) 1 := {
    toFun := fun t => q t * γ t * (q t)⁻¹
    continuous_toFun := by fun_prop
    source' := by simp [γ.source]
    target' := by simp [γ.target] }
  have hwind := unitaryMatrixDetLoopWinding_eq_of_seam_family f γ δ
    (fun t => by simp [f, hq0, hβbottom])
    (fun t => by simp [f, hβ0, hβtop])
    (fun t => by simp [δ, f, hβright, hβ0])
  have hγ : unitaryMatrixDetLoop γ = blochTransitionUnitaryLoop := by
    apply Path.ext
    funext t
    exact unitaryMatrixFirstPhase_det _
  have hγw : unitaryMatrixDetLoopWinding γ = 1 := by
    change unitaryComplexLoopWinding (unitaryMatrixDetLoop γ) = 1
    rw [hγ, blochTransitionUnitaryLoop_winding]
  refine ⟨δ, fun _ => rfl, ?_⟩
  rw [← hwind, hγw]

example :
    ∃ q : C(I, unitary (Matrix (Fin 2) (Fin 2) ℂ)), q 0 = 1 ∧
      (q 1 : Matrix (Fin 2) (Fin 2) ℂ) 0 1 ≠ 0 ∧
      ∃ δ : Path (1 : unitary (Matrix (Fin 2) (Fin 2) ℂ)) 1,
        (∀ t, δ t = q t *
          (unitaryMatrixFirstPhase (n := 1) (blochTransitionUnitaryLoop t)) * (q t)⁻¹) ∧
        unitaryMatrixDetLoopWinding δ = 1 ∧
        (δ (⟨1 / 2, by norm_num⟩ : I) : Matrix (Fin 2) (Fin 2) ℂ) 0 1 ≠ 0 := by
  let m : Matrix (Fin 2) (Fin 2) ℂ :=
    ![![(1 + Complex.I) / 2, (1 - Complex.I) / 2],
      ![(1 - Complex.I) / 2, (1 + Complex.I) / 2] ]
  have hm : m * mᴴ = 1 := by
    apply Matrix.ext
    intro i j
    rw [Matrix.mul_apply]
    simp only [Matrix.conjTranspose_apply]
    fin_cases i <;> fin_cases j <;>
      simp [m, Fin.sum_univ_two] <;>
      apply Complex.ext <;> norm_num [Complex.mul_re, Complex.mul_im, Complex.div_re,
        Complex.div_im]
  let U : unitary (Matrix (Fin 2) (Fin 2) ℂ) :=
    ⟨m, Unitary.mem_iff.mpr ⟨mul_eq_one_comm.mp hm, hm⟩⟩
  let θ : I → AddCircle (2 * Real.pi) := fun t => ((Real.pi * (t : ℝ) : ℝ) : _)
  have hθ : Continuous θ := QuotientAddGroup.continuous_mk.comp (by fun_prop)
  let q : C(I, unitary (Matrix (Fin 2) (Fin 2) ℂ)) :=
    ⟨fun t => U * unitaryMatrixFirstPhase (angleToUnitaryComplex (θ t)) * U⁻¹,
      (continuous_const.mul
        (continuous_unitaryMatrixFirstPhase.comp (continuous_angleToUnitaryComplex.comp hθ))).mul
          continuous_const⟩
  have hhalf : angleToUnitaryComplex (θ 1) = -1 := by
    apply Subtype.ext
    simp only [θ, show ((1 : I) : ℝ) = 1 from rfl, mul_one]
    change (AddCircle.homeomorphCircle' (((Real.pi : ℝ) : AddCircle (2 * Real.pi))) : ℂ) = -1
    rw [AddCircle.homeomorphCircle'_apply_mk, Circle.coe_exp, Complex.exp_pi_mul_I]
  have hq0 : q 0 = 1 := by simp [q, θ]
  have hoff : (q 1 : Matrix (Fin 2) (Fin 2) ℂ) 0 1 ≠ 0 := by
    change ((U * unitaryMatrixFirstPhase (angleToUnitaryComplex (θ 1)) * U⁻¹ :
      unitary (Matrix (Fin 2) (Fin 2) ℂ)) : Matrix (Fin 2) (Fin 2) ℂ) 0 1 ≠ 0
    rw [hhalf]
    have heq : ((U * unitaryMatrixFirstPhase (-1) * U⁻¹ :
        unitary (Matrix (Fin 2) (Fin 2) ℂ)) : Matrix (Fin 2) (Fin 2) ℂ) 0 1 = -Complex.I := by
      change (m * Matrix.diagonal (fun i : Fin 2 => if i = 0 then (-1 : ℂ) else 1) * mᴴ) 0 1 = _
      rw [Matrix.mul_apply]
      simp only [Matrix.mul_apply, Matrix.conjTranspose_apply]
      simp [m, Fin.sum_univ_two]
      apply Complex.ext <;> norm_num [Complex.mul_re, Complex.mul_im, Complex.div_re, Complex.div_im]
    rw [heq]
    exact neg_ne_zero.mpr Complex.I_ne_zero
  obtain ⟨δ, hδ, hw⟩ := conjugated_seam_winding q hq0
  let t : I := ⟨1 / 2, by norm_num⟩
  have hb : (blochTransitionUnitaryLoop t : ℂ) = -1 := by
    change (AddCircle.homeomorphCircle' (blochEquatorLoop t) : ℂ) = -1
    rw [blochEquatorLoop, AddCircle.zsmulLoop_apply]
    have ht : (t : ℝ) * (2 * Real.pi) = Real.pi := by dsimp [t]; ring
    rw [ht]
    simp only [one_zsmul, AddCircle.coe_zero, add_zero]
    rw [AddCircle.homeomorphCircle'_apply_mk, Circle.coe_exp, Complex.exp_pi_mul_I]
  have hθt : (angleToUnitaryComplex (θ t) : ℂ) = Complex.I := by
    change (AddCircle.homeomorphCircle'
      (((Real.pi * (t : ℝ) : ℝ) : AddCircle (2 * Real.pi))) : ℂ) = _
    have ht : Real.pi * (t : ℝ) = Real.pi / 2 := by dsimp [t]; ring
    rw [ht, AddCircle.homeomorphCircle'_apply_mk, Circle.coe_exp]
    push_cast
    exact Complex.exp_pi_div_two_mul_I
  have hδentry : (δ t : Matrix (Fin 2) (Fin 2) ℂ) 0 1 = -1 := by
    rw [hδ t]
    change (m * Matrix.diagonal (fun i : Fin 2 => if i = 0 then
      (angleToUnitaryComplex (θ t) : ℂ) else 1) * mᴴ *
      Matrix.diagonal (fun i : Fin 2 => if i = 0 then
        (blochTransitionUnitaryLoop t : ℂ) else 1) *
      (m * Matrix.diagonal (fun i : Fin 2 => if i = 0 then
        (angleToUnitaryComplex (θ t) : ℂ) else 1) * mᴴ)ᴴ) 0 1 = _
    rw [hθt, hb]
    repeat rw [Matrix.mul_apply]
    simp only [Matrix.conjTranspose_apply, Matrix.mul_apply]
    simp [m, Fin.sum_univ_two]
    apply Complex.ext <;> norm_num [Complex.mul_re, Complex.mul_im, Complex.div_re, Complex.div_im]
  refine ⟨q, hq0, hoff, δ, hδ, hw, ?_⟩
  change (δ t : Matrix (Fin 2) (Fin 2) ℂ) 0 1 ≠ 0
  rw [hδentry]
  norm_num

end

section
open scoped Matrix Matrix.Norms.Frobenius

example {A : Type*} [NormedRing A] [NormedAlgebra ℝ A] (a b g : A) (u : ℝ) :
    HasDerivAt (fun v : ℝ =>
      (g + (v - u) • (g * a - b * g)) * (1 - (v - u) • a)) (-(b * g)) u := by
  let p : ℝ → A := fun v => 1 - (v - u) • a
  let f : ℝ → A := fun v => g + (v - u) • (g * a - b * g)
  have hp : HasDerivAt p (-(a * p u)) u := by
    have h := (hasDerivAt_const u (1 : A)).sub
      (((hasDerivAt_id u).sub_const u).smul_const a)
    change HasDerivAt (fun v => 1 - (v - u) • a) (0 - (1 : ℝ) • a) u at h
    simpa only [p, sub_self, zero_smul, sub_zero, mul_one, one_smul, zero_sub] using h
  have hf : HasDerivAt f (f u * a - b * f u) u := by
    have h := (hasDerivAt_const u g).add
      (((hasDerivAt_id u).sub_const u).smul_const (g * a - b * g))
    change HasDerivAt (fun v => g + (v - u) • (g * a - b * g))
      (0 + (1 : ℝ) • (g * a - b * g)) u at h
    simpa only [f, sub_self, zero_smul, add_zero, one_smul, zero_add] using h
  simpa [p, f] using berryLocal_gauge_transport_deriv p f (fun _ => a) (fun _ => b) u hp hf

example :
    ∃ a b : Matrix (Fin 2) (Fin 2) ℂ,
      a * b - b * a ≠ 0 ∧ Matrix.trace (a * b - b * a) = 0 := by
  let a : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 1], ![0, 0] ]
  let b : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 0], ![1, 0] ]
  refine ⟨a, b, ?_, ?_⟩
  · intro h
    have h00 := congrArg (fun m : Matrix (Fin 2) (Fin 2) ℂ => m 0 0) h
    simp only [Matrix.sub_apply, Matrix.zero_apply] at h00
    rw [Matrix.mul_apply, Matrix.mul_apply] at h00
    norm_num [a, b, Fin.sum_univ_two] at h00
  · have h := berryMatrix_curvature_trace 0 0 a b
    simpa using h

example (a dg : Matrix (Fin 2) (Fin 2) ℂ) :
    let g : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 1], ![1, 0] ]
    Matrix.trace a - Matrix.trace (g * a * gᴴ - dg * gᴴ) = Matrix.trace (dg * gᴴ) := by
  let g : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 1], ![1, 0] ]
  have hg : g * gᴴ = 1 := by
    apply Matrix.ext
    intro i j
    rw [Matrix.mul_apply]
    simp only [Matrix.conjTranspose_apply]
    fin_cases i <;> fin_cases j <;> simp [g, Fin.sum_univ_two]
  exact berryMatrix_trace_gauge_jump a _ g dg hg rfl

example :
    ∃ p : ℝ → ℂ, p (-1) = 1 ∧
      (∀ u ∈ Set.Icc (-1 : ℝ) 1,
        HasDerivWithinAt p (-(Complex.I / 4 * p u)) (Set.Icc (-1 : ℝ) 1) u) ∧
      (∀ u ∈ Set.Icc (-1 : ℝ) 1, star (p u) * p u = 1) := by
  let a : ℝ → ℂ := fun _ => Complex.I / 4
  have hbound : ∀ u ∈ Set.Icc (-1 : ℝ) 1, ‖a u‖ ≤ ((1 / 4 : ℝ≥0) : ℝ) := by
    intro u _
    norm_num [a, norm_div]
  obtain ⟨p, hstart, hp⟩ := berryLocal_transport_exists a
    (by norm_num : (-1 : ℝ) ≤ 1) (1 : ℂ) (1 / 4) continuousOn_const hbound (by norm_num)
  have ha : ∀ u ∈ Set.Icc (-1 : ℝ) 1, star (a u) = -a u := by
    intro u _
    simp [a, ← neg_div]
  have hu := berryLocal_transport_preserves_unitary_within p a hp ha (by simp [hstart])
  exact ⟨p, hstart, hp, hu⟩

section
noncomputable local instance (n : ℕ) : TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

example (a t : ℝ) :
    HasDerivAt (fun s => BerryBundle.planarGauge ((3 / 5 : ℝ) * Real.cos s)
        ((3 / 5 : ℝ) * Real.sin s))
      (BerryBundle.planarGauge ((3 / 5 : ℝ) * Real.cos t) ((3 / 5 : ℝ) * Real.sin t) *
          BerryBundle.southChartCoefficient a ((3 / 5 : ℝ) * Real.cos t)
            ((3 / 5 : ℝ) * Real.sin t) (4 / 5) (-(3 / 5) * Real.sin t)
            ((3 / 5) * Real.cos t) -
        BerryBundle.northChartCoefficient a ((3 / 5 : ℝ) * Real.cos t)
            ((3 / 5 : ℝ) * Real.sin t) (4 / 5) (-(3 / 5) * Real.sin t)
            ((3 / 5) * Real.cos t) *
          BerryBundle.planarGauge ((3 / 5 : ℝ) * Real.cos t) ((3 / 5 : ℝ) * Real.sin t)) t := by
  apply BerryBundle.planarGauge_path_deriv a
    (fun s => (3 / 5 : ℝ) * Real.cos s)
    (fun s => (3 / 5 : ℝ) * Real.sin s) (fun _ => 4 / 5)
  · simpa only [mul_neg, neg_mul] using (Real.hasDerivAt_cos t).const_mul (3 / 5 : ℝ)
  · exact (Real.hasDerivAt_sin t).const_mul (3 / 5 : ℝ)
  · nlinarith [Real.sin_sq_add_cos_sq t]
  · norm_num
  · norm_num

example (ε : ℝ) (hε : 0 < ε) :
    ∃ (a : ℝ) (ha : 0 < a), a < 1 ∧
      unitaryMatrixDetLoopWinding (BerryLuneSharpness.matLoop a ha) = 1 ∧
      BerryLuneSharpness.matTransport a Real.pi 1 =
        Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 ∧
      Real.pi + Real.pi * (431 / 432) <
        (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1,
          ‖-BerryLuneSharpness.matCoeffDeriv a φ‖ ^ 2) ∧
      (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1,
        ‖-BerryLuneSharpness.matCoeffDeriv a φ‖ ^ 2) <
          Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨a, ha, ha1, hw, _, _, _, _, _, hmid, hl, hu⟩ :=
    BerryLuneSharpness.matEnergy_approaches_bound ε hε
  exact ⟨a, ha, ha1, hw, hmid, hl, hu⟩

example (U V : Matrix (Fin 432) (Fin 432) ℂ) (hU : U * Uᴴ = 1) (hV : V * Vᴴ = 1) :
    Uᴴ * (-BerryLuneSharpness.matCoeffDeriv (1 / 2) 0) * U ≠
      Vᴴ * (-BerryLuneSharpness.matCoeffDeriv (1 / 2) (2 * Real.pi)) * V :=
  BerryLuneSharpness.matCurvature_seam_no_unitary_gauge (1 / 2)
    (by norm_num) (by norm_num) U V hU hV

example (t : ℝ) :
    berrySmoothEquatorRate (1 / 2) 0 t = -(1 / 864 : ℝ) ∧
      berrySmoothEquatorRate (1 / 2) 1 t = -(1 / 864 : ℝ) := by
  constructor <;> rw [berrySmoothEquatorRate_eq _ (by norm_num) (by norm_num),
    berryEquatorRate_eq] <;> norm_num

example (a u : ℝ) : (∑ i, berrySmoothCentralProfile a i u) = (1 / 2 : ℝ) :=
  berrySmoothCentralProfile_sum a u

example (a x y u dx dy : ℝ) :
    (∑ i, berrySmoothChartForm (berryNorthForm x y u dx dy) (berrySparseWeight i)
      (berrySmoothCentralCoefficient a i) a x y u dx dy) = berryNorthForm x y u dx dy :=
  berrySmoothCentralChartForm_trace a _ x y u dx dy

example :
    berrySmoothEquatorSouthTransport 0 = 1 ∧
      (∀ t, HasDerivAt berrySmoothEquatorSouthTransport
        (-(berrySmoothEquatorSouthCoefficient (1 / 2) t * berrySmoothEquatorSouthTransport t))
        t) ∧
      berrySmoothEquatorSouthTransport (2 * Real.pi) =
        berrySmoothEquatorTransport (2 * Real.pi) := by
  refine ⟨berrySmoothEquatorSouthTransport_start,
    fun t => berrySmoothEquatorSouthTransport_deriv (1 / 2) (by norm_num) (by norm_num) t, ?_⟩
  rw [berrySmoothEquatorSouthTransport_endpoint (1 / 2) (by norm_num) (by norm_num),
    berrySmoothEquatorHolonomy_eq (1 / 2) (by norm_num) (by norm_num),
    berrySmoothEquatorTransport_endpoint]

example (t : I) :
    berrySmoothEquatorTransition (2 * Real.pi * t) =
      (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ) :=
  berrySmoothEquatorTransition_loop t

example (ε : ℝ) (hε : 0 < ε) :
    ∃ a : ℝ, 0 < a ∧ a < 1 ∧
      (2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0,
          (berrySmoothCentralProfile a i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1,
          (berrySmoothCentralProfile a i u) ^ 2)) <
            Real.pi + Real.pi * (431 / 432) + ε ∧
      berrySmoothEquatorTransport 0 = 1 ∧
      (∀ t, HasDerivAt berrySmoothEquatorTransport
        (-(berrySmoothEquatorCoefficient a t * berrySmoothEquatorTransport t)) t) ∧
      (∀ p : ℝ → Matrix (Fin 432) (Fin 432) ℂ, p 0 = 1 →
        (∀ t ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
          HasDerivAt p (-(berrySmoothEquatorCoefficient a t * p t)) t) →
        p (2 * Real.pi) = Matrix.diagonal
          (fun _ => (Circle.exp (Real.pi / 432) : ℂ))) := by
  obtain ⟨a, ha, ha1, henergy⟩ := berrySmoothCentralProfile_energy_approaches_bound ε hε
  refine ⟨a, ha, ha1, henergy, berrySmoothEquatorTransport_start,
    berrySmoothEquatorTransport_deriv a ha ha1, ?_⟩
  intro p hp0 hp
  exact (berrySmoothEquatorTransport_unique_endpoint a ha ha1 p hp0 hp).trans
    (berrySmoothEquatorHolonomy_eq a ha ha1)

example (u : Matrix (Fin 2) (Fin 2) ℂ) (hu : u * uᴴ = 1) :
    HasDerivAt
      (fun t : ℝ => ((1 + t) • u).det) (u.det * 2) 0 := by
  have hp : HasDerivAt (fun t : ℝ => (1 + t) • u) u 0 := by
    simpa using ((hasDerivAt_const (0 : ℝ) (1 : ℝ)).add (hasDerivAt_id 0)).smul_const u
  have h := berryMatrix_unitary_det_deriv (fun t : ℝ => (1 + t) • u) u 0 hp
    (by simpa using hu)
  have htrace : Matrix.trace (uᴴ * u) = (2 : ℂ) := by
    rw [mul_eq_one_comm.mp hu]
    norm_num [Matrix.trace, Fin.sum_univ_two]
  simpa only [add_zero, one_smul, htrace] using h

example :
    ∃ (a : Matrix (Fin 2) (Fin 2) ℂ) (p : ℝ → Matrix (Fin 2) (Fin 2) ℂ),
      a 0 1 = 100 ∧ aᴴ = -a ∧ p (-1) = 1 ∧
      (∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt p (-(a * p u)) u) ∧
      (∀ u ∈ Set.Icc (-1 : ℝ) 1, p u * (p u)ᴴ = 1) ∧
      ∀ r : ℝ → Matrix (Fin 2) (Fin 2) ℂ, r (-1) = 1 →
        (∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt r (-(a * r u)) u) →
        ∀ u ∈ Set.Icc (-1 : ℝ) 1, p u = r u := by
  let a : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 100], ![-100, 0] ]
  have ha : aᴴ = -a := by
    apply Matrix.ext
    intro i j
    change star (a j i) = -(a i j)
    fin_cases i <;> fin_cases j <;> norm_num [a]
  obtain ⟨p, hstart, hp, hunit⟩ :=
    berryMatrix_transport_exists (fun _ => a) (by norm_num : (-1 : ℝ) ≤ 1)
      continuousOn_const (fun _ _ => ha)
  refine ⟨a, p, by simp [a], ha, hstart, hp, hunit, ?_⟩
  intro r hrstart hr
  exact berryMatrix_transport_seam_of_equal_coefficients p r (fun _ => a) (fun _ => a)
    hp hr (fun _ _ => ha) (fun _ _ => rfl) hstart hrstart

example :
    ∃ (a : Matrix (Fin 2) (Fin 2) ℂ)
      (p : ℝ → ℝ → Matrix (Fin 2) (Fin 2) ℂ),
      a 0 1 = 100 ∧ aᴴ = -a ∧
      ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2)
        (Set.Icc (0 : ℝ) 1 ×ˢ Set.Icc (-1 : ℝ) 1) ∧
      ∀ φ ∈ Set.Icc (0 : ℝ) 1, p φ (-1) = 1 ∧
        (∀ u ∈ Set.Icc (-1 : ℝ) 1,
          HasDerivAt (p φ) (-(((φ + u) • a) * p φ u)) u) ∧
        (∀ u ∈ Set.Icc (-1 : ℝ) 1, p φ u * (p φ u)ᴴ = 1) ∧
        ∀ ψ ∈ Set.Icc (0 : ℝ) 1, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
          ‖p φ u - p ψ u‖ ≤ (u + 1) * (|φ - ψ| * ‖a‖) := by
  let a : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 100], ![-100, 0] ]
  have ha : aᴴ = -a := by
    apply Matrix.ext
    intro i j
    change star (a j i) = -(a i j)
    fin_cases i <;> fin_cases j <;> norm_num [a]
  have hac : Continuous (fun z : ℝ × ℝ => (z.1 + z.2) • a) := by fun_prop
  have haskew (φ u : ℝ) : ((φ + u) • a)ᴴ = -((φ + u) • a) := by
    simp [Matrix.conjTranspose_smul, ha]
  obtain ⟨p, hpcont, hp⟩ :=
    berryMatrix_transport_continuous_family_exists (fun φ u => (φ + u) • a)
      (Set.Icc (0 : ℝ) 1) (by norm_num : (-1 : ℝ) ≤ 1) isCompact_Icc
      hac.continuousOn (fun φ _ u _ => haskew φ u)
  refine ⟨a, p, by simp [a], ha, hpcont, ?_⟩
  intro φ hφ
  refine ⟨(hp φ hφ).1, (hp φ hφ).2.1, (hp φ hφ).2.2, ?_⟩
  intro ψ hψ u hu
  have hc (α : ℝ) : Continuous (fun v : ℝ => (α + v) • a) := by fun_prop
  have h := berryMatrix_transport_stability (p φ) (p ψ)
    (fun v => (φ + v) • a) (fun v => (ψ + v) • a)
    (hc φ).continuousOn (hc ψ).continuousOn (hp φ hφ).2.1 (hp ψ hψ).2.1
    (fun v _ => haskew φ v) (hp φ hφ).1 (hp ψ hψ).1
    (hp φ hφ).2.2 (hp ψ hψ).2.2 u hu
  have heq (v : ℝ) : (φ + v) • a - (ψ + v) • a = (φ - ψ) • a := by
    rw [← sub_smul]
    congr 1
    ring
  simp_rw [heq, norm_smul, Real.norm_eq_abs, intervalIntegral.integral_const,
    smul_eq_mul] at h
  simpa using h

example :
    ∃ (a : Matrix (Fin 2) (Fin 2) ℂ)
      (p : ℝ → ℝ → Matrix (Fin 2) (Fin 2) ℂ)
      (q : ℝ → Matrix (Fin 2) (Fin 2) ℂ),
      a 0 1 = 100 ∧ aᴴ = -a ∧ p 0 (-1) = 1 ∧ q (-1) = 0 ∧
      ∀ u ∈ Set.Icc (-1 : ℝ) 1,
        HasDerivAt (fun φ => p φ u) (q u) 0 ∧
        HasDerivAt q (-(a * p 0 u) - (u • a) * q u) u := by
  let a : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 100], ![-100, 0] ]
  have ha : aᴴ = -a := by
    apply Matrix.ext
    intro i j
    change star (a j i) = -(a i j)
    fin_cases i <;> fin_cases j <;> norm_num [a]
  have hac : Continuous (fun z : ℝ × ℝ => (z.1 + z.2) • a) := by fun_prop
  have haskew (φ u : ℝ) : ((φ + u) • a)ᴴ = -((φ + u) • a) := by
    simp [Matrix.conjTranspose_smul, ha]
  obtain ⟨p, _, hp⟩ :=
    berryMatrix_transport_continuous_family_exists (fun φ u => (φ + u) • a)
      (Set.Icc (-1 : ℝ) 1) (by norm_num : (-1 : ℝ) ≤ 1) isCompact_Icc
      hac.continuousOn (fun φ _ u _ => haskew φ u)
  have hderiv (φ u : ℝ) : HasDerivAt (fun y : ℝ => (y + u) • a) a φ := by
    simpa using ((hasDerivAt_id φ).add_const u).smul_const a
  obtain ⟨q, hqstart, hq⟩ :=
    berryMatrix_transport_parameter_variation p (fun φ u => (φ + u) • a)
      (fun _ _ => a) (by norm_num : (-1 : ℝ) ≤ 1)
      (by norm_num : (0 : ℝ) ∈ Set.Ioo (-1 : ℝ) 1)
      hac.continuousOn continuousOn_const (fun φ _ u _ => hderiv φ u)
      (fun φ hφ => (hp φ hφ).1) (fun φ hφ => (hp φ hφ).2.1)
      (fun φ _ u _ => haskew φ u) (fun φ hφ => (hp φ hφ).2.2)
  refine ⟨a, p, q, by simp [a], ha, (hp 0 (by norm_num)).1, hqstart, ?_⟩
  intro u hu
  simpa using hq u hu

example :
    ∃ (a : Matrix (Fin 2) (Fin 2) ℂ)
      (p : ℝ → ℝ → Matrix (Fin 2) (Fin 2) ℂ)
      (q : ℝ → Matrix (Fin 2) (Fin 2) ℂ),
      a 0 1 = 100 ∧ q (-1) = 0 ∧
      HasDerivAt (fun φ => (p 0 1)ᴴ * p φ 1) ((p 0 1)ᴴ * q 1) 0 ∧
      ((p 0 1)ᴴ * p 0 1)ᴴ * ((p 0 1)ᴴ * q 1) =
        ∫ u in (-1 : ℝ)..1, -((p 0 u)ᴴ * a * p 0 u) := by
  let a : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 100], ![-100, 0] ]
  have ha : aᴴ = -a := by
    apply Matrix.ext
    intro i j
    change star (a j i) = -(a i j)
    fin_cases i <;> fin_cases j <;> norm_num [a]
  have hac : Continuous (fun z : ℝ × ℝ => (z.1 + z.2) • a) := by fun_prop
  have haskew (φ u : ℝ) : ((φ + u) • a)ᴴ = -((φ + u) • a) := by
    simp [Matrix.conjTranspose_smul, ha]
  obtain ⟨p, _, hp⟩ :=
    berryMatrix_transport_continuous_family_exists (fun φ u => (φ + u) • a)
      (Set.Icc (-1 : ℝ) 1) (by norm_num : (-1 : ℝ) ≤ 1) isCompact_Icc
      hac.continuousOn (fun φ _ u _ => haskew φ u)
  have hderiv (φ u : ℝ) : HasDerivAt (fun y : ℝ => (y + u) • a) a φ := by
    simpa using ((hasDerivAt_id φ).add_const u).smul_const a
  obtain ⟨q, hqstart, hqderiv, hcurv⟩ :=
    berryMatrix_constructed_transport_curvature_variation p (fun φ u => (φ + u) • a)
      (fun _ _ => 0) (fun _ _ => 0) (fun _ _ => a)
      (by norm_num : (0 : ℝ) ∈ Set.Icc (-1 : ℝ) 1)
      (by norm_num : (0 : ℝ) ∈ Set.Ioo (-1 : ℝ) 1)
      hac.continuousOn continuousOn_const (fun φ _ u _ => hderiv φ u)
      (fun φ hφ => (hp φ hφ).1) (fun φ hφ => (hp φ hφ).2.1)
      (fun φ _ u _ => haskew φ u) (fun φ hφ => (hp φ hφ).2.2)
      continuousOn_const (fun u _ => hasDerivAt_const u 0) ⟨rfl, rfl⟩
  refine ⟨a, p, q, by simp [a], hqstart, hqderiv, ?_⟩
  simpa [mul_neg] using hcurv

example :
    ∃ (A : (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2) (Fin 2) ℂ)
      (da db : Matrix (Fin 2) (Fin 2) ℂ),
      HasDerivAt
        (fun θ => A (berryTheta_longitude θ 0)) da (Real.pi / 2) ∧
      HasDerivAt
        (fun φ => A (berryTheta_meridian (Real.pi / 2) φ)) db 0 ∧
      (da - db +
          A (berryTheta_meridian (Real.pi / 2) 0) *
            A (berryTheta_longitude (Real.pi / 2) 0) -
          A (berryTheta_longitude (Real.pi / 2) 0) *
            A (berryTheta_meridian (Real.pi / 2) 0)) 0 1 = -2 * Complex.I := by
  let X : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 1], ![-1, 0] ]
  let Y : Matrix (Fin 2) (Fin 2) ℂ := ![![Complex.I, 0], ![0, -Complex.I] ]
  let ycoord : (ℝ × ℝ × ℝ) →L[ℝ] ℝ :=
    (ContinuousLinearMap.fst ℝ ℝ ℝ).comp
      (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ))
  let zcoord : (ℝ × ℝ × ℝ) →L[ℝ] ℝ :=
    (ContinuousLinearMap.snd ℝ ℝ ℝ).comp
      (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ))
  let A : (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2) (Fin 2) ℂ :=
    ycoord.smulRight Y - zcoord.smulRight X
  have hAX : A (0, 0, -1) = X := by
    change (0 : ℝ) • Y - (-1 : ℝ) • X = X
    simp
  have hAY : A (0, 1, 0) = Y := by
    change (1 : ℝ) • Y - (0 : ℝ) • X = Y
    simp
  have hA : HasFDerivAt (fun _ : ℝ × ℝ × ℝ => A)
      (0 : (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2) (Fin 2) ℂ)
      (berryTheta_sphere (Real.pi / 2) 0) := hasFDerivAt_const _ _
  obtain ⟨da, db, hda, hdb, hcurv⟩ :=
    berryTheta_pullback_matrix_curvature (fun _ => A) 0 (Real.pi / 2) 0 hA
  refine ⟨A, da, db, hda, hdb, ?_⟩
  rw [hcurv]
  simp only [Real.sin_pi_div_two, Real.cos_pi_div_two, Real.sin_zero, Real.cos_zero,
    berryTheta_meridian, berryTheta_unit_longitude, zero_mul, neg_zero,
    zero_apply, zero_sub, zero_add, one_smul, hAX, hAY]
  rw [Matrix.sub_apply, Matrix.mul_apply, Matrix.mul_apply]
  simp [X, Y, Fin.sum_univ_two]
  ring

example :
    ∃ (a : Matrix (Fin 2) (Fin 2) ℂ)
      (p : ℝ → ℝ → Matrix (Fin 2) (Fin 2) ℂ)
      (q : ℝ → Matrix (Fin 2) (Fin 2) ℂ),
      a 0 1 = 100 ∧ q 0 = 0 ∧
      HasDerivAt (fun φ => (p 0 Real.pi)ᴴ * p φ Real.pi)
        ((p 0 Real.pi)ᴴ * q Real.pi) 0 ∧
      ((p 0 Real.pi)ᴴ * p 0 Real.pi)ᴴ * ((p 0 Real.pi)ᴴ * q Real.pi) =
        ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ • (-((p 0 θ)ᴴ * a * p 0 θ)) := by
  let a : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 100], ![-100, 0] ]
  have ha : aᴴ = -a := by
    apply Matrix.ext
    intro i j
    change star (a j i) = -(a i j)
    fin_cases i <;> fin_cases j <;> norm_num [a]
  have hac : Continuous (fun z : ℝ × ℝ => (z.1 * Real.sin z.2) • a) := by fun_prop
  have hdc : Continuous (fun z : ℝ × ℝ => Real.sin z.2 • a) := by fun_prop
  have haskew (φ θ : ℝ) : ((φ * Real.sin θ) • a)ᴴ = -((φ * Real.sin θ) • a) := by
    simp [Matrix.conjTranspose_smul, ha]
  obtain ⟨p, _, hp⟩ :=
    berryMatrix_transport_continuous_family_exists (fun φ θ => (φ * Real.sin θ) • a)
      (Set.Icc (-1 : ℝ) 1) Real.pi_pos.le isCompact_Icc
      hac.continuousOn (fun φ _ θ _ => haskew φ θ)
  have hderiv (φ θ : ℝ) :
      HasDerivAt (fun y : ℝ => (y * Real.sin θ) • a) (Real.sin θ • a) φ := by
    simpa using ((hasDerivAt_id φ).mul_const (Real.sin θ)).smul_const a
  have hp0 : ContinuousOn (p 0) (Set.Icc (0 : ℝ) Real.pi) :=
    HasDerivAt.continuousOn (hp 0 (by norm_num)).2.1
  have hf : ContinuousOn (fun θ => (p 0 θ)ᴴ * (-a) * p 0 θ)
      (Set.Icc (0 : ℝ) Real.pi) := (hp0.star.mul continuousOn_const).mul hp0
  obtain ⟨q, hqstart, hqderiv, hcurv⟩ :=
    berryTheta_constructed_transport_curvature_variation p
      (fun φ θ => (φ * Real.sin θ) • a) (fun _ _ => 0) (fun _ _ => 0)
      (fun _ θ => Real.sin θ • a) (fun _ _ => -a)
      (by norm_num : (0 : ℝ) ∈ Set.Icc (-1 : ℝ) 1)
      (by norm_num : (0 : ℝ) ∈ Set.Ioo (-1 : ℝ) 1)
      hac.continuousOn hdc.continuousOn (fun φ _ θ _ => hderiv φ θ)
      (fun φ hφ => (hp φ hφ).1) (fun φ hφ => (hp φ hφ).2.1)
      (fun φ _ θ _ => haskew φ θ) hf (fun θ _ => hasDerivAt_const θ 0)
      (by intro θ _; simp [smul_neg]) ⟨rfl, rfl⟩
  refine ⟨a, p, q, by simp [a], hqstart, hqderiv, ?_⟩
  simpa [mul_neg] using hcurv

example :
    ∃ (a : Matrix (Fin 2) (Fin 2) ℂ)
      (p : ℝ → ℝ → Matrix (Fin 2) (Fin 2) ℂ)
      (Q : ℝ → Matrix (Fin 2) (Fin 2) ℂ),
      a 0 1 = 100 ∧ Continuous Q ∧
      (∀ φ ∈ Set.Icc (-1 : ℝ) 1, p φ (-1) = 1 ∧
        ∀ u ∈ Set.Icc (-1 : ℝ) 1,
          HasDerivAt (p φ) (-(((φ + u) • a) * p φ u)) u) ∧
      ∀ φ ∈ Set.Ioo (-1 : ℝ) 1, HasDerivAt (fun y => p y 1) (Q φ) φ := by
  let a : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 100], ![-100, 0] ]
  have ha : aᴴ = -a := by
    apply Matrix.ext
    intro i j
    change star (a j i) = -(a i j)
    fin_cases i <;> fin_cases j <;> norm_num [a]
  have hac : Continuous (fun z : ℝ × ℝ => (z.1 + z.2) • a) := by fun_prop
  have haskew (φ u : ℝ) : ((φ + u) • a)ᴴ = -((φ + u) • a) := by
    simp [Matrix.conjTranspose_smul, ha]
  obtain ⟨p, _, hp⟩ :=
    berryMatrix_transport_continuous_family_exists (fun φ u => (φ + u) • a)
      (Set.Icc (-1 : ℝ) 1) (by norm_num : (-1 : ℝ) ≤ 1) isCompact_Icc
      hac.continuousOn (fun φ _ u _ => haskew φ u)
  have hderiv (φ u : ℝ) : HasDerivAt (fun y : ℝ => (y + u) • a) a φ := by
    simpa using ((hasDerivAt_id φ).add_const u).smul_const a
  obtain ⟨Q, hQ, hQderiv⟩ :=
    berryMatrix_transport_endpoint_deriv_continuous p (fun φ u => (φ + u) • a)
      (fun _ _ => a) (by norm_num : (-1 : ℝ) ≤ 1) (by norm_num : (-1 : ℝ) ≤ 1)
      hac.continuousOn continuousOn_const (fun φ _ u _ => hderiv φ u)
      (fun φ hφ => (hp φ hφ).1) (fun φ hφ => (hp φ hφ).2.1)
      (fun φ _ u _ => haskew φ u) (fun φ hφ => (hp φ hφ).2.2)
  exact ⟨a, p, Q, by simp [a], hQ,
    fun φ hφ => ⟨(hp φ hφ).1, (hp φ hφ).2.1⟩, hQderiv⟩

namespace RegularTransportRegression

noncomputable section

private def proj : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal (fun i => if i = 0 then 1 else 0)

private def B : Matrix (Fin 432) (Fin 432) ℂ := (Complex.I / 2) • proj

private def phase (φ u : ℝ) : ℂ := Complex.exp (((φ : ℂ) * (u + 1) / 2) * Complex.I)

private def transport (φ u : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  1 + (phase φ u - 1) • proj

private theorem B_skew : Bᴴ = -B := by
  apply Matrix.ext
  intro i j
  by_cases h : i = j
  · subst j
    by_cases h : i = 0 <;> simp [B, proj, Matrix.conjTranspose_apply, h, ← neg_div]
  · have h' : j ≠ i := Ne.symm h
    simp [B, proj, Matrix.conjTranspose_apply, h, h']

private theorem transport_deriv (φ u : ℝ) :
    HasDerivAt (transport φ) ((φ : ℝ) • B * transport φ u) u := by
  let D : ℂ →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    (LinearMap.smulRight (LinearMap.id : ℂ →ₗ[ℂ] ℂ) proj).toContinuousLinearMap.restrictScalars ℝ
  have hD (z : ℂ) : D z = z • proj := rfl
  have hderiv : HasDerivAt (fun v : ℝ => phase φ v)
      ((φ : ℂ) / 2 * Complex.I * phase φ u) u := by
    have h₁ := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt u (hasDerivAt_id u)).add_const 1
    have h₂ := h₁.const_mul (φ : ℂ)
    have h := ((h₂.div_const 2).mul_const Complex.I).cexp
    convert h using 1 <;> simp [phase]
    ring
  have h := (D.hasFDerivAt.comp_hasDerivAt u (hderiv.sub_const 1)).const_add 1
  change HasDerivAt (fun v : ℝ => 1 + D (phase φ v - 1))
    (D ((φ : ℂ) / 2 * Complex.I * phase φ u)) u at h
  have he : proj * proj = proj := by simp [proj, Matrix.diagonal_mul_diagonal]
  convert h using 1
  · funext v
    simp [transport, hD]
  · simp only [hD, B, transport, mul_add, mul_one, Matrix.mul_smul, smul_mul_assoc, he]
    ext i j
    simp [proj, Matrix.diagonal_apply]
    split_ifs <;> simp [mul_comm]
    ring

private theorem transport_start (φ : ℝ) : transport φ (-1) = 1 := by
  simp [transport, phase]

private theorem transport_zero (u : ℝ) : transport 0 u = 1 := by
  simp [transport, phase]

private theorem transport_path (t : unitInterval) :
    (transport 0 1)ᴴ * transport ((2 * Real.pi) * t) 1 =
      (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ) := by
  rw [transport_zero, Matrix.conjTranspose_one, one_mul, berryCarrierTransitionLoop_matrix]
  have hphase : phase ((2 * Real.pi) * t) 1 =
      (blochTransitionUnitaryLoop t : ℂ) := by
    have h : (blochTransitionUnitaryLoop t : ℂ) =
        Circle.exp ((t : ℝ) * (2 * Real.pi)) := by
      change (AddCircle.homeomorphCircle' (blochEquatorLoop t) : ℂ) = _
      rw [blochEquatorLoop, AddCircle.zsmulLoop_apply]
      simpa using congrArg (fun z : Circle => (z : ℂ))
        (AddCircle.homeomorphCircle'_apply_mk ((t : ℝ) * (2 * Real.pi)))
    rw [h]
    change Complex.exp _ = Complex.exp _
    congr 1
    simp
    ring
  simp only [transport, hphase]
  ext i j
  by_cases h : i = j
  · subst j
    by_cases h : i = 0 <;> simp [proj, h]
  · simp [proj, h]

private theorem B_eq : B = berrySparseCurvatureMatrix (n := 431) := by
  ext i j
  by_cases h : i = j
  · subst j
    by_cases h : i = 0 <;> simp [B, proj, berrySparseCurvatureMatrix, h]
  · simp [B, proj, berrySparseCurvatureMatrix, h]

private theorem proj_eq_single : proj = Matrix.single 0 0 1 := by
  ext i j
  simp only [proj, Matrix.diagonal_apply, Matrix.single_apply]
  by_cases hi : i = 0 <;> by_cases hj : j = 0 <;> simp [hi, hj, Ne.symm]

private theorem polarGauge_eq_transport (θ : ℝ) :
    BerryBundle.polarCarrierCoordinateGauge θ = transport (2 * Real.pi) (-Real.cos θ) := by
  have hphase : phase (2 * Real.pi) (-Real.cos θ) =
      (Circle.exp (2 * Real.pi * BerryBundle.polarCutWeight θ) : ℂ) := by
    simp only [phase, Circle.coe_exp, BerryBundle.polarCutWeight]
    congr 1
    push_cast
    ring
  simp [BerryBundle.polarCarrierCoordinateGauge, transport, hphase, proj_eq_single]

private theorem polarTransport_deriv (φ θ : ℝ) :
    HasDerivAt (fun x => transport φ (-Real.cos x))
      ((φ * Real.sin θ : ℝ) • B * transport φ (-Real.cos θ)) θ := by
  have hθ := (Real.hasDerivAt_cos θ).neg
  have h := (transport_deriv φ (-Real.cos θ)).scomp θ hθ
  convert h using 1
  · funext x
    rfl
  · simp [smul_smul, mul_comm]

private theorem polarGaugeDeriv_eq (θ : ℝ) :
    BerryBundle.polarCarrierCoordinateGaugeDeriv θ =
      ((2 * Real.pi * Real.sin θ : ℝ) • B) * BerryBundle.polarCarrierCoordinateGauge θ := by
  have h := polarTransport_deriv (2 * Real.pi) θ
  have heq : (fun x => transport (2 * Real.pi) (-Real.cos x)) =
      BerryBundle.polarCarrierCoordinateGauge := by
    funext x
    exact (polarGauge_eq_transport x).symm
  rw [heq, ← polarGauge_eq_transport] at h
  exact (BerryBundle.polarCarrierCoordinateGauge_deriv θ).unique h

example :
    ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      (∀ φ ∈ Set.Icc (-1 : ℝ) (2 * Real.pi + 1), p φ 0 = 1 ∧
        ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
          HasDerivAt (p φ) (-((-(φ * Real.sin θ) : ℝ) • B * p φ θ)) θ) ∧
      (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖B‖ ^ 2) = Real.pi ∧
      (p 0 Real.pi)ᴴ * p Real.pi Real.pi ≠
        Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 := by
  let a : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ :=
    fun φ θ => (-(φ * Real.sin θ) : ℝ) • B
  let db : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ :=
    fun _ θ => (-Real.sin θ : ℝ) • B
  have ha : Continuous (fun z : ℝ × ℝ => a z.1 z.2) := by
    dsimp [a]
    fun_prop
  have hdb : Continuous (fun z : ℝ × ℝ => db z.1 z.2) := by
    dsimp [db]
    fun_prop
  have hd (φ θ : ℝ) : HasDerivAt (fun y => a y θ) (db φ θ) φ := by
    simpa [a, db] using (((hasDerivAt_id φ).mul_const (Real.sin θ)).neg.smul_const B)
  have hs (φ θ : ℝ) : (a φ θ)ᴴ = -a φ θ := by
    simp [a, Matrix.conjTranspose_smul, B_skew]
  have hc (φ θ : ℝ) :
      0 - db φ θ + a φ θ * 0 - 0 * a φ θ = Real.sin θ • B := by
    simp [db]
  have hchange (θ : ℝ) :
      a (2 * Real.pi) θ =
        BerryBundle.polarCarrierCoordinateGauge θ * a 0 θ *
          (BerryBundle.polarCarrierCoordinateGauge θ)ᴴ -
        BerryBundle.polarCarrierCoordinateGaugeDeriv θ *
          (BerryBundle.polarCarrierCoordinateGauge θ)ᴴ := by
    have hu := BerryBundle.polarCarrierCoordinateGauge_unitary θ
    simp [a, polarGaugeDeriv_eq, mul_assoc, hu]
  obtain ⟨p, _, hp, hbound⟩ :=
    BerryBundle.polarCarrier_central_energy_strict_from_compatible_coefficients
      a (fun _ _ => 0) (fun _ _ => 0) db (fun _ _ => B)
      (l := -1) (r := 2 * Real.pi + 1) (by norm_num) (by linarith)
      continuousOn_const ha.continuousOn hdb.continuousOn
      (fun φ _ θ _ => hd φ θ) (fun φ _ θ _ => hs φ θ)
      (fun _ _ θ _ => hasDerivAt_const θ 0)
      (fun φ _ θ _ => hc φ θ) (by simp) (fun θ _ => hchange θ)
  have hsin : (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ) = 2 := by
    calc
      (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ) = ∫ _ in (-1 : ℝ)..1, (1 : ℝ) := by
        simpa only [smul_eq_mul, mul_one] using
          berryTheta_integral_substitution (fun _ : ℝ => (1 : ℝ)) continuous_const
      _ = 2 := by norm_num [intervalIntegral.integral_const]
  have hinner : (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * ‖B‖ ^ 2) = 1 / 2 := by
    rw [B_eq, berrySparseCurvatureMatrix_norm_sq, intervalIntegral.integral_mul_const, hsin]
    norm_num
  have henergy : (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
      Real.sin θ * ‖B‖ ^ 2) = Real.pi := by
    simp only [hinner, intervalIntegral.integral_const, smul_eq_mul]
    ring
  refine ⟨p, ?_, henergy, ?_⟩
  · intro φ hφ
    exact ⟨(hp φ hφ).1, (hp φ hφ).2.1⟩
  · intro hmid
    have h := hbound hmid
    rw [henergy] at h
    have := Real.pi_pos
    linarith

private theorem transport_seam (t : unitInterval) :
    (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ) =
      transport (2 * Real.pi) (2 * t - 1) := by
  have hphase : phase (2 * Real.pi) (2 * t - 1) =
      phase ((2 * Real.pi) * t) 1 := by
    unfold phase
    congr 1
    push_cast
    ring
  have heq : transport (2 * Real.pi) (2 * t - 1) =
      transport ((2 * Real.pi) * t) 1 := by
    simp [transport, hphase]
  simpa [transport_zero, heq] using (transport_path t).symm

private def chart : C(Unit, unitary (Matrix (Fin 432) (Fin 432) ℂ)) :=
  ContinuousMap.const _ 1

private theorem normalized_bloch :
    basedLoop_normalize berryCarrierTransitionLoop = berryCarrierTransitionLoop := by
  apply Path.ext
  funext t
  change berryCarrierTransitionLoop t * (1 : unitary
    (Matrix (Fin 432) (Fin 432) ℂ))⁻¹ = berryCarrierTransitionLoop t
  simp

private theorem transport_factor (t : unitInterval) : transport ((2 * Real.pi) * t) 1 =
    ((chart ((Path.refl () : Path () ()) t) * berryCarrierTransitionLoop t *
      chart ((Path.refl () : Path () ()) t) :
        unitary (Matrix (Fin 432) (Fin 432) ℂ)) : Matrix (Fin 432) (Fin 432) ℂ) := by
  simpa [chart, transport_zero] using transport_path t

private theorem transport_seam_winding
    (δ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hseam : ∀ t : unitInterval,
      (δ t : Matrix (Fin 432) (Fin 432) ℂ) = transport (2 * Real.pi) (2 * t - 1)) :
    unitaryMatrixDetLoopWinding δ = 1 ∧
      (Real.pi ≤ ∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1, ‖B‖ ^ 2) ∧
      (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1, Matrix.trace B).im /
        (2 * Real.pi) = 1 := by
  let a : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ := fun φ _ => φ • (-B)
  let g : ℝ → Matrix (Fin 432) (Fin 432) ℂ := transport (2 * Real.pi)
  let dg : ℝ → Matrix (Fin 432) (Fin 432) ℂ :=
    fun u => (2 * Real.pi : ℝ) • B * g u
  have ha : Continuous (fun z : ℝ × ℝ => a z.1 z.2) := by
    dsimp [a]
    fun_prop
  have hp (φ u : ℝ) : HasDerivAt (transport φ) (-(a φ u * transport φ u)) u := by
    simpa [a] using transport_deriv φ u
  have hs (φ u : ℝ) : (a φ u)ᴴ = -a φ u := by
    simp [a, Matrix.conjTranspose_smul, B_skew]
  have hg (u : ℝ) : HasDerivWithinAt g (dg u) (Set.Icc (-1 : ℝ) 1) u := by
    exact (transport_deriv (2 * Real.pi) u).hasDerivWithinAt
  have hu (u : ℝ) (hu : u ∈ Set.Icc (-1 : ℝ) 1) : g u * (g u)ᴴ = 1 :=
    berryMatrix_transport_unitary g (a (2 * Real.pi))
      (fun v _ => hp _ v) (fun v _ => hs _ v) (transport_start _) u hu
  have hchange (u : ℝ) (hu' : u ∈ Set.Icc (-1 : ℝ) 1) :
      a (2 * Real.pi) u = g u * a 0 u * (g u)ᴴ - dg u * (g u)ᴴ := by
    simp [a, dg, mul_assoc, hu u hu']
  have hw := berryMatrix_seam_winding_eq_clutching
    (Path.refl ()) (Path.refl ()) chart chart berryCarrierTransitionLoop δ transport a g dg
    transport_factor hseam ha.continuousOn (fun φ _ => transport_start φ) (fun φ _ u _ => hp φ u)
    (fun φ _ u _ => hs φ u) (fun u _ => hg u) hu hchange
  rw [normalized_bloch, berryCarrierTransitionLoop_winding] at hw
  have hwδ : unitaryMatrixDetLoopWinding δ = 1 := hw
  let da : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ := fun _ _ => -B
  have hd (φ u : ℝ) : HasDerivAt (fun y => a y u) (da φ u) φ := by
    simpa [a, da] using ((hasDerivAt_id φ).smul_const (-B))
  have hbound := berryMatrix_regular_connection_bounds_of_seam_gauge
    berryCarrierTransitionLoop δ (by rw [hwδ]; norm_num)
    transport a (fun _ _ => 0) (fun _ _ => 0) da g dg
    (l := -1) (r := 2 * Real.pi + 1) (by norm_num) (by linarith)
    transport_path hseam ha.continuousOn continuousOn_const continuousOn_const continuousOn_const
    (fun φ _ u _ => hd φ u) (fun φ _ => transport_start φ)
    (fun φ _ u _ => hp φ u) (fun φ _ u _ => hs φ u)
    (fun _ _ u _ => hasDerivAt_const u 0) (fun _ _ => ⟨rfl, rfl⟩)
    (fun u _ => hg u) hu hchange
  have hgcont : Continuous g := by
    exact continuous_iff_continuousAt.mpr fun u =>
      (transport_deriv (2 * Real.pi) u).continuousAt
  have hdg : Continuous dg := continuous_const.mul hgcont
  have hswap : MeasureTheory.IntegrableOn
      (fun z : ℝ × ℝ => Matrix.trace (da z.1 z.2))
      (Set.uIoc 0 (2 * Real.pi) ×ˢ Set.uIoc (-1 : ℝ) 1) := by
    have hc : ContinuousOn (fun _ : ℝ × ℝ => Matrix.trace (-B))
        (Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (-1 : ℝ) 1) := continuousOn_const
    have hi : MeasureTheory.IntegrableOn (fun _ : ℝ × ℝ => Matrix.trace (-B))
        (Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (-1 : ℝ) 1) :=
      hc.integrableOn_compact (isCompact_Icc.prod isCompact_Icc)
    have hp : (0 : ℝ) ≤ 2 * Real.pi := by positivity
    apply hi.mono_set
    simpa [Set.uIcc_of_le hp, Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] using
      (Set.prod_mono (Set.uIoc_subset_uIcc (a := (0 : ℝ)) (b := 2 * Real.pi))
        (Set.uIoc_subset_uIcc (a := (-1 : ℝ)) (b := 1)))
  have hflux := berryMatrix_curvature_flux_eq_clutching_winding
    (Path.refl ()) (Path.refl ()) chart chart berryCarrierTransitionLoop δ
    transport a (fun _ _ => 0) da (fun _ _ => 0) g dg transport_factor hseam
    ha.continuousOn (fun φ _ => transport_start φ) (fun φ _ u _ => hp φ u)
    (fun φ _ u _ => hs φ u) (fun _ u _ => hasDerivAt_const u 0)
    (fun u φ _ => hd φ u) (fun _ => continuous_const)
    (fun _ => by change Continuous (fun _ : ℝ => Matrix.trace (-B)); exact continuous_const)
    (fun _ => by change Continuous (fun _ : ℝ => Matrix.trace (-B)); exact continuous_const)
    (by simp)
    (by simp [da])
    hswap (fun _ => rfl) (fun u _ => hg u) hu hdg.continuousOn hchange
  rw [normalized_bloch, berryCarrierTransitionLoop_winding] at hflux
  exact ⟨hwδ, by simpa [a, da] using hbound.1, by simpa [a, da] using hflux⟩

example :
    (∀ t : unitInterval, (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ) =
      transport (2 * Real.pi) (2 * t - 1)) ∧
      unitaryMatrixDetLoopWinding berryCarrierTransitionLoop = 1 ∧
      (Real.pi ≤ ∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1, ‖B‖ ^ 2) ∧
      (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1, Matrix.trace B).im /
        (2 * Real.pi) = 1 :=
  ⟨transport_seam, transport_seam_winding berryCarrierTransitionLoop transport_seam⟩

example :
    Real.pi ≤ (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1, ‖B‖ ^ 2) ∧
      (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1, ‖B‖ ^ 2) = Real.pi := by
  let a : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ := fun φ _ => φ • (-B)
  let da : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ := fun _ _ => -B
  have ha : Continuous (fun z : ℝ × ℝ => a z.1 z.2) := by
    dsimp [a]
    fun_prop
  have hd (φ u : ℝ) : HasDerivAt (fun y => a y u) (da φ u) φ := by
    simpa [a, da] using ((hasDerivAt_id φ).smul_const (-B))
  have hp (φ u : ℝ) : HasDerivAt (transport φ) (-(a φ u * transport φ u)) u := by
    simpa [a] using transport_deriv φ u
  have hs (φ u : ℝ) : (a φ u)ᴴ = -a φ u := by
    simp [a, Matrix.conjTranspose_smul, B_skew]
  have h := berryMatrix_regular_connection_bounds_of_clutching
    (Path.refl ()) (Path.refl ()) chart chart berryCarrierTransitionLoop
    (by rw [normalized_bloch, berryCarrierTransitionLoop_winding]; norm_num)
    transport a (fun _ _ => 0) (fun _ _ => 0) da
    (l := -1) (r := 2 * Real.pi + 1) (by norm_num) (by linarith)
    transport_factor ha.continuousOn continuousOn_const continuousOn_const continuousOn_const
    (fun φ _ u _ => hd φ u) (fun φ _ => transport_start φ)
    (fun φ _ u _ => hp φ u) (fun φ _ u _ => hs φ u)
    (fun _ _ u _ => hasDerivAt_const u 0) (fun _ _ => ⟨rfl, rfl⟩)
  have heq : (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1, ‖B‖ ^ 2) =
      Real.pi := by
    rw [B_eq, berrySparseCurvatureMatrix_norm_sq]
    simp
    ring
  refine ⟨?_, heq⟩
  simpa [a, da] using h.1

end

end RegularTransportRegression

example
    (γ : Path (1 : unitary (Matrix (Fin 1) (Fin 1) ℂ)) 1)
    (hpath : ∀ t, (γ t : Matrix (Fin 1) (Fin 1) ℂ) = 1) :
    ∃ g : ℝ → Matrix (Fin 1) (Fin 1) ℂ,
      (∀ u ∈ Set.Icc (-1 : ℝ) 1,
        HasDerivWithinAt g 0 (Set.Icc (-1 : ℝ) 1) u) ∧
      g 2 = 0 ∧
      (∃ phase : ℝ → ℝ, Continuous phase ∧
        ∀ u ∈ Set.Icc (-1 : ℝ) 1, (g u).det = (Circle.exp (phase u) : ℂ)) ∧
      unitaryMatrixDetLoopWinding γ = 0 := by
  classical
  let g : ℝ → Matrix (Fin 1) (Fin 1) ℂ :=
    fun u => if u ∈ Set.Icc (-1 : ℝ) 1 then 1 else 0
  have hg (u : ℝ) (hu : u ∈ Set.Icc (-1 : ℝ) 1) :
      HasDerivWithinAt g 0 (Set.Icc (-1 : ℝ) 1) u := by
    apply (hasDerivAt_const u (1 : Matrix (Fin 1) (Fin 1) ℂ)).hasDerivWithinAt
      |>.congr_of_eventuallyEq_of_mem ?_ hu
    exact eventually_nhdsWithin_of_forall (fun _ hv => ite_eq_left hv)
  have hunit (u : ℝ) (hu : u ∈ Set.Icc (-1 : ℝ) 1) : g u * (g u)ᴴ = 1 := by
    have hgu : g u = 1 := ite_eq_left hu
    rw [hgu]
    simp
  obtain ⟨phase, _, hcont, _, _, _, hdet⟩ :=
    berryMatrix_unitary_det_phase_on_interval g (fun _ => 0) (by norm_num) hg hunit
      continuousOn_const (by simp [g])
  let p : ℝ → ℝ → Matrix (Fin 1) (Fin 1) ℂ := fun _ _ => 1
  let a : ℝ → ℝ → Matrix (Fin 1) (Fin 1) ℂ := fun _ _ => 0
  let δ : Path (1 : unitary (Matrix (Fin 1) (Fin 1) ℂ)) 1 := Path.refl 1
  have hs (t : I) : (δ t : Matrix (Fin 1) (Fin 1) ℂ) = g (2 * t - 1) := by
    have ht0 : (0 : ℝ) ≤ t := t.property.1
    have ht1 : (t : ℝ) ≤ 1 := t.property.2
    have ht : 2 * (t : ℝ) - 1 ∈ Set.Icc (-1 : ℝ) 1 := by
      constructor <;> linarith
    change (1 : Matrix (Fin 1) (Fin 1) ℂ) = g (2 * t - 1)
    exact (ite_eq_left ht).symm
  have hw := berryMatrix_winding_eq_of_regular_seam_gauge γ δ p a g (fun _ => 0)
    (fun t => by simpa [p] using (hpath t).symm) hs continuousOn_const
    (fun _ _ => rfl) (fun _ _ u _ => by simpa [p, a] using
      (hasDerivAt_const u (1 : Matrix (Fin 1) (Fin 1) ℂ)))
    (fun _ _ _ _ => by simp [a]) hg hunit (fun _ _ => by simp [a])
  have hzero : unitaryMatrixDetLoopWinding δ = 0 := by
    change unitaryComplexLoopWinding (unitaryMatrixDetLoop δ) = 0
    apply (unitaryComplexLoop_winding_eq_zero_iff _).2
    have heq : unitaryMatrixDetLoop δ = Path.refl (1 : unitary ℂ) := by
      apply Path.ext
      funext t
      change unitaryMatrixDet 1 = 1
      exact unitaryMatrixDet_one
    rw [heq]
  exact ⟨g, hg, by simp [g], ⟨phase, hcont, hdet⟩, hw.trans hzero⟩

end

example
    (g dg : ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hg : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivWithinAt g (dg u) (Set.Icc (-1 : ℝ) 1) u)
    (hunit : ∀ u ∈ Set.Icc (-1 : ℝ) 1, g u * (g u)ᴴ = 1)
    (hdg : ContinuousOn dg (Set.Icc (-1 : ℝ) 1))
    (hseam : ∀ t : I,
      (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ) = g (2 * t - 1)) :
    ∃ phase : ℝ → ℝ, Continuous phase ∧
      (∀ u ∈ Set.Icc (-1 : ℝ) 1, (g u).det = (Circle.exp (phase u) : ℂ)) ∧
      phase 1 - phase (-1) = 2 * Real.pi := by
  have hstart : g (-1) = 1 := by
    have h := hseam 0
    simpa [berryCarrierTransitionLoop.source] using h.symm
  obtain ⟨phase, dphase, hcont, _, _, _, hdet⟩ :=
    berryMatrix_unitary_det_phase_on_interval g dg (by norm_num) hg hunit hdg hstart
  refine ⟨phase, hcont, hdet, ?_⟩
  let θ : C(I, ℝ) := ⟨fun t => phase (2 * t - 1), hcont.comp (by fun_prop)⟩
  have hθ (t : I) :
      (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ).det =
        Circle.exp (θ t) := by
    rw [hseam t]
    apply hdet
    have ht0 : (0 : ℝ) ≤ t := t.property.1
    have ht1 : (t : ℝ) ≤ 1 := t.property.2
    constructor <;> linarith
  have hw := unitaryMatrixDetLoopWinding_eq_phase_change berryCarrierTransitionLoop θ hθ
  rw [berryCarrierTransitionLoop_winding] at hw
  have hp : (2 * Real.pi : ℝ) ≠ 0 := by positivity
  have hw' : 1 = (phase 1 - phase (-1)) / (2 * Real.pi) := by
    norm_num [θ] at hw ⊢
    exact hw
  exact (eq_div_iff hp).mp hw' |>.symm.trans (one_mul _)

example
    (au av dvAu duAv : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (g dg : ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (γhol : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (f : C(I × I, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (hb : ∀ φ u, u ∈ Set.uIcc (-1 : ℝ) 1 → HasDerivAt (av φ) (duAv φ u) u)
    (ha : ∀ u φ, φ ∈ Set.uIcc 0 (2 * Real.pi) →
      HasDerivAt (fun v => au v u) (dvAu φ u) φ)
    (hdu : ∀ φ, Continuous (fun u => Matrix.trace (duAv φ u)))
    (hdv : ∀ φ, Continuous (fun u => Matrix.trace (dvAu φ u)))
    (hdv' : ∀ u, Continuous (fun φ => Matrix.trace (dvAu φ u)))
    (houterU : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, Matrix.trace (duAv φ u))
      MeasureTheory.volume 0 (2 * Real.pi))
    (houterV : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, Matrix.trace (dvAu φ u))
      MeasureTheory.volume 0 (2 * Real.pi))
    (hswap : MeasureTheory.IntegrableOn
      (fun z : ℝ × ℝ => Matrix.trace (dvAu z.1 z.2))
      (Set.uIoc 0 (2 * Real.pi) ×ˢ Set.uIoc (-1 : ℝ) 1))
    (hpoles : ∀ φ, Matrix.trace (av φ 1) = Matrix.trace (av φ (-1)))
    (hg : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivWithinAt g (dg u) (Set.Icc (-1 : ℝ) 1) u)
    (hunit : ∀ u ∈ Set.Icc (-1 : ℝ) 1, g u * (g u)ᴴ = 1)
    (hdg : ContinuousOn dg (Set.Icc (-1 : ℝ) 1))
    (hchange : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      au (2 * Real.pi) u = g u * au 0 u * (g u)ᴴ - dg u * (g u)ᴴ)
    (hseam : ∀ t : I,
      (γ t : Matrix (Fin 432) (Fin 432) ℂ) = g (2 * t - 1))
    (hpath : ∀ t : I, (p 0 1)ᴴ * p ((2 * Real.pi) * t) 1 =
      (γhol t : Matrix (Fin 432) (Fin 432) ℂ))
    (hajoint : ContinuousOn (fun z : ℝ × ℝ => au z.1 z.2)
      (Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (-1 : ℝ) 1))
    (hpstart : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), p φ (-1) = 1)
    (hp : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      (au φ u)ᴴ = -au φ u)
    (hperiodic : ∀ u, f (u, 1) = f (u, 0))
    (hfirst : ∀ t, γ t = (f (0, 0))⁻¹ * f (0, t))
    (hlast : ∀ t, berryCarrierTransitionLoop t = (f (1, 0))⁻¹ * f (1, t)) :
    ((∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
      Matrix.trace (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)).im /
        (2 * Real.pi) = 1) ∧
      (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
        Matrix.trace (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)).im /
          (2 * Real.pi) = (unitaryMatrixDetLoopWinding γhol : ℝ) := by
  have h := berryMatrix_curvature_flux_eq_interval_gauge_winding
    γ au av dvAu duAv (2 * Real.pi) g dg hb ha hdu hdv hdv'
    houterU houterV hswap hpoles hg hunit hdg hchange hseam
  have hw := unitaryMatrixDetLoopWinding_eq_of_periodic_family
    f γ berryCarrierTransitionLoop hperiodic hfirst hlast
  have hw' := berryMatrix_winding_eq_of_regular_seam_gauge
    γhol γ p au g dg hpath hseam hajoint hpstart hp hskew hg hunit hchange
  exact ⟨by simpa [hw, berryCarrierTransitionLoop_winding] using h,
    by simpa [hw'] using h⟩

example :
    ∃ u : Matrix (Fin 2) (Fin 2) ℂ, u * uᴴ = 1 ∧
      (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _v in (-1 : ℝ)..1,
        ‖uᴴ * (berrySparseCurvatureMatrix (n := 1)) * u‖ ^ 2) = Real.pi ∧
      (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _v in (-1 : ℝ)..1,
        (Matrix.trace (uᴴ * (berrySparseCurvatureMatrix (n := 1)) * u)).im) /
          (2 * Real.pi) = 1 ∧
      (uᴴ * (berrySparseCurvatureMatrix (n := 1)) * u) 0 1 = (1 / 4 : ℂ) := by
  let u : Matrix (Fin 2) (Fin 2) ℂ :=
    ![![(1 + Complex.I) / 2, (1 - Complex.I) / 2],
      ![(1 - Complex.I) / 2, (1 + Complex.I) / 2] ]
  have hu : u * uᴴ = 1 := by
    apply Matrix.ext
    intro i j
    rw [Matrix.mul_apply]
    simp only [Matrix.conjTranspose_apply]
    fin_cases i <;> fin_cases j <;>
      simp [u, Fin.sum_univ_two] <;>
      apply Complex.ext <;> norm_num [Complex.mul_re, Complex.mul_im, Complex.div_re,
        Complex.div_im]
  refine ⟨u, hu, berrySparseCurvatureMatrix_conjugate_energy u hu,
    berrySparseCurvatureMatrix_conjugate_flux u hu, ?_⟩
  rw [Matrix.mul_apply]
  simp only [Matrix.mul_apply, Matrix.conjTranspose_apply]
  simp [u, berrySparseCurvatureMatrix, Fin.sum_univ_two]
  apply Complex.ext <;> norm_num [Complex.mul_re, Complex.mul_im, Complex.div_re, Complex.div_im]

end

example :
    (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1,
      -(-Complex.I / 2)) = Complex.I * ((2 * Real.pi : ℝ) : ℂ) := by
  let c : ℂ := -Complex.I / 2
  let a : ℝ → ℝ → ℂ := fun φ _ => (φ : ℂ) * c
  let b : ℝ → ℝ → ℂ := fun _ _ => 0
  let da : ℝ → ℝ → ℂ := fun _ _ => c
  let db : ℝ → ℝ → ℂ := fun _ _ => 0
  have hb (φ u : ℝ) (_ : u ∈ Set.uIcc (-1 : ℝ) 1) :
      HasDerivAt (b φ) (db φ u) u := by
    exact hasDerivAt_const u 0
  have ha (u φ : ℝ) (_ : φ ∈ Set.uIcc 0 (2 * Real.pi)) :
      HasDerivAt (fun v => a v u) (da φ u) φ := by
    have h := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt φ (hasDerivAt_id φ)).mul_const c
    simpa [a, da] using h
  have houterU : IntervalIntegrable (fun φ => ∫ u in (-1 : ℝ)..1, db φ u)
      MeasureTheory.volume 0 (2 * Real.pi) := by
    simp [db]
  have houterV : IntervalIntegrable (fun φ => ∫ u in (-1 : ℝ)..1, da φ u)
      MeasureTheory.volume 0 (2 * Real.pi) := by
    simp [da]
  have hswap : MeasureTheory.IntegrableOn (Function.uncurry da)
      (Set.uIoc 0 (2 * Real.pi) ×ˢ Set.uIoc (-1 : ℝ) 1) := by
    have hc : ContinuousOn (Function.uncurry da)
        (Set.uIcc 0 (2 * Real.pi) ×ˢ Set.uIcc (-1 : ℝ) 1) := by
      exact continuous_const.continuousOn
    apply (hc.integrableOn_compact (isCompact_uIcc.prod isCompact_uIcc)).mono_set
    rintro ⟨φ, u⟩ ⟨hφ, hu⟩
    exact ⟨Set.uIoc_subset_uIcc hφ, Set.uIoc_subset_uIcc hu⟩
  have h := berryLocal_flux_from_seam a b da db (2 * Real.pi) hb ha
    (fun _ => continuous_const) (fun _ => continuous_const) (fun _ => continuous_const)
    houterU houterV hswap (fun _ => rfl)
  simp only [a, da, db] at h
  simp only [zero_sub] at h
  rw [h]
  simp [c, intervalIntegral.integral_const, Complex.ofReal_mul]
  ring

example :
    (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1,
      Matrix.trace (berrySparseCurvatureMatrix (n := 431))).im / (2 * Real.pi) = 1 := by
  let a : ℝ → ℝ → ℂ := fun φ _ => -(φ : ℂ) * Complex.I / 2
  let phase : ℝ → ℝ := fun u => Real.pi * (u + 1)
  let dphase : ℝ → ℝ := fun _ => Real.pi
  have hflux :
      (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1,
        Matrix.trace (berrySparseCurvatureMatrix (n := 431))) =
        ∫ u in (-1 : ℝ)..1, a 0 u - a (2 * Real.pi) u := by
    rw [berrySparseCurvatureMatrix_trace]
    simp [a, intervalIntegral.integral_const, Complex.ofReal_mul]
    ring
  have hjump (u : ℝ) (_ : u ∈ Set.uIcc (-1 : ℝ) 1) :
      a 0 u - a (2 * Real.pi) u = Complex.I * (dphase u : ℂ) := by
    simp [a, dphase, Complex.ofReal_mul]
    ring
  have hphase (u : ℝ) (_ : u ∈ Set.uIcc (-1 : ℝ) 1) :
      HasDerivAt phase (dphase u) u := by
    simpa [phase, dphase] using ((hasDerivAt_id u).add_const 1).const_mul Real.pi
  have hdet (t : I) :
      (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ).det =
        Circle.exp (phase (2 * t - 1)) := by
    have h := congrArg
      (fun p : Path (1 : unitary ℂ) 1 => ((p t : unitary ℂ) : ℂ))
      berryCarrierTransitionLoop_determinant
    change (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ).det =
      (blochTransitionUnitaryLoop t : ℂ) at h
    rw [h, blochTransitionUnitaryLoop_phase, blochEquatorLoop, AddCircle.zsmulLoop_apply]
    have hp : phase (2 * t - 1) = (t : ℝ) * (2 * Real.pi) := by
      dsimp [phase]
      ring
    rw [hp]
    simp [AddCircle.toCircle_apply_mk]
  have h := berryMatrix_flux_eq_seam_winding berryCarrierTransitionLoop
    (fun _ _ => berrySparseCurvatureMatrix (n := 431)) a (2 * Real.pi) phase dphase
    hflux hjump hphase (by dsimp [phase]; fun_prop) (by dsimp [dphase]; fun_prop) hdet
  simpa [berryCarrierTransitionLoop_winding] using h

example (φ : ℝ) :
    HasDerivAt
      (fun s => star ((Circle.exp 1 : Circle) : ℂ) * (Circle.exp (s + 1) : ℂ))
      (star ((Circle.exp 1 : Circle) : ℂ) * ((Circle.exp (φ + 1) : ℂ) * Complex.I)) φ ∧
    star (star ((Circle.exp 1 : Circle) : ℂ) * (Circle.exp (φ + 1) : ℂ)) *
        (star ((Circle.exp 1 : Circle) : ℂ) * ((Circle.exp (φ + 1) : ℂ) * Complex.I)) =
      star ((Circle.exp (φ + 1) : Circle) : ℂ) * ((Circle.exp (φ + 1) : ℂ) * Complex.I) := by
  let p : ℝ → ℝ → ℂ := fun s u => Circle.exp ((s + 1) * ((u + 1) / 2))
  let q : ℝ → ℝ → ℂ := fun s u => p s u * (((u + 1) / 2 : ℝ) : ℂ) * Complex.I
  have hd (s u : ℝ) : HasDerivAt (fun v => p v u) (q s u) s := by
    have h := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt s
      (((hasDerivAt_id s).add_const 1).mul_const ((u + 1) / 2))).mul_const Complex.I
    simpa [p, q, Circle.coe_exp, Complex.ofReal_mul, mul_assoc] using h.cexp
  have hs : ∀ s, p s (-1) = 1 := by
    intro s
    simp [p]
  have hhalf : ((1 + 1) / 2 : ℝ) = 1 := by norm_num
  have hp1 (s : ℝ) : p s 1 = (Circle.exp (s + 1) : ℂ) := by
    simp only [p, hhalf, mul_one]
  have hq1 (s : ℝ) : q s 1 = (Circle.exp (s + 1) : ℂ) * Complex.I := by
    simp only [q, hp1, hhalf, Complex.ofReal_one, mul_one]
  have hp01 : p 0 1 = (Circle.exp 1 : ℂ) := by simpa only [zero_add] using hp1 0
  have hq0 : q φ (-1) = 0 := by simp [q]
  have href : p 0 1 * star (p 0 1) = 1 := by
    rw [hp01]
    have he : star (Circle.exp 1 : ℂ) = (((Circle.exp 1)⁻¹ : Circle) : ℂ) := by
      simpa only [RCLike.star_def] using (Circle.coe_inv_eq_conj (Circle.exp 1)).symm
    rw [he]
    exact congrArg (fun z : Circle => (z : ℂ)) (mul_inv_cancel (Circle.exp 1))
  have h := berryLocal_lune_derivative_and_endpoint p q (fun _ _ => 0) φ href
    (hd φ 1) hs (hd φ (-1)) ⟨rfl, rfl⟩
  simpa only [hp01, hp1, hq1, hq0, zero_mul, mul_zero, zero_add, sub_zero] using h

example : 2 * Real.pi ≤ ∫ t in (0 : ℝ)..1,
    ‖Complex.exp (((t * (2 * Real.pi) : ℝ) : ℂ) * Complex.I) *
      (((2 * Real.pi : ℝ) : ℂ) * Complex.I)‖ := by
  let x : ℝ → ℂ := fun t => Complex.exp (((t * (2 * Real.pi) : ℝ) : ℂ) * Complex.I)
  let dx : ℝ → ℂ := fun t => x t * (((2 * Real.pi : ℝ) : ℂ) * Complex.I)
  let : InnerProductSpace ℝ ℂ := InnerProductSpace.rclikeToReal ℂ ℂ
  have hd (t : ℝ) : HasDerivAt x (dx t) t := by
    have h := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt t
      ((hasDerivAt_id t).mul_const (2 * Real.pi))).mul_const Complex.I
    simpa [x, dx] using h.cexp
  have hx : Continuous x := continuous_iff_continuousAt.mpr (fun t => (hd t).continuousAt)
  have hv : Continuous dx := by
    dsimp [dx]
    fun_prop
  have hu (t : ℝ) : ‖x t‖ = 1 :=
    Complex.norm_exp_ofReal_mul_I (t * (2 * Real.pi))
  have he : x (1 / 2) = -x 0 := by
    simp [x, Complex.exp_pi_mul_I]
  have hl : x 1 = x 0 := by
    simp [x, Complex.ofReal_mul, Complex.exp_two_pi_mul_I]
  exact sphere_antipodal_loop_length x dx (t := 1 / 2) (by norm_num) (by norm_num)
    hx.continuousOn (fun t _ => hu t) (fun t _ => hd t) (hv.norm.intervalIntegrable _ _) he hl

example : (∫ t in (0 : ℝ)..1,
    ‖Complex.exp (((t * (2 * Real.pi) : ℝ) : ℂ) * Complex.I) *
      (((2 * Real.pi : ℝ) : ℂ) * Complex.I)‖) = 2 * Real.pi := by
  have hn (t : ℝ) :
      ‖Complex.exp (((t * (2 * Real.pi) : ℝ) : ℂ) * Complex.I) *
        (((2 * Real.pi : ℝ) : ℂ) * Complex.I)‖ = 2 * Real.pi := by
    rw [norm_mul, Complex.norm_exp_ofReal_mul_I, norm_mul, Complex.norm_real,
      Complex.norm_I, Real.norm_eq_abs, abs_of_pos (by positivity : 0 < 2 * Real.pi)]
    ring
  simp only [hn, intervalIntegral.integral_const, smul_eq_mul, sub_zero, one_mul]

example : (2 * Real.pi - Real.pi / 432) ^ 2 + (863 : ℝ) * (Real.pi / 432) ^ 2 ≤
    ∑ i : Fin 432, ((if i = 0 then 2 * Real.pi - Real.pi / 432 else Real.pi / 432) ^ 2 +
      (Real.pi / 432) ^ 2) := by
  have h := sphere_frame_split_square_bound (0 : Fin 432)
    (fun i => if i = 0 then 2 * Real.pi - Real.pi / 432 else Real.pi / 432)
    (fun _ => Real.pi / 432) (Real.pi / 432)
    (by positivity) (by linarith [Real.pi_pos])
    (by
      intro i
      by_cases hi : i = 0
      · simp only [hi, ↓reduceIte]
        linarith [Real.pi_pos]
      · simp [hi])
    (by intro i; exact le_rfl) (by left; simp)
  norm_num only [Nat.cast_ofNat] at h
  exact h

example : (∑ i : Fin 432, ((if i = 0 then 2 * Real.pi - Real.pi / 432 else Real.pi / 432) ^ 2 +
    (Real.pi / 432) ^ 2)) = 4 * Real.pi ^ 2 * (863 / 864) := by
  rw [Fin.sum_univ_succ]
  simp only [↓reduceIte, Fin.succ_ne_zero, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul]
  norm_num
  ring

section
open scoped Matrix Matrix.Norms.Frobenius

example : ∃ u : Matrix (Fin 2) (Fin 2) ℂ, u 0 1 = 1 ∧ u 1 0 = 1 ∧
    ∀ a : Matrix (Fin 2) (Fin 2) ℂ, ‖uᴴ * a * u‖ = ‖a‖ := by
  let u : Matrix (Fin 2) (Fin 2) ℂ := ![![0, 1], ![1, 0] ]
  refine ⟨u, by simp [u], by simp [u], fun a => ?_⟩
  apply berryFrobenius_unitary_conjugation
  have htrans : uᴴ = u := by
    ext i j
    rw [Matrix.conjTranspose_apply]
    fin_cases i <;> fin_cases j <;> simp [u]
  rw [htrans]
  ext i j
  rw [Matrix.mul_apply]
  fin_cases i <;> fin_cases j <;> norm_num [u, Fin.sum_univ_two]

example :
    (∫ _φ in (0 : ℝ)..(2 * Real.pi), ‖(2 : ℝ)‖) ^ 2 =
      4 * Real.pi * ∫ _φ in (0 : ℝ)..(2 * Real.pi),
        ∫ _u in (-1 : ℝ)..1, ‖(1 : ℝ)‖ ^ 2 := by
  norm_num [intervalIntegral.integral_const]
  ring

end

example {A : Type*} [NormedRing A] [NormedAlgebra ℝ A] (x b : A) :
    HasDerivAt (fun t : ℝ => (1 + t • x) * b * (1 - t • x))
      (x * b - b * x) 0 := by
  have hx : HasDerivAt (fun t : ℝ => 1 + t • x) x 0 := by
    have h := (hasDerivAt_const (0 : ℝ) (1 : A)).add
      ((hasDerivAt_id (0 : ℝ)).smul_const x)
    change HasDerivAt (fun t : ℝ => 1 + t • x) (0 + (1 : ℝ) • x) 0 at h
    simpa only [zero_add, one_smul] using h
  have hp : HasDerivAt (fun t : ℝ => 1 - t • x) (-x) 0 := by
    have h := (hasDerivAt_const (0 : ℝ) (1 : A)).sub
      ((hasDerivAt_id (0 : ℝ)).smul_const x)
    change HasDerivAt (fun t : ℝ => 1 - t • x) (0 - (1 : ℝ) • x) 0 at h
    simpa only [zero_sub, one_smul] using h
  have hb : HasDerivAt (fun _ : ℝ => b) 0 0 := hasDerivAt_const 0 b
  have hq : HasDerivAt (fun _ : ℝ => (0 : A)) 0 0 := hasDerivAt_const 0 0
  have h := berryLocal_holonomy_variation_deriv
    (fun t : ℝ => 1 + t • x) (fun t : ℝ => 1 - t • x)
    (fun _ => 0) (fun _ => x) (fun _ => b) (fun _ => 0) (fun _ => 0) 0
    (by simpa using hx) (by simpa using hp) (by simpa using hq) (by simpa using hb)
  simpa using h

example :
    (Matrix.kronecker (1 : Matrix (Fin 16) (Fin 16) ℂ)
      (- (1 : Matrix (Fin 27) (Fin 27) ℂ))).det = 1 := by
  apply wzCarrier_albert_sign_cancelled
  · exact Matrix.det_one
  · rw [Matrix.det_neg, Matrix.det_one]
    norm_num

example :
    (Matrix.kronecker
      (Matrix.diagonal (fun i : Fin 16 => if i = 0 then (-1 : ℂ) else 1))
      (1 : Matrix (Fin 27) (Fin 27) ℂ)).det = -1 := by
  apply wzCarrier_spinor_sign_survives
  · rw [Matrix.det_diagonal]
    norm_num [Fin.prod_univ_succ]
  · exact Matrix.det_one

example :
    ∃ theta : Fin 16 → ℝ,
      (∑ i, theta i) = -Real.pi ∧
      Real.sqrt ((∑ p : Fin 16 × Fin 27, theta p.1 ^ 2) / 432) = Real.pi / 16 := by
  refine ⟨fun _ => -(Real.pi / 16), ?_, ?_⟩
  · simp
    ring
  · rw [wzSpinorOnly_meanSquare (fun _ => -(Real.pi / 16))]
    simp
    exact Real.sqrt_sq (by positivity)

-- A zero leading root cannot be divided out, even when the product vanishes.
example : (2 : ℝ) * 3 ≠ (0 : ℝ) / 0 := by norm_num

example : (3 : ℝ) * 0 = |(0 : ℝ)| / 2 :=
  positive_seesaw 2 3 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num)

-- Repeated roots are covered by factorization, without distinctness assumptions.
example (t : ℝ) : cubic 6 12 8 t = (t - 2) * (t - 2) * (t - 2) := by
  convert cubic_factorization (2 : ℝ) 2 2 t using 1; norm_num

-- This convention-sensitive associator must not collapse to zero.
example :
    Octonion.mul (Octonion.mul (Octonion.basis 1) (Octonion.basis 2)) (Octonion.basis 4) ≠
      Octonion.mul (Octonion.basis 1) (Octonion.mul (Octonion.basis 2) (Octonion.basis 4)) := by
  intro h
  have h7 := congrArg Octonion.c7 h
  norm_num [Octonion.mul, Octonion.basis] at h7

-- The minor criterion also applies to genuinely non-diagonal elements.
example :
    LinearIndependent ℝ (Albert.powers
      ⟨0, 1, 2, Octonion.basis 0, Octonion.zero, Octonion.zero⟩) := by
  apply Albert.powers_linear_independent_of_diagonalMinor
  norm_num [Albert.diagonalMinor, Albert.square, Albert.jordan, Octonion.inner,
    Octonion.basis, Octonion.zero]

-- The criterion is not available at a scalar element.
example : Albert.diagonalMinor (Albert.diagonal 2 2 2) = 0 := by
  rw [Albert.diagonalMinor, Albert.square_diagonal]
  norm_num [Albert.diagonal]

example : 0 < (Albert.traceGram (Albert.diagonal 0 1 2)).det := by
  apply Albert.traceGram_pos_of_diagonalMinor
  rw [Albert.diagonalMinor, Albert.square_diagonal]
  norm_num [Albert.diagonal]

-- A repeated root gives a Jordan eigenvalue even when the element is not scalar.
example : Albert.IsJordanEigenvalue (Albert.diagonal 2 2 5) 2 := by
  apply (Albert.characteristic_cubic_root_iff _ _).mp
  norm_num [cubic, Albert.trace, Albert.quadratic, Albert.determinant, Albert.diagonal,
    Octonion.normSq, Octonion.mul, Octonion.zero]

-- The canonical diagonal frame also handles coincident diagonal entries.
example :
    ∃ frame : Albert.OrthogonalIdempotentFrame,
      (∀ i, Albert.IsJordanEigenvalue (Albert.diagonal 2 2 5)
        (Albert.diagonalValue (Albert.diagonal 2 2 5) i)) ∧
      Albert.diagonal 2 2 5 =
        (∑ i : Fin 3,
          Albert.diagonalValue (Albert.diagonal 2 2 5) i • frame.e i) :=
  Albert.diagonal_spectral_frame 2 2 5

example :
    ∃ frame : Albert.OrthogonalIdempotentFrame,
      (∀ i, Albert.IsJordanEigenvalue (Albert.diagonal 0 1 2)
        (Albert.diagonalValue (Albert.diagonal 0 1 2) i)) ∧
      Albert.diagonal 0 1 2 =
        (∑ i : Fin 3,
          Albert.diagonalValue (Albert.diagonal 0 1 2) i • frame.e i) :=
  Albert.diagonal_spectral_frame 0 1 2

-- This non-diagonal element has characteristic roots 2, 2, 5.
example :
    let x : Albert :=
      ⟨7 / 2, 2, 7 / 2, Octonion.zero, Octonion.ofReal (3 / 2), Octonion.zero⟩
    ∃ frame : Albert.OrthogonalIdempotentFrame,
      (∀ i, Albert.trace (frame.e i) = 1) ∧
      (∀ i, Albert.jordan x (frame.e i) =
        Albert.trace (Albert.jordan x (frame.e i)) • frame.e i) ∧
      (∀ t : ℝ, (∏ i : Fin 3, (t - Albert.trace (Albert.jordan x (frame.e i)))) =
        (t - 2) ^ 2 * (t - 5)) ∧
      x = ∑ i : Fin 3, Albert.trace (Albert.jordan x (frame.e i)) • frame.e i := by
  dsimp only
  let x : Albert :=
    ⟨7 / 2, 2, 7 / 2, Octonion.zero, Octonion.ofReal (3 / 2), Octonion.zero⟩
  obtain ⟨frame, ht, he, hf, hx⟩ := Albert.spectral_frame x
  refine ⟨frame, ht, he, ?_, hx⟩
  intro t
  rw [← hf t]
  norm_num [x, cubic, Albert.trace, Albert.quadratic, Albert.determinant, Octonion.normSq,
    Octonion.mul, Octonion.zero, Octonion.ofReal]
  ring

-- A scalar has a full frame even though all three roots coincide.
example (r : ℝ) :
    ∃ frame : Albert.OrthogonalIdempotentFrame,
      (∀ i, Albert.jordan (r • Albert.one) (frame.e i) =
        Albert.trace (Albert.jordan (r • Albert.one) (frame.e i)) • frame.e i) ∧
      r • Albert.one =
        ∑ i : Fin 3, Albert.trace (Albert.jordan (r • Albert.one) (frame.e i)) • frame.e i := by
  obtain ⟨frame, _, he, _, hx⟩ := Albert.spectral_frame (r • Albert.one)
  exact ⟨frame, he, hx⟩

-- A trace-one non-diagonal idempotent is primitive in the full algebra.
example :
    let e : Albert :=
      ⟨1 / 2, 1 / 2, 0, Octonion.zero, Octonion.zero, Octonion.ofReal (1 / 2)⟩
    Albert.IsPrimitiveIdempotent e := by
  dsimp only
  apply Albert.primitive_of_idempotent_trace_one
  · apply Albert.ext <;> (try apply Octonion.ext) <;>
      norm_num [Albert.square, Albert.jordan, Octonion.inner, Octonion.zero,
        Octonion.ofReal, Octonion.scale, Octonion.add, Octonion.conj, Octonion.mul]
  · norm_num [Albert.trace]

example : ¬ Albert.IsPrimitiveIdempotent (0 : Albert) := by
  intro h
  exact h.1 rfl

-- Antipodal non-diagonal transition projectors complete to a primitive frame.
example :
    let p := Albert.transitionProjector 1 0 0 0
    let q := Albert.transitionProjector (-1) 0 0 0
    Albert.IsPrimitiveIdempotent (Albert.one - p - q) ∧
      Albert.jordan p (Albert.one - p - q) = 0 ∧
      Albert.jordan q (Albert.one - p - q) = 0 ∧
      p + q + (Albert.one - p - q) = Albert.one := by
  dsimp only
  apply Albert.zero_overlap_idempotents_complete
  · apply Albert.transitionProjector_square
    norm_num
  · apply Albert.transitionProjector_square
    norm_num
  · exact Albert.transitionProjector_trace _ _ _ _
  · exact Albert.transitionProjector_trace _ _ _ _
  · have hpq : Albert.jordan (Albert.transitionProjector 1 0 0 0)
        (Albert.transitionProjector (-1) 0 0 0) = 0 := by
      change Albert.jordan (Albert.transitionProjector 1 0 0 0)
        (Albert.transitionProjector (-1) 0 0 0) = Albert.zero
      apply Albert.ext <;> (try apply Octonion.ext) <;>
        dsimp [Albert.transitionProjector, Albert.jordan, Albert.zero, Octonion.inner,
          Octonion.zero, Octonion.scale, Octonion.add, Octonion.conj, Octonion.mul] <;>
        norm_num
    rw [hpq]
    exact Albert.traceLinear.map_zero

example :
    Albert.trace (Albert.jordan (Albert.transitionProjector 1 0 0 0)
      (Albert.transitionProjector 1 0 0 0)) = 1 := by
  rw [← Albert.square.eq_1, Albert.transitionProjector_square 1 0 0 0 (by norm_num)]
  exact Albert.transitionProjector_trace _ _ _ _

-- A non-diagonal trace-two idempotent splits into two primitive ones.
example :
    let e : Albert :=
      ⟨1 / 2, 1 / 2, 1, Octonion.zero, Octonion.zero, Octonion.ofReal (-1 / 2)⟩
    ∃ p q : Albert, Albert.IsPrimitiveIdempotent p ∧ Albert.IsPrimitiveIdempotent q ∧
      Albert.jordan p q = 0 ∧ e = p + q := by
  dsimp only
  apply Albert.trace_two_idempotent_splits
  · apply Albert.ext <;> (try apply Octonion.ext) <;>
      norm_num [Albert.square, Albert.jordan, Octonion.inner, Octonion.zero,
        Octonion.ofReal, Octonion.scale, Octonion.add, Octonion.conj, Octonion.mul]
  · norm_num [Albert.trace]

-- Left multiplication can have an eigenvalue that the Jordan cubic does not.
example :
    (∃ v : Albert, v ≠ 0 ∧ Albert.leftMul (Albert.diagonal 0 1 2) v = (1 / 2 : ℝ) • v) ∧
      ¬ Albert.IsJordanEigenvalue (Albert.diagonal 0 1 2) (1 / 2) := by
  constructor
  · let v : Albert := ⟨0, 0, 0, Octonion.zero, Octonion.zero, Octonion.ofReal 1⟩
    refine ⟨v, ?_, ?_⟩
    · intro h
      have hv := congrArg (fun w : Albert => w.z3.c0) h
      change (1 : ℝ) = 0 at hv
      norm_num at hv
    · change Albert.jordan (Albert.diagonal 0 1 2) v = Albert.scale (1 / 2) v
      apply Albert.ext <;> (try apply Octonion.ext) <;>
        norm_num [Albert.jordan, Albert.diagonal, Albert.scale, v, Octonion.zero,
          Octonion.ofReal, Octonion.inner, Octonion.conj, Octonion.mul, Octonion.add, Octonion.scale]
  · rw [← Albert.characteristic_cubic_root_iff]
    norm_num [cubic, Albert.trace, Albert.quadratic, Albert.determinant, Albert.diagonal,
      Octonion.normSq, Octonion.mul, Octonion.zero]

#print axioms vieta_product
#print axioms seesaw_of_factorization
#print axioms magnitude_seesaw
#print axioms positive_seesaw
#print axioms scalar_mean_weight
#print axioms product_weight
#print axioms Octonion.normSq_mul
#print axioms Octonion.left_alternative
#print axioms Octonion.right_alternative
#print axioms Albert.toMatrix_jordan
#print axioms Albert.jordan_adjoint
#print axioms Albert.cayley_hamilton
#print axioms Albert.determinant_cubicDilation
#print axioms Albert.no_positive_invariant_quadratic_form
#print axioms Albert.jordan_identity
#print axioms Albert.fourth_power_associative
#print axioms Albert.diagonal_powers_linear_independent
#print axioms Albert.quadratic_polynomial_zero_of_diagonalMinor
#print axioms Albert.characteristicPolynomial_degree
#print axioms Albert.evalCubic_characteristic
#print axioms Albert.exact_cubic_of_diagonalMinor
#print axioms Albert.finite_bad_diagonal_perturbations
#print axioms Albert.exists_small_perturbation_exact_cubic
#print axioms Albert.trace_square_pos
#print axioms Albert.sum_squares_eq_zero
#print axioms Albert.traceGram_pos_iff_powers_independent
#print axioms Albert.exists_small_perturbation_traceGram_pos
#print axioms Albert.characteristicPolynomial_root_iff
#print axioms Albert.characteristicPolynomial_jordan_factors
#print axioms Albert.characteristicPolynomial_splits
#print axioms Albert.characteristicPolynomial_complex_root_iff
#print axioms Albert.diagonalUnit_primitive
#print axioms Albert.diagonal_spectral_decomposition
#print axioms Albert.diagonal_spectral_frame
#print axioms Albert.idempotent_trace_values
#print axioms Albert.primitive_of_idempotent_trace_one
#print axioms Albert.orthogonal_idempotents_complete
#print axioms Albert.idempotent_overlap_zero_iff
#print axioms Albert.idempotent_overlap_bounds
#print axioms Albert.idempotent_overlap_eq_one_iff
#print axioms blochProjector_hermitian
#print axioms blochProjector_idempotent
#print axioms blochProjector_overlap
#print axioms wzScaledAction_filling_independent_iff
#print axioms wzNormalizedAction_filling_independent_iff
#print axioms wzMeanSquare_phase_lower_bound
#print axioms wzCarrierMeanSquare_phase_lower_bound
#print axioms wzCarrierMeanSquare_phase_minimum
#print axioms wzCarrierRms_phase_lower_bound
#print axioms wzCarrierRms_phase_minimum
#print axioms wzCarrier_uniform_beats_sparse_halfTurn
#print axioms wzPhaseMean_abs_lower_bound
#print axioms wzBiInvariantPhaseCost_lower_bound
#print axioms wzBiInvariantPhaseCost_uniform_minimum
#print axioms wzPhaseHolonomy_unitary
#print axioms wzPhaseHolonomy_det
#print axioms wzPhaseHolonomy_det_eq_neg_one_iff
#print axioms wzPhaseGenerator_norm_sq
#print axioms wzPhaseGenerator_conjugation_cost
#print axioms wzCarrierGenerator_norm_lower_bound
#print axioms wzSpinorOnly_meanSquare
#print axioms wzSpinorOnlyRms_phase_lower_bound
#print axioms wzSpinorOnlyRms_phase_minimum
#print axioms wzSpinorOnlyRms_exceeds_carrier_min
#print axioms wzCarrier_tensor_det
#print axioms wzCarrier_tensor_det_one
#print axioms wzCarrier_albert_sign_cancelled
#print axioms wzCarrier_spinor_sign_survives
#print axioms wzCarrier_global_sign_cancelled
#print axioms orthogonal_det_one_of_preconnected
#print axioms wzCarrier_complexified_tensor_det_one
#print axioms Albert.traceOne_overlap_has_global_minimum
#print axioms Albert.traceOne_overlap_has_global_maximum
#print axioms Albert.scalar_of_characteristic_cubic_triple_root
#print axioms Albert.distinct_root_spectral_frame
#print axioms Albert.spectral_frame
#print axioms Albert.spectral_frame_characteristicPolynomial
#print axioms Albert.trace_two_idempotent_splits

example : IsCommJordan Albert := inferInstance

example (β : ℝ) (energy probability : Fin 3 → ℝ)
    (hprob : ∀ i, 0 ≤ probability i) (hsum : (∑ i, probability i) = 1) :
    freeEnergy β energy (gibbsState β energy) ≤ freeEnergy β energy probability :=
  gibbs_freeEnergy_minimal β energy probability hprob hsum

example (β : ℝ) (energy probability : Fin 3 → ℝ)
    (hprob : ∀ i, 0 ≤ probability i) (hsum : (∑ i, probability i) = 1) :
    freeEnergy β energy probability = freeEnergy β energy (gibbsState β energy) ↔
      probability = gibbsState β energy :=
  gibbs_freeEnergy_eq_iff β energy probability hprob hsum

example (β : ℝ) :
    gibbsState β (fun i : Fin 3 => (i.val : ℝ)) 1 /
      gibbsState β (fun i : Fin 3 => (i.val : ℝ)) 0 = Real.exp (-β) ∧
    gibbsState β (fun i : Fin 3 => (i.val : ℝ)) 2 /
      gibbsState β (fun i : Fin 3 => (i.val : ℝ)) 0 = Real.exp (-2 * β) :=
  peirce_gibbs_ratios β

example :
    gibbsState (-Real.log (1 / 4) / 2) (fun i : Fin 3 => (i.val : ℝ)) 1 /
      gibbsState (-Real.log (1 / 4) / 2) (fun i : Fin 3 => (i.val : ℝ)) 0 = 1 / 2 ∧
    gibbsState (-Real.log (1 / 4) / 2) (fun i : Fin 3 => (i.val : ℝ)) 2 /
      gibbsState (-Real.log (1 / 4) / 2) (fun i : Fin 3 => (i.val : ℝ)) 0 = 1 / 4 := by
  have h := peirce_gibbs_flux_ratios (1 / 4) (by norm_num)
  norm_num at h ⊢
  exact h

example (β : ℝ) (energy : Fin 3 → ℝ) :
    freeEnergy β energy (gibbsState β energy) <
      freeEnergy β energy (fun i => if i = 0 then 1 else 0) := by
  let probability : Fin 3 → ℝ := fun i => if i = 0 then 1 else 0
  have hp : ∀ i, 0 ≤ probability i := by
    intro i
    simp only [probability]
    split_ifs <;> norm_num
  have hsum : (∑ i, probability i) = 1 := by
    simp [probability]
  have hne : probability ≠ gibbsState β energy := by
    intro h
    have heq := congrFun h 1
    have hpos := gibbsState_pos β energy 1
    simp [probability] at heq
    linarith
  have hle := gibbs_freeEnergy_minimal β energy probability hp hsum
  have heq := gibbs_freeEnergy_eq_iff β energy probability hp hsum
  exact lt_of_le_of_ne hle (Ne.symm (fun h => hne (heq.mp h)))

example (x y z : ℝ) (hsphere : x ^ 2 + y ^ 2 + z ^ 2 = 1) :
    blochProjector x y z * blochProjector x y z = blochProjector x y z :=
  blochProjector_idempotent x y z hsphere

example :
    Matrix.trace (blochProjector 0 0 1 * blochProjector 0 0 (-1)) = 0 := by
  rw [blochProjector_overlap]
  norm_num

example : blochNorth 0 0 (-1) = 0 := by
  funext i
  fin_cases i <;> norm_num [blochNorth]

example : blochSouth 0 0 1 = 0 := by
  funext i
  fin_cases i <;> norm_num [blochSouth]

example : blochNorth 0 1 0 = Complex.I • blochSouth 0 1 0 := by
  have h := bloch_equator_transition 0 1 (by norm_num)
  have hI : (⟨0, 1⟩ : ℂ) = Complex.I := by
    apply Complex.ext <;> norm_num
  simpa only [hI] using h

example :
    blochSpinorCoordinates ![((1 + Complex.I) / 2), ((1 - Complex.I) / 2)] =
      (0, -1, 0) := by
  norm_num [blochSpinorCoordinates, Complex.normSq_apply]

example :
    ∃ v : SpinorSphere, (blochHopf v).1 = (0, 0, -1) := by
  obtain ⟨v, hv⟩ :=
    blochHopf_surjective ⟨(0, 0, -1), by norm_num⟩
  exact ⟨v, congrArg Subtype.val hv⟩

example :
    ∃ v : SpinorSphere, (blochHopf v).1 = (0, 1, 0) := by
  obtain ⟨v, hv⟩ :=
    blochHopf_surjective ⟨(0, 1, 0), by norm_num⟩
  exact ⟨v, congrArg Subtype.val hv⟩

example :
    let v : SpinorSphere :=
      ⟨![((1 + Complex.I) / 2), ((1 - Complex.I) / 2)], by
        norm_num [Complex.normSq_apply]⟩
    let w : SpinorSphere :=
      ⟨![((-1 + Complex.I) / 2), ((1 + Complex.I) / 2)], by
        norm_num [Complex.normSq_apply]⟩
    blochHopf v = blochHopf w := by
  dsimp only
  apply (blochHopf_eq_iff_phase _ _).2
  refine ⟨Complex.I, by norm_num [Complex.normSq_apply], ?_⟩
  intro i
  fin_cases i <;> apply Complex.ext <;> norm_num

example :
    let v : SpinorSphere := ⟨![1, 0], by norm_num [Complex.normSq_apply]⟩
    let w : SpinorSphere := ⟨![0, 1], by norm_num [Complex.normSq_apply]⟩
    blochHopf v ≠ blochHopf w := by
  dsimp only
  intro h
  obtain ⟨c, _, hc⟩ := (blochHopf_eq_iff_phase _ _).1 h
  have h1 := hc 1
  norm_num at h1

example (v : SpinorSphere) :
    spinorPhaseQuotientHomeomorph.symm (blochHopf v) =
      Quotient.mk spinorPhaseSetoid v := by
  rw [← spinorPhaseQuotientHomeomorph_mk]
  exact spinorPhaseQuotientHomeomorph.symm_apply_apply _

#print axioms gibbs_freeEnergy_minimal
#print axioms gibbs_freeEnergy_eq_iff
#print axioms gibbsState_zero
#print axioms peirce_gibbs_ratios
#print axioms peirce_gibbs_flux_ratios

#print axioms Albert.transitionContraction_primitive
#print axioms Albert.transitionContraction_start
#print axioms Albert.transitionContraction_end
#print axioms Albert.transitionSphere_injective
#print axioms Albert.transitionProjector_complexCorner
#print axioms Albert.transitionProjector_complexCorner_overlap
#print axioms Albert.continuous_transitionContraction
#print axioms blochNorth_eigen
#print axioms blochNorth_spans
#print axioms blochSouth_eigen
#print axioms blochSouth_spans
#print axioms blochEquatorLoop_transition
#print axioms blochEquatorLoop_winding
#print axioms blochEquatorLoop_no_closed_root
#print axioms blochCirclePhase_no_closed_root
#print axioms blochCirclePhase_no_global_root
#print axioms berryNorthForm_eq_frame
#print axioms berrySouthForm_eq_frame
#print axioms berryCarrierForm_overlap
#print axioms berryEquator_parallel
#print axioms berryEquator_determinant_nonselection
#print axioms berryCarrierFormCentralShift_overlap
#print axioms berryCarrierFormCentralShift_trace
#print axioms berryEquatorCentralShiftHolonomy_det
#print axioms berryEquatorCentralShift_det_switch
#print axioms Albert.berryHalfTurn_jordan
#print axioms Albert.berryHalfTurn_transitionProjector
#print axioms berryHalfTurn_tangentArea
#print axioms berryHalfTurn_centralShift_oneForm
#print axioms berryHalfTurnCarrierSpin_unitary
#print axioms berryHalfTurnCarrierSpin_intertwines
#print axioms berryHalfTurn_determinant_holonomy
#print axioms berryCentralShift_curvature
#print axioms berryCentralShiftTraceProfile_eq
#print axioms berryCentralShiftTraceProfile_even_iff
#print axioms berryCentralShift_determinant_eq_hemisphere_flux
#print axioms berryCentralShift_symmetric_det
#print axioms berryCentralShift_counterexample
#print axioms berryInformationLink_central_twist
#print axioms berryInformationLink_positive_scale
#print axioms berryEquatorPropagator_parallel
#print axioms berryInformationLink_det_nonselection
#print axioms berryEquatorPropagator_can_be_identity
#print axioms berryProjectedReference_halfTurn
#print axioms berryProjectedReference_equator
#print axioms berryEquator_sparse_rms
#print axioms berryEquator_uniform_rms
#print axioms berryEquator_rms_lower_bound
#print axioms berryCarrierForm_sphericalPotential
#print axioms berrySphericalPotential_hasDerivAt
#print axioms berryCurvatureProfile_integral
#print axioms berryYangMillsEnergy_formula
#print axioms berryYangMills_sparse_unique_minimizer
#print axioms berryYangMills_uniform_energy
#print axioms berryYangMills_global_obstruction_to_uniform_curvature
#print axioms berryDiagonal_energy_lower_bound
#print axioms berryIntegerProfile_energy_lower_bound
#print axioms berryInteger_winding_square_minimizer
#print axioms berryGlobal_energy_from_loop_bound
#print axioms berryCentral_midpoint_branch_bound
#print axioms berryCentral_midpoint_branch_sharp
#print axioms berryCentral_energy_from_branch_bound
#print axioms berryMeridian_vector_flux_bound
#print axioms berryCurvature_segment_length_bound
#print axioms berryFrobenius_unitary_conjugation
#print axioms berrySparseCurvatureMatrix_norm_sq
#print axioms berrySparseCurvatureMatrix_conjugate_energy
#print axioms berrySparseCurvatureMatrix_conjugate_flux
#print axioms berryMatrix_holonomy_length_bound
#print axioms berryMatrix_energy_from_holonomy
#print axioms berryCentral_energy_from_segment_bounds
#print axioms berryMatrix_central_energy_from_segments
#print axioms berryLocal_holonomy_variation_deriv
#print axioms berryPole_longitude_form_eq_zero
#print axioms berryPole_meridian_x_deriv
#print axioms berryPole_meridian_x_no_continuous_derivative
#print axioms berryLocal_lune_derivative_and_endpoint
#print axioms berryTheta_integral_substitution
#print axioms berryRoundArea_univ
#print axioms berryRoundArea_cone
#print axioms berryPolarArea_total
#print axioms berryRoundArea_constant
#print axioms berryRoundArea_sparse_energy
#print axioms berrySphericalMap_hasFDerivAt
#print axioms berrySphericalDerivative_det
#print axioms berrySphericalMap_injOn
#print axioms berrySphericalMap_image_ae_univ
#print axioms berryRoundArea_y_zero
#print axioms berrySphericalUnit_ae_surjective
#print axioms berrySphericalUnit_injOn
#print axioms berrySphereChart_ae_univ
#print axioms berryRoundArea_integral_chart
#print axioms berrySphericalCone_image
#print axioms berrySphericalSplit_measurePreserving
#print axioms berryRoundArea_angular_image_cone
#print axioms berrySpherical_radial_lintegral
#print axioms berrySphericalCone_lintegral
#print axioms berryRoundArea_angular_image
#print axioms berryRoundArea_eq_map_angular
#print axioms berryRoundArea_integral_angular
#print axioms berrySphericalUnit_longitude_periodic
#print axioms berrySphericalUnit_eq_berryTheta_sphere
#print axioms berryRoundArea_integral_polar
#print axioms berryRoundArea_central_energy_strict_of_polar_data
#print axioms berryCentralSphereDensity_continuous
#print axioms berryCentralLatitude_point
#print axioms berryCentralSphereDensity_eq_north
#print axioms berryCentralSphereDensity_eq_south
#print axioms berryCentralSphereDensity_integral
#print axioms berryCentralSphereDensity_integral_approaches_bound
#print axioms berryFrobenius_norm_sq_trace_finite
#print axioms berryFrobenius_isometric_lift
#print axioms berryFrobenius_compress_eq_project
#print axioms berryCarrierProjector_entry_continuous
#print axioms berryCarrierProjector_polar
#print axioms berryAmbientDensity_continuous
#print axioms berryAmbientDensity_polar
#print axioms berryAmbientDensity_integral_polar
#print axioms berryCentralAmbientMatrix_compress
#print axioms berryCentralAmbientDensity_polar
#print axioms berryCentralAmbientDensity_integral
#print axioms berryPolar_alternating_dual
#print axioms berryAmbientDual_polar
#print axioms berryAmbientDual_entry_continuous
#print axioms berryAmbientAreaForm_alternating
#print axioms berryAmbientAreaForm_polar
#print axioms berryAmbientDual_areaForm_polar
#print axioms berryAmbientAreaForm_entry_continuous
#print axioms berryCentralAmbientMatrix_entry_continuous
#print axioms berryCentralAmbientAreaForm_integral
#print axioms berryCentralAmbientAreaForm_approaches_bound
#print axioms berryAmbientTwoForm_integral_polar
#print axioms berryPolarAmbientCurvature_entry_continuous
#print axioms berryPolarAmbientCurvature_continuous
#print axioms berryAmbientTwoForm_central_energy_strict
#print axioms berryAmbientTwoForm_central_energy_strict_of_curvature
#print axioms berrySpherical_euclidean_volume_change_on_domain
#print axioms berrySpherical_euclidean_volume_change
#print axioms berryTheta_north_signed_meridian
#print axioms berryTheta_sin_abs_not_differentiable
#print axioms berryTheta_sin_no_differentiable_north_extension
#print axioms berryTheta_sphere_meridian_deriv
#print axioms berryTheta_sphere_longitude_deriv
#print axioms berryTheta_unit_frame
#print axioms berryTheta_coordinate_area
#print axioms berryTheta_longitude_poles
#print axioms berryTheta_pullback_exterior_deriv
#print axioms berryTheta_pullback_matrix_curvature
#print axioms berryTheta_lune_derivative_and_endpoint
#print axioms berryTheta_local_connection_variation
#print axioms berryTheta_constructed_transport_curvature_variation
#print axioms berryTheta_energy_from_nontrivial_det_loop
#print axioms berryTheta_central_energy_strict_from_local_transport
#print axioms berryTheta_central_energy_strict_from_regular_transport
#print axioms berryTheta_central_energy_strict_from_regular_coefficients
#print axioms berryMatrix_lune_derivative_and_endpoint
#print axioms berryMatrix_lune_local_connection_variation
#print axioms berryLocal_holonomy_variation_integral
#print axioms berryLocal_flux_from_seam
#print axioms berryLocal_seam_integral_eq_phase_change
#print axioms berryMatrix_curvature_trace
#print axioms berryMatrix_trace_gauge_jump
#print axioms berryMatrix_det_differentiable
#print axioms berryMatrix_det_deriv_identity
#print axioms berryMatrix_unitary_det_deriv
#print axioms berryMatrix_unitary_log_trace
#print axioms berryMatrix_unitary_log_trace_on_interval
#print axioms berryMatrix_trace_gauge_phase
#print axioms berryMatrix_unitary_det_phase
#print axioms berryMatrix_unitary_det_phase_on_interval
#print axioms berryMatrix_curvature_flux_from_seam
#print axioms berryLocal_ode_glue
#print axioms berryLocal_transport_exists
#print axioms berryLocal_transport_preserves_unitary_within
#print axioms berryLocal_transport_unique_within
#print axioms berryLocal_transport_preserves_unitary
#print axioms berryLocal_transport_unitary_between
#print axioms berryLocal_transport_unique
#print axioms berryLocal_gauge_transport_deriv
#print axioms berryMatrix_transport_seam_of_equal_coefficients
#print axioms berryMatrix_adjoint_transport_deriv
#print axioms berryMatrix_transport_exists_local_from_unitary
#print axioms berryMatrix_transport_exists_local
#print axioms berryMatrix_transport_exists_on_interval
#print axioms berryMatrix_transport_exists
#print axioms berryMatrix_transport_family_exists
#print axioms berryFrobenius_unitary_right_mul
#print axioms berryMatrix_transport_duhamel
#print axioms berryMatrix_transport_stability
#print axioms berryMatrix_transport_family_continuous
#print axioms berryMatrix_transport_continuous_family_exists
#print axioms berryMatrix_transport_variation_solution
#print axioms berryMatrix_transport_parameter_deriv
#print axioms berryMatrix_transport_parameter_variation
#print axioms berryMatrix_constructed_transport_curvature_variation
#print axioms berryMatrix_transport_endpoint_deriv_continuous
#print axioms berryMatrix_regular_connection_bounds
#print axioms berryMatrix_regular_connection_central_energy_strict
#print axioms berryMatrix_regular_connection_bounds_of_clutching
#print axioms berryMatrix_winding_eq_of_seam_gauge_transport
#print axioms berryMatrix_winding_eq_of_regular_seam_gauge
#print axioms berryMatrix_seam_winding_eq_clutching
#print axioms berryMatrix_curvature_flux_eq_clutching_winding
#print axioms berryMatrix_regular_connection_bounds_of_seam_gauge
#print axioms berryMatrix_transport_unitary
#print axioms berryMatrix_transport_concat
#print axioms berryMatrix_transport_gauge_change
#print axioms berryMatrix_transport_two_charts
#print axioms berryMatrix_local_connection_variation
#print axioms berryMatrix_local_connection_length_bound
#print axioms unitaryLoop_nullhomotopic_of_in_ball
#print axioms basedLoop_homotopic_of_periodic_family
#print axioms basedLoop_nullhomotopic_of_periodic_family
#print axioms unitaryLoop_nontrivial_meets_spectral_cut
#print axioms unitaryMatrixLoop_nontrivial_det_meets_spectral_cut
#print axioms unitaryMatrixLoop_nontrivial_det_has_antipode
#print axioms unitaryComplexLoopWinding_eq_phase_change
#print axioms unitaryComplexLoopWinding_eq_of_homotopic
#print axioms unitaryComplexLoopWinding_eq_of_seam_family
#print axioms unitaryComplexLoop_winding_eq_iff_homotopic
#print axioms unitaryComplexLoop_mul_nullhomotopic
#print axioms simplyConnectedSpace_product
#print axioms unitaryComplexLoop_nullhomotopic_of_extension
#print axioms unitaryComplexLoop_exists_phase_lift
#print axioms unitaryComplexLoop_winding_eq_zero_iff
#print axioms unitaryMatrixDetLoopWinding_eq_phase_change
#print axioms unitaryMatrixDetLoopWinding_eq_of_periodic_family
#print axioms unitaryMatrixDetLoopWinding_eq_of_seam_family
#print axioms unitaryMatrixDetLoop_exists_phase_lift
#print axioms unitaryMatrixLoop_nontrivial_det_of_winding
#print axioms unitaryMatrixLoop_nonzero_winding_requires_seam
#print axioms unitaryMatrixDetLoop_homotopic_of_null_factor
#print axioms blochTransitionUnitaryLoop_phase
#print axioms blochTransitionUnitaryLoop_winding
#print axioms berryMatrix_nontrivial_det_of_bloch_transition
#print axioms berryMatrix_nontrivial_det_of_bloch_with_null_factor
#print axioms berryMatrix_nontrivial_det_of_bloch_disk_gauges
#print axioms berryMatrix_detLoop_homotopic_of_two_disk_gauges
#print axioms berryMatrix_detWinding_of_normalized_transport
#print axioms berryMatrix_detWinding_of_left_normalized_transport
#print axioms berryMatrix_lune_path_of_transport_factorization
#print axioms berryCarrierTransitionLoop_determinant
#print axioms berryCarrierTransitionLoop_winding
#print axioms BerryBundle.core
#print axioms BerryBundle.frames_overlap
#print axioms BerryBundle.northFrame_normSq_sum
#print axioms BerryBundle.southFrame_normSq_sum
#print axioms BerryBundle.no_nonzero_section
#print axioms BerryBundle.carrier_transition_matches_matrix
#print axioms BerryBundle.carrier_clockwise_gauge
#print axioms BerryBundle.realizationHomeomorph
#print axioms BerryBundle.fiberRealizationEquiv
#print axioms BerryBundle.eigenvector_normSq_sum
#print axioms BerryBundle.polarCutFrame_smooth
#print axioms BerryBundle.polarCutFrame_longitude_shift
#print axioms BerryBundle.polarBundleFrame_continuous
#print axioms BerryBundle.polarBundleFrame_seam
#print axioms BerryBundle.polarCarrier_coordinate_seam
#print axioms BerryBundle.polarCarrierCoordinateSeamLoop_winding
#print axioms BerryBundle.polarCarrier_transport_nontrivial_det
#print axioms BerryBundle.polarCarrierCoordinateGauge_deriv
#print axioms BerryBundle.polarCarrier_winding_of_angular_connection
#print axioms BerryBundle.polarCarrier_central_energy_strict_from_compatible_coefficients
#print axioms BerryBundle.polarCutFrame_theta_deriv
#print axioms BerryBundle.polarProjectedConnection_theta
#print axioms BerryBundle.polarProjectedConnection_phi
#print axioms BerryBundle.polarProjectedMeridian_sparse
#print axioms BerryBundle.polarCarrierFrame_seam
#print axioms BerryBundle.polarCarrierFrame_compressed_seam
#print axioms BerryBundle.polarCarrierFrame_compressed_skew
#print axioms BerryBundle.polarCarrierFrame_orthonormal
#print axioms BerryBundle.polarCarrierFrame_compressed_surjective_skew
#print axioms BerryBundle.polarCarrierFrame_lift_seam
#print axioms BerryBundle.polarCarrierFrame_longitude_shift
#print axioms BerryBundle.polarCarrierFrame_lift_longitude_shift
#print axioms BerryBundle.polarCarrierFrame_smooth
#print axioms BerryBundle.polarCarrierFrame_entry_smooth
#print axioms BerryBundle.polarCarrierFrame_lift_entry_smooth
#print axioms BerryBundle.polarCarrierFrame_lift_periodic
#print axioms BerryBundle.polarCarrierFrame_smooth_skew_lift
#print axioms BerryBundle.polarCarrierFrame_theta_deriv
#print axioms BerryBundle.polarCarrierFrame_phi_deriv
#print axioms BerryBundle.polarCarrierFrame_projected_coefficients
#print axioms BerryBundle.polarCarrierFrame_perturbed_skew
#print axioms berryProjected_curvature_algebra
#print axioms berryProjected_normal_algebra
#print axioms berryCarrierProjector_affine
#print axioms berryCarrierProjectorDifferential_polar
#print axioms berryMatrix_deriv_mul
#print axioms berryMatrix_deriv_adjoint
#print axioms berryMatrix_deriv_orthonormal
#print axioms berryPolarCarrier_deriv_orthonormal
#print axioms berryPolarCarrier_mixed_deriv
#print axioms berryProjected_curvature_of_jets
#print axioms berryPolarCarrier_projected_curvature
#print axioms berryPolarCarrier_ambient_curvature
#print axioms berryProjectedAmbientForm_alternating
#print axioms berryPolarCarrier_global_form_curvature
#print axioms berryProjectedSphereForm_alternating
#print axioms berryProjectedSphereForm_entry_continuous
#print axioms berryProjectedSphereForm_polar_curvature
#print axioms berryProjectedSphereForm_central_energy_strict
#print axioms berryProjectedSphereForm_transport_and_central_bound
#print axioms berryMatrix_smooth_mul
#print axioms berryMatrix_smooth_adjoint
#print axioms berryPolarCarrier_derivatives_smooth
#print axioms berryProjectedPolar_coefficients_smooth
#print axioms berryProjectedPolar_regular
#print axioms berryAmbientSmooth_entries
#print axioms berryProjectedSmooth_transport_and_central_bound
#print axioms berrySmooth_extend_of_compact
#print axioms berrySmooth_glue_linear_observations
#print axioms berryLocalFrameLift_smoothOn
#print axioms berryLocalFrameLift_compress
#print axioms berryLocalFrameLift_skew
#print axioms berryLocalFrameLift_unitary_change
#print axioms berryProjected_local_lift
#print axioms berryCartesianSphere_compact
#print axioms berryAmbientSkewPart_smooth
#print axioms berryProjected_skewPart_coefficients
#print axioms berryProjectedSmooth_skew_lift_transport_and_bound
#print axioms berryProjectedSmooth_curvature_eq_of_coefficients
#print axioms berryProjectedSmooth_energy_eq_of_coefficients
#print axioms berryProjected_neighborhood_lift_transport_and_bound
#print axioms berryProjected_local_lift_transport_and_bound
#print axioms berryProjected_compatible_local_transport_and_bound
#print axioms berryCartesianSpinor_smooth
#print axioms berryCartesianCarrierFrame_smooth
#print axioms berryCartesianCarrierFrame_projector_on_sphere
#print axioms berryCartesianCarrierFrame_overlap
#print axioms berryCartesianCarrierFrame_polar_change
#print axioms berryCartesianFrame_transport_and_bound
#print axioms berryStereographicCoordinates_smooth
#print axioms berryStereographicInverse_coordinates
#print axioms berryStereographicCoordinates_inverse
#print axioms berryCartesian_tangent_curve
#print axioms berryStereographicInverse_fderiv_tangent
#print axioms berryStereographicInverse_fderiv_coordinates
#print axioms berryStereographicCoordinates_fderiv_inverse
#print axioms berryStereographicReference_overlap
#print axioms BerryStereographicConnection.ambient_realization
#print axioms berryStereographicProjectedCoefficient_energy_unique
#print axioms BerryStereographicConnection.parallel_iff
#print axioms BerryStereographicConnection.curvature_eq_projected
#print axioms BerryStereographicConnection.polarDensity_eq_projected
#print axioms BerryStereographicConnection.energy_eq_projected
#print axioms BerryStereographicConnection.polarMeridian_eq_projected
#print axioms BerryStereographicConnection.transport_and_central_bound
#print axioms berryMeridian_pole_frames
#print axioms berryMeridian_loop_product
#print axioms BerryStereographicConnection.central_energy_strict
#print axioms BerryStereographicConnection.ofAmbient_coefficient
#print axioms berryMeridianRoundRotation_area
#print axioms berryRotatedCentralPotential_energy
#print axioms berryRotatedCentralPotential_holonomy
#print axioms berryCentralMeridian_energy_infimum
#print axioms berryBlochIsManifold
#print axioms BerryBundle.realCarrierSmooth
#print axioms BerryBundle.realCarrier_transition
#print axioms berryBundledCovariantDerivative_local_smooth
#print axioms BerryBundledCovariantDerivative.chartCoefficient_apply
#print axioms BerryBundledCovariantDerivative.chartCoefficient_smooth
#print axioms BerryBundledCovariantDerivative.local_formula
#print axioms BerryBundledCovariantDerivative.chart_formula
#print axioms BerryBundledCovariantDerivative.chartCoefficient_skew
#print axioms BerryBundledCovariantDerivative.chartCoefficient_overlap
#print axioms BerryBundledCovariantDerivative.toStereographic
#print axioms BerryBundledCovariantDerivative.chartCurvature_commutator
#print axioms BerryBundledCovariantDerivative.chartCurvature_eq
#print axioms BerryBundledCovariantDerivative.polarCurvatureDensity_overlap
#print axioms BerryBundledCovariantDerivative.energy_eq
#print axioms BerryBundledCovariantDerivative.energy_eq_roundArea
#print axioms berryBundledMeridian_tangent
#print axioms berryBundledMeridian_loop_product
#print axioms BerryBundledCovariantDerivative.meridianFrameAction_apply
#print axioms BerryBundledCovariantDerivative.parallelMeridian_iff
#print axioms BerryBundledCovariantDerivative.parallelMeridian_unitary
#print axioms BerryBundledCovariantDerivative.energy_strict_of_centralMeridianHolonomy
#print axioms berryProjectedBundledConnection_smooth
#print axioms berryProjectedBundledConnection_unitary
#print axioms BerryStereographicConnection.bundled_realization
#print axioms berryBundledCentralMeridian_energy_approaches_bound
#print axioms berryBundledCentralMeridian_energy_infimum
#print axioms berryStereographicPullback_tangent
#print axioms berryStereographicPullback_radial
#print axioms berryStereographic_transport_and_bound
#print axioms berryCentralAmbientPotential_smooth
#print axioms berryCentralAmbientPotential_skew
#print axioms berryCentralProjected_coefficients
#print axioms berryCentralProjected_curvature
#print axioms berryCentralProjected_energy
#print axioms berryCentralProjected_energy_strict
#print axioms berryCentralEquatorGauge_equation
#print axioms berryCentralEquator_frame_end
#print axioms berryCentralEquator_holonomy
#print axioms berryCentralProjected_holonomy_energy_approaches_bound
#print axioms BerryBundle.polarCarrierCoordinateGauge_logDeriv
#print axioms BerryBundle.polarCarrierFrame_perturbed_meridian_seam
#print axioms BerryBundle.polarCarrierFrame_perturbed_longitude_seam
#print axioms BerryBundle.polarAlternating_poles
#print axioms BerryBundle.albertCornerRealization
#print axioms BerryBundle.carrier_planarGauge
#print axioms BerryBundle.planarGauge_transport_deriv
#print axioms BerryBundle.northCentralCurvature_norm_sq
#print axioms BerryBundle.southCentralCurvature_norm_sq
#print axioms BerryBundle.centralCurvature_overlap
#print axioms BerryBundle.latitudeChartEnergy_eq_meridian
#print axioms BerryBundle.latitudeChartEnergy_approaches_bound
#print axioms berryCarrier_detWinding_of_normalized_transport
#print axioms berryCarrier_detWinding_of_left_normalized_transport
#print axioms berryCarrier_nontrivial_det_of_normalized_transport
#print axioms sphere_tangent_inner_sq_le
#print axioms sphere_antipodal_path_length
#print axioms sphere_antipodal_loop_length
#print axioms sphere_antipodal_loop_split_lengths
#print axioms sphere_frame_central_loop_split_bound
#print axioms sphere_frame_central_energy_bound
#print axioms berryMatrix_action_norm_le
#print axioms berryFrobenius_norm_sq_on_frame
#print axioms berryMatrix_nontrivial_det_antipodal_frame
#print axioms berryMatrix_left_trivialized_speed
#print axioms berryMatrix_nontrivial_det_loop_length
#print axioms berryMatrix_energy_from_nontrivial_det_loop
#print axioms berryMatrix_central_energy_from_nontrivial_det_loop
#print axioms berryMatrix_central_energy_strict_from_nontrivial_det_loop
#print axioms sphere_frame_central_energy_strict
#print axioms sphere_frame_split_square_bound_strict
#print axioms sphere_frame_segment_energy_strict
#print axioms berryIntegral_square_lt_interval
#print axioms berryMatrix_central_energy_from_local_connection
#print axioms berryMatrix_energy_from_lune_transport
#print axioms berryMatrix_central_energy_from_lune_transport
#print axioms berryMatrix_nonzero_winding_forces_coefficient_seam
#print axioms berryMatrix_flux_eq_seam_winding
#print axioms berryMatrix_curvature_flux_eq_seam_winding
#print axioms berryMatrix_curvature_flux_eq_gauge_winding
#print axioms berryMatrix_curvature_flux_eq_global_gauge_winding
#print axioms berryMatrix_curvature_flux_eq_interval_gauge_winding
#print axioms berryUniform_holonomy_energy_bound
#print axioms berryUnitInterval_flux_bound_strict
#print axioms berryDiagonal_hemisphere_energy_strict
#print axioms berryUniform_integer_branch_energy_strict
#print axioms berryUniform_holonomy_energy_strict
#print axioms berryUniform_holonomy_energy_approaches_bound
#print axioms berryUniform_smooth_holonomy_energy_approaches_bound
#print axioms berrySmoothCentralChart_data
#print axioms berrySmoothCentralCoefficient_sum
#print axioms berrySmoothCentralProfile_sum
#print axioms berrySmoothCentralChartForm_trace
#print axioms berrySmoothCentralCoefficient_equator
#print axioms berrySmoothCentralProfile_energy_approaches_bound
#print axioms berrySmoothCentralCoefficient_zero_neg
#print axioms BerryLuneSharpness.matCurvature_seam_norm_lt
#print axioms BerryLuneSharpness.matCurvature_seam_no_unitary_gauge
#print axioms BerryLuneSharpness.matLoop_winding
#print axioms BerryLuneSharpness.matTransport_mid
#print axioms BerryLuneSharpness.matEnergy_strict
#print axioms BerryLuneSharpness.matEnergy_approaches_bound
#print axioms berrySmoothEquator_path_deriv
#print axioms berrySmoothEquatorRate_eq
#print axioms berrySmoothEquator_parallel
#print axioms berrySmoothEquatorHolonomy_eq
#print axioms berrySmoothEquatorHolonomy_det
#print axioms berrySmoothEquatorCoefficient_eq
#print axioms berrySmoothEquatorTransport_deriv
#print axioms berrySmoothEquatorCoefficient_skew
#print axioms berrySmoothEquatorTransport_endpoint
#print axioms berrySmoothEquatorTransport_unique_endpoint
#print axioms berrySmoothEquatorTransition_deriv
#print axioms berrySmoothEquatorTransition_unitary
#print axioms berrySmoothEquatorTransition_gauge_equation
#print axioms berrySmoothEquatorTransition_loop
#print axioms berrySmoothEquatorSouthTransport_deriv
#print axioms berrySmoothEquatorSouthTransport_endpoint
#print axioms berrySmoothEquatorSouthTransport_unique_endpoint
#print axioms berrySmoothChartDeformation_smooth
#print axioms berrySmoothChartForm_north_smooth
#print axioms berrySmoothChartForm_south_smooth
#print axioms berrySmoothChartForm_overlap
#print axioms berrySmoothChartForm_north
#print axioms berrySmoothChartForm_south
#print axioms berrySmoothChartForm_north_deriv
#print axioms berrySmoothChartForm_south_deriv
#print axioms blochEquatorLoop_not_nullhomotopic
#print axioms blochPhase_cannot_extend_to_plane
#print axioms blochDisk_simplyConnected
#print axioms blochDiskBoundaryPath_phase
#print axioms blochPhase_cannot_extend_to_disk
#print axioms blochCirclePhase_cannot_extend_to_disk
#print axioms bloch_no_gauge_trivialization
#print axioms bloch_no_global_nonzero_eigenvector
#print axioms bloch_global_eigenvector_has_zero
#print axioms blochSpinorCoordinates_sphere
#print axioms blochSpinor_eigen
#print axioms blochSpinor_projector
#print axioms compactSpace_spinorSphere
#print axioms continuous_blochHopf
#print axioms blochHopf_surjective
#print axioms blochHopf_eq_iff_phase
#print axioms spinorPhaseQuotientToBloch_bijective
#print axioms spinorPhaseQuotientEquiv
#print axioms spinorPhaseQuotientHomeomorph
#print axioms blochHopf_no_continuous_section

end CHO
