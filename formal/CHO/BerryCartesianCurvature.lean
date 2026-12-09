module

public import CHO.BerryCartesianCoordinates

@[expose] public section

noncomputable section
open scoped ContDiff Matrix Matrix.Norms.Frobenius
namespace CHO

local instance berryCartesianCurvatureTopology (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _
          Matrix.frobeniusNormedAddCommGroup)))

/-- Curvature evaluated on constant coordinate directions, with the full
non-Abelian commutator. -/
def BerryStereographicConnection.curvature (a : BerryStereographicConnection)
    (b : Bool) (x u v : ℝ × ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  fderiv ℝ (a.coefficient b) x u v - fderiv ℝ (a.coefficient b) x v u +
    a.coefficient b x u * a.coefficient b x v - a.coefficient b x v * a.coefficient b x u

private theorem line_deriv {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (x u : E) : HasDerivAt (fun t : ℝ => x + t • u) u 0 := by
  simpa using ((hasDerivAt_id (0 : ℝ)).smul_const u).const_add x

private theorem chart_direction_deriv {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {f : (ℝ × ℝ) → E} {x : ℝ × ℝ} (hf : DifferentiableAt ℝ f x) (u : ℝ × ℝ) :
    HasDerivAt (fun t : ℝ => f (x + t • u)) (fderiv ℝ f x u) 0 :=
  hf.hasFDerivAt.comp_hasDerivAt_of_eq 0 (line_deriv x u) (by simp)

private theorem berryCartesianCarrierProjector_affine_on_sphere (p : ℝ × ℝ × ℝ)
    (hp : p ∈ berryCartesianSphere) :
    berryCartesianCarrierProjector p =
      Matrix.fromBlocks (blochProjector 0 0 0) 0 0 1 + berryCarrierProjectorDifferential p := by
  obtain ⟨q, _, rfl⟩ := hp
  exact berryCarrierProjector_affine q

set_option maxHeartbeats 1000000 in
/-- The chart curvature is the compression of the ambient Gauss form on
the corresponding tangent directions. This holds in both pole charts. -/
theorem BerryStereographicConnection.curvature_eq_projected
    (a : BerryStereographicConnection)
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A) (hskew : ∀ p v, (A p v)ᴴ = -A p v)
    (ha : ∀ b x w, berryStereographicProjectedCoefficient A b x w = a.coefficient b x w)
    (b : Bool) (x u v : ℝ × ℝ) :
    let r := berryStereographicInverse b
    let F := berryStereographicReferenceFrame b x
    a.curvature b x u v =
      Fᴴ * berryProjectedAmbientForm (berryCartesianCarrierProjector (r x))
        (A (r x)) (fderiv ℝ A (r x)) (fderiv ℝ r x u) (fderiv ℝ r x v) * F := by
  let r := berryStereographicInverse b
  let F := berryStereographicReferenceFrame b
  let V := fderiv ℝ r x u
  let W := fderiv ℝ r x v
  let X := fderiv ℝ F x u
  let Y := fderiv ℝ F x v
  let B := A (r x) V
  let C := A (r x) W
  have hr := berryStereographicInverse_smooth b
  have hF := berryStereographicReferenceFrame_smooth b
  have hrot (z : ℝ × ℝ) : (F z)ᴴ * F z = 1 :=
    berryCartesianCarrierFrame_orthonormal b
      ⟨r z, berryStereographicInverse_equation b z⟩ (berryStereographicInverse_mem_chart b z)
  have hproj (z : ℝ × ℝ) : F z * (F z)ᴴ = berryCartesianCarrierProjector (r z) :=
    berryCartesianCarrierFrame_projector b
      ⟨r z, berryStereographicInverse_equation b z⟩ (berryStereographicInverse_mem_chart b z)
  have dr (w : ℝ × ℝ) : HasDerivAt (fun t : ℝ => r (x + t • w)) (fderiv ℝ r x w) 0 :=
    chart_direction_deriv (hr.differentiable (by simp) x) w
  have dF (w : ℝ × ℝ) : HasDerivAt (fun t : ℝ => F (x + t • w)) (fderiv ℝ F x w) 0 :=
    chart_direction_deriv (hF.differentiable (by simp) x) w
  have dP (w : ℝ × ℝ) :
      berryCarrierProjectorDifferential (fderiv ℝ r x w) =
        fderiv ℝ F x w * (F x)ᴴ + F x * (fderiv ℝ F x w)ᴴ := by
    let D := berryCarrierProjectorDifferential.toContinuousLinearMap
    have h₁ := (D.hasFDerivAt.comp_hasDerivAt 0 (dr w)).const_add
      (Matrix.fromBlocks (blochProjector 0 0 0) 0 0 1)
    have h₂ := berryMatrix_deriv_mul _ _ _ _ 0 (dF w) (berryMatrix_deriv_adjoint _ _ 0 (dF w))
    have he : (fun t : ℝ => F (x + t • w) * (F (x + t • w))ᴴ) =
        fun t => Matrix.fromBlocks (blochProjector 0 0 0) 0 0 1 + D (r (x + t • w)) := by
      funext t
      exact (hproj _).trans (berryCartesianCarrierProjector_affine_on_sphere _
        (berryCartesianSphere_of_equation _ (berryStereographicInverse_equation b _)))
    rw [he] at h₂
    simpa [D] using h₁.unique h₂
  have dA (w : ℝ × ℝ) :
      HasDerivAt (fun t : ℝ => A (r (x + t • w))) (fderiv ℝ A (r x) (fderiv ℝ r x w)) 0 :=
    (hA.differentiable (by simp) (r x)).hasFDerivAt.comp_hasDerivAt_of_eq 0 (dr w) (by simp)
  have ddr (w z : ℝ × ℝ) :
      HasDerivAt (fun t : ℝ => fderiv ℝ r (x + t • w) z) (fderiv ℝ (fderiv ℝ r) x w z) 0 := by
    simpa only [map_zero, add_zero] using
      (chart_direction_deriv ((hr.fderiv_right (m := 1) (by simp)).differentiable (by simp) x)
      w).clm_apply (hasDerivAt_const 0 z)
  have ddF (w z : ℝ × ℝ) :
      HasDerivAt (fun t : ℝ => fderiv ℝ F (x + t • w) z) (fderiv ℝ (fderiv ℝ F) x w z) 0 := by
    simpa only [map_zero, add_zero] using
      (chart_direction_deriv ((hF.fderiv_right (m := 1) (by simp)).differentiable (by simp) x)
      w).clm_apply (hasDerivAt_const 0 z)
  have dcoef (w z : ℝ × ℝ) :
      HasDerivAt (fun t : ℝ => a.coefficient b (x + t • w) z)
        (fderiv ℝ (a.coefficient b) x w z) 0 := by
    simpa only [map_zero, add_zero] using
      (chart_direction_deriv ((a.smooth b).differentiable (by simp) x) w).clm_apply
        (hasDerivAt_const 0 z)
  let T (w z : ℝ × ℝ) := fderiv ℝ A (r x) (fderiv ℝ r x w) (fderiv ℝ r x z) +
    A (r x) (fderiv ℝ (fderiv ℝ r) x w z)
  have dterm (w z : ℝ × ℝ) :
      HasDerivAt (fun t : ℝ => A (r (x + t • w)) (fderiv ℝ r (x + t • w) z)) (T w z) 0 := by
    simpa [T, add_comm] using (dA w).clm_apply (ddr w z)
  have dcoeff (w z : ℝ × ℝ) :
      fderiv ℝ (a.coefficient b) x w z =
        (fderiv ℝ F x w)ᴴ * (fderiv ℝ F x z + A (r x) (fderiv ℝ r x z) * F x) +
        (F x)ᴴ * (fderiv ℝ (fderiv ℝ F) x w z + (T w z * F x +
          A (r x) (fderiv ℝ r x z) * fderiv ℝ F x w)) := by
    have h := berryMatrix_deriv_mul _ _ _ _ 0 (berryMatrix_deriv_adjoint _ _ 0 (dF w))
      ((ddF w z).add (berryMatrix_deriv_mul _ _ _ _ 0 (dterm w z) (dF w)))
    have he : (fun t : ℝ => a.coefficient b (x + t • w) z) =
        fun t => (F (x + t • w))ᴴ * (fderiv ℝ F (x + t • w) z +
          A (r (x + t • w)) (fderiv ℝ r (x + t • w) z) * F (x + t • w)) := by
      funext t
      rw [← ha]
      change _ + _ * _ * _ = _ * (_ + _ * _)
      rw [Matrix.mul_add, Matrix.mul_assoc]
      rfl
    change HasDerivAt (fun t => (F (x + t • w))ᴴ * (fderiv ℝ F (x + t • w) z +
      A (r (x + t • w)) (fderiv ℝ r (x + t • w) z) * F (x + t • w))) _ 0 at h
    rw [← he] at h
    simpa only [zero_smul, add_zero, Pi.add_apply] using (dcoef w z).unique h
  have hsymF := (hF.contDiffAt (x := x).isSymmSndFDerivAt (by simp)).eq u v
  have hsymr := (hr.contDiffAt (x := x).isSymmSndFDerivAt (by simp)).eq u v
  change fderiv ℝ (fderiv ℝ F) x u v = fderiv ℝ (fderiv ℝ F) x v u at hsymF
  change fderiv ℝ (fderiv ℝ r) x u v = fderiv ℝ (fderiv ℝ r) x v u at hsymr
  have hx := berryMatrix_deriv_orthonormal _ _ 0 (dF u) (fun t => hrot (x + t • u))
  have hy := berryMatrix_deriv_orthonormal _ _ 0 (dF v) (fun t => hrot (x + t • v))
  simp only [zero_smul, add_zero] at hx hy
  have hgauss := berryProjected_curvature_algebra (F x) X Y B C hx hy
    (hskew (r x) V) (hskew (r x) W)
  have hnorm := berryProjected_normal_algebra (F x) X Y B C (hrot x) hx hy
  let K := berryProjectedNormalMap (berryCartesianCarrierProjector (r x)) (A (r x))
  have hk (w : ℝ × ℝ) : K (fderiv ℝ r x w) =
      fderiv ℝ F x w * (F x)ᴴ + F x * (fderiv ℝ F x w)ᴴ +
        (1 - F x * (F x)ᴴ) * A (r x) (fderiv ℝ r x w) := by
    change berryCarrierProjectorDifferential (fderiv ℝ r x w) +
      (1 - berryCartesianCarrierProjector (r x)) * _ = _
    rw [dP, hproj]
    rfl
  have hn : (X + B * F x)ᴴ * (1 - F x * (F x)ᴴ) * (Y + C * F x) -
      (Y + C * F x)ᴴ * (1 - F x * (F x)ᴴ) * (X + B * F x) =
        (F x)ᴴ * ((K V)ᴴ * K W - (K W)ᴴ * K V) * F x := by
    rw [show K V = _ from hk u, show K W = _ from hk v]
    exact hnorm
  have hcoef (w : ℝ × ℝ) : a.coefficient b x w = (F x)ᴴ *
      (fderiv ℝ F x w + A (r x) (fderiv ℝ r x w) * F x) := by
    rw [← ha]
    change _ + _ * _ * _ = _ * (_ + _ * _)
    rw [Matrix.mul_add, Matrix.mul_assoc]
    rfl
  change a.curvature b x u v = (F x)ᴴ * (berryProjectedAmbientForm
    (berryCartesianCarrierProjector (r x)) (A (r x)) (fderiv ℝ A (r x)) V W) * F x
  unfold BerryStereographicConnection.curvature
  rw [dcoeff u v, dcoeff v u, hcoef, hcoef]
  change _ = (F x)ᴴ * (fderiv ℝ A (r x) V W - fderiv ℝ A (r x) W V +
    B * C - C * B + (K V)ᴴ * K W - (K W)ᴴ * K V) * F x
  dsimp only at hgauss
  have hg := congrArg (fun M => (F x)ᴴ *
    (fderiv ℝ A (r x) V W - fderiv ℝ A (r x) W V) * F x + M) hgauss
  have hrhs : (F x)ᴴ * (B * C - C * B) * F x +
      (X + B * F x)ᴴ * (1 - F x * (F x)ᴴ) * (Y + C * F x) -
        (Y + C * F x)ᴴ * (1 - F x * (F x)ᴴ) * (X + B * F x) =
      (F x)ᴴ * (B * C - C * B) * F x + (F x)ᴴ * ((K V)ᴴ * K W - (K W)ᴴ * K V) * F x := by
    rw [add_sub_assoc, hn]
  rw [hrhs] at hg
  dsimp only [T]
  rw [hsymF, hsymr]
  convert hg using 1 <;>
    simp only [X, Y, B, C, V, W, Matrix.mul_add, Matrix.add_mul,
      Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_assoc] <;> abel

private theorem meridian_tangent (θ φ : ℝ) :
    berryCartesianDot (berryTheta_sphere θ φ) (berryTheta_meridian θ φ) = 0 := by
  rw [berryCartesianDot_apply]
  simp only [berryTheta_sphere, berryTheta_meridian]
  linear_combination Real.sin θ * Real.cos θ * (Real.sin_sq_add_cos_sq φ)

/-- Select the north chart except at its excluded pole. -/
def berryPolarChart (θ φ : ℝ) : Bool :=
  open Classical in
  if berryTheta_sphere θ φ ∈ berryCartesianChart false then false else true

private theorem berryPolarChart_mem (θ φ : ℝ) :
    berryTheta_sphere θ φ ∈ berryCartesianChart (berryPolarChart θ φ) := by
  unfold berryPolarChart
  split
  · assumption
  · rename_i hn
    obtain ⟨b, hb⟩ := Set.mem_iUnion.mp
      (berryCartesianChart_cover (berryTheta_sphere_mem_cartesian θ φ))
    cases b
    · exact (hn hb).elim
    · exact hb

/-- The chart formula on the oriented unit meridian and longitude directions.
The directions are pulled back separately, so this also works at the poles. -/
def BerryStereographicConnection.polarDensity (a : BerryStereographicConnection)
    (b : Bool) (θ φ : ℝ) : ℝ :=
  let p := berryTheta_sphere θ φ
  let D := fderiv ℝ (berryStereographicCoordinates b) p
  ‖a.curvature b (berryStereographicCoordinates b p)
    (D (berryTheta_meridian θ φ)) (D (berryTheta_unit_longitude φ))‖ ^ 2

/-- In either chart containing the point, the curvature norm is the round
sphere density. In particular the two charts give the same norm on overlaps. -/
theorem BerryStereographicConnection.polarDensity_eq_projected
    (a : BerryStereographicConnection)
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A) (hskew : ∀ p v, (A p v)ᴴ = -A p v)
    (ha : ∀ b x w, berryStereographicProjectedCoefficient A b x w = a.coefficient b x w)
    (b : Bool) (θ φ : ℝ) (hb : berryTheta_sphere θ φ ∈ berryCartesianChart b) :
    a.polarDensity b θ φ =
      berryAmbientDensity (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A)))
        (berrySphericalUnit θ φ) := by
  let p := berryTheta_sphere θ φ
  let q : BlochSphere := ⟨p, berryCartesianSphere_equation p
    (berryTheta_sphere_mem_cartesian θ φ)⟩
  let x := berryStereographicCoordinates b p
  let D := fderiv ℝ (berryStereographicCoordinates b) p
  let F := berryCartesianCarrierFrame b p
  let V := berryTheta_meridian θ φ
  let W := berryTheta_unit_longitude φ
  have hV : berryCartesianDot p V = 0 := meridian_tangent θ φ
  have hW : berryCartesianDot p W = 0 := by
    rw [berryCartesianDot_apply]
    simp only [p, W, berryTheta_sphere, berryTheta_unit_longitude]
    ring
  have hx : berryStereographicInverse b x = p :=
    berryStereographicInverse_coordinates b q hb
  have hu : fderiv ℝ (berryStereographicInverse b) x (D V) = V :=
    berryStereographicInverse_fderiv_coordinates b q hb V hV
  have hv : fderiv ℝ (berryStereographicInverse b) x (D W) = W :=
    berryStereographicInverse_fderiv_coordinates b q hb W hW
  have hcurv := a.curvature_eq_projected A hA hskew ha b x (D V) (D W)
  dsimp only at hcurv
  rw [hu, hv] at hcurv
  simp only [berryStereographicReferenceFrame, hx] at hcurv
  have hP : berryCartesianCarrierProjector p = berryCarrierProjector (berrySphericalUnit θ φ) := by
    simp [berryCartesianCarrierProjector, berryCarrierProjector, p,
      ← berrySphericalUnit_eq_berryTheta_sphere]
  change ‖a.curvature b x (D V) (D W)‖ ^ 2 = _
  rw [hcurv, hP, berryAmbientDensity,
    berryAmbientDual_polar _ (berryProjectedSphereForm_alternating A _)]
  have hform : berryProjectedSphereForm A (fderiv ℝ A) (berrySphericalUnit θ φ) V W =
    berryProjectedAmbientForm (berryCarrierProjector (berrySphericalUnit θ φ)) (A p)
      (fderiv ℝ A p) V W := by
    simp only [berryProjectedSphereForm, p, berrySphericalUnit_eq_berryTheta_sphere]
  rw [hform, ← hP, ← berryCartesianCarrierFrame_projector b q hb]
  exact berryFrobenius_compress_eq_project F _ (berryCartesianCarrierFrame_orthonormal b q hb)

