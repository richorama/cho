module

public import CHO.BerryBundle
public import CHO.BerrySlice

@[expose] public section

noncomputable section
open scoped Topology
open Bundle Filter
namespace CHO.BerryBundle

def fiberCoordinate (q : core.TotalSpace) : ℂ := q.2

def eigenvector (q : core.TotalSpace) : Fin 2 → ℂ :=
  if core.indexAt q.1 then fiberCoordinate q • southFrame q.1
  else fiberCoordinate q • northFrame q.1

theorem eigenvector_north (q : core.TotalSpace) (hq : q.1 ∈ north) :
    eigenvector q = ((core.localTriv false) q).2 • northFrame q.1 := by
  have hi : core.indexAt q.1 = false := by
    change (if -1 < q.1.1.2.2 then false else true) = false
    simp [show -1 < q.1.1.2.2 from hq]
  simp only [eigenvector, VectorBundleCore.localTriv_apply, hi]
  change fiberCoordinate q • northFrame q.1 =
    (((ContinuousLinearMap.lsmul ℂ ℂ) 1) (fiberCoordinate q)) • northFrame q.1
  simp

theorem eigenvector_south (q : core.TotalSpace) (hq : q.1 ∈ south) :
    eigenvector q = ((core.localTriv true) q).2 • southFrame q.1 := by
  by_cases hn : q.1 ∈ north
  · have hi : core.indexAt q.1 = false := by
      change (if -1 < q.1.1.2.2 then false else true) = false
      simp [show -1 < q.1.1.2.2 from hn]
    have hf := frames_overlap q.1 ⟨hn, hq⟩
    simp only [eigenvector, VectorBundleCore.localTriv_apply, hi]
    change fiberCoordinate q • northFrame q.1 =
      (((ContinuousLinearMap.lsmul ℂ ℂ) (phase q.1)) (fiberCoordinate q)) • southFrame q.1
    rw [hf]
    simp [smul_smul, mul_comm]
  · have hi : core.indexAt q.1 = true := by
      change (if -1 < q.1.1.2.2 then false else true) = true
      have h : ¬ -1 < q.1.1.2.2 := hn
      simp [h]
    simp only [eigenvector, VectorBundleCore.localTriv_apply, hi]
    change fiberCoordinate q • southFrame q.1 =
      (((ContinuousLinearMap.lsmul ℂ ℂ) 1) (fiberCoordinate q)) • southFrame q.1
    simp

theorem eigenvector_eigen (q : core.TotalSpace) :
    (blochProjector q.1.1.1 q.1.1.2.1 q.1.1.2.2).mulVec (eigenvector q) = eigenvector q := by
  unfold eigenvector
  split <;> rw [Matrix.mulVec_smul]
  · rw [southFrame_eigen]
  · rw [northFrame_eigen]

