module

public import CHO.BerryDeterminant
public import CHO.BerryYangMillsSharpness
public import Mathlib.Topology.VectorBundle.Constructions

@[expose] public section

noncomputable section
open scoped Topology Matrix
open unitInterval
open Bundle
namespace CHO.BerryBundle

/-- The two open sphere charts, indexed by `false` (north) and `true` (south). -/
def north : Set BlochSphere := {p | -1 < p.1.2.2}
def south : Set BlochSphere := {p | p.1.2.2 < 1}

theorem north_open : IsOpen north := by
  have h : Continuous (fun p : BlochSphere => p.1.2.2) := by fun_prop
  exact isOpen_lt continuous_const h

theorem south_open : IsOpen south := by
  have h : Continuous (fun p : BlochSphere => p.1.2.2) := by fun_prop
  exact isOpen_lt h continuous_const

def xy (p : BlochSphere) : ℂ := (p.1.1 : ℂ) + Complex.I * (p.1.2.1 : ℂ)

/-- The phase is used only on the overlap, where `xy` is nonzero. -/
def phase (p : BlochSphere) : ℂ := xy p / (‖xy p‖ : ℂ)

theorem xy_ne_zero (p : BlochSphere) (hp : p ∈ north ∩ south) : xy p ≠ 0 := by
  intro h
  have hx := congrArg Complex.re h
  have hy := congrArg Complex.im h
  simp [xy] at hx hy
  have hs := p.property
  have hl : -1 < p.1.2.2 := hp.1
  have hu : p.1.2.2 < 1 := hp.2
  nlinarith

theorem phase_continuous : ContinuousOn phase (north ∩ south) := by
  have hxy : Continuous xy := by
    unfold xy
    fun_prop
  unfold phase
  apply hxy.continuousOn.div (Complex.continuous_ofReal.comp hxy.norm).continuousOn
  intro p hp
  change ((‖xy p‖ : ℝ) : ℂ) ≠ 0
  exact_mod_cast norm_ne_zero_iff.mpr (xy_ne_zero p hp)

theorem phase_norm (p : BlochSphere) (hp : p ∈ north ∩ south) : ‖phase p‖ = 1 := by
  have hn : ‖xy p‖ ≠ 0 := norm_ne_zero_iff.mpr (xy_ne_zero p hp)
  rw [phase, norm_div, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (norm_nonneg _),
    div_self hn]

theorem phase_unit (p : BlochSphere) (hp : p ∈ north ∩ south) :
    phase p * star (phase p) = 1 := by
  rw [Complex.star_def, Complex.mul_conj, ← Complex.sq_norm, phase_norm p hp]
  norm_num

def changePhase (i j : Bool) (p : BlochSphere) : ℂ :=
  if i = j then 1 else if i = false then phase p else star (phase p)

/-- A topological complex line bundle over the Bloch sphere, with the
unitary north-to-south transition of the Bloch eigenframes. -/
def core : VectorBundleCore ℂ BlochSphere ℂ Bool where
  baseSet i := if i then south else north
  isOpen_baseSet := by intro i; cases i <;> simp [north_open, south_open]
  indexAt p := if -1 < p.1.2.2 then false else true
  mem_baseSet_at := by
    intro p
    split
    · rename_i h
      simpa [north] using h
    · rename_i h
      change p.1.2.2 < 1
      linarith
  coordChange i j p := (ContinuousLinearMap.lsmul ℂ ℂ) (changePhase i j p)
  coordChange_self := by
    intro i p hp v
    simp [changePhase]
  continuousOn_coordChange := by
    intro i j
    cases i <;> cases j
    · simpa [changePhase] using
        (continuousOn_const : ContinuousOn (fun _ : BlochSphere =>
          (ContinuousLinearMap.lsmul ℂ ℂ) 1) (north ∩ north))
    · exact (ContinuousLinearMap.lsmul ℂ ℂ).continuous.comp_continuousOn phase_continuous
    · apply (ContinuousLinearMap.lsmul ℂ ℂ).continuous.comp_continuousOn
      exact phase_continuous.star.mono (by intro x hx; exact ⟨hx.2, hx.1⟩)
    · simpa [changePhase] using
        (continuousOn_const : ContinuousOn (fun _ : BlochSphere =>
          (ContinuousLinearMap.lsmul ℂ ℂ) 1) (south ∩ south))
  coordChange_comp := by
    intro i j k p hp v
    cases i <;> cases j <;> cases k <;> simp [changePhase]
    · have h : p ∈ north ∩ south := by simpa using hp.1
      change star (phase p) * (phase p * v) = v
      rw [← mul_assoc, mul_comm (star (phase p)), phase_unit p h, one_mul]
    · have h : p ∈ north ∩ south := by
        have h' : p ∈ south ∩ north := by simpa using hp.1
        exact ⟨h'.2, h'.1⟩
      change phase p * (star (phase p) * v) = v
      rw [← mul_assoc, phase_unit p h, one_mul]

