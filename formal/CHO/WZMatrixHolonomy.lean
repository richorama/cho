module

public import CHO.WZLevel
public import CHO.BerryHolonomyEstimate

@[expose] public section

noncomputable section
open scoped ComplexConjugate Matrix Matrix.Norms.Frobenius

namespace CHO

/-- The skew-Hermitian diagonal generator associated with a real phase lift. -/
def wzPhaseGenerator {n : ℕ} (theta : Fin n → ℝ) : Matrix (Fin n) (Fin n) ℂ :=
  Matrix.diagonal fun i => (theta i : ℂ) * Complex.I

/-- The diagonal phase matrix represented by a real phase lift. -/
def wzPhaseHolonomy {n : ℕ} (theta : Fin n → ℝ) : Matrix (Fin n) (Fin n) ℂ :=
  Matrix.diagonal fun i => Complex.exp ((theta i : ℂ) * Complex.I)

theorem wzPhaseHolonomy_unitary {n : ℕ} (theta : Fin n → ℝ) :
    wzPhaseHolonomy theta * (wzPhaseHolonomy theta)ᴴ = 1 ∧
      (wzPhaseHolonomy theta)ᴴ * wzPhaseHolonomy theta = 1 := by
  have hphase (i : Fin n) :
      star (Complex.exp ((theta i : ℂ) * Complex.I)) *
          Complex.exp ((theta i : ℂ) * Complex.I) = 1 := by
    change conj (Complex.exp ((theta i : ℂ) * Complex.I)) *
      Complex.exp ((theta i : ℂ) * Complex.I) = 1
    rw [← Complex.exp_conj, ← Complex.exp_add]
    simp [Complex.conj_ofReal, Complex.conj_I]
  constructor
  · simp [wzPhaseHolonomy, Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
    funext i
    simpa [mul_comm] using hphase i
  · simp [wzPhaseHolonomy, Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
    funext i
    exact hphase i

theorem wzPhaseHolonomy_det {n : ℕ} (theta : Fin n → ℝ) :
    (wzPhaseHolonomy theta).det =
      Complex.exp (((∑ i, theta i : ℝ) : ℂ) * Complex.I) := by
  rw [wzPhaseHolonomy, Matrix.det_diagonal, ← Complex.exp_sum]
  rw [← Finset.sum_mul, ← Complex.ofReal_sum]

theorem wzPhaseHolonomy_det_eq_neg_one_iff {n : ℕ} (theta : Fin n → ℝ) :
    (wzPhaseHolonomy theta).det = -1 ↔
      ∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi := by
  rw [wzPhaseHolonomy_det]
  constructor
  · intro hdet
    have hexp :
        Complex.exp (((∑ i, theta i : ℝ) : ℂ) * Complex.I) =
          Complex.exp ((Real.pi : ℂ) * Complex.I) := by
      simpa only [Complex.exp_pi_mul_I] using hdet
    obtain ⟨k, hk⟩ := Complex.exp_eq_exp_iff_exists_int.mp hexp
    have him := congrArg Complex.im hk
    have hsum : (∑ i, theta i) = Real.pi + (k : ℝ) * (2 * Real.pi) := by
      simpa [Complex.I_re, Complex.I_im] using him
    refine ⟨k, ?_⟩
    rw [hsum]
    ring
  · rintro ⟨k, hk⟩
    rw [hk]
    have hexp :
        (((2 * (k : ℝ) + 1) * Real.pi : ℝ) : ℂ) * Complex.I =
          (Real.pi : ℂ) * Complex.I + (k : ℂ) * (2 * (Real.pi : ℂ) * Complex.I) := by
      have hreal :
          ((2 * (k : ℝ) + 1) * Real.pi : ℝ) =
            Real.pi + (k : ℝ) * (2 * Real.pi) := by ring
      have hcast :
          (((2 * (k : ℝ) + 1) * Real.pi : ℝ) : ℂ) =
            (Real.pi : ℂ) + (k : ℂ) * (2 * (Real.pi : ℂ)) := by
        exact_mod_cast hreal
      rw [hcast]
      ring
    rw [← Complex.exp_pi_mul_I]
    exact Complex.exp_eq_exp_iff_exists_int.mpr ⟨k, hexp⟩

theorem wzPhaseGenerator_norm_sq {n : ℕ} (theta : Fin n → ℝ) :
    ‖wzPhaseGenerator theta‖ ^ 2 = ∑ i, theta i ^ 2 := by
  rw [berryFrobenius_norm_sq_trace]
  simp [wzPhaseGenerator, Matrix.diagonal_conjTranspose,
    Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal]
  simp only [pow_two]

/-- The normalized squared Hilbert--Schmidt size of a phase lift is unchanged
by unitary conjugation of its generator. -/
theorem wzPhaseGenerator_conjugation_cost {n : ℕ} (theta : Fin n → ℝ)
    (u : Matrix (Fin n) (Fin n) ℂ) (hu : u * uᴴ = 1) :
    ‖uᴴ * wzPhaseGenerator theta * u‖ ^ 2 / n =
      ‖wzPhaseGenerator theta‖ ^ 2 / n := by
  rw [berryFrobenius_unitary_conjugation u (wzPhaseGenerator theta) hu]

theorem wzCarrierGenerator_norm_lower_bound (theta : Fin 432 → ℝ)
    (hwinding : ∃ k : ℤ, (∑ i, theta i) = (2 * (k : ℝ) + 1) * Real.pi) :
    (Real.pi / 432) ^ 2 ≤ ‖wzPhaseGenerator theta‖ ^ 2 / 432 := by
  rw [wzPhaseGenerator_norm_sq]
  exact wzCarrierMeanSquare_phase_lower_bound theta hwinding

end CHO
