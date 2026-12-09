module

public import CHO.BerryCartesianCoordinates
public import Mathlib.Geometry.Manifold.VectorBundle.Basic

@[expose] public section

noncomputable section
open scoped ContDiff Manifold Matrix
open Set IsManifold
namespace CHO

/-- The two stereographic coordinate maps as manifold charts on the base of
the topological Berry bundle. -/
def berryStereographicChart (b : Bool) : OpenPartialHomeomorph BlochSphere (ℝ × ℝ) where
  toFun p := berryStereographicCoordinates b p.1
  invFun x := ⟨berryStereographicInverse b x, berryStereographicInverse_equation b x⟩
  source := Subtype.val ⁻¹' berryCartesianChart b
  target := univ
  map_source' _ _ := mem_univ _
  map_target' x _ := berryStereographicInverse_mem_chart b x
  left_inv' p hp := Subtype.ext (berryStereographicInverse_coordinates b p hp)
  right_inv' x _ := berryStereographicCoordinates_inverse b x
  open_source := (berryCartesianChart_open b).preimage continuous_subtype_val
  open_target := isOpen_univ
  continuousOn_toFun :=
    (berryStereographicCoordinates_smooth b).continuousOn.comp
      continuous_subtype_val.continuousOn (fun _ hx => hx)
  continuousOn_invFun :=
    ((berryStereographicInverse_smooth b).continuous.subtype_mk _).continuousOn

open Classical in
/-- The two charts cover the Bloch sphere, with their preferred chart chosen
to be north whenever the point lies in the north chart. -/
instance berryBlochChartedSpace : ChartedSpace (ℝ × ℝ) BlochSphere where
  atlas := range berryStereographicChart
  chartAt p := berryStereographicChart
    (if p.1 ∈ berryCartesianChart false then false else true)
  mem_chart_source p := by
    change p.1 ∈ berryCartesianChart (if p.1 ∈ berryCartesianChart false then false else true)
    split
    · assumption
    · rename_i hn
      obtain ⟨b, hb⟩ := mem_iUnion.mp
        (berryCartesianChart_cover (berryCartesianSphere_of_equation p.1 p.2))
      cases b
      · exact (hn hb).elim
      · exact hb
  chart_mem_atlas _ := mem_range_self _

instance berryBlochIsManifold : IsManifold 𝓘(ℝ, ℝ × ℝ) ∞ BlochSphere := by
  apply isManifold_of_contDiffOn
  rintro _ _ ⟨b, rfl⟩ ⟨c, rfl⟩
  change ContDiffOn ℝ ∞ (berryStereographicCoordinates c ∘ berryStereographicInverse b) _
  apply (berryStereographicCoordinates_smooth c).comp
    (berryStereographicInverse_smooth b).contDiffOn
  intro x hx
  exact hx.1.2

theorem BerryBundle.phase_contMDiff :
    ContMDiffOn 𝓘(ℝ, ℝ × ℝ) 𝓘(ℝ, ℂ) ∞ BerryBundle.phase
      (BerryBundle.north ∩ BerryBundle.south) := by
  have hc : berryStereographicChart false ∈ maximalAtlas 𝓘(ℝ, ℝ × ℝ) ∞ BlochSphere :=
    subset_maximalAtlas (show berryStereographicChart false ∈ atlas (ℝ × ℝ) BlochSphere from
      mem_range_self false)
  rw [contMDiffOn_iff_source_of_mem_maximalAtlas hc (fun _ hx => hx.1), contMDiffOn_iff_contDiffOn]
  let r (x : ℝ × ℝ) : BlochSphere :=
    ⟨berryStereographicInverse false x, berryStereographicInverse_equation false x⟩
  let s := (berryStereographicChart false).extend 𝓘(ℝ, ℝ × ℝ) ''
    (BerryBundle.north ∩ BerryBundle.south)
  let f := BerryBundle.xy ∘ r
  change ContDiffOn ℝ ∞ (BerryBundle.phase ∘ r) s
  have hxy : ContDiff ℝ ∞ f := by
    change ContDiff ℝ ∞
      (fun x => ((berryStereographicInverse false x).1 : ℂ) +
        Complex.I * ((berryStereographicInverse false x).2.1 : ℂ))
    have hr := berryStereographicInverse_smooth false
    exact (Complex.ofRealCLM.contDiff.comp hr.fst).add
      (contDiff_const.mul (Complex.ofRealCLM.contDiff.comp hr.snd.fst))
  have hn (x : ℝ × ℝ) (hx : x ∈ s) : f x ≠ 0 := by
    obtain ⟨p, hp, rfl⟩ := hx
    have he : r (berryStereographicCoordinates false p.1) = p :=
      Subtype.ext (berryStereographicInverse_coordinates false p hp.1)
    change BerryBundle.xy (r (berryStereographicCoordinates false p.1)) ≠ 0
    rw [he]
    exact BerryBundle.xy_ne_zero p hp
  change ContDiffOn ℝ ∞ (fun x => f x / Complex.ofReal ‖f x‖) s
  have hd : ContDiffOn ℝ ∞ (fun x => Complex.ofReal ‖f x‖) s :=
    Complex.ofRealCLM.contDiff.comp_contDiffOn (hxy.contDiffOn.norm ℝ hn)
  simp only [div_eq_mul_inv]
  exact hxy.contDiffOn.mul
    (hd.fun_inv (fun x hx => by exact_mod_cast norm_ne_zero_iff.mpr (hn x hx)))

