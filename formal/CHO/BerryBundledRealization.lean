module

public import CHO.BerryBundledTransport

@[expose] public section

noncomputable section
open Bundle Filter IsManifold Set
open scoped ContDiff Manifold Matrix Matrix.Norms.Frobenius Topology
namespace CHO

local instance berryBundledRealizationTopology (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _
          Matrix.frobeniusNormedAddCommGroup)))

local notation "I" => 𝓘(ℝ, ℝ × ℝ)
local notation "F" => BerryBundle.CarrierModel
local notation "E" => BerryBundle.realCore.Fiber ×ᵇ Bundle.Trivial BlochSphere (Fin 431 → ℂ)
local notation "K" => (Fin 2 ⊕ Fin 431)
local notation "V" => (K → ℂ)
local notation "R3" => (ℝ × ℝ × ℝ)
local notation "AForm" => (R3 → R3 →L[ℝ] Matrix K K ℂ)

private def berryMatVecL (ι κ : Type*) [Fintype ι] [Fintype κ] :
    Matrix ι κ ℂ →L[ℝ] ((κ → ℂ) →L[ℝ] (ι → ℂ)) :=
  LinearMap.toContinuousLinearMap
    { toFun := fun M => (M.mulVecLin.restrictScalars ℝ).toContinuousLinearMap
      map_add' := by
        intro M N
        exact ContinuousLinearMap.ext (Matrix.add_mulVec M N)
      map_smul' := by
        intro c M
        exact ContinuousLinearMap.ext (Matrix.smul_mulVec c M) }

private def berryCarrierInChart (b : Bool) (p : BlochSphere) : E p →L[ℝ] V :=
  (berryMatVecL K (Fin 432) (berryCartesianCarrierFrame b p.1)).comp
    (berryColumnCoordinates.toContinuousLinearMap.comp
      ((BerryBundle.realCarrierTrivialization b).continuousLinearMapAt ℝ p))

private def berryCarrierOutChart (b : Bool) (p : BlochSphere) : V →L[ℝ] E p :=
  ((BerryBundle.realCarrierTrivialization b).symmL ℝ p).comp
    (berryColumnCoordinates.symm.toContinuousLinearMap.comp
      (berryMatVecL (Fin 432) K (berryCartesianCarrierFrame b p.1)ᴴ))

private theorem berryRealCarrier_chart_mem (b : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart b) : p ∈ (BerryBundle.realCarrierTrivialization b).baseSet := by
  rw [BerryBundle.realCarrierTrivialization_baseSet]
  exact hp

private theorem berryCarrierOutChart_coords (b : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart b) (z : V) :
    berryFiberCoordinates b p (berryCarrierOutChart b p z) = (berryCartesianCarrierFrame b p.1)ᴴ *ᵥ z := by
  unfold berryFiberCoordinates
  change berryColumnCoordinates ((BerryBundle.realCarrierTrivialization b).continuousLinearMapAt ℝ p
    ((BerryBundle.realCarrierTrivialization b).symmL ℝ p (berryColumnCoordinates.symm _))) = _
  rw [Trivialization.continuousLinearMapAt_symmL _ (berryRealCarrier_chart_mem b p hp),
    ContinuousLinearEquiv.apply_symm_apply]
  rfl

private theorem berryFiberCoordinates_injective (b : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart b) : Function.Injective (berryFiberCoordinates b p) := by
  intro v u he
  have h := berryColumnCoordinates.injective he
  let e := BerryBundle.realCarrierTrivialization b
  have hs (z : E p) : e.symmL ℝ p (e.continuousLinearMapAt ℝ p z) = z :=
    e.symmL_continuousLinearMapAt (berryRealCarrier_chart_mem b p hp) z
  exact (hs v).symm.trans ((congrArg (e.symmL ℝ p) h).trans (hs u))

private theorem berryCarrierInChart_overlap (p : BlochSphere)
    (hp : p ∈ BerryBundle.north ∩ BerryBundle.south) :
    berryCarrierInChart false p = berryCarrierInChart true p := by
  apply ContinuousLinearMap.ext
  intro z
  change (berryCartesianCarrierFrame false p.1) *ᵥ berryFiberCoordinates false p z =
    (berryCartesianCarrierFrame true p.1) *ᵥ berryFiberCoordinates true p z
  rw [BerryBundle.realCarrier_coordinates_transition p hp, Matrix.mulVec_mulVec,
    berryCartesianCarrierFrame_overlap p hp]

private theorem berryCarrierOutChart_overlap (p : BlochSphere)
    (hp : p ∈ BerryBundle.north ∩ BerryBundle.south) :
    berryCarrierOutChart false p = berryCarrierOutChart true p := by
  apply ContinuousLinearMap.ext
  intro z
  apply berryFiberCoordinates_injective true p hp.2
  rw [BerryBundle.realCarrier_coordinates_transition p hp (berryCarrierOutChart false p z),
    berryCarrierOutChart_coords false p hp.1, berryCarrierOutChart_coords true p hp.2,
    berryCartesianCarrierFrame_overlap p hp, Matrix.conjTranspose_mul, Matrix.mulVec_mulVec,
    ← Matrix.mul_assoc, berryCartesianCarrierGauge_unitary p hp, Matrix.one_mul]

private def berryCarrierChart (p : BlochSphere) : Bool :=
  open Classical in if p ∈ BerryBundle.north then false else true

