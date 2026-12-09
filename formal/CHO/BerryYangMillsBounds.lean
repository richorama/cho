module

public import CHO.BerryYangMills

@[expose] public section

noncomputable section
open scoped Interval
namespace CHO

/-- A continuous real curvature profile of total flux `s` has mean-square at least `s²/2`. -/
theorem berryFlux_sq_integral_lower_bound (f : ℝ → ℝ) (hf : Continuous f) (s : ℝ)
    (hflux : (∫ u in (-1 : ℝ)..1, f u) = s) :
    s ^ 2 / 2 ≤ ∫ u in (-1 : ℝ)..1, (f u) ^ 2 := by
  have hi (g : ℝ → ℝ) (hg : Continuous g) :
      IntervalIntegrable g MeasureTheory.volume (-1) 1 :=
    hg.intervalIntegrable _ _
  have hsq := intervalIntegral.integral_nonneg_of_forall (μ := MeasureTheory.volume)
    (by norm_num : (-1 : ℝ) ≤ 1)
    (f := fun u => (f u - s / 2) ^ 2) (fun u => sq_nonneg _)
  have heq (u : ℝ) : (f u - s / 2) ^ 2 =
      (f u) ^ 2 - s * f u + (s / 2) ^ 2 := by ring
  simp_rw [heq] at hsq
  have hsum := intervalIntegral.integral_add (μ := MeasureTheory.volume)
    (f := fun u => f u ^ 2 - s * f u) (g := fun _ => (s / 2) ^ 2)
    (hi _ ((hf.pow 2).sub (continuous_const.mul hf)))
    (hi _ continuous_const)
  have hsub := intervalIntegral.integral_sub (μ := MeasureTheory.volume)
    (f := fun u => f u ^ 2) (g := fun u => s * f u)
    (hi _ (hf.pow 2)) (hi _ (continuous_const.mul hf))
  rw [hsum, hsub, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const, hflux] at hsq
  dsimp at hsq
  nlinarith

/-- The sparse monopole minimizes energy among all axisymmetric diagonal profiles
with the same linewise fluxes, not only the affine family of deformations. -/
theorem berryDiagonal_energy_lower_bound (f : Fin 432 → ℝ → ℝ)
    (hf : ∀ i, Continuous (f i))
    (hflux : ∀ i, (∫ u in (-1 : ℝ)..1, f i u) = berrySparseWeight i) :
    Real.pi ≤ 2 * Real.pi * ∑ i, ∫ u in (-1 : ℝ)..1, (f i u) ^ 2 := by
  have hsum : (∑ i, (berrySparseWeight i) ^ 2 / 2) ≤
      ∑ i, ∫ u in (-1 : ℝ)..1, (f i u) ^ 2 :=
    Finset.sum_le_sum (fun i _ => berryFlux_sq_integral_lower_bound (f i) (hf i) _ (hflux i))
  have hsp : (∑ i, (berrySparseWeight i) ^ 2 / 2) = 1 / 2 := by
    have hsq (i : Fin 432) : (berrySparseWeight i) ^ 2 = berrySparseWeight i := by
      unfold berrySparseWeight
      split <;> norm_num
    simp_rw [hsq]
    rw [← Finset.sum_div, berrySparseWeight_sum]
  rw [hsp] at hsum
  nlinarith [Real.pi_pos]

/-- Integral line charges summing to one have sum of squares at least one. -/
theorem berryInteger_winding_square_lower_bound {n : ℕ} (k : Fin n → ℤ)
    (hk : ∑ i, k i = 1) :
    (1 : ℝ) ≤ ∑ i, ((k i : ℝ) ^ 2) := by
  have hpoint (i : Fin n) : (k i : ℝ) ≤ (k i : ℝ) ^ 2 := by
    rcases (show k i ≤ 0 ∨ 1 ≤ k i by omega) with hz | hp
    · have hzr : (k i : ℝ) ≤ 0 := by exact_mod_cast hz
      nlinarith [sq_nonneg (k i : ℝ)]
    · have hpr : (1 : ℝ) ≤ k i := by exact_mod_cast hp
      nlinarith [mul_nonneg (sub_nonneg.mpr hpr) (show (0 : ℝ) ≤ k i by linarith)]
  have hsum : (∑ i, (k i : ℝ)) ≤ ∑ i, (k i : ℝ) ^ 2 :=
    Finset.sum_le_sum fun i _ => hpoint i
  have htotal : (∑ i, (k i : ℝ)) = 1 := by exact_mod_cast hk
  linarith

