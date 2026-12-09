module

public import CHO.BerryDeterminant
public import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

@[expose] public section

noncomputable section

namespace CHO

open scoped Interval

/-- In spherical coordinates, the diagonal Berry potential is
`sᵢ (1-u)/2 + (wᵢ-sᵢ)(1-u²)/2`, where `u = cos θ`. -/
def berrySphericalPotential (w : Fin 432 → ℝ) (i : Fin 432) (u : ℝ) : ℝ :=
  berrySparseWeight i * ((1 - u) / 2) +
    (w i - berrySparseWeight i) * ((1 - u ^ 2) / 2)

/-- The curvature coefficient relative to the unit-sphere area form. -/
def berryCurvatureProfile (w : Fin 432 → ℝ) (i : Fin 432) (u : ℝ) : ℝ :=
  berrySparseWeight i / 2 + (w i - berrySparseWeight i) * u

theorem berryCarrierForm_sphericalPotential (w : Fin 432 → ℝ) (i : Fin 432)
    (x y u dx dy : ℝ) (hxy : x ^ 2 + y ^ 2 = 1 - u ^ 2)
    (haz : berryAzimuth x y dx dy = x ^ 2 + y ^ 2) (hu : u ≠ -1) :
    berryCarrierForm (berryNorthForm x y u dx dy) w x y dx dy i =
      berrySphericalPotential w i u := by
  have hne : 1 + u ≠ 0 := by
    intro h
    apply hu
    linarith
  have hbase : berryNorthForm x y u dx dy = (1 - u) / 2 := by
    rw [berryNorthForm, haz, hxy]
    field_simp [hne]
    ring
  rw [hbase, berryCarrierForm, berrySphericalPotential]
  rw [haz, hxy]
  ring

theorem berrySphericalPotential_hasDerivAt (w : Fin 432 → ℝ) (i : Fin 432) (u : ℝ) :
    HasDerivAt (berrySphericalPotential w i)
      (-berryCurvatureProfile w i u) u := by
  have h₁ : HasDerivAt (fun x : ℝ => (1 - x) / 2) (-1 / 2) u := by
      simpa using ((hasDerivAt_id u).const_sub 1).div_const 2
  have h₂ : HasDerivAt (fun x : ℝ => (1 - x ^ 2) / 2) (-u) u := by
    have hsq := (hasDerivAt_id u).pow 2
    convert (hsq.const_sub 1).div_const 2 using 1
    · ext x
      change (1 - x ^ 2) / 2 = (1 - x ^ 2) / 2
      rfl
    · dsimp
      rw [pow_one]
      ring
  unfold berrySphericalPotential berryCurvatureProfile
  convert (h₁.const_mul (berrySparseWeight i)).add (h₂.const_mul (w i - berrySparseWeight i))
    using 1
  ring

theorem berryCurvatureProfile_integral (w : Fin 432 → ℝ) (i : Fin 432) :
    (∫ u in (-1 : ℝ)..1, berryCurvatureProfile w i u) = berrySparseWeight i := by
  have h := intervalIntegral.integral_add (μ := MeasureTheory.volume)
    (f := fun _ : ℝ => berrySparseWeight i / 2)
    (g := fun u => (w i - berrySparseWeight i) * u)
    ((continuous_const : Continuous (fun _ : ℝ => berrySparseWeight i / 2))
      |>.intervalIntegrable (μ := MeasureTheory.volume) (-1) 1)
    (((continuous_const.mul continuous_id) :
      Continuous (fun u : ℝ => (w i - berrySparseWeight i) * u))
      |>.intervalIntegrable (μ := MeasureTheory.volume) (-1) 1)
  change (∫ u in (-1 : ℝ)..1, berrySparseWeight i / 2 +
    (w i - berrySparseWeight i) * u) = _
  rw [h, intervalIntegral.integral_const, intervalIntegral.integral_const_mul, integral_id]
  ring

