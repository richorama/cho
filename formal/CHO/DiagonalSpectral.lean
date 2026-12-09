module

public import CHO.Spectral

@[expose] public section

noncomputable section

namespace CHO.Albert

def diagonalUnit : Fin 3 → Albert
  | 0 => diagonal 1 0 0
  | 1 => diagonal 0 1 0
  | 2 => diagonal 0 0 1

def diagonalValue (x : Albert) : Fin 3 → ℝ
  | 0 => x.d1
  | 1 => x.d2
  | 2 => x.d3

theorem diagonalUnit_idempotent (i : Fin 3) : square (diagonalUnit i) = diagonalUnit i := by
  fin_cases i <;> simp only [diagonalUnit] <;> rw [square_diagonal] <;>
    simp [diagonal]

theorem diagonalUnit_nonzero (i : Fin 3) : diagonalUnit i ≠ 0 := by
  intro h
  fin_cases i
  · have hd := congrArg Albert.d1 h
    norm_num [diagonalUnit, diagonal, zero] at hd
  · have hd := congrArg Albert.d2 h
    norm_num [diagonalUnit, diagonal, zero] at hd
  · have hd := congrArg Albert.d3 h
    norm_num [diagonalUnit, diagonal, zero] at hd

theorem jordan_diagonal (a b c d e f : ℝ) :
    jordan (diagonal a b c) (diagonal d e f) = diagonal (a * d) (b * e) (c * f) := by
  apply Albert.ext <;> (try apply Octonion.ext) <;>
    simp [jordan, diagonal, Octonion.zero, Octonion.inner, Octonion.scale,
      Octonion.add, Octonion.conj, Octonion.mul]

/-- Primitivity means that an idempotent has no nontrivial orthogonal
idempotent splitting. -/
def IsPrimitiveIdempotent (e : Albert) : Prop :=
  e ≠ 0 ∧ square e = e ∧
    ¬ ∃ p q : Albert, p ≠ 0 ∧ q ≠ 0 ∧ square p = p ∧ square q = q ∧
      jordan p q = 0 ∧ p + q = e

private theorem jordan_e1_complement_d2 (x : Albert) :
    (jordan x (add (diagonalUnit 0) (sub zero x))).d2 =
      -(x.d2 ^ 2 + Octonion.normSq x.z3 + Octonion.normSq x.z1) := by
  dsimp [jordan, add, sub, zero, diagonalUnit, diagonal, Octonion.add,
    Octonion.zero,
    Octonion.neg, Octonion.inner, Octonion.normSq]
  ring

private theorem jordan_e1_complement_d3 (x : Albert) :
    (jordan x (add (diagonalUnit 0) (sub zero x))).d3 =
      -(x.d3 ^ 2 + Octonion.normSq x.z1 + Octonion.normSq x.z2) := by
  dsimp [jordan, add, sub, zero, diagonalUnit, diagonal, Octonion.add,
    Octonion.zero,
    Octonion.neg, Octonion.inner, Octonion.normSq]
  ring

private theorem jordan_e2_complement_d1 (x : Albert) :
    (jordan x (add (diagonalUnit 1) (sub zero x))).d1 =
      -(x.d1 ^ 2 + Octonion.normSq x.z2 + Octonion.normSq x.z3) := by
  dsimp [jordan, add, sub, zero, diagonalUnit, diagonal, Octonion.add,
    Octonion.zero, Octonion.neg, Octonion.inner, Octonion.normSq]
  ring

private theorem jordan_e2_complement_d3 (x : Albert) :
    (jordan x (add (diagonalUnit 1) (sub zero x))).d3 =
      -(x.d3 ^ 2 + Octonion.normSq x.z1 + Octonion.normSq x.z2) := by
  dsimp [jordan, add, sub, zero, diagonalUnit, diagonal, Octonion.add,
    Octonion.zero, Octonion.neg, Octonion.inner, Octonion.normSq]
  ring

private theorem jordan_e3_complement_d1 (x : Albert) :
    (jordan x (add (diagonalUnit 2) (sub zero x))).d1 =
      -(x.d1 ^ 2 + Octonion.normSq x.z2 + Octonion.normSq x.z3) := by
  dsimp [jordan, add, sub, zero, diagonalUnit, diagonal, Octonion.add,
    Octonion.zero, Octonion.neg, Octonion.inner, Octonion.normSq]
  ring