/-- The unique shape of a unit-winding integer vector at the square bound. -/
theorem berryInteger_winding_square_minimizer {n : ℕ} (k : Fin n → ℤ)
    (hk : ∑ i, k i = 1) (hmin : (∑ i, (k i : ℝ) ^ 2) = 1) :
    ∃ j, ∀ i, k i = if i = j then 1 else 0 := by
  have hpoint (i : Fin n) : (0 : ℝ) ≤ (k i : ℝ) ^ 2 - k i := by
    rcases (show k i ≤ 0 ∨ 1 ≤ k i by omega) with hz | hp
    · have hzr : (k i : ℝ) ≤ 0 := by exact_mod_cast hz
      nlinarith [sq_nonneg (k i : ℝ)]
    · have hpr : (1 : ℝ) ≤ k i := by exact_mod_cast hp
      nlinarith [mul_nonneg (sub_nonneg.mpr hpr) (show (0 : ℝ) ≤ k i by linarith)]
  have htotal : (∑ i, (k i : ℝ)) = 1 := by exact_mod_cast hk
  have hd : (∑ i, ((k i : ℝ) ^ 2 - k i)) = 0 := by
    rw [Finset.sum_sub_distrib, hmin, htotal]
    norm_num
  have h01 (i : Fin n) : k i = 0 ∨ k i = 1 := by
    have h := (Finset.sum_eq_zero_iff_of_nonneg (fun i _ => hpoint i)).mp hd i
      (Finset.mem_univ i)
    have hmul : (k i : ℝ) * ((k i : ℝ) - 1) = 0 := by nlinarith
    rcases mul_eq_zero.mp hmul with h | h
    · left
      exact_mod_cast h
    · right
      have h' : (k i : ℝ) = 1 := by linarith
      exact_mod_cast h'
  have hnonzero : (∑ i, k i) ≠ 0 := by rw [hk]; norm_num
  obtain ⟨j, _, hj⟩ := Finset.exists_ne_zero_of_sum_ne_zero hnonzero
  have hj1 : k j = 1 := (h01 j).resolve_left hj
  have herase : ∑ i ∈ Finset.univ.erase j, k i = 0 := by
    have h := Finset.sum_erase_add Finset.univ k (Finset.mem_univ j)
    rw [hk, hj1] at h
    omega
  have hnonneg (i : Fin n) : 0 ≤ k i := by
    rcases h01 i with h | h <;> omega
  have hother (i : Fin n) (hij : i ≠ j) : k i = 0 :=
    (Finset.sum_eq_zero_iff_of_nonneg (fun i _ => hnonneg i)).mp herase i
      (Finset.mem_erase.mpr ⟨hij, Finset.mem_univ i⟩)
  refine ⟨j, ?_⟩
  intro i
  by_cases hij : i = j
  · subst i; simp [hj1]
  · simp [hij, hother i hij]

/-- Conditional bound for curvature profiles whose integral windings are integers. -/
theorem berryIntegerProfile_energy_lower_bound {n : ℕ}
    (f : Fin n → ℝ → ℝ) (k : Fin n → ℤ)
    (hf : ∀ i, Continuous (f i)) (hk : ∑ i, k i = 1)
    (hflux : ∀ i, (∫ u in (-1 : ℝ)..1, f i u) = k i) :
    Real.pi ≤ 2 * Real.pi * ∑ i, ∫ u in (-1 : ℝ)..1, (f i u) ^ 2 := by
  have hi (i : Fin n) :=
    berryFlux_sq_integral_lower_bound (f i) (hf i) (k i : ℝ) (hflux i)
  have hs : (∑ i, (k i : ℝ) ^ 2 / 2) ≤
      ∑ i, ∫ u in (-1 : ℝ)..1, (f i u) ^ 2 :=
    Finset.sum_le_sum fun i _ => hi i
  rw [← Finset.sum_div] at hs
  have hkbound := berryInteger_winding_square_lower_bound k hk
  nlinarith [Real.pi_pos]

