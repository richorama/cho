module

public import CHO.BerryBundledCurvature
public import CHO.BerryCentralRotation

@[expose] public section

noncomputable section
open Filter IsManifold Set
open scoped ContDiff Manifold Matrix Matrix.Norms.Frobenius Topology
namespace CHO

local instance berryBundledTransportTopology (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _
          Matrix.frobeniusNormedAddCommGroup)))

local notation "M" => Matrix (Fin 432) (Fin 432) ℂ
local notation "I" => 𝓘(ℝ, ℝ × ℝ)

/-- The meridian as a curve in the actual base of the Berry bundle. -/
def berryBundledMeridian (φ θ : ℝ) : BlochSphere :=
  ⟨berryTheta_sphere θ φ, berryCartesianSphere_equation _
    (berryTheta_sphere_mem_cartesian θ φ)⟩

theorem berryBundledMeridian_tangent (b : Bool) (φ θ : ℝ)
    (hb : berryTheta_sphere θ φ ∈ berryCartesianChart b) :
    mfderiv 𝓘(ℝ, ℝ) I (berryBundledMeridian φ) θ (1 : ℝ) =
      mfderiv I I (berryStereographicChart b).symm
        (berryStereographicCoordinates b (berryTheta_sphere θ φ))
        (fderiv ℝ (berryStereographicCoordinates b) (berryTheta_sphere θ φ)
          (berryTheta_meridian θ φ)) := by
  let c := fun t => berryTheta_sphere t φ
  let r := (berryStereographicChart b).symm
  let x := berryStereographicCoordinates b ∘ c
  let w := fderiv ℝ (berryStereographicCoordinates b) (c θ) (berryTheta_meridian θ φ)
  have hc : HasDerivAt c (berryTheta_meridian θ φ) θ := berryTheta_sphere_meridian_deriv θ φ
  have hd : DifferentiableAt ℝ (berryStereographicCoordinates b) (c θ) :=
    ((berryStereographicCoordinates_smooth b).contDiffAt
      ((berryCartesianChart_open b).mem_nhds hb)).differentiableAt (by simp)
  have hx : HasDerivAt x w θ := hd.hasFDerivAt.comp_hasDerivAt θ hc
  have hr : ContMDiffAt I I ∞ r (x θ) :=
    contMDiffAt_symm_of_mem_maximalAtlas (subset_maximalAtlas
      (show berryStereographicChart b ∈ atlas (ℝ × ℝ) BlochSphere from mem_range_self b)) (mem_univ _)
  have he : berryBundledMeridian φ =ᶠ[𝓝 θ] r ∘ x := by
    filter_upwards [hc.continuousAt.eventually ((berryCartesianChart_open b).mem_nhds hb)] with t ht
    exact ((berryStereographicChart b).left_inv (show berryBundledMeridian φ t ∈
      (berryStereographicChart b).source from ht)).symm
  have hmf : mfderiv 𝓘(ℝ, ℝ) I (berryBundledMeridian φ) θ =
      mfderiv 𝓘(ℝ, ℝ) I (r ∘ x) θ := he.mfderiv_eq
  have hx₁ : mfderiv 𝓘(ℝ, ℝ) I x θ (1 : ℝ) = w := by
    rw [mfderiv_eq_fderiv]
    change (fderiv ℝ x θ) 1 = w
    rw [hx.hasFDerivAt.fderiv]
    simp
  change mfderiv 𝓘(ℝ, ℝ) I (berryBundledMeridian φ) θ (1 : ℝ) = mfderiv I I r (x θ) w
  have hchain : mfderiv 𝓘(ℝ, ℝ) I (r ∘ x) θ (1 : ℝ) =
      mfderiv I I r (x θ) (mfderiv 𝓘(ℝ, ℝ) I x θ (1 : ℝ)) :=
    mfderiv_comp_apply θ (hr.mdifferentiableAt (by simp))
      (mdifferentiableAt_iff_differentiableAt.mpr hx.differentiableAt) (1 : ℝ)
  have hw := congrArg (fun z : ℝ × ℝ => (mfderiv I I r (x θ) z : ℝ × ℝ)) hx₁
  exact (DFunLike.congr_fun hmf (1 : ℝ)).trans (hchain.trans hw)

