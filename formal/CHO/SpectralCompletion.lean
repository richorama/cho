module

public import CHO.GeneralSpectral
public import Mathlib.Analysis.Normed.Module.FiniteDimension

@[expose] public section

noncomputable section

namespace CHO.Albert

private def coordinates (x : Albert) : Fin 27 → ℝ :=
  ![x.d1, x.d2, x.d3,
    x.z1.c0, x.z1.c1, x.z1.c2, x.z1.c3, x.z1.c4, x.z1.c5, x.z1.c6, x.z1.c7,
    x.z2.c0, x.z2.c1, x.z2.c2, x.z2.c3, x.z2.c4, x.z2.c5, x.z2.c6, x.z2.c7,
    x.z3.c0, x.z3.c1, x.z3.c2, x.z3.c3, x.z3.c4, x.z3.c5, x.z3.c6, x.z3.c7]

private def coordinateLinear : Albert →ₗ[ℝ] (Fin 27 → ℝ) where
  toFun := coordinates
  map_add' x y := by
    funext i
    fin_cases i <;> rfl
  map_smul' r x := by
    funext i
    fin_cases i <;> rfl

private theorem coordinateLinear_injective : Function.Injective coordinateLinear := by
  intro x y h
  have hc (i : Fin 27) := congrFun h i
  apply Albert.ext <;> (try apply Octonion.ext)
  all_goals first
    | exact hc 0 | exact hc 1 | exact hc 2
    | exact hc 3 | exact hc 4 | exact hc 5 | exact hc 6
    | exact hc 7 | exact hc 8 | exact hc 9 | exact hc 10
    | exact hc 11 | exact hc 12 | exact hc 13 | exact hc 14
    | exact hc 15 | exact hc 16 | exact hc 17 | exact hc 18
    | exact hc 19 | exact hc 20 | exact hc 21 | exact hc 22
    | exact hc 23 | exact hc 24 | exact hc 25 | exact hc 26

local instance : FiniteDimensional ℝ Albert :=
  FiniteDimensional.of_injective coordinateLinear coordinateLinear_injective

local instance : InnerProductSpace.Core ℝ Albert := traceInnerCore
local instance : NormedAddCommGroup Albert :=
  InnerProductSpace.Core.toNormedAddCommGroup (𝕜 := ℝ)
local instance : InnerProductSpace ℝ Albert := InnerProductSpace.ofCore _

private def jordanLinear : Albert →ₗ[ℝ] Albert →ₗ[ℝ] Albert :=
  LinearMap.mk₂ ℝ jordan
    (fun x y z => by
      rw [jordan_comm _ z,
        show jordan z (x + y) = jordan z x + jordan z y from (leftMul z).map_add x y,
        jordan_comm z x, jordan_comm z y])
    (fun r x y => by
      rw [jordan_comm _ y,
        show jordan y (r • x) = r • jordan y x from (leftMul y).map_smul r x,
        jordan_comm y x])
    (fun x y z => (leftMul x).map_add y z)
    (fun r x y => (leftMul x).map_smul r y)

private def jordanContinuousLinear : Albert →L[ℝ] Albert →L[ℝ] Albert :=
  (LinearMap.toContinuousLinearMap.comp jordanLinear).toContinuousLinearMap

private theorem continuous_jordan : Continuous (fun z : Albert × Albert => jordan z.1 z.2) := by
  exact (jordanContinuousLinear.continuous.comp continuous_fst).clm_apply continuous_snd

private theorem tendsto_jordan {f g : ℕ → Albert} {a b : Albert}
    (hf : Filter.Tendsto f Filter.atTop (nhds a))
    (hg : Filter.Tendsto g Filter.atTop (nhds b)) :
    Filter.Tendsto (fun n => jordan (f n) (g n)) Filter.atTop (nhds (jordan a b)) :=
  (continuous_jordan.tendsto (a, b)).comp (hf.prodMk_nhds hg)

private theorem continuous_trace : Continuous trace :=
  traceLinear.continuous_of_finiteDimensional

private theorem continuous_square : Continuous square := by
  exact continuous_jordan.comp (continuous_id.prodMk continuous_id)

private theorem continuous_cube : Continuous cube := by
  exact continuous_jordan.comp (continuous_id.prodMk continuous_square)

private theorem continuous_quadratic : Continuous quadratic := by
  have h : quadratic = fun x => (trace x ^ 2 - trace (square x)) / 2 := by
    funext x
    have hq := quadratic_trace x
    linarith
  rw [h]
  exact ((continuous_trace.pow 2).sub (continuous_trace.comp continuous_square)).div_const 2

