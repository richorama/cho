module

public import CHO.BerryPolarFrame

@[expose] public section

noncomputable section
open scoped ContDiff Topology Matrix
namespace CHO.BerryBundle

def spinorPair (v w : Fin 2 → ℂ) : ℂ :=
  ∑ i, star (v i) * w i

def polarRawTheta (θ φ : ℝ) : Fin 2 → ℂ :=
  ![(-(Real.sin (θ / 2) / 2) : ℝ),
    (Circle.exp φ : ℂ) * (Real.cos (θ / 2) / 2 : ℝ)]

def polarRawPhi (θ φ : ℝ) : Fin 2 → ℂ :=
  ![0, Complex.I * (Circle.exp φ : ℂ) * (Real.sin (θ / 2) : ℝ)]

theorem circle_star_mul (z : Circle) : star (z : ℂ) * (z : ℂ) = 1 := by
  rw [mul_comm, Complex.star_def, Complex.mul_conj, circle_normSq]
  norm_num

theorem polarRawPair_self (θ φ : ℝ) : spinorPair (polarRawFrame θ φ)
    (polarRawFrame θ φ) = 1 := by
  have hz (z : ℂ) : star z * z = (Complex.normSq z : ℂ) := by
    rw [mul_comm, Complex.star_def, Complex.mul_conj]
  unfold spinorPair
  simp only [Fin.sum_univ_two]
  rw [hz, hz, ← Complex.ofReal_add, polarRawFrame_norm]
  norm_num

theorem polarRawPair_theta (θ φ : ℝ) :
    spinorPair (polarRawFrame θ φ) (polarRawTheta θ φ) = 0 := by
  have hz := circle_star_mul (Circle.exp φ)
  simp only [spinorPair, Fin.sum_univ_two, polarRawFrame, polarRawTheta,
    Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one,
    map_mul, Complex.star_def, Complex.conj_ofReal, Complex.ofReal_neg,
    Complex.ofReal_div, Complex.ofReal_ofNat]
  rw [Complex.star_def] at hz
  linear_combination
    (Real.sin (θ / 2) : ℂ) * (Real.cos (θ / 2) : ℂ) * hz / 2

theorem polarRawPair_phi (θ φ : ℝ) :
    spinorPair (polarRawFrame θ φ) (polarRawPhi θ φ) =
      (polarCutWeight θ : ℂ) * Complex.I := by
  have hz := circle_star_mul (Circle.exp φ)
  have hs : polarCutWeight θ = Real.sin (θ / 2) ^ 2 := by
    unfold polarCutWeight
    have hc := Real.cos_two_mul' (θ / 2)
    have hn := Real.sin_sq_add_cos_sq (θ / 2)
    have ht : 2 * (θ / 2) = θ := by ring
    rw [ht] at hc
    nlinarith
  simp only [spinorPair, Fin.sum_univ_two, polarRawFrame, polarRawPhi,
    Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one,
    map_mul, Complex.star_def, Complex.conj_ofReal, mul_zero, zero_add]
  rw [Complex.star_def] at hz
  rw [hs, Complex.ofReal_pow]
  linear_combination (Real.sin (θ / 2) : ℂ) ^ 2 * Complex.I * hz

theorem polarRawFrame_theta_deriv (θ φ : ℝ) :
    HasDerivAt (fun x => polarRawFrame x φ) (polarRawTheta θ φ) θ := by
  have hc := (Real.hasDerivAt_cos (θ / 2)).comp θ ((hasDerivAt_id θ).div_const 2)
  have hs := (Real.hasDerivAt_sin (θ / 2)).comp θ ((hasDerivAt_id θ).div_const 2)
  have hc' := Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt θ hc
  have hs' := Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt θ hs
  apply hasDerivAt_pi.mpr
  intro i
  fin_cases i
  · convert hc' using 1
    · funext x
      rfl
    · simp only [polarRawTheta, Complex.ofRealCLM_apply]
      push_cast
      ring
  · convert hs'.const_mul (Circle.exp φ : ℂ) using 1
    · funext x
      rfl
    · simp only [polarRawTheta, Complex.ofRealCLM_apply]
      push_cast
      ring

theorem polarRawFrame_phi_deriv (θ φ : ℝ) :
    HasDerivAt (fun x => polarRawFrame θ x) (polarRawPhi θ φ) φ := by
  have ho := Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt φ (hasDerivAt_id φ)
  have he := (ho.mul_const Complex.I).cexp
  apply hasDerivAt_pi.mpr
  intro i
  fin_cases i
  · simpa [polarRawFrame, polarRawPhi] using
      (hasDerivAt_const φ (Real.cos (θ / 2) : ℂ))
  · convert he.mul_const (Real.sin (θ / 2) : ℂ) using 1
    · funext x
      change (Circle.exp x : ℂ) * (Real.sin (θ / 2) : ℂ) = _
      simp only [Circle.coe_exp, Function.comp_apply, Complex.ofRealCLM_apply, id_eq]
    · change Complex.I * (Circle.exp φ : ℂ) * (Real.sin (θ / 2) : ℂ) = _
      simp only [Circle.coe_exp, Function.comp_apply, Complex.ofRealCLM_apply,
        id_eq, Complex.ofReal_one, one_mul]
      ring

theorem spinorPair_add (v w q : Fin 2 → ℂ) :
    spinorPair v (w + q) = spinorPair v w + spinorPair v q := by
  simp [spinorPair, Finset.sum_add_distrib, mul_add]

theorem spinorPair_smul (v w : Fin 2 → ℂ) (c : ℂ) :
    spinorPair v (c • w) = c * spinorPair v w := by
  simp only [spinorPair, Pi.smul_apply, smul_eq_mul]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro i _
  ring

theorem spinorPair_circle (z : Circle) (v w : Fin 2 → ℂ) :
    spinorPair ((z : ℂ) • v) ((z : ℂ) • w) = spinorPair v w := by
  have hz := circle_star_mul z
  simp only [spinorPair, Fin.sum_univ_two, Pi.smul_apply, smul_eq_mul, star_mul]
  linear_combination (star (v 0) * w 0 + star (v 1) * w 1) * hz

