module

public import CHO.BerryOverlapGauge

@[expose] public section

noncomputable section
namespace CHO.BerryBundle

def tangentArea (x y u vx vy vu wx wy wu : ℝ) : ℝ :=
  x * (vy * wu - vu * wy) + y * (vu * wx - vx * wu) + u * (vx * wy - vy * wx)

theorem tangent_dxy (x y u vx vy vu wx wy wu : ℝ)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    vx * wy - vy * wx = u * tangentArea x y u vx vy vu wx wy wu := by
  unfold tangentArea
  linear_combination -(vx * wy - vy * wx) * hs +
    (x * wy - y * wx) * hv + (y * vx - x * vy) * hw

theorem tangent_du_azimuth (x y u vx vy vu wx wy wu : ℝ)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    vu * berryAzimuth x y wx wy - wu * berryAzimuth x y vx vy =
      -(1 - u ^ 2) * tangentArea x y u vx vy vu wx wy wu := by
  have h := tangent_dxy x y u vx vy vu wx wy wu hs hv hw
  unfold berryAzimuth tangentArea at *
  linear_combination u * h

/-- The derivative in a direction of the one-form `B(u)(x dy - y dx)`. -/
theorem azimuthForm_directional (B : ℝ → ℝ) (db x y u vx vy vu wx wy : ℝ)
    (hB : HasDerivAt B db u) :
    HasDerivAt
      (fun t => B (u + t * vu) * berryAzimuth (x + t * vx) (y + t * vy) wx wy)
      (db * vu * berryAzimuth x y wx wy + B u * (vx * wy - vy * wx)) 0 := by
  have hu : HasDerivAt (fun t : ℝ => u + t * vu) vu 0 := by
    convert ((hasDerivAt_id 0).mul_const vu).const_add u using 1 <;> simp
  have hB' : HasDerivAt B db (u + 0 * vu) := by simpa using hB
  have hb : HasDerivAt (fun t => B (u + t * vu)) (db * vu) 0 :=
    hB'.comp 0 hu
  have hz : HasDerivAt
      (fun t : ℝ => berryAzimuth (x + t * vx) (y + t * vy) wx wy)
      (vx * wy - vy * wx) 0 := by
    unfold berryAzimuth
    convert ((((hasDerivAt_id 0).mul_const vx).const_add x).mul_const wy).sub
      ((((hasDerivAt_id 0).mul_const vy).const_add y).mul_const wx) using 1
    · rfl
    · simp
  convert hb.mul hz using 1
  simp

/-- The ambient exterior derivative evaluated on tangent vectors is a scalar
multiple of the oriented round-sphere area form. -/
theorem azimuthForm_curvature (B : ℝ → ℝ) (db x y u vx vy vu wx wy wu : ℝ)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    (db * vu * berryAzimuth x y wx wy + B u * (vx * wy - vy * wx)) -
      (db * wu * berryAzimuth x y vx vy + B u * (wx * vy - wy * vx)) =
      (2 * u * B u - (1 - u ^ 2) * db) * tangentArea x y u vx vy vu wx wy wu := by
  have h1 := tangent_dxy x y u vx vy vu wx wy wu hs hv hw
  have h2 := tangent_du_azimuth x y u vx vy vu wx wy wu hs hv hw
  linear_combination 2 * B u * h1 + db * h2

theorem azimuthForm_curvature_profile (B : ℝ → ℝ) (db f x y u vx vy vu wx wy wu : ℝ)
    (hB : HasDerivAt B db u)
    (hf : HasDerivAt (fun v => (1 - v ^ 2) * B v) (-f) u)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    (db * vu * berryAzimuth x y wx wy + B u * (vx * wy - vy * wx)) -
      (db * wu * berryAzimuth x y vx vy + B u * (wx * vy - wy * vx)) =
      f * tangentArea x y u vx vy vu wx wy wu := by
  have hd := (((hasDerivAt_id u).pow 2).const_sub 1).mul hB
  have he := hd.unique hf
  simp only [Nat.cast_ofNat, Nat.reduceSub, pow_one, Pi.pow_apply, id_eq, mul_one] at he
  rw [azimuthForm_curvature B db x y u vx vy vu wx wy wu hs hv hw]
  congr 1
  linarith