private theorem jordan_e3_complement_d2 (x : Albert) :
    (jordan x (add (diagonalUnit 2) (sub zero x))).d2 =
      -(x.d2 ^ 2 + Octonion.normSq x.z3 + Octonion.normSq x.z1) := by
  dsimp [jordan, add, sub, zero, diagonalUnit, diagonal, Octonion.add,
    Octonion.zero, Octonion.neg, Octonion.inner, Octonion.normSq]
  ring

theorem diagonalUnit_zero_primitive : IsPrimitiveIdempotent (diagonalUnit 0) := by
  refine ⟨diagonalUnit_nonzero 0, diagonalUnit_idempotent 0, ?_⟩
  intro hsplit
  obtain ⟨p, q, hp, hq, hp2, hq2, hpq, hadd⟩ := hsplit
  have hq_repr : q = add (diagonalUnit 0) (sub zero p) := by
    calc
      q = -p + (p + q) := by abel
      _ = -p + diagonalUnit 0 := by rw [hadd]
      _ = diagonalUnit 0 + -p := by abel
      _ = add (diagonalUnit 0) (sub zero p) := rfl
  have horth : jordan p (add (diagonalUnit 0) (sub zero p)) = 0 := by
    rw [← hq_repr]
    exact hpq
  have hd2 := congrArg Albert.d2 horth
  rw [jordan_e1_complement_d2] at hd2
  change -(p.d2 ^ 2 + Octonion.normSq p.z3 + Octonion.normSq p.z1) = 0 at hd2
  have hd3 := congrArg Albert.d3 horth
  rw [jordan_e1_complement_d3] at hd3
  change -(p.d3 ^ 2 + Octonion.normSq p.z1 + Octonion.normSq p.z2) = 0 at hd3
  have hp_d2 : p.d2 = 0 := by
    have hn1 := Octonion.normSq_nonneg p.z1
    have hn3 := Octonion.normSq_nonneg p.z3
    nlinarith [sq_nonneg p.d2]
  have hp_d3 : p.d3 = 0 := by
    have hn1 := Octonion.normSq_nonneg p.z1
    have hn2 := Octonion.normSq_nonneg p.z2
    nlinarith [sq_nonneg p.d3]
  have hp_z1 : p.z1 = Octonion.zero :=
    Octonion.eq_zero_of_normSq_eq_zero p.z1 (by
      have hn1 := Octonion.normSq_nonneg p.z1
      have hn := Octonion.normSq_nonneg p.z3
      nlinarith [sq_nonneg p.d2])
  have hp_z2 : p.z2 = Octonion.zero :=
    Octonion.eq_zero_of_normSq_eq_zero p.z2 (by
      have hn := Octonion.normSq_nonneg p.z1
      have hn2 := Octonion.normSq_nonneg p.z2
      nlinarith [sq_nonneg p.d3])
  have hp_z3 : p.z3 = Octonion.zero :=
    Octonion.eq_zero_of_normSq_eq_zero p.z3 (by
      have hn := Octonion.normSq_nonneg p.z1
      have hn3 := Octonion.normSq_nonneg p.z3
      nlinarith [sq_nonneg p.d2])
  have hp_d1 : p.d1 * p.d1 = p.d1 := by
    have h := congrArg Albert.d1 hp2
    simp [square, jordan, Octonion.inner, hp_z2, hp_z3, Octonion.zero] at h
    exact h
  have hp_d1_cases : p.d1 = 0 ∨ p.d1 = 1 := by
    have hmul : p.d1 * (p.d1 - 1) = 0 := by nlinarith [hp_d1]
    rcases mul_eq_zero.mp hmul with h | h
    · exact Or.inl h
    · exact Or.inr (by linarith)
  have hp_eq : p = diagonal p.d1 0 0 := by
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      simp [diagonal, hp_d2, hp_d3, hp_z1, hp_z2, hp_z3, Octonion.zero]
  rcases hp_d1_cases with hp_d1_zero | hp_d1_one
  · apply hp
    rw [hp_eq, hp_d1_zero]
    rfl
  · have hp_e1 : p = diagonalUnit 0 := by
      rw [hp_eq, hp_d1_one]
      rfl
    have hadd' : diagonalUnit 0 + q = diagonalUnit 0 := by
      simpa [hp_e1] using hadd
    have hadd'' : diagonalUnit 0 + q = diagonalUnit 0 + (0 : Albert) := by
      simpa using hadd'
    have hq_zero : q = 0 := add_left_cancel hadd''
    exact hq hq_zero

