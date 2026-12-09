module

public import CHO.Jordan
public import Mathlib.LinearAlgebra.LinearIndependent.Defs
public import Mathlib.Algebra.Polynomial.Roots
public import Mathlib.Order.Interval.Set.Infinite
public import Mathlib.Tactic.IntervalCases

@[expose] public section

noncomputable section

namespace CHO.Albert

def diagonal (a b c : ℝ) : Albert :=
  ⟨a, b, c, Octonion.zero, Octonion.zero, Octonion.zero⟩

theorem square_diagonal (a b c : ℝ) :
    square (diagonal a b c) = diagonal (a ^ 2) (b ^ 2) (c ^ 2) := by
  apply Albert.ext <;> (try apply Octonion.ext) <;>
    simp [square, diagonal, jordan, Octonion.scale, Octonion.zero, Octonion.inner,
      Octonion.add, Octonion.mul, Octonion.conj] <;> ring

@[simp] theorem d1_add (x y : Albert) : (x + y).d1 = x.d1 + y.d1 := rfl
@[simp] theorem d2_add (x y : Albert) : (x + y).d2 = x.d2 + y.d2 := rfl
@[simp] theorem d3_add (x y : Albert) : (x + y).d3 = x.d3 + y.d3 := rfl
@[simp] theorem d1_smul (r : ℝ) (x : Albert) : (r • x).d1 = r * x.d1 := rfl
@[simp] theorem d2_smul (r : ℝ) (x : Albert) : (r • x).d2 = r * x.d2 := rfl
@[simp] theorem d3_smul (r : ℝ) (x : Albert) : (r • x).d3 = r * x.d3 := rfl
@[simp] theorem d1_zero : (0 : Albert).d1 = 0 := rfl
@[simp] theorem d2_zero : (0 : Albert).d2 = 0 := rfl
@[simp] theorem d3_zero : (0 : Albert).d3 = 0 := rfl

def powers (x : Albert) (i : Fin 3) : Albert :=
  if i = 0 then one else if i = 1 then x else square x

def diagonalMinor (x : Albert) : ℝ :=
  (x.d2 - x.d1) * ((square x).d3 - (square x).d1) -
    (x.d3 - x.d1) * ((square x).d2 - (square x).d1)

theorem powers_linear_independent_of_diagonalMinor (x : Albert)
    (hminor : diagonalMinor x ≠ 0) : LinearIndependent ℝ (powers x) := by
  rw [Fintype.linearIndependent_iff]
  intro coeff hsum
  simp only [powers, Fin.sum_univ_succ, Fin.isValue, Fin.succ_zero_eq_one,
    Fin.succ_one_eq_two, ↓reduceIte] at hsum
  have h1 : coeff 0 + coeff 1 * x.d1 + coeff 2 * (square x).d1 = 0 := by
    have h := congrArg Albert.d1 hsum
    simp [one] at h
    linarith
  have h2 : coeff 0 + coeff 1 * x.d2 + coeff 2 * (square x).d2 = 0 := by
    have h := congrArg Albert.d2 hsum
    simp [one] at h
    linarith
  have h3 : coeff 0 + coeff 1 * x.d3 + coeff 2 * (square x).d3 = 0 := by
    have h := congrArg Albert.d3 hsum
    simp [one] at h
    linarith
  have hc2 : coeff 2 = 0 := by
    have hm : diagonalMinor x * coeff 2 = 0 := by
      dsimp [diagonalMinor]
      linear_combination (x.d2 - x.d1) * (h3 - h1) - (x.d3 - x.d1) * (h2 - h1)
    exact (mul_eq_zero.mp hm).resolve_left hminor
  have hc1 : coeff 1 = 0 := by
    have hm : diagonalMinor x * coeff 1 = 0 := by
      dsimp [diagonalMinor]
      linear_combination ((square x).d3 - (square x).d1) * (h2 - h1) -
        ((square x).d2 - (square x).d1) * (h3 - h1)
    exact (mul_eq_zero.mp hm).resolve_left hminor
  have hc0 : coeff 0 = 0 := by rw [hc1, hc2] at h1; linarith
  intro i
  fin_cases i <;> simp [hc0, hc1, hc2]

theorem quadratic_relation_trivial_of_diagonalMinor (x : Albert)
    (hminor : diagonalMinor x ≠ 0) (a b c : ℝ)
    (h : a • one + b • x + c • square x = 0) : a = 0 ∧ b = 0 ∧ c = 0 := by
  let coeff : Fin 3 → ℝ := fun i => if i = 0 then a else if i = 1 then b else c
  have hsum : ∑ i, coeff i • powers x i = 0 := by
    simpa [coeff, powers, Fin.sum_univ_succ, add_assoc] using h
  have hcoeff := (Fintype.linearIndependent_iff.mp
    (powers_linear_independent_of_diagonalMinor x hminor)) coeff hsum
  exact ⟨by simpa [coeff] using hcoeff 0, by simpa [coeff] using hcoeff 1,
    by simpa [coeff] using hcoeff 2⟩