/-- The final numerical step in the non-Abelian loop reduction. Both the
holonomy-length inequality and the unit-winding length bound are hypotheses. -/
theorem berryGlobal_energy_from_loop_bound (energy length : ℝ)
    (hcurvature : length ^ 2 ≤ 4 * Real.pi * energy)
    (hwinding : 2 * Real.pi ≤ length) : Real.pi ≤ energy := by
  have hp := Real.pi_pos
  nlinarith

/-- Central midpoint phase branches, allowing independent eigenbases on the two halves.
The branch sums encode a total determinant winding of one. -/
theorem berryCentral_midpoint_branch_bound (a b : Fin 432 → ℤ)
    (htotal : (∑ i, a i) + (∑ i, b i) = 1) :
    (863 / 864 : ℝ) ≤
      ∑ i, (((a i : ℝ) + 1 / 864) ^ 2 + ((b i : ℝ) - 1 / 864) ^ 2) := by
  have hpos (z : ℤ) : (z : ℝ) ≤ (z : ℝ) ^ 2 := by
    rcases (show z ≤ 0 ∨ 1 ≤ z by omega) with hz | hz
    · have h : (z : ℝ) ≤ 0 := by exact_mod_cast hz
      nlinarith [sq_nonneg (z : ℝ)]
    · have h : (1 : ℝ) ≤ z := by exact_mod_cast hz
      nlinarith [mul_nonneg (sub_nonneg.mpr h) (show (0 : ℝ) ≤ z by linarith)]
  have hneg (z : ℤ) : -(z : ℝ) ≤ (z : ℝ) ^ 2 := by
    have h := hpos (-z)
    simpa using h
  have ha_pos : (∑ i, (a i : ℝ)) ≤ ∑ i, (a i : ℝ) ^ 2 :=
    Finset.sum_le_sum fun i _ => hpos (a i)
  have hb_pos : (∑ i, (b i : ℝ)) ≤ ∑ i, (b i : ℝ) ^ 2 :=
    Finset.sum_le_sum fun i _ => hpos (b i)
  have ha_neg : -(∑ i, (a i : ℝ)) ≤ ∑ i, (a i : ℝ) ^ 2 := by
    simpa using (Finset.sum_le_sum (s := Finset.univ) fun i _ => hneg (a i))
  have hb_neg : -(∑ i, (b i : ℝ)) ≤ ∑ i, (b i : ℝ) ^ 2 := by
    simpa using (Finset.sum_le_sum (s := Finset.univ) fun i _ => hneg (b i))
  have ht : (∑ i, (a i : ℝ)) + (∑ i, (b i : ℝ)) = 1 := by exact_mod_cast htotal
  have hexpand :
      (∑ i, (((a i : ℝ) + 1 / 864) ^ 2 + ((b i : ℝ) - 1 / 864) ^ 2)) =
        (∑ i, (a i : ℝ) ^ 2) + (∑ i, (b i : ℝ) ^ 2) +
          ((∑ i, (a i : ℝ)) - (∑ i, (b i : ℝ))) / 432 + 1 / 864 := by
    calc
      _ = ∑ i, ((a i : ℝ) ^ 2 + (b i : ℝ) ^ 2 +
          ((a i : ℝ) - (b i : ℝ)) / 432 + (1 / (373248 : ℝ))) := by
            apply Finset.sum_congr rfl
            intro i _
            ring
      _ = _ := by
        simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.sum_div]
        simp only [Finset.sum_const, Finset.card_fin, nsmul_eq_mul]
        norm_num
  rw [hexpand]
  rcases (show (∑ i, a i) ≤ 0 ∨ 1 ≤ (∑ i, a i) by omega) with h | h
  · have hm : (∑ i, (a i : ℝ)) ≤ 0 := by exact_mod_cast h
    linarith
  · have hm : (1 : ℝ) ≤ ∑ i, (a i : ℝ) := by exact_mod_cast h
    linarith