def deformationScale (a u : ℝ) : ℝ :=
  (Real.sqrt (1 + a ^ 4) + Real.sqrt (u ^ 2 + a ^ 4))⁻¹

def northScale (s c a u : ℝ) : ℝ :=
  s / (2 * (1 + u)) + c * deformationScale a u

def southScale (s c a u : ℝ) : ℝ :=
  -s / (2 * (1 - u)) + c * deformationScale a u

theorem deformationScale_differentiable (a u : ℝ) (ha : 0 < a) :
    DifferentiableAt ℝ (deformationScale a) u := by
  have hp : 0 < u ^ 2 + a ^ 4 := by positivity
  have hroot := (((hasDerivAt_id u).pow 2).add_const (a ^ 4)).sqrt (ne_of_gt hp)
  have hd := hroot.differentiableAt.const_add (Real.sqrt (1 + a ^ 4))
  unfold deformationScale
  exact hd.inv (by positivity)

theorem northScale_differentiable (s c a u : ℝ) (ha : 0 < a) (hu : u ≠ -1) :
    DifferentiableAt ℝ (northScale s c a) u := by
  have hd : DifferentiableAt ℝ (fun v : ℝ => 2 * (1 + v)) u := by fun_prop
  have hden : 2 * (1 + u) ≠ 0 := by intro h; apply hu; linarith
  have hs : DifferentiableAt ℝ (fun _ : ℝ => s) u := by fun_prop
  have hc : DifferentiableAt ℝ (fun _ : ℝ => c) u := by fun_prop
  exact (hs.div hd hden).add (hc.mul (deformationScale_differentiable a u ha))

theorem southScale_differentiable (s c a u : ℝ) (ha : 0 < a) (hu : u ≠ 1) :
    DifferentiableAt ℝ (southScale s c a) u := by
  have hd : DifferentiableAt ℝ (fun v : ℝ => 2 * (1 - v)) u := by fun_prop
  have hden : 2 * (1 - u) ≠ 0 := by intro h; apply hu; linarith
  have hs : DifferentiableAt ℝ (fun _ : ℝ => -s) u := by fun_prop
  have hc : DifferentiableAt ℝ (fun _ : ℝ => c) u := by fun_prop
  exact (hs.div hd hden).add (hc.mul (deformationScale_differentiable a u ha))

