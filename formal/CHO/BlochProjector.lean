module

public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.Analysis.SpecialFunctions.Complex.Circle
public import Mathlib.Analysis.Convex.Contractible
public import Mathlib.AlgebraicTopology.FundamentalGroupoid.SimplyConnected
public import Mathlib.Topology.Covering.FundamentalGroupCircle
public import Mathlib.Tactic

@[expose] public section

noncomputable section

open unitInterval

namespace CHO

/-- The complex 2×2 Bloch matrix associated to a point on the Bloch sphere. -/
def blochProjector (x y z : ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  ![![Complex.ofReal ((1 + z) / 2),
      Complex.ofReal (x / 2) - Complex.I * Complex.ofReal (y / 2)],
    ![Complex.ofReal (x / 2) + Complex.I * Complex.ofReal (y / 2),
      Complex.ofReal ((1 - z) / 2)]]

theorem blochProjector_hermitian (x y z : ℝ) :
    Matrix.conjTranspose (blochProjector x y z) = blochProjector x y z := by
  ext i j
  rw [Matrix.conjTranspose_apply]
  fin_cases i <;> fin_cases j
  · simp [blochProjector]
  · simp [blochProjector]
    ring
  · simp [blochProjector]
  · simp [blochProjector]

theorem blochProjector_trace (x y z : ℝ) :
    Matrix.trace (blochProjector x y z) = 1 := by
  simp [blochProjector, Matrix.trace, Matrix.diag]
  ring

theorem blochProjector_idempotent (x y z : ℝ)
    (hsphere : x ^ 2 + y ^ 2 + z ^ 2 = 1) :
    blochProjector x y z * blochProjector x y z = blochProjector x y z := by
  ext i j
  rw [Matrix.mul_apply]
  fin_cases i <;> fin_cases j <;>
    simp [blochProjector, Fin.sum_univ_succ] <;>
    apply Complex.ext <;> simp <;>
    nlinarith [hsphere]

theorem blochProjector_overlap (x y z x' y' z' : ℝ) :
    Matrix.trace (blochProjector x y z * blochProjector x' y' z') =
      Complex.ofReal ((1 + x * x' + y * y' + z * z') / 2) := by
  simp only [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_succ, Fin.sum_univ_zero,
    add_zero]
  rw [Matrix.mul_apply, Matrix.mul_apply]
  apply Complex.ext <;> simp [blochProjector, Fin.sum_univ_succ] <;> ring

def blochNorth (x y z : ℝ) : Fin 2 → ℂ :=
  ![Complex.ofReal (1 + z), Complex.ofReal x + Complex.I * Complex.ofReal y]

def blochSouth (x y z : ℝ) : Fin 2 → ℂ :=
  ![Complex.ofReal x - Complex.I * Complex.ofReal y, Complex.ofReal (1 - z)]

theorem continuous_blochNorth :
    Continuous (fun p : ℝ × ℝ × ℝ => blochNorth p.1 p.2.1 p.2.2) := by
  apply continuous_pi
  intro i
  fin_cases i <;> simp [blochNorth] <;> fun_prop

theorem continuous_blochSouth :
    Continuous (fun p : ℝ × ℝ × ℝ => blochSouth p.1 p.2.1 p.2.2) := by
  apply continuous_pi
  intro i
  fin_cases i <;> simp [blochSouth] <;> fun_prop

theorem blochNorth_eigen (x y z : ℝ) (hsphere : x ^ 2 + y ^ 2 + z ^ 2 = 1) :
    (blochProjector x y z).mulVec (blochNorth x y z) = blochNorth x y z := by
  funext i
  fin_cases i <;> simp [Matrix.mulVec, dotProduct, blochProjector, blochNorth,
    Fin.sum_univ_succ] <;> apply Complex.ext <;> simp <;> nlinarith [hsphere]

theorem blochSouth_eigen (x y z : ℝ) (hsphere : x ^ 2 + y ^ 2 + z ^ 2 = 1) :
    (blochProjector x y z).mulVec (blochSouth x y z) = blochSouth x y z := by
  funext i
  fin_cases i <;> simp [Matrix.mulVec, dotProduct, blochProjector, blochSouth,
    Fin.sum_univ_succ] <;> apply Complex.ext <;> simp <;> nlinarith [hsphere]

theorem blochNorth_ne_zero (x y z : ℝ) (hz : -1 < z) :
    blochNorth x y z ≠ 0 := by
  intro h
  have h0 := congrFun h 0
  have hr := congrArg Complex.re h0
  simp [blochNorth] at hr
  linarith

theorem blochSouth_ne_zero (x y z : ℝ) (hz : z < 1) :
    blochSouth x y z ≠ 0 := by
  intro h
  have h1 := congrFun h 1
  have hr := congrArg Complex.re h1
  simp [blochSouth] at hr
  linarith

theorem blochNorth_spans (x y z : ℝ) (hz : -1 < z) (v : Fin 2 → ℂ)
    (hv : (blochProjector x y z).mulVec v = v) :
    ∃ c : ℂ, v = c • blochNorth x y z := by
  have hden : (Complex.ofReal (1 + z)) ≠ 0 := by
    exact_mod_cast (show (1 + z : ℝ) ≠ 0 by linarith)
  push_cast at hden
  refine ⟨v 0 / Complex.ofReal (1 + z), ?_⟩
  have hv1 := congrFun hv 1
  simp [Matrix.mulVec, dotProduct, blochProjector, Fin.sum_univ_succ] at hv1
  funext i
  fin_cases i
  · simp [blochNorth]
    field_simp
  · simp [blochNorth]
    field_simp
    linear_combination -2 * hv1

theorem blochSouth_spans (x y z : ℝ) (hz : z < 1) (v : Fin 2 → ℂ)
    (hv : (blochProjector x y z).mulVec v = v) :
    ∃ c : ℂ, v = c • blochSouth x y z := by
  have hden : (Complex.ofReal (1 - z)) ≠ 0 := by
    exact_mod_cast (show (1 - z : ℝ) ≠ 0 by linarith)
  push_cast at hden
  refine ⟨v 1 / Complex.ofReal (1 - z), ?_⟩
  have hv0 := congrFun hv 0
  simp [Matrix.mulVec, dotProduct, blochProjector, Fin.sum_univ_succ] at hv0
  funext i
  fin_cases i
  · simp [blochSouth]
    field_simp
    linear_combination -2 * hv0
  · simp [blochSouth]
    field_simp

theorem blochNorth_first_ne_zero (x y z : ℝ) (hz : -1 < z) (v : Fin 2 → ℂ)
    (hv : (blochProjector x y z).mulVec v = v) (hne : v ≠ 0) : v 0 ≠ 0 := by
  intro hzero
  obtain ⟨c, hc⟩ := blochNorth_spans x y z hz v hv
  have hden : (1 + (z : ℂ)) ≠ 0 := by
    exact_mod_cast (show (1 + z : ℝ) ≠ 0 by linarith)
  have hc0 : c * (1 + (z : ℂ)) = 0 := by
    have h := congrFun hc 0
    simpa [blochNorth, hzero] using h.symm
  have : c = 0 := (mul_eq_zero.mp hc0).resolve_right hden
  apply hne
  rw [hc, this]
  simp

theorem blochSouth_second_ne_zero (x y z : ℝ) (hz : z < 1) (v : Fin 2 → ℂ)
    (hv : (blochProjector x y z).mulVec v = v) (hne : v ≠ 0) : v 1 ≠ 0 := by
  intro hzero
  obtain ⟨c, hc⟩ := blochSouth_spans x y z hz v hv
  have hden : (1 - (z : ℂ)) ≠ 0 := by
    exact_mod_cast (show (1 - z : ℝ) ≠ 0 by linarith)
  have hc0 : c * (1 - (z : ℂ)) = 0 := by
    have h := congrFun hc 1
    simpa [blochSouth, hzero] using h.symm
  have : c = 0 := (mul_eq_zero.mp hc0).resolve_right hden
  apply hne
  rw [hc, this]
  simp

theorem bloch_equator_transition (x y : ℝ) (hequator : x ^ 2 + y ^ 2 = 1) :
    blochNorth x y 0 = (⟨x, y⟩ : ℂ) • blochSouth x y 0 := by
  funext i
  fin_cases i
  · simp [blochNorth, blochSouth]
    apply Complex.ext <;> simp <;> nlinarith [hequator]
  · simp [blochNorth, blochSouth]
    apply Complex.ext <;> simp

theorem blochEquator_eigen_components (x y : ℝ) (v : Fin 2 → ℂ)
    (hv : (blochProjector x y 0).mulVec v = v) :
    v 1 = (⟨x, y⟩ : ℂ) * v 0 := by
  have hv1 := congrFun hv 1
  simp [Matrix.mulVec, dotProduct, blochProjector, Fin.sum_univ_succ] at hv1
  have hxy : (⟨x, y⟩ : ℂ) = Complex.ofReal x + Complex.I * Complex.ofReal y := by
    apply Complex.ext <;> simp
  rw [hxy]
  linear_combination -2 * hv1

def blochEquatorLoop : Path (0 : AddCircle (2 * Real.pi)) 0 :=
  AddCircle.zsmulLoop (2 * Real.pi) 0 1

local instance : Fact (0 < 2 * Real.pi) := ⟨by positivity⟩

theorem blochEquatorLoop_winding :
    AddCircle.windingNumber (.of (.mk blochEquatorLoop)) = 1 := by
  exact AddCircle.windingNumber_zsmulLoop 0 1

/-- A closed root loop of the unit-winding transition cannot have degree greater than one. -/
theorem blochEquatorLoop_no_closed_root (n : ℕ) (hn : 1 < n)
    {x : AddCircle (2 * Real.pi)} (γ : Path x x)
    (hroot : ∀ t, n • γ t = blochEquatorLoop t) : False := by
  let e : ℝ := AddCircle.equivIco (2 * Real.pi) 0 x
  have he : (e : AddCircle (2 * Real.pi)) = x := AddCircle.coe_equivIco
  let f : C(I, ℝ) :=
    (AddCircle.isAddQuotientCoveringMap_coe (2 * Real.pi)).isCoveringMap.liftPath
      γ.toContinuousMap e (γ.source.trans he.symm)
  have hf : (↑) ∘ f = γ :=
    (AddCircle.isAddQuotientCoveringMap_coe (2 * Real.pi)).isCoveringMap.liftPath_lifts
      γ.toContinuousMap e (γ.source.trans he.symm)
  let g : C(I, ℝ) := ⟨fun t => n • f t, by fun_prop⟩
  have hg : (↑) ∘ g = blochEquatorLoop := by
    funext t
    change ((n • f t : ℝ) : AddCircle (2 * Real.pi)) = blochEquatorLoop t
    rw [AddCircle.coe_nsmul]
    rw [show (f t : AddCircle (2 * Real.pi)) = γ t from congrFun hf t]
    exact hroot t
  have hγ := AddCircle.windingNumber_eq_div γ f hf
  have hβ := AddCircle.windingNumber_eq_div blochEquatorLoop g hg
  rw [blochEquatorLoop_winding] at hβ
  have hnreal : (1 : ℝ) = n * (AddCircle.windingNumber (.of (.mk γ)) : ℝ) := by
    rw [hγ]
    simp only [Int.cast_one, g, ContinuousMap.coe_mk, nsmul_eq_mul] at hβ
    calc
      1 = ((n : ℝ) * f 1 - n * f 0) / (2 * Real.pi) := hβ
      _ = n * ((f 1 - f 0) / (2 * Real.pi)) := by ring
  have hnint : (1 : ℤ) = (n : ℤ) * AddCircle.windingNumber (.of (.mk γ)) := by
    exact_mod_cast hnreal
  have hdvd : (n : ℤ) ∣ 1 := ⟨_, hnint⟩
  have hdvdnat : n ∣ 1 := by exact_mod_cast hdvd
  exact (not_le_of_gt hn) (Nat.le_of_dvd (by norm_num) hdvdnat)

/-- No continuous closed `U(1)` loop is an `n`th root of the Berry transition. -/
theorem blochCirclePhase_no_closed_root (n : ℕ) (hn : 1 < n) (r : C(I, Circle))
    (hclosed : r 1 = r 0)
    (hroot : ∀ t, r t ^ n = AddCircle.toCircle (blochEquatorLoop t)) : False := by
  let e := AddCircle.homeomorphCircle (T := 2 * Real.pi) (by positivity)
  let γ : Path (e.symm (r 0)) (e.symm (r 0)) :=
    ⟨⟨fun t => e.symm (r t), e.symm.continuous.comp r.continuous⟩,
      rfl, by simp [hclosed]⟩
  apply blochEquatorLoop_no_closed_root n hn γ
  intro t
  apply AddCircle.injective_toCircle (by positivity)
  rw [AddCircle.toCircle_nsmul]
  have he (z : Circle) : AddCircle.toCircle (e.symm z) = z := by
    rw [← AddCircle.homeomorphCircle_apply (by positivity)]
    exact e.apply_symm_apply z
  change AddCircle.toCircle (e.symm (r t)) ^ n = _
  rw [he, hroot]

/-- The `n`th-power map on `U(1)` has no continuous global right inverse for `n > 1`. -/
theorem blochCirclePhase_no_global_root (n : ℕ) (hn : 1 < n) (r : C(Circle, Circle))
    (hroot : ∀ z, r z ^ n = z) : False := by
  let f : C(I, Circle) := ⟨fun t => r (AddCircle.toCircle (blochEquatorLoop t)),
    r.continuous.comp (AddCircle.continuous_toCircle.comp blochEquatorLoop.continuous)⟩
  apply blochCirclePhase_no_closed_root n hn f
  · simp [f, blochEquatorLoop.source, blochEquatorLoop.target]
  · intro t
    exact hroot _

theorem blochEquatorLoop_phase (t : I) :
    ((AddCircle.toCircle (blochEquatorLoop t) : Circle) : ℂ) =
      ⟨Real.cos (2 * Real.pi * t), Real.sin (2 * Real.pi * t)⟩ := by
  change ((AddCircle.toCircle (AddCircle.zsmulLoop (2 * Real.pi) 0 1 t) : Circle) : ℂ) = _
  rw [AddCircle.zsmulLoop_apply]
  simp [AddCircle.toCircle_apply_mk, Circle.coe_exp, Complex.exp_mul_I]
  have h : ((t : ℝ) : ℂ) * (2 * (Real.pi : ℂ)) =
      ((2 * Real.pi * (t : ℝ) : ℝ) : ℂ) := by push_cast; ring
  rw [h, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  apply Complex.ext <;>
    simp only [Complex.add_re, Complex.add_im, Complex.mul_re, Complex.mul_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im,
      mul_zero, mul_one, zero_sub, neg_zero, add_zero, zero_add]

theorem blochEquatorLoop_transition (t : I) :
    blochNorth (Real.cos (2 * Real.pi * t)) (Real.sin (2 * Real.pi * t)) 0 =
      ((AddCircle.toCircle (blochEquatorLoop t) : Circle) : ℂ) •
        blochSouth (Real.cos (2 * Real.pi * t)) (Real.sin (2 * Real.pi * t)) 0 := by
  rw [blochEquatorLoop_phase]
  apply bloch_equator_transition
  nlinarith [Real.sin_sq_add_cos_sq (2 * Real.pi * t)]

theorem blochEquatorLoop_not_nullhomotopic :
    ¬ Path.Homotopic blochEquatorLoop (Path.refl (0 : AddCircle (2 * Real.pi))) := by
  intro h
  have hq := Path.Homotopic.Quotient.eq.mpr h
  have hw := congrArg (fun q => AddCircle.windingNumber (FundamentalGroup.fromPath q)) hq
  have hzero : AddCircle.windingNumber
      (FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk
        (Path.refl (0 : AddCircle (2 * Real.pi))))) = 0 := by
    change AddCircle.windingNumber (1 : FundamentalGroup (AddCircle (2 * Real.pi)) 0) = 0
    simp [AddCircle.windingNumber]
  rw [hzero] at hw
  have hone : AddCircle.windingNumber
      (FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk blochEquatorLoop)) = 1 :=
    blochEquatorLoop_winding
  rw [hone] at hw
  norm_num at hw

theorem blochEquatorLoop_no_extension {X : Type*} [TopologicalSpace X]
    [SimplyConnectedSpace X] {x : X} (boundary : Path x x)
    (f : C(X, AddCircle (2 * Real.pi)))
    (hphase : ∀ t, f (boundary t) = blochEquatorLoop t) : False := by
  have hbase : f x = 0 := by
    calc
      f x = f (boundary 0) := congrArg f boundary.source.symm
      _ = blochEquatorLoop 0 := hphase 0
      _ = 0 := blochEquatorLoop.source
  let extensionLoop : Path (0 : AddCircle (2 * Real.pi)) 0 :=
    (boundary.map f.continuous).cast hbase.symm hbase.symm
  have hloop : extensionLoop = blochEquatorLoop := by
    ext t
    exact hphase t
  have hcontractible : Path.Homotopic boundary (Path.refl x) :=
    SimplyConnectedSpace.paths_homotopic _ _
  obtain ⟨H⟩ := hcontractible.map f
  have hconst :
      ((Path.refl x).map f.continuous).cast hbase.symm hbase.symm =
        Path.refl (0 : AddCircle (2 * Real.pi)) := by
    ext t
    change f x = 0
    exact hbase
  have hnull : Path.Homotopic extensionLoop
      (Path.refl (0 : AddCircle (2 * Real.pi))) := by
    rw [← hconst]
    exact ⟨H.pathCast hbase.symm hbase.symm⟩
  rw [hloop] at hnull
  exact blochEquatorLoop_not_nullhomotopic hnull

theorem realPlane_simplyConnected : SimplyConnectedSpace (ℝ × ℝ) :=
  inferInstance

def blochBoundaryPath : Path ((1 : ℝ), (0 : ℝ)) (1, 0) where
  toFun t := (Real.cos (2 * Real.pi * t), Real.sin (2 * Real.pi * t))
  source' := by simp
  target' := by simp
  continuous_toFun := by fun_prop

theorem blochPhase_cannot_extend_to_plane
    (f : C(ℝ × ℝ, AddCircle (2 * Real.pi)))
    (hphase : ∀ t, f (blochBoundaryPath t) = blochEquatorLoop t) : False :=
  @blochEquatorLoop_no_extension (ℝ × ℝ) inferInstance realPlane_simplyConnected
    _ blochBoundaryPath f hphase

abbrev BlochDisk : Set ℂ := Metric.closedBall 0 1

theorem blochDisk_simplyConnected : SimplyConnectedSpace BlochDisk := by
  have hconv : Convex ℝ (BlochDisk : Set ℂ) := convex_closedBall _ _
  have hcontract : ContractibleSpace BlochDisk :=
    hconv.contractibleSpace ⟨0, by simp [BlochDisk]⟩
  exact @SimplyConnectedSpace.ofContractible BlochDisk inferInstance hcontract

def blochDiskBase : BlochDisk := ⟨1, by simp [BlochDisk]⟩

def blochDiskBoundaryPath : Path blochDiskBase blochDiskBase where
  toFun t := ⟨((Circle.exp (2 * Real.pi * (t : ℝ)) : Circle) : ℂ), by
    simp only [BlochDisk, Metric.mem_closedBall, dist_zero_right, Circle.norm_coe, le_refl]⟩
  source' := by apply Subtype.ext; simp [blochDiskBase]
  target' := by apply Subtype.ext; simp [blochDiskBase]
  continuous_toFun := by
    apply Continuous.subtype_mk
    fun_prop

theorem blochDiskBoundaryPath_coordinates (t : I) :
    (blochDiskBoundaryPath t : ℂ) =
      ⟨Real.cos (2 * Real.pi * t), Real.sin (2 * Real.pi * t)⟩ := by
  change ((Circle.exp (2 * Real.pi * (t : ℝ)) : Circle) : ℂ) = _
  rw [Circle.coe_exp, Complex.exp_mul_I]
  rw [← Complex.ofReal_cos, ← Complex.ofReal_sin]
  apply Complex.ext <;>
    simp only [Complex.add_re, Complex.add_im, Complex.mul_re, Complex.mul_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im,
      mul_zero, mul_one, zero_sub, neg_zero, add_zero, zero_add]

theorem blochDiskBoundaryPath_phase (t : I) :
    (blochDiskBoundaryPath t : ℂ) =
      ((AddCircle.toCircle (blochEquatorLoop t) : Circle) : ℂ) := by
  rw [blochDiskBoundaryPath_coordinates, blochEquatorLoop_phase]

theorem blochPhase_cannot_extend_to_disk
    (f : C(BlochDisk, AddCircle (2 * Real.pi)))
    (hphase : ∀ t, f (blochDiskBoundaryPath t) = blochEquatorLoop t) : False :=
  @blochEquatorLoop_no_extension BlochDisk inferInstance blochDisk_simplyConnected
    _ blochDiskBoundaryPath f hphase

theorem blochCirclePhase_cannot_extend_to_disk
    (g : C(BlochDisk, Circle))
    (hphase : ∀ t, g (blochDiskBoundaryPath t) =
      AddCircle.toCircle (blochEquatorLoop t)) : False := by
  let e := AddCircle.homeomorphCircle (T := 2 * Real.pi) (by positivity)
  let f : C(BlochDisk, AddCircle (2 * Real.pi)) :=
    ⟨fun p => e.symm (g p), e.symm.continuous.comp g.continuous⟩
  apply blochPhase_cannot_extend_to_disk f
  intro t
  change e.symm (g (blochDiskBoundaryPath t)) = blochEquatorLoop t
  rw [hphase t]
  have he : e (blochEquatorLoop t) = AddCircle.toCircle (blochEquatorLoop t) :=
    AddCircle.homeomorphCircle_apply (by positivity) _
  rw [← he]
  exact e.symm_apply_apply _

theorem bloch_no_gauge_trivialization (u v : C(BlochDisk, ℂ))
    (hu : ∀ p, u p ≠ 0) (hv : ∀ p, v p ≠ 0)
    (hglue : ∀ t, v (blochDiskBoundaryPath t) =
      (blochDiskBoundaryPath t : ℂ) * u (blochDiskBoundaryPath t)) : False := by
  let ratio : C(BlochDisk, ℂ) :=
    ⟨fun p => v p / u p, v.continuous.div u.continuous hu⟩
  have hratio (p : BlochDisk) : ratio p ≠ 0 := div_ne_zero (hv p) (hu p)
  let g : C(BlochDisk, Circle) :=
    ⟨fun p => ⟨ratio p / ‖ratio p‖, by
      simp [Submonoid.unitSphere, norm_ne_zero_iff.mpr (hratio p)]⟩,
      by
        apply Continuous.subtype_mk
        apply Continuous.div ratio.continuous
        · exact Complex.continuous_ofReal.comp ratio.continuous.norm
        · intro p
          exact_mod_cast norm_ne_zero_iff.mpr (hratio p)⟩
  apply blochCirclePhase_cannot_extend_to_disk g
  intro t
  apply Subtype.ext
  have heq : ratio (blochDiskBoundaryPath t) = (blochDiskBoundaryPath t : ℂ) := by
    change v (blochDiskBoundaryPath t) / u (blochDiskBoundaryPath t) = _
    rw [hglue t, mul_div_cancel_right₀ _ (hu _)]
  change ratio (blochDiskBoundaryPath t) / ‖ratio (blochDiskBoundaryPath t)‖ = _
  rw [heq, blochDiskBoundaryPath_phase]
  simp

abbrev BlochSphere : Type :=
  {p : ℝ × ℝ × ℝ // p.1 ^ 2 + p.2.1 ^ 2 + p.2.2 ^ 2 = 1}

def blochDiskHeight (p : BlochDisk) : ℝ :=
  Real.sqrt (1 - ‖(p : ℂ)‖ ^ 2)

theorem blochDiskHeight_square (p : BlochDisk) :
    (p : ℂ).re ^ 2 + (p : ℂ).im ^ 2 + blochDiskHeight p ^ 2 = 1 := by
  have hn : ‖(p : ℂ)‖ ≤ 1 := mem_closedBall_zero_iff.mp p.2
  have hp : 0 ≤ 1 - ‖(p : ℂ)‖ ^ 2 := by nlinarith [norm_nonneg (p : ℂ)]
  have hs := Real.sq_sqrt hp
  rw [Complex.sq_norm, Complex.normSq_apply] at hs
  dsimp [blochDiskHeight]
  rw [Complex.sq_norm, Complex.normSq_apply]
  nlinarith

def blochUpper (p : BlochDisk) : BlochSphere :=
  ⟨((p : ℂ).re, (p : ℂ).im, blochDiskHeight p), blochDiskHeight_square p⟩

def blochLower (p : BlochDisk) : BlochSphere :=
  ⟨((p : ℂ).re, (p : ℂ).im, -blochDiskHeight p), by
    simpa using blochDiskHeight_square p⟩

theorem continuous_blochUpper : Continuous blochUpper := by
  apply Continuous.subtype_mk
  dsimp [blochUpper, blochDiskHeight]
  fun_prop

theorem continuous_blochLower : Continuous blochLower := by
  apply Continuous.subtype_mk
  dsimp [blochLower, blochDiskHeight]
  fun_prop

theorem blochUpper_eq_lower_on_boundary (t : I) :
    blochUpper (blochDiskBoundaryPath t) = blochLower (blochDiskBoundaryPath t) := by
  apply Subtype.ext
  have hn : ‖(blochDiskBoundaryPath t : ℂ)‖ = 1 := by
    rw [blochDiskBoundaryPath_phase]
    exact Circle.norm_coe _
  simp [blochUpper, blochLower, blochDiskHeight, hn]

theorem bloch_no_global_nonzero_eigenvector
    (s : C(BlochSphere, Fin 2 → ℂ))
    (heigen : ∀ q, (blochProjector q.1.1 q.1.2.1 q.1.2.2).mulVec (s q) = s q)
    (hne : ∀ q, s q ≠ 0) : False := by
  let u : C(BlochDisk, ℂ) :=
    ⟨fun p => s (blochUpper p) 0,
      (continuous_apply 0).comp (s.continuous.comp continuous_blochUpper)⟩
  let v : C(BlochDisk, ℂ) :=
    ⟨fun p => s (blochLower p) 1,
      (continuous_apply 1).comp (s.continuous.comp continuous_blochLower)⟩
  have hu (p : BlochDisk) : u p ≠ 0 := by
    change s (blochUpper p) 0 ≠ 0
    apply blochNorth_first_ne_zero (p : ℂ).re (p : ℂ).im (blochDiskHeight p)
    · have h := Real.sqrt_nonneg (1 - ‖(p : ℂ)‖ ^ 2)
      dsimp [blochDiskHeight]
      linarith
    · exact heigen (blochUpper p)
    · exact hne (blochUpper p)
  have hv (p : BlochDisk) : v p ≠ 0 := by
    change s (blochLower p) 1 ≠ 0
    apply blochSouth_second_ne_zero (p : ℂ).re (p : ℂ).im (-blochDiskHeight p)
    · have h := Real.sqrt_nonneg (1 - ‖(p : ℂ)‖ ^ 2)
      dsimp [blochDiskHeight]
      linarith
    · exact heigen (blochLower p)
    · exact hne (blochLower p)
  apply bloch_no_gauge_trivialization u v hu hv
  intro t
  change s (blochLower (blochDiskBoundaryPath t)) 1 =
    (blochDiskBoundaryPath t : ℂ) * s (blochUpper (blochDiskBoundaryPath t)) 0
  rw [← blochUpper_eq_lower_on_boundary]
  have hn : ‖(blochDiskBoundaryPath t : ℂ)‖ = 1 := by
    rw [blochDiskBoundaryPath_phase]
    exact Circle.norm_coe _
  have hz : blochDiskHeight (blochDiskBoundaryPath t) = 0 := by
    simp [blochDiskHeight, hn]
  have he := heigen (blochUpper (blochDiskBoundaryPath t))
  change (blochProjector (blochDiskBoundaryPath t : ℂ).re
    (blochDiskBoundaryPath t : ℂ).im (blochDiskHeight (blochDiskBoundaryPath t))).mulVec
      (s (blochUpper (blochDiskBoundaryPath t))) = _ at he
  rw [hz] at he
  have h := blochEquator_eigen_components (blochDiskBoundaryPath t : ℂ).re
    (blochDiskBoundaryPath t : ℂ).im (s (blochUpper (blochDiskBoundaryPath t))) he
  simpa using h

theorem bloch_global_eigenvector_has_zero
    (s : C(BlochSphere, Fin 2 → ℂ))
    (heigen : ∀ q, (blochProjector q.1.1 q.1.2.1 q.1.2.2).mulVec (s q) = s q) :
    ∃ q, s q = 0 := by
  by_contra h
  apply bloch_no_global_nonzero_eigenvector s heigen
  intro q hq
  exact h ⟨q, hq⟩

def blochSpinorCoordinates (v : Fin 2 → ℂ) : ℝ × ℝ × ℝ :=
  (2 * (star (v 0) * v 1).re,
    2 * (star (v 0) * v 1).im,
    Complex.normSq (v 0) - Complex.normSq (v 1))

theorem blochSpinorCoordinates_sphere (v : Fin 2 → ℂ)
    (hnorm : Complex.normSq (v 0) + Complex.normSq (v 1) = 1) :
    (blochSpinorCoordinates v).1 ^ 2 + (blochSpinorCoordinates v).2.1 ^ 2 +
      (blochSpinorCoordinates v).2.2 ^ 2 = 1 := by
  dsimp [blochSpinorCoordinates, Complex.normSq_apply] at *
  simp at *
  nlinarith [sq_nonneg ((v 0).re * (v 1).re + (v 0).im * (v 1).im),
    sq_nonneg ((v 0).re * (v 1).im - (v 0).im * (v 1).re)]

theorem blochSpinor_eigen (v : Fin 2 → ℂ)
    (hnorm : Complex.normSq (v 0) + Complex.normSq (v 1) = 1) :
    (blochProjector (blochSpinorCoordinates v).1 (blochSpinorCoordinates v).2.1
      (blochSpinorCoordinates v).2.2).mulVec v = v := by
  funext i
  fin_cases i <;>
    simp [Matrix.mulVec, dotProduct, blochProjector, blochSpinorCoordinates,
      Fin.sum_univ_succ] <;> apply Complex.ext <;>
    simp [Complex.normSq_apply] at *
  · linear_combination ((v 0).re / 2) * hnorm
  · linear_combination ((v 0).im / 2) * hnorm
  · linear_combination ((v 1).re / 2) * hnorm
  · linear_combination ((v 1).im / 2) * hnorm

theorem blochSpinor_projector (v : Fin 2 → ℂ)
    (hnorm : Complex.normSq (v 0) + Complex.normSq (v 1) = 1) :
    blochProjector (blochSpinorCoordinates v).1 (blochSpinorCoordinates v).2.1
      (blochSpinorCoordinates v).2.2 =
      fun i j => v i * star (v j) := by
  ext i j
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;>
    simp [blochProjector, blochSpinorCoordinates, Complex.normSq_apply] at * <;>
    nlinarith [hnorm]

abbrev SpinorSphere : Type :=
  {v : Fin 2 → ℂ // Complex.normSq (v 0) + Complex.normSq (v 1) = 1}

theorem compactSpace_spinorSphere : CompactSpace SpinorSphere := by
  apply isCompact_iff_compactSpace.mp
  refine (isCompact_closedBall (0 : Fin 2 → ℂ) 1).of_isClosed_subset ?_ ?_
  · exact isClosed_eq
      ((Complex.continuous_normSq.comp (continuous_apply 0)).add
        (Complex.continuous_normSq.comp (continuous_apply 1))) continuous_const
  · intro v hv
    change Complex.normSq (v 0) + Complex.normSq (v 1) = 1 at hv
    rw [Metric.mem_closedBall, dist_zero_right]
    apply (pi_norm_le_iff_of_nonneg (by norm_num)).2
    intro i
    rw [← Complex.sq_norm, ← Complex.sq_norm] at hv
    fin_cases i
    · change ‖v 0‖ ≤ 1
      nlinarith [sq_nonneg ‖v 1‖]
    · change ‖v 1‖ ≤ 1
      nlinarith [sq_nonneg ‖v 0‖]

def blochHopf (v : SpinorSphere) : BlochSphere :=
  ⟨blochSpinorCoordinates v, blochSpinorCoordinates_sphere v v.2⟩

theorem continuous_blochHopf : Continuous blochHopf := by
  apply Continuous.subtype_mk
  dsimp [blochHopf, blochSpinorCoordinates]
  have h0 : Continuous (fun v : SpinorSphere => (v : Fin 2 → ℂ) 0) :=
    (continuous_apply 0).comp continuous_subtype_val
  have h1 : Continuous (fun v : SpinorSphere => (v : Fin 2 → ℂ) 1) :=
    (continuous_apply 1).comp continuous_subtype_val
  have hm : Continuous (fun v : SpinorSphere => star ((v : Fin 2 → ℂ) 0) * v.1 1) :=
    (Complex.continuous_conj.comp h0).mul h1
  exact (continuous_const.mul (Complex.continuous_re.comp hm)).prodMk
    ((continuous_const.mul (Complex.continuous_im.comp hm)).prodMk
      ((Complex.continuous_normSq.comp h0).sub (Complex.continuous_normSq.comp h1)))

theorem blochHopf_surjective : Function.Surjective blochHopf := by
  rintro ⟨⟨x, y, z⟩, hs⟩
  have hz : -1 ≤ z := by
    nlinarith [sq_nonneg x, sq_nonneg y, sq_nonneg (z - 1)]
  rcases eq_or_lt_of_le hz with hz | hz
  · have hx : x = 0 := by
      rw [← hz] at hs
      nlinarith [sq_nonneg x, sq_nonneg y]
    have hy : y = 0 := by
      rw [← hz] at hs
      nlinarith [sq_nonneg x, sq_nonneg y]
    subst x
    subst y
    subst z
    refine ⟨⟨![0, 1], by norm_num [Complex.normSq_apply]⟩, ?_⟩
    apply Subtype.ext
    norm_num [blochHopf, blochSpinorCoordinates, Complex.normSq_apply]
  · let r : ℝ := Real.sqrt (2 * (1 + z))
    have hrpos : 0 < r := Real.sqrt_pos.2 (by linarith)
    have hr : r ≠ 0 := ne_of_gt hrpos
    have hr2 : r ^ 2 = 2 * (1 + z) := Real.sq_sqrt (by linarith)
    let v : Fin 2 → ℂ :=
      ![Complex.ofReal ((1 + z) / r),
        Complex.ofReal (x / r) + Complex.I * Complex.ofReal (y / r)]
    have hv : Complex.normSq (v 0) + Complex.normSq (v 1) = 1 := by
      dsimp [v, Complex.normSq_apply]
      simp
      field_simp
      nlinarith [hs, hr2]
    refine ⟨⟨v, hv⟩, ?_⟩
    apply Subtype.ext
    dsimp [blochHopf, blochSpinorCoordinates, v, Complex.normSq_apply]
    simp
    field_simp
    rw [hr2]
    dsimp at hs
    constructor
    · ring
    · constructor
      · ring
      · nlinarith [hs]

/-- Two normalized spinors have the same Bloch image exactly when they differ by a unit phase. -/
theorem blochHopf_eq_iff_phase (v w : SpinorSphere) :
    blochHopf v = blochHopf w ↔
      ∃ c : ℂ, Complex.normSq c = 1 ∧ ∀ i, w.1 i = c * v.1 i := by
  constructor
  · intro h
    have hcoords : blochSpinorCoordinates v.1 = blochSpinorCoordinates w.1 :=
      congrArg Subtype.val h
    have he := blochSpinor_eigen w.1 w.2
    rw [← hcoords, blochSpinor_projector v.1 v.2] at he
    let c : ℂ := star (v.1 0) * w.1 0 + star (v.1 1) * w.1 1
    have hw : ∀ i, w.1 i = c * v.1 i := by
      intro i
      have hi := congrFun he i
      simp [Matrix.mulVec, dotProduct, Fin.sum_univ_succ] at hi
      dsimp [c]
      linear_combination -hi
    refine ⟨c, ?_, hw⟩
    have hn := w.2
    rw [hw 0, hw 1, Complex.normSq_mul, Complex.normSq_mul, ← mul_add, v.2] at hn
    simpa using hn
  · rintro ⟨c, hc, hw⟩
    apply Subtype.ext
    have hcc : star c * c = 1 := by
      change (starRingEnd ℂ) c * c = 1
      rw [← Complex.normSq_eq_conj_mul_self, hc]
      norm_num
    have hcross : star (w.1 0) * w.1 1 = star (v.1 0) * v.1 1 := by
      rw [hw 0, hw 1, star_mul]
      calc
        (star (v.1 0) * star c) * (c * v.1 1) =
            (star c * c) * (star (v.1 0) * v.1 1) := by ring
        _ = star (v.1 0) * v.1 1 := by rw [hcc, one_mul]
    have hn0 : Complex.normSq (w.1 0) = Complex.normSq (v.1 0) := by
      rw [hw 0, Complex.normSq_mul, hc, one_mul]
    have hn1 : Complex.normSq (w.1 1) = Complex.normSq (v.1 1) := by
      rw [hw 1, Complex.normSq_mul, hc, one_mul]
    change blochSpinorCoordinates v.1 = blochSpinorCoordinates w.1
    simp only [blochSpinorCoordinates, hcross, hn0, hn1]

def spinorPhaseSetoid : Setoid SpinorSphere where
  r v w := ∃ c : ℂ, Complex.normSq c = 1 ∧ ∀ i, w.1 i = c * v.1 i
  iseqv := ⟨
    fun v => (blochHopf_eq_iff_phase v v).1 rfl,
    fun h => (blochHopf_eq_iff_phase _ _).1 ((blochHopf_eq_iff_phase _ _).2 h).symm,
    fun h₁ h₂ =>
      (blochHopf_eq_iff_phase _ _).1
        (((blochHopf_eq_iff_phase _ _).2 h₁).trans ((blochHopf_eq_iff_phase _ _).2 h₂))⟩

def spinorPhaseQuotientToBloch : Quotient spinorPhaseSetoid → BlochSphere :=
  Quotient.lift blochHopf (fun v w h => (blochHopf_eq_iff_phase v w).2 h)

theorem spinorPhaseQuotientToBloch_bijective :
    Function.Bijective spinorPhaseQuotientToBloch := by
  constructor
  · intro a b
    refine Quotient.inductionOn₂ a b ?_
    intro v w h
    apply Quotient.sound
    exact (blochHopf_eq_iff_phase v w).1 h
  · intro q
    obtain ⟨v, hv⟩ := blochHopf_surjective q
    exact ⟨Quotient.mk spinorPhaseSetoid v, hv⟩

def spinorPhaseQuotientEquiv : Quotient spinorPhaseSetoid ≃ BlochSphere :=
  Equiv.ofBijective spinorPhaseQuotientToBloch spinorPhaseQuotientToBloch_bijective

def spinorPhaseQuotientHomeomorph : Quotient spinorPhaseSetoid ≃ₜ BlochSphere := by
  letI : CompactSpace SpinorSphere := compactSpace_spinorSphere
  apply Continuous.homeoOfEquivCompactToT2 (f := spinorPhaseQuotientEquiv)
  exact continuous_blochHopf.quotient_lift _

@[simp] theorem spinorPhaseQuotientHomeomorph_mk (v : SpinorSphere) :
    spinorPhaseQuotientHomeomorph (Quotient.mk spinorPhaseSetoid v) = blochHopf v := rfl

theorem blochHopf_no_continuous_section
    (s : C(BlochSphere, SpinorSphere)) (hsection : ∀ q, blochHopf (s q) = q) :
    False := by
  let v : C(BlochSphere, Fin 2 → ℂ) :=
    ⟨fun q => (s q : Fin 2 → ℂ), continuous_subtype_val.comp s.continuous⟩
  apply bloch_no_global_nonzero_eigenvector v
  · intro q
    have hcoords : blochSpinorCoordinates (v q) = q.1 :=
      congrArg Subtype.val (hsection q)
    have he := blochSpinor_eigen (v q) (s q).2
    rw [hcoords] at he
    exact he
  · intro q hzero
    have hnorm := (s q).2
    change Complex.normSq (v q 0) + Complex.normSq (v q 1) = 1 at hnorm
    rw [hzero] at hnorm
    norm_num at hnorm

end CHO