/-- The midpoint branch lower bound is attained by zero first-half windings
and a single second-half winding. -/
theorem berryCentral_midpoint_branch_sharp :
    ∃ a b : Fin 432 → ℤ, (∑ i, a i) + (∑ i, b i) = 1 ∧
      (∑ i, (((a i : ℝ) + 1 / 864) ^ 2 + ((b i : ℝ) - 1 / 864) ^ 2)) =
        (863 / 864 : ℝ) := by
  refine ⟨fun _ => 0, fun i => if i = 0 then 1 else 0, ?_, ?_⟩
  · simp
  · have hp (i : Fin 432) :
        ((0 : ℝ) + 1 / 864) ^ 2 + ((↑(if i = 0 then (1 : ℤ) else 0) : ℝ) - 1 / 864) ^ 2 =
          1 / 373248 + (if i = 0 then (431 / 432 : ℝ) else 0) := by
      by_cases hi : i = 0 <;> simp [hi] <;> norm_num
    simp only [Int.cast_zero]
    simp_rw [hp]
    simp only [Finset.sum_add_distrib, Finset.sum_const, Finset.card_fin, nsmul_eq_mul]
    simp
    norm_num

/-- Numerical consequence of a central-midpoint geodesic-energy reduction.
The reduction itself remains an explicit hypothesis. -/
theorem berryCentral_energy_from_branch_bound (energy : ℝ) (a b : Fin 432 → ℤ)
    (htotal : (∑ i, a i) + (∑ i, b i) = 1)
    (henergy : 2 * Real.pi *
      (∑ i, (((a i : ℝ) + 1 / 864) ^ 2 + ((b i : ℝ) - 1 / 864) ^ 2))
      ≤ energy) :
    Real.pi + Real.pi * (431 / 432) ≤ energy := by
  have hbranch := berryCentral_midpoint_branch_bound a b htotal
  nlinarith [Real.pi_pos]

/-- Flux through a unit-length interval bounds its squared profile integral. -/
theorem berryUnitInterval_flux_bound (f : ℝ → ℝ) (hf : Continuous f) (a b s : ℝ)
    (hab : b - a = 1) (hflux : (∫ u in a..b, f u) = s) :
    s ^ 2 ≤ ∫ u in a..b, (f u) ^ 2 := by
  have hi (g : ℝ → ℝ) (hg : Continuous g) :
      IntervalIntegrable g MeasureTheory.volume a b := hg.intervalIntegrable _ _
  have hsq := intervalIntegral.integral_nonneg_of_forall (μ := MeasureTheory.volume)
    (by linarith : a ≤ b) (f := fun u => (f u - s) ^ 2) (fun u => sq_nonneg _)
  have heq (u : ℝ) : (f u - s) ^ 2 = f u ^ 2 - (2 * s) * f u + s ^ 2 := by ring
  simp_rw [heq] at hsq
  have hsum := intervalIntegral.integral_add (μ := MeasureTheory.volume)
    (f := fun u => f u ^ 2 - (2 * s) * f u) (g := fun _ => s ^ 2)
    (hi _ ((hf.pow 2).sub (continuous_const.mul hf))) (hi _ continuous_const)
  have hsub := intervalIntegral.integral_sub (μ := MeasureTheory.volume)
    (f := fun u => f u ^ 2) (g := fun u => (2 * s) * f u)
    (hi _ (hf.pow 2)) (hi _ (continuous_const.mul hf))
  rw [hsum, hsub, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const, hflux] at hsq
  simp only [smul_eq_mul, hab, one_mul] at hsq
  nlinarith