theorem diagonalUnit_one_primitive : IsPrimitiveIdempotent (diagonalUnit 1) := by
  refine ⟨diagonalUnit_nonzero 1, diagonalUnit_idempotent 1, ?_⟩
  intro hsplit
  obtain ⟨p, q, hp, hq, hp2, hq2, hpq, hadd⟩ := hsplit
  have hq_repr : q = add (diagonalUnit 1) (sub zero p) := by
    calc
      q = -p + (p + q) := by abel
      _ = -p + diagonalUnit 1 := by rw [hadd]
      _ = diagonalUnit 1 + -p := by abel
      _ = add (diagonalUnit 1) (sub zero p) := rfl
  have horth : jordan p (add (diagonalUnit 1) (sub zero p)) = 0 := by
    rw [← hq_repr]
    exact hpq
  have hd1 := congrArg Albert.d1 horth
  rw [jordan_e2_complement_d1] at hd1
  change -(p.d1 ^ 2 + Octonion.normSq p.z2 + Octonion.normSq p.z3) = 0 at hd1
  have hd3 := congrArg Albert.d3 horth
  rw [jordan_e2_complement_d3] at hd3
  change -(p.d3 ^ 2 + Octonion.normSq p.z1 + Octonion.normSq p.z2) = 0 at hd3
  have hp_d1 : p.d1 = 0 := by
    have hn2 := Octonion.normSq_nonneg p.z2
    have hn3 := Octonion.normSq_nonneg p.z3
    nlinarith [sq_nonneg p.d1]
  have hp_d3 : p.d3 = 0 := by
    have hn1 := Octonion.normSq_nonneg p.z1
    have hn2 := Octonion.normSq_nonneg p.z2
    nlinarith [sq_nonneg p.d3]
  have hp_z1 : p.z1 = Octonion.zero :=
    Octonion.eq_zero_of_normSq_eq_zero p.z1 (by
      have hn1 := Octonion.normSq_nonneg p.z1
      have hn2 := Octonion.normSq_nonneg p.z2
      nlinarith [sq_nonneg p.d3])
  have hp_z2 : p.z2 = Octonion.zero :=
    Octonion.eq_zero_of_normSq_eq_zero p.z2 (by
      have hn2 := Octonion.normSq_nonneg p.z2
      have hn3 := Octonion.normSq_nonneg p.z3
      nlinarith [sq_nonneg p.d1])
  have hp_z3 : p.z3 = Octonion.zero :=
    Octonion.eq_zero_of_normSq_eq_zero p.z3 (by
      have hn2 := Octonion.normSq_nonneg p.z2
      have hn3 := Octonion.normSq_nonneg p.z3
      nlinarith [sq_nonneg p.d1])
  have hp_d2 : p.d2 * p.d2 = p.d2 := by
    have h := congrArg Albert.d2 hp2
    simp [square, jordan, Octonion.inner, hp_z1, hp_z3, Octonion.zero] at h
    exact h
  have hp_d2_cases : p.d2 = 0 ∨ p.d2 = 1 := by
    have hmul : p.d2 * (p.d2 - 1) = 0 := by nlinarith [hp_d2]
    rcases mul_eq_zero.mp hmul with h | h
    · exact Or.inl h
    · exact Or.inr (by linarith)
  have hp_eq : p = diagonal 0 p.d2 0 := by
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      simp [diagonal, hp_d1, hp_d3, hp_z1, hp_z2, hp_z3, Octonion.zero]
  rcases hp_d2_cases with hp_d2_zero | hp_d2_one
  · apply hp
    rw [hp_eq, hp_d2_zero]
    rfl
  · have hp_e2 : p = diagonalUnit 1 := by
      rw [hp_eq, hp_d2_one]
      rfl
    have hadd' : diagonalUnit 1 + q = diagonalUnit 1 := by
      simpa [hp_e2] using hadd
    have hadd'' : diagonalUnit 1 + q = diagonalUnit 1 + (0 : Albert) := by
      simpa using hadd'
    exact hq (add_left_cancel hadd'')

