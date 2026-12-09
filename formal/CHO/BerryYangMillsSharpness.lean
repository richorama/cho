module

public import CHO.BerryYangMillsBounds
public import CHO.BerryHolonomyVariation
public import Mathlib.Analysis.Calculus.Deriv.Prod
public import Mathlib.Analysis.SpecialFunctions.Sqrt

@[expose] public section

noncomputable section
open scoped Interval Topology
open Filter
open unitInterval
namespace CHO

private def sigmoid (a u : ℝ) : ℝ := u / Real.sqrt (u ^ 2 + a ^ 4)

/-- A smooth primitive for the nonconstant part of the central profile. -/
def berrySmoothCorrection (a u : ℝ) : ℝ :=
  Real.sqrt (1 + a ^ 4) - Real.sqrt (u ^ 2 + a ^ 4)

theorem berrySmoothCorrection_smooth (a : ℝ) (ha : 0 < a) :
    ContDiff ℝ ⊤ (berrySmoothCorrection a) := by
  have hp (u : ℝ) : 0 < u ^ 2 + a ^ 4 := by positivity
  unfold berrySmoothCorrection
  have hpoly : ContDiff ℝ ⊤ (fun u : ℝ => u ^ 2 + a ^ 4) := by fun_prop
  exact contDiff_const.sub (hpoly.sqrt (fun u => ne_of_gt (hp u)))

theorem berrySmoothCorrection_deriv (a u : ℝ) (ha : 0 < a) :
    HasDerivAt (berrySmoothCorrection a) (-u / Real.sqrt (u ^ 2 + a ^ 4)) u := by
  have hp : 0 < u ^ 2 + a ^ 4 := by positivity
  have h := (((hasDerivAt_id u).pow 2).add_const (a ^ 4)).sqrt (ne_of_gt hp)
  simp only [Pi.pow_apply, id_eq, Nat.reduceSub, pow_one, Nat.cast_ofNat, mul_one] at h
  have h' := h.const_sub (Real.sqrt (1 + a ^ 4))
  convert h' using 1
  · rfl
  · ring

theorem berrySmoothCorrection_ratio (a u : ℝ) (ha : 0 < a) :
    berrySmoothCorrection a u =
      (1 - u ^ 2) / (Real.sqrt (1 + a ^ 4) + Real.sqrt (u ^ 2 + a ^ 4)) := by
  have h1 : 0 < 1 + a ^ 4 := by positivity
  have h2 : 0 < u ^ 2 + a ^ 4 := by positivity
  have hs : Real.sqrt (1 + a ^ 4) + Real.sqrt (u ^ 2 + a ^ 4) ≠ 0 := by positivity
  have hsq1 := Real.sq_sqrt h1.le
  have hsq2 := Real.sq_sqrt h2.le
  apply (eq_div_iff hs).2
  unfold berrySmoothCorrection
  nlinarith

/-- Cartesian coefficient of the globally smooth deformation one-form. -/
def berrySmoothChartDeformation (a : ℝ) (p : ℝ × ℝ × ℝ × ℝ × ℝ) : ℝ :=
  berryAzimuth p.1 p.2.1 p.2.2.2.1 p.2.2.2.2 /
    (Real.sqrt (1 + a ^ 4) + Real.sqrt (p.2.2.1 ^ 2 + a ^ 4))

theorem berrySmoothChartDeformation_smooth (a : ℝ) (ha : 0 < a) :
    ContDiff ℝ ⊤ (berrySmoothChartDeformation a) := by
  have hp (p : ℝ × ℝ × ℝ × ℝ × ℝ) : 0 < p.2.2.1 ^ 2 + a ^ 4 := by positivity
  have hpoly : ContDiff ℝ ⊤ (fun p : ℝ × ℝ × ℝ × ℝ × ℝ => p.2.2.1 ^ 2 + a ^ 4) := by
    fun_prop
  have hroot := hpoly.sqrt (fun p => ne_of_gt (hp p))
  have hnum : ContDiff ℝ ⊤
      (fun p : ℝ × ℝ × ℝ × ℝ × ℝ => berryAzimuth p.1 p.2.1 p.2.2.2.1 p.2.2.2.2) := by
    unfold berryAzimuth
    fun_prop
  unfold berrySmoothChartDeformation
  apply hnum.div (contDiff_const.add hroot)
  intro p
  have hpos : 0 < Real.sqrt (1 + a ^ 4) + Real.sqrt (p.2.2.1 ^ 2 + a ^ 4) := by positivity
  exact ne_of_gt hpos

/-- A north or south Berry chart form plus the same smooth deformation. -/
def berrySmoothChartForm (base s c a x y u dx dy : ℝ) : ℝ :=
  s * base + c * berryAzimuth x y dx dy /
    (Real.sqrt (1 + a ^ 4) + Real.sqrt (u ^ 2 + a ^ 4))

theorem berrySmoothChartForm_north_smooth (s c a : ℝ) (ha : 0 < a) :
    ContDiffOn ℝ ⊤
      (fun p : ℝ × ℝ × ℝ × ℝ × ℝ =>
        berrySmoothChartForm (berryNorthForm p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2)
          s c a p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2)
      {p | p.2.2.1 ≠ -1} := by
  have hnum : ContDiff ℝ ⊤
      (fun p : ℝ × ℝ × ℝ × ℝ × ℝ => berryAzimuth p.1 p.2.1 p.2.2.2.1 p.2.2.2.2) := by
    unfold berryAzimuth
    fun_prop
  have hden : ContDiff ℝ ⊤ (fun p : ℝ × ℝ × ℝ × ℝ × ℝ => 2 * (1 + p.2.2.1)) := by
    fun_prop
  have hbase := hnum.contDiffOn.div hden.contDiffOn
    (fun p hp => by
      have h : p.2.2.1 ≠ -1 := hp
      apply mul_ne_zero (by norm_num)
      intro hz
      apply h
      linarith)
  have h : ContDiffOn ℝ ⊤
      (fun p : ℝ × ℝ × ℝ × ℝ × ℝ =>
        s * (berryAzimuth p.1 p.2.1 p.2.2.2.1 p.2.2.2.2 / (2 * (1 + p.2.2.1))) +
          c * berrySmoothChartDeformation a p) {p | p.2.2.1 ≠ -1} :=
    (contDiffOn_const.mul hbase).add
      (contDiffOn_const.mul (berrySmoothChartDeformation_smooth a ha).contDiffOn)
  convert h using 1
  funext p
  simp [berrySmoothChartForm, berrySmoothChartDeformation, berryNorthForm, mul_div_assoc]