/-- If the profile differs from its mean at one point, its unit-interval
square bound is strict. -/
theorem berryUnitInterval_flux_bound_strict (f : ℝ → ℝ) (hf : Continuous f)
    (a b s c : ℝ) (hab : b - a = 1) (hflux : (∫ u in a..b, f u) = s)
    (hc : c ∈ Set.Icc a b) (hne : f c ≠ s) :
    s ^ 2 < ∫ u in a..b, (f u) ^ 2 := by
  have hi (g : ℝ → ℝ) (hg : Continuous g) :
      IntervalIntegrable g MeasureTheory.volume a b := hg.intervalIntegrable _ _
  have hsq := intervalIntegral.integral_pos (by linarith : a < b)
    (((hf.sub continuous_const).pow 2).continuousOn)
    (fun u _ => sq_nonneg (f u - s))
    ⟨c, hc, sq_pos_of_ne_zero (sub_ne_zero.mpr hne)⟩
  change 0 < ∫ u in a..b, (f u - s) ^ 2 at hsq
  have heq (u : ℝ) : (f u - s) ^ 2 = f u ^ 2 - (2 * s) * f u + s ^ 2 := by ring
  simp_rw [heq] at hsq
  have hsum := intervalIntegral.integral_add (μ := MeasureTheory.volume)
    (f := fun u => f u ^ 2 - (2 * s) * f u) (g := fun _ => s ^ 2)
    (hi _ ((hf.pow 2).sub (continuous_const.mul hf))) (hi _ continuous_const)
  have hsub := intervalIntegral.integral_sub (μ := MeasureTheory.volume)
    (f := fun u => f u ^ 2) (g := fun u => (2 * s) * f u)
    (hi _ (hf.pow 2)) (hi _ (continuous_const.mul hf))
  rw [hsum, hsub, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const, hflux] at hsq
  simp only [smul_eq_mul, hab, one_mul] at hsq
  nlinarith

private theorem berryDiagonal_hemisphere_sum (w : Fin 432 → ℝ) :
    (∑ i, ((berrySparseWeight i - w i / 2) ^ 2 + (w i / 2) ^ 2)) =
      1 / 2 + (∑ i, (w i - berrySparseWeight i) ^ 2) / 2 := by
  have hsq (i : Fin 432) : berrySparseWeight i ^ 2 = berrySparseWeight i := by
    unfold berrySparseWeight
    split <;> norm_num
  calc
    _ = ∑ i, (berrySparseWeight i ^ 2 / 2 +
        (w i - berrySparseWeight i) ^ 2 / 2) := by
          apply Finset.sum_congr rfl
          intro i _
          ring
    _ = 1 / 2 + (∑ i, (w i - berrySparseWeight i) ^ 2) / 2 := by
      rw [Finset.sum_add_distrib, ← Finset.sum_div, ← Finset.sum_div]
      simp_rw [hsq]
      rw [berrySparseWeight_sum]

/-- Bound the energy using the flux in each hemisphere and the linewise total flux. -/
theorem berryDiagonal_hemisphere_energy_bound (f : Fin 432 → ℝ → ℝ)
    (w : Fin 432 → ℝ)
    (hf : ∀ i, Continuous (f i))
    (hs : ∀ i, (∫ u in (-1 : ℝ)..0, f i u) =
      berrySparseWeight i - w i / 2)
    (hn : ∀ i, (∫ u in (0 : ℝ)..1, f i u) = w i / 2) :
    Real.pi + Real.pi * ∑ i, (w i - berrySparseWeight i) ^ 2 ≤
      2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (f i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (f i u) ^ 2) := by
  have hl (i : Fin 432) := berryUnitInterval_flux_bound (f i) (hf i) (-1) 0
    (berrySparseWeight i - w i / 2) (by norm_num) (hs i)
  have hr (i : Fin 432) := berryUnitInterval_flux_bound (f i) (hf i) 0 1
    (w i / 2) (by norm_num) (hn i)
  have hsum : (∑ i, ((berrySparseWeight i - w i / 2) ^ 2 + (w i / 2) ^ 2)) ≤
      (∑ i, ∫ u in (-1 : ℝ)..0, (f i u) ^ 2) +
        ∑ i, ∫ u in (0 : ℝ)..1, (f i u) ^ 2 := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_le_sum fun i _ => add_le_add (hl i) (hr i)
  rw [berryDiagonal_hemisphere_sum] at hsum
  nlinarith [Real.pi_pos]

