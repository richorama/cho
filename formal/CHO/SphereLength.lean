module

public import CHO.BerryHolonomyVariation
public import CHO.UnitaryLoop
public import Mathlib.Analysis.Calculus.ParametricIntervalIntegral
public import Mathlib.Analysis.InnerProductSpace.Calculus
public import Mathlib.Analysis.InnerProductSpace.Trace
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.InverseDeriv
public import Mathlib.MeasureTheory.Integral.IntervalIntegral.DistLEIntegral

@[expose] public section

noncomputable section
open scoped Interval InnerProductSpace
namespace CHO

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- The component of a tangent vector in a fixed direction is bounded by the
component of that direction tangent to the sphere. -/
theorem sphere_tangent_inner_sq_le (v x w : V) (hv : ‖v‖ = 1) (hx : ‖x‖ = 1)
    (hw : ⟪x, w⟫_ℝ = 0) :
    ⟪v, w⟫_ℝ ^ 2 ≤ (1 - ⟪v, x⟫_ℝ ^ 2) * ‖w‖ ^ 2 := by
  let z := v - ⟪v, x⟫_ℝ • x
  have hz : ⟪z, w⟫_ℝ = ⟪v, w⟫_ℝ := by
    simp [z, inner_sub_left, real_inner_smul_left, hw]
  have hnorm : ‖z‖ ^ 2 = 1 - ⟪v, x⟫_ℝ ^ 2 := by
    dsimp [z]
    rw [norm_sub_pow_two_real]
    simp [hv, hx, real_inner_smul_right, norm_smul, Real.norm_eq_abs]
    ring
  have hc := abs_real_inner_le_norm z w
  rw [hz] at hc
  have hs := sq_le_sq₀ (abs_nonneg ⟪v, w⟫_ℝ)
    (mul_nonneg (norm_nonneg z) (norm_nonneg w))
  have hs' := hs.mpr hc
  rw [sq_abs, mul_pow, hnorm] at hs'
  exact hs'

/-- Regularizing the polar angle preserves the unit speed bound. -/
theorem sphere_regularized_angle_speed (v x w : V) (hv : ‖v‖ = 1) (hx : ‖x‖ = 1)
    (hw : ⟪x, w⟫_ℝ = 0) (c : ℝ) (hc0 : 0 ≤ c) (hc1 : c < 1) :
    ‖(-(1 / Real.sqrt (1 - (c * ⟪v, x⟫_ℝ) ^ 2))) *
      (c * ⟪v, w⟫_ℝ)‖ ≤ ‖w‖ := by
  have hp : |⟪v, x⟫_ℝ| ≤ 1 := by
    simpa [hv, hx] using abs_real_inner_le_norm v x
  have hc2 : c ^ 2 ≤ 1 := by nlinarith
  have hp2 : ⟪v, x⟫_ℝ ^ 2 ≤ 1 := by
    nlinarith [abs_nonneg ⟪v, x⟫_ℝ, neg_abs_le ⟪v, x⟫_ℝ,
      le_abs_self ⟪v, x⟫_ℝ]
  have hcp : (c * ⟪v, x⟫_ℝ) ^ 2 < 1 := by
    have h := mul_le_mul_of_nonneg_left hp2 (sq_nonneg c)
    nlinarith [sq_nonneg (c * ⟪v, x⟫_ℝ)]
  have hden : 0 < Real.sqrt (1 - (c * ⟪v, x⟫_ℝ) ^ 2) :=
    Real.sqrt_pos.2 (by linarith)
  have hden2 : (Real.sqrt (1 - (c * ⟪v, x⟫_ℝ) ^ 2)) ^ 2 =
      1 - (c * ⟪v, x⟫_ℝ) ^ 2 := Real.sq_sqrt (by linarith)
  have hproj := sphere_tangent_inner_sq_le v x w hv hx hw
  have hs : (c * ⟪v, w⟫_ℝ) ^ 2 ≤
      (1 - (c * ⟪v, x⟫_ℝ) ^ 2) * ‖w‖ ^ 2 := by
    have h := mul_le_mul_of_nonneg_left hproj (sq_nonneg c)
    have h' := mul_nonneg (sub_nonneg.mpr hc2) (sq_nonneg ‖w‖)
    nlinarith
  have hn : |c * ⟪v, w⟫_ℝ| ≤
      Real.sqrt (1 - (c * ⟪v, x⟫_ℝ) ^ 2) * ‖w‖ := by
    apply (sq_le_sq₀ (abs_nonneg _) (mul_nonneg hden.le (norm_nonneg w))).mp
    calc
      |c * ⟪v, w⟫_ℝ| ^ 2 = (c * ⟪v, w⟫_ℝ) ^ 2 := sq_abs _
      _ ≤ (1 - (c * ⟪v, x⟫_ℝ) ^ 2) * ‖w‖ ^ 2 := hs
      _ = (Real.sqrt (1 - (c * ⟪v, x⟫_ℝ) ^ 2) * ‖w‖) ^ 2 := by
        conv_rhs => rw [mul_pow, hden2]
  rw [Real.norm_eq_abs, abs_mul, abs_neg, abs_div, abs_one,
    abs_of_pos hden]
  rw [one_div, inv_mul_eq_div]
  exact (div_le_iff₀ hden).2 (by simpa [mul_comm] using hn)

/-- A regularized polar angle can change by at most the length of a sphere path. -/
theorem sphere_regularized_angle_displacement
    (x dx : ℝ → V) (v : V) {a b c : ℝ}
    (hab : a ≤ b) (hv : ‖v‖ = 1) (hc0 : 0 ≤ c) (hc1 : c < 1)
    (hx : ContinuousOn x (Set.Icc a b))
    (hunit : ∀ t ∈ Set.Icc a b, ‖x t‖ = 1)
    (hderiv : ∀ t ∈ Set.Ioo a b, HasDerivAt x (dx t) t)
    (horth : ∀ t ∈ Set.Ioo a b, ⟪x t, dx t⟫_ℝ = 0)
    (hint : IntervalIntegrable (fun t => ‖dx t‖) MeasureTheory.volume a b) :
    ‖Real.arccos (c * ⟪v, x b⟫_ℝ) -
      Real.arccos (c * ⟪v, x a⟫_ℝ)‖ ≤ ∫ t in a..b, ‖dx t‖ := by
  let f : ℝ → ℝ := fun t => Real.arccos (c * ⟪v, x t⟫_ℝ)
  have hd (t : ℝ) (ht : t ∈ Set.Ioo a b) :
      HasDerivAt f (-(1 / Real.sqrt (1 - (c * ⟪v, x t⟫_ℝ) ^ 2)) *
        (c * ⟪v, dx t⟫_ℝ)) t := by
    have ht' : t ∈ Set.Icc a b := ⟨ht.1.le, ht.2.le⟩
    have hp : |⟪v, x t⟫_ℝ| ≤ 1 := by
      simpa [hv, hunit t ht'] using abs_real_inner_le_norm v (x t)
    have hc : |c * ⟪v, x t⟫_ℝ| < 1 := by
      rw [abs_mul, abs_of_nonneg hc0]
      nlinarith
    have hne1 : c * ⟪v, x t⟫_ℝ ≠ 1 := by
      intro h
      rw [h] at hc
      norm_num at hc
    have hne2 : c * ⟪v, x t⟫_ℝ ≠ -1 := by
      intro h
      rw [h] at hc
      norm_num at hc
    have hi : HasDerivAt (fun s => c * ⟪v, x s⟫_ℝ) (c * ⟪v, dx t⟫_ℝ) t := by
      simpa using ((hasDerivAt_const t v).inner ℝ (hderiv t ht)).const_mul c
    have hcomp : HasDerivAt (fun s => Real.arccos (c * ⟪v, x s⟫_ℝ))
        (-(1 / Real.sqrt (1 - (c * ⟪v, x t⟫_ℝ) ^ 2)) *
          (c * ⟪v, dx t⟫_ℝ)) t :=
      HasDerivAt.comp t (h := fun s => c * ⟪v, x s⟫_ℝ) (h₂ := Real.arccos)
        (Real.hasDerivAt_arccos hne2 hne1) hi
    exact hcomp
  have hfcont : ContinuousOn f (Set.Icc a b) := by
    exact Real.continuous_arccos.comp_continuousOn
      (continuousOn_const.mul (continuousOn_const.inner hx))
  have hfdiff : DifferentiableOn ℝ f (Set.Ioo a b) :=
    fun t ht => (hd t ht).differentiableAt.differentiableWithinAt
  have hbound : ∀ᵐ t, t ∈ Set.Ioo a b → ‖deriv f t‖ ≤ ‖dx t‖ := by
    filter_upwards with t ht
    rw [(hd t ht).deriv]
    exact sphere_regularized_angle_speed v (x t) (dx t) hv
      (hunit t ⟨ht.1.le, ht.2.le⟩) (horth t ht) c hc0 hc1
  exact norm_sub_le_integral_of_norm_deriv_le_of_le hab hfcont hfdiff hbound hint

/-- The derivative of a unit-sphere path is tangent to the sphere. -/
theorem sphere_path_derivative_orthogonal
    (x dx : ℝ → V) {a b t : ℝ}
    (hunit : ∀ s ∈ Set.Icc a b, ‖x s‖ = 1)
    (ht : t ∈ Set.Ioo a b) (hd : HasDerivAt x (dx t) t) :
    ⟪x t, dx t⟫_ℝ = 0 := by
  have heq : (fun s => ⟪x s, x s⟫_ℝ) =ᶠ[nhds t] (fun _ => (1 : ℝ)) := by
    filter_upwards [isOpen_Ioo.mem_nhds ht] with s hs
    rw [real_inner_self_eq_norm_sq, hunit s ⟨hs.1.le, hs.2.le⟩]
    norm_num
  have hzero : HasDerivAt (fun s => ⟪x s, x s⟫_ℝ) 0 t :=
    (hasDerivAt_const t (1 : ℝ)).congr_of_eventuallyEq heq
  have h := (hd.inner ℝ hd).unique hzero
  rw [real_inner_comm (x t) (dx t)] at h
  linarith

/-- Polar angle displacement on a unit sphere is at most path length. -/
theorem sphere_angle_displacement_le_length
    (x dx : ℝ → V) (v : V) {a b : ℝ}
    (hab : a ≤ b) (hv : ‖v‖ = 1)
    (hx : ContinuousOn x (Set.Icc a b))
    (hunit : ∀ t ∈ Set.Icc a b, ‖x t‖ = 1)
    (hderiv : ∀ t ∈ Set.Ioo a b, HasDerivAt x (dx t) t)
    (hint : IntervalIntegrable (fun t => ‖dx t‖) MeasureTheory.volume a b) :
    ‖Real.arccos ⟪v, x b⟫_ℝ - Real.arccos ⟪v, x a⟫_ℝ‖ ≤
      ∫ t in a..b, ‖dx t‖ := by
  let c : ℕ → ℝ := fun n => 1 - 1 / ((n : ℝ) + 1)
  have hc0 (n : ℕ) : 0 ≤ c n := by
    dsimp [c]
    have hden : 0 < (n : ℝ) + 1 := by positivity
    have hn : (0 : ℝ) ≤ n := Nat.cast_nonneg n
    have hle : 1 / ((n : ℝ) + 1) ≤ 1 := (div_le_one₀ hden).2 (by linarith)
    linarith
  have hc1 (n : ℕ) : c n < 1 := by
    dsimp [c]
    have : 0 < 1 / ((n : ℝ) + 1) := by positivity
    linarith
  have hct : Filter.Tendsto c Filter.atTop (nhds 1) := by
    simpa [c] using
      (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)).const_sub 1
  have hlim : Filter.Tendsto
      (fun n => ‖Real.arccos (c n * ⟪v, x b⟫_ℝ) -
        Real.arccos (c n * ⟪v, x a⟫_ℝ)‖)
      Filter.atTop (nhds ‖Real.arccos ⟪v, x b⟫_ℝ -
        Real.arccos ⟪v, x a⟫_ℝ‖) := by
    have hb : Filter.Tendsto (fun n => c n * ⟪v, x b⟫_ℝ)
        Filter.atTop (nhds ⟪v, x b⟫_ℝ) := by
      simpa using hct.mul_const ⟪v, x b⟫_ℝ
    have ha : Filter.Tendsto (fun n => c n * ⟪v, x a⟫_ℝ)
        Filter.atTop (nhds ⟪v, x a⟫_ℝ) := by
      simpa using hct.mul_const ⟪v, x a⟫_ℝ
    have h₁ := (Real.continuous_arccos.tendsto ⟪v, x b⟫_ℝ).comp hb
    have h₂ := (Real.continuous_arccos.tendsto ⟪v, x a⟫_ℝ).comp ha
    exact (h₁.sub h₂).norm
  apply le_of_tendsto' hlim
  intro n
  exact sphere_regularized_angle_displacement x dx v hab hv (hc0 n) (hc1 n)
    hx hunit hderiv (fun t ht => sphere_path_derivative_orthogonal x dx hunit ht
      (hderiv t ht)) hint

/-- Any continuously differentiable unit-sphere path to its antipode has length at least π. -/
theorem sphere_antipodal_path_length
    (x dx : ℝ → V) {a b : ℝ} (hab : a ≤ b)
    (hx : ContinuousOn x (Set.Icc a b))
    (hunit : ∀ t ∈ Set.Icc a b, ‖x t‖ = 1)
    (hderiv : ∀ t ∈ Set.Ioo a b, HasDerivAt x (dx t) t)
    (hint : IntervalIntegrable (fun t => ‖dx t‖) MeasureTheory.volume a b)
    (hend : x b = -x a) :
    Real.pi ≤ ∫ t in a..b, ‖dx t‖ := by
  have ha : ‖x a‖ = 1 := hunit a ⟨le_rfl, hab⟩
  have h := sphere_angle_displacement_le_length x dx (x a) hab ha hx hunit hderiv hint
  simpa [hend, real_inner_self_eq_norm_sq, ha, Real.arccos_neg_one,
    Real.arccos_one, Real.norm_eq_abs, abs_of_pos Real.pi_pos] using h

/-- A unit-sphere loop that reaches an antipode has length at least `2π`. -/
theorem sphere_antipodal_loop_length
    (x dx : ℝ → V) {a b t : ℝ} (hat : a ≤ t) (htb : t ≤ b)
    (hx : ContinuousOn x (Set.Icc a b))
    (hunit : ∀ s ∈ Set.Icc a b, ‖x s‖ = 1)
    (hderiv : ∀ s ∈ Set.Ioo a b, HasDerivAt x (dx s) s)
    (hint : IntervalIntegrable (fun s => ‖dx s‖) MeasureTheory.volume a b)
    (hcut : x t = -x a) (hloop : x b = x a) :
    2 * Real.pi ≤ ∫ s in a..b, ‖dx s‖ := by
  have hleft : Set.Icc a t ⊆ Set.Icc a b := Set.Icc_subset_Icc le_rfl htb
  have hright : Set.Icc t b ⊆ Set.Icc a b := Set.Icc_subset_Icc hat le_rfl
  have hi₁ : IntervalIntegrable (fun s => ‖dx s‖) MeasureTheory.volume a t :=
    hint.mono_set (by simpa [Set.uIcc_of_le hat, Set.uIcc_of_le (hat.trans htb)] using hleft)
  have hi₂ : IntervalIntegrable (fun s => ‖dx s‖) MeasureTheory.volume t b :=
    hint.mono_set (by simpa [Set.uIcc_of_le htb, Set.uIcc_of_le (hat.trans htb)] using hright)
  have h₁ := sphere_antipodal_path_length x dx hat (hx.mono hleft)
    (fun s hs => hunit s (hleft hs))
    (fun s hs => hderiv s ⟨hs.1, hs.2.trans_le htb⟩) hi₁ hcut
  have hend : x b = -x t := by rw [hloop, hcut, neg_neg]
  have h₂ := sphere_antipodal_path_length x dx htb (hx.mono hright)
    (fun s hs => hunit s (hright hs))
    (fun s hs => hderiv s ⟨hat.trans_lt hs.1, hs.2⟩) hi₂ hend
  have hsum := intervalIntegral.integral_add_adjacent_intervals hi₁ hi₂
  linarith

/-- Splitting an antipode-reaching loop at a prescribed polar angle forces
each half to traverse that angle, and one half to traverse `2π - θ`. -/
theorem sphere_antipodal_loop_split_lengths
    (x dx : ℝ → V) (v : V) {a b m t θ : ℝ}
    (ham : a ≤ m) (hmb : m ≤ b) (hat : a ≤ t) (htb : t ≤ b)
    (hv : ‖v‖ = 1) (hθ0 : 0 ≤ θ) (hθπ : θ ≤ Real.pi)
    (hx : ContinuousOn x (Set.Icc a b))
    (hunit : ∀ s ∈ Set.Icc a b, ‖x s‖ = 1)
    (hderiv : ∀ s ∈ Set.Ioo a b, HasDerivAt x (dx s) s)
    (hint : IntervalIntegrable (fun s => ‖dx s‖) MeasureTheory.volume a b)
    (hstart : x a = v) (hend : x b = v) (hcut : x t = -v)
    (hmid : Real.arccos ⟪v, x m⟫_ℝ = θ) :
    θ ≤ (∫ s in a..m, ‖dx s‖) ∧ θ ≤ (∫ s in m..b, ‖dx s‖) ∧
      (2 * Real.pi - θ ≤ (∫ s in a..m, ‖dx s‖) ∨
        2 * Real.pi - θ ≤ (∫ s in m..b, ‖dx s‖)) := by
  let angle : ℝ → ℝ := fun s => Real.arccos ⟪v, x s⟫_ℝ
  have ha : angle a = 0 := by
    simp [angle, hstart, hv, Real.arccos_one]
  have hb : angle b = 0 := by
    simp [angle, hend, hv, Real.arccos_one]
  have ht : angle t = Real.pi := by
    simp [angle, hcut, hv, Real.arccos_neg_one]
  have hm : angle m = θ := hmid
  have hseg (c d : ℝ) (hac : a ≤ c) (hcd : c ≤ d) (hdb : d ≤ b) :
      ‖angle d - angle c‖ ≤ ∫ s in c..d, ‖dx s‖ := by
    have hsub : Set.Icc c d ⊆ Set.Icc a b := Set.Icc_subset_Icc hac hdb
    have hi : IntervalIntegrable (fun s => ‖dx s‖) MeasureTheory.volume c d :=
      hint.mono_set (by
        simpa [Set.uIcc_of_le hcd, Set.uIcc_of_le (ham.trans hmb)] using hsub)
    exact sphere_angle_displacement_le_length x dx v hcd hv (hx.mono hsub)
      (fun s hs => hunit s (hsub hs))
      (fun s hs => hderiv s ⟨hac.trans_lt hs.1, hs.2.trans_le hdb⟩) hi
  have hleft : θ ≤ ∫ s in a..m, ‖dx s‖ := by
    have h := hseg a m le_rfl ham hmb
    simpa [hm, ha, Real.norm_eq_abs, abs_of_nonneg hθ0] using h
  have hright : θ ≤ ∫ s in m..b, ‖dx s‖ := by
    have h := hseg m b ham hmb le_rfl
    simpa [hb, hm, Real.norm_eq_abs, abs_of_nonneg hθ0] using h
  refine ⟨hleft, hright, ?_⟩
  by_cases htm : t ≤ m
  · left
    have h₁ := hseg a t le_rfl hat htb
    have h₂ := hseg t m hat htm hmb
    rw [ht, ha, sub_zero, Real.norm_eq_abs, abs_of_pos Real.pi_pos] at h₁
    rw [hm, ht, Real.norm_eq_abs, abs_of_nonpos (sub_nonpos.mpr hθπ)] at h₂
    have hi₁ : IntervalIntegrable (fun s => ‖dx s‖) MeasureTheory.volume a t :=
      hint.mono_set (by
        have hsub : Set.Icc a t ⊆ Set.Icc a b := Set.Icc_subset_Icc le_rfl htb
        simpa [Set.uIcc_of_le hat, Set.uIcc_of_le (ham.trans hmb)] using
          hsub)
    have hi₂ : IntervalIntegrable (fun s => ‖dx s‖) MeasureTheory.volume t m :=
      hint.mono_set (by
        have hsub : Set.Icc t m ⊆ Set.Icc a b := Set.Icc_subset_Icc hat hmb
        simpa [Set.uIcc_of_le htm, Set.uIcc_of_le (ham.trans hmb)] using
          hsub)
    have hsum := intervalIntegral.integral_add_adjacent_intervals hi₁ hi₂
    linarith
  · right
    have hmt : m ≤ t := le_of_not_ge htm
    have h₁ := hseg m t ham hmt htb
    have h₂ := hseg t b hat htb le_rfl
    rw [ht, hm, Real.norm_eq_abs, abs_of_nonneg (sub_nonneg.mpr hθπ)] at h₁
    rw [hb, ht, zero_sub, Real.norm_eq_abs, abs_neg, abs_of_pos Real.pi_pos] at h₂
    have hi₁ : IntervalIntegrable (fun s => ‖dx s‖) MeasureTheory.volume m t :=
      hint.mono_set (by
        have hsub : Set.Icc m t ⊆ Set.Icc a b := Set.Icc_subset_Icc ham htb
        simpa [Set.uIcc_of_le hmt, Set.uIcc_of_le (ham.trans hmb)] using
          hsub)
    have hi₂ : IntervalIntegrable (fun s => ‖dx s‖) MeasureTheory.volume t b :=
      hint.mono_set (by
        have hsub : Set.Icc t b ⊆ Set.Icc a b := Set.Icc_subset_Icc hat le_rfl
        simpa [Set.uIcc_of_le htb, Set.uIcc_of_le (ham.trans hmb)] using
          hsub)
    have hsum := intervalIntegral.integral_add_adjacent_intervals hi₁ hi₂
    linarith

