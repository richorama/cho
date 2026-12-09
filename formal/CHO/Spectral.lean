module

public import CHO.TraceGram
public import Mathlib.Algebra.Polynomial.Splits
public import Mathlib.Topology.Order.IntermediateValue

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

private theorem jzero (x : Albert) : jordan x 0 = 0 := (leftMul x).map_zero

private theorem zeroj (x : Albert) : jordan 0 x = 0 := by rw [jordan_comm, jzero]

private theorem onej (x : Albert) : jordan one x = x := by rw [jordan_comm, jordan_one]

private theorem tradd (x y : Albert) : trace (x + y) = trace x + trace y :=
  traceLinear.map_add x y

private theorem trsub (x y : Albert) : trace (x - y) = trace x - trace y :=
  traceLinear.map_sub x y

private theorem trsmul (x : Albert) (r : ℝ) : trace (r • x) = r * trace x :=
  traceLinear.map_smul r x

private theorem trzero : trace (0 : Albert) = 0 := traceLinear.map_zero

private theorem trone : trace one = 3 := by norm_num [trace, one]

private theorem adjoint_formula (x : Albert) :
    adjoint x = square x - trace x • x + quadratic x • one := by
  simpa only [add_eq_add, sub_eq_sub, scale_eq_smul] using adjoint_eq x

private theorem shifted_determinant (x : Albert) (r : ℝ) :
    determinant (x - r • one) = -cubic (trace x) (quadratic x) (determinant x) r := by
  rw [← sub_eq_sub, ← scale_eq_smul]
  unfold cubic
  dsimp [determinant, trace, quadratic, sub, scale, one, Octonion.scale,
    Octonion.add, Octonion.neg, Octonion.zero, Octonion.normSq]
  ring_nf

private theorem shifted_trace (x : Albert) (r : ℝ) :
    trace (x - r • one) = trace x - 3 * r := by
  rw [trsub, trsmul, trone, mul_comm r]

private theorem shifted_quadratic (x : Albert) (r : ℝ) :
    quadratic (x - r • one) = quadratic x - 2 * r * trace x + 3 * r ^ 2 := by
  rw [← sub_eq_sub, ← scale_eq_smul]
  dsimp [quadratic, trace, sub, scale, one, Octonion.scale, Octonion.add,
    Octonion.neg, Octonion.zero, Octonion.normSq]
  ring

private theorem jordan_adjoint_zero {x : Albert} (hx : determinant x = 0) :
    jordan x (adjoint x) = 0 := by
  rw [jordan_adjoint, scale_eq_smul, hx, zero_smul]

private theorem singular_discriminant {x : Albert} (hx : determinant x = 0) :
    0 ≤ trace x ^ 2 - 4 * quadratic x := by
  by_cases hz : x = 0
  · rw [hz]
    change 0 ≤ trace zero ^ 2 - 4 * quadratic zero
    norm_num [trace, quadratic, zero, Octonion.normSq, Octonion.zero]
  have hc : cube x = trace x • square x - quadratic x • x := by
    have h := jordan_adjoint_zero hx
    rw [adjoint_formula, jadd, jsub, jsmul, jsmul, jordan_one] at h
    change cube x - trace x • square x + quadratic x • x = 0 at h
    calc
      cube x = (cube x - trace x • square x + quadratic x • x) +
          (trace x • square x - quadratic x • x) := by module
      _ = _ := by rw [h, zero_add]
  have h4 : trace (jordan (square x) (square x)) =
      trace x * trace (cube x) - quadratic x * trace (square x) := by
    rw [fourth_power_associative]
    nth_rw 1 [hc]
    rw [jsub, jsmul, jsmul, trsub, trsmul, trsmul]
    rfl
  have h3 : trace (cube x) =
      trace x * trace (square x) - quadratic x * trace x := by rw [hc, trsub, trsmul, trsmul]
  have h := trace_square_nonneg (square x - (trace x / 2) • x)
  change 0 ≤ trace (jordan (square x - (trace x / 2) • x)
    (square x - (trace x / 2) • x)) at h
  simp only [subj, jsub, smulj, jsmul, trsub, trsmul, jordan_comm (square x) x,
    ← cube.eq_1 x, ← square.eq_1 x] at h
  rw [h4, h3] at h
  have hp := trace_square_pos hz
  by_contra! hn
  have hm := mul_neg_of_neg_of_pos hn hp
  linarith only [show (trace x ^ 2 - 4 * quadratic x) * trace (square x) < 0 from hm,
    show 0 ≤ (trace x ^ 2 - 4 * quadratic x) * trace (square x) by
      linear_combination 4 * h]

