module

public import CHO.SphereLength
public import CHO.BerryChartCurvature
public import Mathlib.Analysis.Calculus.Deriv.Abs
public import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
public import Mathlib.MeasureTheory.Integral.IntervalIntegral.IntegrationByParts

@[expose] public section

noncomputable section
open scoped Interval Matrix Matrix.Norms.Frobenius
namespace CHO

def berryTheta_sphere (θ φ : ℝ) : ℝ × ℝ × ℝ :=
  (Real.sin θ * Real.cos φ, Real.sin θ * Real.sin φ, Real.cos θ)

def berryTheta_meridian (θ φ : ℝ) : ℝ × ℝ × ℝ :=
  (Real.cos θ * Real.cos φ, Real.cos θ * Real.sin φ, -Real.sin θ)

def berryTheta_longitude (θ φ : ℝ) : ℝ × ℝ × ℝ :=
  (-(Real.sin θ * Real.sin φ), Real.sin θ * Real.cos φ, 0)

def berryTheta_unit_longitude (φ : ℝ) : ℝ × ℝ × ℝ :=
  (-Real.sin φ, Real.cos φ, 0)

def berryTheta_mixed (θ φ : ℝ) : ℝ × ℝ × ℝ :=
  (-(Real.cos θ * Real.sin φ), Real.cos θ * Real.cos φ, 0)

/-- The signed meridian crosses the north pole through opposite longitudes. -/
theorem berryTheta_north_signed_meridian (t : ℝ) :
    berryTheta_sphere |t| (if 0 ≤ t then 0 else Real.pi) =
      (Real.sin t, 0, Real.cos t) := by
  by_cases ht : 0 ≤ t
  · simp [berryTheta_sphere, ht, abs_of_nonneg ht]
  · have hn : t ≤ 0 := le_of_not_ge ht
    simp [berryTheta_sphere, ht, abs_of_nonpos hn]

