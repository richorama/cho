module

public import CHO.Idempotent

@[expose] public section

noncomputable section

namespace CHO.Albert

private theorem jadd (x y z : Albert) : jordan x (y + z) = jordan x y + jordan x z :=
  (leftMul x).map_add y z

private theorem jsub (x y z : Albert) : jordan x (y - z) = jordan x y - jordan x z :=
  (leftMul x).map_sub y z

private theorem jsmul (x y : Albert) (r : ℝ) : jordan x (r • y) = r • jordan x y :=
  (leftMul x).map_smul r y

private theorem addj (x y z : Albert) : jordan (x + y) z = jordan x z + jordan y z := by
  rw [jordan_comm _ z, jadd, jordan_comm z x, jordan_comm z y]

private theorem subj (x y z : Albert) : jordan (x - y) z = jordan x z - jordan y z := by
  rw [jordan_comm _ z, jsub, jordan_comm z x, jordan_comm z y]

private theorem smulj (x y : Albert) (r : ℝ) : jordan (r • x) y = r • jordan x y := by
  rw [jordan_comm _ y, jsmul, jordan_comm y x]

private theorem onej (x : Albert) : jordan one x = x := by rw [jordan_comm, jordan_one]

private theorem trsmul (x : Albert) (r : ℝ) : trace (r • x) = r * trace x :=
  traceLinear.map_smul r x

private theorem tradd (x y : Albert) : trace (x + y) = trace x + trace y :=
  traceLinear.map_add x y

private theorem trsub (x y : Albert) : trace (x - y) = trace x - trace y :=
  traceLinear.map_sub x y

private def spectralNumerator (x : Albert) (b c : ℝ) : Albert :=
  square x - (b + c) • x + (b * c) • one

private theorem numerator_eigen (x : Albert) (a b c : ℝ)
    (ht : trace x = a + b + c)
    (hq : quadratic x = a * b + b * c + c * a)
    (hd : determinant x = a * b * c) :
    jordan x (spectralNumerator x b c) = a • spectralNumerator x b c := by
  have hch := cayley_hamilton x
  simp only [sub_eq_sub, add_eq_add, scale_eq_smul] at hch
  change cube x - trace x • square x + quadratic x • x - determinant x • one = 0 at hch
  have hcube : cube x =
      trace x • square x - quadratic x • x + determinant x • one := by
    calc
      cube x = (cube x - trace x • square x + quadratic x • x - determinant x • one) +
          (trace x • square x - quadratic x • x + determinant x • one) := by module
      _ = _ := by rw [hch, zero_add]
  calc
    jordan x (spectralNumerator x b c) =
        cube x - (b + c) • square x + (b * c) • x := by
      simp only [spectralNumerator, jadd, jsub, jsmul, jordan_one,
        ← square.eq_1, ← cube.eq_1]
    _ = a • spectralNumerator x b c := by
      rw [hcube, ht, hq, hd]
      dsimp [spectralNumerator]
      module

private theorem numerator_square_action (x : Albert) (b c : ℝ) :
    jordan (square x) (spectralNumerator x b c) =
      jordan x (jordan x (spectralNumerator x b c)) := by
  simp only [spectralNumerator, jadd, jsub, jsmul, jordan_one,
    ← square.eq_1, ← cube.eq_1, jordan_comm (square x) x,
    show square (square x) = jordan x (cube x) from fourth_power_associative x]

private theorem numerator_mul_eigen (x y : Albert) (b c r : ℝ)
    (hy : jordan x y = r • y)
    (hy2 : jordan (square x) y = (r * r) • y) :
    jordan (spectralNumerator x b c) y = ((r - b) * (r - c)) • y := by
  rw [spectralNumerator, addj, subj, smulj, smulj, onej, hy, hy2]
  module

private theorem numerator_square (x : Albert) (a b c : ℝ)
    (ht : trace x = a + b + c)
    (hq : quadratic x = a * b + b * c + c * a)
    (hd : determinant x = a * b * c) :
    square (spectralNumerator x b c) =
      ((a - b) * (a - c)) • spectralNumerator x b c := by
  have he := numerator_eigen x a b c ht hq hd
  have he2 : jordan (square x) (spectralNumerator x b c) =
      (a * a) • spectralNumerator x b c := by
    rw [numerator_square_action, he, jsmul, he, smul_smul]
  exact numerator_mul_eigen x _ b c a he he2

