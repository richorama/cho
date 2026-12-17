module

public import CHO.BerryChartCurvature
public import CHO.BerrySlice
public import CHO.BerryCartesianFrames

@[expose] public section

noncomputable section
open scoped Interval Matrix

namespace CHO

namespace Albert

/-- Interchange the first two matrix coordinates in the Albert model. -/
def berryHalfTurn (a : Albert) : Albert :=
  ⟨a.d2, a.d1, a.d3, Octonion.conj a.z2, Octonion.conj a.z1, Octonion.conj a.z3⟩

theorem berryHalfTurn_involution (a : Albert) :
    berryHalfTurn (berryHalfTurn a) = a := by
  ext <;> simp [berryHalfTurn, Octonion.conj]

theorem berryHalfTurn_add (a b : Albert) :
    berryHalfTurn (add a b) = add (berryHalfTurn a) (berryHalfTurn b) := by
  ext <;> simp [berryHalfTurn, add, Octonion.conj, Octonion.add, add_comm]

theorem berryHalfTurn_scale (r : ℝ) (a : Albert) :
    berryHalfTurn (scale r a) = scale r (berryHalfTurn a) := by
  ext <;> simp [berryHalfTurn, scale, Octonion.conj, Octonion.scale]

theorem berryHalfTurn_one : berryHalfTurn one = one := by
  ext <;> simp [berryHalfTurn, one, Octonion.conj, Octonion.zero]

set_option maxHeartbeats 1600000 in
theorem berryHalfTurn_jordan (a b : Albert) :
    berryHalfTurn (jordan a b) = jordan (berryHalfTurn a) (berryHalfTurn b) := by
  ext <;>
    dsimp [berryHalfTurn, jordan, Octonion.conj, Octonion.scale, Octonion.add,
      Octonion.mul, Octonion.inner] <;> ring

theorem berryHalfTurn_trace (a : Albert) :
    trace (berryHalfTurn a) = trace a := by
  simp [berryHalfTurn, trace, add_comm, add_left_comm]

theorem berryHalfTurn_transitionProjector (x y z : ℝ) :
    berryHalfTurn (transitionProjector x y z 0) =
      transitionProjector x (-y) (-z) 0 := by
  ext <;> simp [berryHalfTurn, transitionProjector, Octonion.conj, Octonion.zero] <;> ring

end Albert

/-- The half-turn `(x,y,z) ↦ (x,-y,-z)` preserves the oriented sphere area. -/
theorem berryHalfTurn_tangentArea (x y z vx vy vz wx wy wz : ℝ) :
    BerryBundle.tangentArea x (-y) (-z) vx (-vy) (-vz) wx (-wy) (-wz) =
      BerryBundle.tangentArea x y z vx vy vz wx wy wz := by
  simp only [BerryBundle.tangentArea]
  ring

theorem berryHalfTurn_centralShift_oneForm (c x y dx dy : ℝ) :
    c * berryAzimuth x (-y) dx (-dy) / 2 =
      -(c * berryAzimuth x y dx dy / 2) := by
  simp only [berryAzimuth]
  ring

/-- The same half-turn is lifted by a fixed unitary on the Bloch carrier. -/
def berryHalfTurnSpin : Matrix (Fin 2) (Fin 2) ℂ :=
  ![![0, 1], ![1, 0] ]

theorem berryHalfTurnSpin_unitary :
    berryHalfTurnSpin * berryHalfTurnSpinᴴ = 1 := by
  apply Matrix.ext
  intro i j
  simp only [Matrix.mul_apply, Fin.sum_univ_succ, Matrix.conjTranspose_apply]
  fin_cases i <;> fin_cases j <;>
    norm_num [berryHalfTurnSpin, Matrix.one_apply]

theorem berryHalfTurnSpin_intertwines (x y z : ℝ) :
    blochProjector x (-y) (-z) * berryHalfTurnSpin =
      berryHalfTurnSpin * blochProjector x y z := by
  apply Matrix.ext
  intro i j
  simp only [Matrix.mul_apply]
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;>
    norm_num [berryHalfTurnSpin, blochProjector, Fin.sum_univ_succ,
      Complex.div_re, Complex.div_im] <;> ring

def berryHalfTurnCarrierSpin :
    Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  Matrix.fromBlocks berryHalfTurnSpin 0 0 1

