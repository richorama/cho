module

public import CHO.BerrySmoothBundle
public import Mathlib.Geometry.Manifold.ContMDiff.Atlas
public import Mathlib.Geometry.Manifold.ContMDiffMFDeriv
public import Mathlib.Geometry.Manifold.PartitionOfUnity
public import Mathlib.Geometry.Manifold.VectorBundle.CovariantDerivative.Basic

@[expose] public section

noncomputable section
open scoped ContDiff Manifold Matrix Matrix.Norms.Frobenius Topology
open Bundle Filter IsManifold Set
namespace CHO

local instance berryBundledConnectionTopology (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _
          Matrix.frobeniusNormedAddCommGroup)))

local notation "I" => 𝓘(ℝ, ℝ × ℝ)
local notation "F" => BerryBundle.CarrierModel
local notation "E" => BerryBundle.realCore.Fiber ×ᵇ Bundle.Trivial BlochSphere (Fin 431 → ℂ)

instance (p : BlochSphere) : IsTopologicalAddGroup (BerryBundle.realCore.Fiber p) :=
  inferInstanceAs (IsTopologicalAddGroup ℂ)

instance (p : BlochSphere) : ContinuousSMul ℝ (BerryBundle.realCore.Fiber p) :=
  inferInstanceAs (ContinuousSMul ℝ ℂ)

/-- Mathlib covariant derivatives on the real-base smooth Berry carrier. -/
abbrev BerryBundledCovariantDerivative := CovariantDerivative I F E

def BerryBundle.realCarrierTrivialization (b : Bool) : Trivialization F (π F E) :=
  (BerryBundle.realCore.localTriv b).prod
    (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))

instance (b : Bool) : MemTrivializationAtlas (BerryBundle.realCarrierTrivialization b) := by
  unfold BerryBundle.realCarrierTrivialization
  exact ⟨_, _, ⟨⟨b, rfl⟩⟩, ⟨rfl⟩, rfl⟩

theorem BerryBundle.realCarrierTrivialization_baseSet (b : Bool) :
    (BerryBundle.realCarrierTrivialization b).baseSet = (berryStereographicChart b).source := by
  change BerryBundle.realCore.baseSet b ∩ univ = _
  rw [inter_univ]
  cases b <;> rfl

instance berryBlochCompactSpace : CompactSpace BlochSphere := by
  apply isCompact_iff_compactSpace.mp
  have he : {p : ℝ × ℝ × ℝ | p.1 ^ 2 + p.2.1 ^ 2 + p.2.2 ^ 2 = 1} =
      berryCartesianSphere := by
    ext p
    exact ⟨berryCartesianSphere_of_equation p, berryCartesianSphere_equation p⟩
  change IsCompact {p : ℝ × ℝ × ℝ | p.1 ^ 2 + p.2.1 ^ 2 + p.2.2 ^ 2 = 1}
  rw [he]
  exact berryCartesianSphere_compact

private theorem stereographic_inverse_smooth (b : Bool) :
    ContMDiff I I ∞ (berryStereographicChart b).symm := by
  rw [← contMDiffOn_univ]
  exact contMDiffOn_symm_of_mem_maximalAtlas (subset_maximalAtlas
    (show berryStereographicChart b ∈ atlas (ℝ × ℝ) BlochSphere from mem_range_self b))

def berryBundledHomValue (cov : BerryBundledCovariantDerivative) (σ : ∀ p, E p)
    (p : BlochSphere) : TotalSpace ((ℝ × ℝ) →L[ℝ] F) (fun q => TangentSpace I q →L[ℝ] E q) :=
  ⟨p, cov.toFun σ p⟩

