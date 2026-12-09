module

public import CHO.BerryPolarEnergy
public import CHO.BerryBundleRealization

@[expose] public section

noncomputable section
open scoped Topology Matrix
open unitInterval
namespace CHO.BerryBundle

def polarCutWeight (θ : ℝ) : ℝ := (1 - Real.cos θ) / 2

def polarRawFrame (θ φ : ℝ) : Fin 2 → ℂ :=
  ![(Real.cos (θ / 2) : ℂ),
    (Circle.exp φ : ℂ) * (Real.sin (θ / 2) : ℂ)]

def polarCutFrame (θ φ : ℝ) : Fin 2 → ℂ :=
  (Circle.exp (-(φ * polarCutWeight θ)) : ℂ) • polarRawFrame θ φ

theorem circle_normSq (z : Circle) : Complex.normSq (z : ℂ) = 1 := by
  rw [← Complex.sq_norm, Circle.norm_coe]
  norm_num

theorem polarRawFrame_norm (θ φ : ℝ) :
    Complex.normSq (polarRawFrame θ φ 0) + Complex.normSq (polarRawFrame θ φ 1) = 1 := by
  change Complex.normSq (Real.cos (θ / 2) : ℂ) +
    Complex.normSq ((Circle.exp φ : ℂ) * (Real.sin (θ / 2) : ℂ)) = 1
  rw [Complex.normSq_mul, circle_normSq, one_mul, Complex.normSq_ofReal,
    Complex.normSq_ofReal]
  nlinarith [Real.sin_sq_add_cos_sq (θ / 2)]

theorem polarCutFrame_norm (θ φ : ℝ) :
    Complex.normSq (polarCutFrame θ φ 0) + Complex.normSq (polarCutFrame θ φ 1) = 1 := by
  simp only [polarCutFrame, Pi.smul_apply, smul_eq_mul, Complex.normSq_mul, circle_normSq,
    one_mul]
  exact polarRawFrame_norm θ φ