theorem berryHalfTurnCarrierSpin_unitary :
    berryHalfTurnCarrierSpin * berryHalfTurnCarrierSpinᴴ = 1 := by
  simp [berryHalfTurnCarrierSpin, Matrix.fromBlocks_conjTranspose, Matrix.fromBlocks_multiply,
    berryHalfTurnSpin_unitary, Matrix.fromBlocks_one]

/-- The unitary lift maps each Berry-plus-trivial carrier fiber to the fiber
over the rotated point. -/
theorem berryHalfTurnCarrierSpin_intertwines (x y z : ℝ) :
    berryCartesianCarrierProjector (x, -y, -z) * berryHalfTurnCarrierSpin =
      berryHalfTurnCarrierSpin * berryCartesianCarrierProjector (x, y, z) := by
  simp [berryCartesianCarrierProjector, berryHalfTurnCarrierSpin, Matrix.fromBlocks_multiply,
    berryHalfTurnSpin_intertwines]

/-- An even latitude density has equal integrals on the two hemispheres. -/
theorem berryHalfTurn_equal_hemisphere_integrals (f : ℝ → ℝ)
    (heven : ∀ u, f (-u) = f u) :
    (∫ u in (-1 : ℝ)..0, f u) = ∫ u in (0 : ℝ)..1, f u := by
  have h := intervalIntegral.integral_comp_neg (f := f) (a := 0) (b := 1)
  simpa only [heven, neg_zero] using h.symm

/-- For an even continuous determinant-curvature profile of normalized total
flux one, the northern hemisphere carries half the total flux. -/
theorem berryHalfTurn_hemisphere_integral (f : ℝ → ℝ) (hf : Continuous f)
    (heven : ∀ u, f (-u) = f u)
    (hflux : (∫ u in (-1 : ℝ)..1, f u) = 1) :
    (∫ u in (0 : ℝ)..1, f u) = 1 / 2 := by
  have heq := berryHalfTurn_equal_hemisphere_integrals f heven
  have hadd := intervalIntegral.integral_add_adjacent_intervals
    (hf.intervalIntegrable (μ := MeasureTheory.volume) (-1) 0)
    (hf.intervalIntegrable (μ := MeasureTheory.volume) 0 1)
  rw [hflux] at hadd
  linarith

/-- Conditional determinant holonomy consequence for an axisymmetric
determinant profile, assuming its boundary holonomy is the flux exponential. -/
theorem berryHalfTurn_determinant_holonomy (f : ℝ → ℝ) (hf : Continuous f)
    (heven : ∀ u, f (-u) = f u)
    (hflux : (∫ u in (-1 : ℝ)..1, f u) = 1)
    (hol : ℂ)
    (hhol : hol = Complex.exp
      (((2 * Real.pi * (∫ u in (0 : ℝ)..1, f u) : ℝ) : ℂ) * Complex.I)) :
    hol = -1 := by
  rw [hhol, berryHalfTurn_hemisphere_integral f hf heven hflux]
  have harg : ((2 * Real.pi * (1 / 2 : ℝ) : ℝ) : ℂ) * Complex.I =
      (Real.pi : ℂ) * Complex.I := by norm_num; ring
  rw [harg, Complex.exp_pi_mul_I]

/-- The common central one-form contributes `c z` to each diagonal curvature
coefficient relative to oriented sphere area. -/
theorem berryCentralShift_curvature (c x y z vx vy vz wx wy wz : ℝ)
    (hs : x ^ 2 + y ^ 2 + z ^ 2 = 1)
    (hv : x * vx + y * vy + z * vz = 0)
    (hw : x * wx + y * wy + z * wz = 0) :
    c / 2 * (vx * wy - vy * wx) - c / 2 * (wx * vy - wy * vx) =
      c * z * BerryBundle.tangentArea x y z vx vy vz wx wy wz := by
  have h := BerryBundle.tangent_dxy x y z vx vy vz wx wy wz hs hv hw
  linear_combination c * h

def berryCentralShiftTraceProfile (c u : ℝ) : ℝ :=
  1 / 2 + 432 * c * u

theorem berryCentralShiftTraceProfile_eq (w : Fin 432 → ℝ)
    (hw : ∑ i, w i = 1) (c u : ℝ) :
    (∑ i, (berryCurvatureProfile w i u + c * u)) =
      berryCentralShiftTraceProfile c u := by
  simp only [berryCurvatureProfile, Finset.sum_add_distrib, ← Finset.sum_div,
    Finset.sum_sub_distrib, ← Finset.sum_mul, berrySparseWeight_sum, hw]
  simp [berryCentralShiftTraceProfile]