theorem berryCurvatureFlux (w : Fin 432 → ℝ) (i : Fin 432) :
    2 * Real.pi * (∫ u in (-1 : ℝ)..1, berryCurvatureProfile w i u) =
      2 * Real.pi * berrySparseWeight i := by
  rw [berryCurvatureProfile_integral]

theorem berryCurvatureFlux_normalized (w : Fin 432 → ℝ) (i : Fin 432) :
    (2 * Real.pi * (∫ u in (-1 : ℝ)..1, berryCurvatureProfile w i u)) /
        (2 * Real.pi) = berrySparseWeight i := by
  rw [berryCurvatureProfile_integral]
  field_simp

theorem berryCurvatureProfile_sq_integral (w : Fin 432 → ℝ) (i : Fin 432) :
    (∫ u in (-1 : ℝ)..1, (berryCurvatureProfile w i u) ^ 2) =
      berrySparseWeight i / 2 +
        (2 / 3) * (w i - berrySparseWeight i) ^ 2 := by
  let s := berrySparseWeight i
  let d := w i - berrySparseWeight i
  have hs : s ^ 2 = s := by
    dsimp [s, berrySparseWeight]
    split <;> norm_num
  have hpoint (u : ℝ) :
      (berryCurvatureProfile w i u) ^ 2 =
        (s / 2) ^ 2 + (s / 2 * d * 2) * u + d ^ 2 * u ^ 2 := by
    dsimp [berryCurvatureProfile, s, d]
    ring
  have h₂ := intervalIntegral.integral_add (μ := MeasureTheory.volume)
    (f := fun u : ℝ => (s / 2) ^ 2 + (s / 2 * d * 2) * u)
    (g := fun u => d ^ 2 * u ^ 2)
    (((continuous_const.add (continuous_id.const_mul _)) :
      Continuous (fun u : ℝ => (s / 2) ^ 2 + (s / 2 * d * 2) * u))
      |>.intervalIntegrable (μ := MeasureTheory.volume) (-1) 1)
    (((continuous_id.pow 2).const_mul _) |>.intervalIntegrable
      (μ := MeasureTheory.volume) (-1) 1)
  have h₁ := intervalIntegral.integral_add (μ := MeasureTheory.volume)
    (f := fun _ : ℝ => (s / 2) ^ 2)
    (g := fun u => (s / 2 * d * 2) * u)
    ((continuous_const : Continuous (fun _ : ℝ => (s / 2) ^ 2))
      |>.intervalIntegrable (μ := MeasureTheory.volume) (-1) 1)
    (((continuous_id.const_mul _) : Continuous (fun u : ℝ => (s / 2 * d * 2) * u))
      |>.intervalIntegrable (μ := MeasureTheory.volume) (-1) 1)
  simp_rw [hpoint]
  rw [h₂, h₁, intervalIntegral.integral_const, intervalIntegral.integral_const_mul,
    integral_id, intervalIntegral.integral_const_mul, integral_pow]
  norm_num
  nlinarith [hs]

/-- Round-sphere Yang--Mills energy of the diagonal curvature profiles;
the sphere area measure is `2π du` after integrating the azimuth. -/
def berryYangMillsEnergy (w : Fin 432 → ℝ) : ℝ :=
  2 * Real.pi * ∑ i, ∫ u in (-1 : ℝ)..1, (berryCurvatureProfile w i u) ^ 2

theorem berryYangMillsEnergy_formula (w : Fin 432 → ℝ) :
    berryYangMillsEnergy w =
      Real.pi + (4 * Real.pi / 3) *
        ∑ i, (w i - berrySparseWeight i) ^ 2 := by
  unfold berryYangMillsEnergy
  simp_rw [berryCurvatureProfile_sq_integral]
  rw [Finset.sum_add_distrib]
  have hs : ∑ i, berrySparseWeight i / 2 = 1 / 2 := by
    rw [← Finset.sum_div, berrySparseWeight_sum]
  have hd :
      (∑ i, (2 / 3) * (w i - berrySparseWeight i) ^ 2) =
        (2 / 3) * ∑ i, (w i - berrySparseWeight i) ^ 2 := by
    rw [← Finset.mul_sum]
  rw [hs, hd]
  ring

