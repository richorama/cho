module

public import Mathlib.Analysis.SpecialFunctions.Complex.Log
public import Mathlib.Algebra.Order.Chebyshev
public import Mathlib.LinearAlgebra.Matrix.Kronecker
public import Mathlib.Topology.Instances.Matrix
public import Mathlib.Tactic
public import CHO.Normalization

@[expose] public section

noncomputable section

namespace CHO

def wzDiskAction (k omega : ℝ) : ℝ :=
  (k / 2) * omega

def wzFillingPhase (k : ℝ) : ℂ :=
  Complex.exp ((k : ℂ) * (2 * (Real.pi : ℂ) * Complex.I))

def wzFillingChangePhase (k omega : ℝ) : ℂ :=
  Complex.exp
    (Complex.I *
      ((wzDiskAction k (omega + 4 * Real.pi) - wzDiskAction k omega : ℝ) : ℂ))

def wzHalfTurnAction (k : ℤ) : ℝ :=
  (k : ℝ) * Real.pi

def wzNormalizedDensity (k : ℤ) : ℝ :=
  wzHalfTurnAction k / 432

def wzSchurCarrierDensity (k : ℤ) (u v : ℝ) : ℝ :=
  wzHalfTurnAction k * (u * v)

theorem wzDiskAction_filling_shift (k omega : ℝ) :
    wzDiskAction k (omega + 4 * Real.pi) - wzDiskAction k omega =
      2 * Real.pi * k := by
  unfold wzDiskAction
  ring

theorem wzFillingChangePhase_eq_wzFillingPhase (k omega : ℝ) :
    wzFillingChangePhase k omega = wzFillingPhase k := by
  rw [wzFillingChangePhase, wzDiskAction_filling_shift]
  unfold wzFillingPhase
  congr 1
  push_cast
  ring

theorem wzFillingPhase_eq_one_iff_integer (k : ℝ) :
    wzFillingPhase k = 1 ↔ ∃ n : ℤ, k = n := by
  rw [wzFillingPhase, Complex.exp_eq_one_iff]
  constructor
  · rintro ⟨n, hn⟩
    have hc : (2 * (Real.pi : ℂ) * Complex.I) ≠ 0 :=
      Complex.two_pi_I_ne_zero
    have hk : (k : ℂ) = (n : ℂ) :=
      mul_right_cancel₀ hc (by simpa [mul_assoc] using hn)
    refine ⟨n, ?_⟩
    exact_mod_cast hk
  · rintro ⟨n, hn⟩
    refine ⟨n, ?_⟩
    rw [hn]
    push_cast
    ring

theorem wzFillingPhase_zero_eq_one : wzFillingPhase 0 = 1 :=
  (wzFillingPhase_eq_one_iff_integer 0).2 ⟨0, by norm_num⟩

theorem wzFillingPhase_two_eq_one : wzFillingPhase 2 = 1 :=
  (wzFillingPhase_eq_one_iff_integer 2).2 ⟨2, by norm_num⟩

theorem wzFillingChangePhase_eq_one_iff_integer (k omega : ℝ) :
    wzFillingChangePhase k omega = 1 ↔ ∃ n : ℤ, k = n := by
  rw [wzFillingChangePhase_eq_wzFillingPhase]
  exact wzFillingPhase_eq_one_iff_integer k

theorem wzNormalizedAction_filling_phase (k omega : ℝ) :
    Complex.exp
      (Complex.I *
        (((wzDiskAction k (omega + 4 * Real.pi) / 432 -
          wzDiskAction k omega / 432 : ℝ)) : ℂ)) = wzFillingPhase (k / 432) := by
  unfold wzDiskAction wzFillingPhase
  congr 1
  push_cast
  ring

theorem wzScaledAction_filling_independent_iff (k : ℤ) (N : ℕ) (hN : 0 < N) :
    wzFillingPhase ((k : ℝ) / (N : ℝ)) = 1 ↔ ∃ n : ℤ, k = (N : ℤ) * n := by
  rw [wzFillingPhase_eq_one_iff_integer]
  have hNreal : (N : ℝ) ≠ 0 := by exact_mod_cast (Nat.ne_of_gt hN)
  constructor
  · rintro ⟨n, hn⟩
    have h : (k : ℝ) = (n : ℝ) * (N : ℝ) :=
      (div_eq_iff hNreal).mp hn
    refine ⟨n, ?_⟩
    have hInt : k = n * (N : ℤ) := by exact_mod_cast h
    simpa [mul_comm] using hInt
  · rintro ⟨n, hn⟩
    refine ⟨n, ?_⟩
    have h : (k : ℝ) = (N : ℝ) * (n : ℝ) := by exact_mod_cast hn
    rw [h]
    exact (div_eq_iff hNreal).2 (by ring)

