module

public import CHO.BerryChartCurvature

@[expose] public section

noncomputable section
open scoped Interval Matrix Matrix.Norms.Frobenius
namespace CHO.BerryBundle

def meridianRadius (u : ℝ) : ℝ := Real.sqrt (1 - u ^ 2)

theorem meridianRadius_sq (u : ℝ) (hu0 : -1 ≤ u) (hu1 : u ≤ 1) :
    meridianRadius u ^ 2 = 1 - u ^ 2 := by
  apply Real.sq_sqrt
  nlinarith

theorem meridianFrame_orthonormal (u : ℝ) (hu0 : -1 ≤ u) (hu1 : u ≤ 1) :
    (-u) ^ 2 + meridianRadius u ^ 2 = 1 ∧
      tangentArea (meridianRadius u) 0 u 0 1 0 (-u) 0 (meridianRadius u) = 1 := by
  have hr := meridianRadius_sq u hu0 hu1
  constructor
  · nlinarith
  · unfold tangentArea
    nlinarith

theorem latitudeFrame_geometry (r u c s : ℝ) (hr : r ^ 2 + u ^ 2 = 1)
    (hc : c ^ 2 + s ^ 2 = 1) :
    (r * c) ^ 2 + (r * s) ^ 2 + u ^ 2 = 1 ∧
      (r * c) * (-s) + (r * s) * c + u * 0 = 0 ∧
      (r * c) * (-u * c) + (r * s) * (-u * s) + u * r = 0 ∧
      (-s) ^ 2 + c ^ 2 = 1 ∧
      (-u * c) ^ 2 + (-u * s) ^ 2 + r ^ 2 = 1 ∧
      (-s) * (-u * c) + c * (-u * s) = 0 ∧
      tangentArea (r * c) (r * s) u (-s) c 0 (-u * c) (-u * s) r = 1 := by
  have hrhc := congrArg (fun z : ℝ => r ^ 2 * z) hc
  have huhc := congrArg (fun z : ℝ => u ^ 2 * z) hc
  have hruh := congrArg (fun z : ℝ => r * u * z) hc
  have harea : tangentArea (r * c) (r * s) u (-s) c 0 (-u * c) (-u * s) r =
      (r ^ 2 + u ^ 2) * (c ^ 2 + s ^ 2) := by
    unfold tangentArea
    ring
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · nlinarith [hrhc]
  · ring
  · nlinarith [hruh]
  · nlinarith [hc]
  · nlinarith [huhc]
  · ring
  · rw [harea, hr, hc]
    norm_num