/-- Summing the two half-loop lengths of a unitary frame, one of which reaches
an antipode, gives the central-midpoint square bound without phase branches. -/
theorem sphere_frame_split_square_bound {n : ℕ} (k : Fin n)
    (left right : Fin n → ℝ) (θ : ℝ) (hθ0 : 0 ≤ θ) (hθπ : θ ≤ Real.pi)
    (hleft : ∀ i, θ ≤ left i) (hright : ∀ i, θ ≤ right i)
    (hcut : 2 * Real.pi - θ ≤ left k ∨ 2 * Real.pi - θ ≤ right k) :
    (2 * Real.pi - θ) ^ 2 + (2 * n - 1) * θ ^ 2 ≤
      ∑ i, (left i ^ 2 + right i ^ 2) := by
  have hlarge : 0 ≤ 2 * Real.pi - θ := by linarith [Real.pi_pos]
  have hpoint (i : Fin n) :
      2 * θ ^ 2 + (if i = k then (2 * Real.pi - θ) ^ 2 - θ ^ 2 else 0) ≤
        left i ^ 2 + right i ^ 2 := by
    by_cases hi : i = k
    · subst i
      simp only [↓reduceIte]
      have hl := hleft k
      have hr := hright k
      rcases hcut with h | h
      · nlinarith [sq_nonneg (left k - (2 * Real.pi - θ)),
          sq_nonneg (right k - θ)]
      · nlinarith [sq_nonneg (left k - θ),
          sq_nonneg (right k - (2 * Real.pi - θ))]
    · simp only [hi, ↓reduceIte, add_zero]
      have hl := hleft i
      have hr := hright i
      nlinarith [sq_nonneg (left i - θ), sq_nonneg (right i - θ)]
  have hsum := Finset.sum_le_sum (s := Finset.univ) (fun i _ => hpoint i)
  simp only [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul, Finset.sum_ite_eq', Finset.mem_univ, ite_true] at hsum
  rw [Finset.sum_add_distrib]
  nlinarith

/-- If the antipodal frame member has equal half-loop lengths, the central
split bound is strict whenever the midpoint angle is less than `π`. -/
theorem sphere_frame_split_square_bound_strict {n : ℕ} (k : Fin n)
    (left right : Fin n → ℝ) (θ : ℝ) (hθ0 : 0 ≤ θ) (hθπ : θ < Real.pi)
    (hleft : ∀ i, θ ≤ left i) (hright : ∀ i, θ ≤ right i)
    (hcut : 2 * Real.pi - θ ≤ left k ∨ 2 * Real.pi - θ ≤ right k)
    (hequal : left k = right k) :
    (2 * Real.pi - θ) ^ 2 + (2 * n - 1) * θ ^ 2 <
      ∑ i, (left i ^ 2 + right i ^ 2) := by
  have hlarge : 0 ≤ 2 * Real.pi - θ := by linarith [Real.pi_pos]
  have hgap : θ ^ 2 < (2 * Real.pi - θ) ^ 2 := by
    nlinarith [mul_pos Real.pi_pos (sub_pos.mpr hθπ)]
  have hpoint (i : Fin n) :
      2 * θ ^ 2 + (if i = k then (2 * Real.pi - θ) ^ 2 - θ ^ 2 else 0) ≤
        left i ^ 2 + right i ^ 2 := by
    by_cases hi : i = k
    · subst i
      simp only [↓reduceIte]
      have hl := hleft k
      have hr := hright k
      rcases hcut with h | h <;> nlinarith [sq_nonneg (left k - right k)]
    · simp only [hi, ↓reduceIte, add_zero]
      have hl := hleft i
      have hr := hright i
      nlinarith
  have hpointk :
      2 * θ ^ 2 + ((2 * Real.pi - θ) ^ 2 - θ ^ 2) <
        left k ^ 2 + right k ^ 2 := by
    rcases hcut with h | h <;> nlinarith
  have hsum : (∑ i, (2 * θ ^ 2 +
      (if i = k then (2 * Real.pi - θ) ^ 2 - θ ^ 2 else 0))) <
        ∑ i, (left i ^ 2 + right i ^ 2) := by
    apply Finset.sum_lt_sum
    · intro i _
      exact hpoint i
    · exact ⟨k, Finset.mem_univ _, by simpa using hpointk⟩
  simp only [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ,
    Fintype.card_fin, nsmul_eq_mul, Finset.sum_ite_eq', Finset.mem_univ, ite_true] at hsum
  rw [Finset.sum_add_distrib]
  nlinarith

/-- A central midpoint bounds every frame member's half-loop lengths, and an
antipodal member has at least one long half. -/
theorem sphere_frame_central_loop_split_data {n : ℕ} (k : Fin n)
    (x dx : Fin n → ℝ → V) (v : Fin n → V) {a b m t θ : ℝ}
    (ham : a ≤ m) (hmb : m ≤ b) (hat : a ≤ t) (htb : t ≤ b)
    (hθ0 : 0 ≤ θ) (hθπ : θ ≤ Real.pi)
    (hv : ∀ i, ‖v i‖ = 1)
    (hx : ∀ i, ContinuousOn (x i) (Set.Icc a b))
    (hunit : ∀ i s, s ∈ Set.Icc a b → ‖x i s‖ = 1)
    (hderiv : ∀ i s, s ∈ Set.Ioo a b → HasDerivAt (x i) (dx i s) s)
    (hint : ∀ i, IntervalIntegrable (fun s => ‖dx i s‖) MeasureTheory.volume a b)
    (hstart : ∀ i, x i a = v i) (hend : ∀ i, x i b = v i)
    (hmid : ∀ i, Real.arccos ⟪v i, x i m⟫_ℝ = θ) (hcut : x k t = -v k) :
    (∀ i, θ ≤ ∫ s in a..m, ‖dx i s‖) ∧
      (∀ i, θ ≤ ∫ s in m..b, ‖dx i s‖) ∧
      (2 * Real.pi - θ ≤ ∫ s in a..m, ‖dx k s‖ ∨
        2 * Real.pi - θ ≤ ∫ s in m..b, ‖dx k s‖) := by
  have hleftsub : Set.Icc a m ⊆ Set.Icc a b := Set.Icc_subset_Icc le_rfl hmb
  have hrightsub : Set.Icc m b ⊆ Set.Icc a b := Set.Icc_subset_Icc ham le_rfl
  have hleft (i : Fin n) : θ ≤ ∫ s in a..m, ‖dx i s‖ := by
    have hi : IntervalIntegrable (fun s => ‖dx i s‖) MeasureTheory.volume a m :=
      (hint i).mono_set (by
        simpa [Set.uIcc_of_le ham, Set.uIcc_of_le (ham.trans hmb)] using hleftsub)
    have h := sphere_angle_displacement_le_length (x i) (dx i) (v i) ham (hv i)
      ((hx i).mono hleftsub) (fun s hs => hunit i s (hleftsub hs))
      (fun s hs => hderiv i s ⟨hs.1, hs.2.trans_le hmb⟩) hi
    have ha : Real.arccos ⟪v i, x i a⟫_ℝ = 0 := by
      simp [hstart i, hv i, Real.arccos_one]
    simpa [hmid i, ha, Real.norm_eq_abs, abs_of_nonneg hθ0] using h
  have hright (i : Fin n) : θ ≤ ∫ s in m..b, ‖dx i s‖ := by
    have hi : IntervalIntegrable (fun s => ‖dx i s‖) MeasureTheory.volume m b :=
      (hint i).mono_set (by
        simpa [Set.uIcc_of_le hmb, Set.uIcc_of_le (ham.trans hmb)] using hrightsub)
    have h := sphere_angle_displacement_le_length (x i) (dx i) (v i) hmb (hv i)
      ((hx i).mono hrightsub) (fun s hs => hunit i s (hrightsub hs))
      (fun s hs => hderiv i s ⟨ham.trans_lt hs.1, hs.2⟩) hi
    have hb : Real.arccos ⟪v i, x i b⟫_ℝ = 0 := by
      simp [hend i, hv i, Real.arccos_one]
    simpa [hmid i, hb, Real.norm_eq_abs, abs_of_nonneg hθ0] using h
  have hk := sphere_antipodal_loop_split_lengths (x k) (dx k) (v k)
    ham hmb hat htb (hv k) hθ0 hθπ (hx k) (hunit k) (hderiv k) (hint k)
    (hstart k) (hend k) hcut (hmid k)
  exact ⟨hleft, hright, hk.2.2⟩

/-- A frame of unit-sphere loops with the same midpoint angle and one
antipodal member satisfies the sharp two-half squared-length bound. -/
theorem sphere_frame_central_loop_split_bound {n : ℕ} (k : Fin n)
    (x dx : Fin n → ℝ → V) (v : Fin n → V) {a b m t θ : ℝ}
    (ham : a ≤ m) (hmb : m ≤ b) (hat : a ≤ t) (htb : t ≤ b)
    (hθ0 : 0 ≤ θ) (hθπ : θ ≤ Real.pi)
    (hv : ∀ i, ‖v i‖ = 1)
    (hx : ∀ i, ContinuousOn (x i) (Set.Icc a b))
    (hunit : ∀ i s, s ∈ Set.Icc a b → ‖x i s‖ = 1)
    (hderiv : ∀ i s, s ∈ Set.Ioo a b → HasDerivAt (x i) (dx i s) s)
    (hint : ∀ i, IntervalIntegrable (fun s => ‖dx i s‖) MeasureTheory.volume a b)
    (hstart : ∀ i, x i a = v i) (hend : ∀ i, x i b = v i)
    (hmid : ∀ i, Real.arccos ⟪v i, x i m⟫_ℝ = θ) (hcut : x k t = -v k) :
    (2 * Real.pi - θ) ^ 2 + (2 * n - 1) * θ ^ 2 ≤
      ∑ i, ((∫ s in a..m, ‖dx i s‖) ^ 2 + (∫ s in m..b, ‖dx i s‖) ^ 2) := by
  obtain ⟨hl, hr, hc⟩ := sphere_frame_central_loop_split_data k x dx v
    ham hmb hat htb hθ0 hθπ hv hx hunit hderiv hint hstart hend hmid hcut
  exact sphere_frame_split_square_bound k _ _ θ hθ0 hθπ hl hr hc

omit [InnerProductSpace ℝ V] in
/-- Cauchy–Schwarz bounds the sum of squared frame-path lengths by a
pointwise bound on their total squared speed. -/
theorem sphere_frame_segment_energy_bound {n : ℕ}
    (dx : Fin n → ℝ → V) (energy : ℝ → ℝ) {a b : ℝ} (hab : a < b)
    (hdx : ∀ i, Continuous (dx i))
    (henergy : IntervalIntegrable energy MeasureTheory.volume a b)
    (hspeed : ∀ s ∈ Set.Icc a b, (∑ i, ‖dx i s‖ ^ 2) ≤ 2 * energy s) :
    (∑ i, (∫ s in a..b, ‖dx i s‖) ^ 2) ≤
      2 * (b - a) * ∫ s in a..b, energy s := by
  have hpoint (i : Fin n) :
      (∫ s in a..b, ‖dx i s‖) ^ 2 ≤
        (b - a) * ∫ s in a..b, ‖dx i s‖ ^ 2 :=
    berryIntegral_square_le_interval (fun s => ‖dx i s‖) (hdx i).norm hab
  have hsum := Finset.sum_le_sum (s := Finset.univ) (fun i _ => hpoint i)
  rw [← Finset.mul_sum] at hsum
  have hcont : Continuous (fun s => ∑ i, ‖dx i s‖ ^ 2) :=
    continuous_finsetSum _ (fun i _ => (hdx i).norm.pow 2)
  have hi := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume) hab.le
    (hcont.intervalIntegrable _ _) (henergy.const_mul 2) hspeed
  rw [intervalIntegral.integral_const_mul] at hi
  have hswap : (∫ s in a..b, ∑ i, ‖dx i s‖ ^ 2) =
      ∑ i, ∫ s in a..b, ‖dx i s‖ ^ 2 := by
    exact intervalIntegral.integral_finsetSum
      (fun i _ => ((hdx i).norm.pow 2).intervalIntegrable _ _)
  rw [← hswap] at hsum
  nlinarith [mul_le_mul_of_nonneg_left hi (sub_nonneg.mpr hab.le)]

omit [InnerProductSpace ℝ V] in
/-- A nonconstant frame speed on one segment makes its energy bound strict. -/
theorem sphere_frame_segment_energy_strict {n : ℕ} (k : Fin n)
    (dx : Fin n → ℝ → V) (energy : ℝ → ℝ) {a b c : ℝ} (hab : a < b)
    (hdx : ∀ i, Continuous (dx i))
    (henergy : IntervalIntegrable energy MeasureTheory.volume a b)
    (hspeed : ∀ s ∈ Set.Icc a b, (∑ i, ‖dx i s‖ ^ 2) ≤ 2 * energy s)
    (hc : c ∈ Set.Icc a b)
    (hne : ‖dx k c‖ ≠ (∫ s in a..b, ‖dx k s‖) / (b - a)) :
    (∑ i, (∫ s in a..b, ‖dx i s‖) ^ 2) <
      2 * (b - a) * ∫ s in a..b, energy s := by
  have hpoint (i : Fin n) :
      (∫ s in a..b, ‖dx i s‖) ^ 2 ≤
        (b - a) * ∫ s in a..b, ‖dx i s‖ ^ 2 :=
    berryIntegral_square_le_interval (fun s => ‖dx i s‖) (hdx i).norm hab
  have hpointk := berryIntegral_square_lt_interval
    (fun s => ‖dx k s‖) (hdx k).norm hab hc hne
  have hsum : (∑ i, (∫ s in a..b, ‖dx i s‖) ^ 2) <
      ∑ i, (b - a) * ∫ s in a..b, ‖dx i s‖ ^ 2 := by
    apply Finset.sum_lt_sum
    · intro i _
      exact hpoint i
    · exact ⟨k, Finset.mem_univ _, hpointk⟩
  rw [← Finset.mul_sum] at hsum
  have hcont : Continuous (fun s => ∑ i, ‖dx i s‖ ^ 2) :=
    continuous_finsetSum _ (fun i _ => (hdx i).norm.pow 2)
  have hi := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume) hab.le
    (hcont.intervalIntegrable _ _) (henergy.const_mul 2) hspeed
  rw [intervalIntegral.integral_const_mul] at hi
  have hswap : (∫ s in a..b, ∑ i, ‖dx i s‖ ^ 2) =
      ∑ i, ∫ s in a..b, ‖dx i s‖ ^ 2 := by
    exact intervalIntegral.integral_finsetSum
      (fun i _ => ((hdx i).norm.pow 2).intervalIntegrable _ _)
  rw [← hswap] at hsum
  nlinarith [mul_le_mul_of_nonneg_left hi (sub_nonneg.mpr hab.le)]

/-- The central-midpoint energy gap follows from a unitary frame, an
antipodal member, and a pointwise curvature bound on frame speeds. -/
theorem sphere_frame_central_energy_bound
    (k : Fin 432) (x dx : Fin 432 → ℝ → V) (v : Fin 432 → V)
    (t : ℝ) (ht : t ∈ Set.Icc (0 : ℝ) (2 * Real.pi))
    (hv : ∀ i, ‖v i‖ = 1)
    (hx : ∀ i, ContinuousOn (x i) (Set.Icc (0 : ℝ) (2 * Real.pi)))
    (hunit : ∀ i s, s ∈ Set.Icc (0 : ℝ) (2 * Real.pi) → ‖x i s‖ = 1)
    (hderiv : ∀ i s, s ∈ Set.Ioo (0 : ℝ) (2 * Real.pi) →
      HasDerivAt (x i) (dx i s) s)
    (hdx : ∀ i, Continuous (dx i))
    (hstart : ∀ i, x i 0 = v i) (hend : ∀ i, x i (2 * Real.pi) = v i)
    (hmid : ∀ i, Real.arccos ⟪v i, x i Real.pi⟫_ℝ = Real.pi / 432)
    (hcut : x k t = -v k)
    (energy : ℝ → ℝ)
    (henergy : IntervalIntegrable energy MeasureTheory.volume 0 (2 * Real.pi))
    (hspeed : ∀ s ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      (∑ i, ‖dx i s‖ ^ 2) ≤ 2 * energy s) :
    Real.pi + Real.pi * (431 / 432) ≤ ∫ s in (0 : ℝ)..(2 * Real.pi), energy s := by
  have hp := Real.pi_pos
  have hlsub : Set.Icc (0 : ℝ) Real.pi ⊆ Set.Icc 0 (2 * Real.pi) :=
    Set.Icc_subset_Icc le_rfl (by linarith)
  have hrsub : Set.Icc Real.pi (2 * Real.pi) ⊆ Set.Icc (0 : ℝ) (2 * Real.pi) :=
    Set.Icc_subset_Icc hp.le le_rfl
  have hi₁ : IntervalIntegrable energy MeasureTheory.volume 0 Real.pi :=
    henergy.mono_set (by
      simpa [Set.uIcc_of_le hp.le, Set.uIcc_of_le (by positivity : (0 : ℝ) ≤ 2 * Real.pi)]
        using hlsub)
  have hi₂ : IntervalIntegrable energy MeasureTheory.volume Real.pi (2 * Real.pi) :=
    henergy.mono_set (by
      simpa [Set.uIcc_of_le (by linarith : Real.pi ≤ 2 * Real.pi),
        Set.uIcc_of_le (by positivity : (0 : ℝ) ≤ 2 * Real.pi)] using hrsub)
  have hgeometry := sphere_frame_central_loop_split_bound k x dx v hp.le
    (by linarith : Real.pi ≤ 2 * Real.pi) ht.1 ht.2
    (by positivity : 0 ≤ Real.pi / 432) (by linarith : Real.pi / 432 ≤ Real.pi)
    hv hx hunit hderiv (fun i => (hdx i).norm.intervalIntegrable _ _)
    hstart hend hmid hcut
  have hconstant : (2 * Real.pi - Real.pi / 432) ^ 2 +
      (2 * ((432 : ℕ) : ℝ) - 1) * (Real.pi / 432) ^ 2 =
        4 * Real.pi ^ 2 * (863 / 864) := by ring
  rw [hconstant, Finset.sum_add_distrib] at hgeometry
  have hl := sphere_frame_segment_energy_bound dx energy hp hdx hi₁
    (fun s hs => hspeed s (hlsub hs))
  have hr := sphere_frame_segment_energy_bound dx energy
    (by linarith : Real.pi < 2 * Real.pi) hdx hi₂
    (fun s hs => hspeed s (hrsub hs))
  have hsum := intervalIntegral.integral_add_adjacent_intervals hi₁ hi₂
  nlinarith