theorem wzNormalizedAction_filling_independent_iff (k : ℤ) :
    wzFillingPhase ((k : ℝ) / 432) = 1 ↔ ∃ n : ℤ, k = 432 * n := by
  have h := wzScaledAction_filling_independent_iff k 432 (by norm_num)
  simpa using h

theorem wzNormalizedAction_level_one_filling_dependent :
    wzFillingPhase ((1 : ℝ) / 432) ≠ 1 := by
  intro h
  have h' := (wzNormalizedAction_filling_independent_iff 1).1 (by simpa using h)
  obtain ⟨n, hn⟩ := h'
  omega

/-- Odd total phase has normalized mean-square cost at least `(pi/n)^2`. -/
theorem wzMeanSquare_phase_lower_bound (n : ℕ) (hn : 0 < n) (theta : Fin n → ℝ)
    (hwinding : ∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) :
    (Real.pi / n) ^ 2 ≤ (∑ i, theta i ^ 2) / n := by
  have hnreal : (0 : ℝ) < n := by exact_mod_cast hn
  have hnne : (n : ℝ) ≠ 0 := ne_of_gt hnreal
  obtain ⟨k, hk⟩ := hwinding
  have hodd : (1 : ℝ) ≤ |2 * (k : ℝ) + 1| := by
    rcases (show 0 ≤ k ∨ k ≤ -1 by omega) with hkpos | hkneg
    · have hcoeff : (1 : ℝ) ≤ 2 * (k : ℝ) + 1 := by
        exact_mod_cast (show (1 : ℤ) ≤ 2 * k + 1 by omega)
      rw [abs_of_nonneg (by linarith)]
      exact hcoeff
    · have hcoeff : 2 * (k : ℝ) + 1 ≤ -1 := by
        exact_mod_cast (show 2 * k + 1 ≤ (-1 : ℤ) by omega)
      rw [abs_of_nonpos (by linarith)]
      linarith
  have hcs := sq_sum_le_card_mul_sum_sq (s := Finset.univ) (f := theta)
  have hcs' : (∑ i, theta i) ^ 2 ≤ (n : ℝ) * ∑ i, theta i ^ 2 := by
    simpa using hcs
  have htotal : Real.pi ^ 2 ≤ (n : ℝ) * ∑ i, theta i ^ 2 := by
    have hcoeffSq : 1 ≤ (2 * (k : ℝ) + 1) ^ 2 := by
      rw [← sq_abs]
      nlinarith [sq_nonneg (|2 * (k : ℝ) + 1| - 1)]
    calc
      Real.pi ^ 2 ≤ ((2 * (k : ℝ) + 1) * Real.pi) ^ 2 := by
        nlinarith [mul_le_mul_of_nonneg_right hcoeffSq (sq_nonneg Real.pi)]
      _ = (∑ i, theta i) ^ 2 := by rw [hk]
      _ ≤ (n : ℝ) * ∑ i, theta i ^ 2 := hcs'
  rw [div_pow]
  rw [show (∑ i, theta i ^ 2) / (n : ℝ) =
    ((n : ℝ) * ∑ i, theta i ^ 2) / (n : ℝ) ^ 2 by field_simp]
  exact (div_le_div_iff_of_pos_right (sq_pos_of_pos hnreal)).2 htotal

theorem wzCarrierMeanSquare_phase_lower_bound (theta : Fin 432 → ℝ)
    (hwinding : ∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) :
    (Real.pi / 432) ^ 2 ≤ (∑ i, theta i ^ 2) / 432 :=
  wzMeanSquare_phase_lower_bound 432 (by norm_num) theta hwinding

/-- The bound is attained by distributing the minimal half-turn phase equally. -/
theorem wzCarrierMeanSquare_phase_minimum :
    ∃ theta : Fin 432 → ℝ,
      (∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) ∧
      (∑ i, theta i ^ 2) / 432 = (Real.pi / 432) ^ 2 := by
  refine ⟨fun _ => Real.pi / 432, ⟨0, ?_⟩, ?_⟩
  · simp
    field_simp
  · simp