theorem phase_boundary (t : I) :
    phase (blochUpper (blochDiskBoundaryPath t)) =
      ((blochTransitionUnitaryLoop t : unitary ℂ) : ℂ) := by
  have hxy : xy (blochUpper (blochDiskBoundaryPath t)) = (blochDiskBoundaryPath t : ℂ) := by
    apply Complex.ext <;> simp [xy, blochUpper]
  have hn : ‖(blochDiskBoundaryPath t : ℂ)‖ = 1 := by
    rw [blochDiskBoundaryPath_phase]
    exact Circle.norm_coe _
  rw [phase, hxy, hn]
  simp only [Complex.ofReal_one, div_one]
  rw [blochTransitionUnitaryLoop_phase, blochDiskBoundaryPath_phase]

/-- The actual bundle trivializations have the previously verified winding-one
transition on the equator. -/
theorem transition_boundary (t : I) :
    let p := blochUpper (blochDiskBoundaryPath t)
    (core.localTriv false).coordChangeL ℂ (core.localTriv true) p 1 =
      ((blochTransitionUnitaryLoop t : unitary ℂ) : ℂ) := by
  have hn : ‖(blochDiskBoundaryPath t : ℂ)‖ = 1 := by
    rw [blochDiskBoundaryPath_phase]
    exact Circle.norm_coe _
  have hz : blochDiskHeight (blochDiskBoundaryPath t) = 0 := by
    simp [blochDiskHeight, hn]
  have hp : blochUpper (blochDiskBoundaryPath t) ∈ (core.localTriv false).baseSet ∧
      blochUpper (blochDiskBoundaryPath t) ∈ (core.localTriv true).baseSet := by
    constructor
    · change -1 < blochDiskHeight (blochDiskBoundaryPath t)
      rw [hz]
      norm_num
    · change blochDiskHeight (blochDiskBoundaryPath t) < 1
      rw [hz]
      norm_num
  dsimp only
  rw [core.localTriv_coordChange_eq false true hp]
  change phase (blochUpper (blochDiskBoundaryPath t)) * 1 = _
  rw [mul_one, phase_boundary]

def northFrame (p : BlochSphere) : Fin 2 → ℂ :=
  fun i => blochNorth p.1.1 p.1.2.1 p.1.2.2 i / (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ)

def southFrame (p : BlochSphere) : Fin 2 → ℂ :=
  fun i => blochSouth p.1.1 p.1.2.1 p.1.2.2 i / (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ)