/-- Yang--Mills energy computed from the chart coefficients, using the round
area element and the north chart wherever it is defined. -/
def BerryStereographicConnection.energy (a : BerryStereographicConnection) : ℝ :=
  ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
    Real.sin θ * a.polarDensity (berryPolarChart θ φ) θ φ

theorem BerryStereographicConnection.energy_eq_projected
    (a : BerryStereographicConnection)
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A) (hskew : ∀ p v, (A p v)ᴴ = -A p v)
    (ha : ∀ b x w, berryStereographicProjectedCoefficient A b x w = a.coefficient b x w) :
    a.energy =
      ∫ v, berryAmbientDensity (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v
        ∂berryRoundArea := by
  obtain ⟨he, hde⟩ := berryAmbientSmooth_entries A hA
  rw [berryRoundArea_integral_polar _
    (berryAmbientDensity_continuous _ (berryAmbientDual_entry_continuous _
      (berryProjectedSphereForm_entry_continuous A (fderiv ℝ A) he hde)))]
  unfold BerryStereographicConnection.energy
  apply intervalIntegral.integral_congr
  intro φ _
  apply intervalIntegral.integral_congr
  intro θ _
  beta_reduce
  apply congrArg (Real.sin θ * ·)
  exact a.polarDensity_eq_projected A hA hskew ha _ θ φ (berryPolarChart_mem θ φ)

/-- The meridian coefficient in the polar carrier frame. Transfer the
tensorial difference from the stereographic reference, then add the reference
coefficient in the polar frame. -/
def BerryStereographicConnection.polarMeridian (a : BerryStereographicConnection)
    (φ θ : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  let b := berryPolarChart θ φ
  let p := berryTheta_sphere θ φ
  let x := berryStereographicCoordinates b p
  let w := fderiv ℝ (berryStereographicCoordinates b) p (berryTheta_meridian θ φ)
  let F := berryCartesianCarrierFrame b p
  let G := BerryBundle.polarCarrierFrame θ φ
  let W := Fᴴ * G
  Gᴴ * BerryBundle.polarCarrierTheta θ φ +
    Wᴴ * (a.coefficient b x w - berryStereographicReference b x w) * W

set_option maxHeartbeats 600000 in
theorem BerryStereographicConnection.polarMeridian_eq_projected
    (a : BerryStereographicConnection)
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (ha : ∀ b x w, berryStereographicProjectedCoefficient A b x w = a.coefficient b x w)
    (φ θ : ℝ) : a.polarMeridian φ θ = berryProjectedPolarMeridian A φ θ := by
  let b := berryPolarChart θ φ
  let p := berryTheta_sphere θ φ
  let x := berryStereographicCoordinates b p
  let v := berryTheta_meridian θ φ
  let w := fderiv ℝ (berryStereographicCoordinates b) p v
  let F := berryCartesianCarrierFrame b p
  let G := BerryBundle.polarCarrierFrame θ φ
  let W := Fᴴ * G
  let q : BlochSphere := ⟨p, berryCartesianSphere_equation p
    (berryTheta_sphere_mem_cartesian θ φ)⟩
  have hb : p ∈ berryCartesianChart b := berryPolarChart_mem θ φ
  have hx : berryStereographicInverse b x = p := berryStereographicInverse_coordinates b q hb
  have hw : fderiv ℝ (berryStereographicInverse b) x w = v :=
    berryStereographicInverse_fderiv_coordinates b q hb v (meridian_tangent θ φ)
  have hc := ha b x w
  simp only [berryStereographicProjectedCoefficient, berryStereographicReferenceFrame, hx, hw] at hc
  have hdiff : a.coefficient b x w - berryStereographicReference b x w = Fᴴ * A p v * F := by
    rw [← hc]
    abel
  have hG : G = F * W := (berryCartesianCarrierFrame_polar_change b θ φ hb).1
  change Gᴴ * BerryBundle.polarCarrierTheta θ φ +
    Wᴴ * (a.coefficient b x w - berryStereographicReference b x w) * W =
    Gᴴ * (BerryBundle.polarCarrierTheta θ φ + A p v * G)
  rw [hdiff, Matrix.mul_add]
  congr 1
  conv_rhs => rw [hG]
  simp only [Matrix.conjTranspose_mul, Matrix.mul_assoc]

/-- Smooth unitary chart connections have regular meridian transport. If the
two-meridian loop has the prescribed central holonomy, their chart energy is
strictly above the threshold. Neither the statement nor its ODE refers to an
ambient lift. -/
theorem BerryStereographicConnection.transport_and_central_bound
    (a : BerryStereographicConnection) :
    ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2)
        (Set.Icc (-1 : ℝ) (2 * Real.pi + 1) ×ˢ Set.Icc (0 : ℝ) Real.pi) ∧
      (∀ φ ∈ Set.Icc (-1 : ℝ) (2 * Real.pi + 1), p φ 0 = 1 ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
          HasDerivAt (p φ) (-(a.polarMeridian φ θ * p φ θ)) θ) ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1)) ∧
      ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
          Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
        Real.pi + Real.pi * (431 / 432) < a.energy) := by
  obtain ⟨A, hA, hs, hc⟩ := a.ambient_realization
  obtain ⟨p, hcont, hp, hbound⟩ :=
    berryProjectedSmooth_transport_and_central_bound A hA (fun θ φ => hs (berryTheta_sphere θ φ))
  simp_rw [← a.polarMeridian_eq_projected A hc] at hp
  rw [← a.energy_eq_projected A hA hs hc] at hbound
  exact ⟨p, hcont, hp, hbound⟩

