module

public import CHO.BerryYangMillsBounds
public import Mathlib.Analysis.Matrix.Normed
public import Mathlib.LinearAlgebra.Matrix.Trace

@[expose] public section

noncomputable section
open scoped Interval
namespace CHO

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]

/-- The square norm of a vector-valued meridian integral is at most twice
the integral of the squared norm. -/
theorem berryMeridian_vector_flux_bound (f : ℝ → V) (hf : Continuous f) :
    ‖∫ u in (-1 : ℝ)..1, f u‖ ^ 2 ≤
      2 * ∫ u in (-1 : ℝ)..1, ‖f u‖ ^ 2 := by
  have hnorm := intervalIntegral.norm_integral_le_integral_norm
    (f := f) (μ := MeasureTheory.volume) (by norm_num : (-1 : ℝ) ≤ 1)
  have hsq := berryFlux_sq_integral_lower_bound (fun u => ‖f u‖) hf.norm _
    (by rfl)
  have hnonneg : 0 ≤ ∫ u in (-1 : ℝ)..1, ‖f u‖ :=
    intervalIntegral.integral_nonneg_of_forall (by norm_num) (fun _ => norm_nonneg _)
  nlinarith [norm_nonneg (∫ u in (-1 : ℝ)..1, f u)]

/-- Integral Cauchy–Schwarz on a finite interval, with explicit interval length. -/
theorem berryIntegral_square_le_interval (f : ℝ → ℝ) (hf : Continuous f)
    {a b : ℝ} (hab : a < b) :
    (∫ u in a..b, f u) ^ 2 ≤ (b - a) * (∫ u in a..b, (f u) ^ 2) := by
  let s := ∫ u in a..b, f u
  let d := b - a
  have hd : 0 < d := sub_pos.mpr hab
  let c := s / d
  have hc : c * d = s := by dsimp [c]; field_simp
  have hi (g : ℝ → ℝ) (hg : Continuous g) :
      IntervalIntegrable g MeasureTheory.volume a b := hg.intervalIntegrable _ _
  have hsq := intervalIntegral.integral_nonneg_of_forall (μ := MeasureTheory.volume)
    hab.le (f := fun u => (f u - c) ^ 2) (fun u => sq_nonneg _)
  have heq (u : ℝ) : (f u - c) ^ 2 = f u ^ 2 - (2 * c) * f u + c ^ 2 := by ring
  simp_rw [heq] at hsq
  have hsum := intervalIntegral.integral_add (μ := MeasureTheory.volume)
    (f := fun u => f u ^ 2 - (2 * c) * f u) (g := fun _ => c ^ 2)
    (hi _ ((hf.pow 2).sub (continuous_const.mul hf))) (hi _ continuous_const)
  have hsub := intervalIntegral.integral_sub (μ := MeasureTheory.volume)
    (f := fun u => f u ^ 2) (g := fun u => (2 * c) * f u)
    (hi _ (hf.pow 2)) (hi _ (continuous_const.mul hf))
  rw [hsum, hsub, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const] at hsq
  simp only [smul_eq_mul] at hsq
  change 0 ≤ (∫ u in a..b, f u ^ 2) - (2 * c) * s + d * c ^ 2 at hsq
  change s ^ 2 ≤ d * (∫ u in a..b, f u ^ 2)
  nlinarith [mul_nonneg hd.le hsq, sq_nonneg (d * c - s)]