/-- The bundle transition is the change between the normalized Bloch eigenframes. -/
theorem frames_overlap (p : BlochSphere) (hp : p ∈ north ∩ south) :
    northFrame p = phase p • southFrame p := by
  have hl : -1 < p.1.2.2 := hp.1
  have hu : p.1.2.2 < 1 := hp.2
  have hn : 0 < Real.sqrt (2 * (1 + p.1.2.2)) := Real.sqrt_pos.2 (by linarith)
  have hs : 0 < Real.sqrt (2 * (1 - p.1.2.2)) := Real.sqrt_pos.2 (by linarith)
  have hr : 0 < ‖xy p‖ := norm_pos_iff.mpr (xy_ne_zero p hp)
  have hn2 := Real.sq_sqrt (show 0 ≤ 2 * (1 + p.1.2.2) by linarith)
  have hs2 := Real.sq_sqrt (show 0 ≤ 2 * (1 - p.1.2.2) by linarith)
  have hr2 : ‖xy p‖ ^ 2 = p.1.1 ^ 2 + p.1.2.1 ^ 2 := by
    rw [Complex.sq_norm, Complex.normSq_apply]
    simp [xy]
    ring
  have hn_rel : ‖xy p‖ * Real.sqrt (2 * (1 + p.1.2.2)) =
      (1 + p.1.2.2) * Real.sqrt (2 * (1 - p.1.2.2)) := by
    have hxy : p.1.1 ^ 2 + p.1.2.1 ^ 2 = 1 - p.1.2.2 ^ 2 := by
      linarith [p.property]
    have hsq : (‖xy p‖ * Real.sqrt (2 * (1 + p.1.2.2))) ^ 2 =
        ((1 + p.1.2.2) * Real.sqrt (2 * (1 - p.1.2.2))) ^ 2 := by
      calc
        _ = ‖xy p‖ ^ 2 * Real.sqrt (2 * (1 + p.1.2.2)) ^ 2 := by ring
        _ = (1 - p.1.2.2 ^ 2) * (2 * (1 + p.1.2.2)) := by rw [hr2, hxy, hn2]
        _ = (1 + p.1.2.2) ^ 2 * (2 * (1 - p.1.2.2)) := by ring
        _ = (1 + p.1.2.2) ^ 2 * Real.sqrt (2 * (1 - p.1.2.2)) ^ 2 := by rw [hs2]
        _ = _ := by ring
    have hpos : 0 < (1 + p.1.2.2) * Real.sqrt (2 * (1 - p.1.2.2)) :=
      mul_pos (by linarith) hs
    nlinarith [mul_pos hr hn]
  have hs_rel : ‖xy p‖ * Real.sqrt (2 * (1 - p.1.2.2)) =
      (1 - p.1.2.2) * Real.sqrt (2 * (1 + p.1.2.2)) := by
    have hp' := p.property
    nlinarith [sq_nonneg (‖xy p‖ * Real.sqrt (2 * (1 - p.1.2.2)) -
      (1 - p.1.2.2) * Real.sqrt (2 * (1 + p.1.2.2)))]
  have hn0 : (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ) ≠ 0 := by exact_mod_cast ne_of_gt hn
  have hs0 : (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ) ≠ 0 := by exact_mod_cast ne_of_gt hs
  have hr0 : (‖xy p‖ : ℂ) ≠ 0 := by exact_mod_cast ne_of_gt hr
  have hnc : (‖xy p‖ : ℂ) * (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ) =
      ((1 + p.1.2.2 : ℝ) : ℂ) * (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ) := by
    exact_mod_cast hn_rel
  have hsc : (‖xy p‖ : ℂ) * (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ) =
      ((1 - p.1.2.2 : ℝ) : ℂ) * (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ) := by
    exact_mod_cast hs_rel
  have hb : xy p * ((p.1.1 : ℂ) - Complex.I * (p.1.2.1 : ℂ)) =
      ((‖xy p‖ ^ 2 : ℝ) : ℂ) := by
    rw [Complex.sq_norm]
    simpa [xy, sub_eq_add_neg] using Complex.mul_conj (xy p)
  set n := Real.sqrt (2 * (1 + p.1.2.2))
  set s := Real.sqrt (2 * (1 - p.1.2.2))
  set r := ‖xy p‖
  change (n : ℂ) ≠ 0 at hn0
  change (s : ℂ) ≠ 0 at hs0
  change (r : ℂ) ≠ 0 at hr0
  change (r : ℂ) * (n : ℂ) = ((1 + p.1.2.2 : ℝ) : ℂ) * (s : ℂ) at hnc
  change (r : ℂ) * (s : ℂ) = ((1 - p.1.2.2 : ℝ) : ℂ) * (n : ℂ) at hsc
  change xy p * ((p.1.1 : ℂ) - Complex.I * (p.1.2.1 : ℂ)) = ((r ^ 2 : ℝ) : ℂ) at hb
  funext i
  fin_cases i
  · change ((1 + p.1.2.2 : ℝ) : ℂ) / (n : ℂ) =
      (xy p / (r : ℂ)) * (((p.1.1 : ℂ) - Complex.I * (p.1.2.1 : ℂ)) / (s : ℂ))
    field_simp [hn0, hs0, hr0]
    rw [mul_assoc (n : ℂ) (xy p), hb]
    push_cast
    push_cast at hnc
    linear_combination -(r : ℂ) * hnc
  · change xy p / (n : ℂ) =
      (xy p / (r : ℂ)) * (((1 - p.1.2.2 : ℝ) : ℂ) / (s : ℂ))
    field_simp [hn0, hs0, hr0]
    linear_combination xy p * hsc