theorem berrySmoothChartForm_south_smooth (s c a : ℝ) (ha : 0 < a) :
    ContDiffOn ℝ ⊤
      (fun p : ℝ × ℝ × ℝ × ℝ × ℝ =>
        berrySmoothChartForm (berrySouthForm p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2)
          s c a p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2)
      {p | p.2.2.1 ≠ 1} := by
  have hnum : ContDiff ℝ ⊤
      (fun p : ℝ × ℝ × ℝ × ℝ × ℝ => -berryAzimuth p.1 p.2.1 p.2.2.2.1 p.2.2.2.2) := by
    unfold berryAzimuth
    fun_prop
  have hden : ContDiff ℝ ⊤ (fun p : ℝ × ℝ × ℝ × ℝ × ℝ => 2 * (1 - p.2.2.1)) := by
    fun_prop
  have hbase := hnum.contDiffOn.div hden.contDiffOn
    (fun p hp => by
      have h : p.2.2.1 ≠ 1 := hp
      apply mul_ne_zero (by norm_num)
      intro hz
      apply h
      linarith)
  have h : ContDiffOn ℝ ⊤
      (fun p : ℝ × ℝ × ℝ × ℝ × ℝ =>
        s * (-berryAzimuth p.1 p.2.1 p.2.2.2.1 p.2.2.2.2 / (2 * (1 - p.2.2.1))) +
          c * berrySmoothChartDeformation a p) {p | p.2.2.1 ≠ 1} :=
    (contDiffOn_const.mul hbase).add
      (contDiffOn_const.mul (berrySmoothChartDeformation_smooth a ha).contDiffOn)
  convert h using 1
  funext p
  simp [berrySmoothChartForm, berrySmoothChartDeformation, berrySouthForm, mul_div_assoc]

theorem berrySmoothChartForm_overlap (s c a x y u dx dy : ℝ)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1) (hn : -1 < u) (hp : u < 1) :
    berrySmoothChartForm (berryNorthForm x y u dx dy) s c a x y u dx dy -
      berrySmoothChartForm (berrySouthForm x y u dx dy) s c a x y u dx dy =
        s * berryTransitionForm x y dx dy := by
  rw [← berryForms_overlap x y u dx dy hs hn hp]
  unfold berrySmoothChartForm
  ring

theorem berrySmoothChartForm_north (s c a x y u dx dy : ℝ) (ha : 0 < a)
    (hxy : x ^ 2 + y ^ 2 = 1 - u ^ 2)
    (haz : berryAzimuth x y dx dy = x ^ 2 + y ^ 2) (hu : u ≠ -1) :
    berrySmoothChartForm (berryNorthForm x y u dx dy) s c a x y u dx dy =
      s * ((1 - u) / 2) + c * berrySmoothCorrection a u := by
  have hne : 1 + u ≠ 0 := by intro h; apply hu; linarith
  have hbase : berryNorthForm x y u dx dy = (1 - u) / 2 := by
    rw [berryNorthForm, haz, hxy]
    field_simp [hne]
    ring
  rw [berrySmoothChartForm, hbase, haz, hxy, berrySmoothCorrection_ratio a u ha]
  ring

theorem berrySmoothChartForm_south (s c a x y u dx dy : ℝ) (ha : 0 < a)
    (hxy : x ^ 2 + y ^ 2 = 1 - u ^ 2)
    (haz : berryAzimuth x y dx dy = x ^ 2 + y ^ 2) (hu : u ≠ 1) :
    berrySmoothChartForm (berrySouthForm x y u dx dy) s c a x y u dx dy =
      -(s * ((1 + u) / 2)) + c * berrySmoothCorrection a u := by
  have hne : 1 - u ≠ 0 := by intro h; apply hu; linarith
  have hbase : berrySouthForm x y u dx dy = -(1 + u) / 2 := by
    rw [berrySouthForm, haz, hxy]
    field_simp [hne]
    ring
  rw [berrySmoothChartForm, hbase, haz, hxy, berrySmoothCorrection_ratio a u ha]
  ring

theorem berrySmoothChartForm_north_deriv (s c a u : ℝ) (ha : 0 < a) :
    HasDerivAt (fun v => s * ((1 - v) / 2) + c * berrySmoothCorrection a v)
      (-(s / 2 + c * (u / Real.sqrt (u ^ 2 + a ^ 4)))) u := by
  have h := ((((hasDerivAt_id u).const_sub 1).div_const 2).const_mul s).add
    ((berrySmoothCorrection_deriv a u ha).const_mul c)
  convert h using 1
  · rfl
  · ring

theorem berrySmoothChartForm_south_deriv (s c a u : ℝ) (ha : 0 < a) :
    HasDerivAt (fun v => -(s * ((1 + v) / 2)) + c * berrySmoothCorrection a v)
      (-(s / 2 + c * (u / Real.sqrt (u ^ 2 + a ^ 4)))) u := by
  have h := (((((hasDerivAt_id u).const_add 1).div_const 2).const_mul s).neg).add
    ((berrySmoothCorrection_deriv a u ha).const_mul c)
  convert h using 1
  · rfl
  · ring

private theorem sigmoid_smooth (a : ℝ) (ha : 0 < a) :
    ContDiff ℝ ⊤ (sigmoid a) := by
  have hp (u : ℝ) : 0 < u ^ 2 + a ^ 4 := by positivity
  unfold sigmoid
  have hpoly : ContDiff ℝ ⊤ (fun u : ℝ => u ^ 2 + a ^ 4) := by fun_prop
  have hroot := hpoly.sqrt (fun u => ne_of_gt (hp u))
  exact contDiff_id.div hroot (fun u => ne_of_gt (Real.sqrt_pos.mpr (hp u)))

private theorem sigmoid_odd (a u : ℝ) : sigmoid a (-u) = -sigmoid a u := by
  simp [sigmoid, neg_div]

private theorem sigmoid_bounds (a : ℝ) (ha : 0 < a) {u : ℝ} (hu : 0 ≤ u) :
    0 ≤ sigmoid a u ∧ sigmoid a u ≤ 1 := by
  have hp : 0 < u ^ 2 + a ^ 4 := by positivity
  have hs : 0 < Real.sqrt (u ^ 2 + a ^ 4) := Real.sqrt_pos.mpr hp
  have hsq := Real.sq_sqrt hp.le
  have hsu : u ≤ Real.sqrt (u ^ 2 + a ^ 4) := by
    have ha4 : 0 ≤ a ^ 4 := by positivity
    nlinarith
  constructor
  · exact div_nonneg hu hs.le
  · unfold sigmoid
    exact (div_le_one hs).mpr hsu

private theorem sigmoid_lower (a : ℝ) (ha : 0 < a) (ha1 : a ≤ 1)
    {u : ℝ} (hu : a ≤ u) : 1 - a ≤ sigmoid a u := by
  have hp : 0 < u ^ 2 + a ^ 4 := by positivity
  have hs : 0 < Real.sqrt (u ^ 2 + a ^ 4) := Real.sqrt_pos.mpr hp
  have hsq := Real.sq_sqrt hp.le
  have hsu : Real.sqrt (u ^ 2 + a ^ 4) ≤ u + a ^ 2 := by
    have hmul := mul_nonneg (show 0 ≤ u by linarith) (sq_nonneg a)
    nlinarith
  have hmul := mul_nonneg (show 0 ≤ 1 - a by linarith) (sub_nonneg.mpr hsu)
  have hmul' := mul_nonneg (show 0 ≤ a by linarith) (show 0 ≤ u - a by linarith)
  have hmul'' := mul_nonneg (sq_nonneg a) (show 0 ≤ a by linarith)
  unfold sigmoid
  apply (le_div_iff₀ hs).mpr
  nlinarith

private def mean (a : ℝ) : ℝ := ∫ u in (0 : ℝ)..1, sigmoid a u
private def squareMean (a : ℝ) : ℝ := ∫ u in (0 : ℝ)..1, sigmoid a u ^ 2