def northMeridianCurvature (a u : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i =>
    (northChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
      a (meridianRadius u) 0 u 0 1 0 (-u) 0 (meridianRadius u) : ℂ) * Complex.I

def southMeridianCurvature (a u : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i =>
    (southChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
      a (meridianRadius u) 0 u 0 1 0 (-u) 0 (meridianRadius u) : ℂ) * Complex.I

def northLatitudeCurvature (a u φ : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i =>
    (northChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
      a (meridianRadius u * Real.cos φ) (meridianRadius u * Real.sin φ) u
      (-Real.sin φ) (Real.cos φ) 0 (-u * Real.cos φ) (-u * Real.sin φ)
      (meridianRadius u) : ℂ) * Complex.I

def southLatitudeCurvature (a u φ : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i =>
    (southChartCurvature (berrySparseWeight i) (berrySmoothCentralCoefficient a i)
      a (meridianRadius u * Real.cos φ) (meridianRadius u * Real.sin φ) u
      (-Real.sin φ) (Real.cos φ) 0 (-u * Real.cos φ) (-u * Real.sin φ)
      (meridianRadius u) : ℂ) * Complex.I

theorem northLatitudeCurvature_norm_sq (a u φ : ℝ) (ha : 0 < a)
    (hu0 : 0 ≤ u) (hu1 : u ≤ 1) :
    ‖northLatitudeCurvature a u φ‖ ^ 2 =
      ∑ i, berrySmoothCentralProfile a i u ^ 2 := by
  have hr := meridianRadius_sq u (by linarith) hu1
  have hg := latitudeFrame_geometry (meridianRadius u) u (Real.cos φ) (Real.sin φ)
    (by linarith [hr]) (by nlinarith [Real.sin_sq_add_cos_sq φ])
  have ht := northCentralCurvature_norm_sq a
    (meridianRadius u * Real.cos φ) (meridianRadius u * Real.sin φ) u
    (-Real.sin φ) (Real.cos φ) 0 (-u * Real.cos φ) (-u * Real.sin φ)
    (meridianRadius u) ha (by linarith) hg.1 hg.2.1 hg.2.2.1
  simpa only [northLatitudeCurvature, hg.2.2.2.2.2.2, one_pow, one_mul] using ht

theorem southLatitudeCurvature_norm_sq (a u φ : ℝ) (ha : 0 < a)
    (hu0 : -1 ≤ u) (hu1 : u ≤ 0) :
    ‖southLatitudeCurvature a u φ‖ ^ 2 =
      ∑ i, berrySmoothCentralProfile a i u ^ 2 := by
  have hr := meridianRadius_sq u hu0 (by linarith)
  have hg := latitudeFrame_geometry (meridianRadius u) u (Real.cos φ) (Real.sin φ)
    (by linarith [hr]) (by nlinarith [Real.sin_sq_add_cos_sq φ])
  have ht := southCentralCurvature_norm_sq a
    (meridianRadius u * Real.cos φ) (meridianRadius u * Real.sin φ) u
    (-Real.sin φ) (Real.cos φ) 0 (-u * Real.cos φ) (-u * Real.sin φ)
    (meridianRadius u) ha (by linarith) hg.1 hg.2.1 hg.2.2.1
  simpa only [southLatitudeCurvature, hg.2.2.2.2.2.2, one_pow, one_mul] using ht

theorem northMeridianCurvature_norm_sq (a u : ℝ) (ha : 0 < a)
    (hu0 : 0 ≤ u) (hu1 : u ≤ 1) :
    ‖northMeridianCurvature a u‖ ^ 2 =
      ∑ i, berrySmoothCentralProfile a i u ^ 2 := by
  have hr := meridianRadius_sq u (by linarith) hu1
  have ht := northCentralCurvature_norm_sq a (meridianRadius u) 0 u 0 1 0
    (-u) 0 (meridianRadius u) ha (by linarith)
    (by nlinarith [hr]) (by ring) (by ring)
  have harea : tangentArea (meridianRadius u) 0 u 0 1 0 (-u) 0 (meridianRadius u) = 1 := by
    unfold tangentArea
    nlinarith [hr]
  simpa only [northMeridianCurvature, harea, one_pow, one_mul] using ht

theorem southMeridianCurvature_norm_sq (a u : ℝ) (ha : 0 < a)
    (hu0 : -1 ≤ u) (hu1 : u ≤ 0) :
    ‖southMeridianCurvature a u‖ ^ 2 =
      ∑ i, berrySmoothCentralProfile a i u ^ 2 := by
  have hr := meridianRadius_sq u hu0 (by linarith)
  have ht := southCentralCurvature_norm_sq a (meridianRadius u) 0 u 0 1 0
    (-u) 0 (meridianRadius u) ha (by linarith)
    (by nlinarith [hr]) (by ring) (by ring)
  have harea : tangentArea (meridianRadius u) 0 u 0 1 0 (-u) 0 (meridianRadius u) = 1 := by
    unfold tangentArea
    nlinarith [hr]
  simpa only [southMeridianCurvature, harea, one_pow, one_mul] using ht

/-- The chart curvature densities integrated in latitude, with the longitude
factor `2π`; the identification with the sphere measure is separate. -/
def meridianChartEnergy (a : ℝ) : ℝ :=
  2 * Real.pi * (∫ u in (-1 : ℝ)..0, ‖southMeridianCurvature a u‖ ^ 2) +
    2 * Real.pi * (∫ u in (0 : ℝ)..1, ‖northMeridianCurvature a u‖ ^ 2)

/-- Integrals of the chart curvature density in latitude and longitude. -/
def latitudeChartEnergy (a : ℝ) : ℝ :=
  (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (-1 : ℝ)..0,
    ‖southLatitudeCurvature a u φ‖ ^ 2) +
  (∫ φ in (0 : ℝ)..(2 * Real.pi), ∫ u in (0 : ℝ)..1,
    ‖northLatitudeCurvature a u φ‖ ^ 2)

theorem latitudeChartEnergy_eq_meridian (a : ℝ) (ha : 0 < a) :
    latitudeChartEnergy a = meridianChartEnergy a := by
  have hn (φ : ℝ) :
      (∫ u in (0 : ℝ)..1, ‖northLatitudeCurvature a u φ‖ ^ 2) =
        ∫ u in (0 : ℝ)..1, ‖northMeridianCurvature a u‖ ^ 2 := by
    apply intervalIntegral.integral_congr
    intro u hu
    rw [Set.uIcc_of_le (by norm_num : (0 : ℝ) ≤ 1)] at hu
    change ‖northLatitudeCurvature a u φ‖ ^ 2 = ‖northMeridianCurvature a u‖ ^ 2
    rw [northLatitudeCurvature_norm_sq a u φ ha hu.1 hu.2,
      northMeridianCurvature_norm_sq a u ha hu.1 hu.2]
  have hs (φ : ℝ) :
      (∫ u in (-1 : ℝ)..0, ‖southLatitudeCurvature a u φ‖ ^ 2) =
        ∫ u in (-1 : ℝ)..0, ‖southMeridianCurvature a u‖ ^ 2 := by
    apply intervalIntegral.integral_congr
    intro u hu
    rw [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 0)] at hu
    change ‖southLatitudeCurvature a u φ‖ ^ 2 = ‖southMeridianCurvature a u‖ ^ 2
    rw [southLatitudeCurvature_norm_sq a u φ ha hu.1 hu.2,
      southMeridianCurvature_norm_sq a u ha hu.1 hu.2]
  unfold latitudeChartEnergy meridianChartEnergy
  simp_rw [hn, hs, intervalIntegral.integral_const, sub_zero, smul_eq_mul]

theorem meridianChartEnergy_eq_profile (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    meridianChartEnergy a =
      2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, berrySmoothCentralProfile a i u ^ 2) +
      2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, berrySmoothCentralProfile a i u ^ 2) := by
  have hsum (l r : ℝ) :
      (∫ u in l..r, ∑ i, berrySmoothCentralProfile a i u ^ 2) =
        ∑ i, (∫ u in l..r, berrySmoothCentralProfile a i u ^ 2) := by
    simpa only [Finset.sum_const_zero] using
      (intervalIntegral.integral_finsetSum (s := Finset.univ)
        (f := fun i u => berrySmoothCentralProfile a i u ^ 2)
        (fun i _ =>
          ((berrySmoothCentralChart_data a ha ha1 i).1.continuous.pow 2).intervalIntegrable l r))
  unfold meridianChartEnergy
  congr 1
  · rw [← hsum]
    congr 1
    apply intervalIntegral.integral_congr
    intro u hu
    rw [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 0)] at hu
    exact southMeridianCurvature_norm_sq a u ha hu.1 hu.2
  · rw [← hsum]
    congr 1
    apply intervalIntegral.integral_congr
    intro u hu
    rw [Set.uIcc_of_le (by norm_num : (0 : ℝ) ≤ 1)] at hu
    exact northMeridianCurvature_norm_sq a u ha hu.1 hu.2

theorem meridianChartEnergy_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ a : ℝ, 0 < a ∧ a < 1 ∧
      meridianChartEnergy a < Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨a, ha, ha1, he⟩ := berrySmoothCentralProfile_energy_approaches_bound ε hε
  exact ⟨a, ha, ha1, (meridianChartEnergy_eq_profile a ha ha1).symm ▸ he⟩

theorem latitudeChartEnergy_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ a : ℝ, 0 < a ∧ a < 1 ∧
      latitudeChartEnergy a < Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨a, ha, ha1, he⟩ := meridianChartEnergy_approaches_bound ε hε
  exact ⟨a, ha, ha1, (latitudeChartEnergy_eq_meridian a ha).symm ▸ he⟩

end CHO.BerryBundle