theorem spinorPair_mulVec_star (v : Fin 2 → ℂ) (M : Matrix (Fin 2) (Fin 2) ℂ) :
    star (spinorPair v (M.mulVec v)) = spinorPair v (Mᴴ.mulVec v) := by
  change star ((star v) ⬝ᵥ M.mulVec v) = (star v) ⬝ᵥ Mᴴ.mulVec v
  rw [Matrix.star_dotProduct, star_star, Matrix.star_mulVec, Matrix.dotProduct_mulVec]

theorem spinorPair_mulVec_skew (v : Fin 2 → ℂ) (M : Matrix (Fin 2) (Fin 2) ℂ)
    (hM : Mᴴ = -M) : star (spinorPair v (M.mulVec v)) = -spinorPair v (M.mulVec v) := by
  rw [spinorPair_mulVec_star, hM, Matrix.neg_mulVec]
  simp [spinorPair]

def polarCutTheta (θ φ : ℝ) : Fin 2 → ℂ :=
  (Circle.exp (-(φ * polarCutWeight θ)) : ℂ) •
    (polarRawTheta θ φ + (((-(φ * Real.sin θ / 2) : ℝ) : ℂ) * Complex.I) •
      polarRawFrame θ φ)

def polarCutPhi (θ φ : ℝ) : Fin 2 → ℂ :=
  (Circle.exp (-(φ * polarCutWeight θ)) : ℂ) •
    (polarRawPhi θ φ + (((-polarCutWeight θ : ℝ) : ℂ) * Complex.I) •
      polarRawFrame θ φ)

theorem polarCutWeight_deriv (θ : ℝ) :
    HasDerivAt polarCutWeight (Real.sin θ / 2) θ := by
  unfold polarCutWeight
  convert ((hasDerivAt_const θ (1 : ℝ)).sub (Real.hasDerivAt_cos θ)).div_const 2 using 1
  ring

theorem polarCutPhase_theta_deriv (θ φ : ℝ) :
    HasDerivAt (fun x => (Circle.exp (-(φ * polarCutWeight x)) : ℂ))
      ((Circle.exp (-(φ * polarCutWeight θ)) : ℂ) *
        (((-(φ * Real.sin θ / 2) : ℝ) : ℂ) * Complex.I)) θ := by
  have hr := ((polarCutWeight_deriv θ).const_mul φ).neg
  have hc := Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt θ hr
  have he := (hc.mul_const Complex.I).cexp
  convert he using 1
  · funext x
    simp only [Circle.coe_exp, Function.comp_apply, Complex.ofRealCLM_apply, Pi.neg_apply]
  · simp only [Circle.coe_exp, Function.comp_apply, Complex.ofRealCLM_apply, Pi.neg_apply]
    push_cast
    ring

theorem polarCutPhase_phi_deriv (θ φ : ℝ) :
    HasDerivAt (fun x => (Circle.exp (-(x * polarCutWeight θ)) : ℂ))
      ((Circle.exp (-(φ * polarCutWeight θ)) : ℂ) *
        (((-polarCutWeight θ : ℝ) : ℂ) * Complex.I)) φ := by
  have hr := ((hasDerivAt_id φ).mul_const (polarCutWeight θ)).neg
  have hc := Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt φ hr
  have he := (hc.mul_const Complex.I).cexp
  convert he using 1
  · funext x
    simp only [Circle.coe_exp, Function.comp_apply, Complex.ofRealCLM_apply, Pi.neg_apply, id_eq]
  · simp only [Circle.coe_exp, Function.comp_apply, Complex.ofRealCLM_apply, Pi.neg_apply,
      id_eq, one_mul]

theorem polarCutFrame_theta_deriv (θ φ : ℝ) :
    HasDerivAt (fun x => polarCutFrame x φ) (polarCutTheta θ φ) θ := by
  have h := (polarCutPhase_theta_deriv θ φ).smul (polarRawFrame_theta_deriv θ φ)
  convert h using 1
  · funext x
    rfl
  · simp [polarCutTheta, smul_add, smul_smul]

theorem polarCutFrame_phi_deriv (θ φ : ℝ) :
    HasDerivAt (fun x => polarCutFrame θ x) (polarCutPhi θ φ) φ := by
  have h := (polarCutPhase_phi_deriv θ φ).smul (polarRawFrame_phi_deriv θ φ)
  convert h using 1
  · funext x
    rfl
  · simp [polarCutPhi, smul_add, smul_smul]

theorem polarCutPair_theta (θ φ : ℝ) :
    spinorPair (polarCutFrame θ φ) (polarCutTheta θ φ) =
      (((-(φ * Real.sin θ / 2) : ℝ) : ℂ) * Complex.I) := by
  rw [polarCutFrame, polarCutTheta, spinorPair_circle, spinorPair_add,
    spinorPair_smul, polarRawPair_self, polarRawPair_theta]
  simp

theorem polarCutPair_phi (θ φ : ℝ) :
    spinorPair (polarCutFrame θ φ) (polarCutPhi θ φ) = 0 := by
  rw [polarCutFrame, polarCutPhi, spinorPair_circle, spinorPair_add,
    spinorPair_smul, polarRawPair_self, polarRawPair_phi]
  push_cast
  ring

