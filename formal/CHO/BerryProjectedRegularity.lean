module

public import CHO.BerryProjectedCurvature

@[expose] public section

noncomputable section
open scoped ContDiff Matrix Matrix.Norms.Frobenius
namespace CHO

local instance (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

/-- Smooth rectangular matrix products retain the Frobenius topology. -/
theorem berryMatrix_smooth_mul
    {ι κ ν : Type*} [Fintype ι] [Fintype κ] [Fintype ν] {n : ℕ∞ω}
    (A : ℝ × ℝ → Matrix ι κ ℂ) (B : ℝ × ℝ → Matrix κ ν ℂ)
    (hA : ContDiff ℝ n A) (hB : ContDiff ℝ n B) :
    ContDiff ℝ n (fun z => A z * B z) := by
  let L : Matrix ι κ ℂ →L[ℝ] Matrix κ ν ℂ →L[ℝ] Matrix ι ν ℂ :=
    (LinearMap.toContinuousLinearMap.comp (mulLinearMap ℝ)).toContinuousLinearMap
  have h := (L.contDiff.comp hA).clm_apply hB
  convert h using 1
  rfl

/-- Hermitian adjoint is smooth as a real-linear map. -/
theorem berryMatrix_smooth_adjoint
    {ι κ : Type*} [Fintype ι] [Fintype κ] {n : ℕ∞ω}
    (A : ℝ × ℝ → Matrix ι κ ℂ) (hA : ContDiff ℝ n A) :
    ContDiff ℝ n (fun z => (A z)ᴴ) := by
  let L : Matrix ι κ ℂ →ₗ[ℝ] Matrix κ ι ℂ := {
    toFun := Matrix.conjTranspose
    map_add' := Matrix.conjTranspose_add
    map_smul' := by
      intro c M
      simp }
  have h := L.toContinuousLinearMap.contDiff.comp hA
  convert h using 1
  rfl

set_option maxHeartbeats 1000000 in
/-- The two explicitly computed derivatives of the cut carrier frame are
jointly smooth, not merely pointwise derivatives. -/
theorem berryPolarCarrier_derivatives_smooth :
    ContDiff ℝ ⊤ (fun z : ℝ × ℝ => BerryBundle.polarCarrierTheta z.1 z.2) ∧
      ContDiff ℝ ⊤ (fun z : ℝ × ℝ => BerryBundle.polarCarrierPhi z.1 z.2) := by
  let F := fun z : ℝ × ℝ => BerryBundle.polarCarrierFrame z.1 z.2
  have hs : ContDiff ℝ ⊤ F := BerryBundle.polarCarrierFrame_smooth
  have hf : Differentiable ℝ F := hs.differentiable (by simp)
  have hd : ContDiff ℝ ⊤ (fderiv ℝ F) := hs.fderiv_right (by simp)
  constructor
  · have h := hd.clm_apply
      (contDiff_const : ContDiff ℝ ⊤ (fun _ : ℝ × ℝ => ((1, 0) : ℝ × ℝ)))
    convert h using 1
    funext z
    have h' := (hf z).hasFDerivAt.comp_hasDerivAt z.1
      ((hasDerivAt_id z.1).prodMk (hasDerivAt_const z.1 z.2))
    have h'' : HasDerivAt (fun t => BerryBundle.polarCarrierFrame t z.2)
        (fderiv ℝ F z (1, 0)) z.1 := by
      convert h' using 1; rfl
    exact (BerryBundle.polarCarrierFrame_theta_deriv z.1 z.2).unique h''
  · have h := hd.clm_apply
      (contDiff_const : ContDiff ℝ ⊤ (fun _ : ℝ × ℝ => ((0, 1) : ℝ × ℝ)))
    convert h using 1
    funext z
    have h' := (hf z).hasFDerivAt.comp_hasDerivAt z.2
      ((hasDerivAt_const z.2 z.1).prodMk (hasDerivAt_id z.2))
    have h'' : HasDerivAt (fun t => BerryBundle.polarCarrierFrame z.1 t)
        (fderiv ℝ F z (0, 1)) z.2 := by
      convert h' using 1; rfl
    exact (BerryBundle.polarCarrierFrame_phi_deriv z.1 z.2).unique h''

/-- Smooth ambient one-forms yield jointly smooth angular coefficients,
including across the polar cut and at both endpoint values. -/
theorem berryProjectedPolar_coefficients_smooth
    {n : ℕ∞ω}
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ n A) :
    ContDiff ℝ n (fun z : ℝ × ℝ => berryProjectedPolarMeridian A z.1 z.2) ∧
      ContDiff ℝ n (fun z : ℝ × ℝ => berryProjectedPolarLongitude A z.1 z.2) := by
  have hswap : ContDiff ℝ n (fun z : ℝ × ℝ => (z.2, z.1)) :=
    contDiff_snd.prodMk contDiff_fst
  have hU := (BerryBundle.polarCarrierFrame_smooth.of_le le_top).comp hswap
  have hX := (berryPolarCarrier_derivatives_smooth.1.of_le le_top).comp hswap
  have hY := (berryPolarCarrier_derivatives_smooth.2.of_le le_top).comp hswap
  have hs : ContDiff ℝ n (fun z : ℝ × ℝ => berryTheta_sphere z.2 z.1) := by
    simp only [berryTheta_sphere]
    fun_prop
  have hm : ContDiff ℝ n (fun z : ℝ × ℝ => berryTheta_meridian z.2 z.1) := by
    simp only [berryTheta_meridian]
    fun_prop
  have hn : ContDiff ℝ n (fun z : ℝ × ℝ => berryTheta_longitude z.2 z.1) := by
    simp only [berryTheta_longitude]
    fun_prop
  have hB := (hA.comp hs).clm_apply hm
  have hC := (hA.comp hs).clm_apply hn
  have hBU := berryMatrix_smooth_mul _ _ hB hU
  have hCU := berryMatrix_smooth_mul _ _ hC hU
  have hUstar := berryMatrix_smooth_adjoint _ hU
  constructor
  · exact berryMatrix_smooth_mul _ _ hUstar (hX.add hBU)
  · exact berryMatrix_smooth_mul _ _ hUstar (hY.add hCU)