private theorem mean_eq_correction (a : ℝ) (ha : 0 < a) :
    mean a = berrySmoothCorrection a 0 := by
  have hg := (sigmoid_smooth a ha).continuous
  have h := intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun u _ => by
      change HasDerivAt (berrySmoothCorrection a) (-(sigmoid a u)) u
      simpa only [sigmoid, neg_div] using berrySmoothCorrection_deriv a u ha)
    ((hg.neg).intervalIntegrable (μ := MeasureTheory.volume) 0 1)
  change (∫ u in (0 : ℝ)..1, -(sigmoid a u)) =
    berrySmoothCorrection a 1 - berrySmoothCorrection a 0 at h
  rw [intervalIntegral.integral_neg] at h
  have h1 : berrySmoothCorrection a 1 = 0 := by simp [berrySmoothCorrection]
  rw [h1] at h
  change -(mean a) = _ at h
  linarith

private theorem mean_lower (a : ℝ) (ha : 0 < a) (ha1 : a ≤ 1) :
    (1 - a) ^ 2 ≤ mean a := by
  have hg := (sigmoid_smooth a ha).continuous
  have hi := hg.intervalIntegrable (μ := MeasureTheory.volume)
  have h₀ : 0 ≤ ∫ u in (0 : ℝ)..a, sigmoid a u := by
    apply intervalIntegral.integral_nonneg (by linarith)
    intro u hu
    exact (sigmoid_bounds a ha hu.1).1
  have h₁ : (1 - a) * (1 - a) ≤ ∫ u in a..(1 : ℝ), sigmoid a u := by
    have h := intervalIntegral.integral_mono_on ha1
      (continuous_const.intervalIntegrable (μ := MeasureTheory.volume) a 1) (hi a 1)
      (fun u hu => sigmoid_lower a ha ha1 hu.1)
    change (∫ _ in a..(1 : ℝ), 1 - a) ≤ _ at h
    rw [intervalIntegral.integral_const] at h
    simp only [smul_eq_mul] at h
    exact h
  have hadd := intervalIntegral.integral_add_adjacent_intervals (hi 0 a) (hi a 1)
  unfold mean
  nlinarith

private theorem squareMean_upper (a : ℝ) (ha : 0 < a) :
    squareMean a ≤ 1 := by
  have hg := (sigmoid_smooth a ha).continuous
  have h := intervalIntegral.integral_mono_on (by norm_num : (0 : ℝ) ≤ 1)
    (f := fun u => sigmoid a u ^ 2) (g := fun _ => 1)
    ((hg.pow 2).intervalIntegrable (μ := MeasureTheory.volume) 0 1)
    (continuous_const.intervalIntegrable (μ := MeasureTheory.volume) 0 1)
    (fun u hu => by
      have hb := sigmoid_bounds a ha hu.1
      nlinarith)
  change (∫ u in (0 : ℝ)..1, sigmoid a u ^ 2) ≤ ∫ _ in (0 : ℝ)..1, (1 : ℝ) at h
  simpa [squareMean] using h

private theorem mean_pos (a : ℝ) (ha : 0 < a) (ha1 : a < 1) : 0 < mean a := by
  have hl := mean_lower a ha ha1.le
  have hp : 0 < (1 - a) ^ 2 := sq_pos_of_pos (by linarith)
  linarith

private theorem linear_int (g : ℝ → ℝ) (hg : Continuous g) (a b p q : ℝ) :
    (∫ u in a..b, p + q * g u) = (b - a) * p + q * (∫ u in a..b, g u) := by
  rw [intervalIntegral.integral_add
    (f := fun _ : ℝ => p) (g := fun u => q * g u)
    (continuous_const.intervalIntegrable _ _)
    ((continuous_const.mul hg).intervalIntegrable _ _),
    intervalIntegral.integral_const, intervalIntegral.integral_const_mul]
  rfl

private theorem linear_sq_int (g : ℝ → ℝ) (hg : Continuous g) (a b p q : ℝ) :
    (∫ u in a..b, (p + q * g u) ^ 2) =
      (b - a) * p ^ 2 + (2 * p * q) * (∫ u in a..b, g u) +
        q ^ 2 * (∫ u in a..b, (g u) ^ 2) := by
  have heq (u : ℝ) :
      (p + q * g u) ^ 2 = p ^ 2 + (2 * p * q) * g u + q ^ 2 * (g u) ^ 2 := by ring
  simp_rw [heq]
  rw [intervalIntegral.integral_add
    (f := fun u => p ^ 2 + (2 * p * q) * g u)
    (g := fun u => q ^ 2 * (g u) ^ 2)
    ((continuous_const.add (continuous_const.mul hg)).intervalIntegrable _ _)
    ((continuous_const.mul (hg.pow 2)).intervalIntegrable _ _),
    linear_int g hg, intervalIntegral.integral_const_mul]

private theorem sigmoid_int_neg (a : ℝ) :
    (∫ u in (-1 : ℝ)..0, sigmoid a u) = -mean a := by
  have h := intervalIntegral.integral_comp_neg (f := sigmoid a) (a := 0) (b := 1)
  simp only [sigmoid_odd, intervalIntegral.integral_neg, neg_zero] at h
  exact h.symm

private theorem sigmoid_sq_int_neg (a : ℝ) :
    (∫ u in (-1 : ℝ)..0, (sigmoid a u) ^ 2) = squareMean a := by
  have h := intervalIntegral.integral_comp_neg
    (f := fun u => (sigmoid a u) ^ 2) (a := 0) (b := 1)
  simp only [sigmoid_odd, neg_sq, neg_zero] at h
  exact h.symm

private def profile (a : ℝ) (i : Fin 432) (u : ℝ) : ℝ :=
  berrySparseWeight i / 2 +
    ((1 / 432 : ℝ) - berrySparseWeight i) / (2 * mean a) * sigmoid a u

def berrySmoothCentralCoefficient (a : ℝ) (i : Fin 432) : ℝ :=
  ((1 / 432 : ℝ) - berrySparseWeight i) /
    (2 * ∫ u in (0 : ℝ)..1, u / Real.sqrt (u ^ 2 + a ^ 4))

def berrySmoothCentralProfile (a : ℝ) (i : Fin 432) (u : ℝ) : ℝ :=
  berrySparseWeight i / 2 +
    berrySmoothCentralCoefficient a i * (u / Real.sqrt (u ^ 2 + a ^ 4))

theorem berrySmoothCentralCoefficient_sum (a : ℝ) :
    ∑ i, berrySmoothCentralCoefficient a i = 0 := by
  change (∑ i, ((1 / 432 : ℝ) - berrySparseWeight i) /
    (2 * ∫ u in (0 : ℝ)..1, u / Real.sqrt (u ^ 2 + a ^ 4))) = 0
  rw [← Finset.sum_div, Finset.sum_sub_distrib]
  have hu : (∑ _i : Fin 432, (1 / 432 : ℝ)) = 1 := berryEquator_uniform_weight_sum
  rw [hu, berrySparseWeight_sum]
  simp