private theorem determinant_trace_formula (x : Albert) :
    determinant x = (trace (cube x) - trace x * trace (square x) +
      quadratic x * trace x) / 3 := by
  have h := cayley_hamilton x
  simp only [sub_eq_sub, add_eq_add, scale_eq_smul] at h
  change cube x - trace x • square x + quadratic x • x - determinant x • one = 0 at h
  have ht := congrArg traceLinear h
  simp only [map_sub, map_add, map_smul, map_zero, traceLinear_apply, smul_eq_mul] at ht
  have hone : trace one = 3 := by norm_num [trace, one]
  rw [hone] at ht
  linarith

private theorem continuous_determinant : Continuous determinant := by
  have h : determinant = fun x => (trace (cube x) - trace x * trace (square x) +
      quadratic x * trace x) / 3 := funext determinant_trace_formula
  rw [h]
  exact (((continuous_trace.comp continuous_cube).sub
    (continuous_trace.mul (continuous_trace.comp continuous_square))).add
      (continuous_quadratic.mul continuous_trace)).div_const 3

private theorem generic_frame (x : Albert) (hminor : diagonalMinor x ≠ 0) :
    ∃ frame : OrthogonalIdempotentFrame,
      (∀ i, trace (frame.e i) = 1) ∧
      (∀ i, jordan x (frame.e i) = trace (jordan x (frame.e i)) • frame.e i) ∧
      ∀ t : ℝ, cubic (trace x) (quadratic x) (determinant x) t =
        ∏ i : Fin 3, (t - trace (jordan x (frame.e i))) := by
  obtain ⟨a, b, c, hf⟩ := characteristic_cubic_factors x
  obtain ⟨hab, hac, hbc⟩ := distinct_roots_of_diagonalMinor x a b c hminor hf
  obtain ⟨frame, ht, he, _⟩ := distinct_root_spectral_frame x a b c hf hab hac hbc
  have hvalue (i : Fin 3) : trace (jordan x (frame.e i)) = ![a, b, c] i := by
    have h := congrArg trace (he i)
    rw [show trace (![a, b, c] i • frame.e i) =
      ![a, b, c] i * trace (frame.e i) from traceLinear.map_smul _ _, ht i, mul_one] at h
    exact h
  refine ⟨frame, ht, ?_, ?_⟩
  · intro i
    rw [hvalue]
    exact he i
  · intro t
    simp only [hvalue, Fin.prod_univ_succ, Fin.prod_univ_zero, mul_one,
      Matrix.cons_val_zero]
    simpa [mul_assoc] using hf t

private theorem small_generic_sequence (x : Albert) :
    ∃ xs : ℕ → Albert,
      Filter.Tendsto xs Filter.atTop (nhds x) ∧
        ∀ n, diagonalMinor (xs n) ≠ 0 := by
  have hε (n : ℕ) : 0 < (1 : ℝ) / (n + 1) := by positivity
  choose t ht hminor using fun n : ℕ => exists_small_perturbation_minor x (hε n)
  have htend : Filter.Tendsto t Filter.atTop (nhds 0) := by
    apply squeeze_zero_norm
      (fun n => by simpa only [Real.norm_eq_abs] using (ht n).le)
    exact tendsto_one_div_add_atTop_nhds_zero_nat
  refine ⟨fun n => diagonalPerturb x (t n), ?_, hminor⟩
  have h := (tendsto_const_nhds : Filter.Tendsto (fun _ : ℕ => x) Filter.atTop (nhds x)).add
    (htend.smul
    (tendsto_const_nhds : Filter.Tendsto (fun _ : ℕ => diagonal 0 1 2)
      Filter.atTop (nhds (diagonal 0 1 2))))
  simpa only [zero_smul, add_zero, diagonalPerturb_eq] using h