/-- Smooth ambient data supply all angular regularity and derivatives used
by the projected-connection energy bound. -/
theorem berryProjectedPolar_regular
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A) :
    ∃ da db : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      Continuous (fun z : ℝ × ℝ => berryProjectedPolarMeridian A z.1 z.2) ∧
      Continuous (fun z : ℝ × ℝ => db z.1 z.2) ∧
      (∀ φ θ, HasDerivAt (fun y => berryProjectedPolarMeridian A y θ) (db φ θ) φ) ∧
      (∀ φ θ, HasDerivAt (berryProjectedPolarLongitude A φ) (da φ θ) θ) := by
  let a := fun z : ℝ × ℝ => berryProjectedPolarMeridian A z.1 z.2
  let b := fun z : ℝ × ℝ => berryProjectedPolarLongitude A z.1 z.2
  let da := fun φ θ => fderiv ℝ b (φ, θ) (0, 1)
  let db := fun φ θ => fderiv ℝ a (φ, θ) (1, 0)
  have ha : ContDiff ℝ ∞ a := (berryProjectedPolar_coefficients_smooth A hA).1
  have hb : ContDiff ℝ ∞ b := (berryProjectedPolar_coefficients_smooth A hA).2
  have hdb : ContDiff ℝ ∞ (fun z : ℝ × ℝ => db z.1 z.2) :=
    (ha.fderiv_right (by simp)).clm_apply
      (contDiff_const : ContDiff ℝ ∞ (fun _ : ℝ × ℝ => ((1, 0) : ℝ × ℝ)))
  refine ⟨da, db, ha.continuous, hdb.continuous, ?_, ?_⟩
  · intro φ θ
    have h := ((ha.differentiable (by simp)) (φ, θ)).hasFDerivAt.comp_hasDerivAt φ
      ((hasDerivAt_id φ).prodMk (hasDerivAt_const φ θ))
    convert h using 1; rfl
  · intro φ θ
    have h := ((hb.differentiable (by simp)) (φ, θ)).hasFDerivAt.comp_hasDerivAt θ
      ((hasDerivAt_const θ φ).prodMk (hasDerivAt_id θ))
    convert h using 1; rfl