theorem diagonalUnit_two_primitive : IsPrimitiveIdempotent (diagonalUnit 2) := by
  refine ⟨diagonalUnit_nonzero 2, diagonalUnit_idempotent 2, ?_⟩
  intro hsplit
  obtain ⟨p, q, hp, hq, hp2, hq2, hpq, hadd⟩ := hsplit
  have hq_repr : q = add (diagonalUnit 2) (sub zero p) := by
    calc
      q = -p + (p + q) := by abel
      _ = -p + diagonalUnit 2 := by rw [hadd]
      _ = diagonalUnit 2 + -p := by abel
      _ = add (diagonalUnit 2) (sub zero p) := rfl
  have horth : jordan p (add (diagonalUnit 2) (sub zero p)) = 0 := by
    rw [← hq_repr]
    exact hpq
  have hd1 := congrArg Albert.d1 horth
  rw [jordan_e3_complement_d1] at hd1
  change -(p.d1 ^ 2 + Octonion.normSq p.z2 + Octonion.normSq p.z3) = 0 at hd1
  have hd2 := congrArg Albert.d2 horth
  rw [jordan_e3_complement_d2] at hd2
  change -(p.d2 ^ 2 + Octonion.normSq p.z3 + Octonion.normSq p.z1) = 0 at hd2
  have hp_d1 : p.d1 = 0 := by
    have hn2 := Octonion.normSq_nonneg p.z2
    have hn3 := Octonion.normSq_nonneg p.z3
    nlinarith [sq_nonneg p.d1]
  have hp_d2 : p.d2 = 0 := by
    have hn1 := Octonion.normSq_nonneg p.z1
    have hn3 := Octonion.normSq_nonneg p.z3
    nlinarith [sq_nonneg p.d2]
  have hp_z1 : p.z1 = Octonion.zero :=
    Octonion.eq_zero_of_normSq_eq_zero p.z1 (by
      have hn1 := Octonion.normSq_nonneg p.z1
      have hn3 := Octonion.normSq_nonneg p.z3
      nlinarith [sq_nonneg p.d2])
  have hp_z2 : p.z2 = Octonion.zero :=
    Octonion.eq_zero_of_normSq_eq_zero p.z2 (by
      have hn2 := Octonion.normSq_nonneg p.z2
      have hn3 := Octonion.normSq_nonneg p.z3
      nlinarith [sq_nonneg p.d1])
  have hp_z3 : p.z3 = Octonion.zero :=
    Octonion.eq_zero_of_normSq_eq_zero p.z3 (by
      have hzero : Octonion.normSq Octonion.zero = 0 := by
        simp [Octonion.normSq, Octonion.zero]
      have h := hd1
      rw [hp_d1, hp_z2, hzero] at h
      norm_num at h
      linarith)
  have hp_d3 : p.d3 * p.d3 = p.d3 := by
    have h := congrArg Albert.d3 hp2
    simp [square, jordan, Octonion.inner, hp_z1, hp_z2, Octonion.zero] at h
    exact h
  have hp_d3_cases : p.d3 = 0 ∨ p.d3 = 1 := by
    have hmul : p.d3 * (p.d3 - 1) = 0 := by nlinarith [hp_d3]
    rcases mul_eq_zero.mp hmul with h | h
    · exact Or.inl h
    · exact Or.inr (by linarith)
  have hp_eq : p = diagonal 0 0 p.d3 := by
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      simp [diagonal, hp_d1, hp_d2, hp_z1, hp_z2, hp_z3, Octonion.zero]
  rcases hp_d3_cases with hp_d3_zero | hp_d3_one
  · apply hp
    rw [hp_eq, hp_d3_zero]
    rfl
  · have hp_e3 : p = diagonalUnit 2 := by
      rw [hp_eq, hp_d3_one]
      rfl
    have hadd' : diagonalUnit 2 + q = diagonalUnit 2 := by
      simpa [hp_e3] using hadd
    have hadd'' : diagonalUnit 2 + q = diagonalUnit 2 + (0 : Albert) := by
      simpa using hadd'
    exact hq (add_left_cancel hadd'')

