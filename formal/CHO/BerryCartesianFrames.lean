module

public import CHO.BerryProjectedLift

@[expose] public section

noncomputable section
open scoped ContDiff Matrix Matrix.Norms.Frobenius Topology
namespace CHO

local instance berryCartesianFramesTopology (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _
          Matrix.frobeniusNormedAddCommGroup)))

/-- Cartesian neighborhoods of the northern and southern Berry charts. -/
def berryCartesianChart (south : Bool) : Set (ℝ × ℝ × ℝ) :=
  if south then {p | p.2.2 < 1} else {p | -1 < p.2.2}

theorem berryCartesianChart_open (south : Bool) : IsOpen (berryCartesianChart south) := by
  cases south
  · exact isOpen_lt continuous_const (by fun_prop)
  · exact isOpen_lt (by fun_prop) continuous_const

theorem berryCartesianChart_cover :
    berryCartesianSphere ⊆ ⋃ south, berryCartesianChart south := by
  intro p _
  by_cases h : -1 < p.2.2
  · exact Set.mem_iUnion.mpr ⟨false, h⟩
  · exact Set.mem_iUnion.mpr ⟨true, by change p.2.2 < 1; linarith⟩

theorem berryCartesianSphere_equation (p : ℝ × ℝ × ℝ) (hp : p ∈ berryCartesianSphere) :
    p.1 ^ 2 + p.2.1 ^ 2 + p.2.2 ^ 2 = 1 := by
  obtain ⟨v, _, rfl⟩ := hp
  have hv : ‖v.1‖ = 1 := by
    have h := v.2
    simp only [Metric.mem_sphere, dist_zero_right] at h
    exact h
  have hs := congrArg (fun r : ℝ => r ^ 2) hv
  rw [EuclideanSpace.real_norm_sq_eq] at hs
  simpa [Fin.sum_univ_three] using hs

def berryCartesianRaw (south : Bool) (p : ℝ × ℝ × ℝ) : Fin 2 → ℂ :=
  if south then blochSouth p.1 p.2.1 p.2.2 else blochNorth p.1 p.2.1 p.2.2

def berryCartesianRadicand (south : Bool) (p : ℝ × ℝ × ℝ) : ℝ :=
  if south then 2 * (1 - p.2.2) else 2 * (1 + p.2.2)

theorem berryCartesianRadicand_pos (south : Bool) (p : ℝ × ℝ × ℝ)
    (hp : p ∈ berryCartesianChart south) : 0 < berryCartesianRadicand south p := by
  cases south
  · change -1 < p.2.2 at hp
    change 0 < 2 * (1 + p.2.2)
    linarith
  · change p.2.2 < 1 at hp
    change 0 < 2 * (1 - p.2.2)
    linarith

/-- Normalized Berry eigenvectors, smoothly extended off each chart. -/
def berryCartesianSpinor (south : Bool) (p : ℝ × ℝ × ℝ) : Fin 2 → ℂ :=
  ((Real.sqrt (berryCartesianRadicand south p) : ℂ)⁻¹) • berryCartesianRaw south p