theorem berryMeridian_pole_frames (φ ψ : ℝ) :
    BerryBundle.polarCarrierFrame 0 φ = BerryBundle.polarCarrierFrame 0 ψ ∧
      BerryBundle.polarCarrierFrame Real.pi φ = BerryBundle.polarCarrierFrame Real.pi ψ := by
  constructor <;> (ext i j; cases i <;>
    simp [BerryBundle.polarCarrierFrame, BerryBundle.polarCutFrame_north,
      BerryBundle.polarCutFrame_south])

/-- In the common south-pole frame, composing the forward transport at
longitude `π` with the inverse at `0` needs no gauge factor. -/
theorem berryMeridian_loop_product (P Q : Matrix (Fin 432) (Fin 432) ℂ) :
    (BerryBundle.polarCarrierFrame Real.pi 0 * P)ᴴ *
        (BerryBundle.polarCarrierFrame Real.pi Real.pi * Q) = Pᴴ * Q := by
  rw [(berryMeridian_pole_frames Real.pi 0).2, Matrix.conjTranspose_mul, Matrix.mul_assoc,
    ← Matrix.mul_assoc (BerryBundle.polarCarrierFrame Real.pi 0)ᴴ,
    BerryBundle.polarCarrierFrame_orthonormal, Matrix.one_mul]

