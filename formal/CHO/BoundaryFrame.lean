module

public import CHO.DiagonalSpectral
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

private theorem smulj (x y : Albert) (r : ℝ) : jordan (r • x) y = r • jordan x y := by
  rw [jordan_comm, jsmul, jordan_comm y x]

private theorem addj (x y z : Albert) : jordan (x + y) z = jordan x z + jordan y z := by
  rw [jordan_comm _ z, jadd, jordan_comm z x, jordan_comm z y]

private theorem subj (x y z : Albert) : jordan (x - y) z = jordan x z - jordan y z := by
  rw [jordan_comm _ z, jsub, jordan_comm z x, jordan_comm z y]

theorem idempotent_peirce_identity (p q : Albert) (hp : square p = p) :
    (2 : ℝ) • jordan p (jordan p (jordan p q)) -
      (3 : ℝ) • jordan p (jordan p q) + jordan p q = 0 := by
  have hp' : jordan p p = p := hp
  have hqp := jordan_identity q p
  change jordan (jordan q p) (jordan q q) =
    jordan q (jordan p (jordan q q)) at hqp
  rw [jordan_comm q p] at hqp
  have hplus := jordan_identity (p + q) p
  have hminus := jordan_identity (p - q) p
  change jordan (jordan (p + q) p) (jordan (p + q) (p + q)) =
    jordan (p + q) (jordan p (jordan (p + q) (p + q))) at hplus
  change jordan (jordan (p - q) p) (jordan (p - q) (p - q)) =
    jordan (p - q) (jordan p (jordan (p - q) (p - q))) at hminus
  simp only [addj, jadd, subj, jsub, hp', jordan_comm q p] at hplus hminus
  calc
    (2 : ℝ) • jordan p (jordan p (jordan p q)) -
        (3 : ℝ) • jordan p (jordan p q) + jordan p q =
      (-1 / 2 : ℝ) •
        ((jordan (p + jordan p q) (p + jordan p q + (jordan p q + jordan q q)) -
            jordan (p + q) (jordan p (p + jordan p q + (jordan p q + jordan q q)))) -
          (jordan (p - jordan p q) (p - jordan p q - (jordan p q - jordan q q)) -
            jordan (p - q) (jordan p (p - jordan p q - (jordan p q - jordan q q))))) := by
      simp only [addj, jadd, subj, jsub, hp', jordan_comm q p,
        jordan_comm (jordan p q) p, hqp]
      module
    _ = 0 := by
      simp only [addj, jadd, subj, jsub, hp', jordan_comm q p]
      rw [hplus, hminus]
      simp

private theorem trace_leftMul_selfAdjoint (p x y : Albert) :
    trace (jordan (jordan p x) y) = trace (jordan x (jordan p y)) := by
  rw [jordan_comm p x, trace_associative]

private theorem trace_square_sub (x y : Albert) :
    trace (square (x - y)) =
      trace (square x) - 2 * trace (jordan x y) + trace (square y) := by
  change traceLinear (jordan (x - y) (x - y)) = _
  simp only [subj, jsub, map_sub, traceLinear_apply, jordan_comm y x, square]
  ring

theorem idempotent_overlap_nonneg_and_zero (p q : Albert)
    (hp : square p = p) (hq : square q = q) :
    0 ≤ trace (jordan p q) ∧ (trace (jordan p q) = 0 → jordan p q = 0) := by
  let b := jordan p q
  let c := jordan p b
  let d := jordan p c
  have hd : (2 : ℝ) • d = (3 : ℝ) • c - b := by
    have h := idempotent_peirce_identity p q hp
    change (2 : ℝ) • d - (3 : ℝ) • c + b = 0 at h
    calc
      (2 : ℝ) • d = ((2 : ℝ) • d - (3 : ℝ) • c + b) +
          ((3 : ℝ) • c - b) := by module
      _ = (3 : ℝ) • c - b := by rw [h]; simp
  have hab : trace (jordan b b) = trace (jordan q c) := by
    exact trace_leftMul_selfAdjoint p q b
  have hbc : (2 : ℝ) * trace (jordan b c) =
      3 * trace (jordan b b) - trace (jordan q b) := by
    have h := trace_leftMul_selfAdjoint p q c
    change trace (jordan b c) = trace (jordan q d) at h
    have h' := congrArg (fun x => traceLinear ((leftMul q) x)) hd
    simp only [map_smul, map_sub, leftMul_apply, traceLinear_apply, smul_eq_mul] at h'
    linarith
  have hcc : (2 : ℝ) * trace (jordan c c) =
      3 * trace (jordan b c) - trace (jordan b b) := by
    have h := trace_leftMul_selfAdjoint p b c
    change trace (jordan c c) = trace (jordan b d) at h
    have h' := congrArg (fun x => traceLinear ((leftMul b) x)) hd
    simp only [map_smul, map_sub, leftMul_apply, traceLinear_apply, smul_eq_mul] at h'
    linarith
  have hpos1 := trace_square_nonneg ((2 : ℝ) • c - b)
  have hpos2 := trace_square_nonneg ((2 : ℝ) • (b - c))
  have hsqscale (r : ℝ) (x : Albert) :
      trace (square (r • x)) = r ^ 2 * trace (square x) := by
    change traceLinear (jordan (r • x) (r • x)) = _
    simp only [jsmul, smulj, map_smul, traceLinear_apply, smul_eq_mul, square]
    ring
  have hcross : trace (jordan ((2 : ℝ) • c) b) =
      2 * trace (jordan b c) := by
    rw [jordan_comm, jsmul]
    exact traceLinear.map_smul _ _
  rw [trace_square_sub, hsqscale, hcross] at hpos1
  rw [hsqscale, trace_square_sub] at hpos2
  have hqeq : trace (jordan q b) = trace (jordan p q) := by
    change trace (jordan q (jordan p q)) = _
    rw [jordan_comm p q, ← trace_associative, ← square.eq_1 q, hq, jordan_comm]
  simp only [square] at hpos1 hpos2
  rw [hqeq] at hbc
  constructor
  · nlinarith
  · intro hzero
    have hv : trace (square ((2 : ℝ) • c - b)) = 0 := by
      rw [trace_square_sub, hsqscale, hcross]
      simp only [square]
      nlinarith
    have hw : trace (square ((2 : ℝ) • (b - c))) = 0 := by
      rw [hsqscale, trace_square_sub]
      simp only [square]
      nlinarith
    have hvzero := eq_zero_of_trace_square_eq_zero _ hv
    have hwzero := eq_zero_of_trace_square_eq_zero _ hw
    change b = 0
    calc
      b = ((2 : ℝ) • c - b) + ((2 : ℝ) • (b - c)) := by module
      _ = 0 := by rw [hvzero, hwzero]; simp

theorem idempotent_overlap_eq_one_iff {p q : Albert}
    (hp : square p = p) (hq : square q = q)
    (htp : trace p = 1) (htq : trace q = 1) :
    trace (jordan p q) = 1 ↔ p = q := by
  constructor
  · intro hoverlap
    have hzero : trace (square (p - q)) = 0 := by
      rw [trace_square_sub, hp, hq, htp, htq, hoverlap]
      ring
    exact sub_eq_zero.mp (eq_zero_of_trace_square_eq_zero _ hzero)
  · intro hpq
    subst q
    change trace (square p) = 1
    rw [hp, htp]

theorem idempotent_overlap_zero_iff (p q : Albert)
    (hp : square p = p) (hq : square q = q) :
    trace (jordan p q) = 0 ↔ jordan p q = 0 := by
  constructor
  · exact (idempotent_overlap_nonneg_and_zero p q hp hq).2
  · intro h
    rw [h]
    exact traceLinear.map_zero

theorem idempotent_overlap_bounds (p q : Albert)
    (hp : square p = p) (hq : square q = q) (htq : trace q = 1) :
    0 ≤ trace (jordan p q) ∧ trace (jordan p q) ≤ 1 := by
  have hcomp : square (one - p) = one - p := by
    have hp' : jordan p p = p := hp
    change jordan (one - p) (one - p) = one - p
    simp only [subj, jsub, jordan_comm one, jordan_one, hp']
    module
  have hcomplap : trace (jordan (one - p) q) = 1 - trace (jordan p q) := by
    change traceLinear (jordan (one - p) q) = _
    simp only [subj, jordan_comm one, jordan_one, map_sub, traceLinear_apply, htq]
  have hnonneg := (idempotent_overlap_nonneg_and_zero (one - p) q hcomp hq).1
  rw [hcomplap] at hnonneg
  exact ⟨(idempotent_overlap_nonneg_and_zero p q hp hq).1, by linarith⟩

theorem traceOne_overlap_has_global_minimum :
    ∃ p q : Albert, square p = p ∧ square q = q ∧
      trace p = 1 ∧ trace q = 1 ∧ jordan p q = 0 ∧
      ∀ x y : Albert, square x = x → square y = y →
        trace x = 1 → trace y = 1 →
          trace (jordan p q) ≤ trace (jordan x y) := by
  refine ⟨diagonalUnit 0, diagonalUnit 1, diagonalUnit_idempotent 0,
    diagonalUnit_idempotent 1, ?_, ?_, diagonalUnit_orthogonal 0 1 (by decide), ?_⟩
  · norm_num [trace, diagonalUnit, diagonal]
  · norm_num [trace, diagonalUnit, diagonal]
  · intro x y hx hy htx hty
    have hnonneg := (idempotent_overlap_bounds x y hx hy hty).1
    calc
      trace (jordan (diagonalUnit 0) (diagonalUnit 1)) = 0 := by
        rw [diagonalUnit_orthogonal 0 1 (by decide)]
        exact traceLinear.map_zero
      _ ≤ trace (jordan x y) := hnonneg

theorem traceOne_overlap_has_global_maximum :
    ∃ p : Albert, square p = p ∧ trace p = 1 ∧
      ∀ x y : Albert, square x = x → square y = y →
        trace x = 1 → trace y = 1 →
          trace (jordan x y) ≤ trace (jordan p p) := by
  refine ⟨diagonalUnit 0, diagonalUnit_idempotent 0, ?_, ?_⟩
  · norm_num [trace, diagonalUnit, diagonal]
  · intro x y hx hy htx hty
    have hmax := idempotent_overlap_eq_one_iff
      (diagonalUnit_idempotent 0) (diagonalUnit_idempotent 0)
      (by norm_num [trace, diagonalUnit, diagonal]) (by norm_num [trace, diagonalUnit, diagonal])
    rw [hmax.2 rfl]
    exact (idempotent_overlap_bounds x y hx hy hty).2

theorem orthogonal_idempotents_complete {p q : Albert}
    (hp : square p = p) (hq : square q = q)
    (htp : trace p = 1) (htq : trace q = 1)
    (hpq : jordan p q = 0) :
    IsPrimitiveIdempotent (one - p - q) ∧
      jordan p (one - p - q) = 0 ∧ jordan q (one - p - q) = 0 ∧
      p + q + (one - p - q) = one := by
  have hqp : jordan q p = 0 := by rw [jordan_comm, hpq]
  have hpR : jordan p (one - p - q) = 0 := by
    simp only [jsub, jordan_one, ← square.eq_1, hp, hpq]
    abel
  have hqR : jordan q (one - p - q) = 0 := by
    simp only [jsub, jordan_one, ← square.eq_1, hq, hqp]
    abel
  have hR : square (one - p - q) = one - p - q := by
    change jordan (one - p - q) (one - p - q) = one - p - q
    simp only [subj, jordan_comm one, jordan_one, hpR, hqR, sub_zero]
  have htR : trace (one - p - q) = 1 := by
    have htone : trace one = 3 := by norm_num [trace, one]
    change traceLinear (one - p - q) = 1
    rw [map_sub, map_sub, traceLinear_apply, traceLinear_apply, traceLinear_apply,
      htone, htp, htq]
    norm_num
  refine ⟨primitive_of_idempotent_trace_one hR htR, hpR, hqR, ?_⟩
  abel

theorem zero_overlap_idempotents_complete {p q : Albert}
    (hp : square p = p) (hq : square q = q)
    (htp : trace p = 1) (htq : trace q = 1)
    (hzero : trace (jordan p q) = 0) :
    IsPrimitiveIdempotent (one - p - q) ∧
      jordan p (one - p - q) = 0 ∧ jordan q (one - p - q) = 0 ∧
      p + q + (one - p - q) = one :=
  orthogonal_idempotents_complete hp hq htp htq ((idempotent_overlap_zero_iff p q hp hq).1 hzero)

theorem orthogonal_completion_unique (p q r : Albert)
    (h : p + q + r = one) : r = one - p - q := by
  calc
    r = (p + q + r) - p - q := by abel
    _ = one - p - q := by rw [h]

end CHO.Albert