/-- A smooth periodic polar scalar can have a cusp along a smooth meridian
through the pole. -/
theorem berryTheta_sin_abs_not_differentiable :
    ¬ DifferentiableAt ℝ (fun t : ℝ => Real.sin |t|) 0 := by
  intro h
  have ha : DifferentiableAt ℝ Real.arcsin (Real.sin |(0 : ℝ)|) := by
    apply Real.differentiableAt_arcsin.mpr
    norm_num
  have hc := ha.comp 0 h
  have he : (fun t : ℝ => Real.arcsin (Real.sin |t|)) =ᶠ[nhds 0] abs := by
    filter_upwards [Metric.ball_mem_nhds (0 : ℝ) (half_pos Real.pi_pos)] with t ht
    have ht' : |t| < Real.pi / 2 := by
      simpa [Metric.mem_ball, Real.dist_eq] using ht
    exact Real.arcsin_sin (by linarith [abs_nonneg t, Real.pi_pos]) (le_of_lt ht')
  exact not_differentiableAt_abs_zero (hc.congr_of_eventuallyEq he.symm)

/-- Although `sin θ` is smooth, periodic in longitude, and vanishes at both
poles, it cannot be the restriction of a differentiable ambient scalar at
the north pole. -/
theorem berryTheta_sin_no_differentiable_north_extension
    (F : ℝ × ℝ × ℝ → ℝ)
    (hF : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, ∀ φ,
      F (berryTheta_sphere θ φ) = Real.sin θ) :
    ¬ DifferentiableAt ℝ F (0, 0, 1) := by
  intro hf
  let c : ℝ → ℝ × ℝ × ℝ := fun t => (Real.sin t, 0, Real.cos t)
  have hc : DifferentiableAt ℝ c 0 := by
    dsimp [c]
    fun_prop
  have hf' : DifferentiableAt ℝ F (c 0) := by simpa [c] using hf
  have hcomp := hf'.comp 0 hc
  have he : (fun t : ℝ => Real.sin |t|) =ᶠ[nhds 0] F ∘ c := by
    filter_upwards [Metric.ball_mem_nhds (0 : ℝ) Real.pi_pos] with t ht
    have ht' : |t| < Real.pi := by
      simpa [Metric.mem_ball, Real.dist_eq] using ht
    have h := hF |t| ⟨abs_nonneg t, le_of_lt ht'⟩ (if 0 ≤ t then 0 else Real.pi)
    rw [berryTheta_north_signed_meridian] at h
    exact h.symm
  exact berryTheta_sin_abs_not_differentiable (hcomp.congr_of_eventuallyEq he)

theorem berryTheta_longitude_eq_smul (θ φ : ℝ) :
    berryTheta_longitude θ φ = Real.sin θ • berryTheta_unit_longitude φ := by
  simp [berryTheta_longitude, berryTheta_unit_longitude, smul_eq_mul, mul_neg]

theorem berryTheta_curvature_pullback
    {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    (Ω : (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ] V) (θ φ : ℝ) :
    Ω (berryTheta_meridian θ φ) (berryTheta_longitude θ φ) =
      Real.sin θ • Ω (berryTheta_meridian θ φ) (berryTheta_unit_longitude φ) := by
  rw [berryTheta_longitude_eq_smul, map_smul]

theorem berryTheta_sphere_meridian_deriv (θ φ : ℝ) :
    HasDerivAt (fun t => berryTheta_sphere t φ) (berryTheta_meridian θ φ) θ := by
  have hx := (Real.hasDerivAt_sin θ).mul_const (Real.cos φ)
  have hy := (Real.hasDerivAt_sin θ).mul_const (Real.sin φ)
  have hz := Real.hasDerivAt_cos θ
  simpa only [berryTheta_sphere, berryTheta_meridian] using hx.prodMk (hy.prodMk hz)

theorem berryTheta_sphere_longitude_deriv (θ φ : ℝ) :
    HasDerivAt (fun t => berryTheta_sphere θ t) (berryTheta_longitude θ φ) φ := by
  have hx := (Real.hasDerivAt_cos φ).const_mul (Real.sin θ)
  have hy := (Real.hasDerivAt_sin φ).const_mul (Real.sin θ)
  have hz := hasDerivAt_const φ (Real.cos θ)
  simpa only [berryTheta_sphere, berryTheta_longitude, mul_neg] using
    hx.prodMk (hy.prodMk hz)

theorem berryTheta_meridian_longitude_deriv (θ φ : ℝ) :
    HasDerivAt (fun t => berryTheta_meridian θ t) (berryTheta_mixed θ φ) φ := by
  have hx := (Real.hasDerivAt_cos φ).const_mul (Real.cos θ)
  have hy := (Real.hasDerivAt_sin φ).const_mul (Real.cos θ)
  have hz := hasDerivAt_const φ (-Real.sin θ)
  simpa only [berryTheta_meridian, berryTheta_mixed, mul_neg] using hx.prodMk (hy.prodMk hz)

theorem berryTheta_longitude_meridian_deriv (θ φ : ℝ) :
    HasDerivAt (fun t => berryTheta_longitude t φ) (berryTheta_mixed θ φ) θ := by
  have hx := ((Real.hasDerivAt_sin θ).mul_const (Real.sin φ)).neg
  have hy := (Real.hasDerivAt_sin θ).mul_const (Real.cos φ)
  have hz := hasDerivAt_const θ (0 : ℝ)
  simpa only [berryTheta_longitude, berryTheta_mixed, Pi.neg_apply] using
    hx.prodMk (hy.prodMk hz)

set_option maxHeartbeats 1000000 in
/-- Pulling back a differentiable ambient one-form yields the angular
exterior derivative, with the mixed coordinate derivatives cancelling. -/
theorem berryTheta_pullback_exterior_deriv
    {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ] V)
    (DA : (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ] V)
    (θ φ : ℝ) (hA : HasFDerivAt A DA (berryTheta_sphere θ φ)) :
    HasDerivAt (fun t => A (berryTheta_sphere t φ) (berryTheta_longitude t φ))
      (DA (berryTheta_meridian θ φ) (berryTheta_longitude θ φ) +
        A (berryTheta_sphere θ φ) (berryTheta_mixed θ φ)) θ ∧
    HasDerivAt (fun t => A (berryTheta_sphere θ t) (berryTheta_meridian θ t))
      (DA (berryTheta_longitude θ φ) (berryTheta_meridian θ φ) +
        A (berryTheta_sphere θ φ) (berryTheta_mixed θ φ)) φ ∧
    (DA (berryTheta_meridian θ φ) (berryTheta_longitude θ φ) +
        A (berryTheta_sphere θ φ) (berryTheta_mixed θ φ)) -
      (DA (berryTheta_longitude θ φ) (berryTheta_meridian θ φ) +
        A (berryTheta_sphere θ φ) (berryTheta_mixed θ φ)) =
      Real.sin θ • (DA (berryTheta_meridian θ φ) (berryTheta_unit_longitude φ) -
        DA (berryTheta_unit_longitude φ) (berryTheta_meridian θ φ)) := by
  refine ⟨?_, ?_, ?_⟩
  · exact (hA.comp_hasDerivAt θ (berryTheta_sphere_meridian_deriv θ φ)).clm_apply
      (berryTheta_longitude_meridian_deriv θ φ)
  · exact (hA.comp_hasDerivAt φ (berryTheta_sphere_longitude_deriv θ φ)).clm_apply
      (berryTheta_meridian_longitude_deriv θ φ)
  · rw [berryTheta_longitude_eq_smul]
    simp only [map_smul, smul_apply, smul_sub]
    abel

/-- In the usual polar parametrization, the oriented area of the two
coordinate velocity vectors is `sin θ`. -/
theorem berryTheta_coordinate_area (θ φ : ℝ) :
    BerryBundle.tangentArea
      (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1 (berryTheta_sphere θ φ).2.2
      (berryTheta_meridian θ φ).1 (berryTheta_meridian θ φ).2.1
      (berryTheta_meridian θ φ).2.2 (berryTheta_longitude θ φ).1
      (berryTheta_longitude θ φ).2.1 (berryTheta_longitude θ φ).2.2 = Real.sin θ := by
  calc
    _ = Real.sin θ * (Real.sin θ ^ 2 + Real.cos θ ^ 2) *
        (Real.sin φ ^ 2 + Real.cos φ ^ 2) := by
      simp only [berryTheta_sphere, berryTheta_meridian, berryTheta_longitude,
        BerryBundle.tangentArea]
      ring
    _ = Real.sin θ := by simp [Real.sin_sq_add_cos_sq]

theorem berryTheta_unit_frame (θ φ : ℝ) :
    (berryTheta_meridian θ φ).1 ^ 2 + (berryTheta_meridian θ φ).2.1 ^ 2 +
        (berryTheta_meridian θ φ).2.2 ^ 2 = 1 ∧
      (berryTheta_unit_longitude φ).1 ^ 2 + (berryTheta_unit_longitude φ).2.1 ^ 2 +
        (berryTheta_unit_longitude φ).2.2 ^ 2 = 1 ∧
      (berryTheta_meridian θ φ).1 * (berryTheta_unit_longitude φ).1 +
        (berryTheta_meridian θ φ).2.1 * (berryTheta_unit_longitude φ).2.1 +
        (berryTheta_meridian θ φ).2.2 * (berryTheta_unit_longitude φ).2.2 = 0 ∧
      BerryBundle.tangentArea
        (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1
        (berryTheta_sphere θ φ).2.2 (berryTheta_meridian θ φ).1
        (berryTheta_meridian θ φ).2.1 (berryTheta_meridian θ φ).2.2
        (berryTheta_unit_longitude φ).1 (berryTheta_unit_longitude φ).2.1
        (berryTheta_unit_longitude φ).2.2 = 1 := by
  have hθ := Real.sin_sq_add_cos_sq θ
  have hφ := Real.sin_sq_add_cos_sq φ
  have hφ' := congrArg (fun x : ℝ => Real.cos θ ^ 2 * x) hφ
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp only [berryTheta_meridian]
    nlinarith [hθ, hφ']
  · simp [berryTheta_unit_longitude]
  · simp only [berryTheta_meridian, berryTheta_unit_longitude]
    ring
  · calc
      _ = (Real.sin θ ^ 2 + Real.cos θ ^ 2) *
          (Real.sin φ ^ 2 + Real.cos φ ^ 2) := by
        simp only [berryTheta_sphere, berryTheta_meridian, berryTheta_unit_longitude,
          BerryBundle.tangentArea]
        ring
      _ = 1 := by simp [Real.sin_sq_add_cos_sq]

/-- Any ambient linear one-form has zero longitude component at both
collapsed poles, in a frame valid at each pole. -/
theorem berryTheta_longitude_poles
    {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    (A : ℝ → ℝ → ((ℝ × ℝ × ℝ) →L[ℝ] V)) (φ : ℝ) :
    A φ 0 (berryTheta_longitude 0 φ) = 0 ∧
      A φ Real.pi (berryTheta_longitude Real.pi φ) = 0 := by
  simp only [berryTheta_longitude, Real.sin_zero, Real.sin_pi, zero_mul, neg_zero]
  exact ⟨(A φ 0).map_zero, (A φ Real.pi).map_zero⟩

theorem berryTheta_integral_substitution
    {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    (f : ℝ → V) (hf : Continuous f) :
    (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ • f θ) =
      ∫ u in (-1 : ℝ)..1, f (Real.arccos u) := by
  have hg : Continuous (fun u => f (Real.arccos u)) := hf.comp Real.continuous_arccos
  have h := intervalIntegral.integral_deriv_smul_comp
    (a := 0) (b := Real.pi) (f := Real.cos) (f' := fun θ => -Real.sin θ)
    (g := fun u => f (Real.arccos u))
    (fun θ _ => Real.hasDerivAt_cos θ) Real.continuous_sin.neg.continuousOn hg
  simp only [Function.comp_apply, Real.cos_zero, Real.cos_pi] at h
  have heq : (∫ θ in (0 : ℝ)..Real.pi,
      (-Real.sin θ) • f (Real.arccos (Real.cos θ))) =
        -(∫ θ in (0 : ℝ)..Real.pi, Real.sin θ • f θ) := by
    rw [← intervalIntegral.integral_neg]
    apply intervalIntegral.integral_congr
    intro θ hθ
    rw [Set.uIcc_of_le Real.pi_pos.le] at hθ
    simp only [Real.arccos_cos hθ.1 hθ.2, neg_smul]
  have hswap : (∫ u in (1 : ℝ)..(-1 : ℝ), f (Real.arccos u)) =
      -(∫ u in (-1 : ℝ)..1, f (Real.arccos u)) :=
    intervalIntegral.integral_symm (-1 : ℝ) 1
  rw [heq, hswap] at h
  exact neg_injective h

section
local instance (n : ℕ) : TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

/-- The angular matrix curvature includes the non-Abelian commutator and
has the expected `sin θ` factor in an oriented orthonormal frame. -/
theorem berryTheta_pullback_matrix_curvature {n : ℕ}
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin n) (Fin n) ℂ)
    (DA : (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin n) (Fin n) ℂ)
    (θ φ : ℝ) (hA : HasFDerivAt A DA (berryTheta_sphere θ φ)) :
    ∃ da db : Matrix (Fin n) (Fin n) ℂ,
      HasDerivAt (fun t => A (berryTheta_sphere t φ) (berryTheta_longitude t φ)) da θ ∧
      HasDerivAt (fun t => A (berryTheta_sphere θ t) (berryTheta_meridian θ t)) db φ ∧
      da - db +
          A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ) *
            A (berryTheta_sphere θ φ) (berryTheta_longitude θ φ) -
          A (berryTheta_sphere θ φ) (berryTheta_longitude θ φ) *
            A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ) =
        Real.sin θ •
          (DA (berryTheta_meridian θ φ) (berryTheta_unit_longitude φ) -
            DA (berryTheta_unit_longitude φ) (berryTheta_meridian θ φ) +
            A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ) *
              A (berryTheta_sphere θ φ) (berryTheta_unit_longitude φ) -
            A (berryTheta_sphere θ φ) (berryTheta_unit_longitude φ) *
              A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)) := by
  obtain ⟨hb, ha, hcurv⟩ := berryTheta_pullback_exterior_deriv A DA θ φ hA
  refine ⟨_, _, hb, ha, ?_⟩
  rw [hcurv, berryTheta_longitude_eq_smul, map_smul]
  simp only [smul_sub, smul_add, mul_smul_comm, smul_mul_assoc]

theorem berryTheta_transport_unitary {n : ℕ}
    (p a : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hp : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, HasDerivAt p (-(a θ * p θ)) θ)
    (hskew : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, (a θ)ᴴ = -a θ)
    (hstart : p 0 = 1) :
    ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p θ * (p θ)ᴴ = 1 := by
  intro θ hθ
  have h := berryLocal_transport_preserves_unitary_within p a
    (s := 0) (t := Real.pi)
    (fun t ht => (hp t ht).hasDerivWithinAt) hskew
    (by simp [hstart]) θ hθ
  exact mul_eq_one_comm.mp h

/-- The local non-Abelian variation formula on the regular polar-angle
interval. The supplied curvature is measured against the sphere area form. -/
theorem berryTheta_local_connection_variation {n : ℕ}
    (p q a b da db F : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (velocity : Matrix (Fin n) (Fin n) ℂ)
    (hf : ContinuousOn (fun θ => (p θ)ᴴ * F θ * p θ) (Set.Icc (0 : ℝ) Real.pi))
    (hp : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, HasDerivAt p (-(a θ * p θ)) θ)
    (hskew : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, (a θ)ᴴ = -a θ)
    (hq : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt q (-(db θ * p θ) - a θ * q θ) θ)
    (hb : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, HasDerivAt b (da θ) θ)
    (hcurv : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      da θ - db θ + a θ * b θ - b θ * a θ = Real.sin θ • F θ)
    (hstart : p 0 = 1)
    (hend : velocity = ((p Real.pi)ᴴ * b Real.pi * p Real.pi + (p Real.pi)ᴴ * q Real.pi) -
        ((p 0)ᴴ * b 0 * p 0 + (p 0)ᴴ * q 0)) :
    velocity = ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ • ((p θ)ᴴ * F θ * p θ) ∧
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p θ * (p θ)ᴴ = 1 := by
  have hpoint (θ : ℝ) (hθ : θ ∈ Set.Icc (0 : ℝ) Real.pi) :
      (p θ)ᴴ * (da θ - db θ + a θ * b θ - b θ * a θ) * p θ =
        Real.sin θ • ((p θ)ᴴ * F θ * p θ) := by
    rw [hcurv θ hθ]
    simp
  have hint : IntervalIntegrable
      (fun θ => (p θ)ᴴ * (da θ - db θ + a θ * b θ - b θ * a θ) * p θ)
      MeasureTheory.volume 0 Real.pi := by
    let c : ℝ → ℝ := fun θ => max 0 (min θ Real.pi)
    have hc : Continuous c := continuous_const.max (continuous_id.min continuous_const)
    have hcin (θ : ℝ) : c θ ∈ Set.Icc (0 : ℝ) Real.pi :=
      ⟨le_max_left _ _, max_le Real.pi_pos.le (min_le_right _ _)⟩
    have hceq (θ : ℝ) (hθ : θ ∈ Set.Icc (0 : ℝ) Real.pi) : c θ = θ := by
      simp [c, min_eq_left hθ.2, max_eq_right hθ.1]
    have hfc : Continuous (fun θ => (p (c θ))ᴴ * F (c θ) * p (c θ)) :=
      hf.comp_continuous hc hcin
    apply ((Real.continuous_sin.smul hfc).intervalIntegrable 0 Real.pi).congr_uIoo
    intro θ hθ
    rw [Set.uIoo_of_le Real.pi_pos.le] at hθ
    have hθ' : θ ∈ Set.Icc (0 : ℝ) Real.pi := by
      exact Set.Ioo_subset_Icc_self hθ
    change Real.sin θ • ((p (c θ))ᴴ * F (c θ) * p (c θ)) = _
    simpa only [hceq θ hθ'] using (hpoint θ hθ').symm
  have hi := berryLocal_holonomy_variation_integral
    (fun θ => (p θ)ᴴ) p q a b da db (s := 0) (t := Real.pi)
    (by
      intro θ hθ
      have hθ' : θ ∈ Set.Icc (0 : ℝ) Real.pi := by
        simpa [Set.uIcc_of_le Real.pi_pos.le] using hθ
      exact berryMatrix_adjoint_transport_deriv p a θ (hp θ hθ') (hskew θ hθ'))
    (by
      intro θ hθ
      exact hp θ (by simpa [Set.uIcc_of_le Real.pi_pos.le] using hθ))
    (by
      intro θ hθ
      exact hq θ (by simpa [Set.uIcc_of_le Real.pi_pos.le] using hθ))
    (by
      intro θ hθ
      exact hb θ (by simpa [Set.uIcc_of_le Real.pi_pos.le] using hθ))
    hint
  constructor
  · rw [hend, ← hi]
    apply intervalIntegral.integral_congr
    intro θ hθ
    exact hpoint θ (by simpa [Set.uIcc_of_le Real.pi_pos.le] using hθ)
  · intro θ hθ
    exact berryTheta_transport_unitary p a hp hskew hstart θ hθ

theorem berryTheta_lune_derivative_and_endpoint {n : ℕ}
    (p q b : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ) (φ : ℝ)
    (hreference : p 0 Real.pi * (p 0 Real.pi)ᴴ = 1)
    (hderiv : HasDerivAt (fun s => p s Real.pi) (q φ Real.pi) φ)
    (hstart : ∀ s, p s 0 = 1)
    (hstartDeriv : HasDerivAt (fun s => p s 0) (q φ 0) φ)
    (hpoles : b φ 0 = 0 ∧ b φ Real.pi = 0) :
    HasDerivAt (fun s => (p 0 Real.pi)ᴴ * p s Real.pi)
        ((p 0 Real.pi)ᴴ * q φ Real.pi) φ ∧
      ((p 0 Real.pi)ᴴ * p φ Real.pi)ᴴ * ((p 0 Real.pi)ᴴ * q φ Real.pi) =
        ((p φ Real.pi)ᴴ * b φ Real.pi * p φ Real.pi + (p φ Real.pi)ᴴ * q φ Real.pi) -
        ((p φ 0)ᴴ * b φ 0 * p φ 0 + (p φ 0)ᴴ * q φ 0) := by
  let θ (u : ℝ) := (Real.pi / 2) * (u + 1)
  have hend : θ 1 = Real.pi := by simp [θ]; ring
  have hzero : θ (-1) = 0 := by simp [θ]
  have h := berryLocal_lune_derivative_and_endpoint
    (fun s u => p s (θ u)) (fun s u => q s (θ u)) (fun s u => b s (θ u)) φ
    (by simpa only [hend, Matrix.star_eq_conjTranspose] using hreference)
    (by simpa only [hend] using hderiv)
    (by simpa only [hzero] using hstart)
    (by simpa only [hzero] using hstartDeriv)
    (by simpa only [hzero, hend] using hpoles)
  simpa only [hzero, hend, Matrix.star_eq_conjTranspose] using h

/-- Jointly regular angular coefficients determine the longitude derivative
and mixed transport equation, rather than assuming them separately. -/
theorem berryTheta_constructed_transport_curvature_variation {n : ℕ}
    (p a b da db F : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    {l r x : ℝ} (h0 : (0 : ℝ) ∈ Set.Icc l r) (hx : x ∈ Set.Ioo l r)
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
    (hf : ContinuousOn (fun θ => (p x θ)ᴴ * F x θ * p x θ)
      (Set.Icc (0 : ℝ) Real.pi))
    (hb : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, HasDerivAt (b x) (da x θ) θ)
    (hcurv : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      da x θ - db x θ + a x θ * b x θ - b x θ * a x θ = Real.sin θ • F x θ)
    (hpoles : b x 0 = 0 ∧ b x Real.pi = 0) :
    ∃ q : ℝ → Matrix (Fin n) (Fin n) ℂ, q 0 = 0 ∧
      HasDerivAt (fun y => (p 0 Real.pi)ᴴ * p y Real.pi)
        ((p 0 Real.pi)ᴴ * q Real.pi) x ∧
      ((p 0 Real.pi)ᴴ * p x Real.pi)ᴴ * ((p 0 Real.pi)ᴴ * q Real.pi) =
        ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ • ((p x θ)ᴴ * F x θ * p x θ) := by
  have hxP : x ∈ Set.Icc l r := ⟨hx.1.le, hx.2.le⟩
  have hpunit (φ : ℝ) (hφ : φ ∈ Set.Icc l r) :
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1 :=
    berryTheta_transport_unitary (p φ) (a φ) (hp φ hφ) (hskew φ hφ) (hpstart φ hφ)
  obtain ⟨q, hqstart, hq⟩ :=
    berryMatrix_transport_parameter_variation p a db Real.pi_pos.le hx
      ha hdb haderiv hpstart hp hskew hpunit
  have href : p 0 Real.pi * (p 0 Real.pi)ᴴ = 1 :=
    hpunit 0 h0 Real.pi ⟨Real.pi_pos.le, le_rfl⟩
  have hvelocity :
      ((p 0 Real.pi)ᴴ * p x Real.pi)ᴴ * ((p 0 Real.pi)ᴴ * q Real.pi) =
        (p x Real.pi)ᴴ * q Real.pi := by
    rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
    calc
      _ = (p x Real.pi)ᴴ * (p 0 Real.pi * (p 0 Real.pi)ᴴ) * q Real.pi := by
        noncomm_ring
      _ = _ := by simp [href]
  have hend :
      ((p 0 Real.pi)ᴴ * p x Real.pi)ᴴ * ((p 0 Real.pi)ᴴ * q Real.pi) =
        ((p x Real.pi)ᴴ * b x Real.pi * p x Real.pi + (p x Real.pi)ᴴ * q Real.pi) -
        ((p x 0)ᴴ * b x 0 * p x 0 + (p x 0)ᴴ * q 0) := by
    simpa [hpoles.1, hpoles.2, hqstart] using hvelocity
  have hv := berryTheta_local_connection_variation (p x) q (a x) (b x) (da x)
    (db x) (F x) _ hf (hp x hxP) (hskew x hxP)
    (fun θ hθ => (hq θ hθ).2) hb hcurv (hpstart x hxP) hend
  refine ⟨q, hqstart, ?_, hv.1⟩
  exact ((hq Real.pi ⟨Real.pi_pos.le, le_rfl⟩).1).const_mul ((p 0 Real.pi)ᴴ)

/-- The basic nonzero-winding bound in polar-angle coordinates. -/
theorem berryTheta_energy_from_nontrivial_det_loop {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hdet : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)))
    (M dM velocity : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hpath : ∀ t : unitInterval,
      M ((2 * Real.pi) * t) = (γ t : Matrix (Fin n) (Fin n) ℂ))
    (hM : ContinuousOn M (Set.Icc (0 : ℝ) (2 * Real.pi)))
    (hdM : Continuous dM)
    (hvelocity : Continuous velocity)
    (hderiv : ∀ t ∈ Set.Ioo (0 : ℝ) (2 * Real.pi), HasDerivAt M (dM t) t)
    (hvelocityeq : ∀ t ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity t = (M t)ᴴ * dM t)
    (curvature transport : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hc : ∀ φ, Continuous (curvature φ))
    (hf : ∀ φ, Continuous (fun θ => (transport φ θ)ᴴ * curvature φ θ * transport φ θ))
    (houter : IntervalIntegrable
      (fun φ => ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * ‖curvature φ θ‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi))
    (hvar : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity φ = ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ • ((transport φ θ)ᴴ * curvature φ θ * transport φ θ))
    (hu : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, transport φ θ * (transport φ θ)ᴴ = 1) :
    Real.pi ≤ ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
      Real.sin θ * ‖curvature φ θ‖ ^ 2 := by
  have henergy (φ : ℝ) :
      (∫ u in (-1 : ℝ)..1, ‖curvature φ (Real.arccos u)‖ ^ 2) =
        ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * ‖curvature φ θ‖ ^ 2 := by
    simpa only [smul_eq_mul] using
      (berryTheta_integral_substitution (fun θ => ‖curvature φ θ‖ ^ 2)
        ((hc φ).norm.pow 2)).symm
  have houter' : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ (Real.arccos u)‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi) := by
    have heq : (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ (Real.arccos u)‖ ^ 2) =
        (fun φ => ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * ‖curvature φ θ‖ ^ 2) :=
      funext henergy
    rw [heq]
    exact houter
  have h := berryMatrix_energy_from_nontrivial_det_loop γ hdet M dM velocity
    hpath hM hdM hvelocity hderiv hvelocityeq
    (fun φ u => curvature φ (Real.arccos u))
    (fun φ u => transport φ (Real.arccos u))
    (fun φ => (hf φ).comp Real.continuous_arccos) houter'
    (by
      intro φ hφ
      rw [← berryTheta_integral_substitution
        (fun θ => (transport φ θ)ᴴ * curvature φ θ * transport φ θ) (hf φ)]
      exact hvar φ hφ)
    (by
      intro φ hφ u _
      exact hu φ hφ (Real.arccos u) ⟨Real.arccos_nonneg u, Real.arccos_le_pi u⟩)
  simpa only [henergy] using h

/-- The strict central bound with a polar-angle variation formula.
It does not require the meridian connection coefficient to extend continuously
in the singular coordinate `u = cos θ`. -/
theorem berryTheta_central_energy_strict_from_nontrivial_det_loop
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hdet : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)))
    (M dM velocity : ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hpath : ∀ t : unitInterval,
      M ((2 * Real.pi) * t) = (γ t : Matrix (Fin 432) (Fin 432) ℂ))
    (hM : ContinuousOn M (Set.Icc (0 : ℝ) (2 * Real.pi)))
    (hdM : Continuous dM)
    (hderiv : ∀ t ∈ Set.Ioo (0 : ℝ) (2 * Real.pi), HasDerivAt M (dM t) t)
    (hvelocityeq : ∀ t ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity t = (M t)ᴴ * dM t)
    (hmid : M Real.pi = Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1)
    (curvature transport : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hc : ∀ φ, Continuous (curvature φ))
    (hf : ∀ φ, Continuous (fun θ => (transport φ θ)ᴴ * curvature φ θ * transport φ θ))
    (houter : IntervalIntegrable
      (fun φ => ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * ‖curvature φ θ‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi))
    (hvar : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity φ = ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ • ((transport φ θ)ᴴ * curvature φ θ * transport φ θ))
    (hu : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, transport φ θ * (transport φ θ)ᴴ = 1) :
    Real.pi + Real.pi * (431 / 432) <
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖curvature φ θ‖ ^ 2 := by
  have henergy (φ : ℝ) :
      (∫ u in (-1 : ℝ)..1, ‖curvature φ (Real.arccos u)‖ ^ 2) =
        ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * ‖curvature φ θ‖ ^ 2 := by
    simpa only [smul_eq_mul] using
      (berryTheta_integral_substitution (fun θ => ‖curvature φ θ‖ ^ 2)
        ((hc φ).norm.pow 2)).symm
  have houter' : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ (Real.arccos u)‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi) := by
    have heq : (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ (Real.arccos u)‖ ^ 2) =
        (fun φ => ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * ‖curvature φ θ‖ ^ 2) :=
      funext henergy
    rw [heq]
    exact houter
  have h := berryMatrix_central_energy_strict_from_nontrivial_det_loop γ hdet M dM velocity
    hpath hM hdM hderiv hvelocityeq hmid
    (fun φ u => curvature φ (Real.arccos u))
    (fun φ u => transport φ (Real.arccos u))
    (fun φ => (hf φ).comp Real.continuous_arccos) houter'
    (by
      intro φ hφ
      rw [← berryTheta_integral_substitution
        (fun θ => (transport φ θ)ᴴ * curvature φ θ * transport φ θ) (hf φ)]
      exact hvar φ hφ)
    (by
      intro φ hφ u _
      exact hu φ hφ (Real.arccos u) ⟨Real.arccos_nonneg u, Real.arccos_le_pi u⟩)
  simpa only [henergy] using h