/-- The bound holds for any solutions on the two meridians, not only the
particular transport family used to prove existence. -/
theorem BerryStereographicConnection.central_energy_strict
    (a : BerryStereographicConnection) (p₀ pπ : ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (h₀ : p₀ 0 = 1) (hπ : pπ 0 = 1)
    (hp₀ : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt p₀ (-(a.polarMeridian 0 θ * p₀ θ)) θ)
    (hpπ : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt pπ (-(a.polarMeridian Real.pi θ * pπ θ)) θ)
    (hloop : (p₀ Real.pi)ᴴ * pπ Real.pi =
      Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1) :
    Real.pi + Real.pi * (431 / 432) < a.energy := by
  obtain ⟨p, _, hp, hbound⟩ := a.transport_and_central_bound
  obtain ⟨A, _, hs, hc⟩ := a.ambient_realization
  have hskew (φ θ : ℝ) : (a.polarMeridian φ θ)ᴴ = -a.polarMeridian φ θ := by
    rw [a.polarMeridian_eq_projected A hc]
    simpa only [berryProjectedPolarMeridian, Matrix.mul_add, Matrix.mul_assoc] using
      (BerryBundle.polarCarrierFrame_perturbed_skew θ φ
      (A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ))
      (A (berryTheta_sphere θ φ) (berryTheta_longitude θ φ))
      (hs _ _) (hs _ _)).1
  have hend (φ : ℝ) (hφ : φ ∈ Set.Icc (-1 : ℝ) (2 * Real.pi + 1))
      (r : ℝ → Matrix (Fin 432) (Fin 432) ℂ) (hr : r 0 = 1)
      (hd : ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
        HasDerivAt r (-(a.polarMeridian φ θ * r θ)) θ) : p φ Real.pi = r Real.pi := by
    obtain ⟨hstart, hd', hu⟩ := hp φ hφ
    rw [← Set.uIcc_of_le Real.pi_pos.le] at hd hd'
    exact berryLocal_transport_unique (p φ) r (a.polarMeridian φ) 0 Real.pi hd' hd
      (fun θ _ => hskew φ θ) (hstart.trans hr.symm) (by simp [hstart]) (hu _ ⟨Real.pi_pos.le, le_rfl⟩)
  apply hbound
  rw [hend 0 ⟨by norm_num, by linarith [Real.pi_pos]⟩ p₀ h₀ hp₀,
    hend Real.pi ⟨by linarith [Real.pi_pos], by linarith [Real.pi_pos]⟩ pπ hπ hpπ]
  exact hloop

end CHO