/-- Convert polar coordinates along a meridian to the fixed stereographic
frame `b`. Only the germ inside that chart is used. -/
def berryMeridianChartGauge (b : Bool) (φ θ : ℝ) : M :=
  (berryCartesianCarrierFrame b (berryTheta_sphere θ φ))ᴴ * BerryBundle.polarCarrierFrame θ φ

theorem berryMeridianChartGauge_transition (φ θ : ℝ)
    (hp : berryTheta_sphere θ φ ∈ berryCartesianChart false ∩ berryCartesianChart true) :
    let p : BlochSphere := ⟨berryTheta_sphere θ φ, berryCartesianSphere_equation _
      (berryTheta_sphere_mem_cartesian θ φ)⟩
    berryMeridianChartGauge true φ θ =
      berryCartesianCarrierGauge p * berryMeridianChartGauge false φ θ := by
  let p : BlochSphere := ⟨berryTheta_sphere θ φ, berryCartesianSphere_equation _
    (berryTheta_sphere_mem_cartesian θ φ)⟩
  let W := berryCartesianCarrierGauge p
  let G := BerryBundle.polarCarrierFrame θ φ
  change (berryCartesianCarrierFrame true p.1)ᴴ * G =
    W * ((berryCartesianCarrierFrame false p.1)ᴴ * G)
  rw [berryCartesianCarrierFrame_overlap p hp, Matrix.conjTranspose_mul,
    ← Matrix.mul_assoc W, ← Matrix.mul_assoc W, berryCartesianCarrierGauge_unitary p hp, Matrix.one_mul]

theorem berryMeridianChartGauge_poles (b : Bool) (φ ψ : ℝ) :
    berryMeridianChartGauge b φ 0 = berryMeridianChartGauge b ψ 0 ∧
      berryMeridianChartGauge b φ Real.pi = berryMeridianChartGauge b ψ Real.pi := by
  have ⟨hn, hs⟩ := berryMeridian_pole_frames φ ψ
  unfold berryMeridianChartGauge
  constructor
  · rw [hn]
    simp [berryTheta_sphere]
  · rw [hs]
    simp [berryTheta_sphere]

/-- In the actual south-pole chart both meridians use the same endpoint
frame, so composing their matrices introduces no gauge factor. -/
theorem berryBundledMeridian_loop_product (P Q : M) :
    (berryMeridianChartGauge true 0 Real.pi * P)ᴴ *
      (berryMeridianChartGauge true Real.pi Real.pi * Q) = Pᴴ * Q := by
  let W := berryMeridianChartGauge true 0 Real.pi
  have hb : berryTheta_sphere Real.pi 0 ∈ berryCartesianChart true := by
    norm_num [berryTheta_sphere, berryCartesianChart]
  have hW : W * Wᴴ = 1 := (berryCartesianCarrierFrame_polar_change true Real.pi 0 hb).2
  rw [(berryMeridianChartGauge_poles true Real.pi 0).2]
  change (W * P)ᴴ * (W * Q) = _
  rw [Matrix.conjTranspose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc Wᴴ,
    mul_eq_one_comm.mp hW, Matrix.one_mul]

/-- Evaluate the actual bundled derivative of each constant basis section
along the meridian tangent, in the chosen stereographic frame. -/
def BerryBundledCovariantDerivative.meridianFrameAction (cov : BerryBundledCovariantDerivative)
    (b : Bool) (φ θ : ℝ) : M :=
  let p := berryTheta_sphere θ φ
  let x := berryStereographicCoordinates b p
  let w := fderiv ℝ (berryStereographicCoordinates b) p (berryTheta_meridian θ φ)
  Matrix.of fun i j => cov.chartDerivative b w (fun _ => Pi.single j 1) x i

