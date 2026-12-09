module

public import CHO.BerryHolonomyEstimate
public import Mathlib.Analysis.Calculus.Deriv.Star
public import Mathlib.LinearAlgebra.UnitaryGroup
public import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
public import Mathlib.Analysis.Calculus.Deriv.Polynomial
public import Mathlib.Analysis.SpecialFunctions.Sqrt
public import Mathlib.Analysis.ODE.ExistUnique
public import Mathlib.MeasureTheory.Integral.Prod

@[expose] public section

noncomputable section
open scoped Interval
open scoped NNReal
namespace CHO

variable {A : Type*} [NormedRing A] [NormedAlgebra ℝ A]

/-- A pulled-back connection has zero longitudinal component at a collapsed
pole, provided the frame there is independent of longitude. -/
theorem berryPole_longitude_form_eq_zero
    {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    (surface : ℝ → ℝ → E) (u φ : ℝ) (pole : E) (tangent : E)
    (connection : E →L[ℝ] F)
    (hcollapse : ∀ s, surface s u = pole)
    (hderiv : HasDerivAt (fun s => surface s u) tangent φ) :
    connection tangent = 0 := by
  have hzero : HasDerivAt (fun s => surface s u) 0 φ := by
    simpa only [hcollapse] using (hasDerivAt_const φ pole)
  rw [hderiv.unique hzero, map_zero]

/-- The `x` coordinate of the unit-sphere meridian at longitude zero is
`sqrt (1 - u²)`, whose interior derivative is singular at the poles. -/
theorem berryPole_meridian_x_deriv (u : ℝ) (hu : u ∈ Set.Ioo (-1 : ℝ) 1) :
    HasDerivAt (fun v : ℝ => Real.sqrt (1 - v ^ 2))
      (-u / Real.sqrt (1 - u ^ 2)) u := by
  have hp : 0 < 1 - u ^ 2 := by nlinarith [hu.1, hu.2]
  have h := (((hasDerivAt_id u).pow 2).const_sub 1).sqrt (ne_of_gt hp)
  simp only [Pi.pow_apply, id_eq, Nat.reduceSub, pow_one, Nat.cast_ofNat, mul_one] at h
  convert h using 1
  ring

/-- Even the pullback of the smooth exact form `dx` has no continuous
meridian coefficient on the closed `u` interval in this frame. -/
theorem berryPole_meridian_x_no_continuous_derivative (a : ℝ → ℝ)
    (ha : ContinuousOn a (Set.Icc (-1 : ℝ) 1))
    (hderiv : ∀ u ∈ Set.Ioo (-1 : ℝ) 1,
      HasDerivAt (fun v : ℝ => Real.sqrt (1 - v ^ 2)) (a u) u) : False := by
  have hEq : Set.EqOn (fun u => a u * Real.sqrt (1 - u ^ 2)) (fun u => -u)
      (Set.Ioo (-1 : ℝ) 1) := by
    intro u hu
    have hp : 0 < 1 - u ^ 2 := by nlinarith [hu.1, hu.2]
    change a u * Real.sqrt (1 - u ^ 2) = -u
    rw [(hderiv u hu).unique (berryPole_meridian_x_deriv u hu)]
    field_simp [Real.sqrt_ne_zero'.mpr hp]
  have hc : ContinuousOn (fun u => Real.sqrt (1 - u ^ 2)) (Set.Icc (-1 : ℝ) 1) :=
    (Real.continuous_sqrt.comp (continuous_const.sub (continuous_id.pow 2))).continuousOn
  have hext := hEq.of_subset_closure (ha.mul hc) continuous_neg.continuousOn
    Set.Ioo_subset_Icc_self (by rw [closure_Ioo (by norm_num : (-1 : ℝ) ≠ 1)])
  have h := hext (show (1 : ℝ) ∈ Set.Icc (-1 : ℝ) 1 by norm_num)
  simp at h

/-- The differentiated radial-gauge expression is conjugated curvature.
The equations for `x`, `p`, and `q` are supplied as hypotheses. -/
theorem berryLocal_holonomy_variation_deriv
    (x p q a b duB dphiA : ℝ → A) (t : ℝ)
    (hx : HasDerivAt x (x t * a t) t)
    (hp : HasDerivAt p (-(a t * p t)) t)
    (hq : HasDerivAt q (-(dphiA t * p t) - a t * q t) t)
    (hb : HasDerivAt b (duB t) t) :
    HasDerivAt (fun s => x s * b s * p s + x s * q s)
      (x t * (duB t - dphiA t + a t * b t - b t * a t) * p t) t := by
  have h := ((hx.mul hb).mul hp).add (hx.mul hq)
  simp only [Pi.mul_apply] at h
  convert h using 1
  noncomm_ring

/-- Integrating the local variation identity gives the difference of the
radial-gauge endpoint terms. -/
theorem berryLocal_holonomy_variation_integral [CompleteSpace A]
    (x p q a b duB dphiA : ℝ → A) {s t : ℝ}
    (hx : ∀ u ∈ Set.uIcc s t, HasDerivAt x (x u * a u) u)
    (hp : ∀ u ∈ Set.uIcc s t, HasDerivAt p (-(a u * p u)) u)
    (hq : ∀ u ∈ Set.uIcc s t, HasDerivAt q (-(dphiA u * p u) - a u * q u) u)
    (hb : ∀ u ∈ Set.uIcc s t, HasDerivAt b (duB u) u)
    (hcurv : IntervalIntegrable
      (fun u => x u * (duB u - dphiA u + a u * b u - b u * a u) * p u)
      MeasureTheory.volume s t) :
    (∫ u in s..t, x u * (duB u - dphiA u + a u * b u - b u * a u) * p u) =
      (x t * b t * p t + x t * q t) - (x s * b s * p s + x s * q s) := by
  exact intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun u hu => berryLocal_holonomy_variation_deriv x p q a b duB dphiA u
      (hx u hu) (hp u hu) (hq u hu) (hb u hu)) hcurv

/-- Stokes' formula on the cut sphere rectangle, when the pole terms cancel.
The seam terms are kept rather than assuming a periodic frame. -/
theorem berryLocal_flux_from_seam
    (a b dphiA duB : ℝ → ℝ → ℂ) (L : ℝ)
    (hb : ∀ φ u, u ∈ Set.uIcc (-1 : ℝ) 1 →
      HasDerivAt (b φ) (duB φ u) u)
    (ha : ∀ u φ, φ ∈ Set.uIcc 0 L →
      HasDerivAt (fun v => a v u) (dphiA φ u) φ)
    (hdu : ∀ φ, Continuous (duB φ))
    (hdv : ∀ φ, Continuous (dphiA φ))
    (hdv' : ∀ u, Continuous (fun φ => dphiA φ u))
    (houterU : IntervalIntegrable (fun φ => ∫ u in (-1 : ℝ)..1, duB φ u)
      MeasureTheory.volume 0 L)
    (houterV : IntervalIntegrable (fun φ => ∫ u in (-1 : ℝ)..1, dphiA φ u)
      MeasureTheory.volume 0 L)
    (hswap : MeasureTheory.IntegrableOn (Function.uncurry dphiA)
      (Set.uIoc 0 L ×ˢ Set.uIoc (-1 : ℝ) 1))
    (hpoles : ∀ φ, b φ 1 = b φ (-1)) :
    (∫ φ in (0 : ℝ)..L, ∫ u in (-1 : ℝ)..1, duB φ u - dphiA φ u) =
      ∫ u in (-1 : ℝ)..1, a 0 u - a L u := by
  have hU (φ : ℝ) : (∫ u in (-1 : ℝ)..1, duB φ u) = 0 := by
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (hb φ)
      ((hdu φ).intervalIntegrable _ _), hpoles φ, sub_self]
  have hV (u : ℝ) :
      (∫ φ in (0 : ℝ)..L, dphiA φ u) = a L u - a 0 u :=
    intervalIntegral.integral_eq_sub_of_hasDerivAt (ha u)
      ((hdv' u).intervalIntegrable _ _)
  calc
    (∫ φ in (0 : ℝ)..L, ∫ u in (-1 : ℝ)..1, duB φ u - dphiA φ u) =
        ∫ φ in (0 : ℝ)..L,
          (∫ u in (-1 : ℝ)..1, duB φ u) - (∫ u in (-1 : ℝ)..1, dphiA φ u) := by
      apply intervalIntegral.integral_congr
      intro φ _
      exact intervalIntegral.integral_sub ((hdu φ).intervalIntegrable _ _)
        ((hdv φ).intervalIntegrable _ _)
    _ = (∫ φ in (0 : ℝ)..L, ∫ u in (-1 : ℝ)..1, duB φ u) -
        (∫ φ in (0 : ℝ)..L, ∫ u in (-1 : ℝ)..1, dphiA φ u) :=
      intervalIntegral.integral_sub houterU houterV
    _ = 0 - (∫ u in (-1 : ℝ)..1, (a L u - a 0 u)) := by
      simp_rw [hU, intervalIntegral.integral_zero,
        MeasureTheory.intervalIntegral_intervalIntegral_swap hswap, hV]
    _ = ∫ u in (-1 : ℝ)..1, a 0 u - a L u := by
      rw [zero_sub, ← intervalIntegral.integral_neg]
      apply intervalIntegral.integral_congr
      intro u _
      ring

/-- A seam trace given by the derivative of a determinant phase integrates
to the phase change between the poles. -/
theorem berryLocal_seam_integral_eq_phase_change
    (a : ℝ → ℝ → ℂ) (L : ℝ) (phase dphase : ℝ → ℝ)
    (hjump : ∀ u ∈ Set.uIcc (-1 : ℝ) 1,
      a 0 u - a L u = Complex.I * (dphase u : ℂ))
    (hphase : ∀ u ∈ Set.uIcc (-1 : ℝ) 1, HasDerivAt phase (dphase u) u)
    (hcontinuous : Continuous dphase) :
    (∫ u in (-1 : ℝ)..1, a 0 u - a L u) =
      Complex.I * ((phase 1 - phase (-1) : ℝ) : ℂ) := by
  have hd (u : ℝ) (hu : u ∈ Set.uIcc (-1 : ℝ) 1) :
      HasDerivAt (fun v => Complex.I * (phase v : ℂ))
        (Complex.I * (dphase u : ℂ)) u := by
    exact (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt u (hphase u hu)).const_mul _
  calc
    (∫ u in (-1 : ℝ)..1, a 0 u - a L u) =
        ∫ u in (-1 : ℝ)..1, Complex.I * (dphase u : ℂ) := by
      apply intervalIntegral.integral_congr
      intro u hu
      exact hjump u hu
    _ = Complex.I * ((phase 1 - phase (-1) : ℝ) : ℂ) := by
      have hint : IntervalIntegrable (fun u => Complex.I * (dphase u : ℂ))
          MeasureTheory.volume (-1) 1 :=
        (continuous_const.mul (Complex.continuous_ofReal.comp hcontinuous)).intervalIntegrable _ _
      simpa only [Complex.ofReal_sub, mul_sub] using
        intervalIntegral.integral_eq_sub_of_hasDerivAt hd hint

/-- Solutions on adjacent closed intervals glue when their endpoint values
agree; the derivative is checked from both sides at the join. -/
theorem berryLocal_ode_glue {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    (f : ℝ → E → E) (p q : ℝ → E) {s m t : ℝ} (hsm : s ≤ m) (hmt : m ≤ t)
    (hp : ∀ u ∈ Set.Icc s m, HasDerivWithinAt p (f u (p u)) (Set.Icc s m) u)
    (hq : ∀ u ∈ Set.Icc m t, HasDerivWithinAt q (f u (q u)) (Set.Icc m t) u)
    (hjoin : p m = q m) :
    ∃ r : ℝ → E, Set.EqOn r p (Set.Icc s m) ∧ Set.EqOn r q (Set.Icc m t) ∧
      ∀ u ∈ Set.Icc s t, HasDerivWithinAt r (f u (r u)) (Set.Icc s t) u := by
  classical
  let r : ℝ → E := fun u => if u ≤ m then p u else q u
  have hl : Set.EqOn r p (Set.Icc s m) := by
    intro u hu
    exact ite_eq_left hu.2
  have hr : Set.EqOn r q (Set.Icc m t) := by
    intro u hu
    by_cases h : u = m
    · subst u
      simpa [r] using hjoin
    · have hnot : ¬u ≤ m := not_le.mpr (lt_of_le_of_ne hu.1 (Ne.symm h))
      exact ite_eq_right hnot
  refine ⟨r, hl, hr, ?_⟩
  intro u hu
  have hleft (hu' : u ∈ Set.Icc s m) :
      HasDerivWithinAt r (f u (r u)) (Set.Icc s m) u := by
    rw [hl hu']
    exact (hp u hu').congr_of_eventuallyEq_of_mem hl.eventuallyEq_nhdsWithin hu'
  have hright (hu' : u ∈ Set.Icc m t) :
      HasDerivWithinAt r (f u (r u)) (Set.Icc m t) u := by
    rw [hr hu']
    exact (hq u hu').congr_of_eventuallyEq_of_mem hr.eventuallyEq_nhdsWithin hu'
  rcases lt_trichotomy u m with hul | hue | hur
  · have hu' : u ∈ Set.Icc s m := ⟨hu.1, hul.le⟩
    apply (hleft hu').mono_of_mem_nhdsWithin
    filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (Iio_mem_nhds hul)] with v hv hv'
    exact ⟨hv.1, hv'.le⟩
  · subst u
    have h := (hleft ⟨hsm, le_rfl⟩).union (hright ⟨le_rfl, hmt⟩)
    simpa [Set.Icc_union_Icc_eq_Icc hsm hmt] using h
  · have hu' : u ∈ Set.Icc m t := ⟨hur.le, hu.2⟩
    apply (hright hu').mono_of_mem_nhdsWithin
    filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (Ioi_mem_nhds hur)] with v hv hv'
    exact ⟨hv'.le, hv.2⟩

/-- Picard–Lindelöf constructs a transport on any interval satisfying the
displayed coefficient-and-length bound. -/
theorem berryLocal_transport_exists [CompleteSpace A]
    (a : ℝ → A) {s t : ℝ} (hst : s ≤ t) (x₀ : A)
    (K : ℝ≥0) (ha : ContinuousOn a (Set.Icc s t))
    (hbound : ∀ u ∈ Set.Icc s t, ‖a u‖ ≤ K)
    (hsmall : (K : ℝ) * (‖x₀‖ + 1) * (t - s) ≤ 1) :
    ∃ p : ℝ → A, p s = x₀ ∧
      ∀ u ∈ Set.Icc s t, HasDerivWithinAt p (-(a u * p u)) (Set.Icc s t) u := by
  let L : ℝ≥0 := ⟨(K : ℝ) * (‖x₀‖ + 1), by positivity⟩
  let f : ℝ → A → A := fun u x => -(a u * x)
  have hpl : IsPicardLindelof f (⟨s, ⟨le_rfl, hst⟩⟩ : Set.Icc s t) x₀ 1 0 L K := by
    constructor
    · intro u hu
      apply LipschitzWith.lipschitzOnWith
      apply LipschitzWith.of_dist_le_mul
      intro x y
      change dist (-(a u * x)) (-(a u * y)) ≤ (K : ℝ) * dist x y
      rw [dist_neg_neg, dist_eq_norm, dist_eq_norm, ← mul_sub]
      exact (norm_mul_le _ _).trans (mul_le_mul_of_nonneg_right (hbound u hu) (norm_nonneg _))
    · intro x _
      exact (ha.mul continuousOn_const).neg
    · intro u hu x hx
      have hx' : ‖x - x₀‖ ≤ 1 := by
        simpa [Metric.mem_closedBall, dist_eq_norm] using hx
      have hnorm : ‖x‖ ≤ ‖x₀‖ + 1 := by
        calc
          ‖x‖ = ‖(x - x₀) + x₀‖ := by rw [sub_add_cancel]
          _ ≤ ‖x - x₀‖ + ‖x₀‖ := norm_add_le _ _
          _ ≤ ‖x₀‖ + 1 := by linarith
      change ‖-(a u * x)‖ ≤ (L : ℝ)
      simp only [norm_neg]
      exact (norm_mul_le _ _).trans
        (mul_le_mul (hbound u hu) hnorm (norm_nonneg _) (by positivity))
    · simp only [L, NNReal.coe_one, NNReal.coe_zero, sub_zero, sub_self,
        max_eq_left (sub_nonneg.mpr hst)]
      exact hsmall
  exact hpl.exists_eq_forall_mem_Icc_hasDerivWithinAt₀

/-- Skew-adjoint transport with one-sided endpoint derivatives preserves
unitarity throughout its interval. -/
theorem berryLocal_transport_preserves_unitary_within [CompleteSpace A]
    [StarRing A] [NormedStarGroup A] [StarModule ℝ A]
    (p a : ℝ → A) {s t : ℝ}
    (hp : ∀ u ∈ Set.Icc s t,
      HasDerivWithinAt p (-(a u * p u)) (Set.Icc s t) u)
    (ha : ∀ u ∈ Set.Icc s t, star (a u) = -a u)
    (hstart : star (p s) * p s = 1) :
    ∀ u ∈ Set.Icc s t, star (p u) * p u = 1 := by
  have hcont : ContinuousOn (fun u => star (p u) * p u) (Set.Icc s t) :=
    (HasDerivWithinAt.continuousOn hp).star.mul (HasDerivWithinAt.continuousOn hp)
  have hderiv (v : ℝ) (hv : v ∈ Set.Ioo s t) :
      HasDerivAt (fun z => star (p z) * p z) 0 v := by
    have hv' : v ∈ Set.Icc s t := Set.Ioo_subset_Icc_self hv
    have hd := (hp v hv').hasDerivAt (Icc_mem_nhds hv.1 hv.2)
    have hs : HasDerivAt (fun z => star (p z)) (star (p v) * a v) v := by
      have h := hd.star
      simpa [star_neg, star_mul, ha v hv'] using h
    have h := hs.mul hd
    convert h using 1
    noncomm_ring
  intro u hu
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le hu.1
    (hcont.mono (Set.Icc_subset_Icc le_rfl hu.2))
    (fun v hv => hderiv v ⟨hv.1, lt_of_lt_of_le hv.2 hu.2⟩)
    ((continuous_const : Continuous (fun _ : ℝ => (0 : A))).intervalIntegrable s u)
  have h : star (p u) * p u - 1 = 0 := by simpa [hstart] using hi.symm
  exact sub_eq_zero.mp h

/-- Two skew-adjoint transports with one-sided endpoint derivatives agree
at the endpoint if they start together and the first is unitary. -/
theorem berryLocal_transport_unique_within [CompleteSpace A]
    [StarRing A] [NormedStarGroup A] [StarModule ℝ A]
    (p r a : ℝ → A) {s t : ℝ} (hst : s ≤ t)
    (hp : ∀ u ∈ Set.Icc s t,
      HasDerivWithinAt p (-(a u * p u)) (Set.Icc s t) u)
    (hr : ∀ u ∈ Set.Icc s t,
      HasDerivWithinAt r (-(a u * r u)) (Set.Icc s t) u)
    (ha : ∀ u ∈ Set.Icc s t, star (a u) = -a u)
    (hstart : p s = r s)
    (hunitStart : star (p s) * p s = 1)
    (hunitEnd : p t * star (p t) = 1) : p t = r t := by
  have hcont : ContinuousOn (fun u => star (p u) * r u) (Set.Icc s t) :=
    (HasDerivWithinAt.continuousOn hp).star.mul (HasDerivWithinAt.continuousOn hr)
  have hderiv (v : ℝ) (hv : v ∈ Set.Ioo s t) :
      HasDerivAt (fun z => star (p z) * r z) 0 v := by
    have hv' : v ∈ Set.Icc s t := Set.Ioo_subset_Icc_self hv
    have hd := (hp v hv').hasDerivAt (Icc_mem_nhds hv.1 hv.2)
    have hdr := (hr v hv').hasDerivAt (Icc_mem_nhds hv.1 hv.2)
    have hs : HasDerivAt (fun z => star (p z)) (star (p v) * a v) v := by
      have h := hd.star
      simpa [star_neg, star_mul, ha v hv'] using h
    have h := hs.mul hdr
    convert h using 1
    noncomm_ring
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le hst hcont hderiv
    ((continuous_const : Continuous (fun _ : ℝ => (0 : A))).intervalIntegrable s t)
  have hcross : star (p t) * r t = 1 := by
    have h : star (p t) * r t - 1 = 0 := by
      simpa [← hstart, hunitStart] using hi.symm
    exact sub_eq_zero.mp h
  calc
    p t = p t * 1 := (mul_one _).symm
    _ = p t * (star (p t) * r t) := by rw [hcross]
    _ = r t := by rw [← mul_assoc, hunitEnd, one_mul]

/-- Transport governed by a skew-adjoint coefficient preserves `p* p = 1`
when it starts at the identity. -/
theorem berryLocal_transport_preserves_unitary [CompleteSpace A]
    [StarRing A] [NormedStarGroup A] [StarModule ℝ A]
    (p a : ℝ → A)
    (hp : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt p (-(a u * p u)) u)
    (ha : ∀ u ∈ Set.Icc (-1 : ℝ) 1, star (a u) = -a u)
    (hstart : p (-1) = 1) :
    ∀ u ∈ Set.Icc (-1 : ℝ) 1, star (p u) * p u = 1 := by
  intro u hu
  have hderiv (v : ℝ) (hv : v ∈ Set.Icc (-1 : ℝ) 1) :
      HasDerivAt (fun s => star (p s) * p s) 0 v := by
    have hstar : HasDerivAt (fun s => star (p s)) (star (p v) * a v) v := by
      have h := (hp v hv).star
      simpa [star_neg, star_mul, ha v hv] using h
    have h := hstar.mul (hp v hv)
    convert h using 1
    noncomm_ring
  have hsub : Set.uIcc (-1 : ℝ) u ⊆ Set.Icc (-1 : ℝ) 1 := by
    rw [Set.uIcc_of_le hu.1]
    exact Set.Icc_subset_Icc le_rfl hu.2
  have hzero : IntervalIntegrable (fun _ : ℝ => (0 : A)) MeasureTheory.volume (-1) u :=
    continuous_const.intervalIntegrable _ _
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun v hv => hderiv v (hsub hv)) hzero
  have h' : star (p u) * p u - 1 = 0 := by simpa [hstart] using hi.symm
  exact sub_eq_zero.mp h'

/-- Skew-adjoint transport preserves unitarity between any two endpoints. -/
theorem berryLocal_transport_unitary_between [CompleteSpace A]
    [StarRing A] [NormedStarGroup A] [StarModule ℝ A]
    (p a : ℝ → A) (s t : ℝ)
    (hp : ∀ u ∈ Set.uIcc s t, HasDerivAt p (-(a u * p u)) u)
    (ha : ∀ u ∈ Set.uIcc s t, star (a u) = -a u)
    (hstart : star (p s) * p s = 1) :
    star (p t) * p t = 1 := by
  have hd (u : ℝ) (hu : u ∈ Set.uIcc s t) :
      HasDerivAt (fun v => star (p v) * p v) 0 u := by
    have hstar : HasDerivAt (fun v => star (p v)) (star (p u) * a u) u := by
      have h := (hp u hu).star
      simpa [star_neg, star_mul, ha u hu] using h
    have h := hstar.mul (hp u hu)
    convert h using 1
    noncomm_ring
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt hd
    ((continuous_const : Continuous (fun _ : ℝ => (0 : A))).intervalIntegrable s t)
  have h : star (p t) * p t - 1 = 0 := by simpa [hstart] using hi.symm
  exact sub_eq_zero.mp h

/-- Two solutions of the same skew-adjoint transport equation agree if they
share an initial value and the first transport is unitary at both ends. -/
theorem berryLocal_transport_unique [CompleteSpace A]
    [StarRing A] [NormedStarGroup A] [StarModule ℝ A]
    (p r a : ℝ → A) (s t : ℝ)
    (hp : ∀ u ∈ Set.uIcc s t, HasDerivAt p (-(a u * p u)) u)
    (hr : ∀ u ∈ Set.uIcc s t, HasDerivAt r (-(a u * r u)) u)
    (ha : ∀ u ∈ Set.uIcc s t, star (a u) = -a u)
    (hstart : p s = r s)
    (hunitStart : star (p s) * p s = 1)
    (hunitEnd : p t * star (p t) = 1) :
    p t = r t := by
  have hd (u : ℝ) (hu : u ∈ Set.uIcc s t) :
      HasDerivAt (fun v => star (p v) * r v) 0 u := by
    have hstar : HasDerivAt (fun v => star (p v)) (star (p u) * a u) u := by
      have h := (hp u hu).star
      simpa [star_neg, star_mul, ha u hu] using h
    have h := hstar.mul (hr u hu)
    convert h using 1
    noncomm_ring
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt hd
    ((continuous_const : Continuous (fun _ : ℝ => (0 : A))).intervalIntegrable s t)
  have hcross : star (p t) * r t = 1 := by
    have h : star (p t) * r t - 1 = 0 := by
      simpa [← hstart, hunitStart] using hi.symm
    exact sub_eq_zero.mp h
  calc
    p t = p t * 1 := (mul_one _).symm
    _ = p t * (star (p t) * r t) := by rw [hcross]
    _ = r t := by rw [← mul_assoc, hunitEnd, one_mul]

/-- A differentiable change of frame intertwines the transport equations. -/
theorem berryLocal_gauge_transport_deriv
    (p g a b : ℝ → A) (u : ℝ)
    (hp : HasDerivAt p (-(a u * p u)) u)
    (hg : HasDerivAt g (g u * a u - b u * g u) u) :
    HasDerivAt (fun v => g v * p v) (-(b u * (g u * p u))) u := by
  have h := hg.mul hp
  convert h using 1
  noncomm_ring

/-- For a based lune holonomy built from meridian transports, the
left-trivialized derivative is the endpoint term in the variation formula
when the longitudinal connection vanishes at the poles. -/
theorem berryLocal_lune_derivative_and_endpoint [StarRing A]
    (p q av : ℝ → ℝ → A) (φ : ℝ)
    (hreference : p 0 1 * star (p 0 1) = 1)
    (hderiv : HasDerivAt (fun s => p s 1) (q φ 1) φ)
    (hstart : ∀ s, p s (-1) = 1)
    (hstartDeriv : HasDerivAt (fun s => p s (-1)) (q φ (-1)) φ)
    (hpoles : av φ (-1) = 0 ∧ av φ 1 = 0) :
    HasDerivAt (fun s => star (p 0 1) * p s 1) (star (p 0 1) * q φ 1) φ ∧
      star (star (p 0 1) * p φ 1) * (star (p 0 1) * q φ 1) =
        (star (p φ 1) * av φ 1 * p φ 1 + star (p φ 1) * q φ 1) -
        (star (p φ (-1)) * av φ (-1) * p φ (-1) + star (p φ (-1)) * q φ (-1)) := by
  have hzero : HasDerivAt (fun s => p s (-1)) 0 φ := by
    simpa only [hstart] using (hasDerivAt_const φ (1 : A))
  have hqstart : q φ (-1) = 0 := hstartDeriv.unique hzero
  constructor
  · have h := (hasDerivAt_const φ (star (p 0 1))).mul hderiv
    simp only [zero_mul, zero_add] at h
    exact h
  · simp only [hpoles.1, hpoles.2, mul_zero, zero_mul, zero_add, hqstart, sub_zero]
    rw [star_mul, star_star, mul_assoc (star (p φ 1)),
      ← mul_assoc (p 0 1), hreference, one_mul]

section
open scoped Matrix Matrix.Norms.Frobenius

/-- The non-Abelian curvature commutator has zero trace. -/
theorem berryMatrix_curvature_trace {n : ℕ}
    (duAv dvAu au av : Matrix (Fin n) (Fin n) ℂ) :
    Matrix.trace (duAv - dvAu + au * av - av * au) =
      Matrix.trace duAv - Matrix.trace dvAu := by
  rw [Matrix.trace_sub, Matrix.trace_add, Matrix.trace_sub, Matrix.trace_mul_comm au av]
  abel

/-- A unitary change of frame reduces the trace jump to its logarithmic
matrix derivative. -/
theorem berryMatrix_trace_gauge_jump {n : ℕ}
    (a a' g dg : Matrix (Fin n) (Fin n) ℂ)
    (hg : g * gᴴ = 1)
    (hchange : a' = g * a * gᴴ - dg * gᴴ) :
    Matrix.trace a - Matrix.trace a' = Matrix.trace (dg * gᴴ) := by
  have htrace : Matrix.trace (g * a * gᴴ) = Matrix.trace a := by
    have hg' : gᴴ * g = 1 := mul_eq_one_comm.mp hg
    rw [Matrix.trace_mul_comm]
    simp [← Matrix.mul_assoc, hg']
  rw [hchange, Matrix.trace_sub, htrace]
  abel

section
local instance (n : ℕ) : TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

/-- The determinant is differentiable as a function of its matrix entries. -/
theorem berryMatrix_det_differentiable {n : ℕ} :
    Differentiable ℝ (fun M : Matrix (Fin n) (Fin n) ℂ => M.det) := by
  have heq : (fun M : Matrix (Fin n) (Fin n) ℂ => M.det) =
      (fun M => ∑ σ : Equiv.Perm (Fin n),
        (Equiv.Perm.sign σ : ℂ) * ∏ i, M (σ i) i) := by
    funext M
    exact Matrix.det_apply' M
  rw [heq]
  fun_prop

/-- At the identity, the determinant derivative in direction `A` is its trace. -/
theorem berryMatrix_det_deriv_identity {n : ℕ} (A : Matrix (Fin n) (Fin n) ℂ) :
    HasDerivAt (fun t : ℝ => (1 + t • A).det) (Matrix.trace A) 0 := by
  let P := (1 + (Polynomial.X : Polynomial ℂ) • A.map Polynomial.C).det
  have hp := Polynomial.hasDerivAt P (0 : ℂ)
  have hp' : HasDerivAt (fun t : ℂ => P.eval t) (Matrix.trace A) 0 := by
    simpa [P, Matrix.derivative_det_one_add_X_smul] using hp
  have hr := hp'.comp_ofReal
  have heq (t : ℝ) : P.eval (t : ℂ) = (1 + t • A).det := by
    dsimp [P]
    change (Polynomial.evalRingHom (t : ℂ)) _ = _
    rw [RingHom.map_det]
    congr 1
    ext i j
    by_cases h : i = j <;>
      simp only [RingHom.mapMatrix_apply, Matrix.add_apply, Matrix.map_apply,
        Matrix.smul_apply, Matrix.one_apply, h, ↓reduceIte, Complex.real_smul]
    all_goals change Polynomial.eval (t : ℂ) _ = _
    all_goals simp only [smul_eq_mul, Polynomial.eval_add, Polynomial.eval_mul,
      Polynomial.eval_X, Polynomial.eval_C, Polynomial.eval_one, Polynomial.eval_zero]
  have hr' : HasDerivAt (fun t : ℝ => P.eval (t : ℂ)) (Matrix.trace A) 0 := by
    simpa only [Function.comp_def, Complex.ofReal_zero] using hr
  convert hr' using 1
  funext t
  exact (heq t).symm

/-- Jacobi's determinant formula along a differentiable matrix path at a
unitary point. -/
theorem berryMatrix_unitary_det_deriv {n : ℕ} (g : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (dg : Matrix (Fin n) (Fin n) ℂ) (u : ℝ)
    (hp : HasDerivAt g dg u) (hu : g u * (g u)ᴴ = 1) :
    HasDerivAt (fun t => (g t).det)
      ((g u).det * Matrix.trace ((g u)ᴴ * dg)) u := by
  have hu' : (g u)ᴴ * g u = 1 := mul_eq_one_comm.mp hu
  obtain ⟨D, hD⟩ := berryMatrix_det_differentiable (1 : Matrix (Fin n) (Fin n) ℂ)
  have htrace (A : Matrix (Fin n) (Fin n) ℂ) : D A = Matrix.trace A := by
    have hl : HasDerivAt (fun t : ℝ => (1 : Matrix (Fin n) (Fin n) ℂ) + t • A) A 0 := by
      have h := (hasDerivAt_const (0 : ℝ) (1 : Matrix (Fin n) (Fin n) ℂ)).add
        ((hasDerivAt_id (0 : ℝ)).smul_const A)
      change HasDerivAt (fun t : ℝ => (1 : Matrix (Fin n) (Fin n) ℂ) + t • A)
        (0 + (1 : ℝ) • A) 0 at h
      simpa only [one_smul, zero_add] using h
    have hD' : HasFDerivAt (fun M : Matrix (Fin n) (Fin n) ℂ => M.det) D
        ((1 : Matrix (Fin n) (Fin n) ℂ) + (0 : ℝ) • A) := by
      simpa only [zero_smul, add_zero] using hD
    have h := hD'.comp_hasDerivAt 0 hl
    exact h.unique (berryMatrix_det_deriv_identity A)
  have htrans : HasDerivAt (fun t => (g u)ᴴ * g t) ((g u)ᴴ * dg) u :=
    hp.const_mul ((g u)ᴴ)
  have hD' : HasFDerivAt (fun M : Matrix (Fin n) (Fin n) ℂ => M.det) D
      ((g u)ᴴ * g u) := by simpa only [hu'] using hD
  have hdet := hD'.comp_hasDerivAt u htrans
  rw [htrace] at hdet
  have hunitdet : (g u).det * ((g u)ᴴ).det = 1 := by
    rw [← Matrix.det_mul, hu, Matrix.det_one]
  have h := hdet.const_mul ((g u).det)
  simpa only [Function.comp_def, Matrix.det_mul, ← mul_assoc, hunitdet, one_mul] using h

/-- The logarithmic derivative of a locally unitary matrix path has purely
imaginary trace. -/
theorem berryMatrix_unitary_log_trace {n : ℕ} (g : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (dg : Matrix (Fin n) (Fin n) ℂ) (u : ℝ)
    (hg : HasDerivAt g dg u) (hu : ∀ᶠ v in nhds u, g v * (g v)ᴴ = 1) :
    Matrix.trace ((g u)ᴴ * dg) =
      Complex.I * ((Matrix.trace ((g u)ᴴ * dg)).im : ℂ) := by
  have hd := hg.star.mul hg
  have hd' : HasDerivAt (fun v => (g v)ᴴ * g v)
      (dgᴴ * g u + (g u)ᴴ * dg) u := hd
  have hzero : HasDerivAt (fun v => (g v)ᴴ * g v) 0 u := by
    apply (hasDerivAt_const u (1 : Matrix (Fin n) (Fin n) ℂ)).congr_of_eventuallyEq
    filter_upwards [hu] with v hv
    exact mul_eq_one_comm.mp hv
  have hs := hd'.unique hzero
  have hskew : ((g u)ᴴ * dg)ᴴ = -((g u)ᴴ * dg) := by
    simp only [Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
    exact eq_neg_of_add_eq_zero_left hs
  have ht : star (Matrix.trace ((g u)ᴴ * dg)) = -Matrix.trace ((g u)ᴴ * dg) := by
    rw [← Matrix.trace_conjTranspose, hskew, Matrix.trace_neg]
  have hr : (Matrix.trace ((g u)ᴴ * dg)).re = 0 := by
    have h := congrArg Complex.re ht
    simp only [Complex.star_def, Complex.conj_re, Complex.neg_re] at h
    linarith
  apply Complex.ext <;> simp [Complex.mul_re, Complex.mul_im, hr]

/-- The logarithmic trace remains purely imaginary at the endpoints of a
nondegenerate interval when unitarity holds only on that interval. -/
theorem berryMatrix_unitary_log_trace_on_interval {n : ℕ}
    (g : ℝ → Matrix (Fin n) (Fin n) ℂ) (dg : Matrix (Fin n) (Fin n) ℂ)
    {a b u : ℝ} (hab : a < b) (hu : u ∈ Set.Icc a b)
    (hg : HasDerivWithinAt g dg (Set.Icc a b) u)
    (hunit : ∀ v ∈ Set.Icc a b, g v * (g v)ᴴ = 1) :
    Matrix.trace ((g u)ᴴ * dg) =
      Complex.I * ((Matrix.trace ((g u)ᴴ * dg)).im : ℂ) := by
  have hd : HasDerivWithinAt (fun v => (g v)ᴴ * g v)
      (dgᴴ * g u + (g u)ᴴ * dg) (Set.Icc a b) u :=
    hg.star.mul hg
  have hzero : HasDerivWithinAt (fun v => (g v)ᴴ * g v) 0 (Set.Icc a b) u := by
    apply (hasDerivAt_const u (1 : Matrix (Fin n) (Fin n) ℂ)).hasDerivWithinAt
      |>.congr_of_eventuallyEq_of_mem ?_ hu
    apply eventually_nhdsWithin_of_forall
    intro v hv
    exact mul_eq_one_comm.mp (hunit v hv)
  have hunique := uniqueDiffOn_Icc hab u hu
  have hs : dgᴴ * g u + (g u)ᴴ * dg = 0 := by
    rw [← hd.derivWithin hunique, ← hzero.derivWithin hunique]
  have hskew : ((g u)ᴴ * dg)ᴴ = -((g u)ᴴ * dg) := by
    simp only [Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
    exact eq_neg_of_add_eq_zero_left hs
  have ht : star (Matrix.trace ((g u)ᴴ * dg)) = -Matrix.trace ((g u)ᴴ * dg) := by
    rw [← Matrix.trace_conjTranspose, hskew, Matrix.trace_neg]
  have hr : (Matrix.trace ((g u)ᴴ * dg)).re = 0 := by
    have h := congrArg Complex.re ht
    simp only [Complex.star_def, Complex.conj_re, Complex.neg_re] at h
    linarith
  apply Complex.ext <;> simp [Complex.mul_re, Complex.mul_im, hr]

end

/-- The trace of a unitary frame's logarithmic derivative is the derivative
of a local real lift of its determinant phase. -/
theorem berryMatrix_trace_gauge_phase {n : ℕ} (g : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (dg : Matrix (Fin n) (Fin n) ℂ) (phase : ℝ → ℝ) (dphase u : ℝ)
    (hg : HasDerivAt g dg u) (hu : g u * (g u)ᴴ = 1)
    (hp : HasDerivAt phase dphase u)
    (hdet : (fun v => (g v).det) =ᶠ[nhds u]
      (fun v => (Circle.exp (phase v) : ℂ))) :
    Matrix.trace (dg * (g u)ᴴ) = Complex.I * (dphase : ℂ) := by
  have he : HasDerivAt (fun v => (Circle.exp (phase v) : ℂ))
      ((Circle.exp (phase u) : ℂ) * ((dphase : ℂ) * Complex.I)) u := by
    have h := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt u hp).mul_const Complex.I
    simpa [Circle.coe_exp, mul_assoc] using h.cexp
  have hd := berryMatrix_unitary_det_deriv g dg u hg hu
  have he' := he.congr_of_eventuallyEq hdet
  have hval : (g u).det = (Circle.exp (phase u) : ℂ) := hdet.self_of_nhds
  rw [← hval] at he'
  have heq := hd.unique he'
  have hne : (g u).det ≠ 0 := by
    intro hz
    have hh := congrArg Matrix.det hu
    simp [Matrix.det_mul, hz] at hh
  have hresult := mul_left_cancel₀ hne heq
  rw [Matrix.trace_mul_comm]
  simpa [mul_comm] using hresult

/-- A continuously differentiable unitary matrix path starting at the identity
has a continuously differentiable real lift of its determinant phase. -/
theorem berryMatrix_unitary_det_phase {n : ℕ}
    (g dg : ℝ → Matrix (Fin n) (Fin n) ℂ) (s : ℝ)
    (hg : ∀ u, HasDerivAt g (dg u) u)
    (hu : ∀ u, g u * (g u)ᴴ = 1)
    (hdg : Continuous dg) (hstart : g s = 1) :
    ∃ phase dphase : ℝ → ℝ, Continuous phase ∧ Continuous dphase ∧
      (∀ u, HasDerivAt phase (dphase u) u) ∧
      (∀ u, (g u).det = (Circle.exp (phase u) : ℂ)) := by
  let dphase : ℝ → ℝ := fun u => (Matrix.trace ((g u)ᴴ * dg u)).im
  let phase : ℝ → ℝ := fun u => ∫ v in s..u, dphase v
  have hgcont : Continuous g := continuous_iff_continuousAt.mpr (fun u => (hg u).continuousAt)
  have hdcont : Continuous dphase := by
    exact Complex.continuous_im.comp ((hgcont.matrix_conjTranspose.matrix_mul hdg).matrix_trace)
  have hp (u : ℝ) : HasDerivAt phase (dphase u) u :=
    intervalIntegral.integral_hasDerivAt_right (hdcont.intervalIntegrable s u)
      hdcont.aestronglyMeasurable.stronglyMeasurableAtFilter hdcont.continuousAt
  have hpc : Continuous phase :=
    continuous_iff_continuousAt.mpr (fun u => (hp u).continuousAt)
  let e : ℝ → ℂ := fun u => Circle.exp (phase u)
  let z : ℝ → ℂ := fun u => (g u).det
  have he (u : ℝ) : HasDerivAt e (e u * (Complex.I * (dphase u : ℂ))) u := by
    have h := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt u (hp u)).mul_const Complex.I
    simpa [e, Circle.coe_exp, mul_assoc, mul_comm, mul_left_comm] using h.cexp
  have hz (u : ℝ) : HasDerivAt z (z u * (Complex.I * (dphase u : ℂ))) u := by
    have h := berryMatrix_unitary_det_deriv g (dg u) u (hg u) (hu u)
    have htrace := berryMatrix_unitary_log_trace g (dg u) u (hg u)
      (Filter.Eventually.of_forall hu)
    rw [htrace] at h
    exact h
  have hcross (u : ℝ) : HasDerivAt (fun v => star (e v) * z v) 0 u := by
    have he' : HasDerivAt (fun v => star (e v))
        (-(star (e u) * (Complex.I * (dphase u : ℂ)))) u := by
      have h := (he u).star
      simpa [star_mul, Complex.star_def, mul_assoc, mul_comm, mul_left_comm] using h
    have h := he'.mul (hz u)
    convert h using 1
    ring
  have hbase : star (e s) * z s = 1 := by simp [e, z, phase, hstart]
  have hratio (u : ℝ) : star (e u) * z u = 1 := by
    have h := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (fun v _ => hcross v)
      ((continuous_const : Continuous (fun _ : ℝ => (0 : ℂ))).intervalIntegrable s u)
    simp only [intervalIntegral.integral_zero] at h
    rw [hbase] at h
    have h' : star (e u) * z u - 1 = 0 := h.symm
    exact sub_eq_zero.mp h'
  have heunit (u : ℝ) : e u * star (e u) = 1 := by
    have h : star (e u) = (((Circle.exp (phase u))⁻¹ : Circle) : ℂ) := by
      simpa only [e, RCLike.star_def] using (Circle.coe_inv_eq_conj (Circle.exp (phase u))).symm
    rw [h]
    exact congrArg (fun z : Circle => (z : ℂ)) (mul_inv_cancel (Circle.exp (phase u)))
  refine ⟨phase, dphase, hpc, hdcont, hp, ?_⟩
  intro u
  have h := congrArg (fun x : ℂ => e u * x) (hratio u)
  simpa only [← mul_assoc, heunit, one_mul, mul_one, z, e] using h

/-- A `C¹` unitary path on a closed interval has a differentiable determinant
phase; only one-sided derivatives are required at its endpoints. -/
theorem berryMatrix_unitary_det_phase_on_interval {n : ℕ}
    (g dg : ℝ → Matrix (Fin n) (Fin n) ℂ) {a b : ℝ} (hab : a < b)
    (hg : ∀ u ∈ Set.Icc a b, HasDerivWithinAt g (dg u) (Set.Icc a b) u)
    (hu : ∀ u ∈ Set.Icc a b, g u * (g u)ᴴ = 1)
    (hdg : ContinuousOn dg (Set.Icc a b)) (hstart : g a = 1) :
    ∃ phase dphase : ℝ → ℝ, Continuous phase ∧ Continuous dphase ∧
      (∀ u, HasDerivAt phase (dphase u) u) ∧
      (∀ u ∈ Set.Icc a b,
        Matrix.trace ((g u)ᴴ * dg u) = Complex.I * (dphase u : ℂ)) ∧
      (∀ u ∈ Set.Icc a b, (g u).det = (Circle.exp (phase u) : ℂ)) := by
  let c : ℝ → ℝ := fun u => max a (min u b)
  have hc : Continuous c := continuous_const.max (continuous_id.min continuous_const)
  have hcin (u : ℝ) : c u ∈ Set.Icc a b :=
    ⟨le_max_left _ _, max_le hab.le (min_le_right _ _)⟩
  have hceq (u : ℝ) (hu' : u ∈ Set.Icc a b) : c u = u := by
    simp [c, min_eq_left hu'.2, max_eq_right hu'.1]
  have hgcont : ContinuousOn g (Set.Icc a b) := HasDerivWithinAt.continuousOn hg
  have hgc : Continuous (g ∘ c) := hgcont.comp_continuous hc hcin
  have hdgc : Continuous (dg ∘ c) := hdg.comp_continuous hc hcin
  let dphase : ℝ → ℝ := fun u => (Matrix.trace ((g (c u))ᴴ * dg (c u))).im
  let phase : ℝ → ℝ := fun u => ∫ v in a..u, dphase v
  have hdcont : Continuous dphase := by
    exact Complex.continuous_im.comp ((hgc.matrix_conjTranspose.matrix_mul hdgc).matrix_trace)
  have hp (u : ℝ) : HasDerivAt phase (dphase u) u :=
    intervalIntegral.integral_hasDerivAt_right (hdcont.intervalIntegrable a u)
      hdcont.aestronglyMeasurable.stronglyMeasurableAtFilter hdcont.continuousAt
  have hpc : Continuous phase :=
    continuous_iff_continuousAt.mpr (fun u => (hp u).continuousAt)
  have htrace (u : ℝ) (hu' : u ∈ Set.Icc a b) :
      Matrix.trace ((g u)ᴴ * dg u) = Complex.I * (dphase u : ℂ) := by
    rw [berryMatrix_unitary_log_trace_on_interval g (dg u) hab hu' (hg u hu') hu]
    simp only [dphase, hceq u hu']
  let e : ℝ → ℂ := fun u => Circle.exp (phase u)
  let z : ℝ → ℂ := fun u => (g u).det
  have hzc : ContinuousOn z (Set.Icc a b) :=
    (continuous_id.matrix_det).comp_continuousOn hgcont
  have he (u : ℝ) : HasDerivAt e (e u * (Complex.I * (dphase u : ℂ))) u := by
    have h := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt u (hp u)).mul_const Complex.I
    simpa [e, Circle.coe_exp, mul_assoc, mul_comm, mul_left_comm] using h.cexp
  have hecont : Continuous e :=
    continuous_iff_continuousAt.mpr (fun u => (he u).continuousAt)
  have hz (u : ℝ) (hu' : u ∈ Set.Ioo a b) :
      HasDerivAt z (z u * (Complex.I * (dphase u : ℂ))) u := by
    have hu'' : u ∈ Set.Icc a b := Set.Ioo_subset_Icc_self hu'
    have h := berryMatrix_unitary_det_deriv g (dg u) u
      ((hg u hu'').hasDerivAt (Icc_mem_nhds hu'.1 hu'.2)) (hu u hu'')
    rw [htrace u hu''] at h
    exact h
  have hcross (u : ℝ) (hu' : u ∈ Set.Ioo a b) :
      HasDerivAt (fun v => star (e v) * z v) 0 u := by
    have he' : HasDerivAt (fun v => star (e v))
        (-(star (e u) * (Complex.I * (dphase u : ℂ)))) u := by
      have h := (he u).star
      simpa [star_mul, Complex.star_def, mul_assoc, mul_comm, mul_left_comm] using h
    have h := he'.mul (hz u hu')
    convert h using 1
    ring
  have hbase : star (e a) * z a = 1 := by simp [e, z, phase, hstart]
  have hratio (u : ℝ) (hu' : u ∈ Set.Icc a b) : star (e u) * z u = 1 := by
    have hcrosscont : ContinuousOn (fun v => star (e v) * z v) (Set.Icc a u) :=
      hecont.star.continuousOn.mul (hzc.mono (Set.Icc_subset_Icc le_rfl hu'.2))
    have h := intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le hu'.1 hcrosscont
      (fun v hv => hcross v ⟨hv.1, lt_of_lt_of_le hv.2 hu'.2⟩)
      ((continuous_const : Continuous (fun _ : ℝ => (0 : ℂ))).intervalIntegrable a u)
    simp only [intervalIntegral.integral_zero] at h
    rw [hbase] at h
    have h' : star (e u) * z u - 1 = 0 := h.symm
    exact sub_eq_zero.mp h'
  have heunit (u : ℝ) : e u * star (e u) = 1 := by
    have h : star (e u) = (((Circle.exp (phase u))⁻¹ : Circle) : ℂ) := by
      simpa only [e, RCLike.star_def] using (Circle.coe_inv_eq_conj (Circle.exp (phase u))).symm
    rw [h]
    exact congrArg (fun z : Circle => (z : ℂ)) (mul_inv_cancel (Circle.exp (phase u)))
  refine ⟨phase, dphase, hpc, hdcont, hp, htrace, ?_⟩
  intro u hu'
  have h := congrArg (fun x : ℂ => e u * x) (hratio u hu')
  simpa only [← mul_assoc, heunit, one_mul, mul_one, z, e] using h

/-- The integrated trace of non-Abelian curvature is the trace jump on the
longitude seam, under the stated local regularity and pole conditions. -/
theorem berryMatrix_curvature_flux_from_seam {n : ℕ}
    (au av dvAu duAv : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ) (L : ℝ)
    (hb : ∀ φ u, u ∈ Set.uIcc (-1 : ℝ) 1 →
      HasDerivAt (av φ) (duAv φ u) u)
    (ha : ∀ u φ, φ ∈ Set.uIcc 0 L →
      HasDerivAt (fun v => au v u) (dvAu φ u) φ)
    (hdu : ∀ φ, Continuous (fun u => Matrix.trace (duAv φ u)))
    (hdv : ∀ φ, Continuous (fun u => Matrix.trace (dvAu φ u)))
    (hdv' : ∀ u, Continuous (fun φ => Matrix.trace (dvAu φ u)))
    (houterU : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, Matrix.trace (duAv φ u)) MeasureTheory.volume 0 L)
    (houterV : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, Matrix.trace (dvAu φ u)) MeasureTheory.volume 0 L)
    (hswap : MeasureTheory.IntegrableOn
      (fun z : ℝ × ℝ => Matrix.trace (dvAu z.1 z.2))
      (Set.uIoc 0 L ×ˢ Set.uIoc (-1 : ℝ) 1))
    (hpoles : ∀ φ, Matrix.trace (av φ 1) = Matrix.trace (av φ (-1))) :
    (∫ φ in (0 : ℝ)..L, ∫ u in (-1 : ℝ)..1,
      Matrix.trace (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)) =
      ∫ u in (-1 : ℝ)..1, Matrix.trace (au 0 u) - Matrix.trace (au L u) := by
  let T : Matrix (Fin n) (Fin n) ℂ →L[ℝ] ℂ :=
    (Matrix.traceLinearMap (Fin n) ℝ ℂ).toContinuousLinearMap
  have hT (M : Matrix (Fin n) (Fin n) ℂ) : T M = Matrix.trace M := by
    change (↑((Matrix.traceLinearMap (Fin n) ℝ ℂ).toContinuousLinearMap) :
      Matrix (Fin n) (Fin n) ℂ → ℂ) M = Matrix.trace M
    rw [LinearMap.coe_toContinuousLinearMap']
    rfl
  have hb' (φ u : ℝ) (hu : u ∈ Set.uIcc (-1 : ℝ) 1) :
      HasDerivAt (fun v => Matrix.trace (av φ v)) (Matrix.trace (duAv φ u)) u := by
    have h := T.hasFDerivAt.comp_hasDerivAt u (hb φ u hu)
    change HasDerivAt (fun v => T (av φ v)) (T (duAv φ u)) u at h
    simp_rw [hT] at h
    exact h
  have ha' (u φ : ℝ) (hφ : φ ∈ Set.uIcc 0 L) :
      HasDerivAt (fun v => Matrix.trace (au v u)) (Matrix.trace (dvAu φ u)) φ := by
    have h := T.hasFDerivAt.comp_hasDerivAt φ (ha u φ hφ)
    change HasDerivAt (fun v => T (au v u)) (T (dvAu φ u)) φ at h
    simp_rw [hT] at h
    exact h
  have h := berryLocal_flux_from_seam
    (fun φ u => Matrix.trace (au φ u)) (fun φ u => Matrix.trace (av φ u))
    (fun φ u => Matrix.trace (dvAu φ u)) (fun φ u => Matrix.trace (duAv φ u))
    L hb' ha' hdu hdv hdv' houterU houterV hswap hpoles
  convert h using 1
  apply intervalIntegral.integral_congr
  intro φ _
  apply intervalIntegral.integral_congr
  intro u _
  exact berryMatrix_curvature_trace _ _ _ _

/-- The adjoint transport equation follows from the transport equation
when the connection coefficient is skew-Hermitian. -/
theorem berryMatrix_adjoint_transport_deriv {n : ℕ}
    (p a : ℝ → Matrix (Fin n) (Fin n) ℂ) (t : ℝ)
    (hp : HasDerivAt p (-(a t * p t)) t) (ha : (a t)ᴴ = -a t) :
    HasDerivAt (fun s => (p s)ᴴ) ((p t)ᴴ * a t) t := by
  have h := hp.star
  change HasDerivAt (fun s => (p s)ᴴ) ((-(a t * p t))ᴴ) t at h
  simpa [Matrix.conjTranspose_neg, Matrix.conjTranspose_mul, ha] using h

/-- A bounded continuous skew-adjoint matrix coefficient admits transport
from any unitary initial matrix on a sufficiently short interval. -/
theorem berryMatrix_transport_exists_local_from_unitary {n : ℕ}
    (a : ℝ → Matrix (Fin n) (Fin n) ℂ) {s t : ℝ} (hst : s ≤ t)
    (x₀ : Matrix (Fin n) (Fin n) ℂ) (hx₀ : x₀ * x₀ᴴ = 1)
    (K : ℝ≥0) (ha : ContinuousOn a (Set.Icc s t))
    (hbound : ∀ u ∈ Set.Icc s t, ‖a u‖ ≤ K)
    (hskew : ∀ u ∈ Set.Icc s t, (a u)ᴴ = -a u)
    (hsmall : (K : ℝ) * (‖(1 : Matrix (Fin n) (Fin n) ℂ)‖ + 1) * (t - s) ≤ 1) :
    ∃ p : ℝ → Matrix (Fin n) (Fin n) ℂ, p s = x₀ ∧
      (∀ u ∈ Set.Icc s t, HasDerivWithinAt p (-(a u * p u)) (Set.Icc s t) u) ∧
      (∀ u ∈ Set.Icc s t, p u * (p u)ᴴ = 1) := by
  have hnorm : ‖x₀‖ = ‖(1 : Matrix (Fin n) (Fin n) ℂ)‖ := by
    apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
    rw [berryFrobenius_norm_sq_trace, berryFrobenius_norm_sq_trace,
      mul_eq_one_comm.mp hx₀]
    simp
  obtain ⟨p, hpstart, hp⟩ :=
    berryLocal_transport_exists a hst x₀ K ha hbound (by simpa [hnorm] using hsmall)
  refine ⟨p, hpstart, hp, ?_⟩
  have hunit := berryLocal_transport_preserves_unitary_within p a hp hskew
    (by rw [hpstart]; exact mul_eq_one_comm.mp hx₀)
  intro u hu
  exact mul_eq_one_comm.mp (hunit u hu)

/-- The local matrix transport may in particular start at the identity. -/
theorem berryMatrix_transport_exists_local {n : ℕ}
    (a : ℝ → Matrix (Fin n) (Fin n) ℂ) {s t : ℝ} (hst : s ≤ t)
    (K : ℝ≥0) (ha : ContinuousOn a (Set.Icc s t))
    (hbound : ∀ u ∈ Set.Icc s t, ‖a u‖ ≤ K)
    (hskew : ∀ u ∈ Set.Icc s t, (a u)ᴴ = -a u)
    (hsmall : (K : ℝ) * (‖(1 : Matrix (Fin n) (Fin n) ℂ)‖ + 1) * (t - s) ≤ 1) :
    ∃ p : ℝ → Matrix (Fin n) (Fin n) ℂ, p s = 1 ∧
      (∀ u ∈ Set.Icc s t, HasDerivWithinAt p (-(a u * p u)) (Set.Icc s t) u) ∧
      (∀ u ∈ Set.Icc s t, p u * (p u)ᴴ = 1) :=
  berryMatrix_transport_exists_local_from_unitary a hst 1 (by simp)
    K ha hbound hskew hsmall

private theorem berryMatrix_transport_exists_of_budget {n : ℕ}
    (a : ℝ → Matrix (Fin n) (Fin n) ℂ) (K : ℝ≥0) (N : ℕ) :
    ∀ {s t : ℝ}, s ≤ t → ∀ x₀ : Matrix (Fin n) (Fin n) ℂ, x₀ * x₀ᴴ = 1 →
      ContinuousOn a (Set.Icc s t) →
      (∀ u ∈ Set.Icc s t, ‖a u‖ ≤ K) →
      (∀ u ∈ Set.Icc s t, (a u)ᴴ = -a u) →
      (K : ℝ) * (‖(1 : Matrix (Fin n) (Fin n) ℂ)‖ + 1) * (t - s) ≤ N →
      ∃ p : ℝ → Matrix (Fin n) (Fin n) ℂ, p s = x₀ ∧
        (∀ u ∈ Set.Icc s t,
          HasDerivWithinAt p (-(a u * p u)) (Set.Icc s t) u) ∧
        (∀ u ∈ Set.Icc s t, p u * (p u)ᴴ = 1) := by
  induction N with
  | zero =>
    intro s t hst x₀ hx₀ ha hbound hskew hbudget
    apply berryMatrix_transport_exists_local_from_unitary a hst x₀ hx₀ K ha hbound hskew
    exact le_trans hbudget (by norm_num)
  | succ N ih =>
    intro s t hst x₀ hx₀ ha hbound hskew hbudget
    let m : ℝ := s + (t - s) / ((N : ℝ) + 1)
    let B : ℝ := (K : ℝ) * (‖(1 : Matrix (Fin n) (Fin n) ℂ)‖ + 1)
    have hB : 0 ≤ B := by dsimp [B]; positivity
    have hd : 0 < (N : ℝ) + 1 := by positivity
    have hsm : s ≤ m := by
      dsimp [m]
      exact le_add_of_nonneg_right (div_nonneg (sub_nonneg.mpr hst) hd.le)
    have hmt : m ≤ t := by
      dsimp [m]
      have h := div_le_self (sub_nonneg.mpr hst)
        (show (1 : ℝ) ≤ (N : ℝ) + 1 by exact le_add_of_nonneg_left (Nat.cast_nonneg N))
      linarith
    have hbudget' : B * (t - s) ≤ (N : ℝ) + 1 := by
      simpa [B, Nat.cast_succ] using hbudget
    have hsmall : B * (m - s) ≤ 1 := by
      have h := (div_le_one hd).2 hbudget'
      dsimp [m]
      rw [show s + (t - s) / ((N : ℝ) + 1) - s =
        (t - s) / ((N : ℝ) + 1) by ring, ← mul_div_assoc]
      exact h
    have hrest : B * (t - m) ≤ (N : ℝ) := by
      have h := mul_nonneg (sub_nonneg.mpr hbudget') (show 0 ≤ (N : ℝ) by positivity)
      dsimp [m]
      have hden : ((N : ℝ) + 1) ≠ 0 := ne_of_gt hd
      field_simp
      nlinarith
    have hlsub : Set.Icc s m ⊆ Set.Icc s t := Set.Icc_subset_Icc le_rfl hmt
    have hrsub : Set.Icc m t ⊆ Set.Icc s t := Set.Icc_subset_Icc hsm le_rfl
    obtain ⟨p, hpstart, hp, hpunit⟩ :=
      berryMatrix_transport_exists_local_from_unitary a hsm x₀ hx₀ K
        (ha.mono hlsub) (fun u hu => hbound u (hlsub hu))
        (fun u hu => hskew u (hlsub hu)) (by simpa [B] using hsmall)
    obtain ⟨q, hqstart, hq, hqunit⟩ :=
      ih hmt (p m) (hpunit m ⟨hsm, le_rfl⟩) (ha.mono hrsub)
        (fun u hu => hbound u (hrsub hu)) (fun u hu => hskew u (hrsub hu))
        (by simpa [B] using hrest)
    obtain ⟨r, hrleft, hrright, hr⟩ :=
      berryLocal_ode_glue (fun u x => -(a u * x)) p q hsm hmt hp hq hqstart.symm
    refine ⟨r, (hrleft ⟨le_rfl, hsm⟩).trans hpstart, hr, ?_⟩
    intro u hu
    by_cases h : u ≤ m
    · rw [hrleft ⟨hu.1, h⟩]
      exact hpunit u ⟨hu.1, h⟩
    · have h' : m ≤ u := (not_le.mp h).le
      rw [hrright ⟨h', hu.2⟩]
      exact hqunit u ⟨h', hu.2⟩

/-- Every continuous skew-adjoint matrix coefficient on a closed interval
has a unitary transport from any unitary initial matrix. -/
theorem berryMatrix_transport_exists_on_interval {n : ℕ}
    (a : ℝ → Matrix (Fin n) (Fin n) ℂ) {s t : ℝ} (hst : s ≤ t)
    (x₀ : Matrix (Fin n) (Fin n) ℂ) (hx₀ : x₀ * x₀ᴴ = 1)
    (ha : ContinuousOn a (Set.Icc s t))
    (hskew : ∀ u ∈ Set.Icc s t, (a u)ᴴ = -a u) :
    ∃ p : ℝ → Matrix (Fin n) (Fin n) ℂ, p s = x₀ ∧
      (∀ u ∈ Set.Icc s t,
        HasDerivWithinAt p (-(a u * p u)) (Set.Icc s t) u) ∧
      (∀ u ∈ Set.Icc s t, p u * (p u)ᴴ = 1) := by
  obtain ⟨C, hC⟩ := isCompact_Icc.bddAbove_image ha.norm
  let K : ℝ≥0 := ⟨max C 0, le_max_right _ _⟩
  have hbound : ∀ u ∈ Set.Icc s t, ‖a u‖ ≤ K := by
    intro u hu
    exact (hC ⟨u, hu, rfl⟩).trans (le_max_left _ _)
  obtain ⟨N, hN⟩ := exists_nat_ge
    ((K : ℝ) * (‖(1 : Matrix (Fin n) (Fin n) ℂ)‖ + 1) * (t - s))
  exact berryMatrix_transport_exists_of_budget a K N hst x₀ hx₀ ha hbound hskew hN

section
local instance (n : ℕ) : TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

/-- Every continuous skew-adjoint matrix coefficient on a closed interval
has identity-based unitary transport with full derivatives at the endpoints. -/
theorem berryMatrix_transport_exists {n : ℕ}
    (a : ℝ → Matrix (Fin n) (Fin n) ℂ) {s t : ℝ} (hst : s ≤ t)
    (ha : ContinuousOn a (Set.Icc s t))
    (hskew : ∀ u ∈ Set.Icc s t, (a u)ᴴ = -a u) :
    ∃ p : ℝ → Matrix (Fin n) (Fin n) ℂ, p s = 1 ∧
      (∀ u ∈ Set.Icc s t, HasDerivAt p (-(a u * p u)) u) ∧
      (∀ u ∈ Set.Icc s t, p u * (p u)ᴴ = 1) := by
  let c : ℝ → ℝ := fun u => max s (min u t)
  have hc : Continuous c := continuous_const.max (continuous_id.min continuous_const)
  have hcin (u : ℝ) : c u ∈ Set.Icc s t :=
    ⟨le_max_left _ _, max_le hst (min_le_right _ _)⟩
  have hceq (u : ℝ) (hu : u ∈ Set.Icc s t) : c u = u := by
    simp [c, min_eq_left hu.2, max_eq_right hu.1]
  let a' : ℝ → Matrix (Fin n) (Fin n) ℂ := a ∘ c
  have hac : Continuous a' := ha.comp_continuous hc hcin
  have haskew (u : ℝ) : (a' u)ᴴ = -a' u := hskew (c u) (hcin u)
  have hext : s - 1 ≤ t + 1 := by linarith
  obtain ⟨p, _, hp, hunit⟩ :=
    berryMatrix_transport_exists_on_interval a' hext 1 (by simp) hac.continuousOn
      (fun u _ => haskew u)
  have hs : s ∈ Set.Icc (s - 1) (t + 1) := by constructor <;> linarith
  have hsunit : (p s)ᴴ * p s = 1 := mul_eq_one_comm.mp (hunit s hs)
  let q : ℝ → Matrix (Fin n) (Fin n) ℂ := fun u => p u * (p s)ᴴ
  refine ⟨q, hunit s hs, ?_, ?_⟩
  · intro u hu
    have hinside : u ∈ Set.Icc (s - 1) (t + 1) := by
      constructor <;> linarith [hu.1, hu.2]
    have hderiv := ((hp u hinside).hasDerivAt
      (Icc_mem_nhds (by linarith [hu.1]) (by linarith [hu.2]))).mul_const ((p s)ᴴ)
    simpa [q, a', hceq u hu, neg_mul, Matrix.mul_assoc] using hderiv
  · intro u hu
    have hinside : u ∈ Set.Icc (s - 1) (t + 1) := by
      constructor <;> linarith [hu.1, hu.2]
    dsimp [q]
    rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
    calc
      _ = p u * ((p s)ᴴ * p s) * (p u)ᴴ := by noncomm_ring
      _ = 1 := by rw [hsunit]; simpa using hunit u hinside

/-- A family of coefficients admits pointwise meridian transports. No
parameter continuity or differentiability is asserted. -/
theorem berryMatrix_transport_family_exists {n : ℕ}
    (a : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ) (parameters : Set ℝ)
    {s t : ℝ} (hst : s ≤ t)
    (ha : ∀ φ ∈ parameters, ContinuousOn (a φ) (Set.Icc s t))
    (hskew : ∀ φ ∈ parameters, ∀ u ∈ Set.Icc s t, (a φ u)ᴴ = -a φ u) :
    ∃ p : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ, ∀ φ ∈ parameters,
      p φ s = 1 ∧
      (∀ u ∈ Set.Icc s t, HasDerivAt (p φ) (-(a φ u * p φ u)) u) ∧
      (∀ u ∈ Set.Icc s t, p φ u * (p φ u)ᴴ = 1) := by
  classical
  have hex : ∀ φ ∈ parameters, ∃ p : ℝ → Matrix (Fin n) (Fin n) ℂ,
      p s = 1 ∧
      (∀ u ∈ Set.Icc s t, HasDerivAt p (-(a φ u * p u)) u) ∧
      (∀ u ∈ Set.Icc s t, p u * (p u)ᴴ = 1) := by
    intro φ hφ
    exact berryMatrix_transport_exists (a φ) hst (ha φ hφ) (hskew φ hφ)
  choose p hp using hex
  let transport : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ :=
    fun φ => if hφ : φ ∈ parameters then p φ hφ else fun _ => 0
  refine ⟨transport, ?_⟩
  intro φ hφ
  simpa only [transport, dite_eq_left hφ] using hp φ hφ

end

/-- Finite-dimensional skew-Hermitian transport starting at the identity is
unitary throughout the meridian. -/
theorem berryMatrix_transport_unitary {n : ℕ} (p a : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hp : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt p (-(a u * p u)) u)
    (ha : ∀ u ∈ Set.Icc (-1 : ℝ) 1, (a u)ᴴ = -a u)
    (hstart : p (-1) = 1) :
    ∀ u ∈ Set.Icc (-1 : ℝ) 1, p u * (p u)ᴴ = 1 := by
  intro u hu
  have h : (p u)ᴴ * p u = 1 := berryLocal_transport_preserves_unitary p a hp ha hstart u hu
  exact mul_eq_one_comm.mp h

/-- Equal coefficients and initial values give equal meridian transports,
including on the longitude seam. -/
theorem berryMatrix_transport_seam_of_equal_coefficients {n : ℕ}
    (p r a b : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hp : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt p (-(a u * p u)) u)
    (hr : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt r (-(b u * r u)) u)
    (ha : ∀ u ∈ Set.Icc (-1 : ℝ) 1, (a u)ᴴ = -a u)
    (hab : ∀ u ∈ Set.Icc (-1 : ℝ) 1, a u = b u)
    (hpstart : p (-1) = 1) (hrstart : r (-1) = 1) :
    ∀ u ∈ Set.Icc (-1 : ℝ) 1, p u = r u := by
  intro u hu
  have hsub : Set.uIcc (-1 : ℝ) u ⊆ Set.Icc (-1 : ℝ) 1 := by
    rw [Set.uIcc_of_le hu.1]
    exact Set.Icc_subset_Icc le_rfl hu.2
  apply berryLocal_transport_unique p r a (-1) u
  · intro v hv
    exact hp v (hsub hv)
  · intro v hv
    rw [hab v (hsub hv)]
    exact hr v (hsub hv)
  · intro v hv
    exact ha v (hsub hv)
  · rw [hpstart, hrstart]
  · simp [hpstart]
  · exact berryMatrix_transport_unitary p a hp ha hpstart u hu

/-- Transport along a meridian factors at an intermediate point. -/
theorem berryMatrix_transport_concat {n : ℕ}
    (p r a : ℝ → Matrix (Fin n) (Fin n) ℂ) (s m t : ℝ)
    (hsm : s ≤ m) (hmt : m ≤ t)
    (hp : ∀ u ∈ Set.Icc s t, HasDerivAt p (-(a u * p u)) u)
    (hr : ∀ u ∈ Set.Icc m t, HasDerivAt r (-(a u * r u)) u)
    (ha : ∀ u ∈ Set.Icc s t, (a u)ᴴ = -a u)
    (hpstart : p s = 1) (hrstart : r m = 1) :
    p t = r t * p m := by
  have hm : (p m)ᴴ * p m = 1 :=
    berryLocal_transport_unitary_between p a s m
      (fun u hu => hp u ((Set.Icc_subset_Icc le_rfl hmt)
        (by simpa [Set.uIcc_of_le hsm] using hu)))
      (fun u hu => ha u ((Set.Icc_subset_Icc le_rfl hmt)
        (by simpa [Set.uIcc_of_le hsm] using hu))) (by simp [hpstart])
  have ht : p t * (p t)ᴴ = 1 := by
    apply mul_eq_one_comm.mp
    exact berryLocal_transport_unitary_between p a s t
      (fun u hu => hp u (by simpa [Set.uIcc_of_le (hsm.trans hmt)] using hu))
      (fun u hu => ha u (by simpa [Set.uIcc_of_le (hsm.trans hmt)] using hu))
      (by simp [hpstart])
  apply berryLocal_transport_unique p (fun u => r u * p m) a m t
  · intro u hu
    exact hp u ((Set.Icc_subset_Icc hsm le_rfl)
      (by simpa [Set.uIcc_of_le hmt] using hu))
  · intro u hu
    have h := (hr u (by simpa [Set.uIcc_of_le hmt] using hu)).mul_const (p m)
    convert h using 1
    noncomm_ring
  · intro u hu
    exact ha u ((Set.Icc_subset_Icc hsm le_rfl)
      (by simpa [Set.uIcc_of_le hmt] using hu))
  · simp [hrstart]
  · exact hm
  · exact ht

/-- Local matrix transports in two differentiably related unitary frames
agree after inserting the frame changes at the endpoints. -/
theorem berryMatrix_transport_gauge_change {n : ℕ}
    (p r g a b : ℝ → Matrix (Fin n) (Fin n) ℂ) (s t : ℝ)
    (hp : ∀ u ∈ Set.uIcc s t, HasDerivAt p (-(a u * p u)) u)
    (hr : ∀ u ∈ Set.uIcc s t, HasDerivAt r (-(b u * r u)) u)
    (hg : ∀ u ∈ Set.uIcc s t, HasDerivAt g (g u * a u - b u * g u) u)
    (hb : ∀ u ∈ Set.uIcc s t, (b u)ᴴ = -b u)
    (hpstart : p s = 1) (hrstart : r s = 1)
    (hgstart : g s * (g s)ᴴ = 1) :
    r t = g t * p t * (g s)ᴴ := by
  have ht : r t * (r t)ᴴ = 1 := by
    apply mul_eq_one_comm.mp
    exact berryLocal_transport_unitary_between r b s t hr hb (by simp [hrstart])
  apply berryLocal_transport_unique r (fun u => g u * p u * (g s)ᴴ) b s t
  · exact hr
  · intro u hu
    have h := (berryLocal_gauge_transport_deriv p g a b u (hp u hu) (hg u hu)).mul_const
      ((g s)ᴴ)
    convert h using 1
    noncomm_ring
  · exact hb
  · simp [hpstart, hrstart, hgstart]
  · simp [hrstart]
  · exact ht

/-- Factoring a meridian at a chart overlap inserts the transition matrix
between the two chart transports. Endpoint frame changes are kept explicit. -/
theorem berryMatrix_transport_two_charts {n : ℕ}
    (p q south north gs gn a asouth anorth :
      ℝ → Matrix (Fin n) (Fin n) ℂ) (s m t : ℝ)
    (hsm : s ≤ m) (hmt : m ≤ t)
    (hp : ∀ u ∈ Set.Icc s t, HasDerivAt p (-(a u * p u)) u)
    (hq : ∀ u ∈ Set.Icc m t, HasDerivAt q (-(a u * q u)) u)
    (ha : ∀ u ∈ Set.Icc s t, (a u)ᴴ = -a u)
    (hs : ∀ u ∈ Set.Icc s m, HasDerivAt south (-(asouth u * south u)) u)
    (hn : ∀ u ∈ Set.Icc m t, HasDerivAt north (-(anorth u * north u)) u)
    (hgs : ∀ u ∈ Set.Icc s m,
      HasDerivAt gs (gs u * a u - asouth u * gs u) u)
    (hgn : ∀ u ∈ Set.Icc m t,
      HasDerivAt gn (gn u * a u - anorth u * gn u) u)
    (has : ∀ u ∈ Set.Icc s m, (asouth u)ᴴ = -asouth u)
    (han : ∀ u ∈ Set.Icc m t, (anorth u)ᴴ = -anorth u)
    (hpstart : p s = 1) (hqstart : q m = 1)
    (hsstart : south s = 1) (hnstart : north m = 1)
    (hgsstart : gs s * (gs s)ᴴ = 1)
    (hgsmid : gs m * (gs m)ᴴ = 1)
    (hgnmid : gn m * (gn m)ᴴ = 1) :
    gn t * p t * (gs s)ᴴ = north t * (gn m * (gs m)ᴴ) * south m := by
  have hconcat := berryMatrix_transport_concat p q a s m t hsm hmt hp hq ha
    hpstart hqstart
  have hsouth : south m = gs m * p m * (gs s)ᴴ :=
    berryMatrix_transport_gauge_change p south gs a asouth s m
      (fun u hu => hp u ((Set.Icc_subset_Icc le_rfl hmt)
        (by simpa [Set.uIcc_of_le hsm] using hu)))
      (fun u hu => hs u (by simpa [Set.uIcc_of_le hsm] using hu))
      (fun u hu => hgs u (by simpa [Set.uIcc_of_le hsm] using hu))
      (fun u hu => has u (by simpa [Set.uIcc_of_le hsm] using hu))
      hpstart hsstart hgsstart
  have hnorth : north t = gn t * q t * (gn m)ᴴ :=
    berryMatrix_transport_gauge_change q north gn a anorth m t
      (fun u hu => hq u (by simpa [Set.uIcc_of_le hmt] using hu))
      (fun u hu => hn u (by simpa [Set.uIcc_of_le hmt] using hu))
      (fun u hu => hgn u (by simpa [Set.uIcc_of_le hmt] using hu))
      (fun u hu => han u (by simpa [Set.uIcc_of_le hmt] using hu))
      hqstart hnstart hgnmid
  have hgsunit : (gs m)ᴴ * gs m = 1 := mul_eq_one_comm.mp hgsmid
  have hgnunit : (gn m)ᴴ * gn m = 1 := mul_eq_one_comm.mp hgnmid
  rw [hconcat, hnorth, hsouth]
  simp only [mul_assoc]
  rw [← mul_assoc (gn m)ᴴ (gn m), hgnunit, one_mul,
    ← mul_assoc (gs m)ᴴ (gs m), hgsunit, one_mul]

/-- Matrix form of the based lune derivative and endpoint identity. -/
theorem berryMatrix_lune_derivative_and_endpoint {n : ℕ}
    (p q av : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ) (φ : ℝ)
    (hreference : p 0 1 * (p 0 1)ᴴ = 1)
    (hderiv : HasDerivAt (fun s => p s 1) (q φ 1) φ)
    (hstart : ∀ s, p s (-1) = 1)
    (hstartDeriv : HasDerivAt (fun s => p s (-1)) (q φ (-1)) φ)
    (hpoles : av φ (-1) = 0 ∧ av φ 1 = 0) :
    HasDerivAt (fun s => (p 0 1)ᴴ * p s 1) ((p 0 1)ᴴ * q φ 1) φ ∧
      ((p 0 1)ᴴ * p φ 1)ᴴ * ((p 0 1)ᴴ * q φ 1) =
        ((p φ 1)ᴴ * av φ 1 * p φ 1 + (p φ 1)ᴴ * q φ 1) -
        ((p φ (-1))ᴴ * av φ (-1) * p φ (-1) + (p φ (-1))ᴴ * q φ (-1)) := by
  exact berryLocal_lune_derivative_and_endpoint p q av φ
    hreference hderiv hstart hstartDeriv hpoles

/-- The local transport equations and endpoint relation imply the curvature
variation formula and unitary transport along a meridian. -/
theorem berryMatrix_local_connection_variation {n : ℕ}
    (p q au av duAv dvAu : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (velocity : Matrix (Fin n) (Fin n) ℂ)
    (hf : Continuous (fun u => (p u)ᴴ *
      (duAv u - dvAu u + au u * av u - av u * au u) * p u))
    (hp : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt p (-(au u * p u)) u)
    (hskew : ∀ u ∈ Set.Icc (-1 : ℝ) 1, (au u)ᴴ = -au u)
    (hq : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt q (-(dvAu u * p u) - au u * q u) u)
    (hb : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt av (duAv u) u)
    (hstart : p (-1) = 1)
    (hend : velocity = ((p 1)ᴴ * av 1 * p 1 + (p 1)ᴴ * q 1) -
        ((p (-1))ᴴ * av (-1) * p (-1) + (p (-1))ᴴ * q (-1))) :
    velocity = ∫ u in (-1 : ℝ)..1,
        (p u)ᴴ * (duAv u - dvAu u + au u * av u - av u * au u) * p u ∧
      ∀ u ∈ Set.Icc (-1 : ℝ) 1, p u * (p u)ᴴ = 1 := by
  constructor
  · rw [hend]
    symm
    apply berryLocal_holonomy_variation_integral (fun u => (p u)ᴴ) p q au av duAv dvAu
    · intro u hu
      have hu' : u ∈ Set.Icc (-1 : ℝ) 1 := by
        simpa [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] using hu
      exact berryMatrix_adjoint_transport_deriv p au u (hp u hu') (hskew u hu')
    · intro u hu
      apply hp u
      simpa [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] using hu
    · intro u hu
      apply hq u
      simpa [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] using hu
    · intro u hu
      apply hb u
      simpa [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] using hu
    · exact hf.intervalIntegrable _ _
  · exact berryMatrix_transport_unitary p au hp hskew hstart

/-- The based lune holonomy derivative satisfies the curvature variation
formula when the pole terms vanish and the local transport equations hold. -/
theorem berryMatrix_lune_local_connection_variation {n : ℕ}
    (p q au av duAv dvAu : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ) (φ : ℝ)
    (hf : Continuous (fun u => (p φ u)ᴴ *
      (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u) * p φ u))
    (hp0 : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt (p 0) (-(au 0 u * p 0 u)) u)
    (hskew0 : ∀ u ∈ Set.Icc (-1 : ℝ) 1, (au 0 u)ᴴ = -au 0 u)
    (hp : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ u ∈ Set.Icc (-1 : ℝ) 1, (au φ u)ᴴ = -au φ u)
    (hq : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (q φ) (-(dvAu φ u * p φ u) - au φ u * q φ u) u)
    (hb : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt (av φ) (duAv φ u) u)
    (hstart : ∀ s, p s (-1) = 1)
    (hderiv : HasDerivAt (fun s => p s 1) (q φ 1) φ)
    (hstartDeriv : HasDerivAt (fun s => p s (-1)) (q φ (-1)) φ)
    (hpoles : av φ (-1) = 0 ∧ av φ 1 = 0) :
    HasDerivAt (fun s => (p 0 1)ᴴ * p s 1) ((p 0 1)ᴴ * q φ 1) φ ∧
      ((p 0 1)ᴴ * p φ 1)ᴴ * ((p 0 1)ᴴ * q φ 1) =
        ∫ u in (-1 : ℝ)..1,
          (p φ u)ᴴ * (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u) *
            p φ u ∧
      ∀ u ∈ Set.Icc (-1 : ℝ) 1, p φ u * (p φ u)ᴴ = 1 := by
  have href : p 0 1 * (p 0 1)ᴴ = 1 :=
    berryMatrix_transport_unitary (p 0) (au 0) hp0 hskew0 (hstart 0) 1 (by norm_num)
  have h := berryMatrix_lune_derivative_and_endpoint p q av φ href hderiv
    hstart hstartDeriv hpoles
  have hv := berryMatrix_local_connection_variation (p φ) (q φ) (au φ) (av φ)
    (duAv φ) (dvAu φ) (((p 0 1)ᴴ * p φ 1)ᴴ * ((p 0 1)ᴴ * q φ 1))
    hf hp hskew hq hb (hstart φ) h.2
  exact ⟨h.1, hv.1, hv.2⟩

/-- Matrix curvature-to-length estimate from local transport differential
equations and an explicit endpoint velocity relation. -/
theorem berryMatrix_local_connection_length_bound {n : ℕ}
    (p q au av duAv dvAu : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    (velocity : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hf : ∀ φ, Continuous (fun u => (p φ u)ᴴ *
      (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u) * p φ u))
    (hv : Continuous velocity)
    (houter : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1,
        ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi))
    (hp : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      (au φ u)ᴴ = -au φ u)
    (hq : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (q φ) (-(dvAu φ u * p φ u) - au φ u * q φ u) u)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (av φ) (duAv φ u) u)
    (hstart : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), p φ (-1) = 1)
    (hend : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), velocity φ =
      ((p φ 1)ᴴ * av φ 1 * p φ 1 + (p φ 1)ᴴ * q φ 1) -
        ((p φ (-1))ᴴ * av φ (-1) * p φ (-1) + (p φ (-1))ᴴ * q φ (-1))) :
    (∫ φ in (0 : ℝ)..(2 * Real.pi), ‖velocity φ‖) ^ 2 ≤
      4 * Real.pi * ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ∫ u in (-1 : ℝ)..1,
          ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2 := by
  apply berryMatrix_holonomy_length_bound
    (fun φ u => duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)
    p velocity hf hv houter
  · intro φ hφ
    exact (berryMatrix_local_connection_variation (p φ) (q φ) (au φ) (av φ)
      (duAv φ) (dvAu φ) (velocity φ) (hf φ) (hp φ hφ) (hskew φ hφ)
      (hq φ hφ) (hb φ hφ) (hstart φ hφ) (hend φ hφ)).1
  · intro φ hφ u hu
    exact berryMatrix_transport_unitary (p φ) (au φ) (hp φ hφ) (hskew φ hφ)
      (hstart φ hφ) u hu

end

end CHO
