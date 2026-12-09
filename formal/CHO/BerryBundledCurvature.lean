module

public import CHO.BerryBundledConnection
public import CHO.BerryCartesianCurvature

@[expose] public section

noncomputable section
open Bundle Filter IsManifold Set
open scoped ContDiff Manifold Matrix Matrix.Norms.Frobenius Topology
namespace CHO

local instance berryBundledCurvatureTopology (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _
          Matrix.frobeniusNormedAddCommGroup)))

local notation "I" => 𝓘(ℝ, ℝ × ℝ)
local notation "F" => BerryBundle.CarrierModel
local notation "V" => (Fin 432 → ℂ)
local notation "E" => BerryBundle.realCore.Fiber ×ᵇ Bundle.Trivial BlochSphere (Fin 431 → ℂ)

/-- Lift a coordinate function to a section in stereographic frame `b`.
The value outside the chart is irrelevant to the local derivative. -/
def BerryBundle.realCarrierChartSection (b : Bool) (f : (ℝ × ℝ) → V) (p : BlochSphere) : E p :=
  BerryBundle.realCarrierConstant b (berryColumnCoordinates.symm (f (berryStereographicChart b p))) p

theorem BerryBundle.realCarrierChartSection_coordinates (b : Bool) (f : (ℝ × ℝ) → V)
    {p : BlochSphere} (hp : p ∈ (berryStereographicChart b).source) :
    berryFiberCoordinates b p (BerryBundle.realCarrierChartSection b f p) =
      f (berryStereographicChart b p) := by
  have hp' : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet := by
    rwa [BerryBundle.realCarrierTrivialization_baseSet]
  unfold berryFiberCoordinates BerryBundle.realCarrierChartSection BerryBundle.realCarrierConstant
  rw [Trivialization.continuousLinearMapAt_symmL _ hp', ContinuousLinearEquiv.apply_symm_apply]

private theorem berryChartSection_differentiable (b : Bool) (f : (ℝ × ℝ) → V) (x : ℝ × ℝ)
    (hf : DifferentiableAt ℝ f x) :
    MDifferentiableAt I ((I).prod 𝓘(ℝ, F))
      (fun p => TotalSpace.mk' F p (BerryBundle.realCarrierChartSection b f p))
      ((berryStereographicChart b).symm x) := by
  let c := berryStereographicChart b
  let e := BerryBundle.realCarrierTrivialization b
  let p := c.symm x
  have hp : p ∈ c.source := c.mapsTo_symm (mem_univ x)
  have he : p ∈ e.baseSet := by rw [BerryBundle.realCarrierTrivialization_baseSet]; exact hp
  have hx : c p = x := c.right_inv (mem_univ x)
  have hc : ContMDiffAt I I ∞ c p :=
    contMDiffAt_of_mem_maximalAtlas (subset_maximalAtlas
      (show c ∈ atlas (ℝ × ℝ) BlochSphere from mem_range_self b)) hp
  have hf' : MDifferentiableAt I 𝓘(ℝ, V) f (c p) := by
    rw [hx, mdifferentiableAt_iff_differentiableAt]
    exact hf
  apply (e.mdifferentiableAt_section_iff I _ he).mpr
  apply ((berryColumnCoordinates.symm.toContinuousLinearMap.contDiff.contMDiff.mdifferentiableAt
    (by simp : (∞ : ℕ∞ω) ≠ 0)).comp p (hf'.comp p (hc.mdifferentiableAt (by simp)))).congr_of_eventuallyEq
  filter_upwards [e.open_baseSet.mem_nhds he] with q hq
  change (e (TotalSpace.mk' F q (e.symmL ℝ q (berryColumnCoordinates.symm (f (c q)))))).2 = _
  rw [e.symmL_apply hq, e.apply_mk_symm hq]
  rfl

/-- Apply the bundled derivative in the constant coordinate direction `w`
to the section represented by `f`, returning the resulting coordinates. -/
def BerryBundledCovariantDerivative.chartDerivative (cov : BerryBundledCovariantDerivative)
    (b : Bool) (w : ℝ × ℝ) (f : (ℝ × ℝ) → V) (x : ℝ × ℝ) : V :=
  let r := (berryStereographicChart b).symm
  berryFiberCoordinates b (r x) (cov.toFun (BerryBundle.realCarrierChartSection b f) (r x)
    (mfderiv I I r x w))

theorem BerryBundledCovariantDerivative.chartDerivative_eq {cov : BerryBundledCovariantDerivative}
    (hu : cov.IsUnitary) (b : Bool) (w : ℝ × ℝ) {f : (ℝ × ℝ) → V} {x : ℝ × ℝ}
    (hf : DifferentiableAt ℝ f x) :
    cov.chartDerivative b w f x = fderiv ℝ f x w + (cov.chartCoefficient b x w).mulVec (f x) := by
  have h := cov.chart_formula hu b x w (BerryBundle.realCarrierChartSection b f)
    (berryChartSection_differentiable b f x hf)
  dsimp only at h
  have he : (fun y => berryFiberCoordinates b ((berryStereographicChart b).symm y)
    (BerryBundle.realCarrierChartSection b f ((berryStereographicChart b).symm y))) = f := by
    funext y
    let c := berryStereographicChart b
    rw [BerryBundle.realCarrierChartSection_coordinates b f (c.mapsTo_symm (mem_univ y))]
    exact congrArg f (c.right_inv (mem_univ y))
  rw [he] at h
  rw [congrFun he x] at h
  exact h

private def berryMatrixAction : Matrix (Fin 432) (Fin 432) ℂ →L[ℝ] (V →L[ℝ] V) :=
  LinearMap.toContinuousLinearMap
    { toFun := fun M => (M.mulVecLin.restrictScalars ℝ).toContinuousLinearMap
      map_add' := by
        intro M N
        apply ContinuousLinearMap.ext
        exact Matrix.add_mulVec M N
      map_smul' := by
        intro c M
        apply ContinuousLinearMap.ext
        exact Matrix.smul_mulVec c M }

private theorem berryChartDerivative_iterated {cov : BerryBundledCovariantDerivative}
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞]
    (hu : cov.IsUnitary) (b : Bool) (x u v : ℝ × ℝ)
    {f : (ℝ × ℝ) → V} (hf : ContDiff ℝ ∞ f) :
    cov.chartDerivative b u (cov.chartDerivative b v f) x =
      fderiv ℝ (fderiv ℝ f) x u v +
      (fderiv ℝ (cov.chartCoefficient b) x u v).mulVec (f x) +
      (cov.chartCoefficient b x v).mulVec (fderiv ℝ f x u) +
      (cov.chartCoefficient b x u).mulVec (fderiv ℝ f x v) +
      (cov.chartCoefficient b x u * cov.chartCoefficient b x v).mulVec (f x) := by
  let a := cov.chartCoefficient b
  let L := berryMatrixAction
  let D := ContinuousLinearMap.apply ℝ V v
  let B := L.comp (ContinuousLinearMap.apply ℝ (Matrix (Fin 432) (Fin 432) ℂ) v)
  have hg (y : ℝ × ℝ) := hf.differentiable (by simp) y
  have hD := D.hasFDerivAt.comp x
    ((hf.fderiv_right (m := ∞) (by simp)).differentiable (by simp) x).hasFDerivAt
  have hB := B.hasFDerivAt.comp x ((cov.chartCoefficient_smooth b).differentiable (by simp) x).hasFDerivAt
  have hmul := hB.clm_apply (hg x).hasFDerivAt
  have hsum := hD.add hmul
  have he : cov.chartDerivative b v f =
      fun y => D (fderiv ℝ f y) + (B (a y)) (f y) :=
    funext fun y => cov.chartDerivative_eq hu b v (hg y)
  change HasFDerivAt (fun y => D (fderiv ℝ f y) + (B (a y)) (f y)) _ x at hsum
  rw [← he] at hsum
  rw [cov.chartDerivative_eq hu b u hsum.differentiableAt, hsum.fderiv, he]
  change fderiv ℝ (fderiv ℝ f) x u v +
    ((a x v).mulVec (fderiv ℝ f x u) + (fderiv ℝ a x u v).mulVec (f x)) +
    (a x u).mulVec (fderiv ℝ f x v + (a x v).mulVec (f x)) = _
  rw [Matrix.mulVec_add, Matrix.mulVec_mulVec]
  abel

/-- In constant coordinate directions the commutator of the actual bundled
operators acts by the chart curvature on every smooth section. -/
theorem BerryBundledCovariantDerivative.chartCurvature_commutator
    {cov : BerryBundledCovariantDerivative}
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞]
    (hu : cov.IsUnitary) (b : Bool) (x u v : ℝ × ℝ)
    {f : (ℝ × ℝ) → V} (hf : ContDiff ℝ ∞ f) :
    cov.chartDerivative b u (cov.chartDerivative b v f) x -
      cov.chartDerivative b v (cov.chartDerivative b u f) x =
    ((cov.toStereographic hu).curvature b x u v).mulVec (f x) := by
  rw [berryChartDerivative_iterated hu b x u v hf, berryChartDerivative_iterated hu b x v u hf]
  have hsym := (hf.contDiffAt (x := x).isSymmSndFDerivAt (by simp)).eq u v
  rw [hsym]
  simp only [BerryStereographicConnection.curvature, Matrix.sub_mulVec, Matrix.add_mulVec]
  change _ = (fderiv ℝ (cov.chartCoefficient b) x u v).mulVec (f x) -
    (fderiv ℝ (cov.chartCoefficient b) x v u).mulVec (f x) +
    (cov.chartCoefficient b x u * cov.chartCoefficient b x v).mulVec (f x) -
    (cov.chartCoefficient b x v * cov.chartCoefficient b x u).mulVec (f x)
  abel

/-- Matrix of the bundled curvature in constant chart directions, computed
directly from the commutator on sections with constant basis coordinates. -/
def BerryBundledCovariantDerivative.chartCurvature (cov : BerryBundledCovariantDerivative)
    (b : Bool) (x u v : ℝ × ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.of fun i j =>
    let f : (ℝ × ℝ) → V := fun _ => Pi.single j 1
    (cov.chartDerivative b u (cov.chartDerivative b v f) x -
      cov.chartDerivative b v (cov.chartDerivative b u f) x) i

theorem BerryBundledCovariantDerivative.chartCurvature_eq {cov : BerryBundledCovariantDerivative}
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞]
    (hu : cov.IsUnitary) (b : Bool) (x u v : ℝ × ℝ) :
    cov.chartCurvature b x u v = (cov.toStereographic hu).curvature b x u v := by
  ext i j
  have h := cov.chartCurvature_commutator hu b x u v
    (contDiff_const (c := (Pi.single j 1 : V)))
  exact (congrFun h i).trans (congrFun (Matrix.mulVec_single_one _ j) i)

/-- Squared Hilbert--Schmidt norm of the bundled curvature on the oriented
unit meridian and longitude directions in polar coordinates. -/
def BerryBundledCovariantDerivative.polarCurvatureDensity (cov : BerryBundledCovariantDerivative)
    (b : Bool) (θ φ : ℝ) : ℝ :=
  let p := berryTheta_sphere θ φ
  let D := fderiv ℝ (berryStereographicCoordinates b) p
  ‖cov.chartCurvature b (berryStereographicCoordinates b p)
    (D (berryTheta_meridian θ φ)) (D (berryTheta_unit_longitude φ))‖ ^ 2

/-- Yang--Mills energy of the bundled derivative, computed by integrating
the norm of its actual curvature commutator against round area. -/
def BerryBundledCovariantDerivative.energy (cov : BerryBundledCovariantDerivative) : ℝ :=
  ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
    Real.sin θ * cov.polarCurvatureDensity (berryPolarChart θ φ) θ φ

theorem BerryBundledCovariantDerivative.energy_eq {cov : BerryBundledCovariantDerivative}
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞] (hu : cov.IsUnitary) :
    cov.energy = (cov.toStereographic hu).energy := by
  simp only [BerryBundledCovariantDerivative.energy, BerryStereographicConnection.energy,
    BerryBundledCovariantDerivative.polarCurvatureDensity, BerryStereographicConnection.polarDensity,
    cov.chartCurvature_eq hu]

/-- The bundled curvature density does not depend on which stereographic
frame is used at points in the overlap. -/
theorem BerryBundledCovariantDerivative.polarCurvatureDensity_overlap
    {cov : BerryBundledCovariantDerivative}
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞] (hu : cov.IsUnitary)
    (θ φ : ℝ) (hn : berryTheta_sphere θ φ ∈ berryCartesianChart false)
    (hs : berryTheta_sphere θ φ ∈ berryCartesianChart true) :
    cov.polarCurvatureDensity false θ φ = cov.polarCurvatureDensity true θ φ := by
  let a := cov.toStereographic hu
  obtain ⟨A, hA, hskew, ha⟩ := a.ambient_realization
  have h (b : Bool) : cov.polarCurvatureDensity b θ φ = a.polarDensity b θ φ := by
    change cov.polarCurvatureDensity b θ φ = (cov.toStereographic hu).polarDensity b θ φ
    simp only [BerryBundledCovariantDerivative.polarCurvatureDensity,
      BerryStereographicConnection.polarDensity, cov.chartCurvature_eq hu]
  rw [h false, h true, a.polarDensity_eq_projected A hA hskew ha false θ φ hn,
    a.polarDensity_eq_projected A hA hskew ha true θ φ hs]

/-- The bundled curvature energy is the integral against the actual round
area measure of any projected ambient representative of the derivative. -/
theorem BerryBundledCovariantDerivative.energy_eq_roundArea {cov : BerryBundledCovariantDerivative}
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞] (hu : cov.IsUnitary)
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A) (hskew : ∀ p v, (A p v)ᴴ = -A p v)
    (ha : ∀ b x w, berryStereographicProjectedCoefficient A b x w = cov.chartCoefficient b x w) :
    cov.energy = ∫ p, berryAmbientDensity
      (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) p ∂berryRoundArea := by
  rw [cov.energy_eq hu]
  exact (cov.toStereographic hu).energy_eq_projected A hA hskew ha

end CHO