theorem BerryBundledCovariantDerivative.meridianFrameAction_eq {cov : BerryBundledCovariantDerivative}
    (hu : cov.IsUnitary) (b : Bool) (φ θ : ℝ) :
    cov.meridianFrameAction b φ θ =
      cov.chartCoefficient b (berryStereographicCoordinates b (berryTheta_sphere θ φ))
        (fderiv ℝ (berryStereographicCoordinates b) (berryTheta_sphere θ φ)
          (berryTheta_meridian θ φ)) := by
  ext i j
  unfold BerryBundledCovariantDerivative.meridianFrameAction
  rw [Matrix.of_apply, cov.chartDerivative_eq hu b _ (differentiableAt_const (Pi.single j 1 : Fin 432 → ℂ)),
    fderiv_const_apply, zero_apply, zero_add]
  exact congrFun (Matrix.mulVec_single_one _ j) i

theorem BerryBundledCovariantDerivative.meridianFrameAction_apply
    (cov : BerryBundledCovariantDerivative) (b : Bool) (φ θ : ℝ)
    (hb : berryTheta_sphere θ φ ∈ berryCartesianChart b) (i j : Fin 432) :
    let p := berryBundledMeridian φ θ
    cov.meridianFrameAction b φ θ i j = berryFiberCoordinates b p
      (cov.toFun (BerryBundle.realCarrierChartSection b (fun _ => Pi.single j 1)) p
        (mfderiv 𝓘(ℝ, ℝ) I (berryBundledMeridian φ) θ (1 : ℝ))) i := by
  dsimp only
  unfold BerryBundledCovariantDerivative.meridianFrameAction BerryBundledCovariantDerivative.chartDerivative
  rw [berryBundledMeridian_tangent b φ θ hb]
  have h := (berryStereographicChart b).left_inv (show berryBundledMeridian φ θ ∈
    (berryStereographicChart b).source from hb)
  change berryFiberCoordinates b _ (cov.toFun _ _ _) i = _
  rw [show (berryStereographicChart b).symm
    (berryStereographicCoordinates b (berryTheta_sphere θ φ)) = berryBundledMeridian φ θ from h]

/-- A lift expressed in the polar frame is parallel if its coordinates in
every chart containing the point have zero covariant derivative there.
The zeroth-order term is evaluated by the bundled operator on constant
sections, not defined by the previously constructed polar transport. -/
def BerryBundledCovariantDerivative.ParallelMeridian (cov : BerryBundledCovariantDerivative)
    (φ : ℝ) (P : ℝ → M) : Prop :=
  ∀ θ ∈ Icc (0 : ℝ) Real.pi, ∀ b, berryTheta_sphere θ φ ∈ berryCartesianChart b →
    DifferentiableAt ℝ P θ ∧
      HasDerivAt (fun t => berryMeridianChartGauge b φ t * P t)
        (-(cov.meridianFrameAction b φ θ * (berryMeridianChartGauge b φ θ * P θ))) θ