/-- Projecting an ambient spinor onto the Berry eigenspace is the rank-one
Hermitian projection determined by the cut frame. -/
theorem polarCutProjector_mulVec (θ φ : ℝ) (w : Fin 2 → ℂ) :
    (blochProjector (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1
      (berryTheta_sphere θ φ).2.2).mulVec w =
        spinorPair (polarCutFrame θ φ) w • polarCutFrame θ φ := by
  have hp := blochSpinor_projector (polarCutFrame θ φ) (polarCutFrame_norm θ φ)
  rw [polarCutFrame_coordinates] at hp
  rw [hp]
  funext i
  simp only [Matrix.mulVec, dotProduct, spinorPair, Fin.sum_univ_two,
    Pi.smul_apply, smul_eq_mul]
  ring

theorem polarCutProjected_theta (θ φ : ℝ) :
    (blochProjector (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1
      (berryTheta_sphere θ φ).2.2).mulVec (polarCutTheta θ φ) =
        (((-(φ * Real.sin θ / 2) : ℝ) : ℂ) * Complex.I) • polarCutFrame θ φ := by
  rw [polarCutProjector_mulVec, polarCutPair_theta]

theorem polarCutProjected_phi (θ φ : ℝ) :
    (blochProjector (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1
      (berryTheta_sphere θ φ).2.2).mulVec (polarCutPhi θ φ) = 0 := by
  rw [polarCutProjector_mulVec, polarCutPair_phi, zero_smul]

/-- In the cut frame, the projected derivative of any differentiable section
has the sparse Berry meridian coefficient. -/
theorem polarProjectedConnection_theta (θ φ : ℝ) (c : ℝ → ℂ) (c' : ℂ)
    (hc : HasDerivAt c c' θ) :
    ∃ ds : Fin 2 → ℂ,
      HasDerivAt (fun x => c x • polarCutFrame x φ) ds θ ∧
      (blochProjector (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1
        (berryTheta_sphere θ φ).2.2).mulVec ds =
        (c' + c θ * (((-(φ * Real.sin θ / 2) : ℝ) : ℂ) * Complex.I)) •
          polarCutFrame θ φ := by
  refine ⟨c θ • polarCutTheta θ φ + c' • polarCutFrame θ φ,
    hc.smul (polarCutFrame_theta_deriv θ φ), ?_⟩
  rw [Matrix.mulVec_add, Matrix.mulVec_smul, Matrix.mulVec_smul,
    polarCutProjected_theta, polarCutFrame_eigen]
  simp [smul_smul, add_smul, add_comm]

/-- The projected longitude coefficient in this cut frame vanishes. -/
theorem polarProjectedConnection_phi (θ φ : ℝ) (c : ℝ → ℂ) (c' : ℂ)
    (hc : HasDerivAt c c' φ) :
    ∃ ds : Fin 2 → ℂ,
      HasDerivAt (fun x => c x • polarCutFrame θ x) ds φ ∧
      (blochProjector (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1
        (berryTheta_sphere θ φ).2.2).mulVec ds = c' • polarCutFrame θ φ := by
  refine ⟨c φ • polarCutPhi θ φ + c' • polarCutFrame θ φ,
    hc.smul (polarCutFrame_phi_deriv θ φ), ?_⟩
  rw [Matrix.mulVec_add, Matrix.mulVec_smul, Matrix.mulVec_smul,
    polarCutProjected_phi, polarCutFrame_eigen]
  simp

/-- An arbitrary ambient endomorphism adds its projected matrix element to
the meridian coefficient of the concrete projected connection. -/
theorem polarProjectedConnection_theta_perturbed
    (θ φ : ℝ) (c : ℝ → ℂ) (c' : ℂ) (M : Matrix (Fin 2) (Fin 2) ℂ)
    (hc : HasDerivAt c c' θ) :
    ∃ ds : Fin 2 → ℂ,
      HasDerivAt (fun x => c x • polarCutFrame x φ) ds θ ∧
      (blochProjector (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1
        (berryTheta_sphere θ φ).2.2).mulVec
          (ds + c θ • M.mulVec (polarCutFrame θ φ)) =
        (c' + c θ * ((((-(φ * Real.sin θ / 2) : ℝ) : ℂ) * Complex.I) +
          spinorPair (polarCutFrame θ φ) (M.mulVec (polarCutFrame θ φ)))) •
            polarCutFrame θ φ := by
  obtain ⟨ds, hd, hp⟩ := polarProjectedConnection_theta θ φ c c' hc
  refine ⟨ds, hd, ?_⟩
  rw [Matrix.mulVec_add, hp, Matrix.mulVec_smul, polarCutProjector_mulVec]
  simp [smul_smul, add_smul, mul_add, add_assoc]

/-- An arbitrary ambient endomorphism supplies the projected longitude
coefficient as well. -/
theorem polarProjectedConnection_phi_perturbed
    (θ φ : ℝ) (c : ℝ → ℂ) (c' : ℂ) (M : Matrix (Fin 2) (Fin 2) ℂ)
    (hc : HasDerivAt c c' φ) :
    ∃ ds : Fin 2 → ℂ,
      HasDerivAt (fun x => c x • polarCutFrame θ x) ds φ ∧
      (blochProjector (berryTheta_sphere θ φ).1 (berryTheta_sphere θ φ).2.1
        (berryTheta_sphere θ φ).2.2).mulVec
          (ds + c φ • M.mulVec (polarCutFrame θ φ)) =
        (c' + c φ * spinorPair (polarCutFrame θ φ) (M.mulVec (polarCutFrame θ φ))) •
          polarCutFrame θ φ := by
  obtain ⟨ds, hd, hp⟩ := polarProjectedConnection_phi θ φ c c' hc
  refine ⟨ds, hd, ?_⟩
  rw [Matrix.mulVec_add, hp, Matrix.mulVec_smul, polarCutProjector_mulVec]
  simp [smul_smul, add_smul]

/-- The projected matrix element of an ambient endomorphism agrees across
the actual cut seam, independently of the connection chosen. -/
theorem polarEndomorphism_coefficient_seam
    (θ : ℝ) (M : Matrix (Fin 2) (Fin 2) ℂ) :
    spinorPair (polarCutFrame θ (2 * Real.pi))
        (M.mulVec (polarCutFrame θ (2 * Real.pi))) =
      spinorPair (polarCutFrame θ 0) (M.mulVec (polarCutFrame θ 0)) := by
  rw [polarCutFrame_seam, Matrix.mulVec_smul, spinorPair_circle]

/-- The arbitrary endomorphism term cancels from the seam jump; only the
Berry frame phase contributes. -/
theorem polarPerturbed_meridian_seam
    (θ : ℝ) (M : Matrix (Fin 2) (Fin 2) ℂ) :
    spinorPair (polarCutFrame θ (2 * Real.pi)) (polarCutTheta θ (2 * Real.pi)) +
        spinorPair (polarCutFrame θ (2 * Real.pi))
          (M.mulVec (polarCutFrame θ (2 * Real.pi))) =
      spinorPair (polarCutFrame θ 0) (polarCutTheta θ 0) +
        spinorPair (polarCutFrame θ 0) (M.mulVec (polarCutFrame θ 0)) -
          (((2 * Real.pi * Real.sin θ / 2 : ℝ) : ℂ) * Complex.I) := by
  rw [polarEndomorphism_coefficient_seam, polarCutPair_theta, polarCutPair_theta]
  push_cast
  ring

/-- The Berry cut frame together with the standard frames on 431 trivial
lines, embedded in a fixed 433-dimensional ambient space. -/
def polarCarrierFrame (θ φ : ℝ) :
    Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
  fun i j => match i with
    | Sum.inl k => if j = 0 then polarCutFrame θ φ k else 0
    | Sum.inr k => if j = k.succ then 1 else 0

/-- The inverse coordinate gauge relates carrier frames one turn apart. -/
theorem polarCarrierFrame_longitude_shift (θ φ : ℝ) :
    polarCarrierFrame θ (φ + 2 * Real.pi) =
      polarCarrierFrame θ φ * (polarCarrierCoordinateGauge θ)ᴴ := by
  have hg : polarCarrierCoordinateGauge θ =
      Matrix.diagonal (fun j : Fin 432 =>
        if j = 0 then (Circle.exp (2 * Real.pi * polarCutWeight θ) : ℂ) else 1) := by
    rw [polarCarrierCoordinateGauge_eq]
    rfl
  have hphase : star (Circle.exp (2 * Real.pi * polarCutWeight θ) : ℂ) =
      (Circle.exp (-(2 * Real.pi * polarCutWeight θ)) : ℂ) := by
    rw [Circle.exp_neg, Circle.coe_inv_eq_conj]
    rfl
  rw [hg, Matrix.diagonal_conjTranspose]
  ext i j
  rw [Matrix.mul_diagonal]
  cases i with
  | inl k =>
    by_cases hj : j = 0
    · subst j
      change polarCutFrame θ (φ + 2 * Real.pi) k =
        polarCutFrame θ φ k * star (Circle.exp (2 * Real.pi * polarCutWeight θ) : ℂ)
      rw [hphase, polarCutFrame_longitude_shift]
      simp [mul_comm]
    · simp [polarCarrierFrame, hj]
  | inr k =>
    by_cases hj : j = 0
    · subst j
      simp [polarCarrierFrame, Ne.symm (Fin.succ_ne_zero k)]
    · simp [polarCarrierFrame, hj]

/-- The concrete rank-432 frame has the inverse of the coordinate gauge as
its right-to-left seam change. -/
theorem polarCarrierFrame_seam (θ : ℝ) :
    polarCarrierFrame θ (2 * Real.pi) =
      polarCarrierFrame θ 0 * (polarCarrierCoordinateGauge θ)ᴴ := by
  simpa using polarCarrierFrame_longitude_shift θ 0

/-- Arbitrary ambient matrix perturbations transform by the full rank-432
unitary seam gauge, including off-diagonal entries. -/
theorem polarCarrierFrame_compressed_seam
    (θ : ℝ) (M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :
    (polarCarrierFrame θ (2 * Real.pi))ᴴ * M * polarCarrierFrame θ (2 * Real.pi) =
      polarCarrierCoordinateGauge θ *
        ((polarCarrierFrame θ 0)ᴴ * M * polarCarrierFrame θ 0) *
          (polarCarrierCoordinateGauge θ)ᴴ := by
  rw [polarCarrierFrame_seam, Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
  simp only [Matrix.mul_assoc]

/-- Compression preserves skew-adjointness, even for off-diagonal terms. -/
theorem polarCarrierFrame_compressed_skew (θ φ : ℝ)
    (M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) (hM : Mᴴ = -M) :
    ((polarCarrierFrame θ φ)ᴴ * M * polarCarrierFrame θ φ)ᴴ =
      -((polarCarrierFrame θ φ)ᴴ * M * polarCarrierFrame θ φ) := by
  simp [Matrix.conjTranspose_mul, hM, Matrix.mul_neg, Matrix.neg_mul, Matrix.mul_assoc]

/-- The ambient carrier frame has orthonormal columns. -/
theorem polarCarrierFrame_orthonormal (θ φ : ℝ) :
    (polarCarrierFrame θ φ)ᴴ * polarCarrierFrame θ φ = 1 := by
  ext i j
  rw [Matrix.mul_apply, Fintype.sum_sum_type]
  have h0 (k : Fin 431) : (0 : Fin 432) ≠ k.succ := Ne.symm (Fin.succ_ne_zero k)
  by_cases hi : i = 0
  · subst i
    by_cases hj : j = 0
    · subst j
      have h : spinorPair (polarCutFrame θ φ) (polarCutFrame θ φ) = 1 := by
        rw [polarCutFrame, spinorPair_circle, polarRawPair_self]
      simpa [polarCarrierFrame, Matrix.conjTranspose_apply, Fin.sum_univ_two, Matrix.one_apply,
        h0, spinorPair] using h
    · obtain ⟨j, rfl⟩ := Fin.eq_succ_of_ne_zero hj
      simp [polarCarrierFrame, Matrix.conjTranspose_apply, h0]
  · obtain ⟨i, rfl⟩ := Fin.eq_succ_of_ne_zero hi
    by_cases hj : j = 0
    · subst j
      simp [polarCarrierFrame, Matrix.conjTranspose_apply, h0]
    · obtain ⟨j, rfl⟩ := Fin.eq_succ_of_ne_zero hj
      simp [polarCarrierFrame, Matrix.conjTranspose_apply, Matrix.one_apply,
        Fin.succ_inj]

/-- Every skew-adjoint carrier matrix is the compression of a skew-adjoint
ambient matrix at that point. -/
theorem polarCarrierFrame_compressed_surjective_skew (θ φ : ℝ)
    (S : Matrix (Fin 432) (Fin 432) ℂ) (hS : Sᴴ = -S) :
    ∃ M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      Mᴴ = -M ∧ (polarCarrierFrame θ φ)ᴴ * M * polarCarrierFrame θ φ = S := by
  let U := polarCarrierFrame θ φ
  have hu : Uᴴ * U = 1 := polarCarrierFrame_orthonormal θ φ
  refine ⟨U * S * Uᴴ, ?_, ?_⟩
  · simp [Matrix.conjTranspose_mul, hS, Matrix.mul_neg, Matrix.neg_mul, Matrix.mul_assoc]
  · calc
      Uᴴ * (U * S * Uᴴ) * U = (Uᴴ * U) * S * (Uᴴ * U) := by
        simp [Matrix.mul_assoc]
      _ = S := by rw [hu]; simp

/-- Gauge-related carrier matrices at longitudes one turn apart have the
same ambient lift. -/
theorem polarCarrierFrame_lift_longitude_shift (θ φ : ℝ)
    (L R : Matrix (Fin 432) (Fin 432) ℂ)
    (hseam : R = polarCarrierCoordinateGauge θ * L * (polarCarrierCoordinateGauge θ)ᴴ) :
    polarCarrierFrame θ (φ + 2 * Real.pi) * R *
        (polarCarrierFrame θ (φ + 2 * Real.pi))ᴴ =
      polarCarrierFrame θ φ * L * (polarCarrierFrame θ φ)ᴴ := by
  let g := polarCarrierCoordinateGauge θ
  let U := polarCarrierFrame θ φ
  have hg : gᴴ * g = 1 := by
    change (polarCarrierCoordinateGauge θ)ᴴ * polarCarrierCoordinateGauge θ = 1
    rw [polarCarrierCoordinateGauge_eq]
    exact (Unitary.mem_iff.mp (unitaryMatrixFirstPhase (n := 431)
      (unitaryComplexCircleHomeomorph.symm
        (Circle.exp (2 * Real.pi * polarCutWeight θ)))).property).1
  rw [polarCarrierFrame_longitude_shift, hseam]
  change (U * gᴴ) * (g * L * gᴴ) * (U * gᴴ)ᴴ = U * L * Uᴴ
  calc
    (U * gᴴ) * (g * L * gᴴ) * (U * gᴴ)ᴴ =
        U * (gᴴ * g) * L * (gᴴ * g) * Uᴴ := by
          simp [Matrix.conjTranspose_mul, Matrix.mul_assoc]
    _ = U * L * Uᴴ := by rw [hg]; simp

/-- Lifting carrier matrices related by the seam gauge gives the same
ambient matrix on the two sides. -/
theorem polarCarrierFrame_lift_seam (θ : ℝ) (L R : Matrix (Fin 432) (Fin 432) ℂ)
    (hseam : R = polarCarrierCoordinateGauge θ * L * (polarCarrierCoordinateGauge θ)ᴴ) :
    polarCarrierFrame θ (2 * Real.pi) * R * (polarCarrierFrame θ (2 * Real.pi))ᴴ =
      polarCarrierFrame θ 0 * L * (polarCarrierFrame θ 0)ᴴ := by
  simpa using polarCarrierFrame_lift_longitude_shift θ 0 L R hseam

/-- The projected line connection plus 431 trivial lines is the sparse
angular matrix coefficient used by the transport regression. -/
theorem polarProjectedMeridian_sparse (θ φ : ℝ) :
    Matrix.single (0 : Fin 432) 0
      (((-(φ * Real.sin θ / 2) : ℝ) : ℂ) * Complex.I) =
        (-(φ * Real.sin θ) : ℝ) • berrySparseCurvatureMatrix (n := 431) := by
  ext i j
  by_cases hi : i = 0 <;> by_cases hj : j = 0 <;>
    simp [berrySparseCurvatureMatrix, Matrix.diagonal_apply, hi, hj, Ne.symm]
  ring

section CarrierDerivatives
open scoped Matrix.Norms.Frobenius

local instance : TopologicalSpace (Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

def polarCarrierLineValue (v : Fin 2 → ℂ) : Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
  Matrix.of fun i j => match i with
    | Sum.inl k => if j = 0 then v k else 0
    | Sum.inr _ => 0

def polarCarrierLine : (Fin 2 → ℂ) →ₗ[ℂ] Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ where
  toFun := polarCarrierLineValue
  map_add' v w := by
    ext i j
    rw [Matrix.add_apply]
    cases i <;> by_cases hj : j = 0 <;> simp [polarCarrierLineValue, hj]
  map_smul' c v := by
    ext i j
    rw [Matrix.smul_apply]
    cases i <;> by_cases hj : j = 0 <;> simp [polarCarrierLineValue, hj]

def polarCarrierTrivial : Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
  fun i j => match i with
    | Sum.inl _ => 0
    | Sum.inr k => if j = k.succ then 1 else 0

def polarCarrierTheta (θ φ : ℝ) : Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
  polarCarrierLine (polarCutTheta θ φ)

def polarCarrierPhi (θ φ : ℝ) : Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
  polarCarrierLine (polarCutPhi θ φ)

theorem polarCarrierFrame_eq_trivial_add_line (θ φ : ℝ) :
    polarCarrierFrame θ φ = polarCarrierTrivial + polarCarrierLine (polarCutFrame θ φ) := by
  ext i j
  rw [Matrix.add_apply]
  cases i with
  | inl k =>
    change (if j = 0 then polarCutFrame θ φ k else 0) =
      0 + (if j = 0 then polarCutFrame θ φ k else 0)
    simp
  | inr k =>
    change (if j = k.succ then (1 : ℂ) else 0) =
      (if j = k.succ then 1 else 0) + 0
    simp

/-- The ambient carrier frame is smooth in both polar coordinates. -/
theorem polarCarrierFrame_smooth :
    ContDiff ℝ ⊤ (fun z : ℝ × ℝ => polarCarrierFrame z.1 z.2) := by
  let D : (Fin 2 → ℂ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
    polarCarrierLine.toContinuousLinearMap.restrictScalars ℝ
  have h : ContDiff ℝ ⊤ (fun z : ℝ × ℝ =>
      polarCarrierTrivial + D (polarCutFrame z.1 z.2)) :=
    contDiff_const.add (D.contDiff.comp polarCutFrame_smooth)
  convert h using 1
  funext z
  exact polarCarrierFrame_eq_trivial_add_line z.1 z.2

/-- Each ambient coordinate of the carrier frame is smooth. -/
theorem polarCarrierFrame_entry_smooth (i : Fin 2 ⊕ Fin 431) (j : Fin 432) :
    ContDiff ℝ ⊤ (fun z : ℝ × ℝ => polarCarrierFrame z.1 z.2 i j) := by
  cases i with
  | inl k =>
    by_cases hj : j = 0
    · simpa [polarCarrierFrame, hj] using (contDiff_pi.mp polarCutFrame_smooth k)
    · simpa [polarCarrierFrame, hj] using
        (contDiff_const : ContDiff ℝ ⊤ (fun _ : ℝ × ℝ => (0 : ℂ)))
  | inr k =>
    by_cases hj : j = k.succ
    · simpa [polarCarrierFrame, hj] using
        (contDiff_const : ContDiff ℝ ⊤ (fun _ : ℝ × ℝ => (1 : ℂ)))
    · simpa [polarCarrierFrame, hj] using
        (contDiff_const : ContDiff ℝ ⊤ (fun _ : ℝ × ℝ => (0 : ℂ)))

/-- A smooth carrier matrix family has a coordinatewise smooth ambient lift. -/
theorem polarCarrierFrame_lift_entry_smooth
    {n : ℕ∞ω}
    (S : ℝ × ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hS : ∀ i j, ContDiff ℝ n (fun z => S z i j))
    (i j : Fin 2 ⊕ Fin 431) :
    ContDiff ℝ n (fun z =>
      (polarCarrierFrame z.1 z.2 * S z * (polarCarrierFrame z.1 z.2)ᴴ) i j) := by
  simp only [Matrix.mul_apply, Matrix.conjTranspose_apply]
  apply ContDiff.sum
  intro k _
  apply ContDiff.mul
  · apply ContDiff.sum
    intro l _
    exact ((polarCarrierFrame_entry_smooth i l).of_le le_top).mul (hS l k)
  · convert Complex.conjCLE.contDiff.comp
      ((polarCarrierFrame_entry_smooth j k).of_le le_top) using 1
    funext z
    simp

/-- Full longitude equivariance of a carrier family makes its ambient lift
periodic, not merely equal at the two seam values. -/
theorem polarCarrierFrame_lift_periodic
    (S : ℝ × ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hshift : ∀ θ φ, S (θ, φ + 2 * Real.pi) =
      polarCarrierCoordinateGauge θ * S (θ, φ) * (polarCarrierCoordinateGauge θ)ᴴ)
    (θ φ : ℝ) :
    polarCarrierFrame θ (φ + 2 * Real.pi) * S (θ, φ + 2 * Real.pi) *
        (polarCarrierFrame θ (φ + 2 * Real.pi))ᴴ =
      polarCarrierFrame θ φ * S (θ, φ) * (polarCarrierFrame θ φ)ᴴ :=
  polarCarrierFrame_lift_longitude_shift θ φ (S (θ, φ)) _ (hshift θ φ)

/-- A smooth skew carrier family has a smooth skew ambient lift. If its
values transform by the coordinate seam gauge, the lift matches at the seam. -/
theorem polarCarrierFrame_smooth_skew_lift
    {n : ℕ∞ω}
    (S : ℝ × ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hS : ∀ i j, ContDiff ℝ n (fun z => S z i j))
    (hskew : ∀ z, (S z)ᴴ = -S z)
    (hseam : ∀ θ, S (θ, 2 * Real.pi) =
      polarCarrierCoordinateGauge θ * S (θ, 0) * (polarCarrierCoordinateGauge θ)ᴴ) :
    ∃ M : ℝ × ℝ → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      (∀ i j, ContDiff ℝ n (fun z => M z i j)) ∧
      (∀ z, (M z)ᴴ = -M z) ∧
      (∀ z, (polarCarrierFrame z.1 z.2)ᴴ * M z * polarCarrierFrame z.1 z.2 = S z) ∧
      (∀ θ, M (θ, 2 * Real.pi) = M (θ, 0)) := by
  let M := fun z : ℝ × ℝ =>
    polarCarrierFrame z.1 z.2 * S z * (polarCarrierFrame z.1 z.2)ᴴ
  refine ⟨M, ?_, ?_, ?_, ?_⟩
  · intro i j
    exact polarCarrierFrame_lift_entry_smooth S hS i j
  · intro z
    simp [M, Matrix.conjTranspose_mul, hskew z, Matrix.mul_neg, Matrix.neg_mul,
      Matrix.mul_assoc]
  · intro z
    let U := polarCarrierFrame z.1 z.2
    have hu : Uᴴ * U = 1 := polarCarrierFrame_orthonormal z.1 z.2
    change Uᴴ * (U * S z * Uᴴ) * U = S z
    calc
      Uᴴ * (U * S z * Uᴴ) * U = (Uᴴ * U) * S z * (Uᴴ * U) := by
        simp [Matrix.mul_assoc]
      _ = S z := by rw [hu]; simp
  · intro θ
    exact polarCarrierFrame_lift_seam θ (S (θ, 0)) (S (θ, 2 * Real.pi)) (hseam θ)

theorem polarCarrierFrame_theta_deriv (θ φ : ℝ) :
    HasDerivAt (fun x => polarCarrierFrame x φ) (polarCarrierTheta θ φ) θ := by
  let D : (Fin 2 → ℂ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
    polarCarrierLine.toContinuousLinearMap.restrictScalars ℝ
  have hd := D.hasFDerivAt.comp_hasDerivAt θ (polarCutFrame_theta_deriv θ φ)
  have h := hd.const_add polarCarrierTrivial
  convert h using 1
  · funext x
    exact polarCarrierFrame_eq_trivial_add_line x φ
  · rfl

theorem polarCarrierFrame_phi_deriv (θ φ : ℝ) :
    HasDerivAt (fun x => polarCarrierFrame θ x) (polarCarrierPhi θ φ) φ := by
  let D : (Fin 2 → ℂ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
    polarCarrierLine.toContinuousLinearMap.restrictScalars ℝ
  have hd := D.hasFDerivAt.comp_hasDerivAt φ (polarCutFrame_phi_deriv θ φ)
  have h := hd.const_add polarCarrierTrivial
  convert h using 1
  · funext x
    exact polarCarrierFrame_eq_trivial_add_line θ x
  · rfl

theorem polarCarrierFrame_adjoint_line (θ φ : ℝ) (w : Fin 2 → ℂ) :
    (polarCarrierFrame θ φ)ᴴ * polarCarrierLine w =
      Matrix.single 0 0 (spinorPair (polarCutFrame θ φ) w) := by
  ext i j
  rw [Matrix.mul_apply, Fintype.sum_sum_type]
  have h0 (k : Fin 431) : (0 : Fin 432) ≠ k.succ := Ne.symm (Fin.succ_ne_zero k)
  by_cases hi : i = 0
  · subst i
    by_cases hj : j = 0
    · subst j
      simp [polarCarrierFrame, polarCarrierLine, polarCarrierLineValue,
        Matrix.conjTranspose_apply, Fin.sum_univ_two, spinorPair]
    · obtain ⟨j, rfl⟩ := Fin.eq_succ_of_ne_zero hj
      simp [polarCarrierFrame, polarCarrierLine, polarCarrierLineValue,
        Matrix.conjTranspose_apply, h0]
  · obtain ⟨i, rfl⟩ := Fin.eq_succ_of_ne_zero hi
    by_cases hj : j = 0
    · subst j
      simp [polarCarrierFrame, polarCarrierLine, polarCarrierLineValue,
        Matrix.conjTranspose_apply, h0]
    · obtain ⟨j, rfl⟩ := Fin.eq_succ_of_ne_zero hj
      simp [polarCarrierFrame, polarCarrierLine, polarCarrierLineValue,
        Matrix.conjTranspose_apply, h0]

/-- The projected rank-432 connection in the cut frame has exactly the
sparse meridian coefficient and zero longitude coefficient. -/
theorem polarCarrierFrame_projected_coefficients (θ φ : ℝ) :
    (polarCarrierFrame θ φ)ᴴ * polarCarrierTheta θ φ =
        (-(φ * Real.sin θ) : ℝ) • berrySparseCurvatureMatrix (n := 431) ∧
      (polarCarrierFrame θ φ)ᴴ * polarCarrierPhi θ φ = 0 := by
  constructor
  · rw [polarCarrierTheta, polarCarrierFrame_adjoint_line, polarCutPair_theta,
      polarProjectedMeridian_sparse]
  · rw [polarCarrierPhi, polarCarrierFrame_adjoint_line, polarCutPair_phi]
    simp

/-- Projected angular coefficients remain skew-adjoint after any skew
ambient perturbation. -/
theorem polarCarrierFrame_perturbed_skew (θ φ : ℝ)
    (M N : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hM : Mᴴ = -M) (hN : Nᴴ = -N) :
    let U := polarCarrierFrame θ φ
    (Uᴴ * polarCarrierTheta θ φ + Uᴴ * M * U)ᴴ =
        -(Uᴴ * polarCarrierTheta θ φ + Uᴴ * M * U) ∧
      (Uᴴ * polarCarrierPhi θ φ + Uᴴ * N * U)ᴴ =
        -(Uᴴ * polarCarrierPhi θ φ + Uᴴ * N * U) := by
  have hB : (berrySparseCurvatureMatrix (n := 431))ᴴ = -berrySparseCurvatureMatrix := by
    ext i j
    by_cases h : i = j
    · subst j
      by_cases h : i = 0 <;>
        simp [berrySparseCurvatureMatrix, Matrix.conjTranspose_apply, h, ← neg_div]
    · simp [berrySparseCurvatureMatrix, Matrix.conjTranspose_apply, h, Ne.symm h]
  dsimp only
  rw [(polarCarrierFrame_projected_coefficients θ φ).1,
    (polarCarrierFrame_projected_coefficients θ φ).2]
  simp [Matrix.conjTranspose_add, Matrix.conjTranspose_smul, hB,
    polarCarrierFrame_compressed_skew θ φ M hM,
    polarCarrierFrame_compressed_skew θ φ N hN]
  abel

/-- The logarithmic derivative of the actual coordinate seam gauge. -/
theorem polarCarrierCoordinateGauge_logDeriv (θ : ℝ) :
    polarCarrierCoordinateGaugeDeriv θ * (polarCarrierCoordinateGauge θ)ᴴ =
      (2 * Real.pi * Real.sin θ : ℝ) • berrySparseCurvatureMatrix (n := 431) := by
  have hg : polarCarrierCoordinateGauge θ =
      Matrix.diagonal (fun j : Fin 432 =>
        if j = 0 then (Circle.exp (2 * Real.pi * polarCutWeight θ) : ℂ) else 1) := by
    rw [polarCarrierCoordinateGauge_eq]
    rfl
  have hz := circle_star_mul (Circle.exp (2 * Real.pi * polarCutWeight θ))
  rw [hg, Matrix.diagonal_conjTranspose]
  ext i j
  rw [Matrix.mul_diagonal]
  by_cases hi : i = 0 <;> by_cases hj : j = 0
  all_goals simp [polarCarrierCoordinateGaugeDeriv, berrySparseCurvatureMatrix,
    Matrix.diagonal_apply, hi, hj, Ne.symm, smul_eq_mul]
  simp only [Circle.coe_exp, Complex.ofReal_mul, Complex.ofReal_ofNat] at hz
  rw [Complex.star_def] at hz
  linear_combination (2 * (Real.pi : ℂ) * Complex.sin (θ : ℂ) * Complex.I / 2) * hz

/-- Every ambient perturbation with matching seam values satisfies the full
non-Abelian meridian connection gauge equation in the carrier frame. -/
theorem polarCarrierFrame_perturbed_meridian_seam (θ : ℝ)
    (M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :
    let U := polarCarrierFrame
    let g := polarCarrierCoordinateGauge θ
    (U θ (2 * Real.pi))ᴴ * polarCarrierTheta θ (2 * Real.pi) +
        (U θ (2 * Real.pi))ᴴ * M * U θ (2 * Real.pi) =
      g * ((U θ 0)ᴴ * polarCarrierTheta θ 0 + (U θ 0)ᴴ * M * U θ 0) * gᴴ -
        polarCarrierCoordinateGaugeDeriv θ * gᴴ := by
  dsimp only
  rw [(polarCarrierFrame_projected_coefficients θ (2 * Real.pi)).1,
    (polarCarrierFrame_projected_coefficients θ 0).1,
    polarCarrierFrame_compressed_seam, polarCarrierCoordinateGauge_logDeriv]
  simp
  abel

/-- The longitude coefficient transforms homogeneously at the seam. -/
theorem polarCarrierFrame_perturbed_longitude_seam (θ : ℝ)
    (M : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :
    let U := polarCarrierFrame
    let g := polarCarrierCoordinateGauge θ
    (U θ (2 * Real.pi))ᴴ * polarCarrierPhi θ (2 * Real.pi) +
        (U θ (2 * Real.pi))ᴴ * M * U θ (2 * Real.pi) =
      g * ((U θ 0)ᴴ * polarCarrierPhi θ 0 + (U θ 0)ᴴ * M * U θ 0) * gᴴ := by
  dsimp only
  rw [(polarCarrierFrame_projected_coefficients θ (2 * Real.pi)).2,
    (polarCarrierFrame_projected_coefficients θ 0).2, polarCarrierFrame_compressed_seam]
  simp

end CarrierDerivatives

/-- An alternating ambient two-form evaluated on the oriented polar frame
is independent of the longitude at each pole. -/
theorem polarAlternating_poles {V : Type*} [AddCommGroup V] [Module ℝ V]
    (Ω : (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ] V)
    (halt : ∀ x, Ω x x = 0) (φ : ℝ) :
    Ω (berryTheta_meridian 0 φ) (berryTheta_unit_longitude φ) =
        Ω (1, 0, 0) (0, 1, 0) ∧
      Ω (berryTheta_meridian Real.pi φ) (berryTheta_unit_longitude φ) =
        -Ω (1, 0, 0) (0, 1, 0) := by
  let ex : ℝ × ℝ × ℝ := (1, 0, 0)
  let ey : ℝ × ℝ × ℝ := (0, 1, 0)
  have hcross : Ω ey ex = -Ω ex ey := by
    have h := halt (ex + ey)
    simp only [map_add, LinearMap.add_apply, add_eq_zero_iff_eq_neg] at h
    have hx := halt ex
    have hy := halt ey
    simp only [hx, hy, zero_add, add_zero] at h
    exact h
  have hc : Real.cos φ ^ 2 + Real.sin φ ^ 2 = 1 := by
    linarith [Real.sin_sq_add_cos_sq φ]
  have hn : berryTheta_meridian 0 φ = Real.cos φ • ex + Real.sin φ • ey := by
    simp [berryTheta_meridian, ex, ey]
  have hs : berryTheta_meridian Real.pi φ =
      -(Real.cos φ • ex + Real.sin φ • ey) := by
    simp [berryTheta_meridian, ex, ey]
  have hl : berryTheta_unit_longitude φ = (-Real.sin φ) • ex + Real.cos φ • ey := by
    simp [berryTheta_unit_longitude, ex, ey]
  have hframe :
      Ω (Real.cos φ • ex + Real.sin φ • ey) ((-Real.sin φ) • ex + Real.cos φ • ey) =
        Ω ex ey := by
    simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply,
      smul_smul, halt, smul_zero, hcross, smul_neg, zero_add, add_zero]
    calc
      _ = (Real.cos φ ^ 2 + Real.sin φ ^ 2) • Ω ex ey := by module
      _ = Ω ex ey := by rw [hc, one_smul]
  constructor
  · rw [hn, hl]
    exact hframe
  · rw [hs, hl, map_neg, LinearMap.neg_apply, hframe]

theorem polarAlternating_pole_longitude_independent
    {V : Type*} [AddCommGroup V] [Module ℝ V]
    (Ω : (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ] V)
    (halt : ∀ x, Ω x x = 0) (φ ψ : ℝ) :
    Ω (berryTheta_meridian 0 φ) (berryTheta_unit_longitude φ) =
        Ω (berryTheta_meridian 0 ψ) (berryTheta_unit_longitude ψ) ∧
      Ω (berryTheta_meridian Real.pi φ) (berryTheta_unit_longitude φ) =
        Ω (berryTheta_meridian Real.pi ψ) (berryTheta_unit_longitude ψ) := by
  have hφ := polarAlternating_poles Ω halt φ
  have hψ := polarAlternating_poles Ω halt ψ
  exact ⟨hφ.1.trans hψ.1.symm, hφ.2.trans hψ.2.symm⟩

end CHO.BerryBundle