/-- Continuity of the frame speeds makes the central-midpoint energy bound
strict: equality would require incompatible speeds on the two halves. -/
theorem sphere_frame_central_energy_strict
    (k : Fin 432) (x dx : Fin 432 → ℝ → V) (v : Fin 432 → V)
    (t : ℝ) (ht : t ∈ Set.Icc (0 : ℝ) (2 * Real.pi))
    (hv : ∀ i, ‖v i‖ = 1)
    (hx : ∀ i, ContinuousOn (x i) (Set.Icc (0 : ℝ) (2 * Real.pi)))
    (hunit : ∀ i s, s ∈ Set.Icc (0 : ℝ) (2 * Real.pi) → ‖x i s‖ = 1)
    (hderiv : ∀ i s, s ∈ Set.Ioo (0 : ℝ) (2 * Real.pi) →
      HasDerivAt (x i) (dx i s) s)
    (hdx : ∀ i, Continuous (dx i))
    (hstart : ∀ i, x i 0 = v i) (hend : ∀ i, x i (2 * Real.pi) = v i)
    (hmid : ∀ i, Real.arccos ⟪v i, x i Real.pi⟫_ℝ = Real.pi / 432)
    (hcut : x k t = -v k)
    (energy : ℝ → ℝ)
    (henergy : IntervalIntegrable energy MeasureTheory.volume 0 (2 * Real.pi))
    (hspeed : ∀ s ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      (∑ i, ‖dx i s‖ ^ 2) ≤ 2 * energy s) :
    Real.pi + Real.pi * (431 / 432) < ∫ s in (0 : ℝ)..(2 * Real.pi), energy s := by
  have hp := Real.pi_pos
  have hlsub : Set.Icc (0 : ℝ) Real.pi ⊆ Set.Icc 0 (2 * Real.pi) :=
    Set.Icc_subset_Icc le_rfl (by linarith)
  have hrsub : Set.Icc Real.pi (2 * Real.pi) ⊆ Set.Icc (0 : ℝ) (2 * Real.pi) :=
    Set.Icc_subset_Icc hp.le le_rfl
  have hi₁ : IntervalIntegrable energy MeasureTheory.volume 0 Real.pi :=
    henergy.mono_set (by
      simpa [Set.uIcc_of_le hp.le, Set.uIcc_of_le (by positivity : (0 : ℝ) ≤ 2 * Real.pi)]
        using hlsub)
  have hi₂ : IntervalIntegrable energy MeasureTheory.volume Real.pi (2 * Real.pi) :=
    henergy.mono_set (by
      simpa [Set.uIcc_of_le (by linarith : Real.pi ≤ 2 * Real.pi),
        Set.uIcc_of_le (by positivity : (0 : ℝ) ≤ 2 * Real.pi)] using hrsub)
  obtain ⟨hleft, hright, hlong⟩ := sphere_frame_central_loop_split_data
    k x dx v hp.le (by linarith : Real.pi ≤ 2 * Real.pi) ht.1 ht.2
    (by positivity : 0 ≤ Real.pi / 432) (by linarith : Real.pi / 432 ≤ Real.pi)
    hv hx hunit hderiv (fun i => (hdx i).norm.intervalIntegrable _ _)
    hstart hend hmid hcut
  have hgeometry := sphere_frame_split_square_bound k
    (fun i => ∫ s in (0 : ℝ)..Real.pi, ‖dx i s‖)
    (fun i => ∫ s in Real.pi..(2 * Real.pi), ‖dx i s‖)
    (Real.pi / 432) (by positivity) (by linarith : Real.pi / 432 ≤ Real.pi)
    hleft hright hlong
  have hconstant : (2 * Real.pi - Real.pi / 432) ^ 2 +
      (2 * ((432 : ℕ) : ℝ) - 1) * (Real.pi / 432) ^ 2 =
        4 * Real.pi ^ 2 * (863 / 864) := by ring
  rw [hconstant, Finset.sum_add_distrib] at hgeometry
  have hl := sphere_frame_segment_energy_bound dx energy hp hdx hi₁
    (fun s hs => hspeed s (hlsub hs))
  have hr := sphere_frame_segment_energy_bound dx energy
    (by linarith : Real.pi < 2 * Real.pi) hdx hi₂
    (fun s hs => hspeed s (hrsub hs))
  have hsum := intervalIntegral.integral_add_adjacent_intervals hi₁ hi₂
  by_contra hn
  have hlimit : (∫ s in (0 : ℝ)..(2 * Real.pi), energy s) ≤
      Real.pi + Real.pi * (431 / 432) := le_of_not_gt hn
  have hmeanleft : ‖dx k Real.pi‖ =
      (∫ s in (0 : ℝ)..Real.pi, ‖dx k s‖) / Real.pi := by
    by_contra hne
    have hs := sphere_frame_segment_energy_strict k dx energy hp hdx hi₁
      (fun s hs => hspeed s (hlsub hs)) ⟨hp.le, le_rfl⟩ (by simpa using hne)
    nlinarith
  have hmeanright : ‖dx k Real.pi‖ =
      (∫ s in Real.pi..(2 * Real.pi), ‖dx k s‖) / Real.pi := by
    by_contra hne
    have hs := sphere_frame_segment_energy_strict k dx energy
      (by linarith : Real.pi < 2 * Real.pi) hdx hi₂
      (fun s hs => hspeed s (hrsub hs)) ⟨le_rfl, by linarith⟩ (by
        simpa only [show 2 * Real.pi - Real.pi = Real.pi by ring] using hne)
    nlinarith
  have hequal : (∫ s in (0 : ℝ)..Real.pi, ‖dx k s‖) =
      ∫ s in Real.pi..(2 * Real.pi), ‖dx k s‖ := by
    have h := hmeanleft.symm.trans hmeanright
    field_simp [ne_of_gt hp] at h
    simpa only [mul_comm] using h
  have hstrong := sphere_frame_split_square_bound_strict k
    (fun i => ∫ s in (0 : ℝ)..Real.pi, ‖dx i s‖)
    (fun i => ∫ s in Real.pi..(2 * Real.pi), ‖dx i s‖)
    (Real.pi / 432) (by positivity) (by linarith)
    hleft hright hlong hequal
  rw [hconstant, Finset.sum_add_distrib] at hstrong
  nlinarith

section Complex

variable {W : Type*} [NormedAddCommGroup W] [InnerProductSpace ℂ W]

/-- A central phase rotates every unit vector through the same polar angle. -/
theorem sphere_central_phase_angle (v : W) (hv : ‖v‖ = 1) (θ : ℝ)
    (hθ0 : 0 ≤ θ) (hθπ : θ ≤ Real.pi) :
    Real.arccos (⟪v, Complex.exp ((θ : ℂ) * Complex.I) • v⟫_ℂ).re = θ := by
  have hinner : ⟪v, Complex.exp ((θ : ℂ) * Complex.I) • v⟫_ℂ =
      Complex.exp ((θ : ℂ) * Complex.I) := by
    rw [inner_smul_right, inner_self_eq_norm_sq_to_K, hv]
    norm_num
  rw [hinner, Complex.exp_ofReal_mul_I_re]
  exact Real.arccos_cos hθ0 hθπ

end Complex

section
open scoped Matrix Matrix.Norms.Frobenius