/-- Matrix entries are continuous in the Frobenius topology. -/
theorem berryMatrix_entry_continuous
    {α ι κ : Type*} [TopologicalSpace α] [Fintype ι] [Fintype κ]
    (F : α → Matrix ι κ ℂ) (hF : Continuous F) (i : ι) (j : κ) :
    Continuous (fun x => F x i j) := by
  let e : Matrix ι κ ℂ →ₗ[ℝ] ℂ := {
    toFun := fun M => M i j
    map_add' := by intro M N; rfl
    map_smul' := by intro c M; rfl }
  have h := e.toContinuousLinearMap.continuous.comp hF
  convert h using 1
  rfl

/-- A smooth ambient one-form and its derivative have continuous entries
when restricted to the round sphere. -/
theorem berryAmbientSmooth_entries
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A) :
    (∀ x i j, Continuous (fun v : BerryRoundSphere =>
      A (v.1 0, v.1 1, v.1 2) x i j)) ∧
    (∀ x y i j, Continuous (fun v : BerryRoundSphere =>
      fderiv ℝ A (v.1 0, v.1 1, v.1 2) x y i j)) := by
  have hc (k : Fin 3) : Continuous (fun v : BerryRoundSphere => v.1 k) :=
    (PiLp.continuous_apply 2 (fun _ : Fin 3 => ℝ) k).comp continuous_subtype_val
  have hp : Continuous (fun v : BerryRoundSphere => (v.1 0, v.1 1, v.1 2)) :=
    (hc 0).prodMk ((hc 1).prodMk (hc 2))
  constructor
  · intro x i j
    have h := (hA.continuous.comp hp).clm_apply
      (continuous_const : Continuous (fun _ : BerryRoundSphere => x))
    exact berryMatrix_entry_continuous _ h i j
  · intro x y i j
    have hd := (hA.fderiv_right (m := 1) (by simp)).continuous.comp hp
    have h₁ := hd.clm_apply (continuous_const : Continuous (fun _ : BerryRoundSphere => x))
    have h := h₁.clm_apply (continuous_const : Continuous (fun _ : BerryRoundSphere => y))
    exact berryMatrix_entry_continuous _ h i j

/-- A smooth skew ambient connection produces regular unitary transport and
the strict central bound without separately assuming any polar regularity. -/
theorem berryProjectedSmooth_transport_and_central_bound
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A)
    (hunitary : ∀ θ φ v, (A (berryTheta_sphere θ φ) v)ᴴ =
      -A (berryTheta_sphere θ φ) v) :
    ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2)
        (Set.Icc (-1 : ℝ) (2 * Real.pi + 1) ×ˢ Set.Icc (0 : ℝ) Real.pi) ∧
      (∀ φ ∈ Set.Icc (-1 : ℝ) (2 * Real.pi + 1), p φ 0 = 1 ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
          HasDerivAt (p φ) (-(berryProjectedPolarMeridian A φ θ * p φ θ)) θ) ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1)) ∧
      ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
          Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
        Real.pi + Real.pi * (431 / 432) <
          ∫ v, berryAmbientDensity
            (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v
              ∂berryRoundArea) := by
  obtain ⟨da, db, ha, hdb, haderiv, hb⟩ := berryProjectedPolar_regular A hA
  obtain ⟨hentries, hdentries⟩ := berryAmbientSmooth_entries A hA
  have hderiv (θ φ : ℝ) :
      HasFDerivAt A (fderiv ℝ A (berryTheta_sphere θ φ)) (berryTheta_sphere θ φ) :=
    ((hA.differentiable (by simp)) (berryTheta_sphere θ φ)).hasFDerivAt
  exact berryProjectedSphereForm_transport_and_central_bound A (fderiv ℝ A)
    hentries hdentries hderiv hunitary da db (by norm_num) (by linarith)
    ha.continuousOn hdb.continuousOn (fun φ _ θ _ => haderiv φ θ)
    (fun φ _ θ _ => hb φ θ)

end CHO