/-- A smooth bundled covariant derivative is smooth on sections defined
smoothly only on an open set. This uses a smooth cutoff and germ locality,
not any global regularity of the local frame. -/
theorem berryBundledCovariantDerivative_local_smooth (cov : BerryBundledCovariantDerivative)
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞] {U : Set BlochSphere} (hU : IsOpen U)
    {σ : ∀ p, E p} (hσ : ContMDiffOn I ((I).prod 𝓘(ℝ, F)) ∞ (fun p => TotalSpace.mk' F p (σ p)) U) :
    ContMDiffOn I ((I).prod 𝓘(ℝ, (ℝ × ℝ) →L[ℝ] F)) ∞ (berryBundledHomValue cov σ) U := by
  intro p hp
  obtain ⟨f, hf₀, hf₁, _⟩ := exists_contMDiffMap_zero_one_nhds_of_isClosed I
    (n := ⊤) hU.isClosed_compl (isClosed_singleton (x := p))
    (disjoint_singleton_right.mpr (notMem_compl_iff.mpr hp))
  have hsup : tsupport (f : BlochSphere → ℝ) ⊆ U := by
    intro q hq
    by_contra hqU
    have hzero : ∀ᶠ x in 𝓝 q, f x = 0 := hf₀.filter_mono (nhds_le_nhdsSet hqU)
    exact (notMem_tsupport_iff_eventuallyEq.mpr hzero) hq
  let τ : ∀ p, E p := (f : BlochSphere → ℝ) • σ
  have hτ : ContMDiff I ((I).prod 𝓘(ℝ, F)) ∞ (fun p => TotalSpace.mk' F p (τ p)) :=
    f.contMDiff.contMDiffOn.smul_section_of_tsupport hU hsup hσ
  have hτcov : ContMDiffOn I ((I).prod 𝓘(ℝ, (ℝ × ℝ) →L[ℝ] F)) ∞
      (berryBundledHomValue cov τ) univ :=
    (CovariantDerivative.ContMDiffCovariantDerivative.contMDiff (cov := cov) (k := ∞)).contMDiff
      (by simpa using hτ.contMDiffOn)
  have heq : ∀ᶠ q in 𝓝 p, τ q = σ q := by
    filter_upwards [hf₁.filter_mono (nhds_le_nhdsSet (mem_singleton p))] with q hq
    change f q • σ q = σ q
    rw [hq, one_smul]
  have hcov : berryBundledHomValue cov τ =ᶠ[𝓝 p] berryBundledHomValue cov σ := by
    filter_upwards [hU.mem_nhds hp, eventually_eventually_nhds.mpr heq] with q hq hqeq
    have hτd := (hτ.contMDiffAt (x := q)).mdifferentiableAt (by simp)
    have hσd := (hσ.contMDiffAt (hU.mem_nhds hq)).mdifferentiableAt (by simp)
    have he := cov.isCovariantDerivativeOnUniv.congr_of_eventuallyEq hτd hσd
      (univ_mem : univ ∈ 𝓝 q) hqeq
    exact congrArg (TotalSpace.mk' ((ℝ × ℝ) →L[ℝ] F) q) he
  exact ((contMDiffOn_univ.mp hτcov).contMDiffAt.congr_of_eventuallyEq hcov.symm).contMDiffWithinAt

/-- The local section with constant fiber coordinate `v` in stereographic frame `b`. -/
def BerryBundle.realCarrierConstant (b : Bool) (v : F) (p : BlochSphere) : E p :=
  (BerryBundle.realCarrierTrivialization b).symmL ℝ p v

theorem BerryBundle.realCarrierConstant_smooth (b : Bool) (v : F) :
    ContMDiffOn I ((I).prod 𝓘(ℝ, F)) ∞
      (fun p => TotalSpace.mk' F p (BerryBundle.realCarrierConstant b v p))
      (BerryBundle.realCarrierTrivialization b).baseSet := by
  let e := BerryBundle.realCarrierTrivialization b
  refine (e.contMDiffOn_iff (fun _ hp => e.mem_source.mpr hp)).mpr
    ⟨contMDiffOn_id, (contMDiffOn_const (c := v)).congr ?_⟩
  intro p hp
  change (e (TotalSpace.mk' F p (e.symmL ℝ p v))).2 = v
  rw [e.symmL_apply hp, e.apply_mk_symm hp]

/-- Local coefficients evaluated on a constant fiber coordinate and a chart tangent vector. -/
def BerryBundledCovariantDerivative.chartValue (cov : BerryBundledCovariantDerivative)
    (b : Bool) (v : F) (x w : ℝ × ℝ) : F :=
  let r := (berryStereographicChart b).symm
  let p := r x
  (BerryBundle.realCarrierTrivialization b
    (TotalSpace.mk' F p (cov.toFun (BerryBundle.realCarrierConstant b v) p
      (mfderiv I I r x w)))).2

theorem BerryBundledCovariantDerivative.chartValue_smooth (cov : BerryBundledCovariantDerivative)
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞] (b : Bool) (v : F) (w : ℝ × ℝ) :
    ContDiff ℝ ∞ (fun x => cov.chartValue b v x w) := by
  let e := BerryBundle.realCarrierTrivialization b
  let r := (berryStereographicChart b).symm
  have hr : ContMDiff I I ∞ r := stereographic_inverse_smooth b
  have hbase (x : ℝ × ℝ) : r x ∈ e.baseSet := by
    rw [BerryBundle.realCarrierTrivialization_baseSet]
    exact (berryStereographicChart b).mapsTo_symm (mem_univ x)
  have hcov := berryBundledCovariantDerivative_local_smooth cov e.open_baseSet
    (BerryBundle.realCarrierConstant_smooth b v)
  have hc := hcov.comp_contMDiff hr hbase
  have ht : ContMDiff I ((I).prod I) ∞
      (fun x => TotalSpace.mk' (ℝ × ℝ) (r x) (mfderiv I I r x w)) := by
    have h := hr.contMDiff_tangentMap (m := ∞) (by simp)
    have hhome : ContMDiff (I).tangent (I).tangent ∞
        ((tangentBundleModelSpaceHomeomorph I).symm :
          ModelProd (ℝ × ℝ) (ℝ × ℝ) → TangentBundle I (ℝ × ℝ)) :=
      contMDiff_tangentBundleModelSpaceHomeomorph_symm
    have hw : ContMDiff I (I).tangent ∞
        (fun x : ℝ × ℝ => TotalSpace.mk' (ℝ × ℝ) x w : (ℝ × ℝ) → TangentBundle I (ℝ × ℝ)) := by
      change ContMDiff I (I).tangent ∞
        ((tangentBundleModelSpaceHomeomorph I).symm ∘ fun x : ℝ × ℝ => (x, w))
      apply hhome.comp
      refine contMDiff_iff.mpr ⟨continuous_id.prodMk continuous_const, fun x y => ?_⟩
      simpa only [mfld_simps, Function.comp_def] using
        ((contDiff_id.prodMk (contDiff_const (c := w))).contDiffOn :
          ContDiffOn ℝ ∞ (fun z : ℝ × ℝ => (z, w)) univ)
    exact h.comp hw
  have hval := ContMDiff.clm_bundle_apply (F₁ := ℝ × ℝ) (F₂ := F)
    (E₁ := TangentSpace I) (E₂ := E) (b := r)
    (ϕ := fun x => cov.toFun (BerryBundle.realCarrierConstant b v) (r x))
    (v := fun x => mfderiv I I r x w) hc ht
  exact contMDiff_iff_contDiff.mp ((e.contMDiff_iff (fun x => e.mem_source.mpr (hbase x))).mp hval).2

def berryColumnCoordinates : F ≃L[ℝ] (Fin 432 → ℂ) :=
  Fin.consEquivL ℝ (fun _ : Fin 432 => ℂ)

private def berryColumnsToMatrix : (Fin 432 → F) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
  LinearMap.toContinuousLinearMap
    { toFun := fun v => Matrix.of (fun i j => berryColumnCoordinates (v j) i)
      map_add' := fun v u => by ext i j; simp
      map_smul' := fun c v => by ext i j; simp }

private def berryChartValueL (cov : BerryBundledCovariantDerivative)
    (b : Bool) (v : F) (x : ℝ × ℝ) : (ℝ × ℝ) →L[ℝ] F :=
  let e := BerryBundle.realCarrierTrivialization b
  let r := (berryStereographicChart b).symm
  let p := r x
  (e.continuousLinearMapAt ℝ p).comp
    ((cov.toFun (BerryBundle.realCarrierConstant b v) p).comp (mfderiv I I r x))

private theorem berryChartValueL_apply (cov : BerryBundledCovariantDerivative)
    (b : Bool) (v : F) (x w : ℝ × ℝ) :
    berryChartValueL cov b v x w = cov.chartValue b v x w := by
  have hp : (berryStereographicChart b).symm x ∈ (BerryBundle.realCarrierTrivialization b).baseSet := by
    rw [BerryBundle.realCarrierTrivialization_baseSet]
    exact (berryStereographicChart b).mapsTo_symm (mem_univ x)
  simp [berryChartValueL, BerryBundledCovariantDerivative.chartValue, ContinuousLinearMap.comp_apply,
    Trivialization.continuousLinearMapAt_apply, hp]
  rfl

/-- Candidate connection one-form: its `j`th column is the covariant
derivative of the constant chart section with fiber coordinate `eⱼ`. -/
@[no_expose] def BerryBundledCovariantDerivative.chartCoefficient (cov : BerryBundledCovariantDerivative)
    (b : Bool) (x : ℝ × ℝ) : (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
  berryColumnsToMatrix.comp (ContinuousLinearMap.pi fun j =>
    berryChartValueL cov b (berryColumnCoordinates.symm (Pi.single j 1)) x)

theorem BerryBundledCovariantDerivative.chartCoefficient_apply
    (cov : BerryBundledCovariantDerivative) (b : Bool) (x w : ℝ × ℝ) (i j : Fin 432) :
    cov.chartCoefficient b x w i j =
      berryColumnCoordinates (cov.chartValue b (berryColumnCoordinates.symm (Pi.single j 1)) x w) i := by
  change berryColumnCoordinates
    (berryChartValueL cov b (berryColumnCoordinates.symm (Pi.single j 1)) x w) i = _
  rw [berryChartValueL_apply]

theorem BerryBundledCovariantDerivative.chartCoefficient_smooth
    (cov : BerryBundledCovariantDerivative)
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞] (b : Bool) :
    ContDiff ℝ ∞ (cov.chartCoefficient b) := by
  apply contDiff_clm_apply_iff.mpr
  intro w
  have h : ContDiff ℝ ∞ (fun x j =>
      berryChartValueL cov b (berryColumnCoordinates.symm (Pi.single j 1)) x w) :=
    contDiff_pi.mpr fun j => by
      simpa only [berryChartValueL_apply] using
        cov.chartValue_smooth b (berryColumnCoordinates.symm (Pi.single j 1)) w
  exact berryColumnsToMatrix.contDiff.comp h

/-- Fiber coordinates of a section on the base set of stereographic frame `b`. -/
def BerryBundle.realCarrierCoordinates (b : Bool) (σ : ∀ p, E p) (p : BlochSphere) : F :=
  (BerryBundle.realCarrierTrivialization b).continuousLinearMapAt ℝ p (σ p)

local notation "berryCoordinates" => BerryBundle.realCarrierCoordinates

private theorem berryCoordinates_differentiable (b : Bool) {σ : ∀ p, E p} {p : BlochSphere}
    (hp : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet)
    (hσ : MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (σ q)) p) :
    MDifferentiableAt I 𝓘(ℝ, F) (berryCoordinates b σ) p := by
  let e := BerryBundle.realCarrierTrivialization b
  apply ((e.mdifferentiableAt_section_iff I σ hp).mp hσ).congr_of_eventuallyEq
  filter_upwards [e.open_baseSet.mem_nhds hp] with q hq
  exact Trivialization.continuousLinearMapAt_apply_of_mem ℝ e hq (σ q)

private def berryFlatDerivative (b : Bool) (σ : ∀ p, E p) (p : BlochSphere) :
    TangentSpace I p →L[ℝ] E p :=
  ((BerryBundle.realCarrierTrivialization b).symmL ℝ p).comp (mvfderiv I (berryCoordinates b σ) p)

private theorem berryFlatDerivative_isCovariant (b : Bool) :
    IsCovariantDerivativeOn F (berryFlatDerivative b)
      (BerryBundle.realCarrierTrivialization b).baseSet where
  add {σ τ p} hσ hτ hp := by
    have he : berryCoordinates b (σ + τ) = berryCoordinates b σ + berryCoordinates b τ := by
      funext q
      exact map_add ((BerryBundle.realCarrierTrivialization b).continuousLinearMapAt ℝ q) (σ q) (τ q)
    rw [berryFlatDerivative, he, mvfderiv_add (berryCoordinates_differentiable b hp hσ)
      (berryCoordinates_differentiable b hp hτ), ContinuousLinearMap.comp_add]
    rfl
  leibniz {σ g p} hσ hg hp := by
    let e := BerryBundle.realCarrierTrivialization b
    have he : berryCoordinates b (g • σ) = g • berryCoordinates b σ := by
      funext q
      exact map_smul (e.continuousLinearMapAt ℝ q) (g q) (σ q)
    rw [berryFlatDerivative, he, mvfderiv_smul hg (berryCoordinates_differentiable b hp hσ)]
    apply ContinuousLinearMap.ext
    intro w
    change e.symmL ℝ p (g p • (mvfderiv I (berryCoordinates b σ) p) w +
        (mvfderiv I g p) w • berryCoordinates b σ p) =
      g p • berryFlatDerivative b σ p w + (mvfderiv I g p) w • σ p
    rw [map_add, map_smul, map_smul]
    rw [show e.symmL ℝ p (berryCoordinates b σ p) = σ p from
      e.symmL_continuousLinearMapAt hp (σ p)]
    rfl

private theorem berryFlatDerivative_constant (b : Bool) (v : F) {p : BlochSphere}
    (hp : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet) :
    berryFlatDerivative b (BerryBundle.realCarrierConstant b v) p = 0 := by
  let e := BerryBundle.realCarrierTrivialization b
  have he : berryCoordinates b (BerryBundle.realCarrierConstant b v) =ᶠ[𝓝 p] fun _ => v := by
    filter_upwards [e.open_baseSet.mem_nhds hp] with q hq
    exact e.continuousLinearMapAt_symmL hq v
  have hd : mvfderiv I (berryCoordinates b (BerryBundle.realCarrierConstant b v)) p =
      mvfderiv I (fun _ : BlochSphere => v) p := by
    unfold mvfderiv
    rw [Filter.EventuallyEq.mfderiv_eq he]
    rfl
  rw [berryFlatDerivative, hd, mvfderiv_const, ContinuousLinearMap.comp_zero]

/-- On a differentiable section, the connection is the ordinary derivative of
its coordinates plus the connection applied to the constant section with the
same coordinates at the point. No complex compatibility is needed yet. -/
theorem BerryBundledCovariantDerivative.local_formula (cov : BerryBundledCovariantDerivative)
    (b : Bool) {σ : ∀ p, E p} {p : BlochSphere}
    (hp : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet)
    (hσ : MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (σ q)) p)
    (w : TangentSpace I p) :
    cov.toFun σ p w =
      (BerryBundle.realCarrierTrivialization b).symmL ℝ p (mvfderiv I (berryCoordinates b σ) p w) +
      cov.toFun (BerryBundle.realCarrierConstant b (berryCoordinates b σ p)) p w := by
  let e := BerryBundle.realCarrierTrivialization b
  let v := berryCoordinates b σ p
  let τ := BerryBundle.realCarrierConstant b v
  have hτ : MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (τ q)) p :=
    ((BerryBundle.realCarrierConstant_smooth b v).contMDiffAt
      (e.open_baseSet.mem_nhds hp)).mdifferentiableAt (by simp)
  have hτp : τ p = σ p := e.symmL_continuousLinearMapAt hp (σ p)
  let hc : IsCovariantDerivativeOn F cov.toFun e.baseSet := cov.isCovariantDerivativeOn
  let hf := berryFlatDerivative_isCovariant b
  have h := (IsCovariantDerivativeOn.difference_apply hc hf hp hσ).symm.trans
    (hτp ▸ IsCovariantDerivativeOn.difference_apply hc hf hp hτ)
  rw [berryFlatDerivative_constant b v hp, sub_zero] at h
  have he := sub_eq_iff_eq_add.mp (DFunLike.congr_fun h w)
  exact he.trans (add_comm _ _)

private theorem berryConstant_differentiable (b : Bool) (v : F) {p : BlochSphere}
    (hp : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet) :
    MDifferentiableAt I ((I).prod 𝓘(ℝ, F))
      (fun q => TotalSpace.mk' F q (BerryBundle.realCarrierConstant b v q)) p :=
  ((BerryBundle.realCarrierConstant_smooth b v).contMDiffAt
    ((BerryBundle.realCarrierTrivialization b).open_baseSet.mem_nhds hp)).mdifferentiableAt (by simp)

/-- The zeroth-order action in a frame is real-linear in its fiber argument,
even for a covariant derivative which does not preserve complex scalars. -/
@[no_expose] def BerryBundledCovariantDerivative.constantAction (cov : BerryBundledCovariantDerivative)
    (b : Bool) (p : BlochSphere) (w : TangentSpace I p) :
    (Fin 432 → ℂ) →ₗ[ℝ] (Fin 432 → ℂ) :=
  let e := BerryBundle.realCarrierTrivialization b
  let hc : IsCovariantDerivativeOn F cov.toFun e.baseSet := cov.isCovariantDerivativeOn
  let D := IsCovariantDerivativeOn.difference hc (berryFlatDerivative_isCovariant b) p
  { toFun := fun v => berryColumnCoordinates (e.continuousLinearMapAt ℝ p
      (D (e.symmL ℝ p (berryColumnCoordinates.symm v)) w))
    map_add' := fun u v => by simp
    map_smul' := fun c v => by simp }

theorem BerryBundledCovariantDerivative.constantAction_apply (cov : BerryBundledCovariantDerivative)
    (b : Bool) {p : BlochSphere} (hp : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet)
    (w : TangentSpace I p) (v : Fin 432 → ℂ) :
    cov.constantAction b p w v = berryColumnCoordinates
      ((BerryBundle.realCarrierTrivialization b).continuousLinearMapAt ℝ p
        (cov.toFun (BerryBundle.realCarrierConstant b (berryColumnCoordinates.symm v)) p w)) := by
  let e := BerryBundle.realCarrierTrivialization b
  let u := berryColumnCoordinates.symm v
  let τ := BerryBundle.realCarrierConstant b u
  let hc : IsCovariantDerivativeOn F cov.toFun e.baseSet := cov.isCovariantDerivativeOn
  have h := IsCovariantDerivativeOn.difference_apply hc (berryFlatDerivative_isCovariant b)
    hp (berryConstant_differentiable b u hp)
  rw [berryFlatDerivative_constant b u hp, sub_zero] at h
  change berryColumnCoordinates (e.continuousLinearMapAt ℝ p
    (IsCovariantDerivativeOn.difference hc (berryFlatDerivative_isCovariant b) p (τ p) w)) = _
  rw [h]

/-- Vector coordinates of a fiber element in one of the Berry frames. -/
def berryFiberCoordinates (b : Bool) (p : BlochSphere) (v : E p) : Fin 432 → ℂ :=
  berryColumnCoordinates ((BerryBundle.realCarrierTrivialization b).continuousLinearMapAt ℝ p v)

/-- Standard Hermitian product, conjugate-linear in its first argument. -/
def berryHermitian (v u : Fin 432 → ℂ) : ℂ :=
  (fun j => star (v j)) ⬝ᵥ u

/-- Multiplication of a section by `i`, in the given chart. -/
def berryChartImaginary (b : Bool) (σ : ∀ p, E p) (p : BlochSphere) : E p :=
  BerryBundle.realCarrierConstant b
    (berryColumnCoordinates.symm (Complex.I • berryFiberCoordinates b p (σ p))) p

/-- Unitarity in the Berry frames: the real covariant derivative commutes with
multiplication by `i` and obeys the Hermitian product rule on differentiable
sections. Both requirements are explicit because the bundled API is real. -/
structure BerryBundledCovariantDerivative.IsUnitary (cov : BerryBundledCovariantDerivative) : Prop where
  complex {b : Bool} {p : BlochSphere} {σ : ∀ q, E q}
    (hp : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet)
    (hσ : MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (σ q)) p)
    (w : TangentSpace I p) :
    berryFiberCoordinates b p (cov.toFun (berryChartImaginary b σ) p w) =
      Complex.I • berryFiberCoordinates b p (cov.toFun σ p w)
  metric {b : Bool} {p : BlochSphere} {σ τ : ∀ q, E q}
    (hp : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet)
    (hσ : MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (σ q)) p)
    (hτ : MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (τ q)) p)
    (w : TangentSpace I p) :
    mvfderiv I (fun q => berryHermitian (berryFiberCoordinates b q (σ q))
      (berryFiberCoordinates b q (τ q))) p w =
      berryHermitian (berryFiberCoordinates b p (cov.toFun σ p w)) (berryFiberCoordinates b p (τ p)) +
      berryHermitian (berryFiberCoordinates b p (σ p)) (berryFiberCoordinates b p (cov.toFun τ p w))

private theorem berryFiberCoordinates_constant (b : Bool) {p : BlochSphere}
    (hp : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet) (v : Fin 432 → ℂ) :
    berryFiberCoordinates b p (BerryBundle.realCarrierConstant b (berryColumnCoordinates.symm v) p) = v := by
  unfold berryFiberCoordinates BerryBundle.realCarrierConstant
  rw [Trivialization.continuousLinearMapAt_symmL _ hp, ContinuousLinearEquiv.apply_symm_apply]

private theorem berryConstantAction_imaginary {cov : BerryBundledCovariantDerivative}
    (hu : cov.IsUnitary) (b : Bool) {p : BlochSphere}
    (hp : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet) (w : TangentSpace I p) (v : Fin 432 → ℂ) :
    cov.constantAction b p w (Complex.I • v) = Complex.I • cov.constantAction b p w v := by
  let e := BerryBundle.realCarrierTrivialization b
  let σ := BerryBundle.realCarrierConstant b (berryColumnCoordinates.symm v)
  let τ := BerryBundle.realCarrierConstant b (berryColumnCoordinates.symm (Complex.I • v))
  have he : ∀ᶠ q in 𝓝 p, berryChartImaginary b σ q = τ q := by
    filter_upwards [e.open_baseSet.mem_nhds hp] with q hq
    change BerryBundle.realCarrierConstant b
      (berryColumnCoordinates.symm (Complex.I • berryFiberCoordinates b q (σ q))) q = τ q
    rw [berryFiberCoordinates_constant b hq v]
  have hτ := berryConstant_differentiable b (berryColumnCoordinates.symm (Complex.I • v)) hp
  have hd := hτ.congr_of_eventuallyEq (he.mono (fun q h =>
    congrArg (TotalSpace.mk' F q) h))
  have hcov := cov.isCovariantDerivativeOnUniv.congr_of_eventuallyEq hd hτ univ_mem he
  have h := hu.complex hp (berryConstant_differentiable b (berryColumnCoordinates.symm v) hp) w
  rw [hcov] at h
  simpa only [BerryBundledCovariantDerivative.constantAction_apply cov b hp, berryFiberCoordinates] using h

private def berryComplexAction {cov : BerryBundledCovariantDerivative} (hu : cov.IsUnitary)
    (b : Bool) {p : BlochSphere} (hp : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet)
    (w : TangentSpace I p) : (Fin 432 → ℂ) →ₗ[ℂ] (Fin 432 → ℂ) where
  toFun := cov.constantAction b p w
  map_add' := map_add _
  map_smul' c v := by
    change cov.constantAction b p w (c • v) = c • cov.constantAction b p w v
    have hsplit (z : Fin 432 → ℂ) : c • z = c.re • z + c.im • (Complex.I • z) := by
      funext i
      change c * z i = c.re • z i + c.im • (Complex.I * z i)
      rw [Complex.real_smul, Complex.real_smul, ← mul_assoc, ← add_mul, Complex.re_add_im]
    rw [hsplit v, hsplit (cov.constantAction b p w v), map_add, map_smul, map_smul,
      berryConstantAction_imaginary hu b hp]

private theorem berryInverse_mem_frame (b : Bool) (x : ℝ × ℝ) :
    (berryStereographicChart b).symm x ∈ (BerryBundle.realCarrierTrivialization b).baseSet := by
  rw [BerryBundle.realCarrierTrivialization_baseSet]
  exact (berryStereographicChart b).mapsTo_symm (mem_univ x)

private theorem berryChartCoefficient_col (cov : BerryBundledCovariantDerivative)
    (b : Bool) (x w : ℝ × ℝ) (i j : Fin 432) :
    let r := (berryStereographicChart b).symm
    cov.chartCoefficient b x w i j =
      cov.constantAction b (r x) (mfderiv I I r x w) (Pi.single j 1) i := by
  dsimp only
  rw [cov.chartCoefficient_apply, cov.constantAction_apply b (berryInverse_mem_frame b x)]
  unfold BerryBundledCovariantDerivative.chartValue
  rw [Trivialization.continuousLinearMapAt_apply_of_mem ℝ _ (berryInverse_mem_frame b x)]

/-- For a unitary covariant derivative the real zeroth-order action on the
fiber is exactly multiplication by the extracted complex matrix. -/
theorem BerryBundledCovariantDerivative.chartCoefficient_mulVec {cov : BerryBundledCovariantDerivative}
    (hu : cov.IsUnitary) (b : Bool) (x w : ℝ × ℝ) (v : Fin 432 → ℂ) :
    let r := (berryStereographicChart b).symm
    (cov.chartCoefficient b x w).mulVec v = cov.constantAction b (r x) (mfderiv I I r x w) v := by
  dsimp only
  let r := (berryStereographicChart b).symm
  let A := berryComplexAction hu b (berryInverse_mem_frame b x) (mfderiv I I r x w)
  have hv : ∑ j : Fin 432, v j • Pi.single j (1 : ℂ) = v := by
    funext k
    rw [Finset.sum_apply, Finset.sum_eq_single k]
    · simp
    · intro j _ hj
      simp [Ne.symm hj]
    · simp
  funext i
  change ∑ j, cov.chartCoefficient b x w i j * v j = A v i
  conv_rhs => rw [← hv, map_sum]
  simp only [Finset.sum_apply]
  apply Finset.sum_congr rfl
  intro j _
  rw [map_smul]
  change cov.chartCoefficient b x w i j * v j = v j * A (Pi.single j 1) i
  rw [berryChartCoefficient_col, mul_comm]
  rfl

private theorem berryHermitian_single (v : Fin 432 → ℂ) (i : Fin 432) :
    berryHermitian v (Pi.single i 1) = star (v i) :=
  dotProduct_single_one _ _

private theorem berryHermitian_single_left (v : Fin 432 → ℂ) (i : Fin 432) :
    berryHermitian (Pi.single i 1) v = v i := by
  have he : (fun j => star ((Pi.single i 1 : Fin 432 → ℂ) j)) = (Pi.single i 1 : Fin 432 → ℂ) := by
    funext j
    by_cases h : j = i <;> simp [h]
  unfold berryHermitian
  rw [he, single_one_dotProduct]

private theorem berryConstantAction_metric {cov : BerryBundledCovariantDerivative}
    (hu : cov.IsUnitary) (b : Bool) {p : BlochSphere}
    (hp : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet)
    (w : TangentSpace I p) (v u : Fin 432 → ℂ) :
    berryHermitian (cov.constantAction b p w v) u + berryHermitian v (cov.constantAction b p w u) = 0 := by
  let e := BerryBundle.realCarrierTrivialization b
  let σ := BerryBundle.realCarrierConstant b (berryColumnCoordinates.symm v)
  let τ := BerryBundle.realCarrierConstant b (berryColumnCoordinates.symm u)
  let f := fun q => berryHermitian (berryFiberCoordinates b q (σ q)) (berryFiberCoordinates b q (τ q))
  have he : f =ᶠ[𝓝 p] fun _ => berryHermitian v u := by
    filter_upwards [e.open_baseSet.mem_nhds hp] with q hq
    change berryHermitian (berryFiberCoordinates b q (σ q)) (berryFiberCoordinates b q (τ q)) = _
    rw [berryFiberCoordinates_constant b hq v, berryFiberCoordinates_constant b hq u]
  have hd : mvfderiv I f p = 0 := by
    have hh : mvfderiv I f p = mvfderiv I (fun _ : BlochSphere => berryHermitian v u) p := by
      unfold mvfderiv
      rw [Filter.EventuallyEq.mfderiv_eq he]
      rfl
    rw [hh, mvfderiv_const]
  have h := hu.metric hp (berryConstant_differentiable b (berryColumnCoordinates.symm v) hp)
    (berryConstant_differentiable b (berryColumnCoordinates.symm u) hp) w
  change mvfderiv I f p w = _ at h
  rw [hd, zero_apply, berryFiberCoordinates_constant b hp v,
    berryFiberCoordinates_constant b hp u] at h
  simpa only [cov.constantAction_apply b hp, berryFiberCoordinates] using h.symm

/-- Hermitian metric compatibility forces skew-Hermitian chart coefficients. -/
theorem BerryBundledCovariantDerivative.chartCoefficient_skew {cov : BerryBundledCovariantDerivative}
    (hu : cov.IsUnitary) (b : Bool) (x w : ℝ × ℝ) :
    (cov.chartCoefficient b x w)ᴴ = -cov.chartCoefficient b x w := by
  let r := (berryStereographicChart b).symm
  ext i j
  have h := berryConstantAction_metric hu b (berryInverse_mem_frame b x) (mfderiv I I r x w)
    (Pi.single i 1) (Pi.single j 1)
  rw [berryHermitian_single, berryHermitian_single_left] at h
  simp only [Matrix.conjTranspose_apply, Matrix.neg_apply, berryChartCoefficient_col]
  exact eq_neg_of_add_eq_zero_left h

/-- In stereographic coordinates the bundled operator is `d + A`; its
principal term is the ordinary derivative of the pulled-back section. -/
theorem BerryBundledCovariantDerivative.chart_formula {cov : BerryBundledCovariantDerivative}
    (hu : cov.IsUnitary) (b : Bool) (x w : ℝ × ℝ) (σ : ∀ p, E p)
    (hσ : MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (σ q))
      ((berryStereographicChart b).symm x)) :
    let r := (berryStereographicChart b).symm
    let v := fun y => berryFiberCoordinates b (r y) (σ (r y))
    berryFiberCoordinates b (r x) (cov.toFun σ (r x) (mfderiv I I r x w)) =
      fderiv ℝ v x w + (cov.chartCoefficient b x w).mulVec (v x) := by
  dsimp only
  let e := BerryBundle.realCarrierTrivialization b
  let r := (berryStereographicChart b).symm
  let k := berryCoordinates b σ
  let L := berryColumnCoordinates.toContinuousLinearMap
  have hp := berryInverse_mem_frame b x
  have hr := (stereographic_inverse_smooth b).mdifferentiable (by simp) x
  have hk := berryCoordinates_differentiable b hp hσ
  have hd : fderiv ℝ (k ∘ r) x w = mvfderiv I k (r x) (mfderiv I I r x w) :=
    calc
      _ = mfderiv I 𝓘(ℝ, F) (k ∘ r) x w := by rw [mfderiv_eq_fderiv]; rfl
      _ = _ := mfderiv_comp_apply x hk hr w
  have hL : fderiv ℝ (L ∘ k ∘ r) x w = L (fderiv ℝ (k ∘ r) x w) := by
    have hkr := (mdifferentiableAt_iff_differentiableAt.mp (hk.comp x hr)).hasFDerivAt
    exact congrArg (fun K : (ℝ × ℝ) →L[ℝ] (Fin 432 → ℂ) => K w)
      ((L.hasFDerivAt.comp x hkr).fderiv)
  change berryFiberCoordinates b (r x) (cov.toFun σ (r x) (mfderiv I I r x w)) =
    fderiv ℝ (L ∘ k ∘ r) x w + (cov.chartCoefficient b x w).mulVec (L (k (r x)))
  rw [hL, hd, cov.chartCoefficient_mulVec hu, cov.constantAction_apply b hp]
  rw [cov.local_formula b hp hσ (mfderiv I I r x w)]
  unfold berryFiberCoordinates
  rw [map_add, Trivialization.continuousLinearMapAt_symmL _ hp, map_add]
  change _ = _ + berryColumnCoordinates (e.continuousLinearMapAt ℝ (r x)
    (cov.toFun (BerryBundle.realCarrierConstant b
      (berryColumnCoordinates.symm (berryColumnCoordinates (k (r x))))) (r x) (mfderiv I I r x w)))
  rw [ContinuousLinearEquiv.symm_apply_apply]
  rfl

private theorem berryInverse_apply_coordinates (b : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart b) :
    (berryStereographicChart b).symm (berryStereographicCoordinates b p.1) = p :=
  (berryStereographicChart b).left_inv hp

private theorem berryChart_tangent_agrees (p : BlochSphere)
    (hn : p.1 ∈ berryCartesianChart false) (hs : p.1 ∈ berryCartesianChart true)
    (v : ℝ × ℝ × ℝ) (hv : berryCartesianDot p.1 v = 0) :
    mfderiv I I (berryStereographicChart false).symm (berryStereographicCoordinates false p.1)
        (fderiv ℝ (berryStereographicCoordinates false) p.1 v) =
      mfderiv I I (berryStereographicChart true).symm (berryStereographicCoordinates true p.1)
        (fderiv ℝ (berryStereographicCoordinates true) p.1 v) := by
  let rn := (berryStereographicChart false).symm
  let rs := (berryStereographicChart true).symm
  let cn := berryStereographicChart false
  let x := berryStereographicCoordinates true p.1
  let y := berryStereographicCoordinates false p.1
  let wn := fderiv ℝ (berryStereographicCoordinates false) p.1 v
  let ws := fderiv ℝ (berryStereographicCoordinates true) p.1 v
  let t : (ℝ × ℝ) → (ℝ × ℝ) := cn ∘ rs
  have hsx : rs x = p := berryInverse_apply_coordinates true p hs
  have hty : t x = y := congrArg cn hsx
  have hcn : DifferentiableAt ℝ (berryStereographicCoordinates false) p.1 :=
    ((berryStereographicCoordinates_smooth false).contDiffAt
      ((berryCartesianChart_open false).mem_nhds hn)).differentiableAt (by simp)
  have hrs : DifferentiableAt ℝ (berryStereographicInverse true) x :=
    (berryStereographicInverse_smooth true).differentiable (by simp) x
  have he : berryStereographicInverse true x = p.1 := congrArg Subtype.val hsx
  have hct : DifferentiableAt ℝ t x := by
    change DifferentiableAt ℝ (berryStereographicCoordinates false ∘ berryStereographicInverse true) x
    rw [← he] at hcn
    exact hcn.comp x hrs
  have hws : fderiv ℝ t x ws = wn := by
    change fderiv ℝ (berryStereographicCoordinates false ∘ berryStereographicInverse true) x ws = wn
    have hcn' : DifferentiableAt ℝ (berryStereographicCoordinates false)
        (berryStereographicInverse true x) := by rwa [he]
    have hf := fderiv_comp x hcn' hrs
    rw [hf, ContinuousLinearMap.comp_apply, he, berryStereographicInverse_fderiv_coordinates true p hs v hv]
  have hdiff : mfderiv I I t x ws = wn :=
    (show mfderiv I I t x ws = fderiv ℝ t x ws by rw [mfderiv_eq_fderiv]; rfl).trans hws
  have hnear : rn ∘ t =ᶠ[𝓝 x] rs := by
    have hn' : rs x ∈ cn.source := by rw [hsx]; exact hn
    have hmem : ∀ᶠ z in 𝓝 x, rs z ∈ cn.source :=
      ((stereographic_inverse_smooth true).continuous.continuousAt).eventually
        (cn.open_source.mem_nhds hn')
    filter_upwards [hmem] with z hz
    exact cn.left_inv hz
  have hnr : MDifferentiableAt I I rn (t x) :=
    (stereographic_inverse_smooth false).mdifferentiable (by simp) (t x)
  have hchain : mfderiv I I (rn ∘ t) x ws = mfderiv I I rn (t x) (mfderiv I I t x ws) :=
    mfderiv_comp_apply x hnr (mdifferentiableAt_iff_differentiableAt.mpr hct) ws
  have hcongr' : mfderiv I I (rn ∘ t) x = mfderiv I I rs x := Filter.EventuallyEq.mfderiv_eq hnear
  have hcongr := DFunLike.congr_fun hcongr' ws
  have hty' := congrArg (fun z => (mfderiv I I rn z wn : ℝ × ℝ)) hty
  rw [hdiff] at hchain
  exact hty'.symm.trans (hchain.symm.trans hcongr)

theorem BerryBundle.realCarrier_coordinates_transition (p : BlochSphere)
    (hp : p ∈ BerryBundle.north ∩ BerryBundle.south) (v : E p) :
    berryFiberCoordinates true p v =
      (berryCartesianCarrierGauge p).mulVec (berryFiberCoordinates false p v) := by
  let en := BerryBundle.realCarrierTrivialization false
  let es := BerryBundle.realCarrierTrivialization true
  let u := en.continuousLinearMapAt ℝ p v
  have hn : p ∈ en.baseSet := by
    rw [BerryBundle.realCarrierTrivialization_baseSet]
    exact hp.1
  have hs : p ∈ es.baseSet := by
    rw [BerryBundle.realCarrierTrivialization_baseSet]
    exact hp.2
  have he : en.coordChangeL ℝ es p u = es.continuousLinearMapAt ℝ p v := by
    have hv : en.symmL ℝ p u = v := en.symmL_continuousLinearMapAt hn v
    rw [en.symmL_apply hn] at hv
    rw [en.coordChangeL_apply es ⟨hn, hs⟩, hv, Trivialization.continuousLinearMapAt_apply_of_mem ℝ es hs]
  change berryColumnCoordinates (es.continuousLinearMapAt ℝ p v) =
    (berryCartesianCarrierGauge p).mulVec (berryColumnCoordinates u)
  rw [← he]
  exact BerryBundle.realCarrier_transition p hp u

private def berryApplyMatrix (u : Fin 432 → ℂ) :
    Matrix (Fin 432) (Fin 432) ℂ →L[ℝ] (Fin 432 → ℂ) :=
  LinearMap.toContinuousLinearMap
    { toFun := fun M => M.mulVec u
      map_add' := fun M N => Matrix.add_mulVec M N u
      map_smul' := fun c M => Matrix.smul_mulVec c M u }

/-- The bundled connection supplies the inhomogeneous gauge law on the full
overlap; the differential is taken in the same Cartesian tangent direction
as in the stereographic model. -/
theorem BerryBundledCovariantDerivative.chartCoefficient_overlap {cov : BerryBundledCovariantDerivative}
    (hu : cov.IsUnitary) (p : BlochSphere) (hp : p ∈ BerryBundle.north ∩ BerryBundle.south)
    (v : ℝ × ℝ × ℝ) (hv : berryCartesianDot p.1 v = 0) :
    cov.chartCoefficient false (berryStereographicCoordinates false p.1)
        (fderiv ℝ (berryStereographicCoordinates false) p.1 v) =
      (berryCartesianCarrierGauge p)ᴴ *
        cov.chartCoefficient true (berryStereographicCoordinates true p.1)
          (fderiv ℝ (berryStereographicCoordinates true) p.1 v) *
        berryCartesianCarrierGauge p +
      (berryCartesianCarrierGauge p)ᴴ * fderiv ℝ berryCartesianOverlapGauge p.1 v := by
  let r (b : Bool) := (berryStereographicChart b).symm
  let x (b : Bool) := berryStereographicCoordinates b p.1
  let w (b : Bool) := fderiv ℝ (berryStereographicCoordinates b) p.1 v
  let T (b : Bool) : TangentSpace I p := mfderiv I I (r b) (x b) (w b)
  let A (b : Bool) := cov.chartCoefficient b (x b) (w b)
  let W := berryCartesianCarrierGauge p
  let dW := fderiv ℝ berryCartesianOverlapGauge p.1 v
  have hr (b : Bool) : r b (x b) = p := by
    cases b
    · exact berryInverse_apply_coordinates false p hp.1
    · exact berryInverse_apply_coordinates true p hp.2
  have hT : T false = T true := berryChart_tangent_agrees p hp.1 hp.2 v hv
  have hN : p ∈ (BerryBundle.realCarrierTrivialization false).baseSet := by
    rw [BerryBundle.realCarrierTrivialization_baseSet]
    exact hp.1
  have hcomm : Wᴴ * W = 1 := mul_eq_one_comm.mp (berryCartesianCarrierGauge_unitary p hp)
  change A false = Wᴴ * A true * W + Wᴴ * dW
  apply Matrix.ext_of_mulVec_single
  intro j
  let u : Fin 432 → ℂ := Pi.single j 1
  let σ := BerryBundle.realCarrierConstant false (berryColumnCoordinates.symm u)
  let f (b : Bool) (z : ℝ × ℝ) := berryFiberCoordinates b (r b z) (σ (r b z))
  have hd (b : Bool) : MDifferentiableAt I ((I).prod 𝓘(ℝ, F))
      (fun q => TotalSpace.mk' F q (σ q)) (r b (x b)) := by
    rw [hr b]
    exact berryConstant_differentiable false (berryColumnCoordinates.symm u) hN
  have hn : f false = fun _ => u :=
    funext fun z => berryFiberCoordinates_constant false (berryInverse_mem_frame false z) u
  have hnear : f true =ᶠ[𝓝 (x true)] fun z =>
      (berryCartesianOverlapGauge (berryStereographicInverse true z)).mulVec u := by
    have hmem : ∀ᶠ z in 𝓝 (x true), r true z ∈ (berryStereographicChart false).source :=
      (stereographic_inverse_smooth true).continuous.continuousAt.eventually
        ((berryStereographicChart false).open_source.mem_nhds (by rw [hr true]; exact hp.1))
    filter_upwards [hmem] with z hz
    have hz' : r true z ∈ BerryBundle.north ∩ BerryBundle.south :=
      ⟨hz, (berryStereographicChart true).mapsTo_symm (mem_univ z)⟩
    have hzN : r true z ∈ (BerryBundle.realCarrierTrivialization false).baseSet := by
      rw [BerryBundle.realCarrierTrivialization_baseSet]
      exact hz
    change berryFiberCoordinates true (r true z) (σ (r true z)) = _
    rw [BerryBundle.realCarrier_coordinates_transition _ hz',
      berryFiberCoordinates_constant false hzN u, ← berryCartesianOverlapGauge_eq _ hz']
    rfl
  have hfs : f true (x true) = W.mulVec u := by
    change berryFiberCoordinates true (r true (x true)) (σ (r true (x true))) = _
    rw [hr true, BerryBundle.realCarrier_coordinates_transition p hp,
      berryFiberCoordinates_constant false hN u]
  have hfds : fderiv ℝ (f true) (x true) (w true) = dW.mulVec u := by
    have hp' : berryStereographicInverse true (x true) = p.1 := congrArg Subtype.val (hr true)
    have hi := (berryStereographicInverse_smooth true).differentiable (by simp) (x true)
    have hW' : DifferentiableAt ℝ berryCartesianOverlapGauge (berryStereographicInverse true (x true)) := by
      rw [hp']
      exact (berryCartesianOverlapGauge_smooth.contDiffAt
        (((berryCartesianChart_open false).inter (berryCartesianChart_open true)).mem_nhds hp)).differentiableAt
        (by simp)
    have hh := (berryApplyMatrix u).hasFDerivAt.comp (x true)
      (hW'.hasFDerivAt.comp (x true) hi.hasFDerivAt)
    have hfd := (hh.congr_of_eventuallyEq hnear).fderiv
    rw [hfd, ContinuousLinearMap.comp_apply, ContinuousLinearMap.comp_apply, hp',
      berryStereographicInverse_fderiv_coordinates true p hp.2 v hv]
    rfl
  have hformula (b : Bool) :
      berryFiberCoordinates b p (cov.toFun σ p (T b)) =
        fderiv ℝ (f b) (x b) (w b) + (A b).mulVec (f b (x b)) := by
    have h := cov.chart_formula hu b (x b) (w b) σ (hd b)
    change berryFiberCoordinates b (r b (x b)) (cov.toFun σ (r b (x b)) (T b)) = _ at h
    rwa [hr b] at h
  have h0 := hformula false
  rw [hn, fderiv_const_apply, zero_apply, zero_add] at h0
  have h1 := hformula true
  rw [← hT, hfds, hfs, BerryBundle.realCarrier_coordinates_transition p hp, h0] at h1
  change W.mulVec ((A false).mulVec u) = dW.mulVec u + (A true).mulVec (W.mulVec u) at h1
  have hh := congrArg (fun z => Wᴴ.mulVec z) h1
  simp only [Matrix.mulVec_add, Matrix.mulVec_mulVec] at hh
  rw [← mul_assoc Wᴴ W, hcomm, one_mul] at hh
  change (A false).mulVec u = (Wᴴ * A true * W + Wᴴ * dW).mulVec u
  rw [Matrix.add_mulVec, mul_assoc Wᴴ, add_comm]
  exact hh

/-- Every smooth unitary bundled derivative yields a connection in the
stereographic model, without an ambient-connection hypothesis. -/
def BerryBundledCovariantDerivative.toStereographic (cov : BerryBundledCovariantDerivative)
    [CovariantDerivative.ContMDiffCovariantDerivative cov ∞] (hu : cov.IsUnitary) :
    BerryStereographicConnection where
  coefficient := cov.chartCoefficient
  smooth := cov.chartCoefficient_smooth
  skew := cov.chartCoefficient_skew hu
  overlap := cov.chartCoefficient_overlap hu

end CHO