private theorem berryBundledMeridian_horizontal
    (a : BerryStereographicConnection) (b : Bool) (φ θ : ℝ) (P : ℝ → M)
    {X : M} (hP : HasDerivAt P X θ)
    (hb : berryTheta_sphere θ φ ∈ berryCartesianChart b) :
    HasDerivAt (fun t => berryMeridianChartGauge b φ t * P t)
      (-(a.coefficient b (berryStereographicCoordinates b (berryTheta_sphere θ φ))
        (fderiv ℝ (berryStereographicCoordinates b) (berryTheta_sphere θ φ)
          (berryTheta_meridian θ φ)) * (berryMeridianChartGauge b φ θ * P θ))) θ ↔
    HasDerivAt P (-(a.polarMeridian φ θ * P θ)) θ := by
  obtain ⟨A, _, _, hA⟩ := a.ambient_realization
  let c := fun t => berryTheta_sphere t φ
  let v := berryTheta_meridian θ φ
  let x := berryStereographicCoordinates b ∘ c
  let w := fderiv ℝ (berryStereographicCoordinates b) (c θ) v
  let F := berryStereographicReferenceFrame b ∘ x
  let F₀ := berryCartesianCarrierFrame b ∘ c
  let γ := berryStereographicInverse b ∘ x
  let G := fun t => BerryBundle.polarCarrierFrame t φ
  let Y := BerryBundle.polarCarrierTheta θ φ
  let W := berryMeridianChartGauge b φ
  let U := fun t => W t * P t
  have hc : HasDerivAt c v θ := berryTheta_sphere_meridian_deriv θ φ
  have hcd : DifferentiableAt ℝ (berryStereographicCoordinates b) (c θ) :=
    ((berryStereographicCoordinates_smooth b).contDiffAt
      ((berryCartesianChart_open b).mem_nhds hb)).differentiableAt (by simp)
  have hx : HasDerivAt x w θ :=
    hcd.hasFDerivAt.comp_hasDerivAt θ hc
  have hF₀ := (((berryCartesianCarrierFrame_smooth b).contDiffAt
    ((berryCartesianChart_open b).mem_nhds hb)).differentiableAt (by simp)).hasFDerivAt.comp_hasDerivAt θ hc
  have hG : HasDerivAt G Y θ := BerryBundle.polarCarrierFrame_theta_deriv θ φ
  have hW := berryMatrix_deriv_mul _ _ _ _ θ (berryMatrix_deriv_adjoint _ _ θ hF₀) hG
  have hU := berryMatrix_deriv_mul _ P _ X θ hW hP
  have hmat := a.parallel_iff A hA b x U θ w _ hx hU
  change (F θ)ᴴ * (deriv (fun s => F s * U s) θ + A (γ θ) (deriv γ θ) * (F θ * U θ)) = 0 ↔ _ at hmat
  have hmem : ∀ᶠ t in 𝓝 θ, c t ∈ berryCartesianChart b :=
    hc.continuousAt.eventually ((berryCartesianChart_open b).mem_nhds hb)
  have hγ : γ =ᶠ[𝓝 θ] c := by
    filter_upwards [hmem] with t ht
    let p : BlochSphere := ⟨c t, berryCartesianSphere_equation _
      (berryTheta_sphere_mem_cartesian t φ)⟩
    exact berryStereographicInverse_coordinates b p ht
  have hF : F =ᶠ[𝓝 θ] F₀ := hγ.mono (fun _ ht => congrArg (berryCartesianCarrierFrame b) ht)
  have hFU : (fun t => F t * U t) =ᶠ[𝓝 θ] fun t => G t * P t := by
    filter_upwards [hmem, hF] with t ht htF
    have hg : G t = F₀ t * W t := (berryCartesianCarrierFrame_polar_change b t φ ht).1
    change F t * (W t * P t) = G t * P t
    rw [htF, hg, Matrix.mul_assoc]
  have htF := hF.eq_of_nhds
  have htγ := hγ.eq_of_nhds
  have hG₀ : G θ = F₀ θ * W θ := (berryCartesianCarrierFrame_polar_change b θ φ hb).1
  have hW₀ : W θ * (W θ)ᴴ = 1 := (berryCartesianCarrierFrame_polar_change b θ φ hb).2
  rw [hFU.deriv_eq, hγ.deriv_eq, hc.deriv, hFU.eq_of_nhds, htF, htγ] at hmat
  let R := deriv (fun t => G t * P t) θ + A (c θ) v * (G θ * P θ)
  have hres : (F₀ θ)ᴴ * R = 0 ↔ (G θ)ᴴ * R = 0 := by
    rw [hG₀, Matrix.conjTranspose_mul, Matrix.mul_assoc]
    constructor
    · intro h
      rw [h, Matrix.mul_zero]
    · intro h
      have he := congrArg (fun Z => W θ * Z) h
      simpa only [← Matrix.mul_assoc, hW₀, Matrix.one_mul, Matrix.mul_zero] using he
  have hpolar : (G θ)ᴴ * R = 0 ↔ X = -(a.polarMeridian φ θ * P θ) := by
    have hprod := berryMatrix_deriv_mul G P Y X θ hG hP
    have hone : (G θ)ᴴ * G θ = 1 := BerryBundle.polarCarrierFrame_orthonormal θ φ
    have hcoef : a.polarMeridian φ θ = (G θ)ᴴ * (Y + A (c θ) v * G θ) :=
      a.polarMeridian_eq_projected A hA φ θ
    change (G θ)ᴴ * (deriv (fun t => G t * P t) θ + A (c θ) v * (G θ * P θ)) = 0 ↔ _
    rw [hprod.deriv, hcoef]
    have hcalc :
        (G θ)ᴴ * (Y * P θ + G θ * X + A (c θ) v * (G θ * P θ)) =
          ((G θ)ᴴ * (Y + A (c θ) v * G θ)) * P θ + X := by
      simp only [Matrix.add_mul, Matrix.mul_add, ← Matrix.mul_assoc, hone, Matrix.one_mul]
      abel
    rw [hcalc]
    exact ⟨eq_neg_of_add_eq_zero_right, fun h => by rw [h, add_neg_cancel]⟩
  change HasDerivAt U (-(a.coefficient b (x θ) w * U θ)) θ ↔ _
  exact ⟨fun h => (hpolar.mp (hres.mp (hmat.mpr (hU.unique h)))) ▸ hP,
    fun h => (hmat.mp (hres.mpr (hpolar.mpr (hP.unique h)))) ▸ hU⟩