theorem wzCarrierRms_phase_lower_bound (theta : Fin 432 → ℝ)
    (hwinding : ∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) :
    Real.pi / 432 ≤ Real.sqrt ((∑ i, theta i ^ 2) / 432) :=
  Real.le_sqrt_of_sq_le (wzCarrierMeanSquare_phase_lower_bound theta hwinding)

theorem wzCarrierRms_phase_minimum :
    ∃ theta : Fin 432 → ℝ,
      (∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) ∧
      Real.sqrt ((∑ i, theta i ^ 2) / 432) = Real.pi / 432 := by
  obtain ⟨theta, hwinding, hmin⟩ := wzCarrierMeanSquare_phase_minimum
  refine ⟨theta, hwinding, ?_⟩
  rw [hmin, Real.sqrt_sq (by positivity : 0 ≤ Real.pi / 432)]

/-- The sparse determinant half-turn puts the whole phase on one carrier
mode, while the minimum distributes it evenly. Their squared RMS costs differ
strictly under the normalized Hilbert--Schmidt metric. -/
theorem wzCarrier_uniform_beats_sparse_halfTurn :
    (Real.pi / 432) ^ 2 <
      (∑ i : Fin 432, (if i = 0 then Real.pi else 0) ^ 2) / 432 := by
  have hsparse :
      (∑ i : Fin 432, (if i = 0 then Real.pi else 0) ^ 2) = Real.pi ^ 2 := by
    rw [Finset.sum_eq_single (0 : Fin 432)]
    · simp
    · intro b _ hne
      simp [hne]
    · simp
  rw [hsparse]
  have hpi := Real.pi_pos
  nlinarith [sq_pos_of_pos hpi]

/-- The mean phase is the central direction; deviations from it are the
traceless directions in the phase subspace. -/
def wzPhaseMean {n : ℕ} (theta : Fin n → ℝ) : ℝ :=
  (∑ i, theta i) / n

def wzPhaseVariance {n : ℕ} (theta : Fin n → ℝ) : ℝ :=
  (∑ i, (theta i - wzPhaseMean theta) ^ 2) / n

/-- Quadratic phase cost with independently weighted central and traceless
directions, as for a bi-invariant Riemannian metric on a unitary group. -/
def wzBiInvariantPhaseCost {n : ℕ} (centralWeight tracelessWeight : ℝ)
    (theta : Fin n → ℝ) : ℝ :=
  centralWeight * (wzPhaseMean theta) ^ 2 + tracelessWeight * wzPhaseVariance theta

theorem wzPhaseMean_abs_lower_bound (n : ℕ) (hn : 0 < n) (theta : Fin n → ℝ)
    (hwinding : ∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) :
    Real.pi / n ≤ |wzPhaseMean theta| := by
  have hnreal : (0 : ℝ) < n := by exact_mod_cast hn
  obtain ⟨k, hk⟩ := hwinding
  have hodd : (1 : ℝ) ≤ |2 * (k : ℝ) + 1| := by
    rcases (show 0 ≤ k ∨ k ≤ -1 by omega) with hkpos | hkneg
    · have hcoeff : (1 : ℝ) ≤ 2 * (k : ℝ) + 1 := by
        exact_mod_cast (show (1 : ℤ) ≤ 2 * k + 1 by omega)
      rw [abs_of_nonneg (by linarith)]
      exact hcoeff
    · have hcoeff : 2 * (k : ℝ) + 1 ≤ -1 := by
        exact_mod_cast (show 2 * k + 1 ≤ (-1 : ℤ) by omega)
      rw [abs_of_nonpos (by linarith)]
      linarith
  have htotal : Real.pi ≤ |∑ i, theta i| := by
    rw [hk, abs_mul, abs_of_pos Real.pi_pos]
    nlinarith [mul_nonneg (sub_nonneg.mpr hodd) (le_of_lt Real.pi_pos)]
  rw [wzPhaseMean, abs_div, abs_of_pos hnreal]
  exact (div_le_div_iff_of_pos_right hnreal).2 htotal