theorem northFrame_eigen (p : BlochSphere) :
    (blochProjector p.1.1 p.1.2.1 p.1.2.2).mulVec (northFrame p) = northFrame p := by
  have h : northFrame p =
      (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ)⁻¹ • blochNorth p.1.1 p.1.2.1 p.1.2.2 := by
    funext i
    simp [northFrame, div_eq_mul_inv, mul_comm]
  rw [h, Matrix.mulVec_smul, blochNorth_eigen _ _ _ p.property]

theorem southFrame_eigen (p : BlochSphere) :
    (blochProjector p.1.1 p.1.2.1 p.1.2.2).mulVec (southFrame p) = southFrame p := by
  have h : southFrame p =
      (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ)⁻¹ • blochSouth p.1.1 p.1.2.1 p.1.2.2 := by
    funext i
    simp [southFrame, div_eq_mul_inv, mul_comm]
  rw [h, Matrix.mulVec_smul, blochSouth_eigen _ _ _ p.property]

theorem northFrame_normSq_sum (p : BlochSphere) (hp : p ∈ north) :
    (∑ i, Complex.normSq (northFrame p i)) = 1 := by
  have hl : -1 < p.1.2.2 := hp
  have hd : 0 < 2 * (1 + p.1.2.2) := by linarith
  have hs2 := Real.sq_sqrt hd.le
  have hsum : (∑ i, Complex.normSq (blochNorth p.1.1 p.1.2.1 p.1.2.2 i)) =
      2 * (1 + p.1.2.2) := by
    simp [blochNorth, Fin.sum_univ_two, Complex.normSq_apply]
    nlinarith [p.property]
  simp only [northFrame, Complex.normSq_div, Complex.normSq_ofReal, ← Finset.sum_div, hsum]
  rw [← pow_two, hs2]
  exact div_self (ne_of_gt hd)

theorem southFrame_normSq_sum (p : BlochSphere) (hp : p ∈ south) :
    (∑ i, Complex.normSq (southFrame p i)) = 1 := by
  have hl : p.1.2.2 < 1 := hp
  have hd : 0 < 2 * (1 - p.1.2.2) := by linarith
  have hs2 := Real.sq_sqrt hd.le
  have hsum : (∑ i, Complex.normSq (blochSouth p.1.1 p.1.2.1 p.1.2.2 i)) =
      2 * (1 - p.1.2.2) := by
    simp [blochSouth, Fin.sum_univ_two, Complex.normSq_apply]
    nlinarith [p.property]
  simp only [southFrame, Complex.normSq_div, Complex.normSq_ofReal, ← Finset.sum_div, hsum]
  rw [← pow_two, hs2]
  exact div_self (ne_of_gt hd)