/-- Every Albert element has a simultaneous primitive Jordan spectral frame. -/
theorem spectral_frame (x : Albert) :
    ∃ frame : OrthogonalIdempotentFrame,
      (∀ i, trace (frame.e i) = 1) ∧
      (∀ i, jordan x (frame.e i) = trace (jordan x (frame.e i)) • frame.e i) ∧
      (∀ t : ℝ, cubic (trace x) (quadratic x) (determinant x) t =
        ∏ i : Fin 3, (t - trace (jordan x (frame.e i)))) ∧
      x = ∑ i : Fin 3, trace (jordan x (frame.e i)) • frame.e i := by
  obtain ⟨xs, hxs, hminor⟩ := small_generic_sequence x
  choose frames htrace heigen using fun n => generic_frame (xs n) (hminor n)
  let es : ℕ → (Fin 3 → Albert) := fun n => (frames n).e
  have hnorm (n : ℕ) (i : Fin 3) : ‖es n i‖ ≤ 1 := by
    have h := real_inner_self_eq_norm_sq (es n i)
    change trace (square (es n i)) = ‖es n i‖ ^ 2 at h
    rw [show square (es n i) = es n i from (frames n).idempotent i,
      show trace (es n i) = 1 from htrace n i] at h
    nlinarith [norm_nonneg (es n i)]
  have : ProperSpace (Fin 3 → Albert) := FiniteDimensional.proper ℝ _
  have hcompact : IsCompact (Metric.closedBall (0 : Fin 3 → Albert) 1) :=
    isCompact_closedBall _ _
  have hmem (n : ℕ) : es n ∈ Metric.closedBall (0 : Fin 3 → Albert) 1 := by
    rw [mem_closedBall_zero_iff, pi_norm_le_iff_of_nonneg (by norm_num)]
    exact hnorm n
  obtain ⟨e, _, φ, hφ, he⟩ := hcompact.tendsto_subseq hmem
  have hx : Filter.Tendsto (fun n => xs (φ n)) Filter.atTop (nhds x) :=
    hxs.comp hφ.tendsto_atTop
  have hei (i : Fin 3) : Filter.Tendsto (fun n => es (φ n) i) Filter.atTop (nhds (e i)) :=
    ((continuous_apply i).tendsto e).comp he
  have hid (i : Fin 3) : square (e i) = e i := by
    change jordan (e i) (e i) = e i
    apply tendsto_nhds_unique_of_eventuallyEq (tendsto_jordan (hei i) (hei i)) (hei i)
    exact Filter.Eventually.of_forall (fun n => (frames (φ n)).idempotent i)
  have htr (i : Fin 3) : trace (e i) = 1 := by
    apply tendsto_nhds_unique_of_eventuallyEq
      ((traceLinear.continuous_of_finiteDimensional.tendsto (e i)).comp (hei i))
      tendsto_const_nhds
    exact Filter.Eventually.of_forall (fun n => htrace (φ n) i)
  have hnz (i : Fin 3) : e i ≠ 0 := by
    intro h
    have ht := htr i
    rw [h, show trace (0 : Albert) = 0 from traceLinear.map_zero] at ht
    norm_num at ht
  have hortho (i j : Fin 3) (hij : i ≠ j) : jordan (e i) (e j) = 0 := by
    apply tendsto_nhds_unique_of_eventuallyEq (tendsto_jordan (hei i) (hei j))
      tendsto_const_nhds
    exact Filter.Eventually.of_forall (fun n => (frames (φ n)).orthogonal i j hij)
  have hsum : ∑ i, e i = one := by
    have hlimit : Filter.Tendsto (fun n => ∑ i, es (φ n) i) Filter.atTop
        (nhds (∑ i, e i)) :=
      tendsto_finsetSum Finset.univ (fun i _ => hei i)
    apply tendsto_nhds_unique_of_eventuallyEq hlimit tendsto_const_nhds
    exact Filter.Eventually.of_forall (fun n => (frames (φ n)).complete)
  have hxe (i : Fin 3) :
      jordan x (e i) = trace (jordan x (e i)) • e i := by
    have hmul := tendsto_jordan hx (hei i)
    have ht := (traceLinear.continuous_of_finiteDimensional.tendsto
      (jordan x (e i))).comp hmul
    apply tendsto_nhds_unique_of_eventuallyEq hmul (ht.smul (hei i))
    exact Filter.Eventually.of_forall (fun n => (heigen (φ n)).1 i)
  have hfactor (t : ℝ) :
      cubic (trace x) (quadratic x) (determinant x) t =
        ∏ i : Fin 3, (t - trace (jordan x (e i))) := by
    have hcubic : Continuous (fun y : Albert =>
        cubic (trace y) (quadratic y) (determinant y) t) := by
      change Continuous (fun y : Albert =>
        t ^ 3 - trace y * t ^ 2 + quadratic y * t - determinant y)
      exact ((continuous_const.sub (continuous_trace.mul continuous_const)).add
        (continuous_quadratic.mul continuous_const)).sub continuous_determinant
    have hleft := (hcubic.tendsto x).comp hx
    have hvalue (i : Fin 3) :
        Filter.Tendsto (fun n => trace (jordan (xs (φ n)) (es (φ n) i)))
          Filter.atTop (nhds (trace (jordan x (e i)))) :=
      (continuous_trace.tendsto (jordan x (e i))).comp (tendsto_jordan hx (hei i))
    have hright : Filter.Tendsto
        (fun n => ∏ i : Fin 3, (t - trace (jordan (xs (φ n)) (es (φ n) i))))
        Filter.atTop (nhds (∏ i : Fin 3, (t - trace (jordan x (e i))))) :=
      tendsto_finsetProd Finset.univ (fun i _ => tendsto_const_nhds.sub (hvalue i))
    apply tendsto_nhds_unique_of_eventuallyEq hleft hright
    exact Filter.Eventually.of_forall (fun n => (heigen (φ n)).2 t)
  let frame : OrthogonalIdempotentFrame := {
    e := e
    idempotent := hid
    nonzero := hnz
    primitive := fun i => primitive_of_idempotent_trace_one (hid i) (htr i)
    orthogonal := hortho
    complete := hsum
  }
  refine ⟨frame, htr, hxe, hfactor, ?_⟩
  calc
    x = jordan x (∑ i, e i) := by rw [hsum, jordan_one]
    _ = ∑ i, jordan x (e i) := map_sum (leftMul x) _ _
    _ = ∑ i, trace (jordan x (frame.e i)) • frame.e i := by
      apply Finset.sum_congr rfl
      intro i _
      exact hxe i