private theorem berryCarrierChart_mem (p : BlochSphere) : p.1 ∈ berryCartesianChart (berryCarrierChart p) := by
  unfold berryCarrierChart
  split
  · assumption
  · rename_i hn
    obtain ⟨b, hb⟩ := mem_iUnion.mp
      (berryCartesianChart_cover (berryCartesianSphere_of_equation p.1 p.2))
    cases b
    · exact (hn hb).elim
    · exact hb

/-- Inclusion of the realified Berry carrier in the trivial ambient space. -/
@[no_expose] def berryBundledCarrierIn (p : BlochSphere) : E p →L[ℝ] V :=
  berryCarrierInChart (berryCarrierChart p) p

/-- Adjoint of the inclusion, defined using any frame containing the point. -/
@[no_expose] def berryBundledCarrierOut (p : BlochSphere) : V →L[ℝ] E p :=
  berryCarrierOutChart (berryCarrierChart p) p

private theorem berrySameOnCharts {T : Type*} (f : Bool → T) (p : BlochSphere)
    (h : p ∈ BerryBundle.north ∩ BerryBundle.south → f false = f true)
    (b : Bool) (hb : p.1 ∈ berryCartesianChart b) : f (berryCarrierChart p) = f b := by
  have hpick := berryCarrierChart_mem p
  revert hpick
  cases berryCarrierChart p <;> cases b <;> intro hpick
  · rfl
  · exact h ⟨hpick, hb⟩
  · exact (h ⟨hb, hpick⟩).symm
  · rfl

theorem berryBundledCarrierIn_apply (b : Bool) (p : BlochSphere)
    (hb : p.1 ∈ berryCartesianChart b) (z : E p) :
    berryBundledCarrierIn p z = (berryCartesianCarrierFrame b p.1) *ᵥ berryFiberCoordinates b p z :=
  DFunLike.congr_fun (berrySameOnCharts (fun c => berryCarrierInChart c p) p
    (berryCarrierInChart_overlap p) b hb) z

theorem berryBundledCarrierOut_coords (b : Bool) (p : BlochSphere)
    (hb : p.1 ∈ berryCartesianChart b) (z : V) :
    berryFiberCoordinates b p (berryBundledCarrierOut p z) = (berryCartesianCarrierFrame b p.1)ᴴ *ᵥ z := by
  unfold berryBundledCarrierOut
  rw [berrySameOnCharts (fun c => berryCarrierOutChart c p) p (berryCarrierOutChart_overlap p) b hb]
  exact berryCarrierOutChart_coords b p hb z

theorem berryBundledCarrierOut_in (p : BlochSphere) (z : E p) :
    berryBundledCarrierOut p (berryBundledCarrierIn p z) = z := by
  let b := berryCarrierChart p
  have hb := berryCarrierChart_mem p
  apply berryFiberCoordinates_injective b p hb
  rw [berryBundledCarrierOut_coords b p hb, berryBundledCarrierIn_apply b p hb,
    Matrix.mulVec_mulVec, berryCartesianCarrierFrame_orthonormal b p hb, Matrix.one_mulVec]

private theorem berryChart_smoothAt (b : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart b) : ContMDiffAt I I ∞ (berryStereographicChart b) p :=
  contMDiffAt_of_mem_maximalAtlas (subset_maximalAtlas
    (show berryStereographicChart b ∈ atlas (ℝ × ℝ) BlochSphere from mem_range_self b)) hp

private theorem berryChartInverse_smoothAt (b : Bool) (x : ℝ × ℝ) :
    ContMDiffAt I I ∞ (berryStereographicChart b).symm x :=
  contMDiffAt_symm_of_mem_maximalAtlas (subset_maximalAtlas
    (show berryStereographicChart b ∈ atlas (ℝ × ℝ) BlochSphere from mem_range_self b)) (mem_univ x)

private theorem berryBlochVal_smooth : ContMDiff I 𝓘(ℝ, R3) ∞ (Subtype.val : BlochSphere → R3) := by
  intro p
  let b := berryCarrierChart p
  let c := berryStereographicChart b
  have hp := berryCarrierChart_mem p
  have h := (berryStereographicInverse_smooth b).contDiffAt (x := c p)
  have he : ContMDiffAt I 𝓘(ℝ, R3) ∞ (fun q => berryStereographicInverse b (c q)) p :=
    h.contMDiffAt.comp p (berryChart_smoothAt b p hp)
  apply he.congr_of_eventuallyEq
  filter_upwards [c.open_source.mem_nhds hp] with q hq
  exact (berryStereographicInverse_coordinates b q hq).symm

private theorem berryCartesianCarrierFrame_smoothAt (b : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart b) :
    ContMDiffAt I 𝓘(ℝ, Matrix K (Fin 432) ℂ) ∞
      (fun q : BlochSphere => berryCartesianCarrierFrame b q.1) p :=
  ((berryCartesianCarrierFrame_smooth b).contDiffAt
    ((berryCartesianChart_open b).mem_nhds hp)).contMDiffAt.comp p (berryBlochVal_smooth p)