/-- The deformation preserves the Berry curvature trace at every latitude. -/
theorem berrySmoothCentralProfile_sum (a u : ℝ) :
    (∑ i, berrySmoothCentralProfile a i u) = (1 / 2 : ℝ) := by
  simp only [berrySmoothCentralProfile, Finset.sum_add_distrib, ← Finset.sum_div,
    ← Finset.sum_mul, berrySparseWeight_sum, berrySmoothCentralCoefficient_sum,
    zero_mul, add_zero]

/-- Both smooth chart forms have the unchanged Berry determinant coefficient. -/
theorem berrySmoothCentralChartForm_trace (a base x y u dx dy : ℝ) :
    (∑ i, berrySmoothChartForm base (berrySparseWeight i)
      (berrySmoothCentralCoefficient a i) a x y u dx dy) = base := by
  simp only [berrySmoothChartForm, Finset.sum_add_distrib, ← Finset.sum_mul,
    ← Finset.sum_div, berrySparseWeight_sum, berrySmoothCentralCoefficient_sum,
    zero_mul, zero_div, one_mul, add_zero]

example (a u : ℝ) (ha : 0 < a) (i : Fin 432) :
    HasDerivAt (fun v => berrySparseWeight i * ((1 - v) / 2) +
      ((1 / 432 : ℝ) - berrySparseWeight i) / (2 * mean a) * berrySmoothCorrection a v)
      (-profile a i u) u :=
  berrySmoothChartForm_north_deriv _ _ a u ha

example (a u : ℝ) (ha : 0 < a) (i : Fin 432) :
    HasDerivAt (fun v => -(berrySparseWeight i * ((1 + v) / 2)) +
      ((1 / 432 : ℝ) - berrySparseWeight i) / (2 * mean a) * berrySmoothCorrection a v)
      (-profile a i u) u :=
  berrySmoothChartForm_south_deriv _ _ a u ha

private theorem profile_smooth (a : ℝ) (ha : 0 < a) (i : Fin 432) :
    ContDiff ℝ ⊤ (profile a i) := by
  unfold profile
  exact contDiff_const.add (contDiff_const.mul (sigmoid_smooth a ha))

private theorem profile_north (a : ℝ) (ha : 0 < a) (ha1 : a < 1) (i : Fin 432) :
    (∫ u in (0 : ℝ)..1, profile a i u) = (1 / 432 : ℝ) / 2 := by
  have hm : mean a ≠ 0 := ne_of_gt (mean_pos a ha ha1)
  unfold profile
  rw [linear_int (sigmoid a) (sigmoid_smooth a ha).continuous]
  change (1 - 0) * (berrySparseWeight i / 2) +
    (((1 / 432 : ℝ) - berrySparseWeight i) / (2 * mean a)) * mean a = _
  field_simp [hm]
  ring

theorem berrySmoothCentralProfile_north_integral (a : ℝ) (ha : 0 < a) (ha1 : a < 1)
    (i : Fin 432) :
    (∫ u in (0 : ℝ)..1, berrySmoothCentralProfile a i u) = (1 / 432 : ℝ) / 2 :=
  profile_north a ha ha1 i

/-- The deformation coefficient of the flux-carrying line is negative. -/
theorem berrySmoothCentralCoefficient_zero_neg (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    berrySmoothCentralCoefficient a 0 < 0 := by
  change ((1 / 432 : ℝ) - berrySparseWeight 0) / (2 * mean a) < 0
  apply div_neg_of_neg_of_pos
  · norm_num [berrySparseWeight]
  · have hm := mean_pos a ha ha1
    positivity

private theorem profile_north_equator (a : ℝ) (ha : 0 < a) (ha1 : a < 1) (i : Fin 432) :
    berrySparseWeight i / 2 +
      ((1 / 432 : ℝ) - berrySparseWeight i) / (2 * mean a) *
        berrySmoothCorrection a 0 = (1 / 432 : ℝ) / 2 := by
  rw [← mean_eq_correction a ha]
  have hm : mean a ≠ 0 := ne_of_gt (mean_pos a ha ha1)
  field_simp [hm]
  ring

/-- The central coefficient gives the same equatorial value in every line. -/
theorem berrySmoothCentralCoefficient_equator (a : ℝ) (ha : 0 < a) (ha1 : a < 1)
    (i : Fin 432) :
    berrySparseWeight i / 2 +
      berrySmoothCentralCoefficient a i * berrySmoothCorrection a 0 = (1 / 432 : ℝ) / 2 := by
  change berrySparseWeight i / 2 +
    ((1 / 432 : ℝ) - berrySparseWeight i) / (2 * mean a) *
      berrySmoothCorrection a 0 = _
  exact profile_north_equator a ha ha1 i

private theorem profile_south (a : ℝ) (ha : 0 < a) (ha1 : a < 1) (i : Fin 432) :
    (∫ u in (-1 : ℝ)..0, profile a i u) = berrySparseWeight i - (1 / 432 : ℝ) / 2 := by
  have hm : mean a ≠ 0 := ne_of_gt (mean_pos a ha ha1)
  unfold profile
  rw [linear_int (sigmoid a) (sigmoid_smooth a ha).continuous, sigmoid_int_neg]
  field_simp [hm]
  ring

/-- The explicit smooth profile has compatible chart potentials with the
prescribed flux and central equatorial phase. -/
theorem berrySmoothCentralChart_data (a : ℝ) (ha : 0 < a) (ha1 : a < 1) (i : Fin 432) :
    ContDiff ℝ ⊤ (berrySmoothCentralProfile a i) ∧
      (∀ u, HasDerivAt
        (fun v => berrySparseWeight i * ((1 - v) / 2) +
          berrySmoothCentralCoefficient a i * berrySmoothCorrection a v)
        (-berrySmoothCentralProfile a i u) u) ∧
      (∀ u, HasDerivAt
        (fun v => -(berrySparseWeight i * ((1 + v) / 2)) +
          berrySmoothCentralCoefficient a i * berrySmoothCorrection a v)
        (-berrySmoothCentralProfile a i u) u) ∧
      (∫ u in (-1 : ℝ)..0, berrySmoothCentralProfile a i u) +
        (∫ u in (0 : ℝ)..1, berrySmoothCentralProfile a i u) = berrySparseWeight i ∧
      Circle.exp (2 * Real.pi *
        (berrySparseWeight i / 2 +
          berrySmoothCentralCoefficient a i * berrySmoothCorrection a 0)) =
            Circle.exp (Real.pi / 432) := by
  refine ⟨profile_smooth a ha i, ?_, ?_, ?_, ?_⟩
  · intro u
    exact berrySmoothChartForm_north_deriv _ _ a u ha
  · intro u
    exact berrySmoothChartForm_south_deriv _ _ a u ha
  · change (∫ u in (-1 : ℝ)..0, profile a i u) +
      (∫ u in (0 : ℝ)..1, profile a i u) = _
    rw [profile_south a ha ha1, profile_north a ha ha1]
    ring
  · change Circle.exp (2 * Real.pi * (berrySparseWeight i / 2 +
      ((1 / 432 : ℝ) - berrySparseWeight i) / (2 * mean a) *
        berrySmoothCorrection a 0)) = _
    rw [profile_north_equator a ha ha1]
    congr 1
    ring

/-- Pull back the smooth north chart along the clockwise equator. -/
def berrySmoothEquatorRate (a : ℝ) (i : Fin 432) (t : ℝ) : ℝ :=
  berrySmoothChartForm
    (berryNorthForm (Real.cos t) (-Real.sin t) 0 (-Real.sin t) (-Real.cos t))
    (berrySparseWeight i) (berrySmoothCentralCoefficient a i) a
    (Real.cos t) (-Real.sin t) 0 (-Real.sin t) (-Real.cos t)

theorem berrySmoothEquator_path_deriv (t : ℝ) :
    HasDerivAt Real.cos (-Real.sin t) t ∧
      HasDerivAt (fun s => -Real.sin s) (-Real.cos t) t :=
  ⟨Real.hasDerivAt_cos t, (Real.hasDerivAt_sin t).neg⟩

theorem berrySmoothEquatorRate_eq (a : ℝ) (ha : 0 < a) (ha1 : a < 1)
    (i : Fin 432) (t : ℝ) :
    berrySmoothEquatorRate a i t = berryEquatorRate (fun _ => 1 / 432) i t := by
  have haz : berryAzimuth (Real.cos t) (-Real.sin t) (-Real.sin t) (-Real.cos t) = -1 := by
    unfold berryAzimuth
    nlinarith [Real.sin_sq_add_cos_sq t]
  have hratio : berrySmoothCorrection a 0 =
      1 / (Real.sqrt (1 + a ^ 4) + Real.sqrt (a ^ 4)) := by
    simpa using berrySmoothCorrection_ratio a 0 ha
  have hmean := berrySmoothCentralCoefficient_equator a ha ha1 i
  rw [berryEquatorRate_eq]
  unfold berrySmoothEquatorRate berrySmoothChartForm berryNorthForm
  rw [haz]
  rw [hratio] at hmean
  norm_num only [zero_pow, zero_add, add_zero, mul_one]
  calc
    _ = -(berrySparseWeight i / 2 + berrySmoothCentralCoefficient a i *
        (1 / (Real.sqrt (1 + a ^ 4) + Real.sqrt (a ^ 4)))) := by ring
    _ = _ := by rw [hmean]; norm_num

theorem berrySmoothEquator_parallel (a : ℝ) (ha : 0 < a) (ha1 : a < 1)
    (i : Fin 432) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (Circle.exp (s * ((1 / 432 : ℝ) / 2)) : ℂ))
      (-(berrySmoothEquatorRate a i t : ℂ) * Complex.I *
        (Circle.exp (t * ((1 / 432 : ℝ) / 2)) : ℂ)) t := by
  rw [berrySmoothEquatorRate_eq a ha ha1]
  exact berryEquator_parallel (fun _ => 1 / 432) i t