/-- Unequal hemisphere means on the first line make the diagonal energy bound
strict for continuous profiles. -/
theorem berryDiagonal_hemisphere_energy_strict (f : Fin 432 → ℝ → ℝ)
    (w : Fin 432 → ℝ) (hf : ∀ i, Continuous (f i))
    (hs : ∀ i, (∫ u in (-1 : ℝ)..0, f i u) =
      berrySparseWeight i - w i / 2)
    (hn : ∀ i, (∫ u in (0 : ℝ)..1, f i u) = w i / 2)
    (hne : w 0 ≠ 1) :
    Real.pi + Real.pi * ∑ i, (w i - berrySparseWeight i) ^ 2 <
      2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (f i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (f i u) ^ 2) := by
  have hl (i : Fin 432) := berryUnitInterval_flux_bound (f i) (hf i) (-1) 0
    (berrySparseWeight i - w i / 2) (by norm_num) (hs i)
  have hr (i : Fin 432) := berryUnitInterval_flux_bound (f i) (hf i) 0 1
    (w i / 2) (by norm_num) (hn i)
  have hdiff : berrySparseWeight 0 - w 0 / 2 ≠ w 0 / 2 := by
    simp only [berrySparseWeight, ite_true]
    intro heq
    apply hne
    linarith
  have hlt : (berrySparseWeight 0 - w 0 / 2) ^ 2 + (w 0 / 2) ^ 2 <
      (∫ u in (-1 : ℝ)..0, (f 0 u) ^ 2) +
        (∫ u in (0 : ℝ)..1, (f 0 u) ^ 2) := by
    by_cases h : f 0 0 = berrySparseWeight 0 - w 0 / 2
    · have hnot : f 0 0 ≠ w 0 / 2 := by rw [h]; exact hdiff
      have hstrong := berryUnitInterval_flux_bound_strict (f 0) (hf 0) 0 1 (w 0 / 2) 0
        (by norm_num) (hn 0) (by norm_num) hnot
      linarith [hl 0]
    · have hstrong := berryUnitInterval_flux_bound_strict (f 0) (hf 0) (-1) 0
        (berrySparseWeight 0 - w 0 / 2) 0 (by norm_num) (hs 0) (by norm_num) h
      linarith [hr 0]
  have hsum : (∑ i, ((berrySparseWeight i - w i / 2) ^ 2 + (w i / 2) ^ 2)) <
      (∑ i, ∫ u in (-1 : ℝ)..0, (f i u) ^ 2) +
        ∑ i, ∫ u in (0 : ℝ)..1, (f i u) ^ 2 := by
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_lt_sum
    · intro i _
      exact add_le_add (hl i) (hr i)
    · exact ⟨0, Finset.mem_univ _, hlt⟩
  rw [berryDiagonal_hemisphere_sum] at hsum
  nlinarith [Real.pi_pos]

/-- Every integer branch of a uniform equatorial holonomy carries a positive energy penalty. -/
theorem berryUniform_integer_branch_bound (k : Fin 432 → ℤ) :
    (431 / 432 : ℝ) ≤
      ∑ i, ((1 / 432 : ℝ) + 2 * (k i : ℝ) - berrySparseWeight i) ^ 2 := by
  have hpoint (i : Fin 432) :
      ((1 / 432 : ℝ) - berrySparseWeight i) ^ 2 ≤
        ((1 / 432 : ℝ) + 2 * (k i : ℝ) - berrySparseWeight i) ^ 2 := by
    rcases (show k i ≤ -1 ∨ k i = 0 ∨ 1 ≤ k i by omega) with hlo | hz | hhi
    · have h : (k i : ℝ) ≤ -1 := by exact_mod_cast hlo
      unfold berrySparseWeight
      split <;> nlinarith
    · rw [hz]
      norm_num
    · have h : (1 : ℝ) ≤ k i := by exact_mod_cast hhi
      unfold berrySparseWeight
      split <;> nlinarith
  have hsum := Finset.sum_le_sum (s := Finset.univ) (fun i _ => hpoint i)
  have huniform : (∑ i : Fin 432, ((1 / 432 : ℝ) - berrySparseWeight i) ^ 2) =
      431 / 432 := by
    have h := berryYangMills_uniform_energy
    rw [berryYangMillsEnergy_formula] at h
    nlinarith [Real.pi_pos]
  rw [huniform] at hsum
  exact hsum