/-- Evaluates the terms through degree two; higher coefficients are ignored. -/
def evalQuadratic (x : Albert) (p : Polynomial ℝ) : Albert :=
  p.coeff 0 • one + p.coeff 1 • x + p.coeff 2 • square x

theorem quadratic_polynomial_zero_of_diagonalMinor (x : Albert)
    (hminor : diagonalMinor x ≠ 0) (p : Polynomial ℝ) (hp : p.natDegree ≤ 2)
    (h : evalQuadratic x p = 0) : p = 0 := by
  obtain ⟨h0, h1, h2⟩ := quadratic_relation_trivial_of_diagonalMinor x hminor
    (p.coeff 0) (p.coeff 1) (p.coeff 2) h
  apply Polynomial.ext
  intro n
  by_cases hn : n < 3
  · interval_cases n <;> simp [h0, h1, h2]
  · have hn' : p.natDegree < n := by omega
    simp [Polynomial.coeff_eq_zero_of_natDegree_lt hn']

def characteristicPolynomial (x : Albert) : Polynomial ℝ :=
  Polynomial.X ^ 3 - Polynomial.C (trace x) * Polynomial.X ^ 2 +
    Polynomial.C (quadratic x) * Polynomial.X - Polynomial.C (determinant x)

/-- Evaluates the terms through degree three using the stated Jordan powers. -/
def evalCubic (x : Albert) (p : Polynomial ℝ) : Albert :=
  evalQuadratic x p + p.coeff 3 • cube x

theorem evalCubic_eq_evalQuadratic (x : Albert) (p : Polynomial ℝ)
    (hp : p.natDegree < 3) : evalCubic x p = evalQuadratic x p := by
  simp [evalCubic, Polynomial.coeff_eq_zero_of_natDegree_lt hp]

theorem characteristicPolynomial_degree (x : Albert) :
    (characteristicPolynomial x).natDegree = 3 := by
  apply Polynomial.natDegree_eq_of_le_of_coeff_ne_zero
  · rw [Polynomial.natDegree_le_iff_coeff_eq_zero]
    intro n hn
    simp [characteristicPolynomial, Polynomial.coeff_sub, Polynomial.coeff_add,
      Polynomial.coeff_C_mul, Polynomial.coeff_X_pow, Polynomial.coeff_X, Polynomial.coeff_C,
      show n ≠ 3 by omega, show n ≠ 2 by omega, show (1 : ℕ) ≠ n by omega,
      show n ≠ 0 by omega]
  · norm_num [characteristicPolynomial, Polynomial.coeff_sub, Polynomial.coeff_add,
      Polynomial.coeff_C_mul, Polynomial.coeff_X_pow, Polynomial.coeff_X, Polynomial.coeff_C]

theorem evalCubic_characteristic (x : Albert) :
    evalCubic x (characteristicPolynomial x) = 0 := by
  have h := cayley_hamilton x
  simp only [sub_eq_sub, add_eq_add, scale_eq_smul] at h
  change cube x - trace x • square x + quadratic x • x - determinant x • one = 0 at h
  calc
    evalCubic x (characteristicPolynomial x) =
        cube x - trace x • square x + quadratic x • x - determinant x • one := by
      simp [evalCubic, evalQuadratic, characteristicPolynomial, Polynomial.coeff_sub,
        Polynomial.coeff_add, Polynomial.coeff_C_mul, Polynomial.coeff_X_pow,
        Polynomial.coeff_X, Polynomial.coeff_C]
      module
    _ = 0 := h

theorem exact_cubic_of_diagonalMinor (x : Albert) (hminor : diagonalMinor x ≠ 0) :
    (characteristicPolynomial x).natDegree = 3 ∧
    evalCubic x (characteristicPolynomial x) = 0 ∧
    ∀ p : Polynomial ℝ, p.natDegree < 3 → evalCubic x p = 0 → p = 0 := by
  refine ⟨characteristicPolynomial_degree x, evalCubic_characteristic x, ?_⟩
  intro p hp heval
  rw [evalCubic_eq_evalQuadratic _ p hp] at heval
  exact quadratic_polynomial_zero_of_diagonalMinor x hminor p (by omega) heval

def diagonalPerturb (x : Albert) (t : ℝ) : Albert :=
  ⟨x.d1, x.d2 + t, x.d3 + 2 * t, x.z1, x.z2, x.z3⟩

theorem diagonalPerturb_eq (x : Albert) (t : ℝ) :
    diagonalPerturb x t = x + t • diagonal 0 1 2 := by
  change diagonalPerturb x t = add x (scale t (diagonal 0 1 2))
  apply Albert.ext <;> (try apply Octonion.ext) <;>
    simp [diagonalPerturb, diagonal, add, scale, Octonion.zero, Octonion.add, Octonion.scale,
      mul_comm]

def diagonalMinorPolynomial (x : Albert) : Polynomial ℝ :=
  let t := Polynomial.X
  let C := Polynomial.C
  (C (x.d2 - x.d1) + t) *
      (C ((square x).d3 - (square x).d1) + C (4 * x.d3) * t + C 4 * t ^ 2) -
    (C (x.d3 - x.d1) + C 2 * t) *
      (C ((square x).d2 - (square x).d1) + C (2 * x.d2) * t + t ^ 2)

theorem diagonalMinorPolynomial_eval (x : Albert) (t : ℝ) :
    (diagonalMinorPolynomial x).eval t = diagonalMinor (diagonalPerturb x t) := by
  simp [diagonalMinorPolynomial, diagonalMinor, diagonalPerturb, square, jordan]
  ring

theorem diagonalMinorPolynomial_ne_zero (x : Albert) :
    diagonalMinorPolynomial x ≠ 0 := by
  intro h
  have h0 := congrArg (Polynomial.eval (0 : ℝ)) h
  have h1 := congrArg (Polynomial.eval (1 : ℝ)) h
  have h2 := congrArg (Polynomial.eval (2 : ℝ)) h
  have h3 := congrArg (Polynomial.eval (3 : ℝ)) h
  norm_num [diagonalMinorPolynomial] at h0 h1 h2 h3
  nlinarith [h0, h1, h2, h3]

theorem finite_bad_diagonal_perturbations (x : Albert) :
    Set.Finite {t : ℝ | diagonalMinor (diagonalPerturb x t) = 0} := by
  simpa only [← diagonalMinorPolynomial_eval, Polynomial.IsRoot] using
    Polynomial.finite_setOfPred_isRoot (diagonalMinorPolynomial_ne_zero x)

theorem exists_small_perturbation_minor (x : Albert) {ε : ℝ} (hε : 0 < ε) :
    ∃ t : ℝ, |t| < ε ∧ diagonalMinor (diagonalPerturb x t) ≠ 0 := by
  have hinfinite : Set.Infinite (Set.Ioo (-ε) ε) := Set.Ioo_infinite (by linarith)
  have hexists : ∃ t ∈ Set.Ioo (-ε) ε, (diagonalMinorPolynomial x).eval t ≠ 0 := by
    by_contra h
    push Not at h
    apply diagonalMinorPolynomial_ne_zero x
    apply Polynomial.eq_zero_of_infinite_isRoot
    exact hinfinite.mono (by intro t ht; exact h t ht)
  obtain ⟨t, ht, hp⟩ := hexists
  exact ⟨t, abs_lt.mpr ht, by simpa only [diagonalMinorPolynomial_eval] using hp⟩

theorem exists_small_perturbation_independent (x : Albert) {ε : ℝ} (hε : 0 < ε) :
    ∃ t : ℝ, |t| < ε ∧ LinearIndependent ℝ (powers (diagonalPerturb x t)) := by
  obtain ⟨t, ht, hminor⟩ := exists_small_perturbation_minor x hε
  exact ⟨t, ht, powers_linear_independent_of_diagonalMinor _ hminor⟩

theorem exists_small_perturbation_exact_cubic (x : Albert) {ε : ℝ} (hε : 0 < ε) :
    ∃ t : ℝ, |t| < ε ∧
      let y := diagonalPerturb x t
      (characteristicPolynomial y).natDegree = 3 ∧
      evalCubic y (characteristicPolynomial y) = 0 ∧
      ∀ p : Polynomial ℝ, p.natDegree < 3 → evalCubic y p = 0 → p = 0 := by
  obtain ⟨t, ht, hminor⟩ := exists_small_perturbation_minor x hε
  exact ⟨t, ht, exact_cubic_of_diagonalMinor _ hminor⟩

theorem diagonal_powers_linear_independent {a b c : ℝ}
    (hab : a ≠ b) (hac : a ≠ c) (hbc : b ≠ c) :
    LinearIndependent ℝ
      (fun i : Fin 3 =>
        if i = 0 then one else if i = 1 then diagonal a b c
        else square (diagonal a b c)) := by
  change LinearIndependent ℝ (powers (diagonal a b c))
  apply powers_linear_independent_of_diagonalMinor
  have hminor : diagonalMinor (diagonal a b c) = (b - a) * (c - a) * (c - b) := by
    rw [diagonalMinor, square_diagonal]
    dsimp [diagonal]
    ring
  rw [hminor]
  exact mul_ne_zero (mul_ne_zero (sub_ne_zero.mpr hab.symm) (sub_ne_zero.mpr hac.symm))
    (sub_ne_zero.mpr hbc.symm)

end CHO.Albert