/-- Real scalar restriction of the existing Berry bundle core: its
trivializations use exactly the same maps on the complex fibers. -/
def BerryBundle.realCore : VectorBundleCore ℝ BlochSphere ℂ Bool where
  baseSet := BerryBundle.core.baseSet
  isOpen_baseSet := BerryBundle.core.isOpen_baseSet
  indexAt := BerryBundle.core.indexAt
  mem_baseSet_at := BerryBundle.core.mem_baseSet_at
  coordChange i j x := (BerryBundle.core.coordChange i j x).restrictScalars ℝ
  coordChange_self := BerryBundle.core.coordChange_self
  continuousOn_coordChange i j :=
    (ContinuousLinearMap.continuous_restrictScalars ℝ).comp_continuousOn
      (BerryBundle.core.continuousOn_coordChange i j)
  coordChange_comp := BerryBundle.core.coordChange_comp

instance BerryBundle.realCoreSmooth :
    BerryBundle.realCore.IsContMDiff 𝓘(ℝ, ℝ × ℝ) ∞ where
  contMDiffOn_coordChange i j := by
    let L := (ContinuousLinearMap.restrictScalarsL ℂ ℂ ℂ ℝ ℝ).comp
      ((ContinuousLinearMap.lsmul ℂ ℂ).restrictScalars ℝ)
    change ContMDiffOn 𝓘(ℝ, ℝ × ℝ) 𝓘(ℝ, ℂ →L[ℝ] ℂ) ∞
      (L ∘ BerryBundle.changePhase i j) _
    apply (L.contDiff.contMDiff).comp_contMDiffOn
    cases i <;> cases j
    · exact contMDiff_const.contMDiffOn
    · exact BerryBundle.phase_contMDiff
    · exact Complex.conjCLE.toContinuousLinearMap.contDiff.contMDiff.comp_contMDiffOn
        (BerryBundle.phase_contMDiff.mono (by intro x hx; exact ⟨hx.2, hx.1⟩))
    · exact contMDiff_const.contMDiffOn

instance BerryBundle.realCarrierSmooth :
    ContMDiffVectorBundle ∞ BerryBundle.CarrierModel
      (BerryBundle.realCore.Fiber ×ᵇ Bundle.Trivial BlochSphere (Fin 431 → ℂ))
      𝓘(ℝ, ℝ × ℝ) := inferInstance

/-- The smooth carrier's north-to-south transition is exactly the matrix
gauge used in the connection and curvature proofs, on the full overlap. -/
theorem BerryBundle.realCarrier_transition (p : BlochSphere)
    (hp : p ∈ BerryBundle.north ∩ BerryBundle.south) (v : BerryBundle.CarrierModel) :
    let e b := (BerryBundle.realCore.localTriv b).prod
      (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))
    let u := (e false).coordChangeL ℝ (e true) p v
    Fin.cons u.1 u.2 = (berryCartesianCarrierGauge p).mulVec (Fin.cons v.1 v.2) := by
  have hl : p ∈ (BerryBundle.realCore.localTriv false).baseSet := hp.1
  have hr : p ∈ (BerryBundle.realCore.localTriv true).baseSet := hp.2
  rcases v with ⟨z, w⟩
  dsimp only
  have htrans := Bundle.Trivialization.coordChangeL_prod
    (e₁ := BerryBundle.realCore.localTriv false) (e₁' := BerryBundle.realCore.localTriv true)
    (e₂ := Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))
    (e₂' := Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))
    (b := p) (𝕜 := ℝ) (by simp [hl, hr])
  have hv : (Bundle.Trivialization.coordChangeL ℝ
      ((BerryBundle.realCore.localTriv false).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((BerryBundle.realCore.localTriv true).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      p) (z, w) = ((BerryBundle.realCore.localTriv false).coordChangeL ℝ
        (BerryBundle.realCore.localTriv true) p z, w) := by
    refine (DFunLike.congr_fun htrans (z, w)).trans ?_
    simp only [Bundle.Trivial.trivialization.coordChangeL]
    rfl
  rw [hv]
  change (Fin.cons ((BerryBundle.realCore.localTriv false).coordChangeL ℝ
    (BerryBundle.realCore.localTriv true) p z) w : Fin 432 → ℂ) = _
  rw [BerryBundle.realCore.localTriv_coordChange_eq false true ⟨hl, hr⟩]
  change (Fin.cons (BerryBundle.phase p * z) w : Fin 432 → ℂ) =
    (berryCartesianCarrierGauge p).mulVec (Fin.cons z w)
  funext i
  rw [berryCartesianCarrierGauge, Matrix.mulVec_diagonal]
  exact Fin.cases (by simp) (fun j => by simp) i

end CHO