theorem berryUniform_integer_branch_energy (f : Fin 432 → ℝ → ℝ)
    (k : Fin 432 → ℤ) (hf : ∀ i, Continuous (f i))
    (hs : ∀ i, (∫ u in (-1 : ℝ)..0, f i u) =
      berrySparseWeight i - ((1 / 432 : ℝ) + 2 * k i) / 2)
    (hn : ∀ i, (∫ u in (0 : ℝ)..1, f i u) =
      ((1 / 432 : ℝ) + 2 * k i) / 2) :
    Real.pi + Real.pi * (431 / 432) ≤
      2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (f i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (f i u) ^ 2) := by
  have h := berryDiagonal_hemisphere_energy_bound f (fun i => (1 / 432 : ℝ) + 2 * k i)
    hf hs hn
  have hk := berryUniform_integer_branch_bound k
  nlinarith [Real.pi_pos]

/-- No continuous diagonal profile reaches the central bound on any integer
phase branch. -/
theorem berryUniform_integer_branch_energy_strict (f : Fin 432 → ℝ → ℝ)
    (k : Fin 432 → ℤ) (hf : ∀ i, Continuous (f i))
    (hs : ∀ i, (∫ u in (-1 : ℝ)..0, f i u) =
      berrySparseWeight i - ((1 / 432 : ℝ) + 2 * k i) / 2)
    (hn : ∀ i, (∫ u in (0 : ℝ)..1, f i u) =
      ((1 / 432 : ℝ) + 2 * k i) / 2) :
    Real.pi + Real.pi * (431 / 432) <
      2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (f i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (f i u) ^ 2) := by
  have hne : (1 / 432 : ℝ) + 2 * (k 0 : ℝ) ≠ 1 := by
    rcases (show k 0 ≤ 0 ∨ 1 ≤ k 0 by omega) with hk | hk
    · have hkr : (k 0 : ℝ) ≤ 0 := by exact_mod_cast hk
      linarith
    · have hkr : (1 : ℝ) ≤ k 0 := by exact_mod_cast hk
      linarith
  have h := berryDiagonal_hemisphere_energy_strict f
    (fun i => (1 / 432 : ℝ) + 2 * k i) hf hs hn hne
  have hk := berryUniform_integer_branch_bound k
  nlinarith [Real.pi_pos]

/-- Continuity makes the central-holonomy energy gap strict for all diagonal
profiles with the specified line fluxes. -/
theorem berryUniform_holonomy_energy_strict (f : Fin 432 → ℝ → ℝ)
    (hf : ∀ i, Continuous (f i))
    (hflux : ∀ i, (∫ u in (-1 : ℝ)..0, f i u) +
      (∫ u in (0 : ℝ)..1, f i u) = berrySparseWeight i)
    (hhol : ∀ i, Circle.exp (2 * Real.pi * (∫ u in (0 : ℝ)..1, f i u)) =
      Circle.exp (Real.pi / 432)) :
    Real.pi + Real.pi * (431 / 432) <
      2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (f i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (f i u) ^ 2) := by
  have he (i : Fin 432) :
      ∃ k : ℤ, (∫ u in (0 : ℝ)..1, f i u) = ((1 / 432 : ℝ) + 2 * k) / 2 := by
    obtain ⟨k, hk⟩ := Circle.exp_eq_exp.mp (hhol i)
    refine ⟨k, ?_⟩
    have hp := Real.pi_pos
    nlinarith
  choose k hk using he
  apply berryUniform_integer_branch_energy_strict f k hf
  · intro i
    have h := hflux i
    rw [hk i] at h
    linarith
  · exact hk

/-- Central equatorial holonomy is separated from the sparse minimum for every
continuous axisymmetric diagonal curvature profile with the specified line fluxes. -/
theorem berryUniform_holonomy_energy_bound (f : Fin 432 → ℝ → ℝ)
    (hf : ∀ i, Continuous (f i))
    (hflux : ∀ i, (∫ u in (-1 : ℝ)..0, f i u) +
      (∫ u in (0 : ℝ)..1, f i u) = berrySparseWeight i)
    (hhol : ∀ i, Circle.exp (2 * Real.pi * (∫ u in (0 : ℝ)..1, f i u)) =
      Circle.exp (Real.pi / 432)) :
    Real.pi + Real.pi * (431 / 432) ≤
      2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (f i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (f i u) ^ 2) := by
  exact (berryUniform_holonomy_energy_strict f hf hflux hhol).le

end CHO
