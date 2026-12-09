module

public import CHO.BerrySphereArea
public import CHO.BerryPolarProjected

@[expose] public section

noncomputable section
open scoped Matrix Matrix.Norms.Frobenius
namespace CHO

/-- The trace formula for the squared Frobenius norm, for any finite index
type rather than only `Fin n`. -/
theorem berryFrobenius_norm_sq_trace_finite
    {ι : Type*} [Fintype ι] [DecidableEq ι] (A : Matrix ι ι ℂ) :
    ‖A‖ ^ 2 = (Matrix.trace (Aᴴ * A)).re := by
  rw [Matrix.frobenius_norm_def]
  simp_rw [Real.rpow_two, ← Real.sqrt_eq_rpow]
  rw [Real.sq_sqrt (by positivity)]
  simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, Matrix.conjTranspose_apply]
  change _ = Complex.reAddGroupHom (∑ i, ∑ j, star (A j i) * A j i)
  simp only [map_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  simp [Complex.sq_norm, Complex.normSq_apply, Complex.mul_re]

/-- An isometric rectangular frame preserves the squared Frobenius norm
when a carrier endomorphism is lifted into its ambient space. -/
theorem berryFrobenius_isometric_lift
    {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [DecidableEq κ]
    (U : Matrix ι κ ℂ) (S : Matrix κ κ ℂ) (hU : Uᴴ * U = 1) :
    ‖U * S * Uᴴ‖ ^ 2 = ‖S‖ ^ 2 := by
  rw [berryFrobenius_norm_sq_trace_finite, berryFrobenius_norm_sq_trace_finite]
  congr 1
  simp only [Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose, ← Matrix.mul_assoc]
  calc
    Matrix.trace (U * Sᴴ * Uᴴ * U * S * Uᴴ) =
        Matrix.trace (U * (Sᴴ * S) * Uᴴ) := by
      congr 1
      calc
        U * Sᴴ * Uᴴ * U * S * Uᴴ = U * Sᴴ * (Uᴴ * U) * S * Uᴴ := by
          simp [Matrix.mul_assoc]
        _ = U * (Sᴴ * S) * Uᴴ := by rw [hU]; simp [Matrix.mul_assoc]
    _ = Matrix.trace (Sᴴ * S) := by
      rw [Matrix.trace_mul_comm]
      simp [← Matrix.mul_assoc, hU]

/-- Compression and ambient projection have the same Hilbert--Schmidt
energy, without any commutativity or diagonal assumption. -/
theorem berryFrobenius_compress_eq_project
    {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [DecidableEq κ]
    (U : Matrix ι κ ℂ) (M : Matrix ι ι ℂ) (hU : Uᴴ * U = 1) :
    ‖Uᴴ * M * U‖ ^ 2 = ‖(U * Uᴴ) * M * (U * Uᴴ)‖ ^ 2 := by
  have h := berryFrobenius_isometric_lift U (Uᴴ * M * U) hU
  simpa only [Matrix.mul_assoc] using h.symm

/-- The globally defined Berry-line plus trivial-lines orthogonal
projector in the fixed ambient space. -/
def berryCarrierProjector (v : BerryRoundSphere) :
    Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  Matrix.fromBlocks (blochProjector (v.1 0) (v.1 1) (v.1 2)) 0 0 1

theorem berryCarrierProjector_entry_continuous (i j : Fin 2 ⊕ Fin 431) :
    Continuous (fun v => berryCarrierProjector v i j) := by
  have hcoord (k : Fin 3) : Continuous (fun v : BerryRoundSphere => v.1 k) :=
    (PiLp.continuous_apply 2 (fun _ : Fin 3 => ℝ) k).comp continuous_subtype_val
  cases i with
  | inl i =>
    cases j with
    | inl j =>
      change Continuous (fun v : BerryRoundSphere =>
        blochProjector (v.1 0) (v.1 1) (v.1 2) i j)
      fin_cases i <;> fin_cases j <;>
        simp only [blochProjector] <;> fun_prop
    | inr j => simpa [berryCarrierProjector] using
        (continuous_const : Continuous (fun _ : BerryRoundSphere => (0 : ℂ)))
  | inr i =>
    cases j with
    | inl j => simpa [berryCarrierProjector] using
        (continuous_const : Continuous (fun _ : BerryRoundSphere => (0 : ℂ)))
    | inr j => simpa [berryCarrierProjector] using
        (continuous_const : Continuous (fun _ : BerryRoundSphere => (1 : Matrix (Fin 431)
          (Fin 431) ℂ) i j))

/-- The concrete polar frame spans the global ambient projector. -/
theorem berryCarrierProjector_polar (θ φ : ℝ) :
    berryCarrierProjector (berrySphericalUnit θ φ) =
      BerryBundle.polarCarrierFrame θ φ * (BerryBundle.polarCarrierFrame θ φ)ᴴ := by
  have hp := blochSpinor_projector (BerryBundle.polarCutFrame θ φ)
    (BerryBundle.polarCutFrame_norm θ φ)
  rw [BerryBundle.polarCutFrame_coordinates] at hp
  ext i j
  cases i with
  | inl i =>
    cases j with
    | inl j =>
      have h := congrFun (congrFun hp i) j
      simp [berryCarrierProjector, berrySphericalUnit, berrySphericalUnitVector, berrySphericalMap,
        berryTheta_sphere, BerryBundle.polarCarrierFrame, Matrix.mul_apply,
        Matrix.conjTranspose_apply] at h ⊢
      exact h
    | inr j =>
      simp [berryCarrierProjector, BerryBundle.polarCarrierFrame, Matrix.mul_apply,
        Matrix.conjTranspose_apply]
  | inr i =>
    cases j with
    | inl j =>
      simp [berryCarrierProjector, BerryBundle.polarCarrierFrame, Matrix.mul_apply,
        Matrix.conjTranspose_apply]
    | inr j =>
      simp [berryCarrierProjector, BerryBundle.polarCarrierFrame, Matrix.mul_apply,
        Matrix.conjTranspose_apply, Matrix.one_apply, Fin.succ_inj, eq_comm]

/-- The ambient matrix field is projected to the carrier before its
Frobenius energy density is formed. -/
def berryAmbientDensity
    (M : BerryRoundSphere → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (v : BerryRoundSphere) : ℝ :=
  ‖berryCarrierProjector v * M v * berryCarrierProjector v‖ ^ 2

theorem berryFrobenius_norm_sq_sum
    {ι κ : Type*} [Fintype ι] [Fintype κ] (A : Matrix ι κ ℂ) :
    ‖A‖ ^ 2 = ∑ i, ∑ j, ‖A i j‖ ^ 2 := by
  rw [Matrix.frobenius_norm_def]
  simp_rw [Real.rpow_two, ← Real.sqrt_eq_rpow]
  rw [Real.sq_sqrt (by positivity)]

/-- Entrywise continuity of an ambient matrix field is enough for its
projected sphere density to be continuous. -/
theorem berryAmbientDensity_continuous
    (M : BerryRoundSphere → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hM : ∀ i j, Continuous (fun v => M v i j)) :
    Continuous (berryAmbientDensity M) := by
  have hentry (i j : Fin 2 ⊕ Fin 431) :
      Continuous (fun v => (berryCarrierProjector v * M v * berryCarrierProjector v) i j) := by
    simp only [Matrix.mul_apply]
    apply continuous_finsetSum
    intro k _
    apply Continuous.mul
    · apply continuous_finsetSum
      intro l _
      exact (berryCarrierProjector_entry_continuous i l).mul (hM l k)
    · exact berryCarrierProjector_entry_continuous k j
  unfold berryAmbientDensity
  simp_rw [berryFrobenius_norm_sq_sum]
  exact continuous_finsetSum _ (fun i _ =>
    continuous_finsetSum _ (fun j _ => (hentry i j).norm.pow 2))

/-- On every polar point the global density equals the norm of the
compressed matrix in the concrete carrier frame. -/
theorem berryAmbientDensity_polar
    (M : BerryRoundSphere → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (θ φ : ℝ) :
    berryAmbientDensity M (berrySphericalUnit θ φ) =
      ‖(BerryBundle.polarCarrierFrame θ φ)ᴴ *
        M (berrySphericalUnit θ φ) * BerryBundle.polarCarrierFrame θ φ‖ ^ 2 := by
  rw [berryAmbientDensity, berryCarrierProjector_polar]
  exact (berryFrobenius_compress_eq_project _ _
    (BerryBundle.polarCarrierFrame_orthonormal θ φ)).symm

/-- The global sphere integral of an arbitrary continuous ambient field is
the polar integral of its full, possibly off-diagonal carrier compression. -/
theorem berryAmbientDensity_integral_polar
    (M : BerryRoundSphere → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hM : ∀ i j, Continuous (fun v => M v i j)) :
    (∫ v, berryAmbientDensity M v ∂berryRoundArea) =
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖(BerryBundle.polarCarrierFrame θ φ)ᴴ *
          M (berrySphericalUnit θ φ) * BerryBundle.polarCarrierFrame θ φ‖ ^ 2 := by
  rw [berryRoundArea_integral_polar _ (berryAmbientDensity_continuous M hM)]
  apply intervalIntegral.integral_congr
  intro φ _
  apply intervalIntegral.integral_congr
  intro θ _
  dsimp only
  rw [berryAmbientDensity_polar]

/-- The central profile as an ambient diagonal endomorphism: the Berry
two-dimensional block acts with one scalar, as required on its line. -/
def berryCentralAmbientMatrix (a : ℝ) (v : BerryRoundSphere) :
    Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  Matrix.diagonal fun i =>
    ((berrySmoothCentralProfile a (match i with
      | Sum.inl _ => 0
      | Sum.inr k => k.succ) (v.1 2) : ℝ) : ℂ) * Complex.I

/-- Compressing the ambient central profile gives the already verified
central curvature matrix, including all 432 carrier lines. -/
theorem berryCentralAmbientMatrix_compress (a θ φ : ℝ) :
    (BerryBundle.polarCarrierFrame θ φ)ᴴ *
        berryCentralAmbientMatrix a (berrySphericalUnit θ φ) *
          BerryBundle.polarCarrierFrame θ φ =
      BerryBundle.centralCurvatureMatrix a (Real.cos θ) := by
  let U := BerryBundle.polarCarrierFrame θ φ
  let S := BerryBundle.centralCurvatureMatrix a (Real.cos θ)
  have hmul : berryCentralAmbientMatrix a (berrySphericalUnit θ φ) * U = U * S := by
    ext i j
    cases i with
    | inl k =>
      by_cases hj : j = 0
      · subst j
        simp [berryCentralAmbientMatrix, BerryBundle.centralCurvatureMatrix,
          berrySphericalUnit, berrySphericalUnitVector, berrySphericalMap,
          U, S, BerryBundle.polarCarrierFrame, Matrix.diagonal_mul, Matrix.mul_diagonal,
          mul_comm]
      · simp [berryCentralAmbientMatrix, BerryBundle.centralCurvatureMatrix,
          U, S, BerryBundle.polarCarrierFrame, Matrix.diagonal_mul, Matrix.mul_diagonal, hj]
    | inr k =>
      by_cases hj : j = k.succ
      · subst j
        simp [berryCentralAmbientMatrix, BerryBundle.centralCurvatureMatrix,
          berrySphericalUnit, berrySphericalUnitVector, berrySphericalMap,
          U, S, BerryBundle.polarCarrierFrame, Matrix.diagonal_mul, Matrix.mul_diagonal]
      · simp [berryCentralAmbientMatrix, BerryBundle.centralCurvatureMatrix,
          U, S, BerryBundle.polarCarrierFrame, Matrix.diagonal_mul, Matrix.mul_diagonal, hj]
  calc
    Uᴴ * berryCentralAmbientMatrix a (berrySphericalUnit θ φ) * U =
        Uᴴ * (berryCentralAmbientMatrix a (berrySphericalUnit θ φ) * U) := by
      rw [Matrix.mul_assoc]
    _ = Uᴴ * (U * S) := by rw [hmul]
    _ = S := by rw [← Matrix.mul_assoc, BerryBundle.polarCarrierFrame_orthonormal]; simp

theorem berryCentralAmbientDensity_polar (a θ φ : ℝ) :
    berryAmbientDensity (berryCentralAmbientMatrix a) (berrySphericalUnit θ φ) =
      berryCentralSphereDensity a (berrySphericalUnit θ φ) := by
  rw [berryAmbientDensity_polar, berryCentralAmbientMatrix_compress,
    BerryBundle.centralCurvatureMatrix_norm_sq]
  simp [berryCentralSphereDensity, berrySphericalUnit, berrySphericalUnitVector,
    berrySphericalMap]

/-- The explicit central-profile scalar energy is also the global ambient
projected-matrix energy. -/
theorem berryCentralAmbientDensity_integral (a : ℝ) :
    (∫ v, berryAmbientDensity (berryCentralAmbientMatrix a) v ∂berryRoundArea) =
      ∫ v, berryCentralSphereDensity a v ∂berryRoundArea := by
  apply MeasureTheory.integral_congr_ae
  filter_upwards [berrySphericalUnit_ae_surjective] with v hv
  obtain ⟨θ, _, φ, _, rfl⟩ := hv
  exact berryCentralAmbientDensity_polar a θ φ

/-- On the oriented polar frame an alternating two-form is the contraction
of its Cartesian components with the outward unit normal. -/
theorem berryPolar_alternating_dual
    {V : Type*} [AddCommGroup V] [Module ℝ V]
    (Ω : (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ] V)
    (halt : ∀ x, Ω x x = 0) (θ φ : ℝ) :
    Ω (berryTheta_meridian θ φ) (berryTheta_unit_longitude φ) =
      (Real.sin θ * Real.cos φ) • Ω (0, 1, 0) (0, 0, 1) +
      (Real.sin θ * Real.sin φ) • Ω (0, 0, 1) (1, 0, 0) +
      Real.cos θ • Ω (1, 0, 0) (0, 1, 0) := by
  let ex : ℝ × ℝ × ℝ := (1, 0, 0)
  let ey : ℝ × ℝ × ℝ := (0, 1, 0)
  let ez : ℝ × ℝ × ℝ := (0, 0, 1)
  have hanti (x y : ℝ × ℝ × ℝ) : Ω y x = -Ω x y := by
    have h := halt (x + y)
    simp only [map_add, LinearMap.add_apply, add_eq_zero_iff_eq_neg] at h
    simpa only [halt, zero_add, add_zero] using h
  have hm : berryTheta_meridian θ φ =
      (Real.cos θ * Real.cos φ) • ex + (Real.cos θ * Real.sin φ) • ey +
        (-Real.sin θ) • ez := by
    simp [berryTheta_meridian, ex, ey, ez]
  have hl : berryTheta_unit_longitude φ = (-Real.sin φ) • ex + Real.cos φ • ey := by
    simp [berryTheta_unit_longitude, ex, ey]
  have ht : Real.cos φ ^ 2 + Real.sin φ ^ 2 = 1 := by
    linarith [Real.sin_sq_add_cos_sq φ]
  rw [hm, hl]
  simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply,
    halt, smul_zero, hanti ex ey, hanti ey ez, smul_neg,
    zero_add, add_zero]
  calc
    _ = (Real.sin θ * Real.cos φ) • Ω ey ez +
        (Real.sin θ * Real.sin φ) • Ω ez ex +
        (Real.cos θ * (Real.cos φ ^ 2 + Real.sin φ ^ 2)) • Ω ex ey := by module
    _ = _ := by rw [ht]; simp [ex, ey, ez]

/-- Cartesian Hodge contraction of a sphere-indexed ambient two-form. -/
def berryAmbientDual
    (Ω : BerryRoundSphere → (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (v : BerryRoundSphere) : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  (v.1 0) • Ω v (0, 1, 0) (0, 0, 1) +
    (v.1 1) • Ω v (0, 0, 1) (1, 0, 0) +
    (v.1 2) • Ω v (1, 0, 0) (0, 1, 0)

theorem berryAmbientDual_polar
    (Ω : BerryRoundSphere → (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (halt : ∀ v x, Ω v x x = 0) (θ φ : ℝ) :
    berryAmbientDual Ω (berrySphericalUnit θ φ) =
      Ω (berrySphericalUnit θ φ) (berryTheta_meridian θ φ) (berryTheta_unit_longitude φ) := by
  have h := berryPolar_alternating_dual (Ω (berrySphericalUnit θ φ))
    (halt (berrySphericalUnit θ φ)) θ φ
  simpa [berryAmbientDual, berrySphericalUnit, berrySphericalUnitVector,
    berrySphericalMap] using h.symm

theorem berryAmbientDual_entry_continuous
    (Ω : BerryRoundSphere → (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hΩ : ∀ x y i j, Continuous (fun v => Ω v x y i j)) (i j : Fin 2 ⊕ Fin 431) :
    Continuous (fun v => berryAmbientDual Ω v i j) := by
  have hc (k : Fin 3) : Continuous (fun v : BerryRoundSphere => v.1 k) :=
    (PiLp.continuous_apply 2 (fun _ : Fin 3 => ℝ) k).comp continuous_subtype_val
  simp only [berryAmbientDual, Matrix.add_apply, Matrix.smul_apply]
  exact (((hc 0).smul (hΩ (0, 1, 0) (0, 0, 1) i j)).add
    ((hc 1).smul (hΩ (0, 0, 1) (1, 0, 0) i j))).add
      ((hc 2).smul (hΩ (1, 0, 0) (0, 1, 0) i j))

/-- The oriented round area form as an ambient alternating bilinear form. -/
def berrySphereAreaForm (v : BerryRoundSphere) :
    (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ] ℝ :=
  LinearMap.mk₂ ℝ
    (fun x y => BerryBundle.tangentArea (v.1 0) (v.1 1) (v.1 2)
      x.1 x.2.1 x.2.2 y.1 y.2.1 y.2.2)
    (by intro x y z; dsimp [BerryBundle.tangentArea]; ring)
    (by intro c x y; dsimp [BerryBundle.tangentArea]; ring)
    (by intro x y z; dsimp [BerryBundle.tangentArea]; ring)
    (by intro c x y; dsimp [BerryBundle.tangentArea]; ring)

/-- An ambient matrix field multiplied by the round area form. -/
def berryAmbientAreaForm
    (M : BerryRoundSphere → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (v : BerryRoundSphere) :
    (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  LinearMap.mk₂ ℝ (fun x y => berrySphereAreaForm v x y • M v)
    (by intro x y z; simp only [map_add, LinearMap.add_apply, add_smul])
    (by intro c x y; simp only [map_smul, LinearMap.smul_apply, smul_smul, smul_eq_mul])
    (by intro x y z; simp only [map_add, add_smul])
    (by intro c x y; simp only [map_smul, smul_smul, smul_eq_mul])

theorem berryAmbientAreaForm_alternating
    (M : BerryRoundSphere → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (v : BerryRoundSphere) (x : ℝ × ℝ × ℝ) :
    berryAmbientAreaForm M v x x = 0 := by
  have h : berrySphereAreaForm v x x = 0 := by
    simp only [berrySphereAreaForm, LinearMap.mk₂_apply, BerryBundle.tangentArea]
    ring
  change berrySphereAreaForm v x x • M v = 0
  rw [h, zero_smul]

theorem berryAmbientAreaForm_polar
    (M : BerryRoundSphere → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (θ φ : ℝ) :
    berryAmbientAreaForm M (berrySphericalUnit θ φ)
        (berryTheta_meridian θ φ) (berryTheta_unit_longitude φ) =
      M (berrySphericalUnit θ φ) := by
  change berrySphereAreaForm (berrySphericalUnit θ φ)
    (berryTheta_meridian θ φ) (berryTheta_unit_longitude φ) •
      M (berrySphericalUnit θ φ) = M (berrySphericalUnit θ φ)
  have ht := (berryTheta_unit_frame θ φ).2.2.2
  have he : berrySphereAreaForm (berrySphericalUnit θ φ)
      (berryTheta_meridian θ φ) (berryTheta_unit_longitude φ) = 1 := by
    simpa [berrySphereAreaForm, berrySphericalUnit, berrySphericalUnitVector,
      berrySphericalMap, berryTheta_sphere] using ht
  rw [he, one_smul]

/-- On every polar point the Hodge contraction of the area-form field
recovers its ambient matrix coefficient. -/
theorem berryAmbientDual_areaForm_polar
    (M : BerryRoundSphere → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (θ φ : ℝ) :
    berryAmbientDual (berryAmbientAreaForm M) (berrySphericalUnit θ φ) =
      M (berrySphericalUnit θ φ) := by
  rw [berryAmbientDual_polar _ (berryAmbientAreaForm_alternating M),
    berryAmbientAreaForm_polar]

theorem berryAmbientAreaForm_entry_continuous
    (M : BerryRoundSphere → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hM : ∀ i j, Continuous (fun v => M v i j))
    (x y : ℝ × ℝ × ℝ) (i j : Fin 2 ⊕ Fin 431) :
    Continuous (fun v => berryAmbientAreaForm M v x y i j) := by
  have hc (k : Fin 3) : Continuous (fun v : BerryRoundSphere => v.1 k) :=
    (PiLp.continuous_apply 2 (fun _ : Fin 3 => ℝ) k).comp continuous_subtype_val
  have ha : Continuous (fun v : BerryRoundSphere => berrySphereAreaForm v x y) := by
    simp only [berrySphereAreaForm, LinearMap.mk₂_apply, BerryBundle.tangentArea]
    fun_prop
  simp only [berryAmbientAreaForm, LinearMap.mk₂_apply, Matrix.smul_apply]
  exact ha.smul (hM i j)

theorem berryCentralAmbientMatrix_entry_continuous (a : ℝ) (ha : 0 < a) (ha1 : a < 1)
    (i j : Fin 2 ⊕ Fin 431) :
    Continuous (fun v => berryCentralAmbientMatrix a v i j) := by
  have hz : Continuous (fun v : BerryRoundSphere => v.1 2) :=
    (PiLp.continuous_apply 2 (fun _ : Fin 3 => ℝ) 2).comp continuous_subtype_val
  have hp (k : Fin 432) :
      Continuous (fun v : BerryRoundSphere =>
        (berrySmoothCentralProfile a k (v.1 2) : ℂ) * Complex.I) :=
    (Complex.continuous_ofReal.comp
      ((berrySmoothCentralChart_data a ha ha1 k).1.continuous.comp hz)).mul continuous_const
  by_cases hij : i = j
  · subst j
    cases i with
    | inl k => simpa [berryCentralAmbientMatrix] using hp 0
    | inr k => simpa [berryCentralAmbientMatrix] using hp k.succ
  · simpa [berryCentralAmbientMatrix, Matrix.diagonal_apply, hij] using
      (continuous_const : Continuous (fun _ : BerryRoundSphere => (0 : ℂ)))

/-- The central-profile ambient two-form has exactly the previously
computed round-sphere energy. -/
theorem berryCentralAmbientAreaForm_integral (a : ℝ) :
    (∫ v, berryAmbientDensity (berryAmbientDual
      (berryAmbientAreaForm (berryCentralAmbientMatrix a))) v ∂berryRoundArea) =
        ∫ v, berryCentralSphereDensity a v ∂berryRoundArea := by
  apply MeasureTheory.integral_congr_ae
  filter_upwards [berrySphericalUnit_ae_surjective] with v hv
  obtain ⟨θ, _, φ, _, rfl⟩ := hv
  calc
    berryAmbientDensity (berryAmbientDual (berryAmbientAreaForm (berryCentralAmbientMatrix a)))
        (berrySphericalUnit θ φ) =
        berryAmbientDensity (berryCentralAmbientMatrix a) (berrySphericalUnit θ φ) := by
      simp only [berryAmbientDensity, berryAmbientDual_areaForm_polar]
    _ = berryCentralSphereDensity a (berrySphericalUnit θ φ) :=
      berryCentralAmbientDensity_polar a θ φ

/-- Continuous ambient alternating two-forms realize projected energies
arbitrarily close to the central threshold. -/
theorem berryCentralAmbientAreaForm_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ a : ℝ, 0 < a ∧ a < 1 ∧
      (∀ x y i j, Continuous (fun v =>
        berryAmbientAreaForm (berryCentralAmbientMatrix a) v x y i j)) ∧
      (∀ v x, berryAmbientAreaForm (berryCentralAmbientMatrix a) v x x = 0) ∧
      (∫ v, berryAmbientDensity (berryAmbientDual
        (berryAmbientAreaForm (berryCentralAmbientMatrix a))) v ∂berryRoundArea) <
          Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨a, ha, ha1, he⟩ := berryCentralSphereDensity_integral_approaches_bound ε hε
  refine ⟨a, ha, ha1, berryAmbientAreaForm_entry_continuous _
    (berryCentralAmbientMatrix_entry_continuous a ha ha1),
    berryAmbientAreaForm_alternating _, ?_⟩
  rw [berryCentralAmbientAreaForm_integral]
  exact he

/-- A continuous ambient alternating two-form supplies its own continuous
global density and the matching polar curvature norm. -/
theorem berryAmbientTwoForm_integral_polar
    (Ω : BerryRoundSphere → (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hΩ : ∀ x y i j, Continuous (fun v => Ω v x y i j))
    (halt : ∀ v x, Ω v x x = 0) :
    (∫ v, berryAmbientDensity (berryAmbientDual Ω) v ∂berryRoundArea) =
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖(BerryBundle.polarCarrierFrame θ φ)ᴴ *
          Ω (berrySphericalUnit θ φ) (berryTheta_meridian θ φ)
            (berryTheta_unit_longitude φ) * BerryBundle.polarCarrierFrame θ φ‖ ^ 2 := by
  rw [berryAmbientDensity_integral_polar _ (berryAmbientDual_entry_continuous Ω hΩ)]
  apply intervalIntegral.integral_congr
  intro φ _
  apply intervalIntegral.integral_congr
  intro θ _
  dsimp only
  rw [berryAmbientDual_polar Ω halt]

/-- The polar-frame curvature determined by an ambient two-form. -/
def berryPolarAmbientCurvature
    (Ω : BerryRoundSphere → (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) (φ θ : ℝ) :
    Matrix (Fin 432) (Fin 432) ℂ :=
  (BerryBundle.polarCarrierFrame θ φ)ᴴ * berryAmbientDual Ω (berrySphericalUnit θ φ) *
    BerryBundle.polarCarrierFrame θ φ

theorem berryPolarAmbientCurvature_entry_continuous
    (Ω : BerryRoundSphere → (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hΩ : ∀ x y i j, Continuous (fun v => Ω v x y i j)) (i j : Fin 432) :
    Continuous (fun z : ℝ × ℝ => berryPolarAmbientCurvature Ω z.1 z.2 i j) := by
  have hswap : Continuous (fun z : ℝ × ℝ => (z.2, z.1)) :=
    continuous_snd.prodMk continuous_fst
  have hs := berrySphericalUnit_continuous.comp hswap
  have hu (k : Fin 2 ⊕ Fin 431) (l : Fin 432) :
      Continuous (fun z : ℝ × ℝ => BerryBundle.polarCarrierFrame z.2 z.1 k l) :=
    (BerryBundle.polarCarrierFrame_entry_smooth k l).continuous.comp hswap
  simp only [berryPolarAmbientCurvature, Matrix.mul_apply, Matrix.conjTranspose_apply]
  apply continuous_finsetSum
  intro k _
  apply Continuous.mul
  · apply continuous_finsetSum
    intro l _
    exact ((Complex.continuous_conj.comp (hu l i)).mul
      ((berryAmbientDual_entry_continuous Ω hΩ l k).comp hs))
  · exact hu k j

section
local instance (n : ℕ) : TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

/-- Continuity of the ambient two-form implies continuity of the polar
curvature matrix as a function of its polar coordinates. -/
theorem berryPolarAmbientCurvature_continuous
    (Ω : BerryRoundSphere → (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hΩ : ∀ x y i j, Continuous (fun v => Ω v x y i j)) :
    Continuous (fun z : ℝ × ℝ => berryPolarAmbientCurvature Ω z.1 z.2) := by
  apply continuous_pi
  intro i
  apply continuous_pi
  intro j
  exact berryPolarAmbientCurvature_entry_continuous Ω hΩ i j

/-- Compatible regular carrier data with a central midpoint force the strict
bound on the global density of their matching ambient two-form. -/
theorem berryAmbientTwoForm_central_energy_strict
    (Ω : BerryRoundSphere → (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hΩ : ∀ x y i j, Continuous (fun v => Ω v x y i j))
    (halt : ∀ v x, Ω v x x = 0)
    (p a b da db F : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
    (hmid : (p 0 Real.pi)ᴴ * p Real.pi Real.pi =
      Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1)
    (hF : ContinuousOn (fun z : ℝ × ℝ => F z.1 z.2)
      (Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (ha : ContinuousOn (fun z : ℝ × ℝ => a z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (hdb : ContinuousOn (fun z : ℝ × ℝ => db z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (fun y => a y θ) (db φ θ) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ 0 = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (p φ) (-(a φ θ * p φ θ)) θ)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      (a φ θ)ᴴ = -a φ θ)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (b φ) (da φ θ) θ)
    (hcurv : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
        da φ θ - db φ θ + a φ θ * b φ θ - b φ θ * a φ θ =
          Real.sin θ • F φ θ)
    (hpoles : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      b φ 0 = 0 ∧ b φ Real.pi = 0)
    (hchange : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      a (2 * Real.pi) θ =
        BerryBundle.polarCarrierCoordinateGauge θ * a 0 θ *
          (BerryBundle.polarCarrierCoordinateGauge θ)ᴴ -
        BerryBundle.polarCarrierCoordinateGaugeDeriv θ *
          (BerryBundle.polarCarrierCoordinateGauge θ)ᴴ)
    (hmatch : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
        F φ θ = (BerryBundle.polarCarrierFrame θ φ)ᴴ *
          Ω (berrySphericalUnit θ φ) (berryTheta_meridian θ φ)
            (berryTheta_unit_longitude φ) * BerryBundle.polarCarrierFrame θ φ) :
    Real.pi + Real.pi * (431 / 432) <
      ∫ v, berryAmbientDensity (berryAmbientDual Ω) v ∂berryRoundArea := by
  have hbound := BerryBundle.polarCarrier_central_energy_strict_from_gauge p a b da db F
    hl hr hmid hF ha hdb haderiv hpstart hp hskew hb hcurv hpoles hchange
  rw [berryAmbientTwoForm_integral_polar Ω hΩ halt]
  have he :
      (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖F φ θ‖ ^ 2) =
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖(BerryBundle.polarCarrierFrame θ φ)ᴴ *
          Ω (berrySphericalUnit θ φ) (berryTheta_meridian θ φ)
            (berryTheta_unit_longitude φ) * BerryBundle.polarCarrierFrame θ φ‖ ^ 2 := by
    apply intervalIntegral.integral_congr
    intro φ hφ
    rw [Set.uIcc_of_le (mul_nonneg (by norm_num) Real.pi_pos.le)] at hφ
    apply intervalIntegral.integral_congr
    intro θ hθ
    rw [Set.uIcc_of_le Real.pi_pos.le] at hθ
    dsimp only
    rw [hmatch φ hφ θ hθ]
  rwa [← he]

/-- The curvature-density match and polar curvature continuity are automatic
when the polar curvature is defined by a continuous ambient two-form. -/
theorem berryAmbientTwoForm_central_energy_strict_of_curvature
    (Ω : BerryRoundSphere → (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hΩ : ∀ x y i j, Continuous (fun v => Ω v x y i j))
    (halt : ∀ v x, Ω v x x = 0)
    (p a b da db : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
    (hmid : (p 0 Real.pi)ᴴ * p Real.pi Real.pi =
      Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1)
    (ha : ContinuousOn (fun z : ℝ × ℝ => a z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (hdb : ContinuousOn (fun z : ℝ × ℝ => db z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (fun y => a y θ) (db φ θ) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ 0 = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (p φ) (-(a φ θ * p φ θ)) θ)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      (a φ θ)ᴴ = -a φ θ)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (b φ) (da φ θ) θ)
    (hcurv : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
        da φ θ - db φ θ + a φ θ * b φ θ - b φ θ * a φ θ =
          Real.sin θ • berryPolarAmbientCurvature Ω φ θ)
    (hpoles : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      b φ 0 = 0 ∧ b φ Real.pi = 0)
    (hchange : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      a (2 * Real.pi) θ =
        BerryBundle.polarCarrierCoordinateGauge θ * a 0 θ *
          (BerryBundle.polarCarrierCoordinateGauge θ)ᴴ -
        BerryBundle.polarCarrierCoordinateGaugeDeriv θ *
          (BerryBundle.polarCarrierCoordinateGauge θ)ᴴ) :
    Real.pi + Real.pi * (431 / 432) <
      ∫ v, berryAmbientDensity (berryAmbientDual Ω) v ∂berryRoundArea := by
  apply berryAmbientTwoForm_central_energy_strict Ω hΩ halt p a b da db
    (berryPolarAmbientCurvature Ω) hl hr hmid
    (berryPolarAmbientCurvature_continuous Ω hΩ).continuousOn
    ha hdb haderiv hpstart hp hskew hb hcurv hpoles hchange
  intro φ _ θ _
  simp only [berryPolarAmbientCurvature, berryAmbientDual_polar Ω halt]

end

end CHO
