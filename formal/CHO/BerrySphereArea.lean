module

public import CHO.BerryPolarEnergy
public import CHO.BerryLatitudeEnergy
public import Mathlib.Analysis.SpecialFunctions.PolarCoord
public import Mathlib.MeasureTheory.Constructions.HaarToSphere
public import Mathlib.MeasureTheory.Function.Jacobian
public import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
public import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls

@[expose] public section

noncomputable section
open scoped Interval Matrix Pointwise
open MeasureTheory
namespace CHO

/-- The unit sphere with the surface measure induced from Euclidean volume. -/
abbrev BerryRoundSphere := Metric.sphere (0 : EuclideanSpace ℝ (Fin 3)) 1

def berryRoundArea : Measure BerryRoundSphere :=
  (volume : Measure (EuclideanSpace ℝ (Fin 3))).toSphere

/-- Sphere area is three times the Euclidean volume of the cone of radii
between zero and one. -/
theorem berryRoundArea_cone (s : Set BerryRoundSphere) (hs : MeasurableSet s) :
    berryRoundArea s = 3 * volume (Set.Ioo (0 : ℝ) 1 •
      ((Subtype.val : BerryRoundSphere → EuclideanSpace ℝ (Fin 3)) '' s)) := by
  simpa [berryRoundArea] using
    (Measure.toSphere_apply' (volume : Measure (EuclideanSpace ℝ (Fin 3))) hs)

/-- The actual Euclidean sphere measure has total area `4π`. -/
theorem berryRoundArea_univ :
    berryRoundArea.real Set.univ = 4 * Real.pi := by
  rw [berryRoundArea, Measure.toSphere_real_apply_univ]
  simp [measureReal_def, EuclideanSpace.volume_ball_fin_three]
  rw [ENNReal.toReal_ofReal (by positivity)]
  ring

/-- The angular weight used in the energy bound has the same total mass. -/
theorem berryPolarArea_total :
    (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ) =
      berryRoundArea.real Set.univ := by
  have hsin : (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ) = 2 := by
    calc
      (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ) = ∫ _ in (-1 : ℝ)..1, (1 : ℝ) := by
        simpa only [smul_eq_mul, mul_one] using
          berryTheta_integral_substitution (fun _ : ℝ => (1 : ℝ)) continuous_const
      _ = 2 := by norm_num [intervalIntegral.integral_const]
  rw [berryRoundArea_univ, hsin]
  simp [intervalIntegral.integral_const]
  ring

/-- Constant densities integrate identically in the angular formula and on
the Euclidean sphere measure. -/
theorem berryRoundArea_constant (c : ℝ) :
    (∫ _ : BerryRoundSphere, c ∂berryRoundArea) =
      ∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * c := by
  have hsin : (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ) = 2 := by
    calc
      (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ) = ∫ _ in (-1 : ℝ)..1, (1 : ℝ) := by
        simpa only [smul_eq_mul, mul_one] using
          berryTheta_integral_substitution (fun _ : ℝ => (1 : ℝ)) continuous_const
      _ = 2 := by norm_num [intervalIntegral.integral_const]
  rw [MeasureTheory.integral_const, berryRoundArea_univ]
  simp [intervalIntegral.integral_mul_const, hsin, intervalIntegral.integral_const, smul_eq_mul]
  ring

section
open scoped Matrix.Norms.Frobenius

/-- The sparse unit-flux curvature density integrates to `π` against the
actual Euclidean sphere measure. -/
theorem berryRoundArea_sparse_energy :
    (∫ _ : BerryRoundSphere, ‖berrySparseCurvatureMatrix (n := 431)‖ ^ 2
      ∂berryRoundArea) = Real.pi := by
  rw [MeasureTheory.integral_const, berryRoundArea_univ, berrySparseCurvatureMatrix_norm_sq]
  simp [smul_eq_mul]
  ring

end

/-- The Jacobian of the three-dimensional spherical-coordinate map. -/
def berrySphericalJacobian (r θ φ : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![Real.sin θ * Real.cos φ, r * Real.cos θ * Real.cos φ, -r * Real.sin θ * Real.sin φ;
    Real.sin θ * Real.sin φ, r * Real.cos θ * Real.sin φ, r * Real.sin θ * Real.cos φ;
    Real.cos θ, -r * Real.sin θ, 0]

/-- The spherical-coordinate map on radius, colatitude, and longitude. -/
def berrySphericalMap (p : Fin 3 → ℝ) : Fin 3 → ℝ :=
  ![p 0 * Real.sin (p 1) * Real.cos (p 2),
    p 0 * Real.sin (p 1) * Real.sin (p 2),
    p 0 * Real.cos (p 1)]

/-- The unit-radius spherical coordinate vector. -/
def berrySphericalUnitVector (θ φ : ℝ) : EuclideanSpace ℝ (Fin 3) :=
  WithLp.toLp 2 (berrySphericalMap ![(1 : ℝ), θ, φ])

theorem berrySphericalUnitVector_norm (θ φ : ℝ) :
    ‖berrySphericalUnitVector θ φ‖ = 1 := by
  have hsq : ‖berrySphericalUnitVector θ φ‖ ^ 2 = 1 := by
    rw [EuclideanSpace.real_norm_sq_eq]
    simp [berrySphericalUnitVector, berrySphericalMap, Fin.sum_univ_three]
    have ht := Real.sin_sq_add_cos_sq θ
    have hp := Real.sin_sq_add_cos_sq φ
    linear_combination (Real.sin θ) ^ 2 * hp + ht
  nlinarith [norm_nonneg (berrySphericalUnitVector θ φ)]

def berrySphericalUnit (θ φ : ℝ) : BerryRoundSphere :=
  ⟨berrySphericalUnitVector θ φ, by
    simpa [Metric.mem_sphere, dist_zero_right] using berrySphericalUnitVector_norm θ φ⟩

theorem berrySphericalMap_toLp_smul_unit (p : Fin 3 → ℝ) :
    WithLp.toLp 2 (berrySphericalMap p) =
      p 0 • berrySphericalUnitVector (p 1) (p 2) := by
  ext i
  fin_cases i <;> simp [berrySphericalUnitVector, berrySphericalMap, mul_assoc]

theorem berrySphericalMap_toLp_norm (p : Fin 3 → ℝ) :
    ‖WithLp.toLp 2 (berrySphericalMap p)‖ = |p 0| := by
  rw [berrySphericalMap_toLp_smul_unit, norm_smul, berrySphericalUnitVector_norm]
  simp [Real.norm_eq_abs]

def berrySphericalDerivative (p : Fin 3 → ℝ) :
    (Fin 3 → ℝ) →L[ℝ] (Fin 3 → ℝ) :=
  (Matrix.toLin' (berrySphericalJacobian (p 0) (p 1) (p 2))).toContinuousLinearMap

/-- The displayed Jacobian is the derivative of the spherical map. -/
theorem berrySphericalMap_hasFDerivAt (p : Fin 3 → ℝ) :
    HasFDerivAt berrySphericalMap (berrySphericalDerivative p) p := by
  have hr := hasFDerivAt_apply (𝕜 := ℝ) 0 p
  have ht := hasFDerivAt_apply (𝕜 := ℝ) 1 p
  have hp := hasFDerivAt_apply (𝕜 := ℝ) 2 p
  have hst := (Real.hasDerivAt_sin (p 1)).comp_hasFDerivAt p ht
  have hct := (Real.hasDerivAt_cos (p 1)).comp_hasFDerivAt p ht
  have hsp := (Real.hasDerivAt_sin (p 2)).comp_hasFDerivAt p hp
  have hcp := (Real.hasDerivAt_cos (p 2)).comp_hasFDerivAt p hp
  apply hasFDerivAt_pi'.2
  intro i
  fin_cases i
  · convert (hr.mul hst).mul hcp using 1
    · funext x
      simp [berrySphericalMap]
    · ext v
      simp [berrySphericalDerivative, berrySphericalJacobian, Matrix.toLin'_apply,
        Matrix.vecHead, Matrix.vecTail]
      ring
  · convert (hr.mul hst).mul hsp using 1
    · funext x
      simp [berrySphericalMap]
    · ext v
      simp [berrySphericalDerivative, berrySphericalJacobian, Matrix.toLin'_apply,
        Matrix.vecHead, Matrix.vecTail]
      ring
  · convert hr.mul hct using 1
    · funext x
      simp [berrySphericalMap]
    · ext v
      simp [berrySphericalDerivative, berrySphericalJacobian, Matrix.toLin'_apply,
        Matrix.vecHead, Matrix.vecTail]
      ring

theorem berrySphericalJacobian_det (r θ φ : ℝ) :
    (berrySphericalJacobian r θ φ).det = r ^ 2 * Real.sin θ := by
  have ht := Real.sin_sq_add_cos_sq θ
  have hp := Real.sin_sq_add_cos_sq φ
  simp [berrySphericalJacobian, Matrix.det_fin_three]
  linear_combination r ^ 2 * Real.sin θ *
      (Real.sin φ ^ 2 + Real.cos φ ^ 2) * ht + r ^ 2 * Real.sin θ * hp

theorem berrySphericalDerivative_det (p : Fin 3 → ℝ) :
    (berrySphericalDerivative p).det = p 0 ^ 2 * Real.sin (p 1) := by
  simp [berrySphericalDerivative, LinearMap.det_toContinuousLinearMap, LinearMap.det_toLin',
    berrySphericalJacobian_det]

/-- The standard open spherical-coordinate domain, excluding poles and a
longitude cut. -/
def berrySphericalDomain : Set (Fin 3 → ℝ) :=
  {p | 0 < p 0 ∧ p 1 ∈ Set.Ioo 0 Real.pi ∧ p 2 ∈ Set.Ioo (-Real.pi) Real.pi}

theorem berrySphericalDomain_measurable : MeasurableSet berrySphericalDomain := by
  unfold berrySphericalDomain
  measurability

/-- Spherical coordinates are injective on the standard open domain. -/
theorem berrySphericalMap_injOn : Set.InjOn berrySphericalMap berrySphericalDomain := by
  intro p hp q hq heq
  rcases hp with ⟨hpr, hpθ, hpφ⟩
  rcases hq with ⟨hqr, hqθ, hqφ⟩
  have hps : 0 < p 0 * Real.sin (p 1) :=
    mul_pos hpr (Real.sin_pos_of_pos_of_lt_pi hpθ.1 hpθ.2)
  have hqs : 0 < q 0 * Real.sin (q 1) :=
    mul_pos hqr (Real.sin_pos_of_pos_of_lt_pi hqθ.1 hqθ.2)
  have hxy : polarCoord.symm (p 0 * Real.sin (p 1), p 2) =
      polarCoord.symm (q 0 * Real.sin (q 1), q 2) := by
    apply Prod.ext
    · have h := congrFun heq 0
      simpa [berrySphericalMap, polarCoord] using h
    · have h := congrFun heq 1
      simpa [berrySphericalMap, polarCoord] using h
  have hpair : (p 0 * Real.sin (p 1), p 2) =
      (q 0 * Real.sin (q 1), q 2) :=
    polarCoord.symm.injOn
      (show (p 0 * Real.sin (p 1), p 2) ∈ polarCoord.symm.source from ⟨hps, hpφ⟩)
      (show (q 0 * Real.sin (q 1), q 2) ∈ polarCoord.symm.source from ⟨hqs, hqφ⟩) hxy
  have hs : p 0 * Real.sin (p 1) = q 0 * Real.sin (q 1) := congrArg Prod.fst hpair
  have hφ : p 2 = q 2 := congrArg Prod.snd hpair
  have hz : p 0 * Real.cos (p 1) = q 0 * Real.cos (q 1) := by
    have h := congrFun heq 2
    simpa [berrySphericalMap] using h
  have hn (a b : ℝ) : (a * Real.sin b) ^ 2 + (a * Real.cos b) ^ 2 = a ^ 2 := by
    linear_combination a ^ 2 * Real.sin_sq_add_cos_sq b
  have hr2 : p 0 ^ 2 = q 0 ^ 2 := by
    rw [← hn (p 0) (p 1), ← hn (q 0) (q 1), hs, hz]
  have hr : p 0 = q 0 := (sq_eq_sq₀ hpr.le hqr.le).mp hr2
  rw [hr] at hz
  have hcos : Real.cos (p 1) = Real.cos (q 1) :=
    mul_left_cancel₀ (ne_of_gt hqr) hz
  have hθ : p 1 = q 1 := Real.injOn_cos ⟨hpθ.1.le, hpθ.2.le⟩
    ⟨hqθ.1.le, hqθ.2.le⟩ hcos
  funext i
  fin_cases i <;> assumption

/-- Every point away from the plane `y = 0` lies in the standard spherical
chart. The omitted plane contains the longitude cut and the polar axis. -/
theorem berrySphericalMap_mem_image_of_y_ne_zero (x : Fin 3 → ℝ) (hy : x 1 ≠ 0) :
    x ∈ berrySphericalMap '' berrySphericalDomain := by
  have hsource : (x 0, x 1) ∈ polarCoord.source := by
    change 0 < x 0 ∨ x 1 ≠ 0
    exact Or.inr hy
  let a := polarCoord (x 0, x 1)
  have ha : a ∈ polarCoord.target := polarCoord.map_source hsource
  have hainv : polarCoord.symm a = (x 0, x 1) := polarCoord.left_inv hsource
  have hsource' : (x 2, a.1) ∈ polarCoord.source := by
    change 0 < x 2 ∨ a.1 ≠ 0
    exact Or.inr (ne_of_gt ha.1)
  let b := polarCoord (x 2, a.1)
  have hb : b ∈ polarCoord.target := polarCoord.map_source hsource'
  have hbinv : polarCoord.symm b = (x 2, a.1) := polarCoord.left_inv hsource'
  have hax : a.1 * Real.cos a.2 = x 0 := by
    simpa [polarCoord] using congrArg Prod.fst hainv
  have hay : a.1 * Real.sin a.2 = x 1 := by
    simpa [polarCoord] using congrArg Prod.snd hainv
  have hbz : b.1 * Real.cos b.2 = x 2 := by
    simpa [polarCoord] using congrArg Prod.fst hbinv
  have hbr : b.1 * Real.sin b.2 = a.1 := by
    simpa [polarCoord] using congrArg Prod.snd hbinv
  have hsin : 0 < Real.sin b.2 := by
    have h := ha.1
    rw [← hbr] at h
    exact pos_of_mul_pos_right h hb.1.le
  have hbθ : b.2 ∈ Set.Ioo 0 Real.pi := by
    refine ⟨?_, hb.2.2⟩
    by_contra h
    have hnonpos := Real.sin_nonpos_of_nonpos_of_neg_pi_le (le_of_not_gt h) hb.2.1.le
    linarith
  refine ⟨![b.1, b.2, a.2], ⟨hb.1, hbθ, ha.2⟩, ?_⟩
  funext i
  fin_cases i
  · simpa [berrySphericalMap, hbr] using hax
  · simpa [berrySphericalMap, hbr] using hay
  · simpa [berrySphericalMap] using hbz

/-- The standard spherical chart covers Euclidean space up to a null set. -/
theorem berrySphericalMap_image_ae_univ :
    berrySphericalMap '' berrySphericalDomain =ᵐ[volume] Set.univ := by
  apply ae_eq_univ.mpr
  have hnull : (volume : Measure (Fin 3 → ℝ)) {x | x 1 = 0} = 0 := by
    exact Measure.pi_hyperplane (fun _ : Fin 3 => (volume : Measure ℝ)) 1 0
  apply measure_mono_null _ hnull
  intro x hx
  by_contra hy
  exact hx (berrySphericalMap_mem_image_of_y_ne_zero x hy)

/-- The great-circle plane containing the chart cut has zero sphere area. -/
theorem berryRoundArea_y_zero :
    berryRoundArea {p : BerryRoundSphere | p.1 1 = 0} = 0 := by
  let H : Set (EuclideanSpace ℝ (Fin 3)) := {v | v 1 = 0}
  have hH : MeasurableSet H := by
    exact (isClosed_eq (PiLp.continuous_apply 2 _ 1) continuous_const).measurableSet
  have hHnull : (volume : Measure (EuclideanSpace ℝ (Fin 3))) H = 0 := by
    rw [← (PiLp.volume_preserving_toLp (Fin 3)).measure_preimage hH.nullMeasurableSet]
    exact Measure.pi_hyperplane (fun _ : Fin 3 => (volume : Measure ℝ)) 1 0
  have hs : MeasurableSet {p : BerryRoundSphere | p.1 1 = 0} :=
    hH.preimage measurable_subtype_coe
  rw [berryRoundArea_cone _ hs]
  have hcone : Set.Ioo (0 : ℝ) 1 •
      ((Subtype.val : BerryRoundSphere → EuclideanSpace ℝ (Fin 3)) ''
        {p : BerryRoundSphere | p.1 1 = 0}) ⊆ H := by
    rintro _ ⟨r, _, v, ⟨p, hp, rfl⟩, rfl⟩
    change (r • p.1) 1 = 0
    change p.1 1 = 0 at hp
    simp [hp]
  rw [measure_mono_null hcone hHnull, mul_zero]

/-- Away from the cut plane, every sphere point has standard spherical
coordinates of unit radius. -/
theorem berrySphericalUnit_surjective_off_cut (v : BerryRoundSphere) (hy : v.1 1 ≠ 0) :
    ∃ θ ∈ Set.Ioo 0 Real.pi, ∃ φ ∈ Set.Ioo (-Real.pi) Real.pi,
      berrySphericalUnit θ φ = v := by
  let x : Fin 3 → ℝ := WithLp.ofLp v.1
  have hx : x 1 ≠ 0 := hy
  obtain ⟨p, hp, he⟩ := berrySphericalMap_mem_image_of_y_ne_zero x hx
  have he' : WithLp.toLp 2 (berrySphericalMap p) = v.1 := by
    rw [he]
  have hv : ‖v.1‖ = 1 := by simp
  have hn := congrArg norm he'
  rw [berrySphericalMap_toLp_norm, hv, abs_of_pos hp.1] at hn
  refine ⟨p 1, hp.2.1, p 2, hp.2.2, ?_⟩
  apply Subtype.ext
  rw [berrySphericalMap_toLp_smul_unit, hn, one_smul] at he'
  exact he'

/-- Almost every sphere point is represented in the open angular chart. -/
theorem berrySphericalUnit_ae_surjective :
    ∀ᵐ v ∂berryRoundArea,
      ∃ θ ∈ Set.Ioo 0 Real.pi, ∃ φ ∈ Set.Ioo (-Real.pi) Real.pi,
        berrySphericalUnit θ φ = v := by
  have h : ∀ᵐ v ∂berryRoundArea, v.1 1 ≠ 0 := by
    rw [ae_iff]
    simpa using berryRoundArea_y_zero
  filter_upwards [h] with v hv
  exact berrySphericalUnit_surjective_off_cut v hv

/-- The unit-radius chart is injective on the open angular rectangle. -/
theorem berrySphericalUnit_injOn :
    Set.InjOn (fun z : ℝ × ℝ => berrySphericalUnit z.1 z.2)
      (Set.Ioo 0 Real.pi ×ˢ Set.Ioo (-Real.pi) Real.pi) := by
  intro a ha b hb heq
  have he : berrySphericalMap ![(1 : ℝ), a.1, a.2] =
      berrySphericalMap ![(1 : ℝ), b.1, b.2] := by
    have h := congrArg (fun v : BerryRoundSphere => WithLp.ofLp v.1) heq
    simpa [berrySphericalUnit, berrySphericalUnitVector] using h
  have hm := berrySphericalMap_injOn
    (show ![(1 : ℝ), a.1, a.2] ∈ berrySphericalDomain from ⟨by norm_num, ha.1, ha.2⟩)
    (show ![(1 : ℝ), b.1, b.2] ∈ berrySphericalDomain from ⟨by norm_num, hb.1, hb.2⟩) he
  apply Prod.ext
  · simpa using congrFun hm 1
  · simpa using congrFun hm 2

/-- The unit-radius angular chart is continuous. -/
theorem berrySphericalUnit_continuous :
    Continuous (fun z : ℝ × ℝ => berrySphericalUnit z.1 z.2) := by
  have hmap : Continuous berrySphericalMap :=
    continuous_iff_continuousAt.mpr (fun p => (berrySphericalMap_hasFDerivAt p).continuousAt)
  have hcoords : Continuous (fun z : ℝ × ℝ => ![(1 : ℝ), z.1, z.2]) := by
    apply continuous_pi
    intro i
    fin_cases i
    · simpa using (continuous_const : Continuous (fun _ : ℝ × ℝ => (1 : ℝ)))
    · simpa using (continuous_fst : Continuous (fun z : ℝ × ℝ => z.1))
    · simpa using (continuous_snd : Continuous (fun z : ℝ × ℝ => z.2))
  have hto : Continuous (WithLp.toLp 2 : (Fin 3 → ℝ) → EuclideanSpace ℝ (Fin 3)) :=
    PiLp.continuous_toLp 2 (fun _ : Fin 3 => ℝ)
  have h := hto.comp (hmap.comp hcoords)
  exact h.subtype_mk _

def berrySphereChart : Set BerryRoundSphere :=
  (fun z : ℝ × ℝ => berrySphericalUnit z.1 z.2) ''
    (Set.Ioo 0 Real.pi ×ˢ Set.Ioo (-Real.pi) Real.pi)

theorem berrySphereChart_measurable : MeasurableSet berrySphereChart :=
  (measurableSet_Ioo.prod measurableSet_Ioo).image_of_continuousOn_injOn
    berrySphericalUnit_continuous.continuousOn berrySphericalUnit_injOn

/-- The angular chart covers the sphere except for an area-null set. -/
theorem berrySphereChart_ae_univ : berrySphereChart =ᵐ[berryRoundArea] Set.univ := by
  have h : ∀ᵐ v ∂berryRoundArea, v ∈ berrySphereChart := by
    filter_upwards [berrySphericalUnit_ae_surjective] with v hv
    obtain ⟨θ, hθ, φ, hφ, he⟩ := hv
    exact ⟨(θ, φ), ⟨hθ, hφ⟩, he⟩
  exact ae_eq_univ.mpr ((ae_iff).mp h)

/-- Integrating over the sphere is the same as integrating over the open
angular chart. -/
theorem berryRoundArea_integral_chart
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] (f : BerryRoundSphere → E) :
    (∫ v, f v ∂berryRoundArea) = ∫ v in berrySphereChart, f v ∂berryRoundArea := by
  rw [← setIntegral_univ]
  exact setIntegral_congr_set berrySphereChart_ae_univ.symm

/-- Radius-angle coordinates over an arbitrary set of angular pairs. -/
def berrySphericalCone (A : Set (ℝ × ℝ)) : Set (Fin 3 → ℝ) :=
  {p | p 0 ∈ Set.Ioo 0 1 ∧ (p 1, p 2) ∈ A}

theorem berrySphericalCone_measurable (A : Set (ℝ × ℝ)) (hA : MeasurableSet A) :
    MeasurableSet (berrySphericalCone A) := by
  have hp : Measurable (fun p : Fin 3 → ℝ => (p 1, p 2)) :=
    (measurable_pi_apply 1).prodMk (measurable_pi_apply 2)
  exact (measurableSet_Ioo.preimage (measurable_pi_apply 0)).inter (hA.preimage hp)

theorem berrySphericalCone_subset_domain (A : Set (ℝ × ℝ))
    (hA : A ⊆ Set.Ioo 0 Real.pi ×ˢ Set.Ioo (-Real.pi) Real.pi) :
    berrySphericalCone A ⊆ berrySphericalDomain := by
  intro p hp
  exact ⟨hp.1.1, (hA hp.2).1, (hA hp.2).2⟩

/-- The Euclidean cone over an angular image is exactly the image of its
radius-angle coordinate set. -/
theorem berrySphericalCone_image (A : Set (ℝ × ℝ)) :
    Set.Ioo (0 : ℝ) 1 •
        ((Subtype.val : BerryRoundSphere → EuclideanSpace ℝ (Fin 3)) ''
          ((fun z : ℝ × ℝ => berrySphericalUnit z.1 z.2) '' A)) =
      (fun p => WithLp.toLp 2 (berrySphericalMap p)) '' berrySphericalCone A := by
  ext x
  constructor
  · rintro ⟨r, hr, _, ⟨_, ⟨z, hz, rfl⟩, rfl⟩, rfl⟩
    refine ⟨![r, z.1, z.2], ⟨?_, ?_⟩, ?_⟩
    · simpa using hr
    · simpa using hz
    · simpa [berrySphericalUnit] using berrySphericalMap_toLp_smul_unit ![r, z.1, z.2]
  · rintro ⟨p, ⟨hr, hz⟩, rfl⟩
    refine ⟨p 0, hr, (berrySphericalUnit (p 1) (p 2)).1, ?_, ?_⟩
    · exact ⟨berrySphericalUnit (p 1) (p 2), ⟨(p 1, p 2), hz, rfl⟩, rfl⟩
    · exact (berrySphericalMap_toLp_smul_unit p).symm

/-- Split radius and angular coordinates while preserving product volume. -/
def berrySphericalSplit : (Fin 3 → ℝ) ≃ᵐ ℝ × (ℝ × ℝ) :=
  (MeasurableEquiv.piFinSuccAbove (fun _ : Fin 3 => ℝ) 0).trans
    ((MeasurableEquiv.refl ℝ).prodCongr (MeasurableEquiv.piFinTwo (fun _ : Fin 2 => ℝ)))

theorem berrySphericalSplit_apply (p : Fin 3 → ℝ) :
    berrySphericalSplit p = (p 0, (p 1, p 2)) := by
  rfl

theorem berrySphericalSplit_measurePreserving :
    MeasurePreserving berrySphericalSplit
      (volume : Measure (Fin 3 → ℝ)) (volume : Measure (ℝ × (ℝ × ℝ))) := by
  exact (volume_preserving_piFinSuccAbove (fun _ : Fin 3 => ℝ) 0).trans
    ((MeasurePreserving.id (volume : Measure ℝ)).prod
      (volume_preserving_piFinTwo (fun _ : Fin 2 => ℝ)))

/-- Euclidean volume in any injective spherical-coordinate region has the
Jacobian weight `|r² sin θ|`. -/
theorem berrySpherical_volume_change
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (s : Set (Fin 3 → ℝ)) (hs : MeasurableSet s)
    (hinj : Set.InjOn berrySphericalMap s) (g : (Fin 3 → ℝ) → E) :
    (∫ x in berrySphericalMap '' s, g x) =
      ∫ p in s, |p 0 ^ 2 * Real.sin (p 1)| • g (berrySphericalMap p) := by
  have h := integral_image_eq_integral_abs_det_fderiv_smul
    (volume : Measure (Fin 3 → ℝ)) hs
    (fun p _ => (berrySphericalMap_hasFDerivAt p).hasFDerivWithinAt) hinj g
  simpa only [berrySphericalDerivative_det] using h

/-- On measurable subsets of the standard chart the Jacobian is positive,
so no injectivity assumption or absolute value is needed. -/
theorem berrySpherical_volume_change_on_domain
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (s : Set (Fin 3 → ℝ)) (hs : MeasurableSet s) (hsub : s ⊆ berrySphericalDomain)
    (g : (Fin 3 → ℝ) → E) :
    (∫ x in berrySphericalMap '' s, g x) =
      ∫ p in s, (p 0 ^ 2 * Real.sin (p 1)) • g (berrySphericalMap p) := by
  rw [berrySpherical_volume_change s hs (berrySphericalMap_injOn.mono hsub) g]
  apply setIntegral_congr_fun hs
  intro p hp
  have hθ := (hsub hp).2.1
  dsimp only
  rw [abs_of_nonneg (mul_nonneg (sq_nonneg _) (Real.sin_nonneg_of_mem_Icc
    ⟨hθ.1.le, hθ.2.le⟩))]

/-- Area of a measurable angular image expressed as a three-dimensional
radius-angle integral. -/
theorem berryRoundArea_angular_image_cone
    (A : Set (ℝ × ℝ)) (hA : MeasurableSet A)
    (hsub : A ⊆ Set.Ioo 0 Real.pi ×ˢ Set.Ioo (-Real.pi) Real.pi) :
    berryRoundArea ((fun z : ℝ × ℝ => berrySphericalUnit z.1 z.2) '' A) =
      3 * ∫⁻ p in berrySphericalCone A, ENNReal.ofReal (p 0 ^ 2 * Real.sin (p 1)) := by
  let s := berrySphericalCone A
  have hs : MeasurableSet s := berrySphericalCone_measurable A hA
  have hsd : s ⊆ berrySphericalDomain := berrySphericalCone_subset_domain A hsub
  have himage : MeasurableSet ((fun z : ℝ × ℝ => berrySphericalUnit z.1 z.2) '' A) :=
    hA.image_of_continuousOn_injOn berrySphericalUnit_continuous.continuousOn
      (berrySphericalUnit_injOn.mono hsub)
  have hjac := lintegral_image_eq_lintegral_abs_det_fderiv_mul
    (volume : Measure (Fin 3 → ℝ)) hs
    (fun p _ => (berrySphericalMap_hasFDerivAt p).hasFDerivWithinAt)
    (berrySphericalMap_injOn.mono hsd) (fun _ => 1)
  simp only [setLIntegral_one, mul_one, berrySphericalDerivative_det] at hjac
  have hvol :
      (volume : Measure (EuclideanSpace ℝ (Fin 3)))
          ((fun p => WithLp.toLp 2 (berrySphericalMap p)) '' s) =
        (volume : Measure (Fin 3 → ℝ)) (berrySphericalMap '' s) := by
    have he : MeasurableEmbedding
        (WithLp.toLp 2 : (Fin 3 → ℝ) → EuclideanSpace ℝ (Fin 3)) :=
      (MeasurableEquiv.toLp 2 (Fin 3 → ℝ)).measurableEmbedding
    have hi : (fun p => WithLp.toLp 2 (berrySphericalMap p)) '' s =
        (WithLp.toLp 2) '' (berrySphericalMap '' s) := by
      rw [Set.image_image]
    rw [hi]
    rw [← (PiLp.volume_preserving_toLp (Fin 3)).map_eq]
    rw [he.map_apply]
    rw [Set.preimage_image_eq _ he.injective]
  rw [berryRoundArea_cone _ himage, berrySphericalCone_image, hvol, hjac]
  congr 1
  apply setLIntegral_congr_fun hs
  intro p hp
  have hθ := (hsd hp).2.1
  dsimp only
  rw [abs_of_nonneg (mul_nonneg (sq_nonneg _) (Real.sin_nonneg_of_mem_Icc
    ⟨hθ.1.le, hθ.2.le⟩))]

/-- The radial factor of the cone integral is exactly one third. -/
theorem berrySpherical_radial_lintegral :
    (∫⁻ r in Set.Ioo (0 : ℝ) 1, ENNReal.ofReal (r ^ 2)) =
      ENNReal.ofReal (1 / 3) := by
  have hi : IntegrableOn (fun r : ℝ => r ^ 2) (Set.Ioo 0 1) volume :=
    (continuous_id.pow 2).integrableOn_Icc.mono_set Set.Ioo_subset_Icc_self
  have hn : 0 ≤ᵐ[volume.restrict (Set.Ioo (0 : ℝ) 1)] (fun r : ℝ => r ^ 2) :=
    Filter.Eventually.of_forall (fun r => sq_nonneg r)
  have hv : (∫ r in Set.Ioo (0 : ℝ) 1, r ^ 2) = 1 / 3 := by
    calc
      (∫ r in Set.Ioo (0 : ℝ) 1, r ^ 2) = ∫ r in Set.Ioc (0 : ℝ) 1, r ^ 2 :=
        setIntegral_congr_set Ioo_ae_eq_Ioc
      _ = ∫ r in (0 : ℝ)..1, r ^ 2 := (intervalIntegral.integral_of_le (by norm_num)).symm
      _ = 1 / 3 := by rw [integral_pow]; norm_num
  rw [← ofReal_integral_eq_lintegral_ofReal hi hn, hv]

/-- Fubini separates radial and angular factors on any angular set. -/
theorem berrySphericalCone_lintegral
    (A : Set (ℝ × ℝ)) :
    (∫⁻ p in berrySphericalCone A, ENNReal.ofReal (p 0 ^ 2 * Real.sin (p 1))) =
      ENNReal.ofReal (1 / 3) * ∫⁻ z in A, ENNReal.ofReal (Real.sin z.1) := by
  let R : Set ℝ := Set.Ioo 0 1
  let F : ℝ × (ℝ × ℝ) → ENNReal :=
    fun z => ENNReal.ofReal (z.1 ^ 2) * ENNReal.ofReal (Real.sin z.2.1)
  have hchange := berrySphericalSplit_measurePreserving.setLIntegral_comp_preimage_emb
    berrySphericalSplit.measurableEmbedding F (R ×ˢ A)
  have hleft :
      (∫⁻ p in berrySphericalCone A, ENNReal.ofReal (p 0 ^ 2 * Real.sin (p 1))) =
        ∫⁻ z in R ×ˢ A, F z := by
    have hpre : berrySphericalSplit ⁻¹' (R ×ˢ A) = berrySphericalCone A := by
      ext p
      rfl
    rw [hpre] at hchange
    simpa [berrySphericalSplit_apply, F,
      ENNReal.ofReal_mul (sq_nonneg _)] using hchange
  have hr : AEMeasurable (fun r : ℝ => ENNReal.ofReal (r ^ 2)) (volume.restrict R) := by
    fun_prop
  have ha : AEMeasurable (fun z : ℝ × ℝ => ENNReal.ofReal (Real.sin z.1))
      (volume.restrict A) := by
    fun_prop
  have hprod :
      (∫⁻ z in R ×ˢ A, F z) =
        (∫⁻ r in R, ENNReal.ofReal (r ^ 2)) *
          ∫⁻ z in A, ENNReal.ofReal (Real.sin z.1) := by
    rw [Measure.volume_eq_prod ℝ (ℝ × ℝ), ← Measure.prod_restrict]
    exact lintegral_prod_mul hr ha
  rw [hleft, hprod, berrySpherical_radial_lintegral]

/-- The sphere area of any measurable angular image is its weighted angular
measure, including nonconstant regions. -/
theorem berryRoundArea_angular_image
    (A : Set (ℝ × ℝ)) (hA : MeasurableSet A)
    (hsub : A ⊆ Set.Ioo 0 Real.pi ×ˢ Set.Ioo (-Real.pi) Real.pi) :
    berryRoundArea ((fun z : ℝ × ℝ => berrySphericalUnit z.1 z.2) '' A) =
      ∫⁻ z in A, ENNReal.ofReal (Real.sin z.1) := by
  rw [berryRoundArea_angular_image_cone A hA hsub, berrySphericalCone_lintegral A]
  have hthree : (3 : ENNReal) * ENNReal.ofReal (1 / 3) = 1 := by
    rw [← ENNReal.ofReal_ofNat, ← ENNReal.ofReal_mul (by norm_num : (0 : ℝ) ≤ 3)]
    norm_num
  rw [← mul_assoc, hthree, one_mul]

/-- The round area measure is the pushforward of weighted angular volume. -/
theorem berryRoundArea_eq_map_angular :
    berryRoundArea =
      Measure.map (fun z : ℝ × ℝ => berrySphericalUnit z.1 z.2)
        ((volume.restrict (Set.Ioo 0 Real.pi ×ˢ Set.Ioo (-Real.pi) Real.pi)).withDensity
          (fun z => ENNReal.ofReal (Real.sin z.1))) := by
  let D : Set (ℝ × ℝ) := Set.Ioo 0 Real.pi ×ˢ Set.Ioo (-Real.pi) Real.pi
  let U : ℝ × ℝ → BerryRoundSphere := fun z => berrySphericalUnit z.1 z.2
  have hD : MeasurableSet D := measurableSet_Ioo.prod measurableSet_Ioo
  have hU : Measurable U := berrySphericalUnit_continuous.measurable
  apply Measure.ext
  intro s hs
  have hp : MeasurableSet (U ⁻¹' s) := hU hs
  have hi : U '' (U ⁻¹' s ∩ D) = s ∩ berrySphereChart := by
    ext v
    constructor
    · rintro ⟨z, ⟨hz, hzd⟩, rfl⟩
      exact ⟨hz, ⟨z, hzd, rfl⟩⟩
    · rintro ⟨hv, z, hz, rfl⟩
      exact ⟨z, ⟨hv, hz⟩, rfl⟩
  have hcover : berryRoundArea s = berryRoundArea (s ∩ berrySphereChart) := by
    apply measure_congr
    filter_upwards [berrySphereChart_ae_univ] with v hv
    simp only [Set.mem_inter_iff, Set.mem_univ] at hv ⊢
    simp [hv]
  rw [hcover, ← hi]
  rw [Measure.map_apply hU hs, withDensity_apply _ hp,
    Measure.restrict_restrict hp]
  exact berryRoundArea_angular_image _ (hp.inter hD) Set.inter_subset_right

/-- Every measurable sphere density integrates against round area as the
corresponding `sin θ`-weighted angular integral. -/
theorem berryRoundArea_integral_angular
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (f : BerryRoundSphere → E) (hf : AEStronglyMeasurable f berryRoundArea) :
    (∫ v, f v ∂berryRoundArea) =
      ∫ z in Set.Ioo 0 Real.pi ×ˢ Set.Ioo (-Real.pi) Real.pi,
        Real.sin z.1 • f (berrySphericalUnit z.1 z.2) := by
  let D : Set (ℝ × ℝ) := Set.Ioo 0 Real.pi ×ˢ Set.Ioo (-Real.pi) Real.pi
  let ρ : ℝ × ℝ → ENNReal := fun z => ENNReal.ofReal (Real.sin z.1)
  let U : ℝ × ℝ → BerryRoundSphere := fun z => berrySphericalUnit z.1 z.2
  have hρ : Measurable ρ := by fun_prop
  have htop : ∀ᵐ z ∂(volume.restrict D), ρ z < ⊤ :=
    Filter.Eventually.of_forall (fun _ => ENNReal.ofReal_lt_top)
  have hm := berryRoundArea_eq_map_angular
  have hf' : AEStronglyMeasurable f
      (Measure.map U ((volume.restrict D).withDensity ρ)) := by
    simpa [D, U, ρ] using hm ▸ hf
  calc
    (∫ v, f v ∂berryRoundArea) =
        ∫ z, f (U z) ∂(volume.restrict D).withDensity ρ := by
      rw [hm]
      exact integral_map berrySphericalUnit_continuous.measurable.aemeasurable hf'
    _ = ∫ z in D, (ρ z).toReal • f (U z) :=
      integral_withDensity_eq_integral_toReal_smul hρ htop _
    _ = ∫ z in D, Real.sin z.1 • f (U z) := by
      apply setIntegral_congr_fun (measurableSet_Ioo.prod measurableSet_Ioo)
      intro z hz
      dsimp [ρ]
      rw [ENNReal.toReal_ofReal (Real.sin_nonneg_of_mem_Icc ⟨hz.1.1.le, hz.1.2.le⟩)]

theorem berrySphericalUnit_longitude_periodic (θ φ : ℝ) :
    berrySphericalUnit θ (φ + 2 * Real.pi) = berrySphericalUnit θ φ := by
  apply Subtype.ext
  ext i
  fin_cases i <;> simp [berrySphericalUnit, berrySphericalUnitVector, berrySphericalMap,
    Real.sin_add_two_pi, Real.cos_add_two_pi]

/-- The measured spherical chart uses the same coordinates as the polar
curvature calculations. -/
theorem berrySphericalUnit_eq_berryTheta_sphere (θ φ : ℝ) :
    ((berrySphericalUnit θ φ).1 0, (berrySphericalUnit θ φ).1 1,
      (berrySphericalUnit θ φ).1 2) = berryTheta_sphere θ φ := by
  simp [berrySphericalUnit, berrySphericalUnitVector, berrySphericalMap, berryTheta_sphere]

/-- For a continuous density, the sphere integral is exactly the iterated
polar integral used by the energy theorems, with longitude from `0` to `2π`. -/
theorem berryRoundArea_integral_polar (f : BerryRoundSphere → ℝ) (hf : Continuous f) :
    (∫ v, f v ∂berryRoundArea) =
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * f (berrySphericalUnit θ φ) := by
  let F : ℝ × ℝ → ℝ := fun z => Real.sin z.1 * f (berrySphericalUnit z.1 z.2)
  let D : Set (ℝ × ℝ) := Set.Ioo 0 Real.pi ×ˢ Set.Ioo (-Real.pi) Real.pi
  have hF : Continuous F := by
    exact (Real.continuous_sin.comp continuous_fst).mul
      (hf.comp berrySphericalUnit_continuous)
  have hint : IntegrableOn F D volume := by
    apply (hF.continuousOn.integrableOn_compact (isCompact_Icc.prod isCompact_Icc)).mono_set
    exact Set.prod_mono Set.Ioo_subset_Icc_self Set.Ioo_subset_Icc_self
  have hiter : (∫ z in D, F z) =
      ∫ φ in Set.Ioo (-Real.pi) Real.pi, ∫ θ in Set.Ioo (0 : ℝ) Real.pi, F (θ, φ) := by
    rw [Measure.volume_eq_prod ℝ ℝ, ← Measure.prod_restrict]
    apply integral_prod_symm
    simpa [D, IntegrableOn, ← Measure.volume_eq_prod ℝ ℝ, Measure.prod_restrict] using hint
  have hperiod : Function.Periodic
      (fun φ => ∫ θ in (0 : ℝ)..Real.pi, F (θ, φ)) (2 * Real.pi) := by
    intro φ
    apply intervalIntegral.integral_congr
    intro θ _
    simp [F, berrySphericalUnit_longitude_periodic]
  have hshift := hperiod.intervalIntegral_add_eq (-Real.pi) 0
  have hshift' :
      (∫ φ in (-Real.pi)..Real.pi, ∫ θ in (0 : ℝ)..Real.pi, F (θ, φ)) =
        ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi, F (θ, φ) := by
    simpa only [zero_add, show -Real.pi + 2 * Real.pi = Real.pi by ring] using hshift
  rw [berryRoundArea_integral_angular f hf.aestronglyMeasurable]
  change (∫ z in D, F z) = _
  rw [hiter]
  simp_rw [setIntegral_congr_set (Ioo_ae_eq_Ioc : Set.Ioo (0 : ℝ) Real.pi =ᵐ[volume]
    Set.Ioc 0 Real.pi)]
  rw [setIntegral_congr_set (Ioo_ae_eq_Ioc : Set.Ioo (-Real.pi) Real.pi =ᵐ[volume]
    Set.Ioc (-Real.pi) Real.pi)]
  simp_rw [← intervalIntegral.integral_of_le Real.pi_pos.le]
  rw [← intervalIntegral.integral_of_le (by linarith [Real.pi_pos])]
  exact hshift'

section
open scoped Matrix.Norms.Frobenius

/-- The conditional central bound applies to round-sphere energy whenever a
continuous sphere density agrees with the squared polar curvature norm. -/
theorem berryRoundArea_central_energy_strict_of_polar_data
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hdet : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)))
    (M dM velocity : ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hpath : ∀ t : unitInterval,
      M ((2 * Real.pi) * t) = (γ t : Matrix (Fin 432) (Fin 432) ℂ))
    (hM : ContinuousOn M (Set.Icc (0 : ℝ) (2 * Real.pi)))
    (hdM : Continuous dM)
    (hderiv : ∀ t ∈ Set.Ioo (0 : ℝ) (2 * Real.pi), HasDerivAt M (dM t) t)
    (hvelocityeq : ∀ t ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity t = (M t)ᴴ * dM t)
    (hmid : M Real.pi = Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1)
    (curvature transport : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hc : ∀ φ, Continuous (curvature φ))
    (ht : ∀ φ, Continuous (fun θ => (transport φ θ)ᴴ * curvature φ θ * transport φ θ))
    (houter : IntervalIntegrable
      (fun φ => ∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * ‖curvature φ θ‖ ^ 2)
      volume 0 (2 * Real.pi))
    (hvar : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity φ = ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ • ((transport φ θ)ᴴ * curvature φ θ * transport φ θ))
    (hu : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, transport φ θ * (transport φ θ)ᴴ = 1)
    (density : BerryRoundSphere → ℝ) (hdensity : Continuous density)
    (hmatch : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      density (berrySphericalUnit θ φ) = ‖curvature φ θ‖ ^ 2) :
    Real.pi + Real.pi * (431 / 432) < ∫ v, density v ∂berryRoundArea := by
  have hb := berryTheta_central_energy_strict_from_nontrivial_det_loop γ hdet
    M dM velocity hpath hM hdM hderiv hvelocityeq hmid curvature transport
    hc ht houter hvar hu
  have he : (∫ v, density v ∂berryRoundArea) =
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
        Real.sin θ * ‖curvature φ θ‖ ^ 2 := by
    rw [berryRoundArea_integral_polar density hdensity]
    apply intervalIntegral.integral_congr
    intro φ hφ
    rw [Set.uIcc_of_le (mul_nonneg (by norm_num) Real.pi_pos.le)] at hφ
    apply intervalIntegral.integral_congr
    intro θ hθ
    rw [Set.uIcc_of_le Real.pi_pos.le] at hθ
    dsimp only
    rw [hmatch φ hφ θ hθ]
  rwa [he]

end

/-- The globally defined scalar density associated with the smooth central
profiles; its chart-curvature interpretation is established separately. -/
def berryCentralSphereDensity (a : ℝ) (v : BerryRoundSphere) : ℝ :=
  ∑ i : Fin 432, berrySmoothCentralProfile a i (v.1 2) ^ 2

theorem berryCentralSphereDensity_continuous (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    Continuous (berryCentralSphereDensity a) := by
  have hz : Continuous (fun v : BerryRoundSphere => v.1 2) :=
    (PiLp.continuous_apply 2 (fun _ : Fin 3 => ℝ) 2).comp continuous_subtype_val
  unfold berryCentralSphereDensity
  exact continuous_finsetSum _ (fun i _ =>
    (((berrySmoothCentralChart_data a ha ha1 i).1.continuous).comp hz).pow 2)

/-- On the polar interval, the latitude chart point is the same sphere point
as the measured spherical chart. -/
theorem berryCentralLatitude_point (θ φ : ℝ) (hθ : θ ∈ Set.Icc 0 Real.pi) :
    (BerryBundle.meridianRadius (Real.cos θ) * Real.cos φ,
      BerryBundle.meridianRadius (Real.cos θ) * Real.sin φ, Real.cos θ) =
        berryTheta_sphere θ φ := by
  have hr : BerryBundle.meridianRadius (Real.cos θ) = Real.sin θ := by
    unfold BerryBundle.meridianRadius
    have hs : 1 - Real.cos θ ^ 2 = Real.sin θ ^ 2 := by
      nlinarith [Real.sin_sq_add_cos_sq θ]
    rw [hs, Real.sqrt_sq (Real.sin_nonneg_of_mem_Icc hθ)]
  simp [hr, berryTheta_sphere]

section
open scoped Matrix.Norms.Frobenius

/-- On the northern hemisphere the scalar density agrees with the squared
norm of the previously calculated chart curvature. -/
theorem berryCentralSphereDensity_eq_north (a θ φ : ℝ) (ha : 0 < a)
    (hθ : 0 ≤ Real.cos θ) :
    berryCentralSphereDensity a (berrySphericalUnit θ φ) =
      ‖BerryBundle.northLatitudeCurvature a (Real.cos θ) φ‖ ^ 2 := by
  rw [BerryBundle.northLatitudeCurvature_norm_sq a (Real.cos θ) φ ha hθ
    (Real.cos_le_one θ)]
  simp [berryCentralSphereDensity, berrySphericalUnit, berrySphericalUnitVector,
    berrySphericalMap]

/-- The same agreement holds on the southern hemisphere. -/
theorem berryCentralSphereDensity_eq_south (a θ φ : ℝ) (ha : 0 < a)
    (hθ : Real.cos θ ≤ 0) :
    berryCentralSphereDensity a (berrySphericalUnit θ φ) =
      ‖BerryBundle.southLatitudeCurvature a (Real.cos θ) φ‖ ^ 2 := by
  rw [BerryBundle.southLatitudeCurvature_norm_sq a (Real.cos θ) φ ha
    (Real.neg_one_le_cos θ) hθ]
  simp [berryCentralSphereDensity, berrySphericalUnit, berrySphericalUnitVector,
    berrySphericalMap]

end

/-- The central-profile chart energy is the integral of its globally defined
scalar density against round sphere area. -/
theorem berryCentralSphereDensity_integral (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    (∫ v, berryCentralSphereDensity a v ∂berryRoundArea) =
      BerryBundle.meridianChartEnergy a := by
  let g : ℝ → ℝ := fun u => ∑ i : Fin 432, berrySmoothCentralProfile a i u ^ 2
  have hg : Continuous g := continuous_finsetSum _ (fun i _ =>
    ((berrySmoothCentralChart_data a ha ha1 i).1.continuous).pow 2)
  have hθ : (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ * g (Real.cos θ)) =
      ∫ u in (-1 : ℝ)..1, g u := by
    calc
      _ = ∫ u in (-1 : ℝ)..1, g (Real.cos (Real.arccos u)) := by
        simpa only [smul_eq_mul] using berryTheta_integral_substitution
          (fun θ => g (Real.cos θ)) (hg.comp Real.continuous_cos)
      _ = ∫ u in (-1 : ℝ)..1, g u := by
        apply intervalIntegral.integral_congr
        intro u hu
        rw [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] at hu
        simp only [Real.cos_arccos hu.1 hu.2]
  have hsum (l r : ℝ) :
      (∫ u in l..r, g u) = ∑ i, ∫ u in l..r, berrySmoothCentralProfile a i u ^ 2 := by
    exact intervalIntegral.integral_finsetSum
      (fun i _ => ((berrySmoothCentralChart_data a ha ha1 i).1.continuous.pow 2).intervalIntegrable l r)
  have hsplit : (∫ u in (-1 : ℝ)..1, g u) =
      (∫ u in (-1 : ℝ)..0, g u) + ∫ u in (0 : ℝ)..1, g u :=
    (intervalIntegral.integral_add_adjacent_intervals
      (hg.intervalIntegrable (-1) 0) (hg.intervalIntegrable 0 1)).symm
  calc
    (∫ v, berryCentralSphereDensity a v ∂berryRoundArea) =
        ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ θ in (0 : ℝ)..Real.pi,
          Real.sin θ * berryCentralSphereDensity a (berrySphericalUnit θ φ) :=
      berryRoundArea_integral_polar _ (berryCentralSphereDensity_continuous a ha ha1)
    _ = ∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1, g u := by
      apply intervalIntegral.integral_congr
      intro φ _
      change (∫ θ in (0 : ℝ)..Real.pi, Real.sin θ *
        berryCentralSphereDensity a (berrySphericalUnit θ φ)) = _
      simpa [berryCentralSphereDensity, berrySphericalUnit, berrySphericalUnitVector,
        berrySphericalMap, g] using hθ
    _ = BerryBundle.meridianChartEnergy a := by
      rw [intervalIntegral.integral_const, BerryBundle.meridianChartEnergy_eq_profile a ha ha1,
        hsplit, hsum (-1) 0, hsum 0 1]
      simp only [sub_zero, smul_eq_mul]
      ring

/-- The explicit continuous sphere densities approach the central threshold. -/
theorem berryCentralSphereDensity_integral_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ a : ℝ, 0 < a ∧ a < 1 ∧
      (∫ v, berryCentralSphereDensity a v ∂berryRoundArea) <
        Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨a, ha, ha1, he⟩ := BerryBundle.meridianChartEnergy_approaches_bound ε hε
  exact ⟨a, ha, ha1, (berryCentralSphereDensity_integral a ha ha1).symm ▸ he⟩

/-- The same change of variables, expressed in the Euclidean space used to
define the sphere measure. -/
theorem berrySpherical_euclidean_volume_change_on_domain
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (s : Set (Fin 3 → ℝ)) (hs : MeasurableSet s) (hsub : s ⊆ berrySphericalDomain)
    (g : EuclideanSpace ℝ (Fin 3) → E) :
    (∫ x in (fun p => WithLp.toLp 2 (berrySphericalMap p)) '' s, g x) =
      ∫ p in s, (p 0 ^ 2 * Real.sin (p 1)) •
        g (WithLp.toLp 2 (berrySphericalMap p)) := by
  have h := (PiLp.volume_preserving_toLp (Fin 3)).setIntegral_image_emb
    (MeasurableEquiv.toLp 2 (Fin 3 → ℝ)).measurableEmbedding g (berrySphericalMap '' s)
  have hc := berrySpherical_volume_change_on_domain s hs hsub
    (fun p => g (WithLp.toLp 2 p))
  simpa only [Set.image_image, Function.comp_apply] using h.trans hc

/-- Global Euclidean volume in spherical coordinates; the omitted chart
cut and axis have zero volume. -/
theorem berrySpherical_euclidean_volume_change
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (g : EuclideanSpace ℝ (Fin 3) → E) :
    (∫ x, g x) =
      ∫ p in berrySphericalDomain, (p 0 ^ 2 * Real.sin (p 1)) •
        g (WithLp.toLp 2 (berrySphericalMap p)) := by
  have hchange := berrySpherical_volume_change_on_domain berrySphericalDomain
    berrySphericalDomain_measurable (Set.Subset.refl _)
    (fun p => g (WithLp.toLp 2 p))
  have hcover :
      (∫ x : Fin 3 → ℝ, g (WithLp.toLp 2 x)) =
        ∫ x in berrySphericalMap '' berrySphericalDomain, g (WithLp.toLp 2 x) := by
    rw [← setIntegral_univ]
    exact setIntegral_congr_set berrySphericalMap_image_ae_univ.symm
  have hpi := (PiLp.volume_preserving_toLp (Fin 3)).integral_comp
    (MeasurableEquiv.toLp 2 (Fin 3 → ℝ)).measurableEmbedding g
  exact hpi.symm.trans (hcover.trans hchange)

end CHO
