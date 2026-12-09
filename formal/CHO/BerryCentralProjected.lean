module

public import CHO.BerryProjectedRegularity

@[expose] public section

noncomputable section
open scoped Matrix Matrix.Norms.Frobenius
namespace CHO

local instance (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _
          Matrix.frobeniusNormedAddCommGroup)))

/-- The diagonal ambient endomorphism underlying the central deformation. -/
def berryCentralDeformationMatrix (a : ℝ) :
    Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  Matrix.diagonal fun i =>
    ((berrySmoothCentralCoefficient a (match i with
      | Sum.inl _ => 0
      | Sum.inr k => k.succ) : ℝ) : ℂ) * Complex.I

/-- The corresponding endomorphism in the carrier frame. -/
def berryCentralDeformationCarrier (a : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => (berrySmoothCentralCoefficient a i : ℂ) * Complex.I

theorem berryCentralDeformationMatrix_skew (a : ℝ) :
    (berryCentralDeformationMatrix a)ᴴ = -berryCentralDeformationMatrix a := by
  ext i j
  by_cases h : i = j
  · subst j
    simp [berryCentralDeformationMatrix, Matrix.conjTranspose_apply]
  · simp [berryCentralDeformationMatrix, Matrix.conjTranspose_apply, h, Ne.symm h]

theorem berryCentralDeformationMatrix_compress (a θ φ : ℝ) :
    (BerryBundle.polarCarrierFrame θ φ)ᴴ * berryCentralDeformationMatrix a *
        BerryBundle.polarCarrierFrame θ φ = berryCentralDeformationCarrier a := by
  let U := BerryBundle.polarCarrierFrame θ φ
  let S := berryCentralDeformationCarrier a
  have hmul : berryCentralDeformationMatrix a * U = U * S := by
    ext i j
    cases i with
    | inl k =>
      by_cases hj : j = 0
      · subst j
        simp [berryCentralDeformationMatrix, berryCentralDeformationCarrier,
          U, S, BerryBundle.polarCarrierFrame, Matrix.diagonal_mul, Matrix.mul_diagonal,
          mul_comm]
      · simp [berryCentralDeformationMatrix, berryCentralDeformationCarrier,
          U, S, BerryBundle.polarCarrierFrame, Matrix.diagonal_mul, Matrix.mul_diagonal, hj]
    | inr k =>
      by_cases hj : j = k.succ
      · subst j
        simp [berryCentralDeformationMatrix, berryCentralDeformationCarrier,
          U, S, BerryBundle.polarCarrierFrame, Matrix.diagonal_mul, Matrix.mul_diagonal]
      · simp [berryCentralDeformationMatrix, berryCentralDeformationCarrier,
          U, S, BerryBundle.polarCarrierFrame, Matrix.diagonal_mul, Matrix.mul_diagonal, hj]
  calc
    Uᴴ * berryCentralDeformationMatrix a * U =
        Uᴴ * (berryCentralDeformationMatrix a * U) := by rw [Matrix.mul_assoc]
    _ = Uᴴ * (U * S) := by rw [hmul]
    _ = S := by rw [← Matrix.mul_assoc, BerryBundle.polarCarrierFrame_orthonormal]; simp

def berryCentralCoordinate (a : ℝ) (k : Fin 2) :
    (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  (show (ℝ × ℝ × ℝ) →ₗ[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ from
    { toFun := fun v => (if k = 0 then v.1 else v.2.1) • berryCentralDeformationMatrix a
      map_add' := by intro x y; split <;> simp [add_smul]
      map_smul' := by intro c x; split <;> simp [smul_smul] }).toContinuousLinearMap

/-- A globally defined ambient one-form whose projection deforms the
Berry-plus-trivial connection by the smooth central chart potential. -/
def berryCentralAmbientPotential (a : ℝ) (p : ℝ × ℝ × ℝ) :
    (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  (Real.sqrt (1 + a ^ 4) + Real.sqrt (p.2.2 ^ 2 + a ^ 4))⁻¹ •
    ((-p.2.1) • berryCentralCoordinate a 0 + p.1 • berryCentralCoordinate a 1)

theorem berryCentralAmbientPotential_apply (a : ℝ) (p v : ℝ × ℝ × ℝ) :
    berryCentralAmbientPotential a p v =
      (berryAzimuth p.1 p.2.1 v.1 v.2.1 /
        (Real.sqrt (1 + a ^ 4) + Real.sqrt (p.2.2 ^ 2 + a ^ 4))) •
          berryCentralDeformationMatrix a := by
  simp [berryCentralAmbientPotential, berryCentralCoordinate, berryAzimuth,
    smul_smul, div_eq_mul_inv]
  rw [← neg_smul, ← add_smul]
  congr 1
  ring

theorem berryCentralAmbientPotential_smooth (a : ℝ) (ha : 0 < a) :
    ContDiff ℝ ⊤ (berryCentralAmbientPotential a) := by
  have hp (p : ℝ × ℝ × ℝ) : 0 < p.2.2 ^ 2 + a ^ 4 := by positivity
  have hpoly : ContDiff ℝ ⊤ (fun p : ℝ × ℝ × ℝ => p.2.2 ^ 2 + a ^ 4) := by
    fun_prop
  have hroot := hpoly.sqrt (fun p => ne_of_gt (hp p))
  have hden : ContDiff ℝ ⊤
      (fun p : ℝ × ℝ × ℝ =>
        (Real.sqrt (1 + a ^ 4) + Real.sqrt (p.2.2 ^ 2 + a ^ 4))⁻¹) :=
    (contDiff_const.add hroot).inv (fun p => by positivity)
  have hcoeff : ContDiff ℝ ⊤
      (fun p : ℝ × ℝ × ℝ =>
        (-p.2.1) • berryCentralCoordinate a 0 + p.1 • berryCentralCoordinate a 1) := by
    fun_prop
  exact hden.smul hcoeff

theorem berryCentralAmbientPotential_skew (a : ℝ) (p v : ℝ × ℝ × ℝ) :
    (berryCentralAmbientPotential a p v)ᴴ = -berryCentralAmbientPotential a p v := by
  rw [berryCentralAmbientPotential_apply, Matrix.conjTranspose_smul,
    berryCentralDeformationMatrix_skew]
  simp

/-- The deformation has no meridian component in polar coordinates. -/
theorem berryCentralAmbientPotential_meridian (a θ φ : ℝ) :
    berryCentralAmbientPotential a (berryTheta_sphere θ φ) (berryTheta_meridian θ φ) = 0 := by
  rw [berryCentralAmbientPotential_apply]
  have h : berryAzimuth (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1
      (berryTheta_meridian θ φ).1 (berryTheta_meridian θ φ).2.1 = 0 := by
    simp only [berryAzimuth, berryTheta_sphere, berryTheta_meridian]
    ring
  rw [h]
  simp

/-- The longitude component is the smooth primitive used in the
central profile construction, even at the poles. -/
theorem berryCentralAmbientPotential_longitude (a θ φ : ℝ) (ha : 0 < a) :
    berryCentralAmbientPotential a (berryTheta_sphere θ φ) (berryTheta_longitude θ φ) =
      berrySmoothCorrection a (Real.cos θ) • berryCentralDeformationMatrix a := by
  rw [berryCentralAmbientPotential_apply, berrySmoothCorrection_ratio a (Real.cos θ) ha]
  have h : berryAzimuth (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1
      (berryTheta_longitude θ φ).1 (berryTheta_longitude θ φ).2.1 =
        1 - Real.cos θ ^ 2 := by
    simp only [berryAzimuth, berryTheta_sphere, berryTheta_longitude]
    nlinarith [Real.sin_sq_add_cos_sq φ, Real.sin_sq_add_cos_sq θ]
  simp only [berryTheta_sphere] at h ⊢
  rw [h]

/-- Polar coefficients of the projected smooth ambient family. -/
theorem berryCentralProjected_coefficients (a θ φ : ℝ) (ha : 0 < a) :
    berryProjectedPolarMeridian (berryCentralAmbientPotential a) φ θ =
        (-(φ * Real.sin θ) : ℝ) • berrySparseCurvatureMatrix (n := 431) ∧
      berryProjectedPolarLongitude (berryCentralAmbientPotential a) φ θ =
        berrySmoothCorrection a (Real.cos θ) • berryCentralDeformationCarrier a := by
  constructor
  · simp only [berryProjectedPolarMeridian, berryCentralAmbientPotential_meridian,
      Matrix.zero_mul, add_zero]
    exact (BerryBundle.polarCarrierFrame_projected_coefficients θ φ).1
  · simp only [berryProjectedPolarLongitude, berryCentralAmbientPotential_longitude a θ φ ha,
      Matrix.mul_add, Matrix.smul_mul, Matrix.mul_smul]
    rw [← Matrix.mul_assoc, (BerryBundle.polarCarrierFrame_projected_coefficients θ φ).2,
      berryCentralDeformationMatrix_compress]
    simp

theorem berryCentralProjected_profile (a u : ℝ) :
    berrySparseCurvatureMatrix (n := 431) +
        (u / Real.sqrt (u ^ 2 + a ^ 4)) • berryCentralDeformationCarrier a =
      BerryBundle.centralCurvatureMatrix a u := by
  ext i j
  by_cases h : i = j
  · subst j
    by_cases hi : i = 0 <;>
      simp [berrySparseCurvatureMatrix, berryCentralDeformationCarrier,
        BerryBundle.centralCurvatureMatrix, berrySmoothCentralProfile, berrySparseWeight, hi] <;>
      ring
  · simp [berrySparseCurvatureMatrix, berryCentralDeformationCarrier,
      BerryBundle.centralCurvatureMatrix, h]

/-- Away from the poles the actual curvature of the smooth projected
connection is the central profile, not merely a separately supplied form. -/
theorem berryCentralProjected_curvature (a θ φ : ℝ) (ha : 0 < a)
    (hs : Real.sin θ ≠ 0) :
    berryPolarAmbientCurvature
      (berryProjectedSphereForm (berryCentralAmbientPotential a)
        (fderiv ℝ (berryCentralAmbientPotential a))) φ θ =
      BerryBundle.centralCurvatureMatrix a (Real.cos θ) := by
  let A := berryCentralAmbientPotential a
  let D := berryCentralDeformationCarrier a
  let S : Matrix (Fin 432) (Fin 432) ℂ := berrySparseCurvatureMatrix (n := 431)
  let q := Real.cos θ / Real.sqrt (Real.cos θ ^ 2 + a ^ 4)
  have hderiv : HasFDerivAt A (fderiv ℝ A (berryTheta_sphere θ φ))
      (berryTheta_sphere θ φ) :=
    ((berryCentralAmbientPotential_smooth a ha).differentiable (by simp) _).hasFDerivAt
  obtain ⟨da, db, hda, hdb, hcurv⟩ :=
    berryProjectedSphereForm_polar_curvature A (fderiv ℝ A) θ φ hderiv
      (berryCentralAmbientPotential_skew a (berryTheta_sphere θ φ))
  change HasDerivAt (berryProjectedPolarLongitude A φ) da θ at hda
  change HasDerivAt (fun t => berryProjectedPolarMeridian A t θ) db φ at hdb
  change da - db + berryProjectedPolarMeridian A φ θ * berryProjectedPolarLongitude A φ θ -
    berryProjectedPolarLongitude A φ θ * berryProjectedPolarMeridian A φ θ = _ at hcurv
  have hda' : HasDerivAt (berryProjectedPolarLongitude A φ)
      ((Real.sin θ * q) • D) θ := by
    have h := ((berrySmoothCorrection_deriv a (Real.cos θ) ha).comp θ
      (Real.hasDerivAt_cos θ)).smul_const D
    convert h using 1
    · funext t
      exact (berryCentralProjected_coefficients a t φ ha).2
    · dsimp [q]
      congr 1
      ring
  have hdb' : HasDerivAt (fun t => berryProjectedPolarMeridian A t θ)
      ((-Real.sin θ) • S) φ := by
    have h := (((hasDerivAt_id φ).mul_const (Real.sin θ)).neg).smul_const S
    convert h using 1
    · funext t
      exact (berryCentralProjected_coefficients a θ t ha).1
    · simp
  have hcomm : S * D = D * S := by
    simp only [S, D, berrySparseCurvatureMatrix, berryCentralDeformationCarrier,
      Matrix.diagonal_mul_diagonal]
    congr 1
    funext i
    exact mul_comm _ _
  rw [hda.unique hda', hdb.unique hdb',
    (berryCentralProjected_coefficients a θ φ ha).1,
    (berryCentralProjected_coefficients a θ φ ha).2] at hcurv
  have hcalc :
      (Real.sin θ * q) • D - (-Real.sin θ) • S +
          ((-(φ * Real.sin θ) : ℝ) • S) *
            (berrySmoothCorrection a (Real.cos θ) • D) -
          (berrySmoothCorrection a (Real.cos θ) • D) *
            ((-(φ * Real.sin θ) : ℝ) • S) =
        Real.sin θ • (S + q • D) := by
    rw [Matrix.smul_mul, Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_smul, hcomm]
    simp only [smul_smul, smul_add]
    module
  rw [hcalc] at hcurv
  have hc : S + q • D =
      berryPolarAmbientCurvature (berryProjectedSphereForm A (fderiv ℝ A)) φ θ := by
    exact smul_right_injective _ hs hcurv
  rw [← hc]
  exact berryCentralProjected_profile a (Real.cos θ)

/-- The projected connection has the same global energy as the central
profile, including all 432 carrier lines. -/
theorem berryCentralProjected_energy (a : ℝ) (ha : 0 < a) :
    (∫ v, berryAmbientDensity
      (berryAmbientDual (berryProjectedSphereForm (berryCentralAmbientPotential a)
        (fderiv ℝ (berryCentralAmbientPotential a)))) v ∂berryRoundArea) =
      ∫ v, berryCentralSphereDensity a v ∂berryRoundArea := by
  apply MeasureTheory.integral_congr_ae
  filter_upwards [berrySphericalUnit_ae_surjective] with v hv
  obtain ⟨θ, hθ, φ, _, rfl⟩ := hv
  have hs : Real.sin θ ≠ 0 := ne_of_gt (Real.sin_pos_of_pos_of_lt_pi hθ.1 hθ.2)
  rw [berryAmbientDensity_polar]
  change ‖berryPolarAmbientCurvature _ φ θ‖ ^ 2 = _
  rw [berryCentralProjected_curvature a θ φ ha hs,
    BerryBundle.centralCurvatureMatrix_norm_sq]
  simp [berryCentralSphereDensity, berrySphericalUnit, berrySphericalUnitVector,
    berrySphericalMap]

/-- Every member of the central projected family has strictly more than
the threshold energy. -/
theorem berryCentralProjected_energy_strict (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    Real.pi + Real.pi * (431 / 432) <
      ∫ v, berryAmbientDensity
        (berryAmbientDual (berryProjectedSphereForm (berryCentralAmbientPotential a)
          (fderiv ℝ (berryCentralAmbientPotential a)))) v ∂berryRoundArea := by
  have h := berryUniform_holonomy_energy_strict (berrySmoothCentralProfile a)
    (fun i => (berrySmoothCentralChart_data a ha ha1 i).1.continuous)
    (fun i => (berrySmoothCentralChart_data a ha ha1 i).2.2.2.1)
    (by
      intro i
      rw [berrySmoothCentralProfile_north_integral a ha ha1 i]
      congr 1
      ring)
  rw [berryCentralProjected_energy a ha, berryCentralSphereDensity_integral a ha ha1,
    BerryBundle.meridianChartEnergy_eq_profile a ha ha1]
  exact h

/-- Smooth projected connections have curvature energies arbitrarily close
to the central threshold. This statement does not assert their midpoint
condition in the polar frame. -/
theorem berryCentralProjected_energy_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ a : ℝ, 0 < a ∧ a < 1 ∧
      (∫ v, berryAmbientDensity
        (berryAmbientDual (berryProjectedSphereForm (berryCentralAmbientPotential a)
          (fderiv ℝ (berryCentralAmbientPotential a)))) v ∂berryRoundArea) <
            Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨a, ha, ha1, he⟩ := berryCentralSphereDensity_integral_approaches_bound ε hε
  exact ⟨a, ha, ha1, (berryCentralProjected_energy a ha).symm ▸ he⟩

/-- On the clockwise equator the actual cut-frame coefficient is constant. -/
def berryCentralEquatorCutCoefficient (a : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  -(berrySmoothCorrection a 0 • berryCentralDeformationCarrier a)

theorem berryCentralEquatorCutCoefficient_eq (a t : ℝ) (ha : 0 < a) :
    -berryProjectedPolarLongitude (berryCentralAmbientPotential a) (-t) (Real.pi / 2) =
      berryCentralEquatorCutCoefficient a := by
  rw [(berryCentralProjected_coefficients a (Real.pi / 2) (-t) ha).2]
  simp [berryCentralEquatorCutCoefficient]

/-- Change from the cut frame to the single-valued north frame on the
clockwise equator. -/
def berryCentralEquatorGauge (t : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => if i = 0 then (Circle.exp (t / 2) : ℂ) else 1

def berryCentralEquatorGaugeDeriv (t : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i =>
    if i = 0 then (Circle.exp (t / 2) : ℂ) * (Complex.I / 2) else 0

theorem berryCentralEquatorGauge_deriv (t : ℝ) :
    HasDerivAt berryCentralEquatorGauge (berryCentralEquatorGaugeDeriv t) t := by
  let D : (Fin 432 → ℂ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    (Matrix.diagonalLinearMap (Fin 432) ℂ ℂ).toContinuousLinearMap.restrictScalars ℝ
  have hf : HasDerivAt (fun v (i : Fin 432) =>
      if i = 0 then (Circle.exp (v / 2) : ℂ) else 1)
      (fun i => if i = 0 then (Circle.exp (t / 2) : ℂ) * (Complex.I / 2) else 0) t := by
    apply hasDerivAt_pi.mpr
    intro i
    by_cases hi : i = 0
    · simp only [hi, ite_true]
      have h := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt t
        ((hasDerivAt_id t).div_const 2)).mul_const Complex.I
      convert h.cexp using 1
      · funext v
        simp [Circle.coe_exp]
      · simp [Circle.coe_exp]
        ring
    · simp only [hi, ite_false]
      exact hasDerivAt_const t 1
  exact D.hasFDerivAt.comp_hasDerivAt t hf

theorem berryCentralEquatorGauge_equation (a t : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    berryCentralEquatorGaugeDeriv t =
      berryCentralEquatorGauge t * berryCentralEquatorCutCoefficient a -
        berrySmoothEquatorCoefficient a t * berryCentralEquatorGauge t := by
  rw [berrySmoothEquatorCoefficient_eq a ha ha1 t]
  simp only [berryCentralEquatorGaugeDeriv, berryCentralEquatorGauge,
    berryCentralEquatorCutCoefficient, berryCentralDeformationCarrier,
    smul_mul_assoc, one_mul]
  rw [← Matrix.diagonal_smul, Matrix.diagonal_neg, Matrix.diagonal_mul_diagonal,
    ← Matrix.diagonal_smul, Matrix.diagonal_sub]
  apply congrArg Matrix.diagonal
  funext i
  have hm := berrySmoothCentralCoefficient_equator a ha ha1 i
  simp only [Pi.smul_apply, Complex.real_smul]
  by_cases hi : i = 0
  · subst i
    simp only [ite_true, berrySparseWeight] at hm ⊢
    have hr : berrySmoothCentralCoefficient a 0 * berrySmoothCorrection a 0 =
        -(431 / 864 : ℝ) := by linarith
    have hc := congrArg (fun x : ℝ => (x : ℂ)) hr
    push_cast at hc ⊢
    norm_num at hc ⊢
    linear_combination Complex.exp ((t : ℂ) / 2 * Complex.I) * Complex.I * hc
  · simp only [hi, ite_false, berrySparseWeight] at hm ⊢
    have hr : berrySmoothCentralCoefficient a i * berrySmoothCorrection a 0 =
        (1 / 864 : ℝ) := by linarith
    have hc := congrArg (fun x : ℝ => (x : ℂ)) hr
    push_cast at hc ⊢
    norm_num at hc ⊢
    linear_combination Complex.I * hc

theorem berryCentralEquatorGauge_start : berryCentralEquatorGauge 0 = 1 := by
  ext i j
  by_cases h : i = j
  · subst j
    simp [berryCentralEquatorGauge]
  · simp [berryCentralEquatorGauge, h]

theorem berryCentralEquatorGauge_end :
    berryCentralEquatorGauge (2 * Real.pi) =
      BerryBundle.polarCarrierCoordinateGauge (Real.pi / 2) := by
  have harg : 2 * Real.pi * BerryBundle.polarCutWeight (Real.pi / 2) = Real.pi := by
    simp [BerryBundle.polarCutWeight]
    ring
  have harg' : 2 * Real.pi / 2 = Real.pi := by ring
  rw [berryCentralEquatorGauge, harg', BerryBundle.polarCarrierCoordinateGauge, harg]
  ext i j
  by_cases hij : i = j <;> by_cases hi : i = 0 <;> by_cases hj : j = 0 <;>
    simp [hij, hi, hj, Ne.symm] at *

/-- The gauge at the endpoint is exactly the cut frame's physical seam. -/
theorem berryCentralEquator_frame_end :
    BerryBundle.polarCarrierFrame (Real.pi / 2) (-(2 * Real.pi)) =
      BerryBundle.polarCarrierFrame (Real.pi / 2) 0 *
        berryCentralEquatorGauge (2 * Real.pi) := by
  let θ := Real.pi / 2
  let G := BerryBundle.polarCarrierCoordinateGauge θ
  have hu : Gᴴ * G = 1 :=
    mul_eq_one_comm.mp (BerryBundle.polarCarrierCoordinateGauge_unitary θ)
  have h := BerryBundle.polarCarrierFrame_longitude_shift θ (-(2 * Real.pi))
  have h' : BerryBundle.polarCarrierFrame θ 0 =
      BerryBundle.polarCarrierFrame θ (-(2 * Real.pi)) * Gᴴ := by
    simpa [G] using h
  rw [berryCentralEquatorGauge_end]
  change BerryBundle.polarCarrierFrame θ (-(2 * Real.pi)) =
    BerryBundle.polarCarrierFrame θ 0 * G
  rw [h', Matrix.mul_assoc, hu, Matrix.mul_one]

/-- Transport along the clockwise equator has central holonomy after
the actual cut-frame seam is included. -/
theorem berryCentralEquator_holonomy (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    ∃ p : ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      p 0 = 1 ∧
      (∀ t ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
        HasDerivAt p
          (-((-berryProjectedPolarLongitude (berryCentralAmbientPotential a)
            (-t) (Real.pi / 2)) * p t)) t ∧ p t * (p t)ᴴ = 1) ∧
      berryCentralEquatorGauge (2 * Real.pi) * p (2 * Real.pi) =
        Matrix.diagonal (fun _ => (Circle.exp (Real.pi / 432) : ℂ)) := by
  have hskew : (berryCentralEquatorCutCoefficient a)ᴴ =
      -berryCentralEquatorCutCoefficient a := by
    have hD : (berryCentralDeformationCarrier a)ᴴ = -berryCentralDeformationCarrier a := by
      ext i j
      by_cases h : i = j
      · subst j
        simp [berryCentralDeformationCarrier, Matrix.conjTranspose_apply]
      · simp [berryCentralDeformationCarrier, Matrix.conjTranspose_apply, h, Ne.symm h]
    simp [berryCentralEquatorCutCoefficient, Matrix.conjTranspose_smul, hD]
  obtain ⟨p, hp0, hp, hunit⟩ :=
    berryMatrix_transport_exists (fun _ => berryCentralEquatorCutCoefficient a)
      (by positivity : (0 : ℝ) ≤ 2 * Real.pi) continuousOn_const (fun _ _ => hskew)
  refine ⟨p, hp0, ?_, ?_⟩
  · intro t ht
    rw [berryCentralEquatorCutCoefficient_eq a t ha]
    exact ⟨hp t ht, hunit t ht⟩
  · have h := berrySmoothEquatorTransport_unique_endpoint a ha ha1
      (fun t => berryCentralEquatorGauge t * p t) (by simp [berryCentralEquatorGauge_start, hp0])
      (by
        intro t ht
        apply berryLocal_gauge_transport_deriv p berryCentralEquatorGauge
          (fun _ => berryCentralEquatorCutCoefficient a) (berrySmoothEquatorCoefficient a) t
          (hp t ht)
        rw [← berryCentralEquatorGauge_equation a t ha ha1]
        exact berryCentralEquatorGauge_deriv t)
    rw [berrySmoothEquatorHolonomy_eq a ha ha1] at h
    exact h

/-- The smooth projected family realizes the central clockwise equatorial
holonomy with energies approaching the threshold. -/
theorem berryCentralProjected_holonomy_energy_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ (a : ℝ) (p : ℝ → Matrix (Fin 432) (Fin 432) ℂ),
      0 < a ∧ a < 1 ∧ ContDiff ℝ ⊤ (berryCentralAmbientPotential a) ∧
      (∀ x v, (berryCentralAmbientPotential a x v)ᴴ = -berryCentralAmbientPotential a x v) ∧
      p 0 = 1 ∧
      (∀ t ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
        HasDerivAt p
          (-((-berryProjectedPolarLongitude (berryCentralAmbientPotential a)
            (-t) (Real.pi / 2)) * p t)) t ∧ p t * (p t)ᴴ = 1) ∧
      BerryBundle.polarCarrierFrame (Real.pi / 2) (-(2 * Real.pi)) =
        BerryBundle.polarCarrierFrame (Real.pi / 2) 0 *
          berryCentralEquatorGauge (2 * Real.pi) ∧
      berryCentralEquatorGauge (2 * Real.pi) * p (2 * Real.pi) =
        Matrix.diagonal (fun _ => (Circle.exp (Real.pi / 432) : ℂ)) ∧
      Real.pi + Real.pi * (431 / 432) <
        (∫ v, berryAmbientDensity
          (berryAmbientDual (berryProjectedSphereForm (berryCentralAmbientPotential a)
            (fderiv ℝ (berryCentralAmbientPotential a)))) v ∂berryRoundArea) ∧
      (∫ v, berryAmbientDensity
        (berryAmbientDual (berryProjectedSphereForm (berryCentralAmbientPotential a)
          (fderiv ℝ (berryCentralAmbientPotential a)))) v ∂berryRoundArea) <
            Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨a, ha, ha1, he⟩ := berryCentralProjected_energy_approaches_bound ε hε
  obtain ⟨p, hp0, hp, hhol⟩ := berryCentralEquator_holonomy a ha ha1
  exact ⟨a, p, ha, ha1, berryCentralAmbientPotential_smooth a ha,
    berryCentralAmbientPotential_skew a, hp0, hp, berryCentralEquator_frame_end, hhol,
    berryCentralProjected_energy_strict a ha ha1, he⟩

end CHO
