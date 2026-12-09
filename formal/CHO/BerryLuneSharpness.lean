module

public import CHO.BerryYangMillsSharpness
public import CHO.SphereLength
public import Mathlib.Analysis.Calculus.Deriv.Prod

@[expose] public section

noncomputable section
open scoped Interval
open unitInterval
namespace CHO.BerryLuneSharpness

/-- The central profile reparameterized onto the cut rectangle's longitude. -/
def luneProfile (a : ℝ) (i : Fin 432) (φ : ℝ) : ℝ :=
  berrySmoothCentralProfile a i (1 - φ / Real.pi)

/-- A primitive of the longitude profile, based at zero. -/
def lunePhase (a : ℝ) (i : Fin 432) (φ : ℝ) : ℝ :=
  berrySparseWeight i * φ / 2 +
    Real.pi * berrySmoothCentralCoefficient a i * berrySmoothCorrection a (1 - φ / Real.pi)

theorem lunePhase_deriv (a : ℝ) (ha : 0 < a) (i : Fin 432) (φ : ℝ) :
    HasDerivAt (lunePhase a i) (luneProfile a i φ) φ := by
  have hp : Real.pi ≠ 0 := ne_of_gt Real.pi_pos
  have hinner : HasDerivAt (fun x : ℝ => 1 - x / Real.pi) (-(1 / Real.pi)) φ := by
    simpa using ((hasDerivAt_id φ).div_const Real.pi).const_sub 1
  have h := ((hasDerivAt_id φ).const_mul (berrySparseWeight i)).div_const 2
  have hcorr := (berrySmoothCorrection_deriv a (1 - φ / Real.pi) ha).comp φ hinner
  have hsum := h.add (hcorr.const_mul (Real.pi * berrySmoothCentralCoefficient a i))
  convert hsum using 1
  · rfl
  · simp only [luneProfile, berrySmoothCentralProfile]
    field_simp [hp]

theorem lunePhase_start (a : ℝ) (i : Fin 432) : lunePhase a i 0 = 0 := by
  simp [lunePhase, berrySmoothCorrection]

theorem lunePhase_end (a : ℝ) (i : Fin 432) :
    lunePhase a i (2 * Real.pi) = Real.pi * berrySparseWeight i := by
  have hp : Real.pi ≠ 0 := ne_of_gt Real.pi_pos
  simp [lunePhase, berrySmoothCorrection, hp]
  ring

theorem lunePhase_mid (a : ℝ) (ha : 0 < a) (ha1 : a < 1) (i : Fin 432) :
    lunePhase a i Real.pi = Real.pi / 864 := by
  have hp : Real.pi ≠ 0 := ne_of_gt Real.pi_pos
  have hmean := berrySmoothCentralCoefficient_equator a ha ha1 i
  simp only [lunePhase, div_self hp, sub_self]
  calc
    _ = Real.pi * (berrySparseWeight i / 2 +
        berrySmoothCentralCoefficient a i * berrySmoothCorrection a 0) := by ring
    _ = _ := by rw [hmean]; ring

theorem coeff_sum (a : ℝ) : ∑ i, berrySmoothCentralCoefficient a i = 0 := by
  exact berrySmoothCentralCoefficient_sum a

theorem phase_sum (a φ : ℝ) : (∑ i, lunePhase a i φ) = φ / 2 := by
  simp only [lunePhase, Finset.sum_add_distrib, ← Finset.sum_div, ← Finset.sum_mul,
    ← Finset.mul_sum, berrySparseWeight_sum, coeff_sum, one_mul, mul_zero, zero_mul, add_zero]

def transport (a : ℝ) (i : Fin 432) (φ u : ℝ) : ℂ :=
  Circle.exp ((u + 1) * lunePhase a i φ)

theorem transport_deriv_u (a : ℝ) (i : Fin 432) (φ u : ℝ) :
    HasDerivAt (fun v => transport a i φ v)
      ((lunePhase a i φ : ℂ) * Complex.I * transport a i φ u) u := by
  have hr := ((hasDerivAt_id u).add_const 1).mul_const (lunePhase a i φ)
  have hc := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt u hr).mul_const Complex.I
  have he := hc.cexp
  simpa [transport, Circle.coe_exp, mul_assoc, mul_comm, mul_left_comm] using he