theorem eigenvector_continuous : Continuous eigenvector := by
  have hn : ContinuousOn eigenvector (core.proj ⁻¹' north) := by
    have hf : ContinuousOn (fun q : core.TotalSpace => northFrame q.1)
        (core.proj ⁻¹' north) :=
      northFrame_continuous.comp core.continuous_proj.continuousOn (by intro q hq; exact hq)
    have ht : ContinuousOn (fun q : core.TotalSpace =>
        ((core.localTriv false) q).2 • northFrame q.1) (core.proj ⁻¹' north) := by
      exact (core.localTriv false).continuousOn.snd.smul hf
    exact ht.congr (fun q hq => eigenvector_north q hq)
  have hs : ContinuousOn eigenvector (core.proj ⁻¹' south) := by
    have hf : ContinuousOn (fun q : core.TotalSpace => southFrame q.1)
        (core.proj ⁻¹' south) :=
      southFrame_continuous.comp core.continuous_proj.continuousOn (by intro q hq; exact hq)
    have ht : ContinuousOn (fun q : core.TotalSpace =>
        ((core.localTriv true) q).2 • southFrame q.1) (core.proj ⁻¹' south) := by
      exact (core.localTriv true).continuousOn.snd.smul hf
    exact ht.congr (fun q hq => eigenvector_south q hq)
  apply continuous_iff_continuousAt.mpr
  intro q
  by_cases hq : q.1 ∈ north
  · exact hn.continuousAt ((north_open.preimage core.continuous_proj).mem_nhds hq)
  · have hs' : q.1 ∈ south := by
      have h : ¬ -1 < q.1.1.2.2 := hq
      change q.1.1.2.2 < 1
      linarith
    exact hs.continuousAt ((south_open.preimage core.continuous_proj).mem_nhds hs')

theorem fiber_injective (p : BlochSphere) :
    Function.Injective (fun c : ℂ => eigenvector ⟨p, c⟩) := by
  intro a b hab
  by_cases hn : p ∈ north
  · have hi : core.indexAt p = false := by
      change (if -1 < p.1.2.2 then false else true) = false
      simp [show -1 < p.1.2.2 from hn]
    have h : a • northFrame p = b • northFrame p := by
      simpa [eigenvector, hi, fiberCoordinate] using hab
    exact smul_left_injective ℂ (northFrame_ne_zero p hn) h
  · have hs : p ∈ south := by
      have h : ¬ -1 < p.1.2.2 := hn
      change p.1.2.2 < 1
      linarith
    have hi : core.indexAt p = true := by
      change (if -1 < p.1.2.2 then false else true) = true
      simp [show ¬ -1 < p.1.2.2 from hn]
    have h : a • southFrame p = b • southFrame p := by
      simpa [eigenvector, hi, fiberCoordinate] using hab
    exact smul_left_injective ℂ (southFrame_ne_zero p hs) h

theorem fiber_surjective (p : BlochSphere) (v : Fin 2 → ℂ)
    (hv : (blochProjector p.1.1 p.1.2.1 p.1.2.2).mulVec v = v) :
    ∃ c : ℂ, eigenvector ⟨p, c⟩ = v := by
  by_cases hn : p ∈ north
  · have hl : -1 < p.1.2.2 := hn
    obtain ⟨c, hc⟩ := blochNorth_spans _ _ _ hl v hv
    have hd : (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ) ≠ 0 := by
      exact_mod_cast ne_of_gt (Real.sqrt_pos.2 (by linarith : 0 < 2 * (1 + p.1.2.2)))
    have hi : core.indexAt p = false := by
      change (if -1 < p.1.2.2 then false else true) = false
      simp [hl]
    refine ⟨c * (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ), ?_⟩
    rw [hc]
    simp only [eigenvector, hi, Bool.false_eq_true, ite_false, fiberCoordinate]
    funext i
    set d := (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ)
    change d ≠ 0 at hd
    change (c * d) * (blochNorth p.1.1 p.1.2.1 p.1.2.2 i / d) =
      c * blochNorth p.1.1 p.1.2.1 p.1.2.2 i
    field_simp [hd]
  · have hl : ¬ -1 < p.1.2.2 := hn
    have hs : p.1.2.2 < 1 := by linarith
    obtain ⟨c, hc⟩ := blochSouth_spans _ _ _ hs v hv
    have hd : (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ) ≠ 0 := by
      exact_mod_cast ne_of_gt (Real.sqrt_pos.2 (by linarith : 0 < 2 * (1 - p.1.2.2)))
    have hi : core.indexAt p = true := by
      change (if -1 < p.1.2.2 then false else true) = true
      simp [hl]
    refine ⟨c * (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ), ?_⟩
    rw [hc]
    simp only [eigenvector, hi, ite_true, fiberCoordinate]
    funext i
    set d := (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ)
    change d ≠ 0 at hd
    change (c * d) * (blochSouth p.1.1 p.1.2.1 p.1.2.2 i / d) =
      c * blochSouth p.1.1 p.1.2.1 p.1.2.2 i
    field_simp [hd]

abbrev EigenTotal := {q : BlochSphere × (Fin 2 → ℂ) //
  (blochProjector q.1.1.1 q.1.1.2.1 q.1.1.2.2).mulVec q.2 = q.2}

def realization (q : core.TotalSpace) : EigenTotal :=
  ⟨(q.1, eigenvector q), eigenvector_eigen q⟩

theorem realization_continuous : Continuous realization := by
  apply Continuous.subtype_mk
  exact core.continuous_proj.prodMk eigenvector_continuous

theorem realization_injective : Function.Injective realization := by
  intro q r h
  have hp : q.1 = r.1 := congrArg (fun x : EigenTotal => x.1.1) h
  rcases q with ⟨p, a⟩
  rcases r with ⟨p', b⟩
  dsimp only at hp
  subst p'
  have hv : eigenvector ⟨p, a⟩ = eigenvector ⟨p, b⟩ :=
    congrArg (fun x : EigenTotal => x.1.2) h
  have hh : (a : ℂ) = (b : ℂ) := fiber_injective p hv
  cases hh
  rfl

theorem realization_surjective : Function.Surjective realization := by
  rintro ⟨⟨p, v⟩, hv⟩
  obtain ⟨c, hc⟩ := fiber_surjective p v hv
  refine ⟨⟨p, c⟩, ?_⟩
  apply Subtype.ext
  simp [realization, hc]

noncomputable def realizationEquiv : core.TotalSpace ≃ EigenTotal :=
  Equiv.ofBijective realization ⟨realization_injective, realization_surjective⟩

theorem northFrame_first_ne_zero (p : BlochSphere) (hp : p ∈ north) :
    northFrame p 0 ≠ 0 := by
  have hl : -1 < p.1.2.2 := hp
  have ha : ((1 + p.1.2.2 : ℝ) : ℂ) ≠ 0 := by
    exact_mod_cast (show (1 + p.1.2.2 : ℝ) ≠ 0 by linarith)
  have hb : (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ) ≠ 0 := by
    exact_mod_cast ne_of_gt (Real.sqrt_pos.2 (by linarith : 0 < 2 * (1 + p.1.2.2)))
  change ((1 + p.1.2.2 : ℝ) : ℂ) / (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ) ≠ 0
  exact div_ne_zero ha hb

theorem southFrame_second_ne_zero (p : BlochSphere) (hp : p ∈ south) :
    southFrame p 1 ≠ 0 := by
  have hl : p.1.2.2 < 1 := hp
  have ha : ((1 - p.1.2.2 : ℝ) : ℂ) ≠ 0 := by
    exact_mod_cast (show (1 - p.1.2.2 : ℝ) ≠ 0 by linarith)
  have hb : (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ) ≠ 0 := by
    exact_mod_cast ne_of_gt (Real.sqrt_pos.2 (by linarith : 0 < 2 * (1 - p.1.2.2)))
  change ((1 - p.1.2.2 : ℝ) : ℂ) / (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ) ≠ 0
  exact div_ne_zero ha hb

def northCoord (y : EigenTotal) : ℂ := y.1.2 0 / northFrame y.1.1 0
def southCoord (y : EigenTotal) : ℂ := y.1.2 1 / southFrame y.1.1 1

theorem northCoord_continuous :
    ContinuousOn northCoord {y | y.1.1 ∈ north} := by
  have hp : Continuous (fun y : EigenTotal => y.1.1) :=
    continuous_fst.comp continuous_subtype_val
  have hv : Continuous (fun y : EigenTotal => y.1.2 0) :=
    (continuous_apply 0).comp (continuous_snd.comp continuous_subtype_val)
  have hf : ContinuousOn (fun y : EigenTotal => northFrame y.1.1 0)
      {y | y.1.1 ∈ north} :=
    (continuous_apply 0).comp_continuousOn
      (northFrame_continuous.comp hp.continuousOn (by intro y hy; exact hy))
  exact hv.continuousOn.div hf (fun y hy => northFrame_first_ne_zero _ hy)

theorem southCoord_continuous :
    ContinuousOn southCoord {y | y.1.1 ∈ south} := by
  have hp : Continuous (fun y : EigenTotal => y.1.1) :=
    continuous_fst.comp continuous_subtype_val
  have hv : Continuous (fun y : EigenTotal => y.1.2 1) :=
    (continuous_apply 1).comp (continuous_snd.comp continuous_subtype_val)
  have hf : ContinuousOn (fun y : EigenTotal => southFrame y.1.1 1)
      {y | y.1.1 ∈ south} :=
    (continuous_apply 1).comp_continuousOn
      (southFrame_continuous.comp hp.continuousOn (by intro y hy; exact hy))
  exact hv.continuousOn.div hf (fun y hy => southFrame_second_ne_zero _ hy)

theorem inverse_north (y : EigenTotal) (hy : y.1.1 ∈ north) :
    realizationEquiv.symm y =
      (core.localTriv false).toOpenPartialHomeomorph.symm (y.1.1, northCoord y) := by
  let q := realizationEquiv.symm y
  have hq : realization q = y := realizationEquiv.apply_symm_apply y
  have hp : q.1 = y.1.1 := congrArg (fun z : EigenTotal => z.1.1) hq
  have hqN : q.1 ∈ north := hp ▸ hy
  have hs : q ∈ (core.localTriv false).source := by
    rw [Bundle.Trivialization.mem_source]
    exact hqN
  have hcoord : northCoord y = ((core.localTriv false) q).2 := by
    rw [← hq]
    change eigenvector q 0 / northFrame q.1 0 = ((core.localTriv false) q).2
    rw [eigenvector_north q hqN]
    simp only [Pi.smul_apply, smul_eq_mul]
    exact mul_div_cancel_right₀ _ (northFrame_first_ne_zero _ hqN)
  rw [hcoord, ← hp]
  change q = (core.localTriv false).toOpenPartialHomeomorph.symm ((core.localTriv false) q)
  exact ((core.localTriv false).left_inv hs).symm

theorem inverse_south (y : EigenTotal) (hy : y.1.1 ∈ south) :
    realizationEquiv.symm y =
      (core.localTriv true).toOpenPartialHomeomorph.symm (y.1.1, southCoord y) := by
  let q := realizationEquiv.symm y
  have hq : realization q = y := realizationEquiv.apply_symm_apply y
  have hp : q.1 = y.1.1 := congrArg (fun z : EigenTotal => z.1.1) hq
  have hqS : q.1 ∈ south := hp ▸ hy
  have hs : q ∈ (core.localTriv true).source := by
    rw [Bundle.Trivialization.mem_source]
    exact hqS
  have hcoord : southCoord y = ((core.localTriv true) q).2 := by
    rw [← hq]
    change eigenvector q 1 / southFrame q.1 1 = ((core.localTriv true) q).2
    rw [eigenvector_south q hqS]
    simp only [Pi.smul_apply, smul_eq_mul]
    exact mul_div_cancel_right₀ _ (southFrame_second_ne_zero _ hqS)
  rw [hcoord, ← hp]
  change q = (core.localTriv true).toOpenPartialHomeomorph.symm ((core.localTriv true) q)
  exact ((core.localTriv true).left_inv hs).symm

theorem realization_inverse_continuous : Continuous realizationEquiv.symm := by
  have hp : Continuous (fun y : EigenTotal => y.1.1) :=
    continuous_fst.comp continuous_subtype_val
  have hn : ContinuousOn realizationEquiv.symm {y | y.1.1 ∈ north} := by
    have hc := (core.localTriv false).toOpenPartialHomeomorph.continuousOn_symm.comp
      (hp.continuousOn.prodMk northCoord_continuous)
      (by
        intro y hy
        rw [Bundle.Trivialization.mem_target]
        exact hy)
    exact hc.congr (fun y hy => inverse_north y hy)
  have hs : ContinuousOn realizationEquiv.symm {y | y.1.1 ∈ south} := by
    have hc := (core.localTriv true).toOpenPartialHomeomorph.continuousOn_symm.comp
      (hp.continuousOn.prodMk southCoord_continuous)
      (by
        intro y hy
        rw [Bundle.Trivialization.mem_target]
        exact hy)
    exact hc.congr (fun y hy => inverse_south y hy)
  apply continuous_iff_continuousAt.mpr
  intro y
  by_cases hy : y.1.1 ∈ north
  · exact hn.continuousAt ((north_open.preimage hp).mem_nhds hy)
  · have hy' : y.1.1 ∈ south := by
      have h : ¬ -1 < y.1.1.1.2.2 := hy
      change y.1.1.1.2.2 < 1
      linarith
    exact hs.continuousAt ((south_open.preimage hp).mem_nhds hy')

/-- The Berry line is homeomorphic over the sphere to the Bloch projector's
eigenvector subspace, with the subspace topology. -/
def realizationHomeomorph : core.TotalSpace ≃ₜ EigenTotal where
  toEquiv := realizationEquiv
  continuous_toFun := realization_continuous
  continuous_invFun := realization_inverse_continuous

/-- The one-eigenspace of the Bloch projector at a sphere point. -/
def eigenfiber (p : BlochSphere) : Submodule ℂ (Fin 2 → ℂ) where
  carrier := {v | (blochProjector p.1.1 p.1.2.1 p.1.2.2).mulVec v = v}
  zero_mem' := by simp
  add_mem' := by
    intro a b ha hb
    change (blochProjector p.1.1 p.1.2.1 p.1.2.2).mulVec (a + b) = a + b
    rw [Matrix.mulVec_add, ha, hb]
  smul_mem' := by
    intro c v hv
    change (blochProjector p.1.1 p.1.2.1 p.1.2.2).mulVec (c • v) = c • v
    rw [Matrix.mulVec_smul, hv]

def fiberRealization (p : BlochSphere) : ℂ →ₗ[ℂ] eigenfiber p where
  toFun c := ⟨eigenvector ⟨p, c⟩, eigenvector_eigen ⟨p, c⟩⟩
  map_add' a b := by
    apply Subtype.ext
    simp only [eigenvector, fiberCoordinate]
    split <;> simp [add_smul]
  map_smul' c a := by
    apply Subtype.ext
    simp only [eigenvector, fiberCoordinate]
    split <;> simp [smul_smul]

/-- In every fiber the realization is a complex linear isomorphism onto the
projector eigenspace. -/
def fiberRealizationEquiv (p : BlochSphere) : ℂ ≃ₗ[ℂ] eigenfiber p :=
  LinearEquiv.ofBijective (fiberRealization p) ⟨
    fun _ _ h => fiber_injective p (congrArg Subtype.val h),
    fun v => by
      obtain ⟨c, hc⟩ := fiber_surjective p v v.property
      exact ⟨c, Subtype.ext hc⟩⟩

theorem realizationHomeomorph_fiber (p : BlochSphere) (c : ℂ) :
    (realizationHomeomorph ⟨p, c⟩).1 = (p, (fiberRealizationEquiv p c).1) := rfl

/-- The realization preserves the standard Hermitian squared norm in each fiber. -/
theorem eigenvector_normSq_sum (p : BlochSphere) (c : ℂ) :
    (∑ i, Complex.normSq (eigenvector ⟨p, c⟩ i)) = Complex.normSq c := by
  by_cases hn : p ∈ north
  · have hi : core.indexAt p = false := by
      change (if -1 < p.1.2.2 then false else true) = false
      simp [show -1 < p.1.2.2 from hn]
    simp only [eigenvector, hi, Bool.false_eq_true, ite_false, fiberCoordinate,
      Pi.smul_apply, smul_eq_mul, Complex.normSq_mul, ← Finset.mul_sum,
      northFrame_normSq_sum p hn, mul_one]
  · have hs : p ∈ south := by
      have h : ¬ -1 < p.1.2.2 := hn
      change p.1.2.2 < 1
      linarith
    have hi : core.indexAt p = true := by
      change (if -1 < p.1.2.2 then false else true) = true
      simp [show ¬ -1 < p.1.2.2 from hn]
    simp only [eigenvector, hi, ite_true, fiberCoordinate,
      Pi.smul_apply, smul_eq_mul, Complex.normSq_mul, ← Finset.mul_sum,
      southFrame_normSq_sum p hs, mul_one]

/-- Eigenvectors of the complex corner of the Albert transition slice,
with the Bloch convention's reversed y-coordinate. -/
abbrev AlbertCornerEigenTotal := {q : BlochSphere × (Fin 2 → ℂ) //
  (Albert.complexCorner (Albert.transitionProjector
    q.1.1.1 (-q.1.1.2.1) q.1.1.2.2 0)).mulVec q.2 = q.2}

def albertCornerRealization : core.TotalSpace ≃ₜ AlbertCornerEigenTotal :=
  realizationHomeomorph.trans (Homeomorph.setCongr (by
    ext q
    change (blochProjector q.1.1.1 q.1.1.2.1 q.1.1.2.2).mulVec q.2 = q.2 ↔
      (Albert.complexCorner (Albert.transitionProjector
        q.1.1.1 (-q.1.1.2.1) q.1.1.2.2 0)).mulVec q.2 = q.2
    rw [Albert.transitionProjector_complexCorner]))

theorem albertCornerRealization_fiber (p : BlochSphere) (c : ℂ) :
    (albertCornerRealization ⟨p, c⟩).1 = (p, (fiberRealizationEquiv p c).1) := rfl

end CHO.BerryBundle