/-- Regular angular coefficients supply the longitude and mixed transport
derivatives needed for the strict central bound. -/
theorem berryTheta_central_energy_strict_from_regular_transport
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hdet : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)))
    (p a b da db F : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
    (hpath : ∀ t : unitInterval,
      (p 0 Real.pi)ᴴ * p ((2 * Real.pi) * t) Real.pi =
        (γ t : Matrix (Fin 432) (Fin 432) ℂ))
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
      b φ 0 = 0 ∧ b φ Real.pi = 0) :
    Real.pi + Real.pi * (431 / 432) <
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖F φ θ‖ ^ 2 := by
  have hlr : l ≤ r := by have := Real.pi_pos; linarith
  have hsub : Set.Icc (0 : ℝ) (2 * Real.pi) ⊆ Set.Ioo l r := by
    intro φ hφ
    constructor <;> linarith [hφ.1, hφ.2]
  have h0 : (0 : ℝ) ∈ Set.Icc l r := by have := Real.pi_pos; constructor <;> linarith
  have hpunit (φ : ℝ) (hφ : φ ∈ Set.Icc l r) :
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1 :=
    berryTheta_transport_unitary (p φ) (a φ) (hp φ hφ) (hskew φ hφ) (hpstart φ hφ)
  have hpjoint := berryMatrix_transport_family_continuous p a (Set.Icc l r)
    Real.pi_pos.le isCompact_Icc ha hpstart hp hskew hpunit
  have hphysical : (0 : ℝ) ≤ 2 * Real.pi := by positivity
  have hprestrict : ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2)
      (Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (0 : ℝ) Real.pi) :=
    hpjoint.mono (fun z hz =>
      ⟨⟨(hsub hz.1).1.le, (hsub hz.1).2.le⟩, hz.2⟩)
  obtain ⟨P, hP, hPeq⟩ :=
    berryContinuous_rectangle_extension p hphysical Real.pi_pos.le hprestrict
  obtain ⟨C, hC, hCeq⟩ :=
    berryContinuous_rectangle_extension F hphysical Real.pi_pos.le hF
  have hc (φ : ℝ) : Continuous (C φ) :=
    hC.comp (continuous_const.prodMk continuous_id)
  have hf (φ : ℝ) : Continuous (fun θ => (P φ θ)ᴴ * C φ θ * P φ θ) := by
    have hpcont : Continuous (P φ) := hP.comp (continuous_const.prodMk continuous_id)
    exact (hpcont.star.mul (hc φ)).mul hpcont
  have henergyjoint : ContinuousOn
      (fun z : ℝ × ℝ => Real.sin z.2 * ‖C z.1 z.2‖ ^ 2)
      (Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (0 : ℝ) Real.pi) :=
    ((Real.continuous_sin.comp continuous_snd).mul (hC.norm.pow 2)).continuousOn
  have houter : IntervalIntegrable
      (fun φ => ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * ‖C φ θ‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi) := by
    apply ContinuousOn.intervalIntegrable
    simpa [Set.uIcc_of_le hphysical] using
      berryContinuousOn_interval_parametric_integral
        (fun φ θ => Real.sin θ * ‖C φ θ‖ ^ 2) hphysical Real.pi_pos.le henergyjoint
  have hpend : ContinuousOn (fun φ => p φ Real.pi) (Set.Icc (0 : ℝ) (2 * Real.pi)) :=
    (hpjoint.comp (continuousOn_id.prodMk continuousOn_const)
      (fun φ hφ => show (φ, Real.pi) ∈ Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi from
        ⟨⟨(hsub hφ).1.le, (hsub hφ).2.le⟩, Real.pi_pos.le, le_rfl⟩))
  obtain ⟨Q, hQcont, hQ⟩ := berryMatrix_transport_endpoint_deriv_continuous
    p a db hlr Real.pi_pos.le ha hdb haderiv hpstart hp hskew hpunit
  let M := fun φ => (p 0 Real.pi)ᴴ * p φ Real.pi
  let dM := fun φ => (p 0 Real.pi)ᴴ * Q φ
  let velocity := fun φ => (M φ)ᴴ * dM φ
  have hM : ContinuousOn M (Set.Icc (0 : ℝ) (2 * Real.pi)) :=
    continuousOn_const.mul hpend
  have hdM : Continuous dM := continuous_const.mul hQcont
  have hMderiv (φ : ℝ) (hφ : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi)) :
      HasDerivAt M (dM φ) φ := (hQ φ (hsub hφ)).const_mul ((p 0 Real.pi)ᴴ)
  have hvar (φ : ℝ) (hφ : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi)) :
      velocity φ = ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ • ((P φ θ)ᴴ * C φ θ * P φ θ) := by
    have hpcont : ContinuousOn (p φ) (Set.Icc (0 : ℝ) Real.pi) :=
      HasDerivAt.continuousOn (hp φ ⟨(hsub hφ).1.le, (hsub hφ).2.le⟩)
    have hFcont : ContinuousOn (F φ) (Set.Icc (0 : ℝ) Real.pi) :=
      hF.comp (continuousOn_const.prodMk continuousOn_id)
        (fun θ hθ => show (φ, θ) ∈
          Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (0 : ℝ) Real.pi from ⟨hφ, hθ⟩)
    have hfcont : ContinuousOn (fun θ => (p φ θ)ᴴ * F φ θ * p φ θ)
        (Set.Icc (0 : ℝ) Real.pi) := (hpcont.star.mul hFcont).mul hpcont
    obtain ⟨q, _, hq, hv⟩ :=
      berryTheta_constructed_transport_curvature_variation p a b da db F h0 (hsub hφ)
        ha hdb haderiv hpstart hp hskew hfcont
        (hb φ hφ) (hcurv φ hφ) (hpoles φ hφ)
    have heq : dM φ = (p 0 Real.pi)ᴴ * q Real.pi := (hMderiv φ hφ).unique hq
    calc
      velocity φ = ∫ θ in (0 : ℝ)..Real.pi,
          Real.sin θ • ((p φ θ)ᴴ * F φ θ * p φ θ) := by
        simpa only [velocity, M, heq] using hv
      _ = ∫ θ in (0 : ℝ)..Real.pi,
          Real.sin θ • ((P φ θ)ᴴ * C φ θ * P φ θ) := by
        apply intervalIntegral.integral_congr
        intro θ hθ
        have hθ' : θ ∈ Set.Icc (0 : ℝ) Real.pi := by
          simpa [Set.uIcc_of_le Real.pi_pos.le] using hθ
        simp only [hPeq φ hφ θ hθ', hCeq φ hφ θ hθ']
  have hbound := berryTheta_central_energy_strict_from_nontrivial_det_loop γ hdet M dM velocity
    hpath hM hdM (fun φ hφ => hMderiv φ (Set.Ioo_subset_Icc_self hφ))
    (fun _ _ => rfl) hmid C P hc hf houter hvar
    (by
      intro φ hφ θ hθ
      rw [hPeq φ hφ θ hθ]
      exact hpunit φ ⟨(hsub hφ).1.le, (hsub hφ).2.le⟩ θ hθ)
  have henergy :
      (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖C φ θ‖ ^ 2) =
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖F φ θ‖ ^ 2 := by
    apply intervalIntegral.integral_congr
    intro φ hφ
    have hφ' : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi) := by
      simpa [Set.uIcc_of_le hphysical] using hφ
    apply intervalIntegral.integral_congr
    intro θ hθ
    have hθ' : θ ∈ Set.Icc (0 : ℝ) Real.pi := by
      simpa [Set.uIcc_of_le Real.pi_pos.le] using hθ
    simp only [hCeq φ hφ' θ hθ']
  exact henergy ▸ hbound