theorem northScale_correction (s c a u : ℝ) (ha : 0 < a) (hu : u ≠ -1) :
    (1 - u ^ 2) * northScale s c a u =
      s * ((1 - u) / 2) + c * berrySmoothCorrection a u := by
  have hden : Real.sqrt (1 + a ^ 4) + Real.sqrt (u ^ 2 + a ^ 4) ≠ 0 := by positivity
  have hu' : 1 + u ≠ 0 := by intro h; apply hu; linarith
  rw [berrySmoothCorrection_ratio a u ha]
  unfold northScale deformationScale
  field_simp [hu', hden]
  ring

theorem southScale_correction (s c a u : ℝ) (ha : 0 < a) (hu : u ≠ 1) :
    (1 - u ^ 2) * southScale s c a u =
      -(s * ((1 + u) / 2)) + c * berrySmoothCorrection a u := by
  have hden : Real.sqrt (1 + a ^ 4) + Real.sqrt (u ^ 2 + a ^ 4) ≠ 0 := by positivity
  have hu' : 1 - u ≠ 0 := by intro h; apply hu; linarith
  rw [berrySmoothCorrection_ratio a u ha]
  unfold southScale deformationScale
  field_simp [hu', hden]
  ring

theorem northChartForm_scale (s c a x y u dx dy : ℝ) :
    berrySmoothChartForm (berryNorthForm x y u dx dy) s c a x y u dx dy =
      northScale s c a u * berryAzimuth x y dx dy := by
  simp only [berrySmoothChartForm, berryNorthForm, northScale, deformationScale, div_eq_mul_inv]
  ring

theorem southChartForm_scale (s c a x y u dx dy : ℝ) :
    berrySmoothChartForm (berrySouthForm x y u dx dy) s c a x y u dx dy =
      southScale s c a u * berryAzimuth x y dx dy := by
  simp only [berrySmoothChartForm, berrySouthForm, southScale, deformationScale, div_eq_mul_inv]
  ring

theorem northScale_profile_deriv (s c a u : ℝ) (ha : 0 < a) (hu : u ≠ -1) :
    HasDerivAt (fun v => (1 - v ^ 2) * northScale s c a v)
      (-(s / 2 + c * (u / Real.sqrt (u ^ 2 + a ^ 4)))) u := by
  apply (berrySmoothChartForm_north_deriv s c a u ha).congr_of_eventuallyEq
  filter_upwards [eventually_ne_nhds hu] with v hv
  exact northScale_correction s c a v ha hv

theorem southScale_profile_deriv (s c a u : ℝ) (ha : 0 < a) (hu : u ≠ 1) :
    HasDerivAt (fun v => (1 - v ^ 2) * southScale s c a v)
      (-(s / 2 + c * (u / Real.sqrt (u ^ 2 + a ^ 4)))) u := by
  apply (berrySmoothChartForm_south_deriv s c a u ha).congr_of_eventuallyEq
  filter_upwards [eventually_ne_nhds hu] with v hv
  exact southScale_correction s c a v ha hv

theorem northChartForm_directional (s c a x y u vx vy vu wx wy : ℝ)
    (ha : 0 < a) (hu : u ≠ -1) :
    HasDerivAt
      (fun t => berrySmoothChartForm
        (berryNorthForm (x + t * vx) (y + t * vy) (u + t * vu) wx wy)
        s c a (x + t * vx) (y + t * vy) (u + t * vu) wx wy)
      (deriv (northScale s c a) u * vu * berryAzimuth x y wx wy +
        northScale s c a u * (vx * wy - vy * wx)) 0 := by
  have h := azimuthForm_directional (northScale s c a)
    (deriv (northScale s c a) u) x y u vx vy vu wx wy
    (northScale_differentiable s c a u ha hu).hasDerivAt
  simpa only [northChartForm_scale] using h

theorem southChartForm_directional (s c a x y u vx vy vu wx wy : ℝ)
    (ha : 0 < a) (hu : u ≠ 1) :
    HasDerivAt
      (fun t => berrySmoothChartForm
        (berrySouthForm (x + t * vx) (y + t * vy) (u + t * vu) wx wy)
        s c a (x + t * vx) (y + t * vy) (u + t * vu) wx wy)
      (deriv (southScale s c a) u * vu * berryAzimuth x y wx wy +
        southScale s c a u * (vx * wy - vy * wx)) 0 := by
  have h := azimuthForm_directional (southScale s c a)
    (deriv (southScale s c a) u) x y u vx vy vu wx wy
    (southScale_differentiable s c a u ha hu).hasDerivAt
  simpa only [southChartForm_scale] using h

/-- Exterior derivative of the ambient north-chart one-form on two directions. -/
def northChartCurvature (s c a x y u vx vy vu wx wy wu : ℝ) : ℝ :=
  deriv (fun t => berrySmoothChartForm
      (berryNorthForm (x + t * vx) (y + t * vy) (u + t * vu) wx wy)
      s c a (x + t * vx) (y + t * vy) (u + t * vu) wx wy) 0 -
    deriv (fun t => berrySmoothChartForm
      (berryNorthForm (x + t * wx) (y + t * wy) (u + t * wu) vx vy)
      s c a (x + t * wx) (y + t * wy) (u + t * wu) vx vy) 0

/-- Exterior derivative of the ambient south-chart one-form on two directions. -/
def southChartCurvature (s c a x y u vx vy vu wx wy wu : ℝ) : ℝ :=
  deriv (fun t => berrySmoothChartForm
      (berrySouthForm (x + t * vx) (y + t * vy) (u + t * vu) wx wy)
      s c a (x + t * vx) (y + t * vy) (u + t * vu) wx wy) 0 -
    deriv (fun t => berrySmoothChartForm
      (berrySouthForm (x + t * wx) (y + t * wy) (u + t * wu) vx vy)
      s c a (x + t * wx) (y + t * wy) (u + t * wu) vx vy) 0

theorem northChartCurvature_eq (s c a x y u vx vy vu wx wy wu : ℝ)
    (ha : 0 < a) (hu : u ≠ -1)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    northChartCurvature s c a x y u vx vy vu wx wy wu =
      (s / 2 + c * (u / Real.sqrt (u ^ 2 + a ^ 4))) *
        tangentArea x y u vx vy vu wx wy wu := by
  unfold northChartCurvature
  rw [(northChartForm_directional s c a x y u vx vy vu wx wy ha hu).deriv,
    (northChartForm_directional s c a x y u wx wy wu vx vy ha hu).deriv]
  exact azimuthForm_curvature_profile (northScale s c a)
    (deriv (northScale s c a) u) _ x y u vx vy vu wx wy wu
    (northScale_differentiable s c a u ha hu).hasDerivAt
    (northScale_profile_deriv s c a u ha hu) hs hv hw

theorem southChartCurvature_eq (s c a x y u vx vy vu wx wy wu : ℝ)
    (ha : 0 < a) (hu : u ≠ 1)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    southChartCurvature s c a x y u vx vy vu wx wy wu =
      (s / 2 + c * (u / Real.sqrt (u ^ 2 + a ^ 4))) *
        tangentArea x y u vx vy vu wx wy wu := by
  unfold southChartCurvature
  rw [(southChartForm_directional s c a x y u vx vy vu wx wy ha hu).deriv,
    (southChartForm_directional s c a x y u wx wy wu vx vy ha hu).deriv]
  exact azimuthForm_curvature_profile (southScale s c a)
    (deriv (southScale s c a) u) _ x y u vx vy vu wx wy wu
    (southScale_differentiable s c a u ha hu).hasDerivAt
    (southScale_profile_deriv s c a u ha hu) hs hv hw

theorem northCentralCurvature_eq (a x y u vx vy vu wx wy wu : ℝ) (i : Fin 432)
    (ha : 0 < a) (hu : u ≠ -1)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    northChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
        a x y u vx vy vu wx wy wu =
      berrySmoothCentralProfile a i u * tangentArea x y u vx vy vu wx wy wu :=
  northChartCurvature_eq _ _ _ _ _ _ _ _ _ _ _ _ ha hu hs hv hw

theorem southCentralCurvature_eq (a x y u vx vy vu wx wy wu : ℝ) (i : Fin 432)
    (ha : 0 < a) (hu : u ≠ 1)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    southChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
        a x y u vx vy vu wx wy wu =
      berrySmoothCentralProfile a i u * tangentArea x y u vx vy vu wx wy wu :=
  southChartCurvature_eq _ _ _ _ _ _ _ _ _ _ _ _ ha hu hs hv hw

theorem centralCurvature_overlap (a x y u vx vy vu wx wy wu : ℝ) (i : Fin 432)
    (ha : 0 < a) (hn : u ≠ -1) (hp : u ≠ 1)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    northChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
        a x y u vx vy vu wx wy wu =
      southChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
        a x y u vx vy vu wx wy wu := by
  rw [northCentralCurvature_eq a x y u vx vy vu wx wy wu i ha hn hs hv hw,
    southCentralCurvature_eq a x y u vx vy vu wx wy wu i ha hp hs hv hw]

section
open scoped Matrix Matrix.Norms.Frobenius

def centralCurvatureMatrix (a u : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => (berrySmoothCentralProfile a i u : ℂ) * Complex.I

theorem centralCurvatureMatrix_norm_sq (a u : ℝ) :
    ‖centralCurvatureMatrix a u‖ ^ 2 = ∑ i, berrySmoothCentralProfile a i u ^ 2 := by
  rw [berryFrobenius_norm_sq_trace, centralCurvatureMatrix, Matrix.diagonal_conjTranspose,
    Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal]
  simp [Complex.mul_re, Complex.mul_im, pow_two]

theorem northChartCoefficient_commutes (a x y u vx vy wx wy : ℝ) :
    northChartCoefficient a x y u vx vy * northChartCoefficient a x y u wx wy =
      northChartCoefficient a x y u wx wy * northChartCoefficient a x y u vx vy := by
  simp only [northChartCoefficient, Matrix.diagonal_mul_diagonal]
  congr 1
  funext i
  exact mul_comm _ _

theorem southChartCoefficient_commutes (a x y u vx vy wx wy : ℝ) :
    southChartCoefficient a x y u vx vy * southChartCoefficient a x y u wx wy =
      southChartCoefficient a x y u wx wy * southChartCoefficient a x y u vx vy := by
  simp only [southChartCoefficient, Matrix.diagonal_mul_diagonal]
  congr 1
  funext i
  exact mul_comm _ _

theorem northCentralCurvature_matrix (a x y u vx vy vu wx wy wu : ℝ)
    (ha : 0 < a) (hu : u ≠ -1)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    Matrix.diagonal (fun i : Fin 432 =>
      (northChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
        a x y u vx vy vu wx wy wu : ℂ) * Complex.I) =
      (tangentArea x y u vx vy vu wx wy wu : ℂ) • centralCurvatureMatrix a u := by
  rw [centralCurvatureMatrix, ← Matrix.diagonal_smul]
  congr 1
  funext i
  rw [northCentralCurvature_eq a x y u vx vy vu wx wy wu i ha hu hs hv hw]
  simp [smul_eq_mul, mul_comm, mul_assoc]

theorem southCentralCurvature_matrix (a x y u vx vy vu wx wy wu : ℝ)
    (ha : 0 < a) (hu : u ≠ 1)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    Matrix.diagonal (fun i : Fin 432 =>
      (southChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
        a x y u vx vy vu wx wy wu : ℂ) * Complex.I) =
      (tangentArea x y u vx vy vu wx wy wu : ℂ) • centralCurvatureMatrix a u := by
  rw [centralCurvatureMatrix, ← Matrix.diagonal_smul]
  congr 1
  funext i
  rw [southCentralCurvature_eq a x y u vx vy vu wx wy wu i ha hu hs hv hw]
  simp [smul_eq_mul, mul_comm, mul_assoc]

theorem northCentralCurvature_norm_sq (a x y u vx vy vu wx wy wu : ℝ)
    (ha : 0 < a) (hu : u ≠ -1)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    ‖Matrix.diagonal (fun i : Fin 432 =>
      (northChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
        a x y u vx vy vu wx wy wu : ℂ) * Complex.I)‖ ^ 2 =
      (tangentArea x y u vx vy vu wx wy wu) ^ 2 *
        ∑ i, berrySmoothCentralProfile a i u ^ 2 := by
  rw [northCentralCurvature_matrix a x y u vx vy vu wx wy wu ha hu hs hv hw,
    norm_smul, mul_pow, centralCurvatureMatrix_norm_sq]
  simp

theorem southCentralCurvature_norm_sq (a x y u vx vy vu wx wy wu : ℝ)
    (ha : 0 < a) (hu : u ≠ 1)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1)
    (hv : x * vx + y * vy + u * vu = 0)
    (hw : x * wx + y * wy + u * wu = 0) :
    ‖Matrix.diagonal (fun i : Fin 432 =>
      (southChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
        a x y u vx vy vu wx wy wu : ℂ) * Complex.I)‖ ^ 2 =
      (tangentArea x y u vx vy vu wx wy wu) ^ 2 *
        ∑ i, berrySmoothCentralProfile a i u ^ 2 := by
  rw [southCentralCurvature_matrix a x y u vx vy vu wx wy wu ha hu hs hv hw,
    norm_smul, mul_pow, centralCurvatureMatrix_norm_sq]
  simp

end
end CHO.BerryBundle