theorem transport_deriv_phi (a : ℝ) (ha : 0 < a) (i : Fin 432) (φ u : ℝ) :
    HasDerivAt (fun v => transport a i v u)
      (((u + 1 : ℝ) : ℂ) * (luneProfile a i φ : ℂ) * Complex.I * transport a i φ u) φ := by
  have hr := (lunePhase_deriv a ha i φ).const_mul (u + 1)
  have hc := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt φ hr).mul_const Complex.I
  have he := hc.cexp
  simpa [transport, Circle.coe_exp, mul_assoc, mul_comm, mul_left_comm] using he

theorem transport_start (a φ : ℝ) (i : Fin 432) : transport a i φ (-1) = 1 := by
  simp [transport]

theorem transport_zero (a u : ℝ) (i : Fin 432) : transport a i 0 u = 1 := by
  simp [transport, lunePhase_start]

theorem transport_end (a : ℝ) (i : Fin 432) : transport a i (2 * Real.pi) 1 = 1 := by
  rw [transport, lunePhase_end]
  by_cases hi : i = 0
  · simp only [berrySparseWeight, hi, ite_true, mul_one, Circle.coe_exp]
    norm_num
  · simp [berrySparseWeight, hi]

section
open scoped Matrix Matrix.Norms.Frobenius
local instance luneTopology (n : ℕ) : TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