/-- A nonzero-winding meridian loop cannot be represented by one continuous,
periodic matrix transport with equal connection coefficients on the seam. -/
theorem berryMatrix_nonzero_winding_forces_coefficient_seam {n : ℕ}
    (f : C(unitInterval × unitInterval, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (p r a b : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hstart : ∀ t, f (0, t) = f (0, 0))
    (hend : ∀ t, γ t = (f (1, 0))⁻¹ * f (1, t))
    (hleft : ∀ v, (f (v, 0) : Matrix (Fin n) (Fin n) ℂ) = p (2 * v - 1))
    (hright : ∀ v, (f (v, 1) : Matrix (Fin n) (Fin n) ℂ) = r (2 * v - 1))
    (hwind : unitaryMatrixDetLoopWinding γ ≠ 0)
    (hp : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt p (-(a u * p u)) u)
    (hr : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt r (-(b u * r u)) u)
    (ha : ∀ u ∈ Set.Icc (-1 : ℝ) 1, (a u)ᴴ = -a u)
    (hpstart : p (-1) = 1) (hrstart : r (-1) = 1) :
    ∃ u ∈ Set.Icc (-1 : ℝ) 1, a u ≠ b u := by
  by_contra h
  push Not at h
  have heq := berryMatrix_transport_seam_of_equal_coefficients p r a b hp hr ha h
    hpstart hrstart
  obtain ⟨v, hv⟩ := unitaryMatrixLoop_nonzero_winding_requires_seam f γ hstart hend hwind
  apply hv
  apply Subtype.ext
  rw [hright, hleft]
  symm
  apply heq
  have hv0 : (0 : ℝ) ≤ v := v.property.1
  have hv1 : (v : ℝ) ≤ 1 := v.property.2
  constructor <;> linarith

/-- If the integrated curvature trace is the seam integral, and that seam
is the derivative of a determinant phase, its normalized flux is the
determinant loop's winding. -/
theorem berryMatrix_flux_eq_seam_winding {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (curv : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    (a : ℝ → ℝ → ℂ) (L : ℝ) (phase dphase : ℝ → ℝ)
    (hflux : (∫ φ in (0 : ℝ)..L, ∫ u in (-1 : ℝ)..1, Matrix.trace (curv φ u)) =
      ∫ u in (-1 : ℝ)..1, a 0 u - a L u)
    (hjump : ∀ u ∈ Set.uIcc (-1 : ℝ) 1,
      a 0 u - a L u = Complex.I * (dphase u : ℂ))
    (hphase : ∀ u ∈ Set.uIcc (-1 : ℝ) 1, HasDerivAt phase (dphase u) u)
    (hcontinuous : Continuous phase) (hdcontinuous : Continuous dphase)
    (hdet : ∀ t : unitInterval,
      (γ t : Matrix (Fin n) (Fin n) ℂ).det = Circle.exp (phase (2 * t - 1))) :
    (∫ φ in (0 : ℝ)..L, ∫ u in (-1 : ℝ)..1, Matrix.trace (curv φ u)).im /
        (2 * Real.pi) = (unitaryMatrixDetLoopWinding γ : ℝ) := by
  let θ : C(unitInterval, ℝ) :=
    ⟨fun t => phase (2 * t - 1), hcontinuous.comp (by fun_prop)⟩
  have hw := unitaryMatrixDetLoopWinding_eq_phase_change γ θ hdet
  have hw' : (unitaryMatrixDetLoopWinding γ : ℝ) =
      (phase 1 - phase (-1)) / (2 * Real.pi) := by
    norm_num [θ] at hw ⊢
    exact hw
  rw [hflux, berryLocal_seam_integral_eq_phase_change a L phase dphase
    hjump hphase hdcontinuous]
  simpa [Complex.mul_im] using hw'.symm

/-- Cut-sphere Chern–Weil identity for the supplied local fields: if the
trace jump is the derivative of the transition determinant phase, the
normalized curvature flux equals that loop's winding. -/
theorem berryMatrix_curvature_flux_eq_seam_winding {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (au av dvAu duAv : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ) (L : ℝ)
    (phase dphase : ℝ → ℝ)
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
    (hpoles : ∀ φ, Matrix.trace (av φ 1) = Matrix.trace (av φ (-1)))
    (hjump : ∀ u ∈ Set.uIcc (-1 : ℝ) 1,
      Matrix.trace (au 0 u) - Matrix.trace (au L u) = Complex.I * (dphase u : ℂ))
    (hphase : ∀ u ∈ Set.uIcc (-1 : ℝ) 1, HasDerivAt phase (dphase u) u)
    (hcontinuous : Continuous phase) (hdcontinuous : Continuous dphase)
    (hdet : ∀ t : unitInterval,
      (γ t : Matrix (Fin n) (Fin n) ℂ).det = Circle.exp (phase (2 * t - 1))) :
    (∫ φ in (0 : ℝ)..L, ∫ u in (-1 : ℝ)..1,
      Matrix.trace (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)).im /
        (2 * Real.pi) = (unitaryMatrixDetLoopWinding γ : ℝ) := by
  exact berryMatrix_flux_eq_seam_winding γ
    (fun φ u => duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)
    (fun φ u => Matrix.trace (au φ u)) L phase dphase
    (berryMatrix_curvature_flux_from_seam au av dvAu duAv L hb ha hdu hdv hdv'
      houterU houterV hswap hpoles)
    hjump hphase hcontinuous hdcontinuous hdet

/-- A differentiable unitary seam gauge supplies the trace-jump hypothesis
in the cut-sphere curvature-flux and winding identity. -/
theorem berryMatrix_curvature_flux_eq_gauge_winding {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (au av dvAu duAv : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ) (L : ℝ)
    (g dg : ℝ → Matrix (Fin n) (Fin n) ℂ) (phase dphase : ℝ → ℝ)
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
    (hpoles : ∀ φ, Matrix.trace (av φ 1) = Matrix.trace (av φ (-1)))
    (hg : ∀ u ∈ Set.uIcc (-1 : ℝ) 1, HasDerivAt g (dg u) u)
    (hunit : ∀ u ∈ Set.uIcc (-1 : ℝ) 1, g u * (g u)ᴴ = 1)
    (hchange : ∀ u ∈ Set.uIcc (-1 : ℝ) 1,
      au L u = g u * au 0 u * (g u)ᴴ - dg u * (g u)ᴴ)
    (hphase : ∀ u ∈ Set.uIcc (-1 : ℝ) 1, HasDerivAt phase (dphase u) u)
    (hcontinuous : Continuous phase) (hdcontinuous : Continuous dphase)
    (hdet : ∀ u ∈ Set.uIcc (-1 : ℝ) 1,
      (fun v => (g v).det) =ᶠ[nhds u] (fun v => (Circle.exp (phase v) : ℂ)))
    (hseam : ∀ t : unitInterval,
      (γ t : Matrix (Fin n) (Fin n) ℂ) = g (2 * t - 1)) :
    (∫ φ in (0 : ℝ)..L, ∫ u in (-1 : ℝ)..1,
      Matrix.trace (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)).im /
        (2 * Real.pi) = (unitaryMatrixDetLoopWinding γ : ℝ) := by
  apply berryMatrix_curvature_flux_eq_seam_winding γ au av dvAu duAv L phase dphase
    hb ha hdu hdv hdv' houterU houterV hswap hpoles ?_ hphase hcontinuous hdcontinuous
  · intro t
    rw [hseam t]
    have ht : 2 * (t : ℝ) - 1 ∈ Set.uIcc (-1 : ℝ) 1 := by
      rw [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)]
      have ht0 : (0 : ℝ) ≤ t := t.property.1
      have ht1 : (t : ℝ) ≤ 1 := t.property.2
      constructor <;> linarith
    exact (hdet _ ht).self_of_nhds
  · intro u hu
    rw [berryMatrix_trace_gauge_jump (au 0 u) (au L u) (g u) (dg u)
      (hunit u hu) (hchange u hu)]
    exact berryMatrix_trace_gauge_phase g (dg u) phase (dphase u) u
      (hg u hu) (hunit u hu) (hphase u hu) (hdet u hu)

/-- A `C¹` unitary seam gauge on the closed interval determines its own
phase and hence the normalized curvature flux. -/
theorem berryMatrix_curvature_flux_eq_interval_gauge_winding {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (au av dvAu duAv : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ) (L : ℝ)
    (g dg : ℝ → Matrix (Fin n) (Fin n) ℂ)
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
    (hpoles : ∀ φ, Matrix.trace (av φ 1) = Matrix.trace (av φ (-1)))
    (hg : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivWithinAt g (dg u) (Set.Icc (-1 : ℝ) 1) u)
    (hunit : ∀ u ∈ Set.Icc (-1 : ℝ) 1, g u * (g u)ᴴ = 1)
    (hdg : ContinuousOn dg (Set.Icc (-1 : ℝ) 1))
    (hchange : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      au L u = g u * au 0 u * (g u)ᴴ - dg u * (g u)ᴴ)
    (hseam : ∀ t : unitInterval,
      (γ t : Matrix (Fin n) (Fin n) ℂ) = g (2 * t - 1)) :
    (∫ φ in (0 : ℝ)..L, ∫ u in (-1 : ℝ)..1,
      Matrix.trace (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)).im /
        (2 * Real.pi) = (unitaryMatrixDetLoopWinding γ : ℝ) := by
  have hstart : g (-1) = 1 := by
    have h := hseam 0
    simpa [γ.source] using h.symm
  obtain ⟨phase, dphase, hcont, hdcont, hp, htrace, hdet⟩ :=
    berryMatrix_unitary_det_phase_on_interval g dg (by norm_num) hg hunit hdg hstart
  apply berryMatrix_curvature_flux_eq_seam_winding γ au av dvAu duAv L phase dphase
    hb ha hdu hdv hdv' houterU houterV hswap hpoles ?_ (fun u _ => hp u) hcont hdcont
  · intro t
    rw [hseam t]
    apply hdet
    have ht0 : (0 : ℝ) ≤ t := t.property.1
    have ht1 : (t : ℝ) ≤ 1 := t.property.2
    constructor <;> linarith
  · intro u hu
    have hu' : u ∈ Set.Icc (-1 : ℝ) 1 := by
      simpa [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] using hu
    rw [berryMatrix_trace_gauge_jump (au 0 u) (au L u) (g u) (dg u)
      (hunit u hu') (hchange u hu'), Matrix.trace_mul_comm]
    exact htrace u hu'

/-- A globally continuously differentiable unitary seam gauge supplies its
own determinant phase, so the normalized curvature flux is its winding. -/
theorem berryMatrix_curvature_flux_eq_global_gauge_winding {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (au av dvAu duAv : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ) (L : ℝ)
    (g dg : ℝ → Matrix (Fin n) (Fin n) ℂ)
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
    (hpoles : ∀ φ, Matrix.trace (av φ 1) = Matrix.trace (av φ (-1)))
    (hg : ∀ u, HasDerivAt g (dg u) u)
    (hunit : ∀ u, g u * (g u)ᴴ = 1)
    (hdg : Continuous dg)
    (hchange : ∀ u ∈ Set.uIcc (-1 : ℝ) 1,
      au L u = g u * au 0 u * (g u)ᴴ - dg u * (g u)ᴴ)
    (hseam : ∀ t : unitInterval,
      (γ t : Matrix (Fin n) (Fin n) ℂ) = g (2 * t - 1)) :
    (∫ φ in (0 : ℝ)..L, ∫ u in (-1 : ℝ)..1,
      Matrix.trace (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)).im /
        (2 * Real.pi) = (unitaryMatrixDetLoopWinding γ : ℝ) := by
  exact berryMatrix_curvature_flux_eq_interval_gauge_winding γ au av dvAu duAv L g dg
    hb ha hdu hdv hdv' houterU houterV hswap hpoles
    (fun u _ => (hg u).hasDerivWithinAt) (fun u _ => hunit u) hdg.continuousOn
    (fun u hu => hchange u (by simpa [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)]
      using hu)) hseam

/-- Matrix action on Euclidean vectors is bounded by the Frobenius norm. -/
theorem berryMatrix_action_norm_le {n : ℕ}
    (A : Matrix (Fin n) (Fin n) ℂ) (v : EuclideanSpace ℂ (Fin n)) :
    ‖(Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℂ) A) v‖ ≤ ‖A‖ * ‖v‖ := by
  let : Fintype (Fin 1) := Unique.fintype
  let col := Matrix.replicateCol (Fin 1) v.ofLp
  have heq : A * col = Matrix.replicateCol (Fin 1) (A.mulVec v.ofLp) := by
    ext i j
    simp [col, Matrix.mul_apply, Matrix.mulVec, dotProduct]
  have h := Matrix.frobenius_norm_mul A col
  dsimp [col] at h
  have heq' : A * Matrix.replicateCol (Fin 1) v.ofLp =
      Matrix.replicateCol (Fin 1) (A.mulVec v.ofLp) := heq
  rw [heq'] at h
  have hcol₁ := Matrix.frobenius_norm_replicateCol (ι := Fin 1) (A.mulVec v.ofLp)
  have hcol₂ := Matrix.frobenius_norm_replicateCol (ι := Fin 1) v.ofLp
  rw [hcol₁, hcol₂] at h
  simpa [← Matrix.toEuclideanCLM_toLp, WithLp.toLp_ofLp] using h

/-- A unitary matrix acts isometrically on Euclidean vectors. -/
theorem berryMatrix_unitary_action_norm {n : ℕ}
    (u : unitary (Matrix (Fin n) (Fin n) ℂ)) (v : EuclideanSpace ℂ (Fin n)) :
    ‖(Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℂ) u) v‖ = ‖v‖ := by
  let e := Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℂ)
  have hu := Unitary.mem_iff.mp u.property
  have hu' : e u ∈ unitary (EuclideanSpace ℂ (Fin n) →L[ℂ] EuclideanSpace ℂ (Fin n)) := by
    apply Unitary.mem_iff.mpr
    constructor
    · rw [← map_star, ← map_mul, hu.1, map_one]
    · rw [← map_star, ← map_mul, hu.2, map_one]
  exact ContinuousLinearMap.norm_map_of_mem_unitary hu' v

/-- Left multiplication by a unitary preserves the Frobenius norm. -/
theorem berryFrobenius_unitary_left_mul {n : ℕ}
    (u a : Matrix (Fin n) (Fin n) ℂ) (hu : uᴴ * u = 1) :
    ‖u * a‖ = ‖a‖ := by
  have heq : (u * a)ᴴ * (u * a) = aᴴ * a := by
    rw [Matrix.conjTranspose_mul]
    calc
      _ = aᴴ * (uᴴ * u) * a := by noncomm_ring
      _ = _ := by simp [hu]
  apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
  rw [berryFrobenius_norm_sq_trace, berryFrobenius_norm_sq_trace, heq]

/-- Right multiplication by a unitary preserves the Frobenius norm. -/
theorem berryFrobenius_unitary_right_mul {n : ℕ}
    (a u : Matrix (Fin n) (Fin n) ℂ) (hu : u * uᴴ = 1) :
    ‖a * u‖ = ‖a‖ := by
  have h := berryFrobenius_unitary_left_mul uᴴ aᴴ (by simpa using hu)
  simpa only [← Matrix.conjTranspose_mul, Matrix.frobenius_norm_conjTranspose] using h

section
local instance (n : ℕ) : TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

/-- The exact difference between two transports is the integral of the
coefficient difference in the reference transport frame. -/
theorem berryMatrix_transport_duhamel {n : ℕ}
    (p r a b : ℝ → Matrix (Fin n) (Fin n) ℂ) {s t : ℝ}
    (ha : ContinuousOn a (Set.Icc s t)) (hb : ContinuousOn b (Set.Icc s t))
    (hp : ∀ u ∈ Set.Icc s t, HasDerivAt p (-(a u * p u)) u)
    (hr : ∀ u ∈ Set.Icc s t, HasDerivAt r (-(b u * r u)) u)
    (haskew : ∀ u ∈ Set.Icc s t, (a u)ᴴ = -a u)
    (hpstart : p s = 1) (hrstart : r s = 1)
    (hpunit : ∀ u ∈ Set.Icc s t, p u * (p u)ᴴ = 1) :
    ∀ u ∈ Set.Icc s t,
      r u - p u = p u * (∫ v in s..u, (p v)ᴴ * (a v - b v) * r v) := by
  let f : ℝ → Matrix (Fin n) (Fin n) ℂ := fun v => (p v)ᴴ * (a v - b v) * r v
  have hpcont : ContinuousOn p (Set.Icc s t) := HasDerivAt.continuousOn hp
  have hrcont : ContinuousOn r (Set.Icc s t) := HasDerivAt.continuousOn hr
  have hfcont : ContinuousOn f (Set.Icc s t) :=
    (hpcont.star.mul (ha.sub hb)).mul hrcont
  have hcross (v : ℝ) (hv : v ∈ Set.Icc s t) :
      HasDerivAt (fun u => (p u)ᴴ * r u) (f v) v := by
    have h := (berryMatrix_adjoint_transport_deriv p a v (hp v hv) (haskew v hv)).mul
      (hr v hv)
    convert h using 1
    dsimp [f]
    noncomm_ring
  intro u hu
  have hsub : Set.Icc s u ⊆ Set.Icc s t := Set.Icc_subset_Icc le_rfl hu.2
  have hint : IntervalIntegrable f MeasureTheory.volume s u := by
    apply ContinuousOn.intervalIntegrable
    simpa [Set.uIcc_of_le hu.1] using hfcont.mono hsub
  have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun v hv => hcross v (hsub (by simpa [Set.uIcc_of_le hu.1] using hv))) hint
  have hi' : (∫ v in s..u, f v) = (p u)ᴴ * r u - 1 := by
    simpa [hpstart, hrstart] using hi
  rw [hi', Matrix.mul_sub, ← Matrix.mul_assoc, hpunit u hu]
  simp

/-- Two identity-based unitary transports differ by at most the integral of
the Frobenius norm of the difference of their coefficients. -/
theorem berryMatrix_transport_stability {n : ℕ}
    (p r a b : ℝ → Matrix (Fin n) (Fin n) ℂ) {s t : ℝ}
    (ha : ContinuousOn a (Set.Icc s t)) (hb : ContinuousOn b (Set.Icc s t))
    (hp : ∀ u ∈ Set.Icc s t, HasDerivAt p (-(a u * p u)) u)
    (hr : ∀ u ∈ Set.Icc s t, HasDerivAt r (-(b u * r u)) u)
    (haskew : ∀ u ∈ Set.Icc s t, (a u)ᴴ = -a u)
    (hpstart : p s = 1) (hrstart : r s = 1)
    (hpunit : ∀ u ∈ Set.Icc s t, p u * (p u)ᴴ = 1)
    (hrunit : ∀ u ∈ Set.Icc s t, r u * (r u)ᴴ = 1) :
    ∀ u ∈ Set.Icc s t, ‖p u - r u‖ ≤ ∫ v in s..u, ‖a v - b v‖ := by
  intro u hu
  rw [norm_sub_rev,
    berryMatrix_transport_duhamel p r a b ha hb hp hr haskew hpstart hrstart hpunit u hu,
    berryFrobenius_unitary_left_mul _ _ (mul_eq_one_comm.mp (hpunit u hu))]
  calc
    ‖∫ v in s..u, (p v)ᴴ * (a v - b v) * r v‖ ≤
        ∫ v in s..u, ‖(p v)ᴴ * (a v - b v) * r v‖ :=
      intervalIntegral.norm_integral_le_integral_norm hu.1
    _ = ∫ v in s..u, ‖a v - b v‖ := by
      apply intervalIntegral.integral_congr
      intro v hv
      have hv' : v ∈ Set.Icc s t := (Set.Icc_subset_Icc le_rfl hu.2)
        (by simpa [Set.uIcc_of_le hu.1] using hv)
      change ‖(p v)ᴴ * (a v - b v) * r v‖ = ‖a v - b v‖
      rw [berryFrobenius_unitary_right_mul _ _ (hrunit v hv')]
      exact berryFrobenius_unitary_left_mul _ _ (by simpa using hpunit v hv')

/-- Identity-based unitary transports depend jointly continuously on a
compact parameter and the interval coordinate when the coefficient does. -/
theorem berryMatrix_transport_family_continuous {n : ℕ}
    (p a : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ) (P : Set ℝ)
    {s t : ℝ} (hst : s ≤ t) (hP : IsCompact P)
    (ha : ContinuousOn (fun z : ℝ × ℝ => a z.1 z.2) (P ×ˢ Set.Icc s t))
    (hpstart : ∀ φ ∈ P, p φ s = 1)
    (hp : ∀ φ ∈ P, ∀ u ∈ Set.Icc s t, HasDerivAt (p φ) (-(a φ u * p φ u)) u)
    (hskew : ∀ φ ∈ P, ∀ u ∈ Set.Icc s t, (a φ u)ᴴ = -a φ u)
    (hpunit : ∀ φ ∈ P, ∀ u ∈ Set.Icc s t, p φ u * (p φ u)ᴴ = 1) :
    ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2) (P ×ˢ Set.Icc s t) := by
  have haslice (φ : ℝ) (hφ : φ ∈ P) : ContinuousOn (a φ) (Set.Icc s t) := by
    have h := ha.comp (continuousOn_const.prodMk continuousOn_id)
      (fun u hu => show (φ, u) ∈ P ×ˢ Set.Icc s t from ⟨hφ, hu⟩)
    exact h
  have huni := (hP.prod isCompact_Icc).uniformContinuousOn_of_continuous ha
  apply Metric.continuousOn_iff.mpr
  intro z hz ε hε
  have hc : 0 < 2 * (t - s + 1) := by linarith
  let η := ε / (2 * (t - s + 1))
  have hη : 0 < η := div_pos hε hc
  obtain ⟨δ₁, hδ₁, hδ₁bound⟩ := Metric.uniformContinuousOn_iff.mp huni η hη
  have hpcont : ContinuousOn (p z.1) (Set.Icc s t) :=
    HasDerivAt.continuousOn (hp z.1 hz.1)
  obtain ⟨δ₂, hδ₂, hδ₂bound⟩ :=
    Metric.continuousWithinAt_iff.mp (hpcont z.2 hz.2) (ε / 2) (by linarith)
  refine ⟨min δ₁ δ₂, lt_min hδ₁ hδ₂, ?_⟩
  intro w hw hdist
  have hcoord₁ : dist w.1 z.1 < δ₁ := by
    have h := (lt_min_iff.mp hdist).1
    exact lt_of_le_of_lt (by rw [Prod.dist_eq] at h; exact le_max_left _ _) h
  have hcoord₂ : dist w.2 z.2 < δ₂ := by
    have h := (lt_min_iff.mp hdist).2
    exact lt_of_le_of_lt (by rw [Prod.dist_eq] at h; exact le_max_right _ _) h
  have hcoef (u : ℝ) (hu : u ∈ Set.Icc s t) : ‖a w.1 u - a z.1 u‖ ≤ η := by
    have h := hδ₁bound (w.1, u) ⟨hw.1, hu⟩ (z.1, u) ⟨hz.1, hu⟩
      (by simpa only [dist_prod_same_right] using hcoord₁)
    exact le_of_lt (by simpa only [dist_eq_norm] using h)
  have hsub : Set.Icc s w.2 ⊆ Set.Icc s t := Set.Icc_subset_Icc le_rfl hw.2.2
  have hdcont : ContinuousOn (fun u => ‖a w.1 u - a z.1 u‖) (Set.Icc s w.2) :=
    ((haslice w.1 hw.1).sub (haslice z.1 hz.1)).norm.mono hsub
  have hdint : IntervalIntegrable (fun u => ‖a w.1 u - a z.1 u‖)
      MeasureTheory.volume s w.2 := by
    apply ContinuousOn.intervalIntegrable
    simpa [Set.uIcc_of_le hw.2.1] using hdcont
  have hstab := berryMatrix_transport_stability (p w.1) (p z.1) (a w.1) (a z.1)
    (haslice w.1 hw.1) (haslice z.1 hz.1) (hp w.1 hw.1) (hp z.1 hz.1)
    (hskew w.1 hw.1) (hpstart w.1 hw.1) (hpstart z.1 hz.1)
    (hpunit w.1 hw.1) (hpunit z.1 hz.1) w.2 hw.2
  have hint : (∫ u in s..w.2, ‖a w.1 u - a z.1 u‖) ≤ (w.2 - s) * η := by
    have h := intervalIntegral.integral_mono_on hw.2.1 hdint
      (intervalIntegrable_const : IntervalIntegrable (fun _ : ℝ => η) MeasureTheory.volume s w.2)
      (fun u hu => hcoef u (hsub hu))
    simpa using h
  have hbound : (w.2 - s) * η < ε / 2 := by
    have hspan : w.2 - s < t - s + 1 := by linarith [hw.2.2]
    have h := mul_lt_mul_of_pos_right hspan hη
    have heq : (t - s + 1) * η = ε / 2 := by
      dsimp [η]
      field_simp
    linarith
  have hpnear := hδ₂bound hw.2 hcoord₂
  have htri := dist_triangle (p w.1 w.2) (p z.1 w.2) (p z.1 z.2)
  have hstab' : dist (p w.1 w.2) (p z.1 w.2) < ε / 2 := by
    rw [dist_eq_norm]
    linarith
  change dist (p w.1 w.2) (p z.1 z.2) < ε
  linarith

/-- A jointly continuous skew-adjoint coefficient family has jointly
continuous identity-based unitary transports on the compact rectangle. -/
theorem berryMatrix_transport_continuous_family_exists {n : ℕ}
    (a : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ) (P : Set ℝ)
    {s t : ℝ} (hst : s ≤ t) (hP : IsCompact P)
    (ha : ContinuousOn (fun z : ℝ × ℝ => a z.1 z.2) (P ×ˢ Set.Icc s t))
    (hskew : ∀ φ ∈ P, ∀ u ∈ Set.Icc s t, (a φ u)ᴴ = -a φ u) :
    ∃ p : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ,
      ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2) (P ×ˢ Set.Icc s t) ∧
      ∀ φ ∈ P, p φ s = 1 ∧
        (∀ u ∈ Set.Icc s t, HasDerivAt (p φ) (-(a φ u * p φ u)) u) ∧
        (∀ u ∈ Set.Icc s t, p φ u * (p φ u)ᴴ = 1) := by
  have haslice (φ : ℝ) (hφ : φ ∈ P) : ContinuousOn (a φ) (Set.Icc s t) := by
    exact ha.comp (continuousOn_const.prodMk continuousOn_id)
      (fun u hu => show (φ, u) ∈ P ×ˢ Set.Icc s t from ⟨hφ, hu⟩)
  obtain ⟨p, hp⟩ := berryMatrix_transport_family_exists a P hst haslice hskew
  refine ⟨p, ?_, hp⟩
  exact berryMatrix_transport_family_continuous p a P hst hP ha
    (fun φ hφ => (hp φ hφ).1) (fun φ hφ => (hp φ hφ).2.1)
    hskew (fun φ hφ => (hp φ hφ).2.2)

/-- The inhomogeneous linearized transport equation has the integral
solution obtained by conjugating the coefficient variation by transport. -/
theorem berryMatrix_transport_variation_solution {n : ℕ}
    (p a b : ℝ → Matrix (Fin n) (Fin n) ℂ) {s t : ℝ} (hst : s ≤ t)
    (hb : ContinuousOn b (Set.Icc s t))
    (hp : ∀ u ∈ Set.Icc s t, HasDerivAt p (-(a u * p u)) u)
    (hpunit : ∀ u ∈ Set.Icc s t, p u * (p u)ᴴ = 1) :
    ∃ q : ℝ → Matrix (Fin n) (Fin n) ℂ, q s = 0 ∧
      (∀ u ∈ Set.Icc s t, HasDerivAt q (-(b u * p u) - a u * q u) u) ∧
      ∀ u ∈ Set.Icc s t, q u = -(p u * (∫ v in s..u, (p v)ᴴ * b v * p v)) := by
  let c : ℝ → ℝ := fun u => max s (min u t)
  have hc : Continuous c := continuous_const.max (continuous_id.min continuous_const)
  have hcin (u : ℝ) : c u ∈ Set.Icc s t :=
    ⟨le_max_left _ _, max_le hst (min_le_right _ _)⟩
  have hceq (u : ℝ) (hu : u ∈ Set.Icc s t) : c u = u := by
    simp [c, min_eq_left hu.2, max_eq_right hu.1]
  let f : ℝ → Matrix (Fin n) (Fin n) ℂ :=
    fun v => (p v)ᴴ * b v * p v
  have hpcont : ContinuousOn p (Set.Icc s t) := HasDerivAt.continuousOn hp
  have hfcont : ContinuousOn f (Set.Icc s t) := (hpcont.star.mul hb).mul hpcont
  let f' := f ∘ c
  have hfc : Continuous f' := hfcont.comp_continuous hc hcin
  let q : ℝ → Matrix (Fin n) (Fin n) ℂ := fun u => -(p u * ∫ v in s..u, f' v)
  refine ⟨q, by simp [q], ?_, ?_⟩
  · intro u hu
    have hi := intervalIntegral.integral_hasDerivAt_right (hfc.intervalIntegrable s u)
      hfc.aestronglyMeasurable.stronglyMeasurableAtFilter hfc.continuousAt
    have h := ((hp u hu).mul hi).neg
    convert h using 1
    dsimp [q, f', f]
    rw [hceq u hu]
    have hcancel : p u * ((p u)ᴴ * b u * p u) = b u * p u := by
      rw [← Matrix.mul_assoc, ← Matrix.mul_assoc, hpunit u hu, one_mul]
    rw [hcancel]
    noncomm_ring
  · intro u hu
    dsimp [q]
    apply congrArg (fun x => -(p u * x))
    apply intervalIntegral.integral_congr
    intro v hv
    have hv' : v ∈ Set.Icc s t := by
      have hv'' : v ∈ Set.Icc s u := by simpa [Set.uIcc_of_le hu.1] using hv
      exact (Set.Icc_subset_Icc le_rfl hu.2) hv''
    simp [f', hceq v hv', f]

private theorem berryMatrix_deriv_mul_of_zero {n : ℕ}
    (f g : ℝ → Matrix (Fin n) (Fin n) ℂ) (x : ℝ)
    (df : Matrix (Fin n) (Fin n) ℂ)
    (hf : HasDerivAt f df x) (hzero : f x = 0) (hg : ContinuousAt g x) :
    HasDerivAt (fun y => f y * g y) (df * g x) x := by
  apply hasDerivAt_iff_tendsto_slope.mpr
  have h := hf.tendsto_slope.mul (hg.tendsto.mono_left nhdsWithin_le_nhds)
  convert h using 1
  ext y
  simp [slope_def_module, hzero]

private theorem berryMatrix_centered_interval_deriv {n : ℕ}
    (F : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    (G : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (S : Set ℝ) (x s u C : ℝ) (hsu : s ≤ u) (hS : S ∈ nhds x)
    (hFcont : ∀ y ∈ S, ContinuousOn (F y) (Set.Icc s u))
    (hGcont : ContinuousOn G (Set.Icc s u))
    (hbound : ∀ v ∈ Set.Icc s u, ∀ y ∈ S, ‖F y v - F x v‖ ≤ C * ‖y - x‖)
    (hderiv : ∀ v ∈ Set.Icc s u, HasDerivAt (fun y => F y v) (G v) x) :
    HasDerivAt (fun y => ∫ v in s..u, F y v) (∫ v in s..u, G v) x := by
  let μ := MeasureTheory.volume.restrict (Set.Ioc s u)
  let L : Matrix (Fin n) (Fin n) ℂ →L[ℝ]
      ℝ →L[ℝ] Matrix (Fin n) (Fin n) ℂ := ContinuousLinearMap.smulRightL ℝ ℝ _ 1
  have hxS : x ∈ S := mem_of_mem_nhds hS
  have hFi (y : ℝ) (hy : y ∈ S) : IntervalIntegrable (F y) MeasureTheory.volume s u := by
    apply ContinuousOn.intervalIntegrable
    simpa [Set.uIcc_of_le hsu] using hFcont y hy
  have hGi : IntervalIntegrable G MeasureTheory.volume s u := by
    apply ContinuousOn.intervalIntegrable
    simpa [Set.uIcc_of_le hsu] using hGcont
  have hFmeas (y : ℝ) (hy : y ∈ S) : MeasureTheory.AEStronglyMeasurable (F y) μ :=
    (hFi y hy).aestronglyMeasurable
  have hGint : MeasureTheory.Integrable G μ :=
    (intervalIntegrable_iff_integrableOn_Ioc_of_le hsu).mp hGi
  have hGmeas : MeasureTheory.AEStronglyMeasurable (L ∘ G) μ :=
    L.continuous.comp_aestronglyMeasurable hGint.aestronglyMeasurable
  have hbound' : ∀ᵐ v ∂μ, ∀ y ∈ S, ‖F y v - F x v‖ ≤ C * ‖y - x‖ := by
    filter_upwards [MeasureTheory.ae_restrict_mem (μ := MeasureTheory.volume)
      (s := Set.Ioc s u) measurableSet_Ioc] with v hv
    exact hbound v ⟨le_of_lt hv.1, hv.2⟩
  have hderiv' : ∀ᵐ v ∂μ, HasFDerivAt (fun y => F y v) (L (G v)) x := by
    filter_upwards [MeasureTheory.ae_restrict_mem (μ := MeasureTheory.volume)
      (s := Set.Ioc s u) measurableSet_Ioc] with v hv
    exact (hderiv v ⟨le_of_lt hv.1, hv.2⟩).hasFDerivAt
  have hCint : MeasureTheory.Integrable (fun _ : ℝ => C) μ :=
    (intervalIntegrable_iff_integrableOn_Ioc_of_le hsu).mp intervalIntegrable_const
  have h := (hasFDerivAt_integral_of_dominated_loc_of_lip' hS hFmeas
    ((intervalIntegrable_iff_integrableOn_Ioc_of_le hsu).mp (hFi x hxS))
    hGmeas hbound' hCint hderiv').2
  have hL : (∫ v, (L ∘ G) v ∂μ) = L (∫ v, G v ∂μ) := by
    simpa [Function.comp_def] using ContinuousLinearMap.integral_comp_comm L hGint
  rw [hL] at h
  have hi : HasDerivAt (fun y => ∫ v, F y v ∂μ) (∫ v, G v ∂μ) x := by
    exact hasDerivAt_iff_hasFDerivAt.mpr h
  simpa only [intervalIntegral.integral_of_le hsu] using hi

/-- A jointly continuous coefficient with a jointly continuous parameter
derivative yields the Duhamel formula for the parameter derivative of transport. -/
theorem berryMatrix_transport_parameter_deriv {n : ℕ}
    (p a da : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    {l r s t x : ℝ} (hst : s ≤ t) (hx : x ∈ Set.Ioo l r)
    (ha : ContinuousOn (fun z : ℝ × ℝ => a z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc s t))
    (hda : ContinuousOn (fun z : ℝ × ℝ => da z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc s t))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t,
      HasDerivAt (fun y => a y u) (da φ u) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ s = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t,
      HasDerivAt (p φ) (-(a φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t, (a φ u)ᴴ = -a φ u)
    (hpunit : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t,
      p φ u * (p φ u)ᴴ = 1) :
    ∀ u ∈ Set.Icc s t, HasDerivAt (fun φ => p φ u)
      (-(p x u * ∫ v in s..u, (p x v)ᴴ * da x v * p x v)) x := by
  let P := Set.Icc l r
  have hxP : x ∈ P := ⟨hx.1.le, hx.2.le⟩
  have hPnhds : P ∈ nhds x := Icc_mem_nhds hx.1 hx.2
  have haslice (φ : ℝ) (hφ : φ ∈ P) : ContinuousOn (a φ) (Set.Icc s t) :=
    ha.comp (continuousOn_const.prodMk continuousOn_id)
      (fun u hu => show (φ, u) ∈ P ×ˢ Set.Icc s t from ⟨hφ, hu⟩)
  have hdslice (φ : ℝ) (hφ : φ ∈ P) : ContinuousOn (da φ) (Set.Icc s t) :=
    hda.comp (continuousOn_const.prodMk continuousOn_id)
      (fun u hu => show (φ, u) ∈ P ×ˢ Set.Icc s t from ⟨hφ, hu⟩)
  have hpjoint := berryMatrix_transport_family_continuous p a P hst isCompact_Icc
    ha hpstart hp hskew hpunit
  obtain ⟨C, hC⟩ := (isCompact_Icc.prod isCompact_Icc).bddAbove_image hda.norm
  have hdbound (φ : ℝ) (hφ : φ ∈ P) (u : ℝ) (hu : u ∈ Set.Icc s t) :
      ‖da φ u‖ ≤ C := hC ⟨(φ, u), ⟨hφ, hu⟩, rfl⟩
  have haclip (y : ℝ) (hy : y ∈ P) (u : ℝ) (hu : u ∈ Set.Icc s t) :
      ‖a y u - a x u‖ ≤ C * ‖y - x‖ := by
    apply Convex.norm_image_sub_le_of_norm_deriv_le
      (fun φ hφ => (haderiv φ hφ u hu).differentiableAt)
      (fun φ hφ => ?_) (convex_Icc l r) hxP hy
    rw [(haderiv φ hφ u hu).deriv]
    exact hdbound φ hφ u hu
  intro u hu
  let F : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ :=
    fun y v => (p x v)ᴴ * (a x v - a y v) * p y v
  let G : ℝ → Matrix (Fin n) (Fin n) ℂ :=
    fun v => -((p x v)ᴴ * da x v * p x v)
  have hsub : Set.Icc s u ⊆ Set.Icc s t := Set.Icc_subset_Icc le_rfl hu.2
  have hpcont (φ : ℝ) (hφ : φ ∈ P) : ContinuousOn (p φ) (Set.Icc s t) :=
    HasDerivAt.continuousOn (hp φ hφ)
  have hFcont (y : ℝ) (hy : y ∈ P) : ContinuousOn (F y) (Set.Icc s u) := by
    exact (((hpcont x hxP).star.mul ((haslice x hxP).sub (haslice y hy))).mul
      (hpcont y hy)).mono hsub
  have hGcont : ContinuousOn G (Set.Icc s u) :=
    (((hpcont x hxP).star.mul (hdslice x hxP)).mul (hpcont x hxP)).neg.mono hsub
  have hbound (v : ℝ) (hv : v ∈ Set.Icc s u) (y : ℝ) (hy : y ∈ P) :
      ‖F y v - F x v‖ ≤ C * ‖y - x‖ := by
    have hv' := hsub hv
    simp only [F, sub_self, mul_zero, zero_mul, sub_zero]
    rw [berryFrobenius_unitary_right_mul _ _ (hpunit y hy v hv')]
    rw [berryFrobenius_unitary_left_mul _ _ (by simpa using hpunit x hxP v hv')]
    rw [norm_sub_rev]
    exact haclip y hy v hv'
  have hFderiv (v : ℝ) (hv : v ∈ Set.Icc s u) :
      HasDerivAt (fun y => F y v) (G v) x := by
    have hv' := hsub hv
    have hpφ : ContinuousOn (fun φ => p φ v) P :=
      hpjoint.comp (continuousOn_id.prodMk continuousOn_const)
        (fun φ hφ => show (φ, v) ∈ P ×ˢ Set.Icc s t from ⟨hφ, hv'⟩)
    have hg : ContinuousAt (fun φ => p φ v) x := hpφ.continuousAt hPnhds
    have hf : HasDerivAt (fun y => (p x v)ᴴ * (a x v - a y v))
        (-((p x v)ᴴ * da x v)) x := by
      have h := ((hasDerivAt_const x (a x v)).sub (haderiv x hxP v hv')).const_mul
        ((p x v)ᴴ)
      simpa using h
    have hz : (p x v)ᴴ * (a x v - a x v) = 0 := by simp
    have h := berryMatrix_deriv_mul_of_zero (fun y => (p x v)ᴴ * (a x v - a y v))
      (fun y => p y v) x (-((p x v)ᴴ * da x v)) hf hz hg
    simpa [F, G, neg_mul] using h
  have hi := berryMatrix_centered_interval_deriv F G P x s u C hu.1 hPnhds hFcont
    hGcont hbound hFderiv
  have hd := hi.const_mul (p x u)
  have heq : ∀ᶠ y in nhds x, p x u * (∫ v in s..u, F y v) = p y u - p x u := by
    filter_upwards [hPnhds] with y hy
    symm
    exact berryMatrix_transport_duhamel (p x) (p y) (a x) (a y) (haslice x hxP)
      (haslice y hy) (hp x hxP) (hp y hy) (hskew x hxP) (hpstart x hxP)
      (hpstart y hy) (hpunit x hxP) u hu
  have hd' : HasDerivAt (fun y => p y u - p x u) (p x u * ∫ v in s..u, G v) x :=
    hd.congr_of_eventuallyEq (heq.mono (fun _ h => h.symm))
  have hd'' := hd'.add_const (p x u)
  simpa [F, G, intervalIntegral.integral_neg, mul_neg] using hd''

/-- The parameter derivative exists and satisfies the linearized transport
equation, including full derivatives at the interval endpoints. -/
theorem berryMatrix_transport_parameter_variation {n : ℕ}
    (p a da : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    {l r s t x : ℝ} (hst : s ≤ t) (hx : x ∈ Set.Ioo l r)
    (ha : ContinuousOn (fun z : ℝ × ℝ => a z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc s t))
    (hda : ContinuousOn (fun z : ℝ × ℝ => da z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc s t))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t,
      HasDerivAt (fun y => a y u) (da φ u) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ s = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t,
      HasDerivAt (p φ) (-(a φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t, (a φ u)ᴴ = -a φ u)
    (hpunit : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t,
      p φ u * (p φ u)ᴴ = 1) :
    ∃ q : ℝ → Matrix (Fin n) (Fin n) ℂ, q s = 0 ∧
      ∀ u ∈ Set.Icc s t,
        HasDerivAt (fun φ => p φ u) (q u) x ∧
        HasDerivAt q (-(da x u * p x u) - a x u * q u) u := by
  have hxP : x ∈ Set.Icc l r := ⟨hx.1.le, hx.2.le⟩
  have hdslice : ContinuousOn (da x) (Set.Icc s t) :=
    hda.comp (continuousOn_const.prodMk continuousOn_id)
      (fun u hu => show (x, u) ∈ Set.Icc l r ×ˢ Set.Icc s t from ⟨hxP, hu⟩)
  obtain ⟨q, hqstart, hq, hqformula⟩ :=
    berryMatrix_transport_variation_solution (p x) (a x) (da x) hst
      hdslice (hp x hxP) (hpunit x hxP)
  refine ⟨q, hqstart, ?_⟩
  intro u hu
  refine ⟨?_, hq u hu⟩
  rw [hqformula u hu]
  exact berryMatrix_transport_parameter_deriv p a da hst hx ha hda haderiv hpstart
    hp hskew hpunit u hu

/-- The based holonomy has the curvature-variation formula without assuming
a separate longitude derivative or mixed transport equation. -/
theorem berryMatrix_constructed_transport_curvature_variation {n : ℕ}
    (p au av duAv dvAu : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    {l r x : ℝ} (h0 : (0 : ℝ) ∈ Set.Icc l r) (hx : x ∈ Set.Ioo l r)
    (ha : ContinuousOn (fun z : ℝ × ℝ => au z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hda : ContinuousOn (fun z : ℝ × ℝ => dvAu z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (fun y => au y u) (dvAu φ u) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ (-1) = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      (au φ u)ᴴ = -au φ u)
    (hpunit : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      p φ u * (p φ u)ᴴ = 1)
    (hdu : ContinuousOn (duAv x) (Set.Icc (-1 : ℝ) 1))
    (hb : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt (av x) (duAv x u) u)
    (hpoles : av x (-1) = 0 ∧ av x 1 = 0) :
    ∃ q : ℝ → Matrix (Fin n) (Fin n) ℂ, q (-1) = 0 ∧
      HasDerivAt (fun y => (p 0 1)ᴴ * p y 1) ((p 0 1)ᴴ * q 1) x ∧
      ((p 0 1)ᴴ * p x 1)ᴴ * ((p 0 1)ᴴ * q 1) =
        ∫ u in (-1 : ℝ)..1,
          (p x u)ᴴ * (duAv x u - dvAu x u + au x u * av x u - av x u * au x u) *
            p x u := by
  have hxP : x ∈ Set.Icc l r := ⟨hx.1.le, hx.2.le⟩
  obtain ⟨q, hqstart, hq⟩ :=
    berryMatrix_transport_parameter_variation p au dvAu (by norm_num) hx ha hda haderiv
      hpstart hp hskew hpunit
  have href : p 0 1 * (p 0 1)ᴴ = 1 := hpunit 0 h0 1 (by norm_num)
  have hvelocity :
      ((p 0 1)ᴴ * p x 1)ᴴ * ((p 0 1)ᴴ * q 1) = (p x 1)ᴴ * q 1 := by
    rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
    calc
      _ = (p x 1)ᴴ * (p 0 1 * (p 0 1)ᴴ) * q 1 := by noncomm_ring
      _ = _ := by simp [href]
  have hend : ((p 0 1)ᴴ * p x 1)ᴴ * ((p 0 1)ᴴ * q 1) =
      ((p x 1)ᴴ * av x 1 * p x 1 + (p x 1)ᴴ * q 1) -
        ((p x (-1))ᴴ * av x (-1) * p x (-1) + (p x (-1))ᴴ * q (-1)) := by
    simpa [hpoles.1, hpoles.2, hqstart] using hvelocity
  have hpcont : ContinuousOn (p x) (Set.Icc (-1 : ℝ) 1) :=
    HasDerivAt.continuousOn (hp x hxP)
  have havcont : ContinuousOn (av x) (Set.Icc (-1 : ℝ) 1) := HasDerivAt.continuousOn hb
  have hacont : ContinuousOn (au x) (Set.Icc (-1 : ℝ) 1) :=
    ha.comp (continuousOn_const.prodMk continuousOn_id)
      (fun u hu => show (x, u) ∈ Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1 from ⟨hxP, hu⟩)
  have hdcont : ContinuousOn (dvAu x) (Set.Icc (-1 : ℝ) 1) :=
    hda.comp (continuousOn_const.prodMk continuousOn_id)
      (fun u hu => show (x, u) ∈ Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1 from ⟨hxP, hu⟩)
  have hfcont : ContinuousOn (fun u => (p x u)ᴴ *
      (duAv x u - dvAu x u + au x u * av x u - av x u * au x u) * p x u)
      (Set.Icc (-1 : ℝ) 1) :=
    (hpcont.star.mul (((hdu.sub hdcont).add (hacont.mul havcont)).sub
      (havcont.mul hacont))).mul hpcont
  have hcurv : IntervalIntegrable (fun u => (p x u)ᴴ *
      (duAv x u - dvAu x u + au x u * av x u - av x u * au x u) * p x u)
      MeasureTheory.volume (-1) 1 := by
    apply ContinuousOn.intervalIntegrable
    simpa [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] using hfcont
  have hv := berryLocal_holonomy_variation_integral (fun u => (p x u)ᴴ) (p x) q
    (au x) (av x) (duAv x) (dvAu x)
    (fun u hu => berryMatrix_adjoint_transport_deriv (p x) (au x) u
      (hp x hxP u (by simpa using hu)) (hskew x hxP u (by simpa using hu)))
    (fun u hu => hp x hxP u (by simpa using hu))
    (fun u hu => (hq u (by simpa using hu)).2)
    (fun u hu => hb u (by simpa using hu)) hcurv
  refine ⟨q, hqstart, ?_, ?_⟩
  · exact ((hq 1 (by norm_num)).1).const_mul ((p 0 1)ᴴ)
  · exact hend.trans hv.symm

end

/-- The Frobenius squared norm is the sum of squared action norms on any
orthonormal basis. -/
theorem berryFrobenius_norm_sq_on_frame {n : ℕ}
    (A : Matrix (Fin n) (Fin n) ℂ)
    (b : OrthonormalBasis (Fin n) ℂ (EuclideanSpace ℂ (Fin n))) :
    ‖A‖ ^ 2 = ∑ i, ‖(Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℂ) A) (b i)‖ ^ 2 := by
  let e := Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℂ)
  let T := e (Aᴴ * A)
  have htrace : LinearMap.trace ℂ (EuclideanSpace ℂ (Fin n)) T.toLinearMap =
      Matrix.trace (Aᴴ * A) := by
    change LinearMap.trace ℂ (EuclideanSpace ℂ (Fin n))
      (Matrix.toEuclideanLin (𝕜 := ℂ) (Aᴴ * A)) = _
    rw [Matrix.toEuclideanLin_eq_toLin_orthonormal]
    exact Matrix.trace_toLin_eq _ _
  have hsum : Matrix.trace (Aᴴ * A) =
      ∑ i, (‖(e A) (b i)‖ : ℂ) ^ 2 := by
    rw [← htrace, LinearMap.trace_eq_sum_inner _ b]
    apply Finset.sum_congr rfl
    intro i _
    change ⟪b i, (e (Aᴴ * A)) (b i)⟫_ℂ = _
    have hstar : e Aᴴ = star (e A) := map_star e A
    rw [map_mul, hstar]
    change ⟪b i, (ContinuousLinearMap.adjoint (e A)) ((e A) (b i))⟫_ℂ = _
    rw [ContinuousLinearMap.adjoint_inner_right, inner_self_eq_norm_sq_to_K]
    rfl
  rw [berryFrobenius_norm_sq_trace, hsum]
  change Complex.reAddGroupHom (∑ i, (‖(e A) (b i)‖ : ℂ) ^ 2) = _
  simp only [map_sum, ← Complex.ofReal_pow, Complex.coe_reAddGroupHom, Complex.ofReal_re]
  rfl

/-- Any unit vector in the 432-dimensional carrier extends to an
orthonormal frame. -/
theorem berryMatrix_unit_vector_frame (v : EuclideanSpace ℂ (Fin 432)) (hv : ‖v‖ = 1) :
    ∃ b : OrthonormalBasis (Fin 432) ℂ (EuclideanSpace ℂ (Fin 432)), b 0 = v := by
  classical
  let s : Set (Fin 432) := {0}
  let f : Fin 432 → EuclideanSpace ℂ (Fin 432) := fun _ => v
  have ho : Orthonormal ℂ (s.domRestrict f) := by
    rw [orthonormal_iff_ite]
    intro i j
    have hij : i = j := Subsingleton.elim i j
    subst j
    simp [f, Set.domRestrict, inner_self_eq_norm_sq_to_K, hv]
  obtain ⟨b, hb⟩ := ho.exists_orthonormalBasis_extension_of_card_eq
    (Module.finrank_eq_card_basis (EuclideanSpace.basisFun (Fin 432) ℂ).toBasis)
  exact ⟨b, hb 0 (by simp [s])⟩

/-- A nontrivial determinant loop has an orthonormal frame whose first
vector reaches its antipode. -/
theorem berryMatrix_nontrivial_det_antipodal_frame
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hdet : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1))) :
    ∃ (t : unitInterval) (b : OrthonormalBasis (Fin 432) ℂ (EuclideanSpace ℂ (Fin 432))),
      (Matrix.toEuclideanCLM (n := Fin 432) (𝕜 := ℂ)
        (γ t : Matrix (Fin 432) (Fin 432) ℂ)) (b 0) = -b 0 := by
  obtain ⟨t, raw, hraw, hcut⟩ := unitaryMatrixLoop_nontrivial_det_has_antipode γ hdet
  let w : EuclideanSpace ℂ (Fin 432) := WithLp.toLp 2 raw
  have hw : w ≠ 0 := by
    intro h
    apply hraw
    have h' := congrArg WithLp.ofLp h
    simpa [w] using h'
  let v : EuclideanSpace ℂ (Fin 432) := ‖w‖⁻¹ • w
  have hv : ‖v‖ = 1 := by
    dsimp [v]
    rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr (norm_nonneg w)),
      inv_mul_cancel₀ (norm_ne_zero_iff.mpr hw)]
  have hwcut : (Matrix.toEuclideanCLM (n := Fin 432) (𝕜 := ℂ)
      (γ t : Matrix (Fin 432) (Fin 432) ℂ)) w = -w := by
    simp [w, hcut, Matrix.toEuclideanCLM_toLp]
  obtain ⟨b, hb⟩ := berryMatrix_unit_vector_frame v hv
  refine ⟨t, b, ?_⟩
  rw [hb]
  dsimp [v]
  change (Matrix.toEuclideanCLM (n := Fin 432) (𝕜 := ℂ)
    (γ t : Matrix (Fin 432) (Fin 432) ℂ)).restrictScalars ℝ (‖w‖⁻¹ • w) = _
  rw [map_smul]
  change ‖w‖⁻¹ • (Matrix.toEuclideanCLM (n := Fin 432) (𝕜 := ℂ)
    (γ t : Matrix (Fin 432) (Fin 432) ℂ)) w = _
  rw [hwcut, smul_neg]

/-- The left-trivialized velocity of a unitary path has the same speed. -/
theorem berryMatrix_left_trivialized_speed {n : ℕ}
    (u : unitary (Matrix (Fin n) (Fin n) ℂ)) (d : Matrix (Fin n) (Fin n) ℂ) :
    ‖(u : Matrix (Fin n) (Fin n) ℂ)ᴴ * d‖ = ‖d‖ := by
  apply berryFrobenius_unitary_left_mul
  simp only [Matrix.conjTranspose_conjTranspose]
  exact (Unitary.mem_iff.mp u.property).2

/-- Matrix action on a fixed vector as a real continuous linear map. -/
def berryMatrix_actionCLM {n : ℕ} (v : EuclideanSpace ℂ (Fin n)) :
    Matrix (Fin n) (Fin n) ℂ →L[ℝ] EuclideanSpace ℂ (Fin n) :=
  LinearMap.toContinuousLinearMap
    ((((LinearMap.applyₗ (R := ℂ)) v).comp
      (Matrix.toEuclideanLin (𝕜 := ℂ) (m := Fin n) (n := Fin n)).toLinearMap).restrictScalars ℝ)

theorem berryMatrix_actionCLM_apply {n : ℕ}
    (v : EuclideanSpace ℂ (Fin n)) (A : Matrix (Fin n) (Fin n) ℂ) :
    berryMatrix_actionCLM v A = (Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℂ) A) v := rfl

/-- Every point of an affine reparametrization of a unitary path is unitary. -/
theorem berryMatrix_path_mem_unitary {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (M : ℝ → Matrix (Fin n) (Fin n) ℂ) {a b : ℝ} (hab : a < b)
    (hpath : ∀ t : unitInterval,
      M (a + (b - a) * t) = (γ t : Matrix (Fin n) (Fin n) ℂ))
    {s : ℝ} (hs : s ∈ Set.Icc a b) : M s ∈ unitary (Matrix (Fin n) (Fin n) ℂ) := by
  have hspan : 0 < b - a := sub_pos.mpr hab
  let t : unitInterval := ⟨(s - a) / (b - a),
    ⟨div_nonneg (sub_nonneg.mpr hs.1) hspan.le,
      (div_le_one₀ hspan).2 (by linarith [hs.2])⟩⟩
  have heq : a + (b - a) * t = s := by
    dsimp [t]
    field_simp
    ring
  rw [← heq, hpath t]
  exact (γ t).property

/-- A differentiable based matrix loop with nontrivial determinant has
Frobenius length at least `2π`. -/
theorem berryMatrix_nontrivial_det_loop_length {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hdet : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)))
    (M velocity : ℝ → Matrix (Fin n) (Fin n) ℂ) {a b : ℝ} (hab : a < b)
    (hpath : ∀ t : unitInterval,
      M (a + (b - a) * t) = (γ t : Matrix (Fin n) (Fin n) ℂ))
    (hM : ContinuousOn M (Set.Icc a b))
    (hvelocity : Continuous velocity)
    (hderiv : ∀ t ∈ Set.Ioo a b, HasDerivAt M (velocity t) t) :
    2 * Real.pi ≤ ∫ t in a..b, ‖velocity t‖ := by
  obtain ⟨t, raw, hraw, hcut⟩ := unitaryMatrixLoop_nontrivial_det_has_antipode γ hdet
  let w : EuclideanSpace ℂ (Fin n) := WithLp.toLp 2 raw
  have hw : w ≠ 0 := by
    intro h
    apply hraw
    have h' := congrArg WithLp.ofLp h
    simpa [w] using h'
  let v : EuclideanSpace ℂ (Fin n) := ‖w‖⁻¹ • w
  have hv : ‖v‖ = 1 := by
    dsimp [v]
    rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr (norm_nonneg w)),
      inv_mul_cancel₀ (norm_ne_zero_iff.mpr hw)]
  let x : ℝ → EuclideanSpace ℂ (Fin n) := fun s => berryMatrix_actionCLM v (M s)
  let dx : ℝ → EuclideanSpace ℂ (Fin n) := fun s => berryMatrix_actionCLM v (velocity s)
  let : InnerProductSpace ℝ (EuclideanSpace ℂ (Fin n)) :=
    InnerProductSpace.rclikeToReal ℂ _
  have hspan : 0 < b - a := sub_pos.mpr hab
  let t' : ℝ := a + (b - a) * t
  have hat : a ≤ t' := by
    dsimp [t']
    have h := mul_nonneg hspan.le t.property.1
    linarith
  have htb : t' ≤ b := by
    dsimp [t']
    have h := mul_le_mul_of_nonneg_left t.property.2 hspan.le
    linarith
  have hwcut : (Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℂ)
      (γ t : Matrix (Fin n) (Fin n) ℂ)) w = -w := by
    simp [w, hcut, Matrix.toEuclideanCLM_toLp]
  have hvcut : berryMatrix_actionCLM v (γ t : Matrix (Fin n) (Fin n) ℂ) = -v := by
    rw [berryMatrix_actionCLM_apply]
    dsimp [v]
    change (Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℂ)
      (γ t : Matrix (Fin n) (Fin n) ℂ)).restrictScalars ℝ (‖w‖⁻¹ • w) = _
    rw [map_smul]
    change ‖w‖⁻¹ • (Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℂ)
      (γ t : Matrix (Fin n) (Fin n) ℂ)) w = _
    rw [hwcut, smul_neg]
  have hxzero : x a = v := by
    have h : M a = 1 := by simpa using hpath 0
    simp [x, h, berryMatrix_actionCLM_apply]
  have hxone : x b = v := by
    have h : M b = 1 := by simpa using hpath 1
    simp [x, h, berryMatrix_actionCLM_apply]
  have hxt : x t' = -v := by
    simpa [x, t', hpath t] using hvcut
  have hunit : ∀ s ∈ Set.Icc a b, ‖x s‖ = 1 := by
    intro s hs
    let u : unitary (Matrix (Fin n) (Fin n) ℂ) :=
      ⟨M s, berryMatrix_path_mem_unitary γ M hab hpath hs⟩
    change ‖berryMatrix_actionCLM v u‖ = 1
    rw [berryMatrix_actionCLM_apply, berryMatrix_unitary_action_norm, hv]
  have hcont : ContinuousOn x (Set.Icc a b) :=
    (berryMatrix_actionCLM v).continuous.comp_continuousOn hM
  have hd : ∀ s ∈ Set.Ioo a b, HasDerivAt x (dx s) s := by
    intro s hs
    exact (berryMatrix_actionCLM v).hasFDerivAt.comp_hasDerivAt s (hderiv s hs)
  have hdxcont : Continuous dx := (berryMatrix_actionCLM v).continuous.comp hvelocity
  have hlen := sphere_antipodal_loop_length x dx hat htb hcont
    hunit hd (hdxcont.norm.intervalIntegrable _ _) (by rw [hxt, hxzero])
    (by rw [hxone, hxzero])
  have hcmp : ∀ s ∈ Set.Icc a b, ‖dx s‖ ≤ ‖velocity s‖ := by
    intro s _
    simpa [dx, berryMatrix_actionCLM_apply, hv] using berryMatrix_action_norm_le (velocity s) v
  have hi := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume)
    hab.le (hdxcont.norm.intervalIntegrable _ _)
    (hvelocity.norm.intervalIntegrable _ _) hcmp
  linarith

/-- The curvature energy is at least `π` when the stated holonomy-variation
identity holds and the determinant loop is non-nullhomotopic. -/
theorem berryMatrix_energy_from_nontrivial_det_loop {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hdet : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)))
    (M dM velocity : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hpath : ∀ t : unitInterval,
      M ((2 * Real.pi) * t) = (γ t : Matrix (Fin n) (Fin n) ℂ))
    (hM : ContinuousOn M (Set.Icc (0 : ℝ) (2 * Real.pi)))
    (hdM : Continuous dM)
    (hvelocity : Continuous velocity)
    (hderiv : ∀ t ∈ Set.Ioo (0 : ℝ) (2 * Real.pi),
      HasDerivAt M (dM t) t)
    (hvelocityeq : ∀ t ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity t = (M t)ᴴ * dM t)
    (curvature transport : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hf : ∀ φ, Continuous (fun u => (transport φ u)ᴴ * curvature φ u * transport φ u))
    (houter : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi))
    (hvar : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity φ = ∫ u in (-1 : ℝ)..1, (transport φ u)ᴴ * curvature φ u * transport φ u)
    (hu : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ u ∈ Set.Icc (-1 : ℝ) 1, transport φ u * (transport φ u)ᴴ = 1) :
    Real.pi ≤ ∫ φ in (0 : ℝ)..(2 * Real.pi),
      ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2 := by
  have hl := berryMatrix_nontrivial_det_loop_length γ hdet M dM
    (a := 0) (b := 2 * Real.pi) (by positivity)
    (by simpa using hpath) hM hdM hderiv
  have heq : (∫ t in (0 : ℝ)..(2 * Real.pi), ‖dM t‖) =
      ∫ t in (0 : ℝ)..(2 * Real.pi), ‖velocity t‖ := by
    apply intervalIntegral.integral_congr
    intro t ht
    have ht' : t ∈ Set.Icc (0 : ℝ) (2 * Real.pi) := by
      simpa [Set.uIcc_of_le (by positivity : (0 : ℝ) ≤ 2 * Real.pi)] using ht
    let u : unitary (Matrix (Fin n) (Fin n) ℂ) :=
      ⟨M t, berryMatrix_path_mem_unitary γ M
        (a := 0) (b := 2 * Real.pi) (by positivity) (by simpa using hpath) ht'⟩
    change ‖dM t‖ = ‖velocity t‖
    rw [hvelocityeq t ht']
    exact (berryMatrix_left_trivialized_speed u (dM t)).symm
  rw [heq] at hl
  exact berryMatrix_energy_from_holonomy curvature transport velocity hf hvelocity
    houter hvar hu hl

/-- A central midpoint forces a strict energy gap under the explicit
holonomy-variation and regularity hypotheses, including off-diagonal curvature. -/
theorem berryMatrix_central_energy_strict_from_nontrivial_det_loop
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
    (hf : ∀ φ, Continuous (fun u => (transport φ u)ᴴ * curvature φ u * transport φ u))
    (houter : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi))
    (hvar : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity φ = ∫ u in (-1 : ℝ)..1, (transport φ u)ᴴ * curvature φ u * transport φ u)
    (hu : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ u ∈ Set.Icc (-1 : ℝ) 1, transport φ u * (transport φ u)ᴴ = 1) :
    Real.pi + Real.pi * (431 / 432) <
      ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2 := by
  obtain ⟨t, b, hcut⟩ := berryMatrix_nontrivial_det_antipodal_frame γ hdet
  let t' : ℝ := (2 * Real.pi) * t
  have ht : t' ∈ Set.Icc (0 : ℝ) (2 * Real.pi) := by
    constructor
    · exact mul_nonneg (by positivity) t.property.1
    · have h := mul_le_mul_of_nonneg_left t.property.2 (by positivity : 0 ≤ 2 * Real.pi)
      simpa [t'] using h
  let x : Fin 432 → ℝ → EuclideanSpace ℂ (Fin 432) :=
    fun i s => berryMatrix_actionCLM (b i) (M s)
  let dx : Fin 432 → ℝ → EuclideanSpace ℂ (Fin 432) :=
    fun i s => berryMatrix_actionCLM (b i) (dM s)
  let : InnerProductSpace ℝ (EuclideanSpace ℂ (Fin 432)) :=
    InnerProductSpace.rclikeToReal ℂ _
  have hx : ∀ i, ContinuousOn (x i) (Set.Icc (0 : ℝ) (2 * Real.pi)) :=
    fun i => (berryMatrix_actionCLM (b i)).continuous.comp_continuousOn hM
  have hunit : ∀ i s, s ∈ Set.Icc (0 : ℝ) (2 * Real.pi) → ‖x i s‖ = 1 := by
    intro i s hs
    let u : unitary (Matrix (Fin 432) (Fin 432) ℂ) :=
      ⟨M s, berryMatrix_path_mem_unitary γ M
        (a := 0) (b := 2 * Real.pi) (by positivity) (by simpa using hpath) hs⟩
    change ‖berryMatrix_actionCLM (b i) u‖ = 1
    rw [berryMatrix_actionCLM_apply, berryMatrix_unitary_action_norm, b.norm_eq_one]
  have hdx : ∀ i, Continuous (dx i) :=
    fun i => (berryMatrix_actionCLM (b i)).continuous.comp hdM
  have hderiv' : ∀ i s, s ∈ Set.Ioo (0 : ℝ) (2 * Real.pi) →
      HasDerivAt (x i) (dx i s) s := by
    intro i s hs
    exact (berryMatrix_actionCLM (b i)).hasFDerivAt.comp_hasDerivAt s (hderiv s hs)
  have hstart : ∀ i, x i 0 = b i := by
    have h : M 0 = 1 := by simpa using hpath 0
    intro i
    simp [x, h, berryMatrix_actionCLM_apply]
  have hend : ∀ i, x i (2 * Real.pi) = b i := by
    have h : M (2 * Real.pi) = 1 := by simpa using hpath 1
    intro i
    simp [x, h, berryMatrix_actionCLM_apply]
  have hangle : ∀ i, Real.arccos ⟪b i, x i Real.pi⟫_ℝ = Real.pi / 432 := by
    intro i
    have hm : x i Real.pi =
        Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • b i := by
      change berryMatrix_actionCLM (b i) (M Real.pi) = _
      rw [berryMatrix_actionCLM_apply, hmid, map_smul, map_one]
      rfl
    rw [hm, real_inner_eq_re_inner ℂ]
    exact sphere_central_phase_angle (b i) (b.norm_eq_one i) (Real.pi / 432)
      (by positivity) (by linarith [Real.pi_pos])
  have hcut' : x 0 t' = -b 0 := by
    simpa [x, t', hpath t, berryMatrix_actionCLM_apply] using hcut
  have hspeed : ∀ s ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      (∑ i, ‖dx i s‖ ^ 2) ≤ 2 * ∫ u in (-1 : ℝ)..1, ‖curvature s u‖ ^ 2 := by
    intro s hs
    have hsum : (∑ i, ‖dx i s‖ ^ 2) = ‖dM s‖ ^ 2 := by
      simpa [dx, berryMatrix_actionCLM_apply] using
        (berryFrobenius_norm_sq_on_frame (dM s) b).symm
    let u : unitary (Matrix (Fin 432) (Fin 432) ℂ) :=
      ⟨M s, berryMatrix_path_mem_unitary γ M
        (a := 0) (b := 2 * Real.pi) (by positivity) (by simpa using hpath) hs⟩
    have hsamed : ‖velocity s‖ = ‖dM s‖ := by
      rw [hvelocityeq s hs]
      exact berryMatrix_left_trivialized_speed u (dM s)
    rw [hsum, ← hsamed, hvar s hs]
    have h := berryMeridian_vector_flux_bound
      (fun z => (transport s z)ᴴ * curvature s z * transport s z) (hf s)
    have heq : (∫ z in (-1 : ℝ)..1,
        ‖(transport s z)ᴴ * curvature s z * transport s z‖ ^ 2) =
        ∫ z in (-1 : ℝ)..1, ‖curvature s z‖ ^ 2 := by
      apply intervalIntegral.integral_congr
      intro z hz
      have hz' : z ∈ Set.Icc (-1 : ℝ) 1 := by
        simpa [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] using hz
      change ‖(transport s z)ᴴ * curvature s z * transport s z‖ ^ 2 =
        ‖curvature s z‖ ^ 2
      rw [berryFrobenius_unitary_conjugation (transport s z) (curvature s z) (hu s hs z hz')]
    rwa [heq] at h
  exact sphere_frame_central_energy_strict 0 x dx (fun i => b i) t' ht
    b.norm_eq_one hx hunit hderiv' hdx hstart hend hangle hcut'
    (fun s => ∫ u in (-1 : ℝ)..1, ‖curvature s u‖ ^ 2) houter hspeed

/-- The non-strict central gap follows from the strict gap. -/
theorem berryMatrix_central_energy_from_nontrivial_det_loop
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
    (hf : ∀ φ, Continuous (fun u => (transport φ u)ᴴ * curvature φ u * transport φ u))
    (houter : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi))
    (hvar : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity φ = ∫ u in (-1 : ℝ)..1, (transport φ u)ᴴ * curvature φ u * transport φ u)
    (hu : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ u ∈ Set.Icc (-1 : ℝ) 1, transport φ u * (transport φ u)ᴴ = 1) :
    Real.pi + Real.pi * (431 / 432) ≤
      ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2 :=
  (berryMatrix_central_energy_strict_from_nontrivial_det_loop γ hdet M dM velocity
    hpath hM hdM hderiv hvelocityeq hmid curvature transport hf houter hvar hu).le

/-- The central energy gap from explicit non-Abelian local transport
equations, including the curvature commutator. -/
theorem berryMatrix_central_energy_from_local_connection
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
    (p q au av duAv dvAu : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hf : ∀ φ, Continuous (fun u => (p φ u)ᴴ *
      (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u) * p φ u))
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
    Real.pi + Real.pi * (431 / 432) ≤
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
        ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2 := by
  apply berryMatrix_central_energy_from_nontrivial_det_loop γ hdet M dM velocity
    hpath hM hdM hderiv hvelocityeq hmid
    (fun φ u => duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)
    p hf houter
  · intro φ hφ
    exact (berryMatrix_local_connection_variation (p φ) (q φ) (au φ) (av φ)
      (duAv φ) (dvAu φ) (velocity φ) (hf φ) (hp φ hφ) (hskew φ hφ)
      (hq φ hφ) (hb φ hφ) (hstart φ hφ) (hend φ hφ)).1
  · intro φ hφ u hu
    exact berryMatrix_transport_unitary (p φ) (au φ) (hp φ hφ) (hskew φ hφ)
      (hstart φ hφ) u hu

/-- Unrestricted energy lower bound from nonzero clutching winding and the
stated local lune transport equations. -/
theorem berryMatrix_energy_from_lune_transport {n : ℕ}
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] {x : X} {y : Y}
    (boundaryNorth : Path x x) (boundarySouth : Path y y)
    (north : C(X, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (south : C(Y, unitary (Matrix (Fin n) (Fin n) ℂ)))
    {g : unitary (Matrix (Fin n) (Fin n) ℂ)} (transition : Path g g)
    (hwind : unitaryMatrixDetLoopWinding (basedLoop_normalize transition) ≠ 0)
    (p q au av duAv dvAu : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hfactor : ∀ t : unitInterval, p ((2 * Real.pi) * t) 1 =
      ((north (boundaryNorth t) * transition t * south (boundarySouth t) :
        unitary (Matrix (Fin n) (Fin n) ℂ)) : Matrix (Fin n) (Fin n) ℂ))
    (hM : ContinuousOn (fun s => (p 0 1)ᴴ * p s 1) (Set.Icc (0 : ℝ) (2 * Real.pi)))
    (hdM : Continuous (fun s => (p 0 1)ᴴ * q s 1))
    (hvelocity : Continuous (fun s => ((p 0 1)ᴴ * p s 1)ᴴ * ((p 0 1)ᴴ * q s 1)))
    (hf : ∀ φ, Continuous (fun u => (p φ u)ᴴ *
      (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u) * p φ u))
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
    (hstart : ∀ s, p s (-1) = 1)
    (hderiv : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      HasDerivAt (fun s => p s 1) (q φ 1) φ)
    (hstartDeriv : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      HasDerivAt (fun s => p s (-1)) (q φ (-1)) φ)
    (hpoles : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      av φ (-1) = 0 ∧ av φ 1 = 0) :
    Real.pi ≤ ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
      ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2 := by
  let γ := basedLoop_normalizeLeft
    (((boundaryNorth.map north.continuous).mul transition).mul
      (boundarySouth.map south.continuous))
  have hdet : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)) := by
    apply unitaryMatrixLoop_nontrivial_det_of_winding γ
    change unitaryComplexLoopWinding (unitaryMatrixDetLoop γ) ≠ 0
    rw [unitaryMatrixDetLoop_normalizeLeft_eq_right]
    change unitaryMatrixDetLoopWinding
      (basedLoop_normalize (((boundaryNorth.map north.continuous).mul transition).mul
        (boundarySouth.map south.continuous))) ≠ 0
    rw [berryMatrix_detWinding_of_normalized_transport]
    exact hwind
  have hzero : (0 : ℝ) ∈ Set.Icc 0 (2 * Real.pi) := ⟨le_rfl, by positivity⟩
  have href : p 0 1 * (p 0 1)ᴴ = 1 :=
    berryMatrix_transport_unitary (p 0) (au 0) (hp 0 hzero) (hskew 0 hzero)
      (hstart 0) 1 (by norm_num)
  have hlune (φ : ℝ) (hφ : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi)) :=
    berryMatrix_lune_derivative_and_endpoint p q av φ href (hderiv φ hφ)
      hstart (hstartDeriv φ hφ) (hpoles φ hφ)
  have hpath : ∀ t : unitInterval, (p 0 1)ᴴ * p ((2 * Real.pi) * t) 1 =
      (γ t : Matrix (Fin n) (Fin n) ℂ) :=
    berryMatrix_lune_path_of_transport_factorization boundaryNorth boundarySouth north south
      transition (fun s => p s 1) hfactor
  apply berryMatrix_energy_from_nontrivial_det_loop γ hdet
    (fun s => (p 0 1)ᴴ * p s 1) (fun s => (p 0 1)ᴴ * q s 1)
    (fun s => ((p 0 1)ᴴ * p s 1)ᴴ * ((p 0 1)ᴴ * q s 1))
    hpath hM hdM hvelocity ?_ (fun _ _ => rfl)
    (fun φ u => duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)
    p hf houter ?_ ?_
  · intro φ hφ
    exact (hlune φ ⟨hφ.1.le, hφ.2.le⟩).1
  · intro φ hφ
    exact (berryMatrix_local_connection_variation (p φ) (q φ) (au φ) (av φ)
      (duAv φ) (dvAu φ) _ (hf φ) (hp φ hφ) (hskew φ hφ) (hq φ hφ) (hb φ hφ)
      (hstart φ) (hlune φ hφ).2).1
  · intro φ hφ u hu
    exact berryMatrix_transport_unitary (p φ) (au φ) (hp φ hφ) (hskew φ hφ)
      (hstart φ) u hu

/-- Central energy gap for a lune loop factored through a nonzero-winding
clutching transition and two disk-extendable unitary chart transports. -/
theorem berryMatrix_central_energy_from_lune_transport
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] {x : X} {y : Y}
    (boundaryNorth : Path x x) (boundarySouth : Path y y)
    (north : C(X, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (south : C(Y, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    {g : unitary (Matrix (Fin 432) (Fin 432) ℂ)} (transition : Path g g)
    (hwind : unitaryMatrixDetLoopWinding (basedLoop_normalize transition) ≠ 0)
    (p q au av duAv dvAu : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hfactor : ∀ t : unitInterval, p ((2 * Real.pi) * t) 1 =
      ((north (boundaryNorth t) * transition t * south (boundarySouth t) :
        unitary (Matrix (Fin 432) (Fin 432) ℂ)) : Matrix (Fin 432) (Fin 432) ℂ))
    (hM : ContinuousOn (fun s => (p 0 1)ᴴ * p s 1) (Set.Icc (0 : ℝ) (2 * Real.pi)))
    (hdM : Continuous (fun s => (p 0 1)ᴴ * q s 1))
    (hmid : (p 0 1)ᴴ * p Real.pi 1 =
      Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1)
    (hf : ∀ φ, Continuous (fun u => (p φ u)ᴴ *
      (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u) * p φ u))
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
    (hstart : ∀ s, p s (-1) = 1)
    (hderiv : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      HasDerivAt (fun s => p s 1) (q φ 1) φ)
    (hstartDeriv : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      HasDerivAt (fun s => p s (-1)) (q φ (-1)) φ)
    (hpoles : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      av φ (-1) = 0 ∧ av φ 1 = 0) :
    Real.pi + Real.pi * (431 / 432) ≤
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
        ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2 := by
  let γ := basedLoop_normalizeLeft
    (((boundaryNorth.map north.continuous).mul transition).mul
      (boundarySouth.map south.continuous))
  have hdet : ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)) := by
    apply unitaryMatrixLoop_nontrivial_det_of_winding γ
    change unitaryComplexLoopWinding (unitaryMatrixDetLoop γ) ≠ 0
    rw [unitaryMatrixDetLoop_normalizeLeft_eq_right]
    change unitaryMatrixDetLoopWinding
      (basedLoop_normalize (((boundaryNorth.map north.continuous).mul transition).mul
        (boundarySouth.map south.continuous))) ≠ 0
    rw [berryMatrix_detWinding_of_normalized_transport]
    exact hwind
  have hzero : (0 : ℝ) ∈ Set.Icc 0 (2 * Real.pi) := ⟨le_rfl, by positivity⟩
  have href : p 0 1 * (p 0 1)ᴴ = 1 :=
    berryMatrix_transport_unitary (p 0) (au 0) (hp 0 hzero) (hskew 0 hzero)
      (hstart 0) 1 (by norm_num)
  have hlune (φ : ℝ) (hφ : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi)) :=
    berryMatrix_lune_derivative_and_endpoint p q av φ href (hderiv φ hφ)
      hstart (hstartDeriv φ hφ) (hpoles φ hφ)
  have hpath : ∀ t : unitInterval, (p 0 1)ᴴ * p ((2 * Real.pi) * t) 1 =
      (γ t : Matrix (Fin 432) (Fin 432) ℂ) :=
    berryMatrix_lune_path_of_transport_factorization boundaryNorth boundarySouth north south
      transition (fun s => p s 1) hfactor
  apply berryMatrix_central_energy_from_local_connection γ hdet
    (fun s => (p 0 1)ᴴ * p s 1) (fun s => (p 0 1)ᴴ * q s 1)
    (fun s => ((p 0 1)ᴴ * p s 1)ᴴ * ((p 0 1)ᴴ * q s 1))
    hpath hM hdM ?_ (fun _ _ => rfl) hmid p q au av duAv dvAu hf houter
    hp hskew hq hb (fun φ _ => hstart φ) ?_
  · intro φ hφ
    exact (hlune φ ⟨hφ.1.le, hφ.2.le⟩).1
  · intro φ hφ
    exact (hlune φ hφ).2

section
local instance (n : ℕ) : TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

theorem berryContinuous_rectangle_extension
    {E : Type*} [TopologicalSpace E]
    (f : ℝ → ℝ → E) {l r s t : ℝ} (hlr : l ≤ r) (hst : s ≤ t)
    (hf : ContinuousOn (fun z : ℝ × ℝ => f z.1 z.2) (Set.Icc l r ×ˢ Set.Icc s t)) :
    ∃ g : ℝ → ℝ → E, Continuous (fun z : ℝ × ℝ => g z.1 z.2) ∧
      ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t, g φ u = f φ u := by
  let c : ℝ → ℝ := fun φ => max l (min φ r)
  let d : ℝ → ℝ := fun u => max s (min u t)
  have hc : Continuous c := continuous_const.max (continuous_id.min continuous_const)
  have hd : Continuous d := continuous_const.max (continuous_id.min continuous_const)
  have hcin (φ : ℝ) : c φ ∈ Set.Icc l r :=
    ⟨le_max_left _ _, max_le hlr (min_le_right _ _)⟩
  have hdin (u : ℝ) : d u ∈ Set.Icc s t :=
    ⟨le_max_left _ _, max_le hst (min_le_right _ _)⟩
  let g : ℝ → ℝ → E := fun φ u => f (c φ) (d u)
  refine ⟨g, hf.comp_continuous ((hc.comp continuous_fst).prodMk (hd.comp continuous_snd))
    (fun z => ⟨hcin z.1, hdin z.2⟩), ?_⟩
  intro φ hφ u hu
  simp [g, c, d, min_eq_left hφ.2, max_eq_right hφ.1, min_eq_left hu.2, max_eq_right hu.1]

theorem berryContinuousOn_interval_parametric_integral
    {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
    (f : ℝ → ℝ → E) {l r s t : ℝ} (hlr : l ≤ r) (hst : s ≤ t)
    (hf : ContinuousOn (fun z : ℝ × ℝ => f z.1 z.2) (Set.Icc l r ×ˢ Set.Icc s t)) :
    ContinuousOn (fun φ => ∫ u in s..t, f φ u) (Set.Icc l r) := by
  obtain ⟨g, hg, hgeq⟩ := berryContinuous_rectangle_extension f hlr hst hf
  have h := continuous_parametric_integral_of_continuous
    (μ := MeasureTheory.volume) hg (s := Set.Icc s t) isCompact_Icc
  have heq (φ : ℝ) (hφ : φ ∈ Set.Icc l r) :
      (∫ u in Set.Icc s t, g φ u) = ∫ u in s..t, f φ u := by
    rw [MeasureTheory.integral_Icc_eq_integral_Ioc, intervalIntegral.integral_of_le hst]
    apply MeasureTheory.setIntegral_congr_fun measurableSet_Ioc
    intro u hu
    exact hgeq φ hφ u ⟨le_of_lt hu.1, hu.2⟩
  exact h.continuousOn.congr (fun φ hφ => (heq φ hφ).symm)

/-- The parameter derivative of endpoint transport admits a continuous
extension when the coefficient derivative is jointly continuous. -/
theorem berryMatrix_transport_endpoint_deriv_continuous {n : ℕ}
    (p a da : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    {l r s t : ℝ} (hlr : l ≤ r) (hst : s ≤ t)
    (ha : ContinuousOn (fun z : ℝ × ℝ => a z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc s t))
    (hda : ContinuousOn (fun z : ℝ × ℝ => da z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc s t))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t,
      HasDerivAt (fun y => a y u) (da φ u) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ s = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t,
      HasDerivAt (p φ) (-(a φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t, (a φ u)ᴴ = -a φ u)
    (hpunit : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc s t,
      p φ u * (p φ u)ᴴ = 1) :
    ∃ Q : ℝ → Matrix (Fin n) (Fin n) ℂ, Continuous Q ∧
      ∀ φ ∈ Set.Ioo l r, HasDerivAt (fun y => p y t) (Q φ) φ := by
  let c : ℝ → ℝ := fun φ => max l (min φ r)
  have hc : Continuous c := continuous_const.max (continuous_id.min continuous_const)
  have hcin (φ : ℝ) : c φ ∈ Set.Icc l r :=
    ⟨le_max_left _ _, max_le hlr (min_le_right _ _)⟩
  have hceq (φ : ℝ) (hφ : φ ∈ Set.Icc l r) : c φ = φ := by
    simp [c, min_eq_left hφ.2, max_eq_right hφ.1]
  have hpjoint := berryMatrix_transport_family_continuous p a (Set.Icc l r) hst
    isCompact_Icc ha hpstart hp hskew hpunit
  have hg : ContinuousOn (fun z : ℝ × ℝ => (p z.1 z.2)ᴴ * da z.1 z.2 * p z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc s t) := (hpjoint.star.mul hda).mul hpjoint
  have hI := berryContinuousOn_interval_parametric_integral
    (fun φ u => (p φ u)ᴴ * da φ u * p φ u) hlr hst hg
  have hpend : ContinuousOn (fun φ => p φ t) (Set.Icc l r) :=
    hpjoint.comp (continuousOn_id.prodMk continuousOn_const)
      (fun φ hφ => show (φ, t) ∈ Set.Icc l r ×ˢ Set.Icc s t from ⟨hφ, hst, le_rfl⟩)
  let raw : ℝ → Matrix (Fin n) (Fin n) ℂ :=
    fun φ => -(p φ t * ∫ u in s..t, (p φ u)ᴴ * da φ u * p φ u)
  have hraw : ContinuousOn raw (Set.Icc l r) := (hpend.mul hI).neg
  let Q : ℝ → Matrix (Fin n) (Fin n) ℂ := raw ∘ c
  refine ⟨Q, hraw.comp_continuous hc hcin, ?_⟩
  intro φ hφ
  have h := berryMatrix_transport_parameter_deriv p a da hst hφ ha hda haderiv
    hpstart hp hskew hpunit t ⟨hst, le_rfl⟩
  simpa [Q, raw, hceq φ ⟨hφ.1.le, hφ.2.le⟩] using h

private theorem berryMatrix_regular_holonomy_energy_data {n : ℕ}
    (p au av duAv dvAu : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
    (ha : ContinuousOn (fun z : ℝ × ℝ => au z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hav : ContinuousOn (fun z : ℝ × ℝ => av z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hdu : ContinuousOn (fun z : ℝ × ℝ => duAv z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hda : ContinuousOn (fun z : ℝ × ℝ => dvAu z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (fun y => au y u) (dvAu φ u) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ (-1) = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      (au φ u)ᴴ = -au φ u)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (av φ) (duAv φ u) u)
    (hpoles : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      av φ (-1) = 0 ∧ av φ 1 = 0) :
    ∃ (M dM velocity : ℝ → Matrix (Fin n) (Fin n) ℂ)
      (curvature transport : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ),
      Continuous M ∧ Continuous dM ∧ Continuous velocity ∧
      (∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), M φ = (p 0 1)ᴴ * p φ 1) ∧
      (∀ φ ∈ Set.Ioo (0 : ℝ) (2 * Real.pi), HasDerivAt M (dM φ) φ) ∧
      (∀ φ, velocity φ = (M φ)ᴴ * dM φ) ∧
      (∀ φ, Continuous (fun u => (transport φ u)ᴴ * curvature φ u * transport φ u)) ∧
      IntervalIntegrable (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2)
        MeasureTheory.volume 0 (2 * Real.pi) ∧
      (∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), velocity φ =
        ∫ u in (-1 : ℝ)..1, (transport φ u)ᴴ * curvature φ u * transport φ u) ∧
      (∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
        transport φ u * (transport φ u)ᴴ = 1) ∧
      ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
        curvature φ u = duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u := by
  have hlr : l ≤ r := by
    have hpi : (0 : ℝ) < 2 * Real.pi := by positivity
    linarith
  have hsub : Set.Icc (0 : ℝ) (2 * Real.pi) ⊆ Set.Ioo l r := by
    intro φ hφ
    constructor <;> linarith [hφ.1, hφ.2]
  have h0 : (0 : ℝ) ∈ Set.Icc l r := by
    have hp : (0 : ℝ) < 2 * Real.pi := by positivity
    constructor <;> linarith
  have hpunit (φ : ℝ) (hφ : φ ∈ Set.Icc l r) :
      ∀ u ∈ Set.Icc (-1 : ℝ) 1, p φ u * (p φ u)ᴴ = 1 :=
    berryMatrix_transport_unitary (p φ) (au φ) (hp φ hφ) (hskew φ hφ) (hpstart φ hφ)
  have hpjoint := berryMatrix_transport_family_continuous p au (Set.Icc l r)
    (by norm_num) isCompact_Icc ha hpstart hp hskew hpunit
  obtain ⟨P, hPcont, hPeq⟩ :=
    berryContinuous_rectangle_extension p hlr (by norm_num) hpjoint
  let C : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ := fun φ u =>
    duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u
  have hCcont : ContinuousOn (fun z : ℝ × ℝ => C z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1) :=
    ((hdu.sub hda).add (ha.mul hav)).sub (hav.mul ha)
  obtain ⟨K, hKcont, hKeq⟩ :=
    berryContinuous_rectangle_extension C hlr (by norm_num) hCcont
  obtain ⟨Q, hQcont, hQderiv⟩ := berryMatrix_transport_endpoint_deriv_continuous p au dvAu
    hlr (by norm_num) ha hda haderiv hpstart hp hskew hpunit
  let M : ℝ → Matrix (Fin n) (Fin n) ℂ := fun φ => (p 0 1)ᴴ * P φ 1
  let dM : ℝ → Matrix (Fin n) (Fin n) ℂ := fun φ => (p 0 1)ᴴ * Q φ
  let V : ℝ → Matrix (Fin n) (Fin n) ℂ := fun φ => (M φ)ᴴ * dM φ
  have hM : Continuous M := continuous_const.mul (hPcont.comp (continuous_id.prodMk continuous_const))
  have hdM : Continuous dM := continuous_const.mul hQcont
  have hV : Continuous V := hM.star.mul hdM
  have hMeq (φ : ℝ) (hφ : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi)) :
      M φ = (p 0 1)ᴴ * p φ 1 := by
    change (p 0 1)ᴴ * P φ 1 = _
    rw [hPeq φ ⟨(hsub hφ).1.le, (hsub hφ).2.le⟩ 1 (by norm_num)]
  have hMderiv (φ : ℝ) (hφ : φ ∈ Set.Ioo (0 : ℝ) (2 * Real.pi)) :
      HasDerivAt M (dM φ) φ := by
    have hφ' : φ ∈ Set.Ioo l r := hsub ⟨hφ.1.le, hφ.2.le⟩
    have heq : ∀ᶠ y in nhds φ, M y = (p 0 1)ᴴ * p y 1 := by
      filter_upwards [Icc_mem_nhds hφ'.1 hφ'.2] with y hy
      change (p 0 1)ᴴ * P y 1 = _
      rw [hPeq y hy 1 (by norm_num)]
    exact ((hQderiv φ hφ').const_mul ((p 0 1)ᴴ)).congr_of_eventuallyEq heq
  have hf (φ : ℝ) : Continuous (fun u => (P φ u)ᴴ * K φ u * P φ u) := by
    have hp' : Continuous (P φ) := hPcont.comp (continuous_const.prodMk continuous_id)
    have hc' : Continuous (K φ) := hKcont.comp (continuous_const.prodMk continuous_id)
    exact (hp'.star.mul hc').mul hp'
  have hKsq : ContinuousOn (fun z : ℝ × ℝ => ‖K z.1 z.2‖ ^ 2)
      (Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (-1 : ℝ) 1) :=
    (hKcont.norm.pow 2).continuousOn
  have houterOn := berryContinuousOn_interval_parametric_integral
    (fun φ u => ‖K φ u‖ ^ 2) (by positivity : (0 : ℝ) ≤ 2 * Real.pi)
    (by norm_num : (-1 : ℝ) ≤ 1) hKsq
  have houter : IntervalIntegrable (fun φ => ∫ u in (-1 : ℝ)..1, ‖K φ u‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi) := by
    apply ContinuousOn.intervalIntegrable
    simpa [Set.uIcc_of_le (by positivity : (0 : ℝ) ≤ 2 * Real.pi)] using houterOn
  have hvar (φ : ℝ) (hφ : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi)) :
      V φ = ∫ u in (-1 : ℝ)..1, (P φ u)ᴴ * K φ u * P φ u := by
    have hφ' := hsub hφ
    have hφP : φ ∈ Set.Icc l r := ⟨hφ'.1.le, hφ'.2.le⟩
    have hduφ : ContinuousOn (duAv φ) (Set.Icc (-1 : ℝ) 1) :=
      hdu.comp (continuousOn_const.prodMk continuousOn_id)
        (fun u hu => show (φ, u) ∈ Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1 from ⟨hφP, hu⟩)
    obtain ⟨q, _, hqderiv, hcurv⟩ :=
      berryMatrix_constructed_transport_curvature_variation p au av duAv dvAu
        h0 hφ' ha hda haderiv hpstart hp hskew hpunit hduφ (hb φ hφ) (hpoles φ hφ)
    have hd := (hQderiv φ hφ').const_mul ((p 0 1)ᴴ)
    have hqeq : (p 0 1)ᴴ * Q φ = (p 0 1)ᴴ * q 1 := hd.unique hqderiv
    change (M φ)ᴴ * dM φ = _
    rw [hMeq φ hφ]
    change ((p 0 1)ᴴ * p φ 1)ᴴ * ((p 0 1)ᴴ * Q φ) = _
    rw [hqeq, hcurv]
    apply intervalIntegral.integral_congr
    intro u hu
    have hu' : u ∈ Set.Icc (-1 : ℝ) 1 := by
      simpa [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] using hu
    simp [hPeq φ hφP u hu', hKeq φ hφP u hu', C]
  refine ⟨M, dM, V, K, P, hM, hdM, hV, hMeq, hMderiv, ?_, hf, houter, hvar, ?_, ?_⟩
  · intro φ
    rfl
  · intro φ hφ u hu
    rw [hPeq φ ⟨(hsub hφ).1.le, (hsub hφ).2.le⟩ u hu]
    exact hpunit φ ⟨(hsub hφ).1.le, (hsub hφ).2.le⟩ u hu
  · intro φ hφ u hu
    exact hKeq φ ⟨(hsub hφ).1.le, (hsub hφ).2.le⟩ u hu

/-- Regular cut-rectangle connection data give the rank-432 energy bound and,
at the central midpoint, the stronger gap. The based holonomy loop and its
nonzero determinant winding remain explicit topological hypotheses. -/
theorem berryMatrix_regular_connection_bounds
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hwind : unitaryMatrixDetLoopWinding γ ≠ 0)
    (p au av duAv dvAu : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
    (hpath : ∀ t : unitInterval,
      (p 0 1)ᴴ * p ((2 * Real.pi) * t) 1 = (γ t : Matrix (Fin 432) (Fin 432) ℂ))
    (ha : ContinuousOn (fun z : ℝ × ℝ => au z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hav : ContinuousOn (fun z : ℝ × ℝ => av z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hdu : ContinuousOn (fun z : ℝ × ℝ => duAv z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hda : ContinuousOn (fun z : ℝ × ℝ => dvAu z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (fun y => au y u) (dvAu φ u) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ (-1) = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      (au φ u)ᴴ = -au φ u)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (av φ) (duAv φ u) u)
    (hpoles : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      av φ (-1) = 0 ∧ av φ 1 = 0) :
    Real.pi ≤ (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
      ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2) ∧
      ((p 0 1)ᴴ * p Real.pi 1 =
        Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
        Real.pi + Real.pi * (431 / 432) ≤
          ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
            ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2) := by
  obtain ⟨M, dM, velocity, curvature, transport, hM, hdM, hv, hMeq, hderiv, hveq,
    hf, houter, hvar, hu, hcurv⟩ :=
    berryMatrix_regular_holonomy_energy_data p au av duAv dvAu hl hr ha hav hdu hda haderiv
      hpstart hp hskew hb hpoles
  have hpath' (t : unitInterval) : M ((2 * Real.pi) * t) =
      (γ t : Matrix (Fin 432) (Fin 432) ℂ) := by
    have ht : (2 * Real.pi) * t ∈ Set.Icc (0 : ℝ) (2 * Real.pi) := by
      constructor
      · exact mul_nonneg (by positivity) t.property.1
      · have h := mul_le_mul_of_nonneg_left t.property.2 (by positivity : 0 ≤ 2 * Real.pi)
        simpa using h
    rw [hMeq _ ht]
    exact hpath t
  have hcurvIntegral :
      (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2) =
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
        ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2 := by
    apply intervalIntegral.integral_congr
    intro φ hφ
    have hφ' : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi) := by
      simpa [Set.uIcc_of_le (by positivity : (0 : ℝ) ≤ 2 * Real.pi)] using hφ
    apply intervalIntegral.integral_congr
    intro u hu'
    have hu'' : u ∈ Set.Icc (-1 : ℝ) 1 := by
      simpa [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] using hu'
    change ‖curvature φ u‖ ^ 2 = _
    rw [hcurv φ hφ' u hu'']
  have hdet := unitaryMatrixLoop_nontrivial_det_of_winding γ hwind
  have hbase := berryMatrix_energy_from_nontrivial_det_loop γ hdet M dM velocity hpath'
    hM.continuousOn hdM hv hderiv (fun φ _ => hveq φ) curvature transport hf houter hvar hu
  rw [hcurvIntegral] at hbase
  refine ⟨hbase, ?_⟩
  intro hmid
  have hpi : Real.pi ∈ Set.Icc (0 : ℝ) (2 * Real.pi) := by
    constructor <;> linarith [Real.pi_pos]
  have hmid' : M Real.pi = Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 := by
    rw [hMeq Real.pi hpi]
    exact hmid
  have hcentral := berryMatrix_central_energy_from_nontrivial_det_loop γ hdet M dM velocity
    hpath' hM.continuousOn hdM hderiv (fun φ _ => hveq φ) hmid' curvature transport hf
    houter hvar hu
  rw [hcurvIntegral] at hcentral
  exact hcentral

/-- Under the same regular cut-rectangle hypotheses, a central midpoint has
strictly greater energy than the central lower bound. -/
theorem berryMatrix_regular_connection_central_energy_strict
    (γ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hwind : unitaryMatrixDetLoopWinding γ ≠ 0)
    (p au av duAv dvAu : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
    (hpath : ∀ t : unitInterval,
      (p 0 1)ᴴ * p ((2 * Real.pi) * t) 1 = (γ t : Matrix (Fin 432) (Fin 432) ℂ))
    (ha : ContinuousOn (fun z : ℝ × ℝ => au z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hav : ContinuousOn (fun z : ℝ × ℝ => av z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hdu : ContinuousOn (fun z : ℝ × ℝ => duAv z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hda : ContinuousOn (fun z : ℝ × ℝ => dvAu z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (fun y => au y u) (dvAu φ u) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ (-1) = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      (au φ u)ᴴ = -au φ u)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (av φ) (duAv φ u) u)
    (hpoles : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      av φ (-1) = 0 ∧ av φ 1 = 0)
    (hmid : (p 0 1)ᴴ * p Real.pi 1 =
      Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1) :
    Real.pi + Real.pi * (431 / 432) <
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
        ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2 := by
  obtain ⟨M, dM, velocity, curvature, transport, hM, hdM, _, hMeq, hderiv, hveq,
    hf, houter, hvar, hu, hcurv⟩ :=
    berryMatrix_regular_holonomy_energy_data p au av duAv dvAu hl hr ha hav hdu hda haderiv
      hpstart hp hskew hb hpoles
  have hpath' (t : unitInterval) : M ((2 * Real.pi) * t) =
      (γ t : Matrix (Fin 432) (Fin 432) ℂ) := by
    have ht : (2 * Real.pi) * t ∈ Set.Icc (0 : ℝ) (2 * Real.pi) := by
      constructor
      · exact mul_nonneg (by positivity) t.property.1
      · have h := mul_le_mul_of_nonneg_left t.property.2 (by positivity : 0 ≤ 2 * Real.pi)
        simpa using h
    rw [hMeq _ ht]
    exact hpath t
  have hpi : Real.pi ∈ Set.Icc (0 : ℝ) (2 * Real.pi) := by
    constructor <;> linarith [Real.pi_pos]
  have hmid' : M Real.pi = Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 := by
    rw [hMeq Real.pi hpi]
    exact hmid
  have hcentral := berryMatrix_central_energy_strict_from_nontrivial_det_loop γ
    (unitaryMatrixLoop_nontrivial_det_of_winding γ hwind) M dM velocity hpath'
    hM.continuousOn hdM hderiv (fun φ _ => hveq φ) hmid' curvature transport hf
    houter hvar hu
  have hcurvIntegral :
      (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2) =
      ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
        ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2 := by
    apply intervalIntegral.integral_congr
    intro φ hφ
    have hφ' : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi) := by
      simpa [Set.uIcc_of_le (by positivity : (0 : ℝ) ≤ 2 * Real.pi)] using hφ
    apply intervalIntegral.integral_congr
    intro u hu'
    have hu'' : u ∈ Set.Icc (-1 : ℝ) 1 := by
      simpa [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] using hu'
    change ‖curvature φ u‖ ^ 2 = _
    rw [hcurv φ hφ' u hu'']
  rwa [hcurvIntegral] at hcentral

/-- Regular cut-rectangle data and a two-chart transport factorization inherit
both rank-432 bounds from the nonzero winding of the transition loop. -/
theorem berryMatrix_regular_connection_bounds_of_clutching
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] {x : X} {y : Y}
    (boundaryNorth : Path x x) (boundarySouth : Path y y)
    (north : C(X, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (south : C(Y, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    {g : unitary (Matrix (Fin 432) (Fin 432) ℂ)} (transition : Path g g)
    (hwind : unitaryMatrixDetLoopWinding (basedLoop_normalize transition) ≠ 0)
    (p au av duAv dvAu : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
    (hfactor : ∀ t : unitInterval, p ((2 * Real.pi) * t) 1 =
      ((north (boundaryNorth t) * transition t * south (boundarySouth t) :
        unitary (Matrix (Fin 432) (Fin 432) ℂ)) : Matrix (Fin 432) (Fin 432) ℂ))
    (ha : ContinuousOn (fun z : ℝ × ℝ => au z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hav : ContinuousOn (fun z : ℝ × ℝ => av z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hdu : ContinuousOn (fun z : ℝ × ℝ => duAv z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hda : ContinuousOn (fun z : ℝ × ℝ => dvAu z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (fun y => au y u) (dvAu φ u) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ (-1) = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      (au φ u)ᴴ = -au φ u)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (av φ) (duAv φ u) u)
    (hpoles : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      av φ (-1) = 0 ∧ av φ 1 = 0) :
    Real.pi ≤ (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
      ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2) ∧
      ((p 0 1)ᴴ * p Real.pi 1 =
        Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
        Real.pi + Real.pi * (431 / 432) ≤
          ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
            ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2) := by
  let γ := basedLoop_normalizeLeft
    (((boundaryNorth.map north.continuous).mul transition).mul
      (boundarySouth.map south.continuous))
  have heq : unitaryMatrixDetLoopWinding γ =
      unitaryMatrixDetLoopWinding (basedLoop_normalize transition) :=
    berryMatrix_detWinding_of_left_normalized_transport boundaryNorth boundarySouth
      north south transition
  have hw : unitaryMatrixDetLoopWinding γ ≠ 0 := by
    rw [heq]
    exact hwind
  have hpath : ∀ t : unitInterval, (p 0 1)ᴴ * p ((2 * Real.pi) * t) 1 =
      (γ t : Matrix (Fin 432) (Fin 432) ℂ) :=
    berryMatrix_lune_path_of_transport_factorization boundaryNorth boundarySouth north south
      transition (fun φ => p φ 1) hfactor
  exact berryMatrix_regular_connection_bounds γ hw p au av duAv dvAu hl hr hpath ha hav hdu
    hda haderiv hpstart hp hskew hb hpoles

/-- A differentiable unitary seam gauge relates the normalized endpoint
holonomy winding to the gauge loop winding. The transport square and both
seam coefficient equations are explicit hypotheses. -/
theorem berryMatrix_winding_eq_of_seam_gauge_transport {n : ℕ}
    (f : C(unitInterval × unitInterval, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (γ δ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (p r g a b dg : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hstart : ∀ t, f (0, t) = 1)
    (hend : ∀ t, γ t = (f (1, 0))⁻¹ * f (1, t))
    (hleft : ∀ t, (f (t, 0) : Matrix (Fin n) (Fin n) ℂ) = p (2 * t - 1))
    (hright : ∀ t, (f (t, 1) : Matrix (Fin n) (Fin n) ℂ) = r (2 * t - 1))
    (hseam : ∀ t, (δ t : Matrix (Fin n) (Fin n) ℂ) = g (2 * t - 1))
    (hp : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt p (-(a u * p u)) u)
    (hr : ∀ u ∈ Set.Icc (-1 : ℝ) 1, HasDerivAt r (-(b u * r u)) u)
    (ha : ∀ u ∈ Set.Icc (-1 : ℝ) 1, (a u)ᴴ = -a u)
    (hb : ∀ u ∈ Set.Icc (-1 : ℝ) 1, (b u)ᴴ = -b u)
    (hg : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivWithinAt g (dg u) (Set.Icc (-1 : ℝ) 1) u)
    (hunit : ∀ u ∈ Set.Icc (-1 : ℝ) 1, g u * (g u)ᴴ = 1)
    (hchange : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      b u = g u * a u * (g u)ᴴ - dg u * (g u)ᴴ)
    (hpstart : p (-1) = 1) (hrstart : r (-1) = 1) :
    unitaryMatrixDetLoopWinding γ = unitaryMatrixDetLoopWinding δ := by
  have hgstart : g (-1) = 1 := by
    have h := hseam 0
    simpa [δ.source] using h.symm
  have hgd (u : ℝ) (hu : u ∈ Set.Icc (-1 : ℝ) 1) :
      HasDerivWithinAt g (g u * a u - b u * g u) (Set.Icc (-1 : ℝ) 1) u := by
    have heq : g u * a u - b u * g u = dg u := by
      rw [hchange u hu]
      have hu' : (g u)ᴴ * g u = 1 := mul_eq_one_comm.mp (hunit u hu)
      simp only [sub_mul, mul_assoc, hu', mul_one]
      abel
    rw [heq]
    exact hg u hu
  have hpunit := berryMatrix_transport_unitary p a hp ha hpstart
  have htr (u : ℝ) (hu : u ∈ Set.Icc (-1 : ℝ) 1) : r u = g u * p u := by
    have hsub : Set.Icc (-1 : ℝ) u ⊆ Set.Icc (-1 : ℝ) 1 :=
      Set.Icc_subset_Icc le_rfl hu.2
    apply berryLocal_transport_unique_within r (fun v => g v * p v) b hu.1
    · intro v hv
      exact (hr v (hsub hv)).hasDerivWithinAt
    · intro v hv
      have h := ((hgd v (hsub hv)).mono hsub).mul (hp v (hsub hv)).hasDerivWithinAt
      convert h using 1
      noncomm_ring
    · intro v hv
      exact hb v (hsub hv)
    · simp [hpstart, hrstart, hgstart]
    · simp [hrstart]
    · exact berryMatrix_transport_unitary r b hr hb hrstart u hu
  apply unitaryMatrixDetLoopWinding_eq_of_seam_family f γ δ hstart hend
  intro t
  have ht0 : (0 : ℝ) ≤ t := t.property.1
  have ht1 : (t : ℝ) ≤ 1 := t.property.2
  have ht : 2 * (t : ℝ) - 1 ∈ Set.Icc (-1 : ℝ) 1 := by
    constructor <;> linarith
  apply Subtype.ext
  change (δ t : Matrix (Fin n) (Fin n) ℂ) =
    (f (t, 1) : Matrix (Fin n) (Fin n) ℂ) *
      (f (t, 0) : Matrix (Fin n) (Fin n) ℂ)ᴴ
  rw [hseam, hright, hleft, htr _ ht, mul_assoc, hpunit _ ht, mul_one]

/-- Jointly continuous skew-adjoint coefficients construct the transport
square needed to identify seam-gauge and endpoint-holonomy windings. -/
theorem berryMatrix_winding_eq_of_regular_seam_gauge {n : ℕ}
    (γ δ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (p au : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    (g dg : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hpath : ∀ t : unitInterval, (p 0 1)ᴴ * p ((2 * Real.pi) * t) 1 =
      (γ t : Matrix (Fin n) (Fin n) ℂ))
    (hseam : ∀ t : unitInterval,
      (δ t : Matrix (Fin n) (Fin n) ℂ) = g (2 * t - 1))
    (ha : ContinuousOn (fun z : ℝ × ℝ => au z.1 z.2)
      (Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (-1 : ℝ) 1))
    (hpstart : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), p φ (-1) = 1)
    (hp : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      (au φ u)ᴴ = -au φ u)
    (hg : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivWithinAt g (dg u) (Set.Icc (-1 : ℝ) 1) u)
    (hunit : ∀ u ∈ Set.Icc (-1 : ℝ) 1, g u * (g u)ᴴ = 1)
    (hchange : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      au (2 * Real.pi) u = g u * au 0 u * (g u)ᴴ - dg u * (g u)ᴴ) :
    unitaryMatrixDetLoopWinding γ = unitaryMatrixDetLoopWinding δ := by
  have h0 : (0 : ℝ) ∈ Set.Icc (0 : ℝ) (2 * Real.pi) := ⟨le_rfl, by positivity⟩
  have hL : 2 * Real.pi ∈ Set.Icc (0 : ℝ) (2 * Real.pi) := ⟨by positivity, le_rfl⟩
  have hpunit (φ : ℝ) (hφ : φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi)) :=
    berryMatrix_transport_unitary (p φ) (au φ) (hp φ hφ) (hskew φ hφ) (hpstart φ hφ)
  have hpcont := berryMatrix_transport_family_continuous p au
    (Set.Icc (0 : ℝ) (2 * Real.pi)) (by norm_num : (-1 : ℝ) ≤ 1) isCompact_Icc
    ha hpstart hp hskew hpunit
  let param : unitInterval × unitInterval → ℝ × ℝ :=
    fun z => ((2 * Real.pi) * z.2, 2 * z.1 - 1)
  have hparam : Continuous param := by fun_prop
  have hmem (z : unitInterval × unitInterval) :
      param z ∈ Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (-1 : ℝ) 1 := by
    have hu0 : (0 : ℝ) ≤ z.1 := z.1.property.1
    have hu1 : (z.1 : ℝ) ≤ 1 := z.1.property.2
    have ht0 : (0 : ℝ) ≤ z.2 := z.2.property.1
    have ht1 : (z.2 : ℝ) ≤ 1 := z.2.property.2
    constructor
    · constructor
      · exact mul_nonneg (by positivity) ht0
      · have h := mul_le_mul_of_nonneg_left ht1 (by positivity : 0 ≤ 2 * Real.pi)
        simpa [param] using h
    · constructor <;> dsimp [param] <;> linarith
  have hu (z : unitInterval × unitInterval) : p (param z).1 (param z).2 ∈
      unitary (Matrix (Fin n) (Fin n) ℂ) := by
    have h := hpunit _ (hmem z).1 _ (hmem z).2
    exact Unitary.mem_iff.mpr ⟨mul_eq_one_comm.mp h, h⟩
  let f : C(unitInterval × unitInterval, unitary (Matrix (Fin n) (Fin n) ℂ)) :=
    ⟨fun z => ⟨p (param z).1 (param z).2, hu z⟩, by
      apply Continuous.subtype_mk
      exact hpcont.comp_continuous hparam hmem⟩
  apply berryMatrix_winding_eq_of_seam_gauge_transport
    f γ δ (p 0) (p (2 * Real.pi)) g (au 0) (au (2 * Real.pi)) dg
    ?_ ?_ ?_ ?_ hseam (hp 0 h0) (hp _ hL) (hskew 0 h0) (hskew _ hL)
    hg hunit hchange (hpstart 0 h0) (hpstart _ hL)
  · intro t
    apply Subtype.ext
    change p ((2 * Real.pi) * t) (2 * (0 : ℝ) - 1) = 1
    have hφ := (hmem (0, t)).1
    simpa [param] using hpstart _ hφ
  · intro t
    apply Subtype.ext
    change (γ t : Matrix (Fin n) (Fin n) ℂ) =
      (p ((2 * Real.pi) * 0) (2 * (1 : ℝ) - 1))ᴴ *
        p ((2 * Real.pi) * t) (2 * (1 : ℝ) - 1)
    norm_num only [mul_zero, mul_one, show (2 : ℝ) - 1 = 1 by norm_num]
    exact (hpath t).symm
  · intro t
    change p ((2 * Real.pi) * 0) (2 * (t : ℝ) - 1) = p 0 (2 * (t : ℝ) - 1)
    simp
  · intro t
    change p ((2 * Real.pi) * 1) (2 * (t : ℝ) - 1) =
      p (2 * Real.pi) (2 * (t : ℝ) - 1)
    simp

/-- A compatible seam gauge and a two-chart transport factorization have the
same determinant winding, without an additional periodic deformation. -/
theorem berryMatrix_seam_winding_eq_clutching {n : ℕ}
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] {x : X} {y : Y}
    (boundaryNorth : Path x x) (boundarySouth : Path y y)
    (north : C(X, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (south : C(Y, unitary (Matrix (Fin n) (Fin n) ℂ)))
    {v : unitary (Matrix (Fin n) (Fin n) ℂ)} (transition : Path v v)
    (δ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (p au : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    (g dg : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hfactor : ∀ t : unitInterval, p ((2 * Real.pi) * t) 1 =
      ((north (boundaryNorth t) * transition t * south (boundarySouth t) :
        unitary (Matrix (Fin n) (Fin n) ℂ)) : Matrix (Fin n) (Fin n) ℂ))
    (hseam : ∀ t : unitInterval,
      (δ t : Matrix (Fin n) (Fin n) ℂ) = g (2 * t - 1))
    (ha : ContinuousOn (fun z : ℝ × ℝ => au z.1 z.2)
      (Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (-1 : ℝ) 1))
    (hpstart : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), p φ (-1) = 1)
    (hp : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      (au φ u)ᴴ = -au φ u)
    (hg : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivWithinAt g (dg u) (Set.Icc (-1 : ℝ) 1) u)
    (hunit : ∀ u ∈ Set.Icc (-1 : ℝ) 1, g u * (g u)ᴴ = 1)
    (hchange : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      au (2 * Real.pi) u = g u * au 0 u * (g u)ᴴ - dg u * (g u)ᴴ) :
    unitaryMatrixDetLoopWinding δ =
      unitaryMatrixDetLoopWinding (basedLoop_normalize transition) := by
  let γ := basedLoop_normalizeLeft
    (((boundaryNorth.map north.continuous).mul transition).mul
      (boundarySouth.map south.continuous))
  have hpath : ∀ t : unitInterval, (p 0 1)ᴴ * p ((2 * Real.pi) * t) 1 =
      (γ t : Matrix (Fin n) (Fin n) ℂ) :=
    berryMatrix_lune_path_of_transport_factorization boundaryNorth boundarySouth north south
      transition (fun φ => p φ 1) hfactor
  have hw := berryMatrix_winding_eq_of_regular_seam_gauge γ δ p au g dg hpath hseam
    ha hpstart hp hskew hg hunit hchange
  have htransition : unitaryMatrixDetLoopWinding γ =
      unitaryMatrixDetLoopWinding (basedLoop_normalize transition) :=
    berryMatrix_detWinding_of_left_normalized_transport boundaryNorth boundarySouth
      north south transition
  exact hw.symm.trans htransition

/-- Under the cut-rectangle flux hypotheses, a compatible seam gauge and
two-chart transport factorization identify curvature flux with clutching
winding without a separately supplied deformation. -/
theorem berryMatrix_curvature_flux_eq_clutching_winding {n : ℕ}
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] {x : X} {y : Y}
    (boundaryNorth : Path x x) (boundarySouth : Path y y)
    (north : C(X, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (south : C(Y, unitary (Matrix (Fin n) (Fin n) ℂ)))
    {v : unitary (Matrix (Fin n) (Fin n) ℂ)} (transition : Path v v)
    (δ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (p au av dvAu duAv : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    (g dg : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hfactor : ∀ t : unitInterval, p ((2 * Real.pi) * t) 1 =
      ((north (boundaryNorth t) * transition t * south (boundarySouth t) :
        unitary (Matrix (Fin n) (Fin n) ℂ)) : Matrix (Fin n) (Fin n) ℂ))
    (hseam : ∀ t : unitInterval,
      (δ t : Matrix (Fin n) (Fin n) ℂ) = g (2 * t - 1))
    (ha : ContinuousOn (fun z : ℝ × ℝ => au z.1 z.2)
      (Set.Icc (0 : ℝ) (2 * Real.pi) ×ˢ Set.Icc (-1 : ℝ) 1))
    (hpstart : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), p φ (-1) = 1)
    (hp : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      (au φ u)ᴴ = -au φ u)
    (hb : ∀ φ u, u ∈ Set.uIcc (-1 : ℝ) 1 → HasDerivAt (av φ) (duAv φ u) u)
    (haderiv : ∀ u φ, φ ∈ Set.uIcc 0 (2 * Real.pi) →
      HasDerivAt (fun v => au v u) (dvAu φ u) φ)
    (hdu : ∀ φ, Continuous (fun u => Matrix.trace (duAv φ u)))
    (hdv : ∀ φ, Continuous (fun u => Matrix.trace (dvAu φ u)))
    (hdv' : ∀ u, Continuous (fun φ => Matrix.trace (dvAu φ u)))
    (houterU : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, Matrix.trace (duAv φ u))
      MeasureTheory.volume 0 (2 * Real.pi))
    (houterV : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, Matrix.trace (dvAu φ u))
      MeasureTheory.volume 0 (2 * Real.pi))
    (hswap : MeasureTheory.IntegrableOn
      (fun z : ℝ × ℝ => Matrix.trace (dvAu z.1 z.2))
      (Set.uIoc 0 (2 * Real.pi) ×ˢ Set.uIoc (-1 : ℝ) 1))
    (hpoles : ∀ φ, Matrix.trace (av φ 1) = Matrix.trace (av φ (-1)))
    (hg : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivWithinAt g (dg u) (Set.Icc (-1 : ℝ) 1) u)
    (hunit : ∀ u ∈ Set.Icc (-1 : ℝ) 1, g u * (g u)ᴴ = 1)
    (hdg : ContinuousOn dg (Set.Icc (-1 : ℝ) 1))
    (hchange : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      au (2 * Real.pi) u = g u * au 0 u * (g u)ᴴ - dg u * (g u)ᴴ) :
    (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
      Matrix.trace (duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u)).im /
        (2 * Real.pi) =
      (unitaryMatrixDetLoopWinding (basedLoop_normalize transition) : ℝ) := by
  have hflux := berryMatrix_curvature_flux_eq_interval_gauge_winding δ au av dvAu duAv
    (2 * Real.pi) g dg hb haderiv hdu hdv hdv' houterU houterV hswap hpoles
    hg hunit hdg hchange hseam
  have hw := berryMatrix_seam_winding_eq_clutching boundaryNorth boundarySouth north south
    transition δ p au g dg hfactor hseam ha hpstart hp hskew hg hunit hchange
  rw [hflux, hw]

/-- A nonzero-winding seam gauge supplies the winding needed for both
regular rank-432 connection energy bounds. -/
theorem berryMatrix_regular_connection_bounds_of_seam_gauge
    (γ δ : Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1)
    (hwind : unitaryMatrixDetLoopWinding δ ≠ 0)
    (p au av duAv dvAu : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (g dg : ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
    (hpath : ∀ t : unitInterval,
      (p 0 1)ᴴ * p ((2 * Real.pi) * t) 1 = (γ t : Matrix (Fin 432) (Fin 432) ℂ))
    (hseam : ∀ t : unitInterval,
      (δ t : Matrix (Fin 432) (Fin 432) ℂ) = g (2 * t - 1))
    (ha : ContinuousOn (fun z : ℝ × ℝ => au z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hav : ContinuousOn (fun z : ℝ × ℝ => av z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hdu : ContinuousOn (fun z : ℝ × ℝ => duAv z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (hda : ContinuousOn (fun z : ℝ × ℝ => dvAu z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (-1 : ℝ) 1))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (fun y => au y u) (dvAu φ u) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ (-1) = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (p φ) (-(au φ u * p φ u)) u)
    (hskew : ∀ φ ∈ Set.Icc l r, ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      (au φ u)ᴴ = -au φ u)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivAt (av φ) (duAv φ u) u)
    (hpoles : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      av φ (-1) = 0 ∧ av φ 1 = 0)
    (hg : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      HasDerivWithinAt g (dg u) (Set.Icc (-1 : ℝ) 1) u)
    (hunit : ∀ u ∈ Set.Icc (-1 : ℝ) 1, g u * (g u)ᴴ = 1)
    (hchange : ∀ u ∈ Set.Icc (-1 : ℝ) 1,
      au (2 * Real.pi) u = g u * au 0 u * (g u)ᴴ - dg u * (g u)ᴴ) :
    Real.pi ≤ (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
      ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2) ∧
      ((p 0 1)ᴴ * p Real.pi 1 =
        Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
        Real.pi + Real.pi * (431 / 432) ≤
          ∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..1,
            ‖duAv φ u - dvAu φ u + au φ u * av φ u - av φ u * au φ u‖ ^ 2) := by
  have hsub : Set.Icc (0 : ℝ) (2 * Real.pi) ⊆ Set.Icc l r := by
    intro φ hφ
    constructor <;> linarith [hφ.1, hφ.2]
  have hw := berryMatrix_winding_eq_of_regular_seam_gauge γ δ p au g dg hpath hseam
    (ha.mono (Set.prod_mono hsub Set.Subset.rfl))
    (fun φ hφ => hpstart φ (hsub hφ))
    (fun φ hφ => hp φ (hsub hφ))
    (fun φ hφ => hskew φ (hsub hφ)) hg hunit hchange
  have hγ : unitaryMatrixDetLoopWinding γ ≠ 0 := by
    rw [hw]
    exact hwind
  exact berryMatrix_regular_connection_bounds γ hγ p au av duAv dvAu hl hr hpath ha hav
    hdu hda haderiv hpstart hp hskew hb hpoles

end

end

end CHO