/-- Diagonal holonomy obtained by integrating the smooth chart rate. -/
def berrySmoothEquatorHolonomy (a : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i =>
    (Circle.exp (-(∫ t in (0 : ℝ)..(2 * Real.pi), berrySmoothEquatorRate a i t)) : ℂ)

theorem berrySmoothEquatorHolonomy_eq (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    berrySmoothEquatorHolonomy a =
      Matrix.diagonal (fun _ => (Circle.exp (Real.pi / 432) : ℂ)) := by
  unfold berrySmoothEquatorHolonomy
  simp_rw [berrySmoothEquatorRate_eq a ha ha1]
  change berryEquatorHolonomy (fun _ => 1 / 432) = _
  simp only [berryEquatorHolonomy_eq, div_eq_mul_inv, one_mul]

theorem berrySmoothEquatorHolonomy_det (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    (berrySmoothEquatorHolonomy a).det = -1 := by
  unfold berrySmoothEquatorHolonomy
  simp_rw [berrySmoothEquatorRate_eq a ha ha1]
  change (berryEquatorHolonomy (fun _ => 1 / 432)).det = -1
  exact berryEquatorHolonomy_det _ berryEquator_uniform_weight_sum

section
open scoped Matrix Matrix.Norms.Frobenius
local instance berrySmoothEquatorTopology (n : ℕ) :
    TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

/-- The skew-Hermitian equatorial matrix coefficient for `∇ = d + i A`. -/
def berrySmoothEquatorCoefficient (a t : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => (berrySmoothEquatorRate a i t : ℂ) * Complex.I

/-- The identity-based matrix solution along the equator. -/
def berrySmoothEquatorTransport (t : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  (Circle.exp (t * ((1 / 432 : ℝ) / 2)) : ℂ) • (1 : Matrix (Fin 432) (Fin 432) ℂ)

theorem berrySmoothEquatorCoefficient_eq (a : ℝ) (ha : 0 < a) (ha1 : a < 1) (t : ℝ) :
    berrySmoothEquatorCoefficient a t =
      (((-((1 / 432 : ℝ) / 2) : ℝ) : ℂ) * Complex.I) •
        (1 : Matrix (Fin 432) (Fin 432) ℂ) := by
  simp_rw [berrySmoothEquatorCoefficient, berrySmoothEquatorRate_eq a ha ha1, berryEquatorRate_eq]
  ext i j
  by_cases hij : i = j <;> simp [hij]

theorem berrySmoothEquatorTransport_deriv (a : ℝ) (ha : 0 < a) (ha1 : a < 1) (t : ℝ) :
    HasDerivAt berrySmoothEquatorTransport
      (-(berrySmoothEquatorCoefficient a t * berrySmoothEquatorTransport t)) t := by
  have h := (berrySmoothEquator_parallel a ha ha1 (0 : Fin 432) t).smul_const
    (1 : Matrix (Fin 432) (Fin 432) ℂ)
  rw [berrySmoothEquatorCoefficient_eq a ha ha1 t]
  change HasDerivAt (fun t => (Circle.exp (t * ((1 / 432 : ℝ) / 2)) : ℂ) •
    (1 : Matrix (Fin 432) (Fin 432) ℂ)) _ t
  simpa [berrySmoothEquatorTransport, berrySmoothEquatorRate_eq a ha ha1, berryEquatorRate_eq,
    smul_mul_assoc, mul_smul_comm, smul_smul, neg_smul, mul_comm] using h

theorem berrySmoothEquatorTransport_start : berrySmoothEquatorTransport 0 = 1 := by
  simp [berrySmoothEquatorTransport]

theorem berrySmoothEquatorCoefficient_skew (a : ℝ) (ha : 0 < a) (ha1 : a < 1) (t : ℝ) :
    (berrySmoothEquatorCoefficient a t)ᴴ = -(berrySmoothEquatorCoefficient a t) := by
  rw [berrySmoothEquatorCoefficient_eq a ha ha1 t]
  simp [Matrix.conjTranspose_smul, neg_smul]

theorem berrySmoothEquatorTransport_endpoint :
    berrySmoothEquatorTransport (2 * Real.pi) =
      Matrix.diagonal (fun _ => (Circle.exp (Real.pi / 432) : ℂ)) := by
  have he : 2 * Real.pi * ((1 / 432 : ℝ) / 2) = Real.pi / 432 := by ring
  rw [berrySmoothEquatorTransport, he]
  ext i j
  by_cases hij : i = j <;> simp [hij]

/-- Every identity-based solution of the smooth chart's matrix transport
equation has the central endpoint holonomy. -/
theorem berrySmoothEquatorTransport_unique_endpoint (a : ℝ) (ha : 0 < a) (ha1 : a < 1)
    (p : ℝ → Matrix (Fin 432) (Fin 432) ℂ) (hp0 : p 0 = 1)
    (hp : ∀ t ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      HasDerivAt p (-(berrySmoothEquatorCoefficient a t * p t)) t) :
    p (2 * Real.pi) = berrySmoothEquatorHolonomy a := by
  have hpi : (0 : ℝ) ≤ 2 * Real.pi := by positivity
  have hsub : Set.uIcc (0 : ℝ) (2 * Real.pi) = Set.Icc 0 (2 * Real.pi) :=
    Set.uIcc_of_le hpi
  have hunit := berryLocal_transport_unitary_between
    berrySmoothEquatorTransport (berrySmoothEquatorCoefficient a) 0 (2 * Real.pi)
    (fun u _ => berrySmoothEquatorTransport_deriv a ha ha1 u)
    (fun u _ => berrySmoothEquatorCoefficient_skew a ha ha1 u)
    (by simp [berrySmoothEquatorTransport_start])
  have h := berryLocal_transport_unique
    berrySmoothEquatorTransport p (berrySmoothEquatorCoefficient a) 0 (2 * Real.pi)
    (fun u _ => berrySmoothEquatorTransport_deriv a ha ha1 u) (fun u hu => hp u (hsub ▸ hu))
    (fun u _ => berrySmoothEquatorCoefficient_skew a ha ha1 u)
    (by rw [berrySmoothEquatorTransport_start, hp0])
    (by simp [berrySmoothEquatorTransport_start]) (mul_eq_one_comm.mp hunit)
  rw [berrySmoothEquatorTransport_endpoint, ← berrySmoothEquatorHolonomy_eq a ha ha1] at h
  exact h.symm

/-- Pull back the south chart to the same clockwise equator. -/
def berrySmoothEquatorSouthRate (a : ℝ) (i : Fin 432) (t : ℝ) : ℝ :=
  berrySmoothChartForm
    (berrySouthForm (Real.cos t) (-Real.sin t) 0 (-Real.sin t) (-Real.cos t))
    (berrySparseWeight i) (berrySmoothCentralCoefficient a i) a
    (Real.cos t) (-Real.sin t) 0 (-Real.sin t) (-Real.cos t)

theorem berrySmoothEquator_rate_difference (a : ℝ) (i : Fin 432) (t : ℝ) :
    berrySmoothEquatorRate a i t - berrySmoothEquatorSouthRate a i t =
      -berrySparseWeight i := by
  have hs : (Real.cos t) ^ 2 + (-Real.sin t) ^ 2 + (0 : ℝ) ^ 2 = 1 := by
    nlinarith [Real.sin_sq_add_cos_sq t]
  have ho := berrySmoothChartForm_overlap (berrySparseWeight i)
    (berrySmoothCentralCoefficient a i) a (Real.cos t) (-Real.sin t) 0
    (-Real.sin t) (-Real.cos t) hs (by norm_num) (by norm_num)
  have ht : berryTransitionForm (Real.cos t) (-Real.sin t) (-Real.sin t) (-Real.cos t) = -1 := by
    unfold berryTransitionForm berryAzimuth
    have h := Real.sin_sq_add_cos_sq t
    have hden : Real.cos t ^ 2 + (-Real.sin t) ^ 2 = 1 := by nlinarith
    rw [hden]
    nlinarith
  change berrySmoothEquatorRate a i t - berrySmoothEquatorSouthRate a i t = _ at ho
  rw [ht] at ho
  linarith

def berrySmoothEquatorSouthCoefficient (a t : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => (berrySmoothEquatorSouthRate a i t : ℂ) * Complex.I

/-- South-to-north equatorial change of frame for the Berry line plus trivial lines. -/
def berrySmoothEquatorTransition (t : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => if i = 0 then (Circle.exp t : ℂ) else 1

def berrySmoothEquatorTransitionDeriv (t : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => if i = 0 then Complex.I * (Circle.exp t : ℂ) else 0

theorem berrySmoothEquatorTransition_deriv (t : ℝ) :
    HasDerivAt berrySmoothEquatorTransition (berrySmoothEquatorTransitionDeriv t) t := by
  let D : (Fin 432 → ℂ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    (Matrix.diagonalLinearMap (Fin 432) ℂ ℂ).toContinuousLinearMap.restrictScalars ℝ
  have hf : HasDerivAt (fun v (i : Fin 432) => if i = 0 then (Circle.exp v : ℂ) else 1)
      (fun i => if i = 0 then Complex.I * (Circle.exp t : ℂ) else 0) t := by
    apply hasDerivAt_pi.mpr
    intro i
    by_cases hi : i = 0
    · simp only [hi, ite_true]
      have h := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt t (hasDerivAt_id t)).mul_const
        Complex.I
      simpa [Circle.coe_exp, mul_comm] using h.cexp
    · simp only [hi, ite_false]
      exact hasDerivAt_const t 1
  exact D.hasFDerivAt.comp_hasDerivAt t hf

theorem berrySmoothEquatorTransition_unitary (t : ℝ) :
    berrySmoothEquatorTransition t * (berrySmoothEquatorTransition t)ᴴ = 1 := by
  rw [berrySmoothEquatorTransition, Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
  ext i j
  by_cases hij : i = j
  · subst j
    by_cases hi : i = 0
    · simp only [Matrix.diagonal_apply_eq, Pi.star_apply, hi, ite_true, Matrix.one_apply_eq]
      have h : star (Circle.exp t : ℂ) = (((Circle.exp t)⁻¹ : Circle) : ℂ) := by
        simpa only [RCLike.star_def] using (Circle.coe_inv_eq_conj (Circle.exp t)).symm
      rw [h, ← Circle.coe_mul]
      simp
    · simp [hi]
  · simp [hij]

/-- The two pulled-back connection coefficients obey the matrix gauge equation. -/
theorem berrySmoothEquatorTransition_gauge_equation (a t : ℝ) :
    berrySmoothEquatorTransitionDeriv t =
      berrySmoothEquatorTransition t * berrySmoothEquatorSouthCoefficient a t -
        berrySmoothEquatorCoefficient a t * berrySmoothEquatorTransition t := by
  rw [berrySmoothEquatorTransition, berrySmoothEquatorSouthCoefficient,
    berrySmoothEquatorCoefficient, Matrix.diagonal_mul_diagonal, Matrix.diagonal_mul_diagonal,
    Matrix.diagonal_sub, berrySmoothEquatorTransitionDeriv]
  apply congrArg Matrix.diagonal
  funext i
  have hr := berrySmoothEquator_rate_difference a i t
  by_cases hi : i = 0
  · simp only [hi, ite_true, berrySparseWeight] at hr ⊢
    have hc : (berrySmoothEquatorRate a 0 t : ℂ) -
        (berrySmoothEquatorSouthRate a 0 t : ℂ) = -1 := by
      exact_mod_cast hr
    linear_combination ((Circle.exp t : ℂ) * Complex.I) * hc
  · simp only [hi, ite_false, berrySparseWeight] at hr ⊢
    simp only [neg_zero] at hr
    have hc : (berrySmoothEquatorRate a i t : ℂ) -
        (berrySmoothEquatorSouthRate a i t : ℂ) = 0 := by
      exact_mod_cast hr
    linear_combination Complex.I * hc

/-- The actual matrix gauge on the equator is the winding-one carrier loop. -/
theorem berrySmoothEquatorTransition_loop (t : I) :
    berrySmoothEquatorTransition (2 * Real.pi * t) =
      (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ) := by
  have hphase : ((blochTransitionUnitaryLoop t : unitary ℂ) : ℂ) =
      Circle.exp ((t : ℝ) * (2 * Real.pi)) := by
    change (AddCircle.homeomorphCircle' (blochEquatorLoop t) : ℂ) = _
    rw [blochEquatorLoop, AddCircle.zsmulLoop_apply]
    simpa using congrArg (fun z : Circle => (z : ℂ))
      (AddCircle.homeomorphCircle'_apply_mk ((t : ℝ) * (2 * Real.pi)))
  rw [berryCarrierTransitionLoop_matrix]
  apply congrArg Matrix.diagonal
  funext i
  by_cases hi : i = 0 <;> simp only [hi, ite_true, ite_false]
  rw [hphase, mul_comm (2 * Real.pi)]

/-- The south-chart equation has the same equatorial holonomy as the north
chart; the explicit transition intertwines the transport equations. -/
theorem berrySmoothEquatorSouthTransport_unique_endpoint (a : ℝ) (ha : 0 < a) (ha1 : a < 1)
    (p : ℝ → Matrix (Fin 432) (Fin 432) ℂ) (hp0 : p 0 = 1)
    (hp : ∀ t ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      HasDerivAt p (-(berrySmoothEquatorSouthCoefficient a t * p t)) t) :
    p (2 * Real.pi) = berrySmoothEquatorHolonomy a := by
  have hg0 : berrySmoothEquatorTransition 0 = 1 := by simp [berrySmoothEquatorTransition]
  have hg1 : berrySmoothEquatorTransition (2 * Real.pi) = 1 := by
    have h := berrySmoothEquatorTransition_loop 1
    simpa using h
  have h := berrySmoothEquatorTransport_unique_endpoint a ha ha1
    (fun t => berrySmoothEquatorTransition t * p t) (by simp [hg0, hp0]) ?_
  · simpa only [hg1, one_mul] using h
  · intro t ht
    have hd := berrySmoothEquatorTransition_deriv t
    rw [berrySmoothEquatorTransition_gauge_equation a t] at hd
    exact berryLocal_gauge_transport_deriv p berrySmoothEquatorTransition
      (berrySmoothEquatorSouthCoefficient a) (berrySmoothEquatorCoefficient a) t (hp t ht) hd

theorem berrySmoothEquatorSouthRate_eq (a : ℝ) (ha : 0 < a) (ha1 : a < 1)
    (i : Fin 432) (t : ℝ) :
    berrySmoothEquatorSouthRate a i t = -((1 / 864 : ℝ) - berrySparseWeight i) := by
  have hr := berrySmoothEquator_rate_difference a i t
  rw [berrySmoothEquatorRate_eq a ha ha1, berryEquatorRate_eq] at hr
  norm_num at hr ⊢
  linarith

/-- An identity-based solution of the south-chart equatorial transport equation. -/
def berrySmoothEquatorSouthTransport (t : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => (Circle.exp (t * ((1 / 864 : ℝ) - berrySparseWeight i)) : ℂ)

theorem berrySmoothEquatorSouthTransport_deriv (a : ℝ) (ha : 0 < a) (ha1 : a < 1) (t : ℝ) :
    HasDerivAt berrySmoothEquatorSouthTransport
      (-(berrySmoothEquatorSouthCoefficient a t * berrySmoothEquatorSouthTransport t)) t := by
  let D : (Fin 432 → ℂ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    (Matrix.diagonalLinearMap (Fin 432) ℂ ℂ).toContinuousLinearMap.restrictScalars ℝ
  have hf : HasDerivAt
      (fun v (i : Fin 432) => (Circle.exp (v * ((1 / 864 : ℝ) - berrySparseWeight i)) : ℂ))
      (fun i => (((1 / 864 : ℝ) - berrySparseWeight i : ℝ) : ℂ) * Complex.I *
        (Circle.exp (t * ((1 / 864 : ℝ) - berrySparseWeight i)) : ℂ)) t := by
    apply hasDerivAt_pi.mpr
    intro i
    have hr := (hasDerivAt_id t).mul_const ((1 / 864 : ℝ) - berrySparseWeight i)
    have hc := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt t hr).mul_const Complex.I
    simpa [Circle.coe_exp, mul_assoc, mul_comm, mul_left_comm] using hc.cexp
  have h := D.hasFDerivAt.comp_hasDerivAt t hf
  change HasDerivAt berrySmoothEquatorSouthTransport
    (Matrix.diagonal fun i => (((1 / 864 : ℝ) - berrySparseWeight i : ℝ) : ℂ) * Complex.I *
      (Circle.exp (t * ((1 / 864 : ℝ) - berrySparseWeight i)) : ℂ)) t at h
  convert h using 1
  rw [berrySmoothEquatorSouthCoefficient, berrySmoothEquatorSouthTransport,
    Matrix.diagonal_mul_diagonal, Matrix.diagonal_neg]
  apply congrArg Matrix.diagonal
  funext i
  rw [berrySmoothEquatorSouthRate_eq a ha ha1 i t]
  push_cast
  ring

theorem berrySmoothEquatorSouthTransport_start : berrySmoothEquatorSouthTransport 0 = 1 := by
  simp [berrySmoothEquatorSouthTransport]

theorem berrySmoothEquatorSouthTransport_endpoint (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    berrySmoothEquatorSouthTransport (2 * Real.pi) = berrySmoothEquatorHolonomy a :=
  berrySmoothEquatorSouthTransport_unique_endpoint a ha ha1 berrySmoothEquatorSouthTransport
    berrySmoothEquatorSouthTransport_start (fun t _ => berrySmoothEquatorSouthTransport_deriv
      a ha ha1 t)

end

private theorem profile_energy_point (a : ℝ) (ha : 0 < a) (ha1 : a < 1) (i : Fin 432) :
    (∫ u in (-1 : ℝ)..0, (profile a i u) ^ 2) +
      (∫ u in (0 : ℝ)..1, (profile a i u) ^ 2) =
        berrySparseWeight i ^ 2 / 2 +
          ((1 / 432 : ℝ) - berrySparseWeight i) ^ 2 / 2 *
            (squareMean a / mean a ^ 2) := by
  have hm : mean a ≠ 0 := ne_of_gt (mean_pos a ha ha1)
  unfold profile
  rw [linear_sq_int (sigmoid a) (sigmoid_smooth a ha).continuous,
    linear_sq_int (sigmoid a) (sigmoid_smooth a ha).continuous,
    sigmoid_int_neg, sigmoid_sq_int_neg]
  rw [show (∫ u in (0 : ℝ)..1, sigmoid a u) = mean a from rfl,
    show (∫ u in (0 : ℝ)..1, sigmoid a u ^ 2) = squareMean a from rfl]
  field_simp [hm]
  ring

private theorem profile_energy (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (profile a i u) ^ 2) +
      2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (profile a i u) ^ 2) =
        Real.pi + Real.pi * (431 / 432) * (squareMean a / mean a ^ 2) := by
  have hs : (∑ i : Fin 432, berrySparseWeight i ^ 2) = 1 := by
    have hsq (i : Fin 432) : berrySparseWeight i ^ 2 = berrySparseWeight i := by
      unfold berrySparseWeight
      split <;> norm_num
    simp_rw [hsq]
    exact berrySparseWeight_sum
  have hw : (∑ i : Fin 432, ((1 / 432 : ℝ) - berrySparseWeight i) ^ 2) = 431 / 432 := by
    have h := berryYangMills_uniform_energy
    rw [berryYangMillsEnergy_formula] at h
    nlinarith [Real.pi_pos]
  rw [← mul_add, ← Finset.sum_add_distrib]
  simp_rw [profile_energy_point a ha ha1]
  rw [Finset.sum_add_distrib, ← Finset.sum_div, hs, ← Finset.sum_mul, ← Finset.sum_div, hw]
  ring

private theorem ratio_upper (a : ℝ) (ha : 0 < a) (ha1 : a < 1) :
    squareMean a / mean a ^ 2 ≤ 1 / (1 - a) ^ 4 := by
  have hmean := mean_lower a ha ha1.le
  have hp : 0 < (1 - a) ^ 2 := sq_pos_of_pos (by linarith)
  have hsq := pow_le_pow_left₀ hp.le hmean 2
  have hsq' : (1 - a) ^ 4 ≤ mean a ^ 2 := by nlinarith [hsq]
  calc
    squareMean a / mean a ^ 2 ≤ 1 / mean a ^ 2 :=
      div_le_div_of_nonneg_right (squareMean_upper a ha) (sq_nonneg _)
    _ ≤ 1 / (1 - a) ^ 4 :=
      one_div_le_one_div_of_le (by positivity) hsq'

example (i : Fin 432) :
    ContDiff ℝ ⊤ (profile (1 / 2) i) ∧
      (∫ u in (-1 : ℝ)..0, profile (1 / 2) i u) +
        (∫ u in (0 : ℝ)..1, profile (1 / 2) i u) = berrySparseWeight i ∧
      Circle.exp (2 * Real.pi * (∫ u in (0 : ℝ)..1, profile (1 / 2) i u)) =
        Circle.exp (Real.pi / 432) := by
  refine ⟨profile_smooth _ (by norm_num) _, ?_, ?_⟩
  · rw [profile_south _ (by norm_num) (by norm_num),
      profile_north _ (by norm_num) (by norm_num)]
    ring
  · rw [profile_north _ (by norm_num) (by norm_num)]
    congr 1
    ring

/-- The explicit smooth, chart-compatible family approaches the central
energy bound as its regularization parameter decreases. -/
theorem berrySmoothCentralProfile_energy_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ a : ℝ, 0 < a ∧ a < 1 ∧
      (2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0,
          (berrySmoothCentralProfile a i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1,
          (berrySmoothCentralProfile a i u) ^ 2)) <
            Real.pi + Real.pi * (431 / 432) + ε := by
  let upper : ℝ → ℝ := fun a =>
    Real.pi + Real.pi * (431 / 432) * (1 / (1 - a) ^ 4)
  have hc : ContinuousAt upper 0 := by
    dsimp [upper]
    fun_prop (disch := norm_num)
  have he : ∀ᶠ a in 𝓝 (0 : ℝ), upper a < Real.pi + Real.pi * (431 / 432) + ε := by
    have ht : Set.Iio (Real.pi + Real.pi * (431 / 432) + ε) ∈ 𝓝 (upper 0) :=
      IsOpen.mem_nhds isOpen_Iio (by simp [upper, hε])
    exact hc ht
  obtain ⟨r, hr, hball⟩ := Metric.mem_nhds_iff.mp he
  let a := min (r / 2) (1 / 2)
  have ha : 0 < a := lt_min (by linarith) (by norm_num)
  have ha1 : a < 1 := by
    have h := min_le_right (r / 2) (1 / 2 : ℝ)
    dsimp [a]
    linarith
  have hmem : a ∈ Metric.ball (0 : ℝ) r := by
    rw [Metric.mem_ball, Real.dist_eq, sub_zero, abs_of_pos ha]
    have h := min_le_left (r / 2) (1 / 2 : ℝ)
    dsimp [a]
    linarith
  refine ⟨a, ha, ha1, ?_⟩
  change 2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (profile a i u) ^ 2) +
    2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (profile a i u) ^ 2) < _
  rw [profile_energy a ha ha1]
  have hratio := ratio_upper a ha ha1
  have hm := mul_le_mul_of_nonneg_left hratio (by positivity : 0 ≤ Real.pi * (431 / 432))
  have hupper := hball hmem
  dsimp [upper] at hupper
  linarith

/-- Smooth diagonal profiles with the prescribed flux and central holonomy
approach the central energy bound arbitrarily closely. -/
theorem berryUniform_smooth_holonomy_energy_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ f : Fin 432 → ℝ → ℝ, (∀ i, ContDiff ℝ ⊤ (f i)) ∧
      (∀ i, (∫ u in (-1 : ℝ)..0, f i u) +
        (∫ u in (0 : ℝ)..1, f i u) = berrySparseWeight i) ∧
      (∀ i, Circle.exp (2 * Real.pi * (∫ u in (0 : ℝ)..1, f i u)) =
        Circle.exp (Real.pi / 432)) ∧
      (2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (f i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (f i u) ^ 2)) <
          Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨a, ha, ha1, henergy⟩ :=
    berrySmoothCentralProfile_energy_approaches_bound ε hε
  refine ⟨profile a, profile_smooth a ha, ?_, ?_, henergy⟩
  · intro i
    rw [profile_south a ha ha1, profile_north a ha ha1]
    ring
  · intro i
    rw [profile_north a ha ha1]
    congr 1
    ring

/-- The strict central bound is the infimum of the continuous diagonal
profile energies with the stated flux and hemisphere holonomy conditions. -/
theorem berryUniform_holonomy_energy_approaches_bound (ε : ℝ) (hε : 0 < ε) :
    ∃ f : Fin 432 → ℝ → ℝ, (∀ i, Continuous (f i)) ∧
      (∀ i, (∫ u in (-1 : ℝ)..0, f i u) +
        (∫ u in (0 : ℝ)..1, f i u) = berrySparseWeight i) ∧
      (∀ i, Circle.exp (2 * Real.pi * (∫ u in (0 : ℝ)..1, f i u)) =
        Circle.exp (Real.pi / 432)) ∧
      (2 * Real.pi * ∑ i, (∫ u in (-1 : ℝ)..0, (f i u) ^ 2) +
        2 * Real.pi * ∑ i, (∫ u in (0 : ℝ)..1, (f i u) ^ 2)) <
          Real.pi + Real.pi * (431 / 432) + ε := by
  obtain ⟨f, hf, hflux, hhol, henergy⟩ :=
    berryUniform_smooth_holonomy_energy_approaches_bound ε hε
  exact ⟨f, fun i => (hf i).continuous, hflux, hhol, henergy⟩

end CHO