theorem berryYangMillsEnergy_lower_bound (w : Fin 432 → ℝ) :
    Real.pi ≤ berryYangMillsEnergy w := by
  rw [berryYangMillsEnergy_formula]
  have hs : 0 ≤ ∑ i, (w i - berrySparseWeight i) ^ 2 :=
    Finset.sum_nonneg fun i _ => sq_nonneg _
  have hc : 0 ≤ 4 * Real.pi / 3 := by positivity
  linarith [mul_nonneg hc hs]

theorem berryYangMills_sparse_minimum :
    berryYangMillsEnergy berrySparseWeight = Real.pi := by
  rw [berryYangMillsEnergy_formula]
  simp

theorem berryYangMills_sparse_unique_minimizer (w : Fin 432 → ℝ) :
    berryYangMillsEnergy w = Real.pi ↔ w = berrySparseWeight := by
  constructor
  · intro h
    rw [berryYangMillsEnergy_formula] at h
    have hsum : ∑ i, (w i - berrySparseWeight i) ^ 2 = 0 := by
      nlinarith [Real.pi_pos]
    funext i
    have hi := (Finset.sum_eq_zero_iff_of_nonneg
      (fun j _ => sq_nonneg (w j - berrySparseWeight j))).mp hsum i (Finset.mem_univ i)
    exact sub_eq_zero.mp (by nlinarith [hi])
  · rintro rfl
    exact berryYangMills_sparse_minimum

theorem berryYangMills_uniform_energy :
    berryYangMillsEnergy (fun _ => 1 / 432) =
      Real.pi + (4 * Real.pi / 3) * (431 / 432) := by
  rw [berryYangMillsEnergy_formula]
  have hs :
      (∑ i : Fin 432, ((1 / 432 : ℝ) - berrySparseWeight i) ^ 2) = 431 / 432 := by
    have hp (i : Fin 432) :
        ((1 / 432 : ℝ) - berrySparseWeight i) ^ 2 =
          (1 / 432 : ℝ) ^ 2 +
            (if i = 0 then (1 / 432 - 1) ^ 2 - (1 / 432 : ℝ) ^ 2 else 0) := by
      simp [berrySparseWeight]
      split_ifs <;> ring
    rw [Finset.sum_congr rfl (fun i _ => hp i), Finset.sum_add_distrib,
      Fintype.sum_ite_eq' (0 : Fin 432)]
    simp only [Finset.sum_const, Finset.card_fin, nsmul_eq_mul, Nat.cast_ofNat]
    norm_num
  rw [hs]

theorem berryYangMills_uniform_not_minimal :
    Real.pi < berryYangMillsEnergy (fun _ => 1 / 432) := by
  rw [berryYangMills_uniform_energy]
  have hpi : 0 < Real.pi := Real.pi_pos
  nlinarith

theorem berryYangMills_uniform_energy_gap :
    berryYangMillsEnergy (fun _ => 1 / 432) - berryYangMillsEnergy berrySparseWeight =
      (4 * Real.pi / 3) * (431 / 432) := by
  rw [berryYangMills_uniform_energy, berryYangMills_sparse_minimum]
  ring

theorem berryYangMills_global_obstruction_to_uniform_curvature
    (w : Fin 432 → ℝ) (_hw : ∑ i, w i = 1)
    (hcentral : ∀ i u, berryCurvatureProfile w i u = 1 / 864) : False := by
  have hflux := berryCurvatureProfile_integral w 0
  simp_rw [hcentral] at hflux
  rw [intervalIntegral.integral_const] at hflux
  norm_num [berrySparseWeight] at hflux

end CHO