theorem wzBiInvariantPhaseCost_lower_bound {n : ℕ} (hn : 0 < n)
    (centralWeight tracelessWeight : ℝ) (hc : 0 < centralWeight)
    (ht : 0 < tracelessWeight) (theta : Fin n → ℝ)
    (hwinding : ∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) :
    centralWeight * (Real.pi / n) ^ 2 ≤
      wzBiInvariantPhaseCost centralWeight tracelessWeight theta := by
  have hnreal : (0 : ℝ) < n := by exact_mod_cast hn
  have hm := wzPhaseMean_abs_lower_bound n hn theta hwinding
  have hmean : (Real.pi / n) ^ 2 ≤ (wzPhaseMean theta) ^ 2 := by
    have hsq : (Real.pi / n) ^ 2 ≤ |wzPhaseMean theta| ^ 2 :=
      (sq_le_sq₀ (by positivity) (abs_nonneg _)).2 hm
    simpa only [sq_abs] using hsq
  have hvar : 0 ≤ wzPhaseVariance theta := by
    apply div_nonneg
    · exact Finset.sum_nonneg fun i _ => sq_nonneg _
    · exact le_of_lt hnreal
  unfold wzBiInvariantPhaseCost
  nlinarith [mul_nonneg (le_of_lt hc) (sub_nonneg.mpr hmean),
    mul_nonneg (le_of_lt ht) hvar]

/-- Every positive central/traceless weighting has the same evenly distributed
minimum in the determinant half-turn sector. -/
theorem wzBiInvariantPhaseCost_uniform_minimum (centralWeight tracelessWeight : ℝ) :
    ∃ theta : Fin 432 → ℝ,
      (∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) ∧
      wzBiInvariantPhaseCost centralWeight tracelessWeight theta =
        centralWeight * (Real.pi / 432) ^ 2 := by
  refine ⟨fun _ => Real.pi / 432, ⟨0, ?_⟩, ?_⟩
  · simp
    field_simp
  · simp [wzBiInvariantPhaseCost, wzPhaseMean, wzPhaseVariance]

/-- Repeating 16 spinor phases over 27 modes preserves their normalized mean square. -/
theorem wzSpinorOnly_meanSquare (theta : Fin 16 → ℝ) :
    (∑ p : Fin 16 × Fin 27, theta p.1 ^ 2) / 432 =
      (∑ i, theta i ^ 2) / 16 := by
  simp only [Fintype.sum_prod_type, Finset.sum_const, Finset.card_fin, nsmul_eq_mul,
    ← Finset.mul_sum]
  ring

theorem wzSpinorOnlyRms_phase_lower_bound (theta : Fin 16 → ℝ)
    (hwinding : ∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) :
    Real.pi / 16 ≤ Real.sqrt ((∑ p : Fin 16 × Fin 27, theta p.1 ^ 2) / 432) := by
  rw [wzSpinorOnly_meanSquare]
  exact Real.le_sqrt_of_sq_le (wzMeanSquare_phase_lower_bound 16 (by norm_num) theta hwinding)

theorem wzSpinorOnlyRms_phase_minimum :
    ∃ theta : Fin 16 → ℝ,
      (∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) ∧
      Real.sqrt ((∑ p : Fin 16 × Fin 27, theta p.1 ^ 2) / 432) = Real.pi / 16 := by
  refine ⟨fun _ => Real.pi / 16, ⟨0, ?_⟩, ?_⟩
  · simp
    field_simp
  · rw [wzSpinorOnly_meanSquare (fun _ => Real.pi / 16)]
    simp
    exact Real.sqrt_sq (by positivity)

theorem wzSpinorOnlyRms_exceeds_carrier_min (theta : Fin 16 → ℝ)
    (hwinding : ∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) :
    Real.pi / 432 < Real.sqrt ((∑ p : Fin 16 × Fin 27, theta p.1 ^ 2) / 432) := by
  have hpi := Real.pi_pos
  exact lt_of_lt_of_le (by linarith) (wzSpinorOnlyRms_phase_lower_bound theta hwinding)

/-- The determinant of a factorized 16-by-27 carrier holonomy. -/
theorem wzCarrier_tensor_det (A : Matrix (Fin 16) (Fin 16) ℂ)
    (B : Matrix (Fin 27) (Fin 27) ℂ) :
    (Matrix.kronecker A B).det = A.det ^ 27 * B.det ^ 16 := by
  simpa only [Matrix.kronecker, Fintype.card_fin] using Matrix.det_kronecker A B

theorem wzCarrier_tensor_det_one (A : Matrix (Fin 16) (Fin 16) ℂ)
    (B : Matrix (Fin 27) (Fin 27) ℂ) (hA : A.det = 1) (hB : B.det = 1) :
    (Matrix.kronecker A B).det = 1 := by
  rw [wzCarrier_tensor_det, hA, hB]
  norm_num