/-- The bundled horizontal-lift condition is exactly the polar ODE used
by the energy bound, independently of chart selection and ambient lift. -/
theorem BerryBundledCovariantDerivative.parallelMeridian_iff
    {cov : BerryBundledCovariantDerivative}
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞]
    (hu : cov.IsUnitary) (φ : ℝ) (P : ℝ → M) :
    cov.ParallelMeridian φ P ↔
      ∀ θ ∈ Icc (0 : ℝ) Real.pi,
        HasDerivAt P (-((cov.toStereographic hu).polarMeridian φ θ * P θ)) θ := by
  let a := cov.toStereographic hu
  constructor
  · intro h θ hθ
    obtain ⟨b, hb⟩ := Set.mem_iUnion.mp
      (berryCartesianChart_cover (berryTheta_sphere_mem_cartesian θ φ))
    obtain ⟨hd, hhor⟩ := h θ hθ b hb
    rw [cov.meridianFrameAction_eq hu] at hhor
    exact (berryBundledMeridian_horizontal a b φ θ P hd.hasDerivAt hb).mp hhor
  · intro h θ hθ b hb
    have hd := h θ hθ
    refine ⟨hd.differentiableAt, ?_⟩
    rw [cov.meridianFrameAction_eq hu]
    exact (berryBundledMeridian_horizontal a b φ θ P hd hb).mpr hd

/-- Unit-normalized bundled parallel transport exists on both required
meridians, and stays unitary up to and including the poles. -/
theorem BerryBundledCovariantDerivative.exists_parallelMeridian
    {cov : BerryBundledCovariantDerivative}
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞]
    (hu : cov.IsUnitary) (φ : ℝ) (hφ : φ ∈ Icc (-1 : ℝ) (2 * Real.pi + 1)) :
    ∃ P : ℝ → M, P 0 = 1 ∧ cov.ParallelMeridian φ P ∧
      ∀ θ ∈ Icc (0 : ℝ) Real.pi, P θ * (P θ)ᴴ = 1 := by
  obtain ⟨P, _, hP, _⟩ := (cov.toStereographic hu).transport_and_central_bound
  obtain ⟨h0, hd, hU⟩ := hP φ hφ
  exact ⟨P φ, h0, (cov.parallelMeridian_iff hu φ (P φ)).mpr hd, hU⟩