theorem diagonalUnit_primitive (i : Fin 3) : IsPrimitiveIdempotent (diagonalUnit i) := by
  fin_cases i
  · exact diagonalUnit_zero_primitive
  · exact diagonalUnit_one_primitive
  · exact diagonalUnit_two_primitive

/-- A Jordan frame: a complete orthogonal system of primitive idempotents. -/
structure OrthogonalIdempotentFrame where
  e : Fin 3 → Albert
  idempotent : ∀ i, square (e i) = e i
  nonzero : ∀ i, e i ≠ 0
  primitive : ∀ i, IsPrimitiveIdempotent (e i)
  orthogonal : ∀ i j, i ≠ j → jordan (e i) (e j) = 0
  complete : ∑ i, e i = one

theorem diagonalUnit_orthogonal (i j : Fin 3) (hij : i ≠ j) :
    jordan (diagonalUnit i) (diagonalUnit j) = 0 := by
  fin_cases i <;> fin_cases j <;> simp only [diagonalUnit] at * <;>
    try contradiction
  all_goals
    rw [jordan_diagonal]
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      norm_num [diagonal, zero, Octonion.zero] <;> rfl

theorem diagonalUnit_sum : (∑ i : Fin 3, diagonalUnit i) = one := by
  simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
  change add (diagonalUnit 0)
    (add (diagonalUnit (Fin.succ 0)) (diagonalUnit (Fin.succ (Fin.succ 0)))) = one
  apply Albert.ext <;> (try apply Octonion.ext) <;>
    dsimp [diagonalUnit, diagonal, one, add, Octonion.zero, Octonion.add] <;> norm_num

def standardDiagonalFrame : OrthogonalIdempotentFrame where
  e := diagonalUnit
  idempotent := diagonalUnit_idempotent
  nonzero := diagonalUnit_nonzero
  primitive := diagonalUnit_primitive
  orthogonal := diagonalUnit_orthogonal
  complete := diagonalUnit_sum

theorem diagonal_spectral_decomposition (a b c : ℝ) :
    diagonal a b c =
      (∑ i : Fin 3, diagonalValue (diagonal a b c) i • standardDiagonalFrame.e i) := by
  simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
  change diagonal a b c =
    add (scale a (diagonalUnit 0))
      (add (scale b (diagonalUnit (Fin.succ 0)))
        (scale c (diagonalUnit (Fin.succ (Fin.succ 0)))))
  apply Albert.ext <;> (try apply Octonion.ext) <;>
    dsimp [diagonalValue, standardDiagonalFrame, diagonalUnit, diagonal, scale, add,
      Octonion.zero, Octonion.scale, Octonion.add] <;> ring

theorem diagonal_spectral_frame (a b c : ℝ) :
    ∃ frame : OrthogonalIdempotentFrame,
      (∀ i, IsJordanEigenvalue (diagonal a b c) (diagonalValue (diagonal a b c) i)) ∧
      diagonal a b c =
        (∑ i : Fin 3, diagonalValue (diagonal a b c) i • frame.e i) := by
  refine ⟨standardDiagonalFrame, ?_, ?_⟩
  intro i
  refine ⟨standardDiagonalFrame.e i, standardDiagonalFrame.nonzero i,
    standardDiagonalFrame.idempotent i, ?_⟩
  fin_cases i
  · change jordan (diagonal a b c) (diagonal 1 0 0) = a • diagonal 1 0 0
    convert jordan_diagonal a b c 1 0 0 using 1
    rw [← scale_eq_smul]
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      simp [diagonal, scale, Octonion.zero, Octonion.scale]
  · change jordan (diagonal a b c) (diagonal 0 1 0) = b • diagonal 0 1 0
    convert jordan_diagonal a b c 0 1 0 using 1
    rw [← scale_eq_smul]
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      simp [diagonal, scale, Octonion.zero, Octonion.scale]
  · change jordan (diagonal a b c) (diagonal 0 0 1) = c • diagonal 0 0 1
    convert jordan_diagonal a b c 0 0 1 using 1
    rw [← scale_eq_smul]
    apply Albert.ext <;> (try apply Octonion.ext) <;>
      simp [diagonal, scale, Octonion.zero, Octonion.scale]
  exact diagonal_spectral_decomposition a b c

end CHO.Albert