/-- The frame values factor the characteristic polynomial with multiplicity. -/
theorem spectral_frame_characteristicPolynomial (x : Albert) :
    ∃ frame : OrthogonalIdempotentFrame,
      (∀ i, trace (frame.e i) = 1) ∧
      (∀ i, jordan x (frame.e i) = trace (jordan x (frame.e i)) • frame.e i) ∧
      characteristicPolynomial x =
        ∏ i : Fin 3, (Polynomial.X - Polynomial.C (trace (jordan x (frame.e i)))) ∧
      x = ∑ i : Fin 3, trace (jordan x (frame.e i)) • frame.e i := by
  obtain ⟨frame, ht, he, hf, hx⟩ := spectral_frame x
  refine ⟨frame, ht, he, ?_, hx⟩
  apply Polynomial.funext
  intro t
  rw [characteristicPolynomial_eval]
  simpa only [Polynomial.eval_prod, Polynomial.eval_sub, Polynomial.eval_X, Polynomial.eval_C]
    using hf t

/-- Every trace-two idempotent splits into two orthogonal primitive idempotents. -/
theorem trace_two_idempotent_splits {e : Albert} (he : square e = e)
    (ht : trace e = 2) :
    ∃ p q : Albert, IsPrimitiveIdempotent p ∧ IsPrimitiveIdempotent q ∧
      jordan p q = 0 ∧ e = p + q := by
  obtain ⟨frame, htr, heigen, _, hdecomp⟩ := spectral_frame e
  let value : Fin 3 → ℝ := fun i => trace (jordan e (frame.e i))
  have hval (i : Fin 3) : value i = 0 ∨ value i = 1 :=
    idempotent_jordan_eigenvalue he
      ⟨frame.e i, frame.nonzero i, frame.idempotent i, heigen i⟩
  have hsum : ∑ i, value i = 2 := by
    have h := congrArg traceLinear hdecomp
    simp only [map_sum, map_smul, traceLinear_apply, htr, smul_eq_mul, mul_one, ht] at h
    exact h.symm
  simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero] at hsum
  change e = ∑ i : Fin 3, value i • frame.e i at hdecomp
  simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero] at hdecomp
  rcases hval 0 with h0 | h0 <;> rcases hval 1 with h1 | h1 <;>
    rcases hval 2 with h2 | h2
  all_goals try { norm_num [h0, h1, h2] at hsum }
  · refine ⟨frame.e 1, frame.e 2, frame.primitive 1, frame.primitive 2,
      frame.orthogonal 1 2 (by decide), ?_⟩
    simpa [h0, h1, h2] using hdecomp
  · refine ⟨frame.e 0, frame.e 2, frame.primitive 0, frame.primitive 2,
      frame.orthogonal 0 2 (by decide), ?_⟩
    simpa [h0, h1, h2] using hdecomp
  · refine ⟨frame.e 0, frame.e 1, frame.primitive 0, frame.primitive 1,
      frame.orthogonal 0 1 (by decide), ?_⟩
    simpa [h0, h1, h2] using hdecomp

end CHO.Albert