private theorem berryFiberCoordinates_smoothAt (b : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart b) {σ : ∀ q, E q}
    (hσ : ContMDiffAt I ((I).prod 𝓘(ℝ, F)) ∞ (fun q => TotalSpace.mk' F q (σ q)) p) :
    ContMDiffAt I 𝓘(ℝ, Fin 432 → ℂ) ∞ (fun q => berryFiberCoordinates b q (σ q)) p := by
  let e := BerryBundle.realCarrierTrivialization b
  have he := berryRealCarrier_chart_mem b p hp
  have h := ((e.contMDiffAt_iff (e.mem_source.mpr he)).mp hσ).2
  apply (berryColumnCoordinates.toContinuousLinearMap.contDiff.contMDiff.contMDiffAt.comp p h).congr_of_eventuallyEq
  filter_upwards [e.open_baseSet.mem_nhds he] with q hq
  exact congrArg berryColumnCoordinates (Trivialization.continuousLinearMapAt_apply_of_mem ℝ e hq (σ q))

private theorem berryFiberCoordinates_differentiableAt (b : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart b) {σ : ∀ q, E q}
    (hσ : MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (σ q)) p) :
    MDifferentiableAt I 𝓘(ℝ, Fin 432 → ℂ) (fun q => berryFiberCoordinates b q (σ q)) p := by
  let e := BerryBundle.realCarrierTrivialization b
  have he := berryRealCarrier_chart_mem b p hp
  have h := (e.mdifferentiableAt_section_iff I σ he).mp hσ
  apply (berryColumnCoordinates.toContinuousLinearMap.contDiff.contMDiff.mdifferentiableAt
    (by simp : (∞ : ℕ∞ω) ≠ 0) |>.comp p h).congr_of_eventuallyEq
  filter_upwards [e.open_baseSet.mem_nhds he] with q hq
  exact congrArg berryColumnCoordinates (Trivialization.continuousLinearMapAt_apply_of_mem ℝ e hq (σ q))

private def berryAmbientSection (σ : ∀ q, E q) (p : BlochSphere) : V :=
  berryBundledCarrierIn p (σ p)

private theorem berryAmbientSection_differentiableAt {σ : ∀ p, E p} {p : BlochSphere}
    (hσ : MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (σ q)) p) :
    MDifferentiableAt I 𝓘(ℝ, V) (berryAmbientSection σ) p := by
  let b := berryCarrierChart p
  have hp := berryCarrierChart_mem p
  have hF := ((berryMatVecL K (Fin 432)).contDiff.contMDiff.contMDiffAt.comp p
    (berryCartesianCarrierFrame_smoothAt b p hp)).mdifferentiableAt (by simp : (∞ : ℕ∞ω) ≠ 0)
  have hs := berryFiberCoordinates_differentiableAt b p hp hσ
  apply (hF.clm_apply hs).congr_of_eventuallyEq
  have hmem : ∀ᶠ q in 𝓝 p, q ∈ (berryStereographicChart b).source :=
    (berryStereographicChart b).open_source.mem_nhds hp
  filter_upwards [hmem] with q hq
  exact berryBundledCarrierIn_apply b q hq (σ q)

private def berryProjectedBundledOp (A : AForm) (σ : ∀ p, E p) (p : BlochSphere) :
    TangentSpace I p →L[ℝ] E p :=
  let s := berryAmbientSection σ
  (berryBundledCarrierOut p).comp (mvfderiv I s p +
    ((berryMatVecL K K).flip (s p)).comp
      ((A p.1).comp (mvfderiv I (Subtype.val : BlochSphere → R3) p)))

/-- Project the ambient derivative plus its connection one-form back onto
the actual Berry carrier. The Leibniz rule uses the fiber retraction. -/
@[no_expose] def berryProjectedBundledConnection (A : AForm) : BerryBundledCovariantDerivative where
  toFun := berryProjectedBundledOp A
  isCovariantDerivativeOnUniv := {
    add := by
      intro σ τ p hσ hτ _
      have he : berryAmbientSection (σ + τ) = berryAmbientSection σ + berryAmbientSection τ :=
        funext fun q => map_add (berryBundledCarrierIn q) (σ q) (τ q)
      simp only [berryProjectedBundledOp, he, mvfderiv_add (berryAmbientSection_differentiableAt hσ)
          (berryAmbientSection_differentiableAt hτ), Pi.add_apply, map_add,
        ContinuousLinearMap.add_comp, ContinuousLinearMap.comp_add]
      abel
    leibniz := by
      intro σ g p hσ hg _
      have he : berryAmbientSection (g • σ) = g • berryAmbientSection σ :=
        funext fun q => map_smul (berryBundledCarrierIn q) (g q) (σ q)
      apply ContinuousLinearMap.ext
      intro w
      simp only [berryProjectedBundledOp, he,
        mvfderiv_smul hg (berryAmbientSection_differentiableAt hσ), Pi.smul_apply',
        ContinuousLinearMap.comp_apply, add_apply, smul_apply,
        ContinuousLinearMap.smulRight_apply, map_smul, map_add]
      rw [show berryBundledCarrierOut p (berryAmbientSection σ p) = σ p from
        berryBundledCarrierOut_in p (σ p), smul_add]
      abel }

private theorem berryBundled_chain {Z : Type*} [NormedAddCommGroup Z] [NormedSpace ℝ Z]
    (b : Bool) (x w : ℝ × ℝ) (f : BlochSphere → Z)
    (hf : MDifferentiableAt I 𝓘(ℝ, Z) f ((berryStereographicChart b).symm x)) :
    let r := (berryStereographicChart b).symm
    mvfderiv I f (r x) (mfderiv I I r x w) = fderiv ℝ (f ∘ r) x w := by
  dsimp only
  have hr := (berryChartInverse_smoothAt b x).mdifferentiableAt (by simp)
  have h := mfderiv_comp_apply x hf hr w
  exact h.symm.trans (by rw [mfderiv_eq_fderiv]; rfl)