theorem northFrame_ne_zero (p : BlochSphere) (hp : p ∈ north) : northFrame p ≠ 0 := by
  have h : northFrame p =
      (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ)⁻¹ • blochNorth p.1.1 p.1.2.1 p.1.2.2 := by
    funext i
    simp [northFrame, div_eq_mul_inv, mul_comm]
  have hs : 0 < Real.sqrt (2 * (1 + p.1.2.2)) := Real.sqrt_pos.2 (by
    change -1 < p.1.2.2 at hp
    linarith)
  have hs0 : (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ) ≠ 0 := by exact_mod_cast ne_of_gt hs
  rw [h]
  exact smul_ne_zero (inv_ne_zero hs0) (blochNorth_ne_zero _ _ _ hp)

theorem southFrame_ne_zero (p : BlochSphere) (hp : p ∈ south) : southFrame p ≠ 0 := by
  have h : southFrame p =
      (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ)⁻¹ • blochSouth p.1.1 p.1.2.1 p.1.2.2 := by
    funext i
    simp [southFrame, div_eq_mul_inv, mul_comm]
  have hs : 0 < Real.sqrt (2 * (1 - p.1.2.2)) := Real.sqrt_pos.2 (by
    change p.1.2.2 < 1 at hp
    linarith)
  have hs0 : (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ) ≠ 0 := by exact_mod_cast ne_of_gt hs
  rw [h]
  exact smul_ne_zero (inv_ne_zero hs0) (blochSouth_ne_zero _ _ _ hp)

theorem northFrame_continuous : ContinuousOn northFrame north := by
  apply continuousOn_pi.mpr
  intro i
  have hn : Continuous (fun p : BlochSphere => blochNorth p.1.1 p.1.2.1 p.1.2.2 i) :=
    (continuous_apply i).comp (continuous_blochNorth.comp continuous_subtype_val)
  have hd : Continuous (fun p : BlochSphere =>
      (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ)) := by fun_prop
  apply hn.continuousOn.div hd.continuousOn
  intro p hp
  change (Real.sqrt (2 * (1 + p.1.2.2)) : ℂ) ≠ 0
  have hz : -1 < p.1.2.2 := hp
  exact_mod_cast ne_of_gt (Real.sqrt_pos.2 (by linarith : 0 < 2 * (1 + p.1.2.2)))

theorem southFrame_continuous : ContinuousOn southFrame south := by
  apply continuousOn_pi.mpr
  intro i
  have hn : Continuous (fun p : BlochSphere => blochSouth p.1.1 p.1.2.1 p.1.2.2 i) :=
    (continuous_apply i).comp (continuous_blochSouth.comp continuous_subtype_val)
  have hd : Continuous (fun p : BlochSphere =>
      (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ)) := by fun_prop
  apply hn.continuousOn.div hd.continuousOn
  intro p hp
  change (Real.sqrt (2 * (1 - p.1.2.2)) : ℂ) ≠ 0
  have hz : p.1.2.2 < 1 := hp
  exact_mod_cast ne_of_gt (Real.sqrt_pos.2 (by linarith : 0 < 2 * (1 - p.1.2.2)))