/-- In the previously constructed fixed-clutching family, half-turn symmetry
of the determinant curvature is equivalent to removing the central shift. -/
theorem berryCentralShiftTraceProfile_even_iff (c : ℝ) :
    (∀ u, berryCentralShiftTraceProfile c (-u) = berryCentralShiftTraceProfile c u) ↔
      c = 0 := by
  constructor
  · intro h
    have h1 := h 1
    simp only [berryCentralShiftTraceProfile] at h1
    linarith
  · rintro rfl u
    simp [berryCentralShiftTraceProfile]

theorem berryCentralShiftTraceProfile_flux (c : ℝ) :
    (∫ u in (-1 : ℝ)..1, berryCentralShiftTraceProfile c u) = 1 := by
  unfold berryCentralShiftTraceProfile
  rw [intervalIntegral.integral_add (f := fun _ : ℝ => (1 / 2 : ℝ))
    (g := fun u : ℝ => 432 * c * u)
    ((continuous_const : Continuous (fun _ : ℝ => (1 / 2 : ℝ))).intervalIntegrable _ _)
    (((continuous_const : Continuous (fun _ : ℝ => 432 * c)).mul continuous_id)
      |>.intervalIntegrable _ _),
    intervalIntegral.integral_const, intervalIntegral.integral_const_mul, integral_id]
  norm_num

theorem berryCentralShiftTraceProfile_hemisphere (c : ℝ) :
    (∫ u in (0 : ℝ)..1, berryCentralShiftTraceProfile c u) = 1 / 2 + 216 * c := by
  unfold berryCentralShiftTraceProfile
  rw [intervalIntegral.integral_add (f := fun _ : ℝ => (1 / 2 : ℝ))
    (g := fun u : ℝ => 432 * c * u)
    ((continuous_const : Continuous (fun _ : ℝ => (1 / 2 : ℝ))).intervalIntegrable _ _)
    (((continuous_const : Continuous (fun _ : ℝ => 432 * c)).mul continuous_id)
      |>.intervalIntegrable _ _),
    intervalIntegral.integral_const, intervalIntegral.integral_const_mul, integral_id]
  norm_num
  ring

/-- The chart-computed equatorial determinant agrees with the northern
hemisphere flux of the same shifted curvature profile. -/
theorem berryCentralShift_determinant_eq_hemisphere_flux
    (w : Fin 432 → ℝ) (hw : ∑ i, w i = 1) (c : ℝ) :
    (berryEquatorCentralShiftHolonomy w c).det =
      Complex.exp
        (((2 * Real.pi * (∫ u in (0 : ℝ)..1, berryCentralShiftTraceProfile c u) : ℝ) :
          ℂ) * Complex.I) := by
  rw [berryEquatorCentralShiftHolonomy_det w hw, berryCentralShiftTraceProfile_hemisphere]
  congr 1
  congr 1
  push_cast
  ring

theorem berryCentralShift_symmetric_det (w : Fin 432 → ℝ)
    (hw : ∑ i, w i = 1) (c : ℝ)
    (heven : ∀ u, berryCentralShiftTraceProfile c (-u) = berryCentralShiftTraceProfile c u) :
    (berryEquatorCentralShiftHolonomy w c).det = -1 := by
  apply berryHalfTurn_determinant_holonomy (berryCentralShiftTraceProfile c)
    (by unfold berryCentralShiftTraceProfile; fun_prop) heven
    (berryCentralShiftTraceProfile_flux c)
  exact berryCentralShift_determinant_eq_hemisphere_flux w hw c

/-- Fixed clutching and total flux allow a symmetry-breaking connection profile
whose equatorial determinant holonomy is `+1`. -/
theorem berryCentralShift_counterexample :
    (∫ u in (-1 : ℝ)..1, berryCentralShiftTraceProfile (1 / 432) u) = 1 ∧
      ¬ (∀ u, berryCentralShiftTraceProfile (1 / 432) (-u) =
        berryCentralShiftTraceProfile (1 / 432) u) ∧
      (berryEquatorCentralShiftHolonomy berrySparseWeight (1 / 432)).det = 1 := by
  refine ⟨berryCentralShiftTraceProfile_flux _, ?_, berryEquatorCentralShift_det_switch.2⟩
  rw [berryCentralShiftTraceProfile_even_iff]
  norm_num

end CHO