/-- In the actual Berry frame, the constructed bundled operator has the
projected coefficient of the ambient one-form. -/
theorem berryProjectedBundledConnection_chart_formula (A : AForm)
    (b : Bool) (x w : ℝ × ℝ) (σ : ∀ p, E p)
    (hσ : MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (σ q))
      ((berryStereographicChart b).symm x)) :
    let r := (berryStereographicChart b).symm
    let u := fun y => berryFiberCoordinates b (r y) (σ (r y))
    berryFiberCoordinates b (r x)
        ((berryProjectedBundledConnection A).toFun σ (r x) (mfderiv I I r x w)) =
      fderiv ℝ u x w + (berryStereographicProjectedCoefficient A b x w).mulVec (u x) := by
  dsimp only
  let r := (berryStereographicChart b).symm
  let u := fun y => berryFiberCoordinates b (r y) (σ (r y))
  let G := berryStereographicReferenceFrame b
  let s := berryAmbientSection σ
  let D := fderiv ℝ G x w
  let B := A (berryStereographicInverse b x) (fderiv ℝ (berryStereographicInverse b) x w)
  have hp (y : ℝ × ℝ) : (r y).1 ∈ berryCartesianChart b :=
    (berryStereographicChart b).mapsTo_symm (mem_univ y)
  have hsu (y : ℝ × ℝ) : s (r y) = (G y).mulVec (u y) :=
    berryBundledCarrierIn_apply b (r y) (hp y) (σ (r y))
  have hr := (berryChartInverse_smoothAt b x).mdifferentiableAt (by simp)
  have hu : DifferentiableAt ℝ u x := mdifferentiableAt_iff_differentiableAt.mp
    ((berryFiberCoordinates_differentiableAt b (r x) (hp x) hσ).comp x hr)
  have hG := (berryStereographicReferenceFrame_smooth b).differentiable (by simp) x
  have hv := berryBundled_chain b x w (Subtype.val : BlochSphere → R3)
    ((berryBlochVal_smooth (r x)).mdifferentiableAt (by simp))
  have hs := berryBundled_chain b x w s (berryAmbientSection_differentiableAt hσ)
  have hder : fderiv ℝ (s ∘ r) x w = (G x).mulVec (fderiv ℝ u x w) + D.mulVec (u x) := by
    have he : s ∘ r = fun y => (berryMatVecL K (Fin 432) (G y)) (u y) := funext hsu
    have hprod := ((berryMatVecL K (Fin 432)).hasFDerivAt.comp x hG.hasFDerivAt).clm_apply hu.hasFDerivAt
    rw [he]
    exact DFunLike.congr_fun hprod.fderiv w
  change berryFiberCoordinates b (r x)
      (berryProjectedBundledOp A σ (r x) (mfderiv I I r x w)) = _
  rw [berryProjectedBundledOp, ContinuousLinearMap.comp_apply, berryBundledCarrierOut_coords b (r x) (hp x)]
  simp only [add_apply, ContinuousLinearMap.comp_apply]
  change mvfderiv I (Subtype.val : BlochSphere → R3) (r x) (mfderiv I I r x w) =
    fderiv ℝ (berryStereographicInverse b) x w at hv
  rw [hs, hv, hder, show berryAmbientSection σ (r x) = (G x).mulVec (u x) from hsu x]
  change (G x)ᴴ *ᵥ ((G x) *ᵥ (fderiv ℝ u x w) + D *ᵥ u x + B *ᵥ ((G x) *ᵥ u x)) =
    fderiv ℝ u x w + ((G x)ᴴ * D + (G x)ᴴ * B * G x) *ᵥ u x
  have hunit : (G x)ᴴ * G x = 1 := berryCartesianCarrierFrame_orthonormal b (r x) (hp x)
  simp only [Matrix.mulVec_add, Matrix.add_mulVec, Matrix.mulVec_mulVec, hunit,
    Matrix.one_mulVec, Matrix.mul_assoc]
  abel