/-- For every normalized lift the adjoint is its inverse, so the adjoint
in the two-meridian loop product gives the return transport. -/
theorem BerryBundledCovariantDerivative.parallelMeridian_unitary
    {cov : BerryBundledCovariantDerivative}
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞]
    (hu : cov.IsUnitary) (φ : ℝ) (hφ : φ ∈ Icc (-1 : ℝ) (2 * Real.pi + 1))
    (P : ℝ → M) (h₀ : P 0 = 1) (hP : cov.ParallelMeridian φ P)
    {θ : ℝ} (hθ : θ ∈ Icc (0 : ℝ) Real.pi) : P θ * (P θ)ᴴ = 1 := by
  let a := cov.toStereographic hu
  obtain ⟨A, _, hs, hc⟩ := a.ambient_realization
  have hskew (t : ℝ) : (a.polarMeridian φ t)ᴴ = -a.polarMeridian φ t := by
    rw [a.polarMeridian_eq_projected A hc]
    simpa only [berryProjectedPolarMeridian, Matrix.mul_add, Matrix.mul_assoc] using
      (BerryBundle.polarCarrierFrame_perturbed_skew t φ
        (A (berryTheta_sphere t φ) (berryTheta_meridian t φ))
        (A (berryTheta_sphere t φ) (berryTheta_longitude t φ)) (hs _ _) (hs _ _)).1
  obtain ⟨Q, hQ₀, hQ, hU⟩ := cov.exists_parallelMeridian hu φ hφ
  have hp := (cov.parallelMeridian_iff hu φ P).mp hP
  have hq := (cov.parallelMeridian_iff hu φ Q).mp hQ
  have hmem {t : ℝ} (ht : t ∈ uIcc (0 : ℝ) θ) : t ∈ Icc (0 : ℝ) Real.pi := by
    rw [uIcc_of_le hθ.1] at ht
    exact ⟨ht.1, ht.2.trans hθ.2⟩
  have he := berryLocal_transport_unique Q P (a.polarMeridian φ) 0 θ
    (fun t ht => hq t (hmem ht)) (fun t ht => hp t (hmem ht))
    (fun t _ => hskew t) (hQ₀.trans h₀.symm) (by simp [hQ₀]) (hU θ hθ)
  rw [← he]
  exact hU θ hθ

/-- Holonomy along the two-meridian loop, defined by parallel lifts of the
bundled derivative. The endpoint matrices use the common pole frames. -/
def BerryBundledCovariantDerivative.HasCentralMeridianHolonomy
    (cov : BerryBundledCovariantDerivative) : Prop :=
  ∃ P Q : ℝ → M,
    P 0 = 1 ∧ Q 0 = 1 ∧ cov.ParallelMeridian 0 P ∧ cov.ParallelMeridian Real.pi Q ∧
      (P Real.pi)ᴴ * Q Real.pi = Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1

theorem BerryBundledCovariantDerivative.hasCentralMeridianHolonomy_iff
    {cov : BerryBundledCovariantDerivative}
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞] (hu : cov.IsUnitary) :
    cov.HasCentralMeridianHolonomy ↔ (cov.toStereographic hu).HasCentralMeridianHolonomy := by
  simp only [BerryBundledCovariantDerivative.HasCentralMeridianHolonomy,
    BerryStereographicConnection.HasCentralMeridianHolonomy, cov.parallelMeridian_iff hu]

/-- The strict Yang--Mills bound for smooth unitary bundled covariant
derivatives with the prescribed central two-meridian holonomy. -/
theorem BerryBundledCovariantDerivative.energy_strict_of_centralMeridianHolonomy
    {cov : BerryBundledCovariantDerivative}
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞]
    (hu : cov.IsUnitary) (h : cov.HasCentralMeridianHolonomy) :
    Real.pi + Real.pi * (431 / 432) < cov.energy := by
  rw [cov.energy_eq hu]
  exact (cov.toStereographic hu).energy_strict_of_centralMeridianHolonomy
    ((cov.hasCentralMeridianHolonomy_iff hu).mp h)

end CHO