theorem polarRawFrame_coordinates (θ φ : ℝ) :
    blochSpinorCoordinates (polarRawFrame θ φ) = berryTheta_sphere θ φ := by
  have hs : Real.sin θ = 2 * Real.sin (θ / 2) * Real.cos (θ / 2) := by
    convert Real.sin_two_mul (θ / 2) using 1; ring
  have hc : Real.cos θ = Real.cos (θ / 2) ^ 2 - Real.sin (θ / 2) ^ 2 := by
    convert Real.cos_two_mul' (θ / 2) using 1; ring
  have hexp : (Circle.exp φ : ℂ) = (Real.cos φ : ℂ) + Complex.I * (Real.sin φ : ℂ) := by
    rw [Circle.coe_exp, Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
    ring
  have hcross : star (polarRawFrame θ φ 0) * polarRawFrame θ φ 1 =
      ((Real.cos (θ / 2) * Real.sin (θ / 2) : ℝ) : ℂ) *
        ((Real.cos φ : ℂ) + Complex.I * (Real.sin φ : ℂ)) := by
    change star (Real.cos (θ / 2) : ℂ) *
      ((Circle.exp φ : ℂ) * (Real.sin (θ / 2) : ℂ)) = _
    rw [hexp]
    simp only [Complex.star_def, Complex.conj_ofReal, Complex.ofReal_mul]
    ring
  have hn0 : Complex.normSq (polarRawFrame θ φ 0) = Real.cos (θ / 2) ^ 2 := by
    change Complex.normSq (Real.cos (θ / 2) : ℂ) = _
    rw [Complex.normSq_ofReal]
    ring
  have hn1 : Complex.normSq (polarRawFrame θ φ 1) = Real.sin (θ / 2) ^ 2 := by
    change Complex.normSq ((Circle.exp φ : ℂ) * (Real.sin (θ / 2) : ℂ)) = _
    rw [Complex.normSq_mul, circle_normSq, one_mul, Complex.normSq_ofReal]
    ring
  apply Prod.ext
  · change 2 * (star (polarRawFrame θ φ 0) * polarRawFrame θ φ 1).re =
      Real.sin θ * Real.cos φ
    rw [hcross, hs]
    simp only [Complex.mul_re, Complex.mul_im, Complex.add_re, Complex.add_im,
      Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im]
    ring
  · apply Prod.ext
    · change 2 * (star (polarRawFrame θ φ 0) * polarRawFrame θ φ 1).im =
        Real.sin θ * Real.sin φ
      rw [hcross, hs]
      simp only [Complex.mul_re, Complex.mul_im, Complex.add_re, Complex.add_im,
        Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im]
      ring
    · change Complex.normSq (polarRawFrame θ φ 0) - Complex.normSq (polarRawFrame θ φ 1) =
        Real.cos θ
      rw [hn0, hn1, hc]

theorem polarCutFrame_coordinates (θ φ : ℝ) :
    blochSpinorCoordinates (polarCutFrame θ φ) = berryTheta_sphere θ φ := by
  let v : SpinorSphere := ⟨polarRawFrame θ φ, polarRawFrame_norm θ φ⟩
  let w : SpinorSphere := ⟨polarCutFrame θ φ, polarCutFrame_norm θ φ⟩
  have h : blochHopf v = blochHopf w := by
    apply (blochHopf_eq_iff_phase v w).2
    refine ⟨(Circle.exp (-(φ * polarCutWeight θ)) : ℂ), circle_normSq _, ?_⟩
    intro i
    rfl
  have hcoords : blochSpinorCoordinates (polarRawFrame θ φ) =
      blochSpinorCoordinates (polarCutFrame θ φ) := congrArg Subtype.val h
  exact hcoords.symm.trans (polarRawFrame_coordinates θ φ)

theorem polarCutFrame_eigen (θ φ : ℝ) :
    (blochProjector (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1
      (berryTheta_sphere θ φ).2.2).mulVec (polarCutFrame θ φ) = polarCutFrame θ φ := by
  have h := blochSpinor_eigen (polarCutFrame θ φ) (polarCutFrame_norm θ φ)
  rw [polarCutFrame_coordinates θ φ] at h
  exact h

theorem polarCutFrame_smooth :
    ContDiff ℝ ⊤ (fun z : ℝ × ℝ => polarCutFrame z.1 z.2) := by
  have hcircle (f : ℝ × ℝ → ℝ) (hf : ContDiff ℝ ⊤ f) :
      ContDiff ℝ ⊤ (fun z => (Circle.exp (f z) : ℂ)) := by
    have h : ContDiff ℝ ⊤ (fun z => Complex.exp ((f z : ℂ) * Complex.I)) :=
      ((Complex.ofRealCLM.contDiff.comp hf).mul contDiff_const).cexp
    simpa only [Circle.coe_exp] using h
  have hphase : ContDiff ℝ ⊤
      (fun z : ℝ × ℝ => (Circle.exp (-(z.2 * polarCutWeight z.1)) : ℂ)) :=
    hcircle _ (by unfold polarCutWeight; fun_prop)
  have hangle : ContDiff ℝ ⊤ (fun z : ℝ × ℝ => (Circle.exp z.2 : ℂ)) :=
    hcircle _ (by fun_prop)
  have hcos : ContDiff ℝ ⊤ (fun z : ℝ × ℝ => (Real.cos (z.1 / 2) : ℂ)) := by
    have h : ContDiff ℝ ⊤ (fun z : ℝ × ℝ => Real.cos (z.1 / 2)) := by fun_prop
    exact Complex.ofRealCLM.contDiff.comp h
  have hsin : ContDiff ℝ ⊤ (fun z : ℝ × ℝ => (Real.sin (z.1 / 2) : ℂ)) := by
    have h : ContDiff ℝ ⊤ (fun z : ℝ × ℝ => Real.sin (z.1 / 2)) := by fun_prop
    exact Complex.ofRealCLM.contDiff.comp h
  apply contDiff_pi.mpr
  intro i
  fin_cases i
  · exact hphase.mul hcos
  · exact hphase.mul (hangle.mul hsin)

theorem polarCutFrame_north (φ : ℝ) : polarCutFrame 0 φ = ![1, 0] := by
  funext i
  fin_cases i <;> simp [polarCutFrame, polarRawFrame, polarCutWeight]

theorem polarCutFrame_south (φ : ℝ) : polarCutFrame Real.pi φ = ![0, 1] := by
  funext i
  fin_cases i
  · simp [polarCutFrame, polarRawFrame, polarCutWeight]
  · simp only [polarCutFrame, polarRawFrame, polarCutWeight, Real.cos_pi, sub_neg_eq_add,
      show (1 : ℝ) + 1 = 2 by norm_num, div_self (by norm_num : (2 : ℝ) ≠ 0),
      mul_one, Pi.smul_apply, smul_eq_mul, Real.sin_pi_div_two, Complex.ofReal_one, mul_one]
    change (Circle.exp (-φ) : ℂ) * (Circle.exp φ : ℂ) = 1
    have h : Circle.exp (-φ) * Circle.exp φ = 1 := by rw [Circle.exp_neg]; simp
    simpa only [Circle.coe_mul, Circle.coe_one] using congrArg (fun z : Circle => (z : ℂ)) h

theorem polarCutFrame_seam (θ : ℝ) :
    polarCutFrame θ (2 * Real.pi) =
      (Circle.exp (-(2 * Real.pi * polarCutWeight θ)) : ℂ) • polarCutFrame θ 0 := by
  funext i
  fin_cases i <;>
    simp [polarCutFrame, polarRawFrame, Circle.exp_two_pi]

/-- The same seam phase relates every pair of longitudes one turn apart. -/
theorem polarCutFrame_longitude_shift (θ φ : ℝ) :
    polarCutFrame θ (φ + 2 * Real.pi) =
      (Circle.exp (-(2 * Real.pi * polarCutWeight θ)) : ℂ) • polarCutFrame θ φ := by
  have hr : polarRawFrame θ (φ + 2 * Real.pi) = polarRawFrame θ φ := by
    funext i
    fin_cases i <;> simp [polarRawFrame, Circle.exp_add, Circle.exp_two_pi]
  have he : -((φ + 2 * Real.pi) * polarCutWeight θ) =
      -(2 * Real.pi * polarCutWeight θ) + -(φ * polarCutWeight θ) := by ring
  simp only [polarCutFrame, he, Circle.exp_add, Circle.coe_mul, hr, mul_smul]

/-- The phase relating the right and left longitude edges of the cut frame. -/
def polarSeamLoop : Path (1 : unitary ℂ) 1 where
  toFun t := unitaryComplexCircleHomeomorph.symm
    (Circle.exp (-(2 * Real.pi * polarCutWeight (Real.pi * t))))
  source' := by
    apply Subtype.ext
    change (Circle.exp (-(2 * Real.pi * polarCutWeight (Real.pi * 0))) : ℂ) = 1
    simp [polarCutWeight]
  target' := by
    apply Subtype.ext
    change (Circle.exp (-(2 * Real.pi * polarCutWeight (Real.pi * 1))) : ℂ) = 1
    simp [polarCutWeight, Circle.exp_neg]
  continuous_toFun := by
    apply unitaryComplexCircleHomeomorph.symm.continuous.comp
    apply Circle.exp.continuous.comp
    unfold polarCutWeight
    fun_prop

theorem polarCutFrame_seam_loop (t : I) :
    polarCutFrame (Real.pi * t) (2 * Real.pi) =
      ((polarSeamLoop t : unitary ℂ) : ℂ) • polarCutFrame (Real.pi * t) 0 :=
  polarCutFrame_seam _

theorem polarSeamLoop_winding : unitaryComplexLoopWinding polarSeamLoop = -1 := by
  let phase : C(I, ℝ) :=
    ⟨fun t => -(2 * Real.pi * polarCutWeight (Real.pi * t)), by
      unfold polarCutWeight
      fun_prop⟩
  have hphase (t : I) : ((polarSeamLoop t : unitary ℂ) : ℂ) = Circle.exp (phase t) := rfl
  have h := unitaryComplexLoopWinding_eq_phase_change polarSeamLoop phase hphase
  have hp : (2 * Real.pi : ℝ) ≠ 0 := by positivity
  have hreal : (unitaryComplexLoopWinding polarSeamLoop : ℝ) = -1 := by
    simpa [phase, polarCutWeight, hp] using h
  exact_mod_cast hreal

def polarCarrierSeamLoop :
    Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1 :=
  (polarSeamLoop.map (continuous_unitaryMatrixFirstPhase (n := 431))).cast
    (unitaryMatrixFirstPhase_one (n := 431)).symm
    (unitaryMatrixFirstPhase_one (n := 431)).symm

theorem polarCarrierSeamLoop_winding :
    unitaryMatrixDetLoopWinding polarCarrierSeamLoop = -1 := by
  have hdet : unitaryMatrixDetLoop polarCarrierSeamLoop = polarSeamLoop := by
    apply Path.ext
    funext t
    exact unitaryMatrixFirstPhase_det _
  change unitaryComplexLoopWinding (unitaryMatrixDetLoop polarCarrierSeamLoop) = -1
  rw [hdet, polarSeamLoop_winding]

def polarPoint (θ φ : ℝ) : BlochSphere :=
  ⟨berryTheta_sphere θ φ, by
    rw [← polarRawFrame_coordinates θ φ]
    exact blochSpinorCoordinates_sphere _ (polarRawFrame_norm θ φ)⟩

theorem polarPoint_continuous : Continuous (fun z : ℝ × ℝ => polarPoint z.1 z.2) := by
  apply Continuous.subtype_mk
  unfold berryTheta_sphere
  fun_prop

theorem polarPoint_seam (θ : ℝ) : polarPoint θ (2 * Real.pi) = polarPoint θ 0 := by
  apply Subtype.ext
  simp [polarPoint, berryTheta_sphere]

def polarEigenFrame (z : ℝ × ℝ) : EigenTotal :=
  ⟨(polarPoint z.1 z.2, polarCutFrame z.1 z.2), polarCutFrame_eigen z.1 z.2⟩

theorem polarEigenFrame_continuous : Continuous polarEigenFrame := by
  apply Continuous.subtype_mk
  exact polarPoint_continuous.prodMk polarCutFrame_smooth.continuous

/-- The smooth cut eigenframe realized in the constructed Berry line bundle. -/
def polarBundleFrame (z : ℝ × ℝ) : core.TotalSpace :=
  realizationHomeomorph.symm (polarEigenFrame z)

theorem polarBundleFrame_continuous : Continuous polarBundleFrame :=
  realizationHomeomorph.symm.continuous.comp polarEigenFrame_continuous

theorem polarBundleFrame_realizes (z : ℝ × ℝ) :
    (polarBundleFrame z).1 = polarPoint z.1 z.2 ∧
      eigenvector (polarBundleFrame z) = polarCutFrame z.1 z.2 := by
  have h := congrArg Subtype.val (realizationHomeomorph.apply_symm_apply (polarEigenFrame z))
  change ((polarBundleFrame z).1, eigenvector (polarBundleFrame z)) =
    (polarPoint z.1 z.2, polarCutFrame z.1 z.2) at h
  exact ⟨congrArg Prod.fst h, congrArg Prod.snd h⟩

theorem polarBundleFrame_north (φ : ℝ) :
    polarBundleFrame (0, φ) = polarBundleFrame (0, 0) := by
  apply realizationHomeomorph.injective
  apply Subtype.ext
  change ((polarBundleFrame (0, φ)).1, eigenvector (polarBundleFrame (0, φ))) =
    ((polarBundleFrame (0, 0)).1, eigenvector (polarBundleFrame (0, 0)))
  rw [(polarBundleFrame_realizes _).1, (polarBundleFrame_realizes _).1,
    (polarBundleFrame_realizes _).2, (polarBundleFrame_realizes _).2,
    polarCutFrame_north, polarCutFrame_north]
  congr 1
  apply Subtype.ext
  simp [polarPoint, berryTheta_sphere]

theorem polarBundleFrame_south (φ : ℝ) :
    polarBundleFrame (Real.pi, φ) = polarBundleFrame (Real.pi, 0) := by
  apply realizationHomeomorph.injective
  apply Subtype.ext
  change ((polarBundleFrame (Real.pi, φ)).1, eigenvector (polarBundleFrame (Real.pi, φ))) =
    ((polarBundleFrame (Real.pi, 0)).1, eigenvector (polarBundleFrame (Real.pi, 0)))
  rw [(polarBundleFrame_realizes _).1, (polarBundleFrame_realizes _).1,
    (polarBundleFrame_realizes _).2, (polarBundleFrame_realizes _).2,
    polarCutFrame_south, polarCutFrame_south]
  congr 1
  apply Subtype.ext
  simp [polarPoint, berryTheta_sphere]

theorem polarBundleFrame_nonzero (z : ℝ × ℝ) :
    fiberCoordinate (polarBundleFrame z) ≠ 0 := by
  have hn := eigenvector_normSq_sum (polarBundleFrame z).1 (polarBundleFrame z).2
  rw [(polarBundleFrame_realizes z).2, Fin.sum_univ_two, polarCutFrame_norm] at hn
  change 1 = Complex.normSq (fiberCoordinate (polarBundleFrame z)) at hn
  intro hz
  rw [hz] at hn
  simp at hn

theorem polarBundleFrame_seam (θ : ℝ) :
    (polarBundleFrame (θ, 2 * Real.pi)).1 = (polarBundleFrame (θ, 0)).1 ∧
      fiberCoordinate (polarBundleFrame (θ, 2 * Real.pi)) =
        (Circle.exp (-(2 * Real.pi * polarCutWeight θ)) : ℂ) *
          fiberCoordinate (polarBundleFrame (θ, 0)) := by
  let R := polarBundleFrame (θ, 2 * Real.pi)
  let L := polarBundleFrame (θ, 0)
  let c : ℂ := Circle.exp (-(2 * Real.pi * polarCutWeight θ))
  have hbase : R.1 = L.1 := by
    change (polarBundleFrame (θ, 2 * Real.pi)).1 = (polarBundleFrame (θ, 0)).1
    rw [(polarBundleFrame_realizes _).1, (polarBundleFrame_realizes _).1, polarPoint_seam]
  have heigen : eigenvector R = c • eigenvector L := by
    change eigenvector (polarBundleFrame (θ, 2 * Real.pi)) =
      c • eigenvector (polarBundleFrame (θ, 0))
    rw [(polarBundleFrame_realizes _).2, (polarBundleFrame_realizes _).2]
    exact polarCutFrame_seam θ
  constructor
  · exact hbase
  · change fiberCoordinate R = c * fiberCoordinate L
    apply fiber_injective R.1
    change eigenvector R = eigenvector ⟨R.1, c * fiberCoordinate L⟩
    rw [heigen]
    have hl : eigenvector L = eigenvector ⟨R.1, fiberCoordinate L⟩ := by
      change eigenvector ⟨L.1, fiberCoordinate L⟩ = _
      rw [hbase]
    rw [hl]
    have hm := congrArg Subtype.val ((fiberRealization R.1).map_smul c (fiberCoordinate L))
    exact hm.symm

/-- Changing from the left frame to the right frame uses the inverse phase
on fiber coordinates. -/
def polarCoordinateSeamLoop : Path (1 : unitary ℂ) 1 where
  toFun t := unitaryComplexCircleHomeomorph.symm
    (Circle.exp (2 * Real.pi * polarCutWeight (Real.pi * t)))
  source' := by
    apply Subtype.ext
    change (Circle.exp (2 * Real.pi * polarCutWeight (Real.pi * 0)) : ℂ) = 1
    simp [polarCutWeight]
  target' := by
    apply Subtype.ext
    change (Circle.exp (2 * Real.pi * polarCutWeight (Real.pi * 1)) : ℂ) = 1
    simp [polarCutWeight, Circle.exp_two_pi]
  continuous_toFun := by
    apply unitaryComplexCircleHomeomorph.symm.continuous.comp
    apply Circle.exp.continuous.comp
    unfold polarCutWeight
    fun_prop

theorem polarCoordinateSeamLoop_inverse (t : I) :
    polarCoordinateSeamLoop t = (polarSeamLoop t)⁻¹ := by
  have h : (polarSeamLoop t) * polarCoordinateSeamLoop t = 1 := by
    apply Subtype.ext
    change (Circle.exp (-(2 * Real.pi * polarCutWeight (Real.pi * t))) : ℂ) *
      (Circle.exp (2 * Real.pi * polarCutWeight (Real.pi * t)) : ℂ) = 1
    have hc : Circle.exp (-(2 * Real.pi * polarCutWeight (Real.pi * t))) *
        Circle.exp (2 * Real.pi * polarCutWeight (Real.pi * t)) = 1 := by
      rw [Circle.exp_neg]
      simp
    simpa only [Circle.coe_mul, Circle.coe_one] using
      congrArg (fun z : Circle => (z : ℂ)) hc
  calc
    polarCoordinateSeamLoop t =
        (polarSeamLoop t)⁻¹ * (polarSeamLoop t * polarCoordinateSeamLoop t) := by simp
    _ = (polarSeamLoop t)⁻¹ := by rw [h, mul_one]

theorem polarCoordinateSeamLoop_winding :
    unitaryComplexLoopWinding polarCoordinateSeamLoop = 1 := by
  let phase : C(I, ℝ) :=
    ⟨fun t => 2 * Real.pi * polarCutWeight (Real.pi * t), by
      unfold polarCutWeight
      fun_prop⟩
  have hphase (t : I) :
      ((polarCoordinateSeamLoop t : unitary ℂ) : ℂ) = Circle.exp (phase t) := rfl
  have h := unitaryComplexLoopWinding_eq_phase_change polarCoordinateSeamLoop phase hphase
  have hp : (2 * Real.pi : ℝ) ≠ 0 := by positivity
  have hreal : (unitaryComplexLoopWinding polarCoordinateSeamLoop : ℝ) = 1 := by
    simpa [phase, polarCutWeight, hp] using h
  exact_mod_cast hreal

/-- Equal vectors written in the two cut frames have coordinates related by
the inverse frame phase. -/
theorem polarBundleFrame_coordinate_seam (t : I) (a b : ℂ)
    (h : a * fiberCoordinate (polarBundleFrame (Real.pi * t, 0)) =
      b * fiberCoordinate (polarBundleFrame (Real.pi * t, 2 * Real.pi))) :
    b = ((polarCoordinateSeamLoop t : unitary ℂ) : ℂ) * a := by
  have hn := polarBundleFrame_nonzero (Real.pi * t, 0)
  have hs := (polarBundleFrame_seam (Real.pi * t)).2
  change fiberCoordinate (polarBundleFrame (Real.pi * t, 2 * Real.pi)) =
    ((polarSeamLoop t : unitary ℂ) : ℂ) *
      fiberCoordinate (polarBundleFrame (Real.pi * t, 0)) at hs
  have hc : a = b * ((polarSeamLoop t : unitary ℂ) : ℂ) := by
    apply mul_right_cancel₀ hn
    rw [hs] at h
    simpa only [mul_assoc] using h
  have hunit : ((polarCoordinateSeamLoop t : unitary ℂ) : ℂ) *
      ((polarSeamLoop t : unitary ℂ) : ℂ) = 1 := by
    have hg : polarCoordinateSeamLoop t * polarSeamLoop t = 1 := by
      rw [polarCoordinateSeamLoop_inverse]
      simp
    exact congrArg (fun z : unitary ℂ => (z : ℂ)) hg
  calc
    b = b * 1 := by simp
    _ = b * (((polarCoordinateSeamLoop t : unitary ℂ) : ℂ) *
        ((polarSeamLoop t : unitary ℂ) : ℂ)) := by rw [hunit]
    _ = ((polarCoordinateSeamLoop t : unitary ℂ) : ℂ) *
        (b * ((polarSeamLoop t : unitary ℂ) : ℂ)) := by ring
    _ = ((polarCoordinateSeamLoop t : unitary ℂ) : ℂ) * a := by rw [hc]

def polarCarrierCoordinateSeamLoop :
    Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1 :=
  (polarCoordinateSeamLoop.map (continuous_unitaryMatrixFirstPhase (n := 431))).cast
    (unitaryMatrixFirstPhase_one (n := 431)).symm
    (unitaryMatrixFirstPhase_one (n := 431)).symm

/-- The actual line-frame seam and the 431 unchanged coordinates give the
rank-432 coordinate-change matrix. -/
theorem polarCarrier_coordinate_seam (t : I) (a b : Fin 432 → ℂ)
    (hline : a 0 * fiberCoordinate (polarBundleFrame (Real.pi * t, 0)) =
      b 0 * fiberCoordinate (polarBundleFrame (Real.pi * t, 2 * Real.pi)))
    (htrivial : ∀ i, i ≠ 0 → b i = a i) :
    b = (polarCarrierCoordinateSeamLoop t : Matrix (Fin 432) (Fin 432) ℂ).mulVec a := by
  funext i
  change b i = (Matrix.diagonal (fun j : Fin 432 =>
    if j = 0 then ((polarCoordinateSeamLoop t : unitary ℂ) : ℂ) else 1)).mulVec a i
  rw [Matrix.mulVec_diagonal]
  by_cases hi : i = 0
  · subst i
    simpa using polarBundleFrame_coordinate_seam t (a 0) (b 0) hline
  · simpa [hi] using htrivial i hi

theorem polarCarrierCoordinateSeamLoop_winding :
    unitaryMatrixDetLoopWinding polarCarrierCoordinateSeamLoop = 1 := by
  have hdet : unitaryMatrixDetLoop polarCarrierCoordinateSeamLoop =
      polarCoordinateSeamLoop := by
    apply Path.ext
    funext t
    exact unitaryMatrixFirstPhase_det _
  change unitaryComplexLoopWinding (unitaryMatrixDetLoop polarCarrierCoordinateSeamLoop) = 1
  rw [hdet, polarCoordinateSeamLoop_winding]

/-- If the transport square obeys the cut-frame coordinate change, its
normalized endpoint loop has winding one. -/
theorem polarCarrier_transport_winding
    (f : C(I × I, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hstart : ∀ t, f (0, t) = 1)
    (hend : ∀ t, γ t = (f (1, 0))⁻¹ * f (1, t))
    (hseam : ∀ t, f (t, 1) = polarCarrierCoordinateSeamLoop t * f (t, 0)) :
    unitaryMatrixDetLoopWinding γ = 1 := by
  have hw := unitaryMatrixDetLoopWinding_eq_of_seam_family
    f γ polarCarrierCoordinateSeamLoop hstart hend (by
      intro t
      rw [hseam]
      simp)
  rw [polarCarrierCoordinateSeamLoop_winding] at hw
  exact hw

theorem polarCarrier_transport_nontrivial_det
    (f : C(I × I, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hstart : ∀ t, f (0, t) = 1)
    (hend : ∀ t, γ t = (f (1, 0))⁻¹ * f (1, t))
    (hseam : ∀ t, f (t, 1) = polarCarrierCoordinateSeamLoop t * f (t, 0)) :
    ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)) := by
  apply unitaryMatrixLoop_nontrivial_det_of_winding γ
  rw [polarCarrier_transport_winding f γ hstart hend hseam]
  norm_num

/-- The actual seam closes the endpoint path, so no loop has to be supplied
separately for a compatible transport square. -/
theorem polarCarrier_transport_loop_of_square
    (f : C(I × I, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (hstart : ∀ t, f (0, t) = 1)
    (hseam : ∀ t, f (t, 1) = polarCarrierCoordinateSeamLoop t * f (t, 0)) :
    ∃ γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1,
      (∀ t, γ t = (f (1, 0))⁻¹ * f (1, t)) ∧
      unitaryMatrixDetLoopWinding γ = 1 := by
  let endpoint : Path (f (1, 0)) (f (1, 0)) := {
    toFun := fun t => f (1, t)
    source' := rfl
    target' := by
      have h := hseam 1
      simpa [polarCarrierCoordinateSeamLoop.target] using h
    continuous_toFun := by fun_prop }
  let γ := basedLoop_normalizeLeft endpoint
  have hend : ∀ t, γ t = (f (1, 0))⁻¹ * f (1, t) := by
    intro t
    rfl
  exact ⟨γ, hend, polarCarrier_transport_winding f γ hstart hend hseam⟩

section AngularTransport
open scoped Matrix.Norms.Frobenius

local instance (n : ℕ) : TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

def polarCarrierCoordinateGauge (θ : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  1 + ((Circle.exp (2 * Real.pi * polarCutWeight θ) : ℂ) - 1) •
    Matrix.single 0 0 1

theorem polarCarrierCoordinateGauge_eq (θ : ℝ) :
    polarCarrierCoordinateGauge θ =
      (unitaryMatrixFirstPhase (n := 431)
        (unitaryComplexCircleHomeomorph.symm
          (Circle.exp (2 * Real.pi * polarCutWeight θ))) :
        Matrix (Fin 432) (Fin 432) ℂ) := by
  ext i j
  simp only [polarCarrierCoordinateGauge, unitaryMatrixFirstPhase, Matrix.add_apply,
    Matrix.smul_apply, smul_eq_mul, Matrix.single_apply, Matrix.one_apply,
    Matrix.diagonal_apply]
  have hcoe : ((unitaryComplexCircleHomeomorph.symm
      (Circle.exp (2 * Real.pi * polarCutWeight θ)) : unitary ℂ) : ℂ) =
      (Circle.exp (2 * Real.pi * polarCutWeight θ) : ℂ) := rfl
  rw [hcoe]
  by_cases hi : i = 0 <;> by_cases hj : j = 0 <;>
    simp [hi, hj, Ne.symm]

theorem polarCarrierCoordinateGauge_loop (t : I) :
    (polarCarrierCoordinateSeamLoop t : Matrix (Fin 432) (Fin 432) ℂ) =
      polarCarrierCoordinateGauge (Real.pi * t) := by
  exact (polarCarrierCoordinateGauge_eq _).symm

theorem polarCarrierCoordinateGauge_unitary (θ : ℝ) :
    polarCarrierCoordinateGauge θ * (polarCarrierCoordinateGauge θ)ᴴ = 1 := by
  rw [polarCarrierCoordinateGauge_eq]
  exact (Unitary.mem_iff.mp (unitaryMatrixFirstPhase (n := 431)
    (unitaryComplexCircleHomeomorph.symm
      (Circle.exp (2 * Real.pi * polarCutWeight θ)))).property).2

def polarCarrierCoordinateGaugeDeriv (θ : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  (Complex.exp (((2 * Real.pi * polarCutWeight θ : ℝ) : ℂ) * Complex.I) *
    (((2 * Real.pi * (Real.sin θ / 2) : ℝ) : ℂ) * Complex.I)) •
      Matrix.single 0 0 1

theorem polarCarrierCoordinateGauge_deriv (θ : ℝ) :
    HasDerivAt polarCarrierCoordinateGauge (polarCarrierCoordinateGaugeDeriv θ) θ := by
  have hw : HasDerivAt polarCutWeight (Real.sin θ / 2) θ := by
    unfold polarCutWeight
    convert ((hasDerivAt_const θ (1 : ℝ)).sub (Real.hasDerivAt_cos θ)).div_const 2 using 1
    ring
  have hp := hw.const_mul (2 * Real.pi)
  have hc := Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt θ hp
  have he := (hc.mul_const Complex.I).cexp
  have hg := (he.sub_const 1).smul_const
    (Matrix.single (0 : Fin 432) (0 : Fin 432) (1 : ℂ))
  convert (hasDerivAt_const θ (1 : Matrix (Fin 432) (Fin 432) ℂ)).add hg using 1
  · funext x
    simp only [polarCarrierCoordinateGauge, Circle.coe_exp, Pi.add_apply, Function.comp_apply]
    rfl
  · simp only [polarCarrierCoordinateGaugeDeriv, zero_add, Function.comp_apply]
    rfl

/-- On the polar interval, a unitary seam gauge satisfying the connection
change equation also relates the two meridian transports. -/
theorem polar_transport_seam_of_gauge {n : ℕ}
    (p r g a b dg : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hp : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, HasDerivAt p (-(a θ * p θ)) θ)
    (hr : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, HasDerivAt r (-(b θ * r θ)) θ)
    (hb : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, (b θ)ᴴ = -b θ)
    (hg : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivWithinAt g (dg θ) (Set.Icc (0 : ℝ) Real.pi) θ)
    (hunit : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, g θ * (g θ)ᴴ = 1)
    (hchange : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      b θ = g θ * a θ * (g θ)ᴴ - dg θ * (g θ)ᴴ)
    (hpstart : p 0 = 1) (hrstart : r 0 = 1) (hgstart : g 0 = 1) :
    ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, r θ = g θ * p θ := by
  have hgd (θ : ℝ) (hθ : θ ∈ Set.Icc (0 : ℝ) Real.pi) :
      HasDerivWithinAt g (g θ * a θ - b θ * g θ) (Set.Icc (0 : ℝ) Real.pi) θ := by
    have heq : g θ * a θ - b θ * g θ = dg θ := by
      rw [hchange θ hθ]
      have hu : (g θ)ᴴ * g θ = 1 := mul_eq_one_comm.mp (hunit θ hθ)
      simp only [sub_mul, mul_assoc, hu, mul_one]
      abel
    rw [heq]
    exact hg θ hθ
  intro θ hθ
  have hsub : Set.Icc (0 : ℝ) θ ⊆ Set.Icc (0 : ℝ) Real.pi :=
    Set.Icc_subset_Icc le_rfl hθ.2
  apply berryLocal_transport_unique_within r (fun x => g x * p x) b hθ.1
  · intro x hx
    exact (hr x (hsub hx)).hasDerivWithinAt
  · intro x hx
    have h := ((hgd x (hsub hx)).mono hsub).mul (hp x (hsub hx)).hasDerivWithinAt
    convert h using 1
    noncomm_ring
  · intro x hx
    exact hb x (hsub hx)
  · simp [hpstart, hrstart, hgstart]
  · simp [hrstart]
  · exact berryTheta_transport_unitary r b hr hb hrstart θ hθ

/-- Compatible angular connection coefficients imply the actual carrier seam
relation and hence winding one for the normalized endpoint loop. -/
theorem polarCarrier_winding_of_angular_gauge
    (f : C(I × I, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (p r g a b dg : ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hstart : ∀ t, f (0, t) = 1)
    (hend : ∀ t, γ t = (f (1, 0))⁻¹ * f (1, t))
    (hleft : ∀ t, (f (t, 0) : Matrix (Fin 432) (Fin 432) ℂ) = p (Real.pi * t))
    (hright : ∀ t, (f (t, 1) : Matrix (Fin 432) (Fin 432) ℂ) = r (Real.pi * t))
    (hseam : ∀ t, (polarCarrierCoordinateSeamLoop t :
      Matrix (Fin 432) (Fin 432) ℂ) = g (Real.pi * t))
    (hp : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, HasDerivAt p (-(a θ * p θ)) θ)
    (hr : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, HasDerivAt r (-(b θ * r θ)) θ)
    (hb : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, (b θ)ᴴ = -b θ)
    (hg : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivWithinAt g (dg θ) (Set.Icc (0 : ℝ) Real.pi) θ)
    (hunit : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, g θ * (g θ)ᴴ = 1)
    (hchange : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      b θ = g θ * a θ * (g θ)ᴴ - dg θ * (g θ)ᴴ)
    (hpstart : p 0 = 1) (hrstart : r 0 = 1) :
    unitaryMatrixDetLoopWinding γ = 1 := by
  have hgstart : g 0 = 1 := by
    have h := hseam 0
    simpa [polarCarrierCoordinateSeamLoop.source] using h.symm
  have htr := polar_transport_seam_of_gauge p r g a b dg
    hp hr hb hg hunit hchange hpstart hrstart hgstart
  apply polarCarrier_transport_winding f γ hstart hend
  intro t
  have ht : Real.pi * (t : ℝ) ∈ Set.Icc (0 : ℝ) Real.pi := by
    constructor
    · exact mul_nonneg Real.pi_pos.le t.property.1
    · simpa using mul_le_mul_of_nonneg_left t.property.2 Real.pi_pos.le
  apply Subtype.ext
  change (f (t, 1) : Matrix (Fin 432) (Fin 432) ℂ) =
    (polarCarrierCoordinateSeamLoop t : Matrix (Fin 432) (Fin 432) ℂ) *
      (f (t, 0) : Matrix (Fin 432) (Fin 432) ℂ)
  rw [hright, hleft, hseam, htr _ ht]

/-- The explicit Berry seam supplies all gauge regularity and winding data;
only the angular connection change equation and transport data remain. -/
theorem polarCarrier_winding_of_angular_connection
    (f : C(I × I, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (p r a b : ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hstart : ∀ t, f (0, t) = 1)
    (hend : ∀ t, γ t = (f (1, 0))⁻¹ * f (1, t))
    (hleft : ∀ t, (f (t, 0) : Matrix (Fin 432) (Fin 432) ℂ) = p (Real.pi * t))
    (hright : ∀ t, (f (t, 1) : Matrix (Fin 432) (Fin 432) ℂ) = r (Real.pi * t))
    (hp : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, HasDerivAt p (-(a θ * p θ)) θ)
    (hr : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, HasDerivAt r (-(b θ * r θ)) θ)
    (hb : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, (b θ)ᴴ = -b θ)
    (hchange : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      b θ = polarCarrierCoordinateGauge θ * a θ * (polarCarrierCoordinateGauge θ)ᴴ -
        polarCarrierCoordinateGaugeDeriv θ * (polarCarrierCoordinateGauge θ)ᴴ)
    (hpstart : p 0 = 1) (hrstart : r 0 = 1) :
    unitaryMatrixDetLoopWinding γ = 1 := by
  exact polarCarrier_winding_of_angular_gauge f γ p r polarCarrierCoordinateGauge a b
    polarCarrierCoordinateGaugeDeriv hstart hend hleft hright polarCarrierCoordinateGauge_loop
    hp hr hb (fun θ _ => (polarCarrierCoordinateGauge_deriv θ).hasDerivWithinAt)
    (fun θ _ => polarCarrierCoordinateGauge_unitary θ) hchange hpstart hrstart

/-- The explicit Berry seam supplies the determinant winding and closes the
holonomy loop in the strict central energy bound for regular angular data. -/
theorem polarCarrier_central_energy_strict_from_gauge
    (p a b da db F : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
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
      b φ 0 = 0 ∧ b φ Real.pi = 0)
    (hchange : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      a (2 * Real.pi) θ =
        polarCarrierCoordinateGauge θ * a 0 θ * (polarCarrierCoordinateGauge θ)ᴴ -
          polarCarrierCoordinateGaugeDeriv θ * (polarCarrierCoordinateGauge θ)ᴴ) :
    Real.pi + Real.pi * (431 / 432) <
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖F φ θ‖ ^ 2 := by
  have h0 : (0 : ℝ) ∈ Set.Icc l r := by constructor <;> linarith [Real.pi_pos]
  have hL : 2 * Real.pi ∈ Set.Icc l r := by constructor <;> linarith [Real.pi_pos]
  have hunit (φ : ℝ) (hφ : φ ∈ Set.Icc l r) :=
    berryTheta_transport_unitary (p φ) (a φ) (hp φ hφ) (hskew φ hφ) (hpstart φ hφ)
  have hpcont := berryMatrix_transport_family_continuous p a (Set.Icc l r)
    Real.pi_pos.le isCompact_Icc ha hpstart hp hskew hunit
  let param : I × I → ℝ × ℝ := fun z => ((2 * Real.pi) * z.2, Real.pi * z.1)
  have hparam : Continuous param := by fun_prop
  have hmem (z : I × I) : param z ∈ Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi := by
    have hφ0 : 0 ≤ (2 * Real.pi) * (z.2 : ℝ) :=
      mul_nonneg (by positivity) z.2.property.1
    have hφ1 : (2 * Real.pi) * (z.2 : ℝ) ≤ 2 * Real.pi := by
      simpa using mul_le_mul_of_nonneg_left z.2.property.2 (by positivity : 0 ≤ 2 * Real.pi)
    have hθ0 : 0 ≤ Real.pi * (z.1 : ℝ) := mul_nonneg Real.pi_pos.le z.1.property.1
    have hθ1 : Real.pi * (z.1 : ℝ) ≤ Real.pi := by
      simpa using mul_le_mul_of_nonneg_left z.1.property.2 Real.pi_pos.le
    exact ⟨⟨by linarith, by linarith⟩, ⟨hθ0, hθ1⟩⟩
  have hu (z : I × I) : p (param z).1 (param z).2 ∈
      unitary (Matrix (Fin 432) (Fin 432) ℂ) := by
    have h := hunit _ (hmem z).1 _ (hmem z).2
    exact Unitary.mem_iff.mpr ⟨mul_eq_one_comm.mp h, h⟩
  let f : C(I × I, unitary (Matrix (Fin 432) (Fin 432) ℂ)) :=
    ⟨fun z => ⟨p (param z).1 (param z).2, hu z⟩, by
      apply Continuous.subtype_mk
      exact hpcont.comp_continuous hparam hmem⟩
  have hfstart (t : I) : f (0, t) = 1 := by
    apply Subtype.ext
    change p ((2 * Real.pi) * t) (Real.pi * 0) = 1
    simpa using hpstart _ (hmem (0, t)).1
  have hgstart : polarCarrierCoordinateGauge 0 = 1 := by
    simp [polarCarrierCoordinateGauge, polarCutWeight]
  have htr := polar_transport_seam_of_gauge (p 0) (p (2 * Real.pi))
    polarCarrierCoordinateGauge (a 0) (a (2 * Real.pi)) polarCarrierCoordinateGaugeDeriv
    (hp 0 h0) (hp _ hL) (hskew _ hL)
    (fun θ _ => (polarCarrierCoordinateGauge_deriv θ).hasDerivWithinAt)
    (fun θ _ => polarCarrierCoordinateGauge_unitary θ) hchange
    (hpstart 0 h0) (hpstart _ hL) hgstart
  have hfseam (t : I) : f (t, 1) = polarCarrierCoordinateSeamLoop t * f (t, 0) := by
    have ht := (hmem (t, 0)).2
    apply Subtype.ext
    change p ((2 * Real.pi) * 1) (Real.pi * t) =
      (polarCarrierCoordinateSeamLoop t : Matrix (Fin 432) (Fin 432) ℂ) *
        p ((2 * Real.pi) * 0) (Real.pi * t)
    simp only [mul_one, mul_zero]
    rw [polarCarrierCoordinateGauge_loop, htr _ ht]
  obtain ⟨γ, hend, hwind⟩ := polarCarrier_transport_loop_of_square f hfstart hfseam
  have hdet := unitaryMatrixLoop_nontrivial_det_of_winding γ (by rw [hwind]; norm_num)
  have hpath (t : I) : (p 0 Real.pi)ᴴ * p ((2 * Real.pi) * t) Real.pi =
      (γ t : Matrix (Fin 432) (Fin 432) ℂ) := by
    have h := congrArg (fun x : unitary (Matrix (Fin 432) (Fin 432) ℂ) =>
      (x : Matrix (Fin 432) (Fin 432) ℂ)) (hend t)
    change (γ t : Matrix (Fin 432) (Fin 432) ℂ) =
      (p ((2 * Real.pi) * 0) (Real.pi * 1))ᴴ *
        p ((2 * Real.pi) * t) (Real.pi * 1) at h
    simpa using h.symm
  exact berryTheta_central_energy_strict_from_regular_transport γ hdet p a b da db F
    hl hr hpath hmid hF ha hdb haderiv hpstart hp hskew hb hcurv hpoles

/-- Regular compatible angular coefficients construct their own transport;
the central midpoint then forces the strict bound without a supplied loop or
winding hypothesis. -/
theorem polarCarrier_central_energy_strict_from_compatible_coefficients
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
      b φ 0 = 0 ∧ b φ Real.pi = 0)
    (hchange : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      a (2 * Real.pi) θ =
        polarCarrierCoordinateGauge θ * a 0 θ * (polarCarrierCoordinateGauge θ)ᴴ -
          polarCarrierCoordinateGaugeDeriv θ * (polarCarrierCoordinateGauge θ)ᴴ) :
    ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2)
        (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi) ∧
      (∀ φ ∈ Set.Icc l r, p φ 0 = 1 ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
          HasDerivAt (p φ) (-(a φ θ * p φ θ)) θ) ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1)) ∧
      ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
          Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
        Real.pi + Real.pi * (431 / 432) <
          ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
            Real.sin θ * ‖F φ θ‖ ^ 2) := by
  obtain ⟨p, hpcont, hp⟩ :=
    berryMatrix_transport_continuous_family_exists a (Set.Icc l r) Real.pi_pos.le
      isCompact_Icc ha hskew
  refine ⟨p, hpcont, hp, ?_⟩
  intro hmid
  exact polarCarrier_central_energy_strict_from_gauge p a b da db F hl hr hmid hF ha hdb
    haderiv (fun φ hφ => (hp φ hφ).1) (fun φ hφ => (hp φ hφ).2.1)
    hskew hb hcurv hpoles hchange

end AngularTransport

end CHO.BerryBundle