theorem wzCarrier_albert_sign_cancelled (A : Matrix (Fin 16) (Fin 16) ℂ)
    (B : Matrix (Fin 27) (Fin 27) ℂ) (hA : A.det = 1) (hB : B.det = -1) :
    (Matrix.kronecker A B).det = 1 := by
  rw [wzCarrier_tensor_det, hA, hB]
  norm_num

theorem wzCarrier_spinor_sign_survives (A : Matrix (Fin 16) (Fin 16) ℂ)
    (B : Matrix (Fin 27) (Fin 27) ℂ) (hA : A.det = -1) (hB : B.det = 1) :
    (Matrix.kronecker A B).det = -1 := by
  rw [wzCarrier_tensor_det, hA, hB]
  norm_num

theorem wzCarrier_global_sign_cancelled :
    (- (1 : Matrix (Fin 16 × Fin 27) (Fin 16 × Fin 27) ℂ)).det = 1 := by
  rw [Matrix.det_neg, Matrix.det_one]
  norm_num

/-- A continuous real-orthogonal family over a connected space cannot change orientation. -/
theorem orthogonal_det_one_of_preconnected
    {X ι : Type*} [TopologicalSpace X] [PreconnectedSpace X]
    [Fintype ι] [DecidableEq ι]
    (A : X → Matrix ι ι ℝ) (hA : Continuous A)
    (horth : ∀ x, (A x).transpose * A x = 1)
    (base : X) (hbase : (A base).det = 1) (x : X) :
    (A x).det = 1 := by
  have hdet (y : X) : (A y).det * (A y).det = 1 := by
    have h := congrArg Matrix.det (horth y)
    simpa only [Matrix.det_mul, Matrix.det_transpose, Matrix.det_one] using h
  rcases mul_self_eq_one_iff.mp (hdet x) with hpos | hneg
  · exact hpos
  · have hcont : Continuous (fun y => (A y).det) := hA.matrix_det
    have hzero : (0 : ℝ) ∈ Set.Icc ((A x).det) ((A base).det) := by
      rw [hneg, hbase]
      norm_num
    obtain ⟨y, hy⟩ := intermediate_value_univ x base hcont hzero
    have h := hdet y
    change (A y).det = 0 at hy
    rw [hy] at h
    norm_num at h

/-- Complexifying determinant-one real factors does not create a determinant half-turn. -/
theorem wzCarrier_complexified_tensor_det_one
    (A : Matrix (Fin 16) (Fin 16) ℝ) (B : Matrix (Fin 27) (Fin 27) ℝ)
    (hA : A.det = 1) (hB : B.det = 1) :
    (Matrix.kronecker (Complex.ofRealHom.mapMatrix A)
      (Complex.ofRealHom.mapMatrix B)).det = 1 := by
  apply wzCarrier_tensor_det_one
  · rw [← Complex.ofRealHom.map_det, hA]
    norm_num
  · rw [← Complex.ofRealHom.map_det, hB]
    norm_num

theorem wzHalfTurn_normalized_lifts_differ :
    wzDiskAction 1 (2 * Real.pi) / 432 ≠
      wzDiskAction 1 (-2 * Real.pi) / 432 := by
  unfold wzDiskAction
  have hpi := Real.pi_pos
  intro h
  linarith

theorem wzHalfTurn_reverse_same_phase (k : ℤ) :
    Complex.exp (Complex.I * ((wzHalfTurnAction k : ℝ) : ℂ)) =
      Complex.exp (Complex.I * ((-wzHalfTurnAction k : ℝ) : ℂ)) := by
  rw [Complex.exp_eq_exp_iff_exp_sub_eq_one, Complex.exp_eq_one_iff]
  refine ⟨k, ?_⟩
  simp only [wzHalfTurnAction, Complex.ofReal_neg, Complex.ofReal_mul,
    Complex.ofReal_intCast]
  ring

theorem wzNormalizedDensity_level_one :
    wzNormalizedDensity 1 = Real.pi / 432 := by
  simp [wzNormalizedDensity, wzHalfTurnAction]