/-- The constructed line bundle has no continuous nowhere-zero section. -/
theorem no_nonzero_section
    (s : C(BlochSphere, core.TotalSpace))
    (hproj : ∀ p, (s p).1 = p)
    (hne : ∀ p, (s p).2 ≠ 0) : False := by
  have hnorth (p : BlochDisk) : blochUpper p ∈ (core.localTriv false).baseSet := by
    change -1 < blochDiskHeight p
    have := Real.sqrt_nonneg (1 - ‖(p : ℂ)‖ ^ 2)
    dsimp [blochDiskHeight]
    linarith
  have hsouth (p : BlochDisk) : blochLower p ∈ (core.localTriv true).baseSet := by
    change -blochDiskHeight p < 1
    have := Real.sqrt_nonneg (1 - ‖(p : ℂ)‖ ^ 2)
    dsimp [blochDiskHeight]
    linarith
  let u : C(BlochDisk, ℂ) := ⟨fun p => ((core.localTriv false) (s (blochUpper p))).2, by
    apply Continuous.snd
    exact (core.localTriv false).continuousOn.comp_continuous
      (s.continuous.comp continuous_blochUpper) (by
        intro p
        rw [Bundle.Trivialization.mem_source]
        simpa [hproj] using hnorth p)⟩
  let v : C(BlochDisk, ℂ) := ⟨fun p => ((core.localTriv true) (s (blochLower p))).2, by
    apply Continuous.snd
    exact (core.localTriv true).continuousOn.comp_continuous
      (s.continuous.comp continuous_blochLower) (by
        intro p
        rw [Bundle.Trivialization.mem_source]
        simpa [hproj] using hsouth p)⟩
  have hu (p : BlochDisk) : u p ≠ 0 := by
    have hx : s (blochUpper p) ∈ (core.localTriv false).source := by
      rw [Bundle.Trivialization.mem_source]
      simpa [hproj] using hnorth p
    change ((core.localTriv false) (s (blochUpper p))).2 ≠ 0
    rw [← (core.localTriv false).continuousLinearEquivAt_apply' (R := ℂ) _ hx]
    simpa only [EmbeddingLike.map_ne_zero_iff] using hne (blochUpper p)
  have hv (p : BlochDisk) : v p ≠ 0 := by
    have hx : s (blochLower p) ∈ (core.localTriv true).source := by
      rw [Bundle.Trivialization.mem_source]
      simpa [hproj] using hsouth p
    change ((core.localTriv true) (s (blochLower p))).2 ≠ 0
    rw [← (core.localTriv true).continuousLinearEquivAt_apply' (R := ℂ) _ hx]
    simpa only [EmbeddingLike.map_ne_zero_iff] using hne (blochLower p)
  apply bloch_no_gauge_trivialization u v hu hv
  intro t
  change ((core.localTriv true) (s (blochLower (blochDiskBoundaryPath t)))).2 =
    (blochDiskBoundaryPath t : ℂ) *
      ((core.localTriv false) (s (blochUpper (blochDiskBoundaryPath t)))).2
  rw [← blochUpper_eq_lower_on_boundary]
  have hn : ‖(blochDiskBoundaryPath t : ℂ)‖ = 1 := by
    rw [blochDiskBoundaryPath_phase]
    exact Circle.norm_coe _
  have hz : blochDiskHeight (blochDiskBoundaryPath t) = 0 := by simp [blochDiskHeight, hn]
  have hi : core.indexAt (s (blochUpper (blochDiskBoundaryPath t))).1 = false := by
    rw [hproj]
    change (if -1 < blochDiskHeight (blochDiskBoundaryPath t) then false else true) = false
    rw [hz]
    norm_num
  simp only [VectorBundleCore.localTriv_apply]
  rw [hi]
  let w : ℂ := (s (blochUpper (blochDiskBoundaryPath t))).2
  simp only [core, changePhase, Bool.false_eq_true, ite_false, ite_true]
  change ((ContinuousLinearMap.lsmul ℂ ℂ)
      (phase ((s (blochUpper (blochDiskBoundaryPath t))).1))) w =
    (blochDiskBoundaryPath t : ℂ) * ((ContinuousLinearMap.lsmul ℂ ℂ) 1) w
  simp only [ContinuousLinearMap.lsmul_apply, smul_eq_mul, one_mul]
  rw [hproj, phase_boundary, blochTransitionUnitaryLoop_phase, blochDiskBoundaryPath_phase]

/-- The Berry line plus 431 trivial complex lines, as a topological vector bundle. -/
abbrev CarrierFiber := core.Fiber ×ᵇ Bundle.Trivial BlochSphere (Fin 431 → ℂ)
abbrev CarrierModel := ℂ × (Fin 431 → ℂ)

theorem carrier_transition_boundary (t : I) (v : CarrierModel) :
    let p := blochUpper (blochDiskBoundaryPath t)
    (Bundle.Trivialization.coordChangeL ℂ
      ((core.localTriv false).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((core.localTriv true).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      p) v =
      (((blochTransitionUnitaryLoop t : unitary ℂ) : ℂ) * v.1, v.2) := by
  have hn : ‖(blochDiskBoundaryPath t : ℂ)‖ = 1 := by
    rw [blochDiskBoundaryPath_phase]
    exact Circle.norm_coe _
  have hz : blochDiskHeight (blochDiskBoundaryPath t) = 0 := by
    simp [blochDiskHeight, hn]
  have hp0 : blochUpper (blochDiskBoundaryPath t) ∈ (core.localTriv false).baseSet := by
    change -1 < blochDiskHeight (blochDiskBoundaryPath t)
    rw [hz]
    norm_num
  have hp1 : blochUpper (blochDiskBoundaryPath t) ∈ (core.localTriv true).baseSet := by
    change blochDiskHeight (blochDiskBoundaryPath t) < 1
    rw [hz]
    norm_num
  rcases v with ⟨v₀, v₁⟩
  dsimp only
  change (((Bundle.Trivialization.coordChangeL ℂ
      ((core.localTriv false).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((core.localTriv true).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      (blochUpper (blochDiskBoundaryPath t)) : CarrierModel →L[ℂ] CarrierModel)) (v₀, v₁)) = _
  have htrans := Bundle.Trivialization.coordChangeL_prod
    (e₁ := core.localTriv false) (e₁' := core.localTriv true)
    (e₂ := Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))
    (e₂' := Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))
    (b := blochUpper (blochDiskBoundaryPath t)) (𝕜 := ℂ) (by simp [hp0, hp1])
  rw [htrans]
  simp only [Bundle.Trivial.trivialization.coordChangeL, ContinuousLinearMap.coe_prodMap',
    Prod.map_apply]
  change ((core.localTriv false).coordChangeL ℂ (core.localTriv true)
    (blochUpper (blochDiskBoundaryPath t)) v₀, v₁) = _
  rw [core.localTriv_coordChange_eq false true ⟨hp0, hp1⟩]
  change (phase (blochUpper (blochDiskBoundaryPath t)) * v₀, v₁) = _
  rw [phase_boundary]

theorem carrier_matrix_transition (t : I) (v : CarrierModel) :
    (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ).mulVec
      (Fin.cons v.1 v.2) =
      Fin.cons (((blochTransitionUnitaryLoop t : unitary ℂ) : ℂ) * v.1) v.2 := by
  rw [berryCarrierTransitionLoop_matrix]
  funext i
  rw [Matrix.mulVec_diagonal]
  refine Fin.cases ?_ (fun j => ?_) i
  · simp
  · simp

/-- In the first-line-plus-431 basis, the actual carrier bundle transition is
the matrix loop whose determinant winding has already been proved to be one. -/
theorem carrier_transition_matches_matrix (t : I) (v : CarrierModel) :
    let p := blochUpper (blochDiskBoundaryPath t)
    let w := (Bundle.Trivialization.coordChangeL ℂ
      ((core.localTriv false).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((core.localTriv true).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      p) v
    Fin.cons w.1 w.2 =
      (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ).mulVec
        (Fin.cons v.1 v.2) := by
  dsimp only
  rw [carrier_transition_boundary, carrier_matrix_transition]

/-- The clockwise equator used by the chart transport calculations. -/
def clockwiseEquator (t : ℝ) : BlochSphere :=
  ⟨(Real.cos t, -Real.sin t, 0), by nlinarith [Real.sin_sq_add_cos_sq t]⟩

theorem clockwiseEquator_xy (t : ℝ) :
    xy (clockwiseEquator t) = (Circle.exp (-t) : ℂ) := by
  rw [Circle.coe_exp, Complex.exp_mul_I]
  apply Complex.ext <;> simp [xy, clockwiseEquator]

theorem clockwiseEquator_phase_star (t : ℝ) :
    star (phase (clockwiseEquator t)) = (Circle.exp t : ℂ) := by
  have hxy := clockwiseEquator_xy t
  have hn : ‖xy (clockwiseEquator t)‖ = 1 := by rw [hxy]; exact Circle.norm_coe _
  rw [phase, hn, hxy]
  simp only [Complex.ofReal_one, div_one]
  have h : star (Circle.exp (-t) : ℂ) = (((Circle.exp (-t))⁻¹ : Circle) : ℂ) := by
    simpa only [RCLike.star_def] using (Circle.coe_inv_eq_conj (Circle.exp (-t))).symm
  rw [h, ← Circle.exp_neg, neg_neg]

theorem carrier_clockwise_transition (t : ℝ) (v : CarrierModel) :
    (Bundle.Trivialization.coordChangeL ℂ
      ((core.localTriv true).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((core.localTriv false).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      (clockwiseEquator t)) v = ((Circle.exp t : ℂ) * v.1, v.2) := by
  have hp0 : clockwiseEquator t ∈ (core.localTriv false).baseSet := by
    change (-1 : ℝ) < 0
    norm_num
  have hp1 : clockwiseEquator t ∈ (core.localTriv true).baseSet := by
    change (0 : ℝ) < 1
    norm_num
  rcases v with ⟨v₀, v₁⟩
  change (((Bundle.Trivialization.coordChangeL ℂ
      ((core.localTriv true).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((core.localTriv false).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      (clockwiseEquator t) : CarrierModel →L[ℂ] CarrierModel)) (v₀, v₁)) = _
  have htrans := Bundle.Trivialization.coordChangeL_prod
    (e₁ := core.localTriv true) (e₁' := core.localTriv false)
    (e₂ := Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))
    (e₂' := Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))
    (b := clockwiseEquator t) (𝕜 := ℂ) (by simp [hp0, hp1])
  rw [htrans]
  simp only [Bundle.Trivial.trivialization.coordChangeL, ContinuousLinearMap.coe_prodMap',
    Prod.map_apply]
  change ((core.localTriv true).coordChangeL ℂ (core.localTriv false) (clockwiseEquator t) v₀,
    v₁) = _
  rw [core.localTriv_coordChange_eq true false ⟨hp1, hp0⟩]
  change (star (phase (clockwiseEquator t)) * v₀, v₁) = _
  rw [clockwiseEquator_phase_star]

theorem carrier_clockwise_matrix (t : ℝ) (v : CarrierModel) :
    (berrySmoothEquatorTransition t).mulVec (Fin.cons v.1 v.2) =
      Fin.cons ((Circle.exp t : ℂ) * v.1) v.2 := by
  rw [berrySmoothEquatorTransition]
  funext i
  rw [Matrix.mulVec_diagonal]
  refine Fin.cases ?_ (fun j => ?_) i
  · simp
  · simp

/-- In the same clockwise orientation, the bundle's south-to-north transition
is exactly the gauge already used to intertwine the chart transport equations. -/
theorem carrier_clockwise_gauge (t : ℝ) (v : CarrierModel) :
    let w := (Bundle.Trivialization.coordChangeL ℂ
      ((core.localTriv true).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((core.localTriv false).prod (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      (clockwiseEquator t)) v
    Fin.cons w.1 w.2 = (berrySmoothEquatorTransition t).mulVec (Fin.cons v.1 v.2) := by
  dsimp only
  rw [carrier_clockwise_transition, carrier_clockwise_matrix]

end CHO.BerryBundle
