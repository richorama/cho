module

public import CHO.DiagonalSpectral

@[expose] public section

noncomputable section

namespace CHO.Albert

theorem idempotent_jordan_eigenvalue {e : Albert} (he : square e = e)
    {r : ℝ} (hr : IsJordanEigenvalue e r) : r = 0 ∨ r = 1 := by
  obtain ⟨p, hp, hp2, hep⟩ := hr
  have ht : 0 < trace p := by
    have h := trace_square_pos hp
    rw [hp2] at h
    exact h
  have heq : r * trace p = (r * r) * trace p := by
    calc
      r * trace p = trace (jordan e p) := by
        rw [hep]
        exact (traceLinear.map_smul r p).symm
      _ = trace (jordan (jordan e e) p) := by
        change trace (jordan e p) = trace (jordan (square e) p)
        rw [he]
      _ = trace (jordan e (jordan e p)) := trace_associative e e p
      _ = (r * r) * trace p := by
        rw [hep, show jordan e (r • p) = r • jordan e p from
          (leftMul e).map_smul r p, hep]
        rw [smul_smul]
        exact traceLinear.map_smul (r * r) p
  have hroot : r * (r - 1) = 0 := by
    have h := (mul_right_cancel₀ (ne_of_gt ht)) heq
    nlinarith
  rcases mul_eq_zero.mp hroot with h | h
  · exact Or.inl h
  · exact Or.inr (by linarith)

theorem idempotent_trace_values {e : Albert} (he : square e = e) :
    trace e = 0 ∨ trace e = 1 ∨ trace e = 2 ∨ trace e = 3 := by
  obtain ⟨a, b, c, h⟩ := characteristic_cubic_factors e
  have ha : a = 0 ∨ a = 1 := idempotent_jordan_eigenvalue he
    ((characteristic_cubic_root_iff e a).mp (by simp [h a]))
  have hb : b = 0 ∨ b = 1 := idempotent_jordan_eigenvalue he
    ((characteristic_cubic_root_iff e b).mp (by simp [h b]))
  have hc : c = 0 ∨ c = 1 := idempotent_jordan_eigenvalue he
    ((characteristic_cubic_root_iff e c).mp (by simp [h c]))
  have hsum : trace e = a + b + c := by
    have h0 := h 0
    have h1 := h 1
    have hm := h (-1)
    simp only [cubic] at h0 h1 hm
    nlinarith only [h0, h1, hm]
  rcases ha with ha | ha <;> rcases hb with hb | hb <;> rcases hc with hc | hc <;>
    norm_num [ha, hb, hc] at hsum ⊢ <;> tauto

theorem idempotent_trace_ge_one {e : Albert} (he : square e = e) (hne : e ≠ 0) :
    1 ≤ trace e := by
  have ht := trace_square_pos hne
  rw [he] at ht
  rcases idempotent_trace_values he with h | h | h | h <;> linarith

theorem primitive_of_idempotent_trace_one {e : Albert}
    (he : square e = e) (ht : trace e = 1) : IsPrimitiveIdempotent e := by
  refine ⟨?_, he, ?_⟩
  · intro h
    rw [h, show trace (0 : Albert) = 0 from traceLinear.map_zero] at ht
    norm_num at ht
  intro hsplit
  obtain ⟨p, q, hp, hq, hp2, hq2, _, hsum⟩ := hsplit
  have hp_trace := idempotent_trace_ge_one hp2 hp
  have hq_trace := idempotent_trace_ge_one hq2 hq
  have htraces := congrArg traceLinear hsum
  simp only [map_add, traceLinear_apply, ht] at htraces
  linarith

theorem characteristic_cubic_coefficients {x : Albert} {a b c : ℝ}
    (h : ∀ t : ℝ,
      cubic (trace x) (quadratic x) (determinant x) t =
        (t - a) * (t - b) * (t - c)) :
    trace x = a + b + c ∧ quadratic x = a * b + b * c + c * a ∧
      determinant x = a * b * c := by
  have h0 := h 0
  have h1 := h 1
  have hm := h (-1)
  simp only [cubic] at h0 h1 hm
  constructor
  · nlinarith only [h0, h1, hm]
  constructor
  · nlinarith only [h0, h1, hm]
  · nlinarith only [h0]

theorem scalar_of_characteristic_cubic_triple_root {x : Albert} {r : ℝ}
    (h : ∀ t : ℝ, cubic (trace x) (quadratic x) (determinant x) t = (t - r) ^ 3) :
    x = r • one := by
  have hf : ∀ t : ℝ, cubic (trace x) (quadratic x) (determinant x) t =
      (t - r) * (t - r) * (t - r) := by
    intro t
    rw [h t]
    ring
  obtain ⟨ht, hq, _⟩ := characteristic_cubic_coefficients hf
  have hts : trace (square x) = 3 * r ^ 2 := by
    have hqtr := quadratic_trace x
    rw [ht, hq] at hqtr
    nlinarith [hqtr]
  have hzero : trace (square (x - r • one)) = 0 := by
    change trace (jordan (x - r • one) (x - r • one)) = 0
    have hjsub (a b c : Albert) : jordan a (b - c) = jordan a b - jordan a c :=
      (leftMul a).map_sub b c
    have hjsmul (a b : Albert) (s : ℝ) : jordan a (s • b) = s • jordan a b :=
      (leftMul a).map_smul s b
    have hsubj (a b c : Albert) : jordan (a - b) c = jordan a c - jordan b c := by
      rw [jordan_comm, hjsub, jordan_comm c a, jordan_comm c b]
    have hsmulj (a b : Albert) (s : ℝ) : jordan (s • a) b = s • jordan a b := by
      rw [jordan_comm, hjsmul, jordan_comm b a]
    simp only [hsubj, hjsub, hsmulj, hjsmul, jordan_one, jordan_comm one x,
      ← square.eq_1]
    have htrsub (a b : Albert) : trace (a - b) = trace a - trace b :=
      traceLinear.map_sub a b
    have htrsmul (a : Albert) (s : ℝ) : trace (s • a) = s * trace a :=
      traceLinear.map_smul s a
    simp only [htrsub, htrsmul, smul_smul]
    have hone : trace one = 3 := by norm_num [trace, one]
    have hsone : square one = one := jordan_one one
    rw [hsone, hone, hts, ht]
    ring
  have hz := eq_zero_of_trace_square_eq_zero _ hzero
  exact sub_eq_zero.mp hz

end CHO.Albert