private theorem repeated_root_numerator_zero (x : Albert) (a b : ℝ)
    (hf : ∀ t : ℝ,
      cubic (trace x) (quadratic x) (determinant x) t =
        (t - a) * (t - a) * (t - b)) :
    spectralNumerator x a b = 0 := by
  obtain ⟨ht, hq, hd⟩ := characteristic_cubic_coefficients hf
  have hs := numerator_square x a a b ht hq hd
  rw [sub_self, zero_mul, zero_smul] at hs
  apply eq_zero_of_trace_square_eq_zero
  rw [hs]
  exact traceLinear.map_zero

theorem distinct_roots_of_diagonalMinor (x : Albert) (a b c : ℝ)
    (hminor : diagonalMinor x ≠ 0)
    (hf : ∀ t : ℝ,
      cubic (trace x) (quadratic x) (determinant x) t =
        (t - a) * (t - b) * (t - c)) :
    a ≠ b ∧ a ≠ c ∧ b ≠ c := by
  have hnot (u v : ℝ) : spectralNumerator x u v ≠ 0 := by
    intro h
    have hrel : (u * v) • one + (-(u + v)) • x + (1 : ℝ) • square x = 0 := by
      calc
        _ = spectralNumerator x u v := by
          dsimp [spectralNumerator]
          module
        _ = 0 := h
    have h1 := (quadratic_relation_trivial_of_diagonalMinor x hminor _ _ _ hrel).2.2
    norm_num at h1
  constructor
  · intro hab
    subst b
    exact hnot a c (repeated_root_numerator_zero x a c hf)
  constructor
  · intro hac
    subst c
    have hf' : ∀ t : ℝ,
        cubic (trace x) (quadratic x) (determinant x) t =
          (t - a) * (t - a) * (t - b) := by
      intro t
      rw [hf t]
      ring
    exact hnot a b (repeated_root_numerator_zero x a b hf')
  · intro hbc
    subst c
    have hf' : ∀ t : ℝ,
        cubic (trace x) (quadratic x) (determinant x) t =
          (t - b) * (t - b) * (t - a) := by
      intro t
      rw [hf t]
      ring
    exact hnot b a (repeated_root_numerator_zero x b a hf')

private def spectralProjector (x : Albert) (a b c : ℝ) : Albert :=
  ((a - b) * (a - c))⁻¹ • spectralNumerator x b c

private theorem projector_eigen (x : Albert) (a b c : ℝ)
    (ht : trace x = a + b + c)
    (hq : quadratic x = a * b + b * c + c * a)
    (hd : determinant x = a * b * c) :
    jordan x (spectralProjector x a b c) = a • spectralProjector x a b c := by
  rw [spectralProjector, jsmul, numerator_eigen x a b c ht hq hd]
  module

private theorem projector_square_action (x : Albert) (a b c : ℝ)
    (ht : trace x = a + b + c)
    (hq : quadratic x = a * b + b * c + c * a)
    (hd : determinant x = a * b * c) :
    jordan (square x) (spectralProjector x a b c) =
      (a * a) • spectralProjector x a b c := by
  rw [spectralProjector, jsmul, numerator_square_action,
    numerator_eigen x a b c ht hq hd, jsmul,
    numerator_eigen x a b c ht hq hd]
  module

private theorem numerator_trace (x : Albert) (a b c : ℝ)
    (ht : trace x = a + b + c)
    (hq : quadratic x = a * b + b * c + c * a) :
    trace (spectralNumerator x b c) = (a - b) * (a - c) := by
  have hsq := quadratic_trace x
  rw [ht, hq] at hsq
  rw [spectralNumerator, tradd, trsub, trsmul, trsmul]
  have hone : trace one = 3 := by norm_num [trace, one]
  rw [hone, ht]
  nlinarith [hsq]

private theorem projector_trace (x : Albert) (a b c : ℝ)
    (ht : trace x = a + b + c)
    (hq : quadratic x = a * b + b * c + c * a)
    (hab : a ≠ b) (hac : a ≠ c) :
    trace (spectralProjector x a b c) = 1 := by
  rw [spectralProjector, trsmul, numerator_trace x a b c ht hq]
  exact inv_mul_cancel₀ (mul_ne_zero (sub_ne_zero.mpr hab) (sub_ne_zero.mpr hac))

private theorem projector_idempotent (x : Albert) (a b c : ℝ)
    (ht : trace x = a + b + c)
    (hq : quadratic x = a * b + b * c + c * a)
    (hd : determinant x = a * b * c)
    (hab : a ≠ b) (hac : a ≠ c) :
    square (spectralProjector x a b c) = spectralProjector x a b c := by
  have hden : (a - b) * (a - c) ≠ 0 :=
    mul_ne_zero (sub_ne_zero.mpr hab) (sub_ne_zero.mpr hac)
  change jordan (spectralProjector x a b c) (spectralProjector x a b c) = _
  nth_rw 1 [spectralProjector]
  rw [smulj, numerator_mul_eigen x _ b c a
    (projector_eigen x a b c ht hq hd) (projector_square_action x a b c ht hq hd),
    smul_smul, inv_mul_cancel₀ hden, one_smul]

private theorem projector_orthogonal (x : Albert) (a b c : ℝ)
    (ht : trace x = b + a + c)
    (hq : quadratic x = b * a + a * c + c * b)
    (hd : determinant x = b * a * c) :
    jordan (spectralProjector x a b c) (spectralProjector x b a c) = 0 := by
  rw [spectralProjector, smulj, numerator_mul_eigen x _ b c b
    (projector_eigen x b a c ht hq hd) (projector_square_action x b a c ht hq hd),
    sub_self, zero_mul, zero_smul, smul_zero]

private theorem projector_swap (x : Albert) (a b c : ℝ) :
    spectralProjector x a b c = spectralProjector x a c b := by
  simp only [spectralProjector, spectralNumerator, add_comm b c, mul_comm b c,
    mul_comm (a - b) (a - c)]

private theorem orthogonal_three_complete (p q r : Albert)
    (hp : square p = p) (hq : square q = q) (hr : square r = r)
    (hpq : jordan p q = 0) (hpr : jordan p r = 0) (hqr : jordan q r = 0)
    (htp : trace p = 1) (htq : trace q = 1) (htr : trace r = 1) :
    p + q + r = one := by
  let s := p + q + r
  have hsum : square s = s := by
    change jordan (p + q + r) (p + q + r) = p + q + r
    simp only [addj, jadd]
    simp only [jordan_comm q p, jordan_comm r p, jordan_comm r q,
      ← square.eq_1, hp, hq, hr, hpq, hpr, hqr, zero_add, add_zero]
  have hs : square (one - s) = one - s := by
    change jordan (one - s) (one - s) = one - s
    simp only [subj, jsub, jordan_one, onej]
    rw [← square.eq_1 s, hsum]
    module
  have htrace : trace (one - s) = 0 := by
    rw [trsub]
    have hone : trace one = 3 := by norm_num [trace, one]
    change trace one - trace (p + q + r) = 0
    rw [hone, tradd, tradd, htp, htq, htr]
    norm_num
  have hz : one - s = 0 := eq_zero_of_trace_square_eq_zero _ (by rw [hs, htrace])
  exact (sub_eq_zero.mp hz).symm

/-- Distinct characteristic roots give a simultaneous primitive Jordan frame. -/
theorem distinct_root_spectral_frame (x : Albert) (a b c : ℝ)
    (hfactor : ∀ t : ℝ,
      cubic (trace x) (quadratic x) (determinant x) t =
        (t - a) * (t - b) * (t - c))
    (hab : a ≠ b) (hac : a ≠ c) (hbc : b ≠ c) :
    ∃ frame : OrthogonalIdempotentFrame,
      (∀ i, trace (frame.e i) = 1) ∧
      (∀ i, jordan x (frame.e i) = ![a, b, c] i • frame.e i) ∧
      x = ∑ i : Fin 3, ![a, b, c] i • frame.e i := by
  obtain ⟨ht, hq, hd⟩ := characteristic_cubic_coefficients hfactor
  have htb : trace x = b + a + c := by rw [ht]; ring
  have hqb : quadratic x = b * a + a * c + c * b := by rw [hq]; ring
  have hdb : determinant x = b * a * c := by rw [hd]; ring
  have htc : trace x = c + a + b := by rw [ht]; ring
  have hqc : quadratic x = c * a + a * b + b * c := by rw [hq]; ring
  have hdc : determinant x = c * a * b := by rw [hd]; ring
  let p := spectralProjector x a b c
  let q := spectralProjector x b a c
  let r := spectralProjector x c a b
  have hpt : trace p = 1 := projector_trace x a b c ht hq hab hac
  have hqt : trace q = 1 := projector_trace x b a c htb hqb hab.symm hbc
  have hrt : trace r = 1 := projector_trace x c a b htc hqc hac.symm hbc.symm
  have hp0 : p ≠ 0 := by
    intro h
    rw [h] at hpt
    have ht0 : trace (0 : Albert) = 0 := traceLinear.map_zero
    rw [ht0] at hpt
    norm_num at hpt
  have hq0 : q ≠ 0 := by
    intro h
    rw [h] at hqt
    have ht0 : trace (0 : Albert) = 0 := traceLinear.map_zero
    rw [ht0] at hqt
    norm_num at hqt
  have hr0 : r ≠ 0 := by
    intro h
    rw [h] at hrt
    have ht0 : trace (0 : Albert) = 0 := traceLinear.map_zero
    rw [ht0] at hrt
    norm_num at hrt
  have hp : square p = p := projector_idempotent x a b c ht hq hd hab hac
  have hq' : square q = q := projector_idempotent x b a c htb hqb hdb hab.symm hbc
  have hr : square r = r := projector_idempotent x c a b htc hqc hdc hac.symm hbc.symm
  have hpq : jordan p q = 0 := projector_orthogonal x a b c htb hqb hdb
  have hpr : jordan p r = 0 := by
    change jordan (spectralProjector x a b c) (spectralProjector x c a b) = 0
    rw [projector_swap x a b c]
    exact projector_orthogonal x a c b htc hqc hdc
  have hqr : jordan q r = 0 := by
    change jordan (spectralProjector x b a c) (spectralProjector x c a b) = 0
    rw [projector_swap x b a c, projector_swap x c a b]
    have ht' : trace x = c + b + a := by rw [ht]; ring
    have hq' : quadratic x = c * b + b * a + a * c := by rw [hq]; ring
    have hd' : determinant x = c * b * a := by rw [hd]; ring
    exact projector_orthogonal x b c a ht' hq' hd'
  have hsum : p + q + r = one :=
    orthogonal_three_complete p q r hp hq' hr hpq hpr hqr hpt hqt hrt
  have hpe : jordan x p = a • p := projector_eigen x a b c ht hq hd
  have hqe : jordan x q = b • q := projector_eigen x b a c htb hqb hdb
  have hre : jordan x r = c • r := projector_eigen x c a b htc hqc hdc
  let frame : OrthogonalIdempotentFrame := {
    e := ![p, q, r]
    idempotent := by
      intro i
      fin_cases i <;> first | simpa using hp | simpa using hq' | simpa using hr
    nonzero := by
      intro i
      fin_cases i <;> first | simpa using hp0 | simpa using hq0 | simpa using hr0
    primitive := by
      intro i
      fin_cases i <;> first
        | simpa using primitive_of_idempotent_trace_one hp hpt
        | simpa using primitive_of_idempotent_trace_one hq' hqt
        | simpa using primitive_of_idempotent_trace_one hr hrt
    orthogonal := by
      intro i j hij
      fin_cases i <;> fin_cases j <;> try contradiction
      all_goals first
        | simpa using hpq
        | simpa using hpr
        | simpa using hqr
        | simpa [jordan_comm] using hpq
        | simpa [jordan_comm] using hpr
        | simpa [jordan_comm] using hqr
    complete := by
      simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero, Matrix.cons_val_zero]
      simpa [add_assoc] using hsum
  }
  refine ⟨frame, ?_, ?_, ?_⟩
  · intro i
    fin_cases i <;> first | simpa [frame] using hpt | simpa [frame] using hqt |
      simpa [frame] using hrt
  · intro i
    fin_cases i <;> first | simpa [frame] using hpe | simpa [frame] using hqe |
      simpa [frame] using hre
  · have hdecomp : x = a • p + b • q + c • r := by
      calc
        x = jordan x (p + q + r) := by rw [hsum, jordan_one]
        _ = _ := by rw [jadd, jadd, hpe, hqe, hre]
    simp only [frame, Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero, Matrix.cons_val_zero]
    simpa [add_assoc] using hdecomp

end CHO.Albert