/-- A continuous function has strict integral Cauchy–Schwarz inequality
when it differs from its mean at a point of the interval. -/
theorem berryIntegral_square_lt_interval (f : ℝ → ℝ) (hf : Continuous f)
    {a b c : ℝ} (hab : a < b) (hc : c ∈ Set.Icc a b)
    (hne : f c ≠ (∫ u in a..b, f u) / (b - a)) :
    (∫ u in a..b, f u) ^ 2 < (b - a) * (∫ u in a..b, (f u) ^ 2) := by
  let s := ∫ u in a..b, f u
  let d := b - a
  have hd : 0 < d := sub_pos.mpr hab
  let m := s / d
  have hm : m * d = s := by dsimp [m]; field_simp
  have hi (g : ℝ → ℝ) (hg : Continuous g) :
      IntervalIntegrable g MeasureTheory.volume a b := hg.intervalIntegrable _ _
  have hsq := intervalIntegral.integral_pos hab
    (((hf.sub continuous_const).pow 2).continuousOn)
    (fun u _ => sq_nonneg (f u - m))
    ⟨c, hc, sq_pos_of_ne_zero (sub_ne_zero.mpr hne)⟩
  change 0 < ∫ u in a..b, (f u - m) ^ 2 at hsq
  have heq (u : ℝ) : (f u - m) ^ 2 = f u ^ 2 - (2 * m) * f u + m ^ 2 := by ring
  simp_rw [heq] at hsq
  have hsum := intervalIntegral.integral_add (μ := MeasureTheory.volume)
    (f := fun u => f u ^ 2 - (2 * m) * f u) (g := fun _ => m ^ 2)
    (hi _ ((hf.pow 2).sub (continuous_const.mul hf))) (hi _ continuous_const)
  have hsub := intervalIntegral.integral_sub (μ := MeasureTheory.volume)
    (f := fun u => f u ^ 2) (g := fun u => (2 * m) * f u)
    (hi _ (hf.pow 2)) (hi _ (continuous_const.mul hf))
  rw [hsum, hsub, intervalIntegral.integral_const_mul,
    intervalIntegral.integral_const] at hsq
  simp only [smul_eq_mul] at hsq
  change 0 < (∫ u in a..b, f u ^ 2) - (2 * m) * s + d * m ^ 2 at hsq
  change s ^ 2 < d * (∫ u in a..b, f u ^ 2)
  nlinarith [mul_pos hd hsq, sq_nonneg (d * m - s)]

/-- A segment length bound assuming a meridian-integral variation formula and
norm-preserving transport; no commutativity of the curvature is required. -/
theorem berryCurvature_segment_length_bound
    (f curvature : ℝ → ℝ → V) (velocity : ℝ → V)
    {a b : ℝ} (hab : a < b)
    (hf : ∀ φ, Continuous (f φ)) (hv : Continuous velocity)
    (houter : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2)
      MeasureTheory.volume a b)
    (hvar : ∀ φ ∈ Set.Icc a b,
      velocity φ = ∫ u in (-1 : ℝ)..1, f φ u)
    (hnorm : ∀ φ ∈ Set.Icc a b,
      ∀ u ∈ Set.Icc (-1 : ℝ) 1, ‖f φ u‖ = ‖curvature φ u‖) :
    (∫ φ in a..b, ‖velocity φ‖) ^ 2 ≤
      2 * (b - a) * ∫ φ in a..b,
        ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2 := by
  have hpoint (φ : ℝ) (hφ : φ ∈ Set.Icc a b) :
      ‖velocity φ‖ ^ 2 ≤
        2 * ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2 := by
    rw [hvar φ hφ]
    have h := berryMeridian_vector_flux_bound (f φ) (hf φ)
    have heq : (∫ u in (-1 : ℝ)..1, ‖f φ u‖ ^ 2) =
        ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2 := by
      apply intervalIntegral.integral_congr
      intro u hu
      rw [Set.uIcc_of_le (by norm_num : (-1 : ℝ) ≤ 1)] at hu
      change ‖f φ u‖ ^ 2 = ‖curvature φ u‖ ^ 2
      rw [hnorm φ hφ u hu]
    rwa [heq] at h
  have hi := intervalIntegral.integral_mono_on (μ := MeasureTheory.volume)
    hab.le ((hv.norm.pow 2).intervalIntegrable _ _)
    (houter.const_mul 2) hpoint
  rw [intervalIntegral.integral_const_mul] at hi
  simp only [Pi.pow_apply] at hi
  have hlength := berryIntegral_square_le_interval (fun φ => ‖velocity φ‖) hv.norm hab
  nlinarith [mul_le_mul_of_nonneg_left hi (sub_nonneg.mpr hab.le)]

section
open scoped Matrix Matrix.Norms.Frobenius