/-- Smooth ambient potentials yield smooth bundled derivatives. This is
proved in the actual tangent and carrier trivializations of the Hom bundle. -/
theorem berryProjectedBundledConnection_smooth (A : AForm)
    (hA : ContDiff ℝ ∞ A) (hs : ∀ p v, (A p v)ᴴ = -A p v) :
    CovariantDerivative.ContMDiffCovariantDerivative (berryProjectedBundledConnection A) ∞ where
  contMDiff := ⟨by
    intro σ hσ
    have hσ' : ContMDiff I ((I).prod 𝓘(ℝ, F)) ∞ (fun q => TotalSpace.mk' F q (σ q)) :=
      contMDiffOn_univ.mp (by simpa using hσ)
    intro p _
    let b := berryCarrierChart p
    let c := berryStereographicChart b
    let e := BerryBundle.realCarrierTrivialization b
    let eT := trivializationAt (ℝ × ℝ) (TangentSpace I) p
    let eH := eT.continuousLinearMap (RingHom.id ℝ) e
    let a := BerryStereographicConnection.ofAmbient A hA hs
    let u := fun y => berryFiberCoordinates b (c.symm y) (σ (c.symm y))
    let H : (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] F := fun y =>
      berryColumnCoordinates.symm.toContinuousLinearMap.comp
        (fderiv ℝ u y + ((berryMatVecL (Fin 432) (Fin 432)).flip (u y)).comp (a.coefficient b y))
    let Ψ := berryBundledHomValue (berryProjectedBundledConnection A) σ
    have hp : p ∈ c.source := berryCarrierChart_mem p
    have hchart : chartAt (ℝ × ℝ) p = c := rfl
    have hT (q : BlochSphere) (hq : q ∈ c.source) :
        eT.symmL ℝ q = mfderiv I I c.symm (c q) := by
      have hq' : q ∈ (chartAt (ℝ × ℝ) p).source := hchart.symm ▸ hq
      have he : eT.symmL ℝ q = mfderivWithin I I (extChartAt I p).symm (range I) (extChartAt I p q) :=
        TangentBundle.symmL_trivializationAt hq'
      have hI : range I = univ := by simp
      rw [hI, mfderivWithin_univ] at he
      change eT.symmL ℝ q = mfderiv I I (chartAt (ℝ × ℝ) p).symm (chartAt (ℝ × ℝ) p q) at he
      exact hchart ▸ he
    have hu : ContDiff ℝ ∞ u := by
      rw [← contMDiff_iff_contDiff]
      intro y
      have hy : (c.symm y).1 ∈ berryCartesianChart b := c.mapsTo_symm (mem_univ y)
      exact (berryFiberCoordinates_smoothAt b (c.symm y) hy (hσ' (c.symm y))).comp y
        (berryChartInverse_smoothAt b y)
    have hH : ContDiff ℝ ∞ H := by
      apply contDiff_clm_apply_iff.mpr
      intro w
      have h1 := (hu.fderiv_right (m := ∞) (by simp)).clm_apply (contDiff_const (c := w))
      have h2 := (berryMatVecL (Fin 432) (Fin 432)).contDiff.comp
        ((a.smooth b).clm_apply (contDiff_const (c := w)))
      exact berryColumnCoordinates.symm.toContinuousLinearMap.contDiff.comp (h1.add (h2.clm_apply hu))
    have hmem : Ψ p ∈ eH.source := eH.mem_source.mpr
      ⟨by rwa [TangentBundle.trivializationAt_baseSet, hchart], berryRealCarrier_chart_mem b p hp⟩
    have hHc : ContMDiffAt I 𝓘(ℝ, (ℝ × ℝ) →L[ℝ] F) ∞ (H ∘ c) p :=
      hH.contMDiff.contMDiffAt.comp p (berryChart_smoothAt b p hp)
    have hfiber : ContMDiffAt I 𝓘(ℝ, (ℝ × ℝ) →L[ℝ] F) ∞ (fun q => (eH (Ψ q)).2) p := by
      apply hHc.congr_of_eventuallyEq
      filter_upwards [c.open_source.mem_nhds hp] with q hq
      apply ContinuousLinearMap.ext
      intro w
      have hq' := c.left_inv hq
      have hdiff : MDifferentiableAt I ((I).prod 𝓘(ℝ, F))
          (fun q => TotalSpace.mk' F q (σ q)) (c.symm (c q)) := by
        rw [hq']
        exact (hσ' q).mdifferentiableAt (by simp)
      have hlocal := berryProjectedBundledConnection_chart_formula A b (c q) w σ hdiff
      dsimp only at hlocal
      rw [← BerryStereographicConnection.ofAmbient_coefficient A hA hs] at hlocal
      change berryFiberCoordinates b (c.symm (c q)) ((berryProjectedBundledConnection A).toFun σ
        (c.symm (c q)) (mfderiv I I c.symm (c q) w)) =
        fderiv ℝ u (c q) w + (a.coefficient b (c q) w).mulVec (u (c q)) at hlocal
      rw [hq'] at hlocal
      apply berryColumnCoordinates.injective
      rw [Bundle.Trivialization.continuousLinearMap_apply]
      change berryFiberCoordinates b q ((berryProjectedBundledConnection A).toFun σ q
        (eT.symmL ℝ q w)) =
        berryColumnCoordinates (berryColumnCoordinates.symm
          (fderiv ℝ u (c q) w + (a.coefficient b (c q) w).mulVec (u (c q))))
      rw [ContinuousLinearEquiv.apply_symm_apply, hT q hq]
      exact hlocal
    exact ((eH.contMDiffAt_iff hmem).mpr ⟨contMDiffAt_id, hfiber⟩).contMDiffWithinAt⟩

private theorem berryChart_tangent_inverse (b : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart b) (w : TangentSpace I p) :
    mfderiv I I (berryStereographicChart b).symm (berryStereographicChart b p)
      (mfderiv I I (berryStereographicChart b) p w) = w := by
  let c := berryStereographicChart b
  have he : c.symm ∘ c =ᶠ[𝓝 p] id := by
    filter_upwards [c.open_source.mem_nhds hp] with q hq
    exact c.left_inv hq
  have he' : mfderiv I I (c.symm ∘ c) p = mfderiv I I id p := he.mfderiv_eq
  have h := mfderiv_comp_apply p ((berryChartInverse_smoothAt b (c p)).mdifferentiableAt (by simp))
    ((berryChart_smoothAt b p hp).mdifferentiableAt (by simp)) w
  exact h.symm.trans ((DFunLike.congr_fun he' w).trans (by rw [mfderiv_id]; rfl))

private theorem berryProjectedBundledConnection_formulaAt (A : AForm)
    (b : Bool) (p : BlochSphere) (hp : p.1 ∈ berryCartesianChart b)
    (w : TangentSpace I p) (σ : ∀ q, E q)
    (hσ : MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (σ q)) p) :
    let c := berryStereographicChart b
    berryFiberCoordinates b p ((berryProjectedBundledConnection A).toFun σ p w) =
      mvfderiv I (fun q => berryFiberCoordinates b q (σ q)) p w +
        (berryStereographicProjectedCoefficient A b (c p) (mfderiv I I c p w)).mulVec
          (berryFiberCoordinates b p (σ p)) := by
  dsimp only
  let c := berryStereographicChart b
  let y := c p
  let v : ℝ × ℝ := mfderiv I I c p w
  let s := fun q => berryFiberCoordinates b q (σ q)
  have hy : c.symm y = p := c.left_inv hp
  have hσ' : MDifferentiableAt I ((I).prod 𝓘(ℝ, F))
      (fun q => TotalSpace.mk' F q (σ q)) (c.symm y) := hy.symm ▸ hσ
  have hd := berryBundled_chain b y v s (hy.symm ▸ berryFiberCoordinates_differentiableAt b p hp hσ)
  have hf := berryProjectedBundledConnection_chart_formula A b y v σ hσ'
  change berryFiberCoordinates b (c.symm y)
    ((berryProjectedBundledConnection A).toFun σ (c.symm y) (mfderiv I I c.symm y v)) =
    fderiv ℝ (s ∘ c.symm) y v + (berryStereographicProjectedCoefficient A b y v).mulVec (s (c.symm y)) at hf
  change mvfderiv I s (c.symm y) (mfderiv I I c.symm y v) = fderiv ℝ (s ∘ c.symm) y v at hd
  rw [← hd, hy] at hf
  have hw : mfderiv I I c.symm y v = w := berryChart_tangent_inverse b p hp w
  exact (congrArg (fun z : TangentSpace I p =>
    berryFiberCoordinates b p ((berryProjectedBundledConnection A).toFun σ p z)) hw).symm.trans
    (hf.trans (congrArg (fun z : TangentSpace I p => mvfderiv I s p z +
      (berryStereographicProjectedCoefficient A b y v).mulVec (s p)) hw))

local notation "U" => (Fin 432 → ℂ)

private def berryTimesI : U →L[ℝ] U :=
  Complex.I • (ContinuousLinearMap.id ℂ U).restrictScalars ℝ

private theorem berryFiberCoordinates_const (b : Bool) (q : BlochSphere)
    (hq : q.1 ∈ berryCartesianChart b) (v : U) :
    berryFiberCoordinates b q
      (BerryBundle.realCarrierConstant b (berryColumnCoordinates.symm v) q) = v := by
  unfold berryFiberCoordinates BerryBundle.realCarrierConstant
  rw [Trivialization.continuousLinearMapAt_symmL _ (berryRealCarrier_chart_mem b q hq),
    ContinuousLinearEquiv.apply_symm_apply]

private theorem berryFiberCoordinates_differentiable_iff (b : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart b) {σ : ∀ q, E q} :
    MDifferentiableAt I ((I).prod 𝓘(ℝ, F)) (fun q => TotalSpace.mk' F q (σ q)) p ↔
      MDifferentiableAt I 𝓘(ℝ, U) (fun q => berryFiberCoordinates b q (σ q)) p := by
  refine ⟨berryFiberCoordinates_differentiableAt b p hp, fun h => ?_⟩
  let e := BerryBundle.realCarrierTrivialization b
  have he := berryRealCarrier_chart_mem b p hp
  apply (e.mdifferentiableAt_section_iff I σ he).mpr
  apply ((berryColumnCoordinates.symm.toContinuousLinearMap.contDiff.contMDiff.mdifferentiableAt
    (by simp : (∞ : ℕ∞ω) ≠ 0)).comp p h).congr_of_eventuallyEq
  filter_upwards [e.open_baseSet.mem_nhds he] with q hq
  change (e (TotalSpace.mk' F q (σ q))).2 =
    berryColumnCoordinates.symm (berryColumnCoordinates (e.continuousLinearMapAt ℝ q (σ q)))
  rw [ContinuousLinearEquiv.symm_apply_apply, Trivialization.continuousLinearMapAt_apply_of_mem ℝ e hq]

private theorem berryHermitian_add_left (x y z : U) :
    berryHermitian (x + y) z = berryHermitian x z + berryHermitian y z :=
  show star (x + y) ⬝ᵥ z = _ by rw [star_add, add_dotProduct]; rfl

private theorem berryHermitian_add_right (x y z : U) :
    berryHermitian x (y + z) = berryHermitian x y + berryHermitian x z :=
  dotProduct_add _ _ _

private def berryHermitianCLM : U →L[ℝ] U →L[ℝ] ℂ :=
  LinearMap.toContinuousLinearMap
    { toFun := fun x => LinearMap.toContinuousLinearMap
        { toFun := berryHermitian x
          map_add' := berryHermitian_add_right x
          map_smul' := fun c y => dotProduct_smul _ _ _ }
      map_add' := fun x y => ContinuousLinearMap.ext (berryHermitian_add_left x y)
      map_smul' := fun c x => ContinuousLinearMap.ext fun y => by
        change star (c • x) ⬝ᵥ y = c • (star x ⬝ᵥ y)
        rw [star_smul, star_trivial, smul_dotProduct] }

private theorem berryHermitian_skew {B : Matrix (Fin 432) (Fin 432) ℂ} (hB : Bᴴ = -B) (u v : U) :
    berryHermitian (B.mulVec u) v + berryHermitian u (B.mulVec v) = 0 := by
  change star (B.mulVec u) ⬝ᵥ v + star u ⬝ᵥ (B.mulVec v) = 0
  rw [Matrix.star_mulVec, ← Matrix.dotProduct_mulVec, hB, Matrix.neg_mulVec, dotProduct_neg,
    neg_add_cancel]

/-- Projecting a smooth skew ambient connection preserves the complex structure
and Hermitian metric of the Berry carrier. -/
theorem berryProjectedBundledConnection_unitary (A : AForm)
    (hA : ContDiff ℝ ∞ A) (hs : ∀ p v, (A p v)ᴴ = -A p v) :
    (berryProjectedBundledConnection A).IsUnitary := by
  constructor
  · intro b p σ hp hσ w
    rw [BerryBundle.realCarrierTrivialization_baseSet] at hp
    let s := fun q => berryFiberCoordinates b q (σ q)
    let t := fun q => berryFiberCoordinates b q (berryChartImaginary b σ q)
    have he : t =ᶠ[𝓝 p] berryTimesI ∘ s := by
      filter_upwards [(berryStereographicChart b).open_source.mem_nhds hp] with q hq
      exact berryFiberCoordinates_const b q hq _
    have hd := berryTimesI.hasMFDerivAt.comp p
      (berryFiberCoordinates_differentiableAt b p hp hσ).hasMFDerivAt
    have ht := hd.congr_of_eventuallyEq he
    have hσi := (berryFiberCoordinates_differentiable_iff b p hp).mpr ht.mdifferentiableAt
    let c := berryStereographicChart b
    let B := berryStereographicProjectedCoefficient A b (c p) (mfderiv I I c p w)
    rw [berryProjectedBundledConnection_formulaAt A b p hp w _ hσi,
      berryProjectedBundledConnection_formulaAt A b p hp w _ hσ]
    change mvfderiv I t p w + B.mulVec (t p) =
      Complex.I • (mvfderiv I s p w + B.mulVec (s p))
    have hd' : mvfderiv I t p w = Complex.I • mvfderiv I s p w :=
      DFunLike.congr_fun ht.mfderiv w
    have he' : t p = Complex.I • s p := he.eq_of_nhds
    rw [hd', he', Matrix.mulVec_smul, smul_add]
  · intro b p σ τ hp hσ hτ w
    rw [BerryBundle.realCarrierTrivialization_baseSet] at hp
    let s := fun q => berryFiberCoordinates b q (σ q)
    let t := fun q => berryFiberCoordinates b q (τ q)
    let c := berryStereographicChart b
    let y := c p
    let v : ℝ × ℝ := mfderiv I I c p w
    let B := berryStereographicProjectedCoefficient A b y v
    have hy : c.symm y = p := c.left_inv hp
    have hv : mfderiv I I c.symm y v = w := berryChart_tangent_inverse b p hp w
    have hs' := berryFiberCoordinates_differentiableAt b p hp hσ
    have ht' := berryFiberCoordinates_differentiableAt b p hp hτ
    have hr := (berryChartInverse_smoothAt b y).mdifferentiableAt (by simp)
    have hsc := ((hy.symm ▸ hs').comp y hr).differentiableAt
    have htc := ((hy.symm ▸ ht').comp y hr).differentiableAt
    have hst : MDifferentiableAt I 𝓘(ℝ, ℂ) (fun q => berryHermitian (s q) (t q)) p :=
      (berryHermitianCLM.hasMFDerivAt.mdifferentiableAt.comp p hs').clm_apply ht'
    have hprod := ((berryHermitianCLM.hasFDerivAt.comp y hsc.hasFDerivAt).clm_apply
      htc.hasFDerivAt).fderiv
    have chain {G : Type} [NormedAddCommGroup G] [NormedSpace ℝ G] (f : BlochSphere → G)
        (hf : MDifferentiableAt I 𝓘(ℝ, G) f p) :
        mvfderiv I f p w = fderiv ℝ (f ∘ c.symm) y v := by
      have h := berryBundled_chain b y v f (hy.symm ▸ hf)
      change mvfderiv I f (c.symm y) (mfderiv I I c.symm y v) =
        fderiv ℝ (f ∘ c.symm) y v at h
      rw [hy] at h
      exact (congrArg (fun z : TangentSpace I p => mvfderiv I f p z) hv).symm.trans h
    rw [berryProjectedBundledConnection_formulaAt A b p hp w σ hσ,
      berryProjectedBundledConnection_formulaAt A b p hp w τ hτ]
    change mvfderiv I (fun q => berryHermitian (s q) (t q)) p w =
      berryHermitian (mvfderiv I s p w + B.mulVec (s p)) (t p) +
      berryHermitian (s p) (mvfderiv I t p w + B.mulVec (t p))
    rw [chain _ hst, berryHermitian_add_left, berryHermitian_add_right]
    have hB : Bᴴ = -B := by
      change (berryStereographicProjectedCoefficient A b y v)ᴴ =
        -berryStereographicProjectedCoefficient A b y v
      rw [← BerryStereographicConnection.ofAmbient_coefficient A hA hs]
      exact (BerryStereographicConnection.ofAmbient A hA hs).skew b y v
    have hcancel := berryHermitian_skew hB (s p) (t p)
    refine (DFunLike.congr_fun hprod v).trans ?_
    change berryHermitian (s (c.symm y)) (fderiv ℝ (t ∘ c.symm) y v) +
      berryHermitian (fderiv ℝ (s ∘ c.symm) y v) (t (c.symm y)) = _
    rw [hy, ← chain s hs', ← chain t ht']
    linear_combination -hcancel

theorem berryProjectedBundledConnection_coefficient (A : AForm)
    (b : Bool) (x w : ℝ × ℝ) :
    (berryProjectedBundledConnection A).chartCoefficient b x w =
      berryStereographicProjectedCoefficient A b x w := by
  let c := berryStereographicChart b
  let p := c.symm x
  let e := BerryBundle.realCarrierTrivialization b
  have hbase (y : ℝ × ℝ) : (c.symm y).1 ∈ berryCartesianChart b :=
    c.mapsTo_symm (mem_univ y)
  have hp := berryRealCarrier_chart_mem b p (hbase x)
  ext i j
  rw [BerryBundledCovariantDerivative.chartCoefficient_apply]
  let u : U := Pi.single j 1
  let σ := BerryBundle.realCarrierConstant b (berryColumnCoordinates.symm u)
  have hσ := ((BerryBundle.realCarrierConstant_smooth b (berryColumnCoordinates.symm u)).contMDiffAt
    (e.open_baseSet.mem_nhds hp)).mdifferentiableAt (by simp)
  have hconst : (fun y => berryFiberCoordinates b (c.symm y) (σ (c.symm y))) = fun _ => u :=
    funext fun y => berryFiberCoordinates_const b _ (hbase y) u
  have h := berryProjectedBundledConnection_chart_formula A b x w σ hσ
  change berryFiberCoordinates b p
    ((berryProjectedBundledConnection A).toFun σ p (mfderiv I I c.symm x w)) =
    fderiv ℝ (fun y => berryFiberCoordinates b (c.symm y) (σ (c.symm y))) x w +
      (berryStereographicProjectedCoefficient A b x w).mulVec
        ((fun y => berryFiberCoordinates b (c.symm y) (σ (c.symm y))) x) at h
  rw [hconst, fderiv_const_apply, zero_apply, zero_add] at h
  change berryColumnCoordinates (e (TotalSpace.mk' F p
    ((berryProjectedBundledConnection A).toFun σ p (mfderiv I I c.symm x w)))).2 i = _
  rw [← Trivialization.continuousLinearMapAt_apply_of_mem ℝ e hp]
  change (berryFiberCoordinates b p
    ((berryProjectedBundledConnection A).toFun σ p (mfderiv I I c.symm x w))) i = _
  rw [h]
  exact congrFun (Matrix.mulVec_single_one _ j) i

/-- Every smooth unitary stereographic connection is realized by a smooth
unitary bundled covariant derivative with exactly those coefficients. -/
theorem BerryStereographicConnection.bundled_realization (a : BerryStereographicConnection) :
    ∃ (cov : BerryBundledCovariantDerivative)
      (h : CovariantDerivative.ContMDiffCovariantDerivative cov ∞) (hu : cov.IsUnitary),
      @BerryBundledCovariantDerivative.toStereographic cov h hu = a := by
  obtain ⟨A, hA, hs, hc⟩ := a.ambient_realization
  let cov := berryProjectedBundledConnection A
  let h := berryProjectedBundledConnection_smooth A hA hs
  let hu := berryProjectedBundledConnection_unitary A hA hs
  refine ⟨cov, h, hu, ?_⟩
  have he : (cov.toStereographic hu).coefficient = a.coefficient := by
    funext b x
    apply ContinuousLinearMap.ext
    intro w
    exact (berryProjectedBundledConnection_coefficient A b x w).trans (hc b x w)
  generalize cov.toStereographic hu = a' at he ⊢
  cases a'
  cases a
  cases he
  rfl

/-- Smooth unitary bundled derivatives with the prescribed loop holonomy
approach the Yang--Mills threshold arbitrarily closely. -/
theorem berryBundledCentralMeridian_energy_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ cov : BerryBundledCovariantDerivative,
      CovariantDerivative.ContMDiffCovariantDerivative cov ∞ ∧ cov.IsUnitary ∧
      cov.HasCentralMeridianHolonomy ∧ cov.energy < Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨a, ha, he⟩ := berryCentralMeridian_energy_approaches_bound ε hε
  obtain ⟨cov, h, hu, hr⟩ := a.bundled_realization
  let _ := h
  refine ⟨cov, h, hu, (cov.hasCentralMeridianHolonomy_iff hu).mpr ?_, ?_⟩
  · rwa [hr]
  · rwa [cov.energy_eq hu, hr]

/-- The Yang--Mills threshold is the exact, unattained infimum for smooth
unitary bundled derivatives with the specified central two-meridian holonomy. -/
theorem berryBundledCentralMeridian_energy_infimum :
    let energies := {e : ℝ | ∃ cov : BerryBundledCovariantDerivative,
      CovariantDerivative.ContMDiffCovariantDerivative cov ∞ ∧ cov.IsUnitary ∧
      cov.HasCentralMeridianHolonomy ∧ cov.energy = e}
    let threshold := Real.pi + Real.pi * (431 / 432)
    IsGLB energies threshold ∧ threshold ∉ energies := by
  dsimp only
  constructor
  · constructor
    · rintro e ⟨cov, h, hu, hc, rfl⟩
      let _ := h
      exact (cov.energy_strict_of_centralMeridianHolonomy hu hc).le
    · intro L hL
      by_contra! h
      obtain ⟨cov, hs, hu, hc, he⟩ :=
        berryBundledCentralMeridian_energy_approaches_bound _ (sub_pos.mpr h)
      have hLE := hL (show cov.energy ∈ _ from ⟨cov, hs, hu, hc, rfl⟩)
      linarith
  · rintro ⟨cov, h, hu, hc, he⟩
    let _ := h
    exact (ne_of_gt (cov.energy_strict_of_centralMeridianHolonomy hu hc)) he

end CHO