def matTransport (a φ u : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => transport a i φ u

/-- Meridian coefficient; the longitude coefficient is zero in this frame. -/
def matCoeff (a φ : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => -((lunePhase a i φ : ℂ) * Complex.I)

def matCoeffDeriv (a φ : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => -((luneProfile a i φ : ℂ) * Complex.I)

theorem matTransport_deriv (a φ u : ℝ) :
    HasDerivAt (matTransport a φ) (-(matCoeff a φ * matTransport a φ u)) u := by
  let D : (Fin 432 → ℂ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    (Matrix.diagonalLinearMap (Fin 432) ℂ ℂ).toContinuousLinearMap.restrictScalars ℝ
  have hf : HasDerivAt (fun v i => transport a i φ v)
      (fun i => (lunePhase a i φ : ℂ) * Complex.I * transport a i φ u) u :=
    hasDerivAt_pi.mpr fun i => transport_deriv_u a i φ u
  have h := D.hasFDerivAt.comp_hasDerivAt u hf
  change HasDerivAt (matTransport a φ)
    (Matrix.diagonal fun i => (lunePhase a i φ : ℂ) * Complex.I * transport a i φ u) u at h
  convert h using 1
  simp [matCoeff, matTransport, Matrix.diagonal_mul_diagonal, ← Matrix.diagonal_neg]

theorem matCoeff_deriv (a : ℝ) (ha : 0 < a) (φ : ℝ) :
    HasDerivAt (matCoeff a) (matCoeffDeriv a φ) φ := by
  let D : (Fin 432 → ℂ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    (Matrix.diagonalLinearMap (Fin 432) ℂ ℂ).toContinuousLinearMap.restrictScalars ℝ
  have hf : HasDerivAt (fun v i => -((lunePhase a i v : ℂ) * Complex.I))
      (fun i => -((luneProfile a i φ : ℂ) * Complex.I)) φ := by
    apply hasDerivAt_pi.mpr
    intro i
    have h := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt φ (lunePhase_deriv a ha i φ))
    exact (h.mul_const Complex.I).neg
  exact D.hasFDerivAt.comp_hasDerivAt φ hf

theorem matCoeffDeriv_continuous (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    Continuous (matCoeffDeriv a) := by
  let D : (Fin 432 → ℂ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    (Matrix.diagonalLinearMap (Fin 432) ℂ ℂ).toContinuousLinearMap.restrictScalars ℝ
  have hf : Continuous (fun φ i => -((luneProfile a i φ : ℂ) * Complex.I)) := by
    apply continuous_pi
    intro i
    have hc : Continuous (luneProfile a i) :=
      ((berrySmoothCentralChart_data a ha ha1 i).1.continuous).comp (by fun_prop)
    exact ((Complex.continuous_ofReal.comp hc).mul continuous_const).neg
  exact D.continuous.comp hf

theorem matCoeff_skew (a φ : ℝ) : (matCoeff a φ)ᴴ = -(matCoeff a φ) := by
  ext i j
  by_cases hij : i = j
  · subst j
    simp [matCoeff, Matrix.conjTranspose_apply]
  · simp [matCoeff, Matrix.conjTranspose_apply, hij, Ne.symm hij]

theorem matCurvature_norm (a φ : ℝ) :
    ‖-matCoeffDeriv a φ‖ ^ 2 = ∑ i, (luneProfile a i φ) ^ 2 := by
  rw [berryFrobenius_norm_sq_trace]
  simp [matCoeffDeriv, Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal,
    Matrix.trace_diagonal, Complex.mul_re, pow_two]

/-- The two longitude edges of this explicit family have different curvature norms. -/
theorem matCurvature_seam_norm_lt (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    ‖-matCoeffDeriv a 0‖ ^ 2 < ‖-matCoeffDeriv a (2 * Real.pi)‖ ^ 2 := by
  let d := 1 / Real.sqrt (1 + a ^ 4)
  have hd : 0 < d := by dsimp [d]; positivity
  have hi (i : Fin 432) :
      (luneProfile a i 0) ^ 2 - (luneProfile a i (2 * Real.pi)) ^ 2 =
        2 * d * (berrySparseWeight i * berrySmoothCentralCoefficient a i) := by
    simp [luneProfile, berrySmoothCentralProfile, d]
    ring
  have hs : (∑ i, berrySparseWeight i * berrySmoothCentralCoefficient a i) =
      berrySmoothCentralCoefficient a 0 := by
    simp [berrySparseWeight]
  have hsum : (∑ i, (luneProfile a i 0) ^ 2) -
      (∑ i, (luneProfile a i (2 * Real.pi)) ^ 2) =
        2 * d * berrySmoothCentralCoefficient a 0 := by
    rw [← Finset.sum_sub_distrib]
    simp_rw [hi]
    rw [← Finset.mul_sum, hs]
  rw [matCurvature_norm, matCurvature_norm]
  have hneg := berrySmoothCentralCoefficient_zero_neg a ha ha1
  nlinarith [mul_neg_of_pos_of_neg hd hneg]

/-- No unitary changes of frame can make the edge curvatures of this explicit
rectangle family agree. This does not exclude other sphere-compatible families. -/
theorem matCurvature_seam_no_unitary_gauge (a : ℝ) (ha : 0 < a) (ha1 : a < 1)
    (U V : Matrix (Fin 432) (Fin 432) ℂ) (hU : U * Uᴴ = 1) (hV : V * Vᴴ = 1) :
    Uᴴ * (-matCoeffDeriv a 0) * U ≠ Vᴴ * (-matCoeffDeriv a (2 * Real.pi)) * V := by
  intro h
  have heq := congrArg (fun M : Matrix (Fin 432) (Fin 432) ℂ => ‖M‖) h
  rw [berryFrobenius_unitary_conjugation U _ hU,
    berryFrobenius_unitary_conjugation V _ hV] at heq
  have hn := matCurvature_seam_norm_lt a ha ha1
  rw [heq] at hn
  exact lt_irrefl _ hn

theorem matTransport_start (a φ : ℝ) : matTransport a φ (-1) = 1 := by
  simp [matTransport, transport_start]

theorem matTransport_zero (a u : ℝ) : matTransport a 0 u = 1 := by
  simp [matTransport, transport_zero]

theorem matTransport_end (a : ℝ) : matTransport a (2 * Real.pi) 1 = 1 := by
  simp [matTransport, transport_end]

theorem matTransport_mid (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    matTransport a Real.pi 1 =
      Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 := by
  have hphase (i : Fin 432) :
      transport a i Real.pi 1 = Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) := by
    rw [transport, lunePhase_mid a ha ha1 i, Circle.coe_exp]
    congr 1
    push_cast
    ring
  ext i j
  by_cases hij : i = j <;> simp [matTransport, hphase, hij]

theorem matTransport_unitary (a φ u : ℝ) (hu : u ∈ Set.Icc (-1 : ℝ) 1) :
    matTransport a φ u * (matTransport a φ u)ᴴ = 1 := by
  exact berryMatrix_transport_unitary (matTransport a φ) (fun _ => matCoeff a φ)
    (fun v _ => matTransport_deriv a φ v) (fun _ _ => matCoeff_skew a φ)
    (matTransport_start a φ) u hu

theorem matTransport_deriv_phi (a : ℝ) (ha : 0 < a) (φ u : ℝ) :
    HasDerivAt (fun v => matTransport a v u)
      (Matrix.diagonal fun i =>
        (((u + 1 : ℝ) : ℂ) * (luneProfile a i φ : ℂ) * Complex.I *
          transport a i φ u)) φ := by
  let D : (Fin 432 → ℂ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    (Matrix.diagonalLinearMap (Fin 432) ℂ ℂ).toContinuousLinearMap.restrictScalars ℝ
  have hf : HasDerivAt (fun v i => transport a i v u)
      (fun i => (((u + 1 : ℝ) : ℂ) * (luneProfile a i φ : ℂ) * Complex.I *
        transport a i φ u)) φ :=
    hasDerivAt_pi.mpr fun i => transport_deriv_phi a ha i φ u
  exact D.hasFDerivAt.comp_hasDerivAt φ hf

theorem matTransport_det (a φ u : ℝ) :
    (matTransport a φ u).det = (Circle.exp ((u + 1) * φ / 2) : ℂ) := by
  rw [matTransport, Matrix.det_diagonal]
  simp_rw [transport, Circle.coe_exp]
  rw [← Complex.exp_sum]
  congr 1
  simp_rw [Complex.ofReal_mul, mul_assoc]
  rw [← Finset.mul_sum, ← Finset.sum_mul, ← Complex.ofReal_sum, phase_sum]
  push_cast
  ring

def matUnitary (a φ : ℝ) : unitary (Matrix (Fin 432) (Fin 432) ℂ) :=
  ⟨matTransport a φ 1, by
    rw [Unitary.mem_iff]
    have h := matTransport_unitary a φ 1 (by norm_num)
    exact ⟨mul_eq_one_comm.mp h, h⟩⟩

theorem matUnitary_continuous (a : ℝ) (ha : 0 < a) : Continuous (matUnitary a) := by
  apply Continuous.subtype_mk
  exact continuous_iff_continuousAt.mpr fun φ => (matTransport_deriv_phi a ha φ 1).continuousAt

def matLoop (a : ℝ) (ha : 0 < a) :
    Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1 where
  toFun t := matUnitary a ((2 * Real.pi) * t)
  continuous_toFun := (matUnitary_continuous a ha).comp (by fun_prop)
  source' := by
    apply Subtype.ext
    simp [matUnitary, matTransport_zero]
  target' := by
    apply Subtype.ext
    simp [matUnitary, matTransport_end]

theorem matLoop_winding (a : ℝ) (ha : 0 < a) :
    unitaryMatrixDetLoopWinding (matLoop a ha) = 1 := by
  let phase : C(I, ℝ) := ⟨fun t => (t : ℝ) * (2 * Real.pi), by fun_prop⟩
  have hphase : ∀ t, ((matLoop a ha t : unitary (Matrix (Fin 432) (Fin 432) ℂ)) :
      Matrix (Fin 432) (Fin 432) ℂ).det = Circle.exp (phase t) := by
    intro t
    change (matTransport a ((2 * Real.pi) * t) 1).det = _
    rw [matTransport_det]
    change (Circle.exp ((1 + 1) * ((2 * Real.pi) * t) / 2) : ℂ) =
      Circle.exp ((t : ℝ) * (2 * Real.pi))
    rw [show (1 + 1) * ((2 * Real.pi) * t) / 2 = (t : ℝ) * (2 * Real.pi) by ring]
  have hw := unitaryMatrixDetLoopWinding_eq_phase_change (matLoop a ha) phase hphase
  have hp : (2 * Real.pi : ℝ) ≠ 0 := by positivity
  have hw' : (unitaryMatrixDetLoopWinding (matLoop a ha) : ℝ) = 1 := by
    simpa [phase, hp] using hw
  exact_mod_cast hw'

theorem matCurvature_energy (a : ℝ) :
    (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1,
      ‖-matCoeffDeriv a φ‖ ^ 2) =
      2 * ∫ φ in (0 : ℝ)..(2 * Real.pi), ∑ i, (luneProfile a i φ) ^ 2 := by
  simp_rw [matCurvature_norm, intervalIntegral.integral_const]
  norm_num only [sub_neg_eq_add, add_self_div_two, smul_eq_mul]
  rw [← intervalIntegral.integral_const_mul]

theorem matEnergy_strict (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    Real.pi + Real.pi * (431 / 432) <
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1, ‖-matCoeffDeriv a φ‖ ^ 2 := by
  have hac : Continuous (fun z : ℝ × ℝ => matCoeff a z.1) :=
    (continuous_iff_continuousAt.mpr fun φ => (matCoeff_deriv a ha φ).continuousAt).comp
      continuous_fst
  have hda : Continuous (fun z : ℝ × ℝ => matCoeffDeriv a z.1) :=
    (matCoeffDeriv_continuous a ha ha1).comp continuous_fst
  have hpath (t : I) : (matTransport a 0 1)ᴴ *
      matTransport a ((2 * Real.pi) * t) 1 =
      (matLoop a ha t : Matrix (Fin 432) (Fin 432) ℂ) := by
    simp [matTransport_zero, matLoop, matUnitary]
  have hmid : (matTransport a 0 1)ᴴ * matTransport a Real.pi 1 =
      Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 := by
    simp [matTransport_zero, matTransport_mid a ha ha1]
  have hw : unitaryMatrixDetLoopWinding (matLoop a ha) ≠ 0 := by
    rw [matLoop_winding a ha]
    norm_num
  have h := berryMatrix_regular_connection_central_energy_strict (matLoop a ha) hw
    (matTransport a) (fun φ _ => matCoeff a φ) (fun _ _ => 0) (fun _ _ => 0)
    (fun φ _ => matCoeffDeriv a φ)
    (l := -1) (r := 2 * Real.pi + 1) (by norm_num) (by linarith)
    hpath hac.continuousOn continuousOn_const continuousOn_const hda.continuousOn
    (fun φ _ _ _ => matCoeff_deriv a ha φ)
    (fun φ _ => matTransport_start a φ)
    (fun φ _ u _ => matTransport_deriv a φ u)
    (fun φ _ _ _ => matCoeff_skew a φ)
    (fun _ _ u _ => hasDerivAt_const u 0) (fun _ _ => ⟨rfl, rfl⟩) hmid
  simpa using h

end

theorem profile_integral (a : ℝ) (i : Fin 432) :
    (∫ φ in (0 : ℝ)..(2 * Real.pi), (luneProfile a i φ) ^ 2) =
      Real.pi * ∫ u in (-1 : ℝ)..1, (berrySmoothCentralProfile a i u) ^ 2 := by
  have hp : Real.pi ≠ 0 := ne_of_gt Real.pi_pos
  have h := intervalIntegral.integral_comp_add_mul
    (fun u => (berrySmoothCentralProfile a i u) ^ 2)
    (a := 0) (b := 2 * Real.pi) (c := -(1 / Real.pi))
    (neg_ne_zero.mpr (one_div_ne_zero hp)) 1
  simp only [mul_zero, add_zero] at h
  have he : 1 + -(1 / Real.pi) * (2 * Real.pi) = (-1 : ℝ) := by field_simp; norm_num
  rw [he, intervalIntegral.integral_symm (-1 : ℝ) 1] at h
  have hcoeff : (-(1 / Real.pi))⁻¹ = -Real.pi := by field_simp
  rw [hcoeff] at h
  simp only [smul_eq_mul, neg_mul, mul_neg, neg_neg] at h
  convert h using 1
  apply intervalIntegral.integral_congr
  intro φ _
  simp only [luneProfile]
  congr 1
  ring

theorem energy (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    2 * (∫ φ in (0 : ℝ)..(2 * Real.pi), ∑ i, (luneProfile a i φ) ^ 2) =
      2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (berrySmoothCentralProfile a i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (berrySmoothCentralProfile a i u) ^ 2) := by
  have hc (i : Fin 432) : Continuous (luneProfile a i) :=
    ((berrySmoothCentralChart_data a ha ha1 i).1.continuous).comp (by fun_prop)
  have hswap : (∫ φ in (0 : ℝ)..(2 * Real.pi), ∑ i, (luneProfile a i φ) ^ 2) =
      ∑ i, ∫ φ in (0 : ℝ)..(2 * Real.pi), (luneProfile a i φ) ^ 2 := by
    exact intervalIntegral.integral_finsetSum
      (fun i _ => ((hc i).pow 2).intervalIntegrable _ _)
  rw [hswap]
  simp_rw [profile_integral]
  have hsplit (i : Fin 432) :
      (∫ u in (-1 : ℝ)..1, (berrySmoothCentralProfile a i u) ^ 2) =
        (∫ u in (-1 : ℝ)..0, (berrySmoothCentralProfile a i u) ^ 2) +
          ∫ u in (0 : ℝ)..1, (berrySmoothCentralProfile a i u) ^ 2 := by
    have hc' := ((berrySmoothCentralChart_data a ha ha1 i).1.continuous).pow 2
    exact (intervalIntegral.integral_add_adjacent_intervals
      (hc'.intervalIntegrable (-1) 0) (hc'.intervalIntegrable 0 1)).symm
  simp_rw [hsplit, ← Finset.mul_sum, Finset.sum_add_distrib]
  ring

section
open scoped Matrix Matrix.Norms.Frobenius
local instance luneEnergyTopology (n : ℕ) : TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

/-- Explicit regular cut-rectangle transports have winding one and central
midpoint, with energy strictly above and arbitrarily close to the central bound.
These data are not an assembled sphere-bundle connection. -/
theorem matEnergy_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ (a : ℝ) (ha : 0 < a), a < 1 ∧
      unitaryMatrixDetLoopWinding (matLoop a ha) = 1 ∧
      (∀ φ u, HasDerivAt (matTransport a φ) (-(matCoeff a φ * matTransport a φ u)) u) ∧
      (∀ φ, (matCoeff a φ)ᴴ = -(matCoeff a φ)) ∧
      Continuous (matCoeffDeriv a) ∧
      (∀ φ, matTransport a φ (-1) = 1) ∧
      (∀ u, matTransport a 0 u = 1) ∧
      matTransport a Real.pi 1 =
        Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 ∧
      Real.pi + Real.pi * (431 / 432) <
        (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1, ‖-matCoeffDeriv a φ‖ ^ 2) ∧
      (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ _u in (-1 : ℝ)..1, ‖-matCoeffDeriv a φ‖ ^ 2) <
        Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨a, ha, ha1, henergy⟩ := berrySmoothCentralProfile_energy_approaches_bound ε hε
  refine ⟨a, ha, ha1, matLoop_winding a ha, matTransport_deriv a, matCoeff_skew a,
    matCoeffDeriv_continuous a ha ha1, matTransport_start a, matTransport_zero a,
    matTransport_mid a ha ha1, matEnergy_strict a ha ha1, ?_⟩
  rw [matCurvature_energy, energy a ha ha1]
  exact henergy

end
end CHO.BerryLuneSharpness