private theorem cubic_pos_at_bound (a b c : ℝ) :
    0 < cubic a b c (1 + |a| + |b| + |c|) := by
  let m := 1 + |a| + |b| + |c|
  have hm : 1 ≤ m := by
    dsimp [m]
    linarith [abs_nonneg a, abs_nonneg b, abs_nonneg c]
  have hm2 : 1 ≤ m ^ 2 := by nlinarith
  have hm3 : m ≤ m ^ 2 := by nlinarith
  have ha : 1 + |b| + |c| ≤ m - a := by
    dsimp [m]
    linarith [le_abs_self a]
  have h1 := mul_le_mul_of_nonneg_right ha (sq_nonneg m)
  have h2 := mul_le_mul_of_nonneg_left hm3 (abs_nonneg b)
  have h3 := mul_le_mul_of_nonneg_left hm2 (abs_nonneg c)
  have h4 := mul_le_mul_of_nonneg_right (neg_abs_le b) (show 0 ≤ m by linarith)
  change 0 < cubic a b c m
  unfold cubic
  nlinarith [le_abs_self c]

private theorem cubic_exists_real_root (a b c : ℝ) : ∃ r, cubic a b c r = 0 := by
  let m := 1 + |a| + |b| + |c|
  have hm : 0 ≤ m := by dsimp [m]; positivity
  have hp : 0 < cubic a b c m := cubic_pos_at_bound a b c
  have hn : cubic a b c (-m) < 0 := by
    have h : 0 < cubic (-a) b (-c) m := by
      simpa only [abs_neg] using cubic_pos_at_bound (-a) b (-c)
    unfold cubic at h ⊢
    nlinarith
  have hc : Continuous (cubic a b c : ℝ → ℝ) := by
    unfold cubic
    fun_prop
  have hab : -m ≤ m := by linarith
  obtain ⟨r, _, hr⟩ := intermediate_value_Icc hab hc.continuousOn ⟨hn.le, hp.le⟩
  exact ⟨r, hr⟩

theorem characteristic_cubic_factors (x : Albert) :
    ∃ a b c : ℝ, ∀ t : ℝ,
      cubic (trace x) (quadratic x) (determinant x) t = (t - a) * (t - b) * (t - c) := by
  obtain ⟨r, hr⟩ := cubic_exists_real_root (trace x) (quadratic x) (determinant x)
  let y := x - r • one
  have hy : determinant y = 0 := by rw [show y = x - r • one by rfl, shifted_determinant, hr, neg_zero]
  have hdisc := singular_discriminant hy
  let d := Real.sqrt (trace y ^ 2 - 4 * quadratic y)
  have hd : d ^ 2 = trace y ^ 2 - 4 * quadratic y := Real.sq_sqrt hdisc
  have ht : trace y = trace x - 3 * r := shifted_trace x r
  have hq : quadratic y = quadratic x - 2 * r * trace x + 3 * r ^ 2 := shifted_quadratic x r
  refine ⟨r, r + (trace y + d) / 2, r + (trace y - d) / 2, fun t => ?_⟩
  unfold cubic at hr ⊢
  calc
    _ = (t - r) * ((t - r) ^ 2 - trace y * (t - r) + quadratic y) := by
      rw [ht, hq]
      linear_combination hr
    _ = _ := by linear_combination (t - r) / 4 * hd