/-- Continuous skew-adjoint angular coefficients construct the transport
family; winding and the central midpoint remain explicit hypotheses. -/
theorem berryTheta_central_energy_strict_from_regular_coefficients
    (a b da db F : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
    (hF : ContinuousOn (fun z : ℝ × ℝ => F z.1 z.2)
      (Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (ha : ContinuousOn (fun z : ℝ × ℝ => a z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (hdb : ContinuousOn (fun z : ℝ × ℝ => db z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (fun y => a y θ) (db φ θ) φ)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      (a φ θ)ᴴ = -a φ θ)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (b φ) (da φ θ) θ)
    (hcurv : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
        da φ θ - db φ θ + a φ θ * b φ θ - b φ θ * a φ θ =
          Real.sin θ • F φ θ)
    (hpoles : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      b φ 0 = 0 ∧ b φ Real.pi = 0) :
    ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2)
        (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi) ∧
      (∀ φ ∈ Set.Icc l r, p φ 0 = 1 ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
          HasDerivAt (p φ) (-(a φ θ * p φ θ)) θ) ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1)) ∧
      ∀ γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1,
        (¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
          (Path.refl (unitaryMatrixDet 1))) →
        (∀ t : unitInterval, (p 0 Real.pi)ᴴ * p ((2 * Real.pi) * t) Real.pi =
          (γ t : Matrix (Fin 432) (Fin 432) ℂ)) →
        (p 0 Real.pi)ᴴ * p Real.pi Real.pi =
          Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
        Real.pi + Real.pi * (431 / 432) <
          ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
            Real.sin θ * ‖F φ θ‖ ^ 2 := by
  obtain ⟨p, hpcont, hp⟩ :=
    berryMatrix_transport_continuous_family_exists a (Set.Icc l r) Real.pi_pos.le
      isCompact_Icc ha hskew
  refine ⟨p, hpcont, hp, ?_⟩
  intro γ hdet hpath hmid
  exact berryTheta_central_energy_strict_from_regular_transport γ hdet p a b da db F
    hl hr hpath hmid hF ha hdb haderiv
    (fun φ hφ => (hp φ hφ).1) (fun φ hφ => (hp φ hφ).2.1)
    hskew hb hcurv hpoles

/-- The strict central bound from polar-angle transport equations, including
the based-lune endpoint identity and the non-Abelian curvature commutator. -/
theorem berryTheta_central_energy_strict_from_local_transport
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hdet : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)))
    (p q a b da db F : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hpath : ∀ t : unitInterval,
      (p 0 Real.pi)ᴴ * p ((2 * Real.pi) * t) Real.pi =
        (γ t : Matrix (Fin 432) (Fin 432) ℂ))
    (hM : ContinuousOn (fun φ => (p 0 Real.pi)ᴴ * p φ Real.pi)
      (Set.Icc (0 : ℝ) (2 * Real.pi)))
    (hdM : Continuous (fun φ => (p 0 Real.pi)ᴴ * q φ Real.pi))
    (hmid : (p 0 Real.pi)ᴴ * p Real.pi Real.pi =
      Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1)
    (hc : ∀ φ, Continuous (F φ))
    (hf : ∀ φ, Continuous (fun θ => (p φ θ)ᴴ * F φ θ * p φ θ))
    (houter : IntervalIntegrable
      (fun φ => ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * ‖F φ θ‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi))
    (hp : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
        HasDerivAt (p φ) (-(a φ θ * p φ θ)) θ)
    (hskew : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, (a φ θ)ᴴ = -a φ θ)
    (hq : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
        HasDerivAt (q φ) (-(db φ θ * p φ θ) - a φ θ * q φ θ) θ)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, HasDerivAt (b φ) (da φ θ) θ)
    (hcurv : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
        da φ θ - db φ θ + a φ θ * b φ θ - b φ θ * a φ θ =
          Real.sin θ • F φ θ)
    (hstart : ∀ φ, p φ 0 = 1)
    (hendDeriv : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      HasDerivAt (fun s => p s Real.pi) (q φ Real.pi) φ)
    (hstartDeriv : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      HasDerivAt (fun s => p s 0) (q φ 0) φ)
    (hpoles : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      b φ 0 = 0 ∧ b φ Real.pi = 0) :
    Real.pi + Real.pi * (431 / 432) <
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖F φ θ‖ ^ 2 := by
  have hzero : (0 : ℝ) ∈ Set.Icc 0 (2 * Real.pi) := by
    exact ⟨le_rfl, mul_nonneg (by norm_num) Real.pi_pos.le⟩
  have href : p 0 Real.pi * (p 0 Real.pi)ᴴ = 1 :=
    berryTheta_transport_unitary (p 0) (a 0) (hp 0 hzero) (hskew 0 hzero)
      (hstart 0) Real.pi ⟨Real.pi_pos.le, le_rfl⟩
  let M := fun φ => (p 0 Real.pi)ᴴ * p φ Real.pi
  let dM := fun φ => (p 0 Real.pi)ᴴ * q φ Real.pi
  let velocity := fun φ => (M φ)ᴴ * dM φ
  have hlune (φ : ℝ) (hφ : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi)) :
      HasDerivAt M (dM φ) φ ∧
      velocity φ =
        ((p φ Real.pi)ᴴ * b φ Real.pi * p φ Real.pi + (p φ Real.pi)ᴴ * q φ Real.pi) -
        ((p φ 0)ᴴ * b φ 0 * p φ 0 + (p φ 0)ᴴ * q φ 0) :=
    berryTheta_lune_derivative_and_endpoint p q b φ href (hendDeriv φ hφ)
      hstart (hstartDeriv φ hφ) (hpoles φ hφ)
  have hlocal (φ : ℝ) (hφ : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi)) :
      velocity φ = ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ • ((p φ θ)ᴴ * F φ θ * p φ θ) ∧
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1 :=
    berryTheta_local_connection_variation (p φ) (q φ) (a φ) (b φ) (da φ) (db φ)
      (F φ) (velocity φ) (hf φ).continuousOn (hp φ hφ) (hskew φ hφ) (hq φ hφ)
      (hb φ hφ) (hcurv φ hφ) (hstart φ) (hlune φ hφ).2
  exact berryTheta_central_energy_strict_from_nontrivial_det_loop γ hdet M dM velocity
    hpath hM hdM
    (fun φ hφ => (hlune φ (Set.Ioo_subset_Icc_self hφ)).1)
    (fun _ _ => rfl) hmid F p hc hf houter
    (fun φ hφ => (hlocal φ hφ).1) (fun φ hφ => (hlocal φ hφ).2)

end
end CHO