theorem berryCartesianSpinor_smooth (south : Bool) :
    ContDiffOn ℝ ∞ (berryCartesianSpinor south) (berryCartesianChart south) := by
  have hr : ContDiff ℝ ∞ (berryCartesianRaw south) := by
    have hx : ContDiff ℝ ∞ (fun p : ℝ × ℝ × ℝ => (p.1 : ℂ)) :=
      Complex.ofRealCLM.contDiff.comp contDiff_fst
    have hy : ContDiff ℝ ∞ (fun p : ℝ × ℝ × ℝ => (p.2.1 : ℂ)) :=
      Complex.ofRealCLM.contDiff.comp (contDiff_fst.comp contDiff_snd)
    have hz : ContDiff ℝ ∞ (fun p : ℝ × ℝ × ℝ => (p.2.2 : ℂ)) :=
      Complex.ofRealCLM.contDiff.comp (contDiff_snd.comp contDiff_snd)
    apply contDiff_pi.mpr
    intro i
    cases south <;> fin_cases i <;>
      simp [berryCartesianRaw, blochNorth, blochSouth] <;> fun_prop
  have hd : ContDiff ℝ ∞ (berryCartesianRadicand south) := by
    cases south
    · change ContDiff ℝ ∞ (fun p : ℝ × ℝ × ℝ => 2 * (1 + p.2.2))
      fun_prop
    · change ContDiff ℝ ∞ (fun p : ℝ × ℝ × ℝ => 2 * (1 - p.2.2))
      fun_prop
  have hs : ContDiffOn ℝ ∞
      (fun p => (Real.sqrt (berryCartesianRadicand south p) : ℂ))
      (berryCartesianChart south) :=
    Complex.ofRealCLM.contDiff.comp_contDiffOn
      (hd.contDiffOn.sqrt (fun p hp => ne_of_gt (berryCartesianRadicand_pos south p hp)))
  have hn : ∀ p ∈ berryCartesianChart south,
      (Real.sqrt (berryCartesianRadicand south p) : ℂ) ≠ 0 := by
    intro p hp
    exact_mod_cast ne_of_gt (Real.sqrt_pos.2 (berryCartesianRadicand_pos south p hp))
  exact (hs.inv hn).smul hr.contDiffOn

theorem berryCartesianSpinor_north (p : BlochSphere) :
    berryCartesianSpinor false p.1 = BerryBundle.northFrame p := by
  funext i
  simp [berryCartesianSpinor, berryCartesianRaw, berryCartesianRadicand,
    BerryBundle.northFrame, div_eq_mul_inv, mul_comm]

theorem berryCartesianSpinor_south (p : BlochSphere) :
    berryCartesianSpinor true p.1 = BerryBundle.southFrame p := by
  funext i
  simp [berryCartesianSpinor, berryCartesianRaw, berryCartesianRadicand,
    BerryBundle.southFrame, div_eq_mul_inv, mul_comm]

/-- The Berry line frame together with the 431 constant trivial lines. -/
def berryCartesianCarrierFrame (south : Bool) (p : ℝ × ℝ × ℝ) :
    Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
  BerryBundle.polarCarrierTrivial + BerryBundle.polarCarrierLine (berryCartesianSpinor south p)