private theorem adjoint_square_singular {y : Albert} (h : determinant y = 0) :
    square (adjoint y) = quadratic y • adjoint y := by
  have ha := jordan_adjoint_zero h
  have hs : jordan (square y) (adjoint y) = 0 := by
    calc
      _ = jordan y (jordan y (adjoint y)) := by
        simp only [adjoint_formula, jadd, jsub, jsmul, jordan_one,
          fourth_power_associative, ← square.eq_1 y, jordan_comm (square y) y, ← cube.eq_1 y]
      _ = 0 := by rw [ha, jzero]
  change jordan (adjoint y) (adjoint y) = _
  nth_rw 1 [adjoint_formula]
  rw [addj, subj, smulj, smulj, hs, ha, onej, smul_zero, sub_zero, zero_add]

private theorem one_ne_zero : one ≠ (0 : Albert) := by
  intro h
  have ht := congrArg trace h
  rw [trone, trzero] at ht
  norm_num at ht

private theorem singular_annihilates_idempotent {y : Albert} (h : determinant y = 0) :
    ∃ e : Albert, e ≠ 0 ∧ square e = e ∧ jordan y e = 0 := by
  by_cases ha : adjoint y = 0
  · have hq : quadratic y = 0 := by
      have ht := congrArg trace ha
      rw [adjoint_formula, tradd, trsub, trsmul, trsmul, trone, trzero] at ht
      linarith only [ht, quadratic_trace y]
    have hs : square y = trace y • y := by
      rw [adjoint_formula, hq, zero_smul, add_zero, sub_eq_zero] at ha
      exact ha
    by_cases ht : trace y = 0
    · have hy : y = 0 := by
        apply eq_zero_of_trace_square_eq_zero
        rw [hs, ht, zero_smul, trzero]
      exact ⟨one, one_ne_zero, jordan_one one, by rw [hy, zeroj]⟩
    let e := one - (trace y)⁻¹ • y
    have he : trace e = 2 := by
      dsimp [e]
      rw [trsub, trone, trsmul, inv_mul_cancel₀ ht]
      norm_num
    have ha' : jordan y e = 0 := by
      dsimp [e]
      rw [jsub, jordan_one, jsmul, ← square.eq_1, hs, smul_smul, inv_mul_cancel₀ ht,
        one_smul, sub_self]
    refine ⟨e, ?_, ?_, ha'⟩
    · intro hz
      rw [hz, trzero] at he
      norm_num at he
    · change jordan e e = e
      have hey : jordan e y = 0 := by rwa [jordan_comm]
      change jordan e (one - (trace y)⁻¹ • y) = e
      rw [jsub, jordan_one, jsmul, hey, smul_zero, sub_zero]
  · have hs := adjoint_square_singular h
    have hq : quadratic y ≠ 0 := by
      intro hz
      apply ha
      apply eq_zero_of_trace_square_eq_zero
      rw [hs, hz, zero_smul, trzero]
    refine ⟨(quadratic y)⁻¹ • adjoint y, ?_, ?_, ?_⟩
    · exact smul_ne_zero (inv_ne_zero hq) ha
    · change jordan ((quadratic y)⁻¹ • adjoint y) ((quadratic y)⁻¹ • adjoint y) = _
      rw [smulj, jsmul, ← square.eq_1, hs, smul_smul (quadratic y)⁻¹ (quadratic y),
        inv_mul_cancel₀ hq, one_smul]
    · rw [jsmul, jordan_adjoint_zero h, smul_zero]

/-- Jordan eigenvalues are certified by nonzero idempotents, not arbitrary
eigenvectors of the full left-multiplication operator. -/
def IsJordanEigenvalue (x : Albert) (r : ℝ) : Prop :=
  ∃ e : Albert, e ≠ 0 ∧ square e = e ∧ jordan x e = r • e