theorem wzPositiveIntegralDensity_lower_bound (k : ℤ) (hk : 0 < k) :
    Real.pi / 432 ≤ wzNormalizedDensity k := by
  have hk_real : (1 : ℝ) ≤ (k : ℝ) := by
    exact_mod_cast (show (1 : ℤ) ≤ k by omega)
  have hmul : Real.pi ≤ (k : ℝ) * Real.pi := by
    nlinarith [mul_le_mul_of_nonneg_right hk_real (le_of_lt Real.pi_pos)]
  unfold wzNormalizedDensity wzHalfTurnAction
  exact (div_le_div_iff_of_pos_right (by norm_num : (0 : ℝ) < 432)).2 hmul

theorem wzNormalizedDensity_neg_level_one :
    wzNormalizedDensity (-1) = -(Real.pi / 432) := by
  simp [wzNormalizedDensity, wzHalfTurnAction]
  ring

theorem wzNonzeroIntegralDensity_abs_lower_bound (k : ℤ) (hk : k ≠ 0) :
    Real.pi / 432 ≤ |wzNormalizedDensity k| := by
  have hk_abs : (1 : ℝ) ≤ |(k : ℝ)| := by
    by_cases hkneg : k < 0
    · have hkreal : (k : ℝ) < 0 := by exact_mod_cast hkneg
      have hkle : (1 : ℝ) ≤ -(k : ℝ) := by
        exact_mod_cast (show (1 : ℤ) ≤ -k by omega)
      rw [abs_of_neg hkreal]
      exact hkle
    · have hkpos : 0 < k := by omega
      have hkreal : 0 < (k : ℝ) := by exact_mod_cast hkpos
      have hkle : (1 : ℝ) ≤ (k : ℝ) := by
        exact_mod_cast (show (1 : ℤ) ≤ k by omega)
      rw [abs_of_nonneg (le_of_lt hkreal)]
      exact hkle
  have hmul : Real.pi ≤ |(k : ℝ)| * Real.pi := by
    nlinarith [mul_le_mul_of_nonneg_right hk_abs (le_of_lt Real.pi_pos)]
  unfold wzNormalizedDensity wzHalfTurnAction
  simp only [abs_div, abs_mul, abs_of_pos Real.pi_pos,
    abs_of_pos (by norm_num : (0 : ℝ) < 432)]
  exact (div_le_div_iff_of_pos_right (by norm_num : (0 : ℝ) < 432)).2 hmul

theorem wzPrimitiveDensity_iff (k : ℤ) :
    |wzNormalizedDensity k| = Real.pi / 432 ↔ k = 1 ∨ k = -1 := by
  constructor
  · intro h
    have hmul : |(k : ℝ)| * Real.pi = Real.pi := by
      have h' := h
      simp only [wzNormalizedDensity, wzHalfTurnAction, abs_div, abs_mul,
        abs_of_pos Real.pi_pos,
        abs_of_pos (by norm_num : (0 : ℝ) < 432)] at h'
      field_simp at h'
      nlinarith [Real.pi_pos]
    have hkabs : |(k : ℝ)| = 1 := by
      nlinarith [hmul, Real.pi_pos]
    have hk_real : (k : ℝ) = 1 ∨ (k : ℝ) = -1 := by
      by_cases hkneg : (k : ℝ) < 0
      · right
        rw [abs_of_neg hkneg] at hkabs
        linarith
      · left
        rw [abs_of_nonneg (le_of_not_gt hkneg)] at hkabs
        linarith
    rcases hk_real with hk | hk
    · left
      exact_mod_cast hk
    · right
      exact_mod_cast hk
  · rintro (rfl | rfl) <;>
      norm_num [wzNormalizedDensity, wzHalfTurnAction, abs_div, abs_mul,
        abs_of_pos Real.pi_pos]

theorem wzSchurCarrierDensity_eq_normalized (k : ℤ) (u v : ℝ)
    (hu : (16 : ℝ) * u = 1) (hv : (27 : ℝ) * v = 1) :
    wzSchurCarrierDensity k u v = wzNormalizedDensity k := by
  rw [wzSchurCarrierDensity, product_weight u v hu hv,
    wzNormalizedDensity, wzHalfTurnAction]
  ring

theorem wzSchurCarrierDensity_primitive_iff (k : ℤ) (u v : ℝ)
    (hu : (16 : ℝ) * u = 1) (hv : (27 : ℝ) * v = 1) :
    |wzSchurCarrierDensity k u v| = Real.pi / 432 ↔ k = 1 ∨ k = -1 := by
  rw [wzSchurCarrierDensity_eq_normalized k u v hu hv]
  exact wzPrimitiveDensity_iff k

end CHO