theorem berryCartesianCarrierFrame_smooth (south : Bool) :
    ContDiffOn ℝ ∞ (berryCartesianCarrierFrame south) (berryCartesianChart south) := by
  let D : (Fin 2 → ℂ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
    BerryBundle.polarCarrierLine.toContinuousLinearMap.restrictScalars ℝ
  exact contDiffOn_const.add (D.contDiff.comp_contDiffOn (berryCartesianSpinor_smooth south))

/-- On the sphere, each local carrier frame is orthonormal. -/
theorem berryCartesianCarrierFrame_orthonormal (south : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart south) :
    (berryCartesianCarrierFrame south p.1)ᴴ * berryCartesianCarrierFrame south p.1 = 1 := by
  let v := berryCartesianSpinor south p.1
  have hv : (∑ i, Complex.normSq (v i)) = 1 := by
    cases south
    · rw [show v = BerryBundle.northFrame p from berryCartesianSpinor_north p]
      exact BerryBundle.northFrame_normSq_sum p hp
    · rw [show v = BerryBundle.southFrame p from berryCartesianSpinor_south p]
      exact BerryBundle.southFrame_normSq_sum p hp
  have hpair : BerryBundle.spinorPair v v = 1 := by
    have hz (z : ℂ) : star z * z = (Complex.normSq z : ℂ) := by
      rw [mul_comm, Complex.star_def, Complex.mul_conj]
    simp only [BerryBundle.spinorPair, Fin.sum_univ_two, hz, ← Complex.ofReal_add]
    exact_mod_cast (by simpa [Fin.sum_univ_two] using hv)
  ext i j
  rw [Matrix.mul_apply, Fintype.sum_sum_type]
  have h0 (k : Fin 431) : (0 : Fin 432) ≠ k.succ := Ne.symm (Fin.succ_ne_zero k)
  by_cases hi : i = 0
  · subst i
    by_cases hj : j = 0
    · subst j
      simpa [berryCartesianCarrierFrame, BerryBundle.polarCarrierLine,
        BerryBundle.polarCarrierLineValue, BerryBundle.polarCarrierTrivial,
        Matrix.conjTranspose_apply, Fin.sum_univ_two, Matrix.one_apply, h0,
        BerryBundle.spinorPair, v] using hpair
    · obtain ⟨j, rfl⟩ := Fin.eq_succ_of_ne_zero hj
      simp [berryCartesianCarrierFrame, BerryBundle.polarCarrierLine,
        BerryBundle.polarCarrierLineValue, BerryBundle.polarCarrierTrivial,
        Matrix.conjTranspose_apply, h0]
  · obtain ⟨i, rfl⟩ := Fin.eq_succ_of_ne_zero hi
    by_cases hj : j = 0
    · subst j
      simp [berryCartesianCarrierFrame, BerryBundle.polarCarrierLine,
        BerryBundle.polarCarrierLineValue, BerryBundle.polarCarrierTrivial,
        Matrix.conjTranspose_apply, h0]
    · obtain ⟨j, rfl⟩ := Fin.eq_succ_of_ne_zero hj
      simp [berryCartesianCarrierFrame, BerryBundle.polarCarrierLine,
        BerryBundle.polarCarrierLineValue, BerryBundle.polarCarrierTrivial,
        Matrix.conjTranspose_apply, Matrix.one_apply, Fin.succ_inj]

/-- The affine Cartesian extension of the global carrier projector. -/
def berryCartesianCarrierProjector (p : ℝ × ℝ × ℝ) :
    Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  Matrix.fromBlocks (blochProjector p.1 p.2.1 p.2.2) 0 0 1

/-- Every column of each local frame lies in the Berry-plus-trivial
projector eigenspace. -/
theorem berryCartesianCarrierFrame_eigen (south : Bool) (p : BlochSphere) :
    berryCartesianCarrierProjector p.1 * berryCartesianCarrierFrame south p.1 =
      berryCartesianCarrierFrame south p.1 := by
  have hv : (blochProjector p.1.1 p.1.2.1 p.1.2.2).mulVec
      (berryCartesianSpinor south p.1) = berryCartesianSpinor south p.1 := by
    cases south
    · rw [berryCartesianSpinor_north]
      exact BerryBundle.northFrame_eigen p
    · rw [berryCartesianSpinor_south]
      exact BerryBundle.southFrame_eigen p
  ext i j
  rw [Matrix.mul_apply, Fintype.sum_sum_type]
  cases i with
  | inl i =>
    by_cases hj : j = 0
    · subst j
      have h := congrFun hv i
      simpa [berryCartesianCarrierProjector, berryCartesianCarrierFrame,
        BerryBundle.polarCarrierLine, BerryBundle.polarCarrierLineValue,
        BerryBundle.polarCarrierTrivial, Matrix.mulVec, dotProduct] using h
    · simp [berryCartesianCarrierProjector, berryCartesianCarrierFrame,
        BerryBundle.polarCarrierLine, BerryBundle.polarCarrierLineValue,
        BerryBundle.polarCarrierTrivial, hj]
  | inr i =>
    simp [berryCartesianCarrierProjector, berryCartesianCarrierFrame,
      BerryBundle.polarCarrierLine, BerryBundle.polarCarrierLineValue,
      BerryBundle.polarCarrierTrivial, Matrix.one_apply, eq_comm]
    symm
    rw [Finset.sum_eq_single i]
    · simp
    · intro b _ hb
      simp [Ne.symm hb]
    · simp

/-- An isometric frame spanning a Hermitian projector of the same trace
reconstructs that projector. -/
theorem berryProjector_eq_frame
    {ι κ : Type*} [Fintype ι] [Fintype κ] [DecidableEq ι] [DecidableEq κ]
    (P : Matrix ι ι ℂ) (F : Matrix ι κ ℂ)
    (hPstar : Pᴴ = P) (hP2 : P * P = P) (hPF : P * F = F)
    (hF : Fᴴ * F = 1) (htrace : Matrix.trace P = Matrix.trace (1 : Matrix κ κ ℂ)) :
    P = F * Fᴴ := by
  let Q := F * Fᴴ
  let R := P - Q
  have hQP : Q * P = Q := by
    have h := congrArg Matrix.conjTranspose hPF
    simp only [Matrix.conjTranspose_mul, hPstar] at h
    dsimp [Q]
    rw [Matrix.mul_assoc, h]
  have hPQ : P * Q = Q := by
    dsimp [Q]
    rw [← Matrix.mul_assoc, hPF]
  have hQ2 : Q * Q = Q := by
    dsimp [Q]
    simp [Matrix.mul_assoc, ← Matrix.mul_assoc Fᴴ F, hF]
  have hRstar : Rᴴ = R := by
    simp [R, Q, Matrix.conjTranspose_sub, Matrix.conjTranspose_mul, hPstar]
  have hR2 : R * R = R := by
    dsimp [R]
    simp only [Matrix.sub_mul, Matrix.mul_sub, hP2, hPQ, hQP, hQ2]
    abel
  have htraceQ : Matrix.trace Q = Matrix.trace (1 : Matrix κ κ ℂ) := by
    dsimp [Q]
    rw [Matrix.trace_mul_comm, hF]
  have htraceR : Matrix.trace R = 0 := by
    simp [R, Matrix.trace_sub, htrace, htraceQ]
  have hn : ‖R‖ ^ 2 = 0 := by
    rw [berryFrobenius_norm_sq_trace_finite, hRstar, hR2, htraceR]
    simp
  have hR : R = 0 := norm_eq_zero.mp (sq_eq_zero_iff.mp hn)
  exact sub_eq_zero.mp hR

/-- The Cartesian carrier projector is Hermitian and idempotent on the sphere. -/
theorem berryCartesianCarrierProjector_hermitian (p : ℝ × ℝ × ℝ) :
    (berryCartesianCarrierProjector p)ᴴ = berryCartesianCarrierProjector p := by
  ext i j
  cases i with
  | inl i =>
    cases j with
    | inl j =>
      have h := congrFun (congrFun (blochProjector_hermitian p.1 p.2.1 p.2.2) i) j
      simpa [berryCartesianCarrierProjector, Matrix.conjTranspose_apply] using h
    | inr j => simp [berryCartesianCarrierProjector, Matrix.conjTranspose_apply]
  | inr i =>
    cases j <;> simp [berryCartesianCarrierProjector, Matrix.conjTranspose_apply,
      Matrix.one_apply, eq_comm]

theorem berryCartesianCarrierProjector_idempotent (p : BlochSphere) :
    berryCartesianCarrierProjector p.1 * berryCartesianCarrierProjector p.1 =
      berryCartesianCarrierProjector p.1 := by
  simp [berryCartesianCarrierProjector, Matrix.fromBlocks_multiply,
    blochProjector_idempotent _ _ _ p.2]

theorem berryCartesianCarrierProjector_trace (p : ℝ × ℝ × ℝ) :
    Matrix.trace (berryCartesianCarrierProjector p) =
      Matrix.trace (1 : Matrix (Fin 432) (Fin 432) ℂ) := by
  have h := blochProjector_trace p.1 p.2.1 p.2.2
  simp only [Matrix.trace, Matrix.diag_apply, Fin.sum_univ_two] at h
  simp [berryCartesianCarrierProjector, Matrix.trace, Fintype.sum_sum_type,
    Matrix.diag]
  rw [h]
  norm_num

theorem berryCartesianCarrierFrame_projector (south : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart south) :
    berryCartesianCarrierFrame south p.1 * (berryCartesianCarrierFrame south p.1)ᴴ =
      berryCartesianCarrierProjector p.1 := by
  symm
  exact berryProjector_eq_frame _ _ (berryCartesianCarrierProjector_hermitian _)
    (berryCartesianCarrierProjector_idempotent p)
    (berryCartesianCarrierFrame_eigen south p)
    (berryCartesianCarrierFrame_orthonormal south p hp)
    (berryCartesianCarrierProjector_trace _)

theorem berryCartesianCarrierFrame_projector_on_sphere (south : Bool)
    (p : ℝ × ℝ × ℝ) (hp : p ∈ berryCartesianSphere)
    (hc : p ∈ berryCartesianChart south) :
    berryCartesianCarrierFrame south p * (berryCartesianCarrierFrame south p)ᴴ =
      berryCartesianCarrierProjector p :=
  berryCartesianCarrierFrame_projector south ⟨p, berryCartesianSphere_equation p hp⟩ hc

/-- Two orthonormal frames of the same ambient projector differ by a
unitary matrix, constructed by their inner products. -/
theorem berryCarrierFrames_unitary_change
    {ι κ : Type*} [Fintype ι] [Fintype κ] [DecidableEq κ]
    (F G : Matrix ι κ ℂ) (hF : Fᴴ * F = 1) (hG : Gᴴ * G = 1)
    (hprojector : F * Fᴴ = G * Gᴴ) :
    G = F * (Fᴴ * G) ∧ (Fᴴ * G) * (Fᴴ * G)ᴴ = 1 := by
  constructor
  · calc
      G = G * (Gᴴ * G) := by rw [hG, Matrix.mul_one]
      _ = (G * Gᴴ) * G := by rw [Matrix.mul_assoc]
      _ = (F * Fᴴ) * G := by rw [hprojector]
      _ = F * (Fᴴ * G) := by rw [Matrix.mul_assoc]
  · simp only [Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose,
      Matrix.mul_assoc]
    rw [← Matrix.mul_assoc G Gᴴ, ← hprojector]
    simp [Matrix.mul_assoc, hF]

/-- The Cartesian chart frame and the polar cut frame are related by a
unitary carrier change wherever that chart contains the point. -/
theorem berryCartesianCarrierFrame_polar_change (south : Bool) (θ φ : ℝ)
    (hc : berryTheta_sphere θ φ ∈ berryCartesianChart south) :
    let F := berryCartesianCarrierFrame south (berryTheta_sphere θ φ)
    let G := BerryBundle.polarCarrierFrame θ φ
    G = F * (Fᴴ * G) ∧ (Fᴴ * G) * (Fᴴ * G)ᴴ = 1 := by
  let p := berryTheta_sphere θ φ
  let q : BlochSphere := ⟨p, berryCartesianSphere_equation p
    (berryTheta_sphere_mem_cartesian θ φ)⟩
  have hF := berryCartesianCarrierFrame_orthonormal south q hc
  have hG := BerryBundle.polarCarrierFrame_orthonormal θ φ
  have hP := berryCartesianCarrierFrame_projector south q hc
  have hPpolar := berryCarrierProjector_polar θ φ
  have heq : berryCartesianCarrierProjector p =
      berryCarrierProjector (berrySphericalUnit θ φ) := by
    simp [berryCartesianCarrierProjector, berryCarrierProjector, p,
      ← berrySphericalUnit_eq_berryTheta_sphere]
  exact berryCarrierFrames_unitary_change _ _ hF hG (hP.trans (heq.trans hPpolar))

/-- The normalized north-to-south Berry phase acts only on the line factor. -/
def berryCartesianCarrierGauge (p : BlochSphere) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => if i = 0 then BerryBundle.phase p else 1

theorem berryCartesianCarrierGauge_unitary (p : BlochSphere)
    (hp : p ∈ BerryBundle.north ∩ BerryBundle.south) :
    berryCartesianCarrierGauge p * (berryCartesianCarrierGauge p)ᴴ = 1 := by
  rw [berryCartesianCarrierGauge, Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
  ext i j
  by_cases hij : i = j
  · subst j
    by_cases hi : i = 0
    · subst i
      simpa using BerryBundle.phase_unit p hp
    · simp [hi]
  · simp [hij]

/-- The two smooth frames have exactly the Berry bundle transition on their
overlap, with the trivial lines fixed. -/
theorem berryCartesianCarrierFrame_overlap (p : BlochSphere)
    (hp : p ∈ BerryBundle.north ∩ BerryBundle.south) :
    berryCartesianCarrierFrame false p.1 =
      berryCartesianCarrierFrame true p.1 * berryCartesianCarrierGauge p := by
  have h := BerryBundle.frames_overlap p hp
  ext i j
  rw [berryCartesianCarrierGauge, Matrix.mul_diagonal]
  cases i with
  | inl i =>
    by_cases hj : j = 0
    · subst j
      have hi := congrFun h i
      simpa [berryCartesianCarrierFrame, BerryBundle.polarCarrierLine,
        BerryBundle.polarCarrierLineValue, BerryBundle.polarCarrierTrivial,
        berryCartesianSpinor_north, berryCartesianSpinor_south, mul_comm] using hi
    · simp [berryCartesianCarrierFrame, BerryBundle.polarCarrierLine,
        BerryBundle.polarCarrierLineValue, BerryBundle.polarCarrierTrivial, hj]
  | inr i =>
    by_cases hj : j = 0
    · subst j
      simp [berryCartesianCarrierFrame, BerryBundle.polarCarrierLine,
        BerryBundle.polarCarrierLineValue, BerryBundle.polarCarrierTrivial,
        Ne.symm (Fin.succ_ne_zero i)]
    · simp [berryCartesianCarrierFrame, BerryBundle.polarCarrierLine,
        BerryBundle.polarCarrierLineValue, BerryBundle.polarCarrierTrivial, hj]

/-- Smooth local carrier one-forms with the tensorial Berry transition yield
a global projected connection and the conditional strict energy bound.
They represent the difference from the projected reference connection. -/
theorem berryCartesianFrame_transport_and_bound
    (D : Bool → (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
    Matrix (Fin 432) (Fin 432) ℂ)
    (hsmooth : ∀ b, ContDiffOn ℝ ∞ (D b) (berryCartesianChart b))
    (hskew : ∀ b p, p ∈ berryCartesianSphere → p ∈ berryCartesianChart b → ∀ v,
    (D b p v)ᴴ = -D b p v)
    (htransition : ∀ (p : BlochSphere), p ∈ BerryBundle.north ∩ BerryBundle.south →
    ∀ v, D false p.1 v =
      (berryCartesianCarrierGauge p)ᴴ * D true p.1 v * berryCartesianCarrierGauge p) :
    ∃ A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
    ContDiff ℝ ∞ A ∧ (∀ x v, (A x v)ᴴ = -A x v) ∧
    (∀ b θ φ, berryTheta_sphere θ φ ∈ berryCartesianChart b →
      berryProjectedPolarMeridian A φ θ =
        berryProjectedPolarMeridian
          (fun x => berryLocalFrameLift (berryCartesianCarrierFrame b x) (D b x)) φ θ ∧
      berryProjectedPolarLongitude A φ θ =
        berryProjectedPolarLongitude
          (fun x => berryLocalFrameLift (berryCartesianCarrierFrame b x) (D b x)) φ θ) ∧
    ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2)
        (Set.Icc (-1 : ℝ) (2 * Real.pi + 1) ×ˢ Set.Icc (0 : ℝ) Real.pi) ∧
      (∀ φ ∈ Set.Icc (-1 : ℝ) (2 * Real.pi + 1), p φ 0 = 1 ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
          HasDerivAt (p φ) (-(berryProjectedPolarMeridian A φ θ * p φ θ)) θ) ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1)) ∧
      ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
          Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
        Real.pi + Real.pi * (431 / 432) <
          ∫ v, berryAmbientDensity
            (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v
              ∂berryRoundArea) := by
  let B b x := berryLocalFrameLift (berryCartesianCarrierFrame b x) (D b x)
  have hB (b : Bool) : ContDiffOn ℝ ∞ (B b) (berryCartesianChart b) :=
    berryLocalFrameLift_smoothOn _ _ (berryCartesianCarrierFrame_smooth b) (hsmooth b)
  have hoverlap (p : BlochSphere) (hp : p ∈ BerryBundle.north ∩ BerryBundle.south) :
      B false p.1 = B true p.1 := by
    have hD : D false p.1 = berryLocalFrameLift (berryCartesianCarrierGauge p)ᴴ
        (D true p.1) := by
      apply ContinuousLinearMap.ext
      intro v
      simpa [berryLocalFrameLift_apply] using htransition p hp v
    dsimp [B]
    rw [hD, berryCartesianCarrierFrame_overlap p hp]
    apply ContinuousLinearMap.ext
    intro v
    exact berryLocalFrameLift_unitary_change _ _ _ v (berryCartesianCarrierGauge_unitary p hp)
  have hcompat (i j : Bool) (θ φ : ℝ)
      (hi : berryTheta_sphere θ φ ∈ berryCartesianChart i)
      (hj : berryTheta_sphere θ φ ∈ berryCartesianChart j) :
      berryProjectedPolarMeridian (B i) φ θ = berryProjectedPolarMeridian (B j) φ θ ∧
      berryProjectedPolarLongitude (B i) φ θ = berryProjectedPolarLongitude (B j) φ θ := by
    cases i <;> cases j
    · exact ⟨rfl, rfl⟩
    · let q : BlochSphere := ⟨berryTheta_sphere θ φ,
        berryCartesianSphere_equation _ (berryTheta_sphere_mem_cartesian θ φ)⟩
      have hq : q ∈ BerryBundle.north ∩ BerryBundle.south := ⟨hi, hj⟩
      have h := hoverlap q hq
      change B false (berryTheta_sphere θ φ) = B true (berryTheta_sphere θ φ) at h
      simp [berryProjectedPolarMeridian, berryProjectedPolarLongitude, h]
    · let q : BlochSphere := ⟨berryTheta_sphere θ φ,
        berryCartesianSphere_equation _ (berryTheta_sphere_mem_cartesian θ φ)⟩
      have hq : q ∈ BerryBundle.north ∩ BerryBundle.south := ⟨hj, hi⟩
      have h := hoverlap q hq
      change B false (berryTheta_sphere θ φ) = B true (berryTheta_sphere θ φ) at h
      simp [berryProjectedPolarMeridian, berryProjectedPolarLongitude, h]
    · exact ⟨rfl, rfl⟩
  have hunitary (b : Bool) (θ φ : ℝ)
    (hb : berryTheta_sphere θ φ ∈ berryCartesianChart b) :
    (let F := BerryBundle.polarCarrierFrame θ φ
     let M := B b (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
     (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F)) ∧
    (let F := BerryBundle.polarCarrierFrame θ φ
     let M := B b (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
     (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F)) := by
    have hs (v : ℝ × ℝ × ℝ) : (B b (berryTheta_sphere θ φ) v)ᴴ =
      -B b (berryTheta_sphere θ φ) v :=
    berryLocalFrameLift_skew _ _ _
      (hskew b _ (berryTheta_sphere_mem_cartesian θ φ) hb v)
    constructor <;> dsimp only <;>
    simp [Matrix.conjTranspose_mul, Matrix.mul_assoc, hs]
  exact berryProjected_compatible_local_transport_and_bound berryCartesianChart
    berryCartesianChart_open berryCartesianChart_cover B hB hcompat hunitary

end CHO