theorem characteristic_cubic_root_iff (x : Albert) (r : ℝ) :
    cubic (trace x) (quadratic x) (determinant x) r = 0 ↔ IsJordanEigenvalue x r := by
  constructor
  · intro h
    have hy : determinant (x - r • one) = 0 := by rw [shifted_determinant, h, neg_zero]
    obtain ⟨e, he, hei, ha⟩ := singular_annihilates_idempotent hy
    rw [subj, smulj, onej, sub_eq_zero] at ha
    exact ⟨e, he, hei, ha⟩
  · rintro ⟨e, he, hei, h⟩
    let y := x - r • one
    have ha : jordan e y = 0 := by
      rw [jordan_comm e, show y = x - r • one by rfl, subj, smulj, onej, h, sub_self]
    have ht : trace e ≠ 0 := by
      have hp := trace_square_pos he
      rw [hei] at hp
      exact ne_of_gt hp
    have hd : determinant y * trace e = 0 := by
      calc
        _ = trace (jordan e (jordan y (adjoint y))) := by
          rw [jordan_adjoint, scale_eq_smul, jsmul, jordan_one, trsmul]
        _ = 0 := by rw [← trace_associative, ha, zeroj, trzero]
    have hz := (mul_eq_zero.mp hd).resolve_right ht
    rw [show y = x - r • one by rfl, shifted_determinant, neg_eq_zero] at hz
    exact hz

theorem characteristicPolynomial_eval (x : Albert) (r : ℝ) :
    (characteristicPolynomial x).eval r =
      cubic (trace x) (quadratic x) (determinant x) r := by
  simp [characteristicPolynomial, cubic]

theorem characteristicPolynomial_root_iff (x : Albert) (r : ℝ) :
    (characteristicPolynomial x).IsRoot r ↔ IsJordanEigenvalue x r := by
  rw [Polynomial.IsRoot, characteristicPolynomial_eval, characteristic_cubic_root_iff]

theorem characteristicPolynomial_jordan_factors (x : Albert) :
    ∃ a b c : ℝ, IsJordanEigenvalue x a ∧ IsJordanEigenvalue x b ∧ IsJordanEigenvalue x c ∧
      characteristicPolynomial x =
        (Polynomial.X - Polynomial.C a) * (Polynomial.X - Polynomial.C b) *
          (Polynomial.X - Polynomial.C c) := by
  obtain ⟨a, b, c, h⟩ := characteristic_cubic_factors x
  refine ⟨a, b, c, ?_, ?_, ?_, ?_⟩
  · exact (characteristic_cubic_root_iff x a).mp (by simp [h a])
  · exact (characteristic_cubic_root_iff x b).mp (by simp [h b])
  · exact (characteristic_cubic_root_iff x c).mp (by simp [h c])
  · apply Polynomial.funext
    intro r
    simpa [characteristicPolynomial_eval] using h r

theorem characteristicPolynomial_splits (x : Albert) : (characteristicPolynomial x).Splits := by
  obtain ⟨a, b, c, _, _, _, h⟩ := characteristicPolynomial_jordan_factors x
  rw [h]
  exact ((Polynomial.Splits.X_sub_C a).mul (Polynomial.Splits.X_sub_C b)).mul
    (Polynomial.Splits.X_sub_C c)

theorem characteristicPolynomial_complex_root_iff (x : Albert) (z : ℂ) :
    (characteristicPolynomial x).eval₂ Complex.ofRealHom z = 0 ↔
      ∃ r : ℝ, z = (r : ℂ) ∧ IsJordanEigenvalue x r := by
  obtain ⟨a, b, c, ha, hb, hc, h⟩ := characteristicPolynomial_jordan_factors x
  constructor
  · rw [h]
    simp only [Polynomial.eval₂_mul, Polynomial.eval₂_sub, Polynomial.eval₂_X,
      Polynomial.eval₂_C, mul_eq_zero, sub_eq_zero]
    rintro ((hz | hz) | hz)
    · exact ⟨a, hz, ha⟩
    · exact ⟨b, hz, hb⟩
    · exact ⟨c, hz, hc⟩
  · rintro ⟨r, rfl, hr⟩
    have hroot := (characteristicPolynomial_root_iff x r).mpr hr
    rw [h, Polynomial.IsRoot] at hroot
    rw [h]
    simpa using congrArg Complex.ofReal hroot

end CHO.Albert