/-- The square Frobenius norm is the real part of `tr(Aᴴ A)`. -/
theorem berryFrobenius_norm_sq_trace {n : ℕ} (a : Matrix (Fin n) (Fin n) ℂ) :
    ‖a‖ ^ 2 = (Matrix.trace (aᴴ * a)).re := by
  rw [Matrix.frobenius_norm_def]
  simp_rw [Real.rpow_two, ← Real.sqrt_eq_rpow]
  rw [Real.sq_sqrt (by positivity)]
  simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply,
    Matrix.conjTranspose_apply]
  change _ = Complex.reAddGroupHom (∑ i, ∑ j, star (a j i) * a j i)
  simp only [map_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  simp [Complex.sq_norm, Complex.normSq_apply, Complex.mul_re]

/-- Unitary conjugation preserves the Frobenius norm. -/
theorem berryFrobenius_unitary_conjugation {n : ℕ} (u a : Matrix (Fin n) (Fin n) ℂ)
    (hu : u * uᴴ = 1) : ‖uᴴ * a * u‖ = ‖a‖ := by
  have heq : (uᴴ * a * u)ᴴ * (uᴴ * a * u) = uᴴ * (aᴴ * a) * u := by
    simp only [Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
    calc
      _ = uᴴ * aᴴ * (u * uᴴ) * a * u := by noncomm_ring
      _ = _ := by rw [hu]; simp [Matrix.mul_assoc]
  have ht : Matrix.trace ((uᴴ * a * u)ᴴ * (uᴴ * a * u)) =
      Matrix.trace (aᴴ * a) := by
    rw [heq, Matrix.trace_mul_comm]
    simp [← Matrix.mul_assoc, hu]
  apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
  rw [berryFrobenius_norm_sq_trace, berryFrobenius_norm_sq_trace, ht]

/-- The constant sparse unit-flux curvature matrix. -/
def berrySparseCurvatureMatrix {n : ℕ} : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ :=
  Matrix.diagonal fun i => if i = 0 then Complex.I / 2 else 0

theorem berrySparseCurvatureMatrix_norm_sq {n : ℕ} :
    ‖(berrySparseCurvatureMatrix (n := n))‖ ^ 2 = 1 / 4 := by
  rw [berryFrobenius_norm_sq_trace]
  simp [berrySparseCurvatureMatrix, Matrix.diagonal_conjTranspose,
    Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal, Complex.div_im]
  norm_num

/-- The sparse curvature has one unit of determinant flux. -/
theorem berrySparseCurvatureMatrix_trace {n : ℕ} :
    Matrix.trace (berrySparseCurvatureMatrix (n := n)) = Complex.I / 2 := by
  simp [berrySparseCurvatureMatrix, Matrix.trace_diagonal]

/-- Every constant unitary conjugate of the sparse curvature has energy `π`
in the spherical coordinate normalization used by the loop bounds. -/
theorem berrySparseCurvatureMatrix_conjugate_energy {n : ℕ}
    (u : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ) (hu : u * uᴴ = 1) :
    (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _v in (-1 : ℝ)..1,
      ‖uᴴ * berrySparseCurvatureMatrix * u‖ ^ 2) = Real.pi := by
  rw [berryFrobenius_unitary_conjugation u berrySparseCurvatureMatrix hu,
    berrySparseCurvatureMatrix_norm_sq]
  simp
  ring

/-- Unitary conjugation preserves the normalized imaginary trace flux. -/
theorem berrySparseCurvatureMatrix_conjugate_flux {n : ℕ}
    (u : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ) (hu : u * uᴴ = 1) :
    (∫ _φ in (0 : ℝ)..(2 * Real.pi), ∫ _v in (-1 : ℝ)..1,
      (Matrix.trace (uᴴ * berrySparseCurvatureMatrix * u)).im) / (2 * Real.pi) = 1 := by
  have htrace : Matrix.trace (uᴴ * berrySparseCurvatureMatrix * u) =
      Matrix.trace (berrySparseCurvatureMatrix (n := n)) := by
    rw [Matrix.trace_mul_comm]
    simp [← Matrix.mul_assoc, hu]
  rw [htrace, berrySparseCurvatureMatrix_trace]
  simp
  have hp : (2 * Real.pi : ℝ) ≠ 0 := by positivity
  field_simp
  ring

/-- Matrix-valued loop length estimate under the explicit meridian
holonomy-variation identity. -/
theorem berryMatrix_holonomy_length_bound {n : ℕ}
    (curvature transport : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    (velocity : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hf : ∀ φ, Continuous (fun u => (transport φ u)ᴴ * curvature φ u * transport φ u))
    (hv : Continuous velocity)
    (houter : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi))
    (hvar : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity φ = ∫ u in (-1 : ℝ)..1, (transport φ u)ᴴ * curvature φ u * transport φ u)
    (hu : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ u ∈ Set.Icc (-1 : ℝ) 1, transport φ u * (transport φ u)ᴴ = 1) :
    (∫ φ in (0 : ℝ)..(2 * Real.pi), ‖velocity φ‖) ^ 2 ≤
      4 * Real.pi * ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2 := by
  have h := berryCurvature_segment_length_bound
    (fun φ u => (transport φ u)ᴴ * curvature φ u * transport φ u)
    curvature velocity (show (0 : ℝ) < 2 * Real.pi by positivity)
    hf hv houter hvar (by
      intro φ hφ u hu'
      exact berryFrobenius_unitary_conjugation (transport φ u) (curvature φ u)
        (hu φ hφ u hu'))
  simp only [sub_zero] at h
  nlinarith

/-- The global energy bound follows from the variation formula and a
unit-winding length lower bound; both remain hypotheses. -/
theorem berryMatrix_energy_from_holonomy {n : ℕ}
    (curvature transport : ℝ → ℝ → Matrix (Fin n) (Fin n) ℂ)
    (velocity : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hf : ∀ φ, Continuous (fun u => (transport φ u)ᴴ * curvature φ u * transport φ u))
    (hv : Continuous velocity)
    (houter : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi))
    (hvar : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity φ = ∫ u in (-1 : ℝ)..1, (transport φ u)ᴴ * curvature φ u * transport φ u)
    (hu : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ u ∈ Set.Icc (-1 : ℝ) 1, transport φ u * (transport φ u)ᴴ = 1)
    (hwinding : 2 * Real.pi ≤ ∫ φ in (0 : ℝ)..(2 * Real.pi), ‖velocity φ‖) :
    Real.pi ≤ ∫ φ in (0 : ℝ)..(2 * Real.pi),
      ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2 := by
  exact berryGlobal_energy_from_loop_bound _ _
    (berryMatrix_holonomy_length_bound curvature transport velocity hf hv houter hvar hu) hwinding

/-- The central energy gap follows from the variation formula and two
geodesic segment-distance bounds, including independent integer branches. -/
theorem berryCentral_energy_from_segment_bounds
    (f curvature : ℝ → ℝ → V) (velocity : ℝ → V) (a b : Fin 432 → ℤ)
    (htotal : (∑ i, a i) + (∑ i, b i) = 1)
    (hf : ∀ φ, Continuous (f φ)) (hv : Continuous velocity)
    (houter : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi))
    (hvar : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity φ = ∫ u in (-1 : ℝ)..1, f φ u)
    (hnorm : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ u ∈ Set.Icc (-1 : ℝ) 1, ‖f φ u‖ = ‖curvature φ u‖)
    (hleftdist : (2 * Real.pi) ^ 2 * ∑ i, ((a i : ℝ) + 1 / 864) ^ 2 ≤
      (∫ φ in (0 : ℝ)..Real.pi, ‖velocity φ‖) ^ 2)
    (hrightdist : (2 * Real.pi) ^ 2 * ∑ i, ((b i : ℝ) - 1 / 864) ^ 2 ≤
      (∫ φ in Real.pi..(2 * Real.pi), ‖velocity φ‖) ^ 2) :
    Real.pi + Real.pi * (431 / 432) ≤
      ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2 := by
  have hp := Real.pi_pos
  have hs₁ : Set.Icc (0 : ℝ) Real.pi ⊆ Set.Icc 0 (2 * Real.pi) :=
    Set.Icc_subset_Icc le_rfl (by linarith)
  have hs₂ : Set.Icc Real.pi (2 * Real.pi) ⊆ Set.Icc (0 : ℝ) (2 * Real.pi) :=
    Set.Icc_subset_Icc hp.le le_rfl
  have hi₁ : IntervalIntegrable (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2)
      MeasureTheory.volume 0 Real.pi := houter.mono_set (by
    simpa [Set.uIcc_of_le hp.le, Set.uIcc_of_le (by linarith : (0 : ℝ) ≤ 2 * Real.pi)]
      using hs₁)
  have hi₂ : IntervalIntegrable (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2)
      MeasureTheory.volume Real.pi (2 * Real.pi) := houter.mono_set (by
    simpa [Set.uIcc_of_le (by linarith : Real.pi ≤ 2 * Real.pi),
      Set.uIcc_of_le (by linarith : (0 : ℝ) ≤ 2 * Real.pi)] using hs₂)
  have hl := berryCurvature_segment_length_bound f curvature velocity hp hf hv hi₁
    (fun φ hφ => hvar φ (hs₁ hφ)) (fun φ hφ => hnorm φ (hs₁ hφ))
  have hr := berryCurvature_segment_length_bound f curvature velocity
    (by linarith : Real.pi < 2 * Real.pi) hf hv hi₂
    (fun φ hφ => hvar φ (hs₂ hφ)) (fun φ hφ => hnorm φ (hs₂ hφ))
  have hsum := intervalIntegral.integral_add_adjacent_intervals hi₁ hi₂
  have hbound :
      2 * Real.pi * (∑ i, (((a i : ℝ) + 1 / 864) ^ 2 +
          ((b i : ℝ) - 1 / 864) ^ 2)) ≤
        ∫ φ in (0 : ℝ)..(2 * Real.pi),
          ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2 := by
    rw [← hsum, Finset.sum_add_distrib]
    nlinarith
  exact berryCentral_energy_from_branch_bound _ a b htotal hbound

/-- Matrix specialization of the central gap, conditional on the holonomy
variation identity and the two lifted geodesic-distance estimates. -/
theorem berryMatrix_central_energy_from_segments
    (curvature transport : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (velocity : ℝ → Matrix (Fin 432) (Fin 432) ℂ) (a b : Fin 432 → ℤ)
    (htotal : (∑ i, a i) + (∑ i, b i) = 1)
    (hf : ∀ φ, Continuous (fun u => (transport φ u)ᴴ * curvature φ u * transport φ u))
    (hv : Continuous velocity)
    (houter : IntervalIntegrable
      (fun φ => ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2)
      MeasureTheory.volume 0 (2 * Real.pi))
    (hvar : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      velocity φ = ∫ u in (-1 : ℝ)..1, (transport φ u)ᴴ * curvature φ u * transport φ u)
    (hu : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi),
      ∀ u ∈ Set.Icc (-1 : ℝ) 1, transport φ u * (transport φ u)ᴴ = 1)
    (hleftdist : (2 * Real.pi) ^ 2 * ∑ i, ((a i : ℝ) + 1 / 864) ^ 2 ≤
      (∫ φ in (0 : ℝ)..Real.pi, ‖velocity φ‖) ^ 2)
    (hrightdist : (2 * Real.pi) ^ 2 * ∑ i, ((b i : ℝ) - 1 / 864) ^ 2 ≤
      (∫ φ in Real.pi..(2 * Real.pi), ‖velocity φ‖) ^ 2) :
    Real.pi + Real.pi * (431 / 432) ≤
      ∫ φ in (0 : ℝ)..(2 * Real.pi),
        ∫ u in (-1 : ℝ)..1, ‖curvature φ u‖ ^ 2 := by
  apply berryCentral_energy_from_segment_bounds
    (fun φ u => (transport φ u)ᴴ * curvature φ u * transport φ u)
    curvature velocity a b htotal hf hv houter hvar
  · intro φ hφ u hu'
    exact berryFrobenius_unitary_conjugation (transport φ u) (curvature φ u)
      (hu φ hφ u hu')
  · exact hleftdist
  · exact hrightdist

end

end CHO
