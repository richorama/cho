module

public import CHO.BerryCartesianFrames

@[expose] public section

noncomputable section
open scoped ContDiff Matrix Matrix.Norms.Frobenius Topology
namespace CHO

local instance berryCartesianCoordinatesTopology (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _
          Matrix.frobeniusNormedAddCommGroup)))

/-- Stereographic coordinates on the Cartesian north and south neighborhoods. -/
def berryStereographicDenominator (south : Bool) (p : ℝ × ℝ × ℝ) : ℝ :=
  if south then 1 - p.2.2 else 1 + p.2.2

def berryStereographicCoordinates (south : Bool) (p : ℝ × ℝ × ℝ) : ℝ × ℝ :=
  (p.1 / berryStereographicDenominator south p,
    p.2.1 / berryStereographicDenominator south p)

theorem berryStereographicDenominator_pos (south : Bool) (p : ℝ × ℝ × ℝ)
    (hp : p ∈ berryCartesianChart south) : 0 < berryStereographicDenominator south p := by
  have h := berryCartesianRadicand_pos south p hp
  cases south <;> dsimp [berryCartesianRadicand, berryStereographicDenominator] at h ⊢ <;>
    linarith

theorem berryStereographicCoordinates_smooth (south : Bool) :
    ContDiffOn ℝ ∞ (berryStereographicCoordinates south) (berryCartesianChart south) := by
  have hd : ContDiff ℝ ∞ (berryStereographicDenominator south) := by
    cases south
    · change ContDiff ℝ ∞ (fun p : ℝ × ℝ × ℝ => 1 + p.2.2)
      fun_prop
    · change ContDiff ℝ ∞ (fun p : ℝ × ℝ × ℝ => 1 - p.2.2)
      fun_prop
  have hn : ∀ p ∈ berryCartesianChart south, berryStereographicDenominator south p ≠ 0 :=
    fun p hp => ne_of_gt (berryStereographicDenominator_pos south p hp)
  exact (contDiff_fst.contDiffOn.div hd.contDiffOn hn).prodMk
    ((contDiff_fst.comp contDiff_snd).contDiffOn.div hd.contDiffOn hn)

/-- The inverse stereographic map, landing on the Cartesian unit sphere. -/
def berryStereographicInverse (south : Bool) (u : ℝ × ℝ) : ℝ × ℝ × ℝ :=
  let d := 1 + u.1 ^ 2 + u.2 ^ 2
  (2 * u.1 / d, 2 * u.2 / d,
    if south then (u.1 ^ 2 + u.2 ^ 2 - 1) / d else (1 - u.1 ^ 2 - u.2 ^ 2) / d)

theorem berryStereographicInverse_equation (south : Bool) (u : ℝ × ℝ) :
    (berryStereographicInverse south u).1 ^ 2 +
      (berryStereographicInverse south u).2.1 ^ 2 +
      (berryStereographicInverse south u).2.2 ^ 2 = 1 := by
  have hd : 1 + u.1 ^ 2 + u.2 ^ 2 ≠ 0 := by positivity
  cases south <;> dsimp [berryStereographicInverse] <;> field_simp <;> ring

theorem berryStereographicInverse_mem_chart (south : Bool) (u : ℝ × ℝ) :
    berryStereographicInverse south u ∈ berryCartesianChart south := by
  have hd : 0 < 1 + u.1 ^ 2 + u.2 ^ 2 := by positivity
  cases south
  · change -1 < (1 - u.1 ^ 2 - u.2 ^ 2) / (1 + u.1 ^ 2 + u.2 ^ 2)
    rw [lt_div_iff₀ hd]
    nlinarith
  · change (u.1 ^ 2 + u.2 ^ 2 - 1) / (1 + u.1 ^ 2 + u.2 ^ 2) < 1
    rw [div_lt_iff₀ hd]
    nlinarith

theorem berryStereographicCoordinates_inverse (south : Bool) (u : ℝ × ℝ) :
    berryStereographicCoordinates south (berryStereographicInverse south u) = u := by
  have hd : 1 + u.1 ^ 2 + u.2 ^ 2 ≠ 0 := by positivity
  cases south <;> apply Prod.ext <;>
    dsimp [berryStereographicCoordinates, berryStereographicDenominator,
      berryStereographicInverse] <;>
    field_simp <;> ring

theorem berryStereographicInverse_coordinates (south : Bool) (p : BlochSphere)
    (hchart : p.1 ∈ berryCartesianChart south) :
    berryStereographicInverse south (berryStereographicCoordinates south p.1) = p.1 := by
  have hd : berryStereographicDenominator south p.1 ≠ 0 :=
    ne_of_gt (berryStereographicDenominator_pos south p.1 hchart)
  cases south <;> rcases p with ⟨⟨x, y, z⟩, hp⟩
  · change 1 + z ≠ 0 at hd
    change x ^ 2 + y ^ 2 + z ^ 2 = 1 at hp
    have hq : 1 + (x / (1 + z)) ^ 2 + (y / (1 + z)) ^ 2 ≠ 0 := by positivity
    apply Prod.ext
    · dsimp [berryStereographicInverse, berryStereographicCoordinates,
        berryStereographicDenominator]
      field_simp
      linear_combination -x * hp
    · apply Prod.ext
      · dsimp [berryStereographicInverse, berryStereographicCoordinates,
          berryStereographicDenominator]
        field_simp
        linear_combination -y * hp
      · dsimp [berryStereographicInverse, berryStereographicCoordinates,
          berryStereographicDenominator]
        field_simp
        nlinarith [hp]
  · change 1 - z ≠ 0 at hd
    change x ^ 2 + y ^ 2 + z ^ 2 = 1 at hp
    have hq : 1 + (x / (1 - z)) ^ 2 + (y / (1 - z)) ^ 2 ≠ 0 := by positivity
    apply Prod.ext
    · dsimp [berryStereographicInverse, berryStereographicCoordinates,
        berryStereographicDenominator]
      field_simp
      linear_combination -x * hp
    · apply Prod.ext
      · dsimp [berryStereographicInverse, berryStereographicCoordinates,
          berryStereographicDenominator]
        field_simp
        linear_combination -y * hp
      · dsimp [berryStereographicInverse, berryStereographicCoordinates,
          berryStereographicDenominator]
        field_simp
        nlinarith [hp]

theorem berryCartesianSphere_of_equation (p : ℝ × ℝ × ℝ)
    (hp : p.1 ^ 2 + p.2.1 ^ 2 + p.2.2 ^ 2 = 1) : p ∈ berryCartesianSphere := by
  let v : EuclideanSpace ℝ (Fin 3) := WithLp.toLp 2 ![p.1, p.2.1, p.2.2]
  have hv : ‖v‖ = 1 := by
    have hs : ‖v‖ ^ 2 = 1 := by
      rw [EuclideanSpace.real_norm_sq_eq]
      simpa [v, Fin.sum_univ_three] using hp
    nlinarith [norm_nonneg v]
  refine ⟨⟨v, ?_⟩, Set.mem_univ _, ?_⟩
  · simpa [Metric.mem_sphere, dist_zero_right] using hv
  · simp [v]

theorem berryStereographicInverse_smooth (south : Bool) :
    ContDiff ℝ ∞ (berryStereographicInverse south) := by
  have hd : ContDiff ℝ ∞ (fun u : ℝ × ℝ => 1 + u.1 ^ 2 + u.2 ^ 2) := by fun_prop
  have hn : ∀ u : ℝ × ℝ, 1 + u.1 ^ 2 + u.2 ^ 2 ≠ 0 := by intro u; positivity
  have hx : ContDiff ℝ ∞ (fun u : ℝ × ℝ => 2 * u.1 / (1 + u.1 ^ 2 + u.2 ^ 2)) :=
    (contDiff_const.mul contDiff_fst).div hd hn
  have hy : ContDiff ℝ ∞ (fun u : ℝ × ℝ => 2 * u.2 / (1 + u.1 ^ 2 + u.2 ^ 2)) :=
    (contDiff_const.mul contDiff_snd).div hd hn
  cases south
  · have hz : ContDiff ℝ ∞ (fun u : ℝ × ℝ =>
        (1 - u.1 ^ 2 - u.2 ^ 2) / (1 + u.1 ^ 2 + u.2 ^ 2)) := by
      apply ContDiff.div _ hd hn
      fun_prop
    exact hx.prodMk (hy.prodMk hz)
  · have hz : ContDiff ℝ ∞ (fun u : ℝ × ℝ =>
        (u.1 ^ 2 + u.2 ^ 2 - 1) / (1 + u.1 ^ 2 + u.2 ^ 2)) := by
      apply ContDiff.div _ hd hn
      fun_prop
    exact hx.prodMk (hy.prodMk hz)

/-- Euclidean pairing with a Cartesian vector, as a real-linear functional. -/
def berryCartesianDot (p : ℝ × ℝ × ℝ) : (ℝ × ℝ × ℝ) →L[ℝ] ℝ :=
  p.1 • (ContinuousLinearMap.fst ℝ ℝ (ℝ × ℝ)) +
    p.2.1 • ((ContinuousLinearMap.fst ℝ ℝ ℝ).comp
      (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ))) +
    p.2.2 • ((ContinuousLinearMap.snd ℝ ℝ ℝ).comp
      (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ)))

theorem berryCartesianDot_apply (p v : ℝ × ℝ × ℝ) :
    berryCartesianDot p v = p.1 * v.1 + p.2.1 * v.2.1 + p.2.2 * v.2.2 := by
  simp [berryCartesianDot, ContinuousLinearMap.comp_apply, smul_eq_mul]

theorem berryCartesianDot_smooth : ContDiff ℝ ∞ berryCartesianDot := by
  unfold berryCartesianDot
  fun_prop

/-- Every tangent vector is the velocity of a local curve on the sphere. -/
theorem berryCartesian_tangent_curve (p v : ℝ × ℝ × ℝ) (hp : p ∈ berryCartesianSphere)
    (hv : berryCartesianDot p v = 0) :
    ∃ c : ℝ → ℝ × ℝ × ℝ, c 0 = p ∧ HasDerivAt c v 0 ∧
      ∀ᶠ t in 𝓝 (0 : ℝ), c t ∈ berryCartesianSphere := by
  let q : ℝ → ℝ × ℝ × ℝ := fun t => p + t • v
  let s : ℝ → ℝ := fun t => (q t).1 ^ 2 + (q t).2.1 ^ 2 + (q t).2.2 ^ 2
  let c : ℝ → ℝ × ℝ × ℝ := fun t => (Real.sqrt (s t))⁻¹ • q t
  have hq : HasDerivAt q v 0 := by
    simpa [q] using (((hasDerivAt_id (0 : ℝ)).smul_const v).const_add p)
  have hs0 : s 0 = 1 := by simpa [s, q] using berryCartesianSphere_equation p hp
  have hs : HasDerivAt s 0 0 := by
    have h (x y : ℝ) : HasDerivAt (fun t : ℝ => (x + t * y) ^ 2) (2 * x * y) 0 := by
      convert (((hasDerivAt_id (0 : ℝ)).mul_const y).const_add x).pow 2 using 1
      · rfl
      · simp [mul_assoc]
    have he : 2 * p.1 * v.1 + 2 * p.2.1 * v.2.1 + 2 * p.2.2 * v.2.2 = 0 := by
      rw [berryCartesianDot_apply] at hv
      linear_combination 2 * hv
    have hsum := ((h p.1 v.1).add (h p.2.1 v.2.1)).add (h p.2.2 v.2.2)
    rw [he] at hsum
    exact hsum
  have hroot := hs.sqrt (by rw [hs0]; norm_num)
  have hinv := hroot.inv (by rw [hs0]; simp)
  refine ⟨c, by simp [c, hs0, q], ?_, ?_⟩
  · convert hinv.smul hq using 1
    simp [hs0]
  · have hpos : ∀ᶠ t in 𝓝 (0 : ℝ), 0 < s t :=
      hs.continuousAt.eventually (lt_mem_nhds (show 0 < s 0 by rw [hs0]; norm_num))
    filter_upwards [hpos] with t ht
    apply berryCartesianSphere_of_equation
    change ((Real.sqrt (s t))⁻¹ * (q t).1) ^ 2 +
      ((Real.sqrt (s t))⁻¹ * (q t).2.1) ^ 2 +
      ((Real.sqrt (s t))⁻¹ * (q t).2.2) ^ 2 = 1
    simp only [mul_pow, inv_pow, ← mul_add, Real.sq_sqrt ht.le]
    exact inv_mul_cancel₀ (ne_of_gt ht)

/-- The derivative of the inverse chart sends a chart direction to a tangent vector. -/
theorem berryStereographicInverse_fderiv_tangent (b : Bool) (x w : ℝ × ℝ) :
    berryCartesianDot (berryStereographicInverse b x)
      (fderiv ℝ (berryStereographicInverse b) x w) = 0 := by
  let g := berryStereographicInverse b
  let c : ℝ → ℝ × ℝ × ℝ := fun t => g (x + t • w)
  have hc : HasDerivAt c (fderiv ℝ g x w) 0 := by
    have hd : HasFDerivAt g (fderiv ℝ g x) (x + (0 : ℝ) • w) := by
      simpa [g] using ((berryStereographicInverse_smooth b).differentiable (by simp) x).hasFDerivAt
    have hline : HasDerivAt (fun t : ℝ => x + t • w) w 0 := by
      simpa using ((hasDerivAt_id (0 : ℝ)).smul_const w).const_add x
    exact hd.comp_hasDerivAt 0 hline
  let dx := fderiv ℝ g x w
  let L₁ := ContinuousLinearMap.fst ℝ ℝ (ℝ × ℝ)
  let L₂ := (ContinuousLinearMap.fst ℝ ℝ ℝ).comp (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ))
  let L₃ := (ContinuousLinearMap.snd ℝ ℝ ℝ).comp (ContinuousLinearMap.snd ℝ ℝ (ℝ × ℝ))
  have h₁ : HasDerivAt (fun t => (c t).1) dx.1 0 :=
    L₁.hasFDerivAt.comp_hasDerivAt 0 hc
  have h₂ : HasDerivAt (fun t => (c t).2.1) dx.2.1 0 :=
    L₂.hasFDerivAt.comp_hasDerivAt 0 hc
  have h₃ : HasDerivAt (fun t => (c t).2.2) dx.2.2 0 :=
    L₃.hasFDerivAt.comp_hasDerivAt 0 hc
  have h := ((h₁.pow 2).add (h₂.pow 2)).add (h₃.pow 2)
  have he : ((fun t => (c t).1) ^ 2 + (fun t => (c t).2.1) ^ 2 +
      (fun t => (c t).2.2) ^ 2) = fun _ => (1 : ℝ) :=
    funext fun t => berryStereographicInverse_equation b (x + t • w)
  rw [he] at h
  have hz := h.unique (hasDerivAt_const (0 : ℝ) (1 : ℝ))
  rw [berryCartesianDot_apply]
  simp [c, dx] at hz
  change (g x).1 * (fderiv ℝ g x w).1 + (g x).2.1 * (fderiv ℝ g x w).2.1 +
    (g x).2.2 * (fderiv ℝ g x w).2.2 = 0
  linear_combination hz / 2

/-- The chart and inverse differentials cancel on any chart direction. -/
theorem berryStereographicCoordinates_fderiv_inverse (b : Bool) (x w : ℝ × ℝ) :
    fderiv ℝ (berryStereographicCoordinates b) (berryStereographicInverse b x)
      (fderiv ℝ (berryStereographicInverse b) x w) = w := by
  have hfc := (berryStereographicCoordinates_smooth b).contDiffAt
    ((berryCartesianChart_open b).mem_nhds (berryStereographicInverse_mem_chart b x))
  have hf := hfc.differentiableAt (by simp)
  have hg := (berryStereographicInverse_smooth b).differentiable (by simp) x
  have h := fderiv_comp x hf hg
  rw [show berryStereographicCoordinates b ∘ berryStereographicInverse b = id from
    funext (berryStereographicCoordinates_inverse b), fderiv_id] at h
  exact (congrArg (fun L : (ℝ × ℝ) →L[ℝ] (ℝ × ℝ) => L w) h).symm

/-- The inverse and chart differentials cancel on sphere tangent vectors. -/
theorem berryStereographicInverse_fderiv_coordinates (b : Bool)
    (p : BlochSphere) (hp : p.1 ∈ berryCartesianChart b) (v : ℝ × ℝ × ℝ)
    (hv : berryCartesianDot p.1 v = 0) :
    fderiv ℝ (berryStereographicInverse b) (berryStereographicCoordinates b p.1)
      (fderiv ℝ (berryStereographicCoordinates b) p.1 v) = v := by
  obtain ⟨c, h0, hc, hcs⟩ :=
    berryCartesian_tangent_curve p.1 v (berryCartesianSphere_of_equation _ p.2) hv
  have hcp : ∀ᶠ t in 𝓝 (0 : ℝ), c t ∈ berryCartesianChart b :=
    hc.continuousAt.eventually ((berryCartesianChart_open b).mem_nhds (h0 ▸ hp))
  have hf := ((berryStereographicCoordinates_smooth b).contDiffAt
    ((berryCartesianChart_open b).mem_nhds hp)).differentiableAt (by simp)
  rw [← h0] at hf
  have h := ((berryStereographicInverse_smooth b).differentiable (by simp) _).hasFDerivAt
    |>.comp_hasDerivAt 0 (hf.hasFDerivAt.comp_hasDerivAt 0 hc)
  have he : c =ᶠ[𝓝 (0 : ℝ)] berryStereographicInverse b ∘ (berryStereographicCoordinates b ∘ c) := by
    filter_upwards [hcs, hcp] with t ht ht'
    exact (berryStereographicInverse_coordinates b
      ⟨c t, berryCartesianSphere_equation _ ht⟩ ht').symm
  simpa only [Function.comp_apply, h0] using (h.congr_of_eventuallyEq he).unique hc

/- The mixed frame product is a smooth extension of the overlap gauge;
its normal derivative is irrelevant to the connection formula. -/
def berryCartesianOverlapGauge (p : ℝ × ℝ × ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  (berryCartesianCarrierFrame true p)ᴴ * berryCartesianCarrierFrame false p

theorem berryCartesianOverlapGauge_eq (p : BlochSphere)
    (hp : p ∈ BerryBundle.north ∩ BerryBundle.south) :
    berryCartesianOverlapGauge p.1 = berryCartesianCarrierGauge p := by
  have hS := berryCartesianCarrierFrame_orthonormal true p hp.2
  rw [berryCartesianOverlapGauge, berryCartesianCarrierFrame_overlap p hp,
    ← Matrix.mul_assoc, hS, Matrix.one_mul]

private def berryFrameAdjoint {ι κ : Type*} [Fintype ι] [Fintype κ] :
    Matrix ι κ ℂ →L[ℝ] Matrix κ ι ℂ :=
  (show Matrix ι κ ℂ →ₗ[ℝ] Matrix κ ι ℂ from
    { toFun := Matrix.conjTranspose
      map_add' := Matrix.conjTranspose_add
      map_smul' := by intro c M; simp }).toContinuousLinearMap

def berryFrameMul {ι κ ν : Type*} [Fintype ι] [Fintype κ] [Fintype ν] :
    Matrix ι κ ℂ →L[ℝ] Matrix κ ν ℂ →L[ℝ] Matrix ι ν ℂ :=
  (LinearMap.toContinuousLinearMap.comp (mulLinearMap ℝ)).toContinuousLinearMap

theorem berryCartesianOverlapGauge_smooth :
    ContDiffOn ℝ ∞ berryCartesianOverlapGauge
      (berryCartesianChart false ∩ berryCartesianChart true) := by
  have hs : ContDiffOn ℝ ∞ (fun p => (berryCartesianCarrierFrame true p)ᴴ)
      (berryCartesianChart false ∩ berryCartesianChart true) :=
    berryFrameAdjoint.contDiff.comp_contDiffOn
    ((berryCartesianCarrierFrame_smooth true).mono Set.inter_subset_right)
  exact (berryFrameMul.contDiff.comp_contDiffOn hs).clm_apply
    ((berryCartesianCarrierFrame_smooth false).mono Set.inter_subset_left)

/-- The projected reference connection in a stereographic chart, `Fᴴ dF`. -/
def berryStereographicReferenceFrame (b : Bool) (x : ℝ × ℝ) :
    Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ :=
  berryCartesianCarrierFrame b (berryStereographicInverse b x)

theorem berryStereographicReferenceFrame_smooth (b : Bool) :
    ContDiff ℝ ∞ (berryStereographicReferenceFrame b) :=
  contDiffOn_univ.mp ((berryCartesianCarrierFrame_smooth b).comp
    (berryStereographicInverse_smooth b).contDiffOn
    (fun x _ => berryStereographicInverse_mem_chart b x))

def berryStereographicReference (b : Bool) (x : ℝ × ℝ) :
    (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
  (berryFrameMul (berryStereographicReferenceFrame b x)ᴴ).comp
    (fderiv ℝ (berryStereographicReferenceFrame b) x)

theorem berryStereographicReference_smooth (b : Bool) :
    ContDiff ℝ ∞ (berryStereographicReference b) := by
  have h := berryStereographicReferenceFrame_smooth b
  exact ((berryFrameMul.contDiff.comp berryFrameAdjoint.contDiff).comp h).clm_comp
    (h.fderiv_right (by simp))

theorem berryStereographicReference_skew (b : Bool) (x w : ℝ × ℝ) :
    (berryStereographicReference b x w)ᴴ = -berryStereographicReference b x w := by
  let F := berryStereographicReferenceFrame b
  let c : ℝ → ℝ × ℝ := fun t => x + t • w
  have hc : HasDerivAt c w 0 := by
    simpa [c] using ((hasDerivAt_id (0 : ℝ)).smul_const w).const_add x
  have hc0 : c 0 = x := by simp [c]
  have hf := ((berryStereographicReferenceFrame_smooth b).differentiable (by simp) x).hasFDerivAt
  rw [← hc0] at hf
  have hd : HasDerivAt (fun t => F (c t)) (fderiv ℝ F x w) 0 := by
    simpa only [Function.comp_def, hc0, F] using hf.comp_hasDerivAt 0 hc
  have hunit (t : ℝ) : (F (c t))ᴴ * F (c t) = 1 :=
    berryCartesianCarrierFrame_orthonormal b
      ⟨berryStereographicInverse b (c t), berryStereographicInverse_equation b (c t)⟩
      (berryStereographicInverse_mem_chart b (c t))
  have hz := berryMatrix_deriv_orthonormal _ _ 0 hd hunit
  rw [hc0] at hz
  change ((F x)ᴴ * fderiv ℝ F x w)ᴴ = -((F x)ᴴ * fderiv ℝ F x w)
  rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose]
  exact eq_neg_of_add_eq_zero_left hz

/-- Evaluating the chart reference on a sphere tangent vector agrees
with differentiating the Cartesian frame in that vector. -/
theorem berryStereographicReference_tangent (b : Bool) (p : BlochSphere)
    (hp : p.1 ∈ berryCartesianChart b) (v : ℝ × ℝ × ℝ)
    (hv : berryCartesianDot p.1 v = 0) :
    berryStereographicReference b (berryStereographicCoordinates b p.1)
        (fderiv ℝ (berryStereographicCoordinates b) p.1 v) =
      (berryCartesianCarrierFrame b p.1)ᴴ * fderiv ℝ (berryCartesianCarrierFrame b) p.1 v := by
  have hi := berryStereographicInverse_coordinates b p hp
  have hF := ((berryCartesianCarrierFrame_smooth b).contDiffAt
    ((berryCartesianChart_open b).mem_nhds hp)).differentiableAt (by simp)
  have hg := (berryStereographicInverse_smooth b).differentiable (by simp)
    (berryStereographicCoordinates b p.1)
  rw [← hi] at hF
  have hd := fderiv_comp _ hF hg
  change (berryCartesianCarrierFrame b
      (berryStereographicInverse b (berryStereographicCoordinates b p.1)))ᴴ *
    (fderiv ℝ (berryCartesianCarrierFrame b ∘ berryStereographicInverse b)
      (berryStereographicCoordinates b p.1))
      (fderiv ℝ (berryStereographicCoordinates b) p.1 v) = _
  rw [hd, ContinuousLinearMap.comp_apply, berryStereographicInverse_fderiv_coordinates b p hp v hv,
    hi]

/-- The projected reference satisfies the inhomogeneous connection law
on the actual Berry overlap. Only the gauge derivative along the sphere enters. -/
theorem berryStereographicReference_overlap (p : BlochSphere)
    (hp : p ∈ BerryBundle.north ∩ BerryBundle.south) (v : ℝ × ℝ × ℝ)
    (hv : berryCartesianDot p.1 v = 0) :
    berryStereographicReference false (berryStereographicCoordinates false p.1)
        (fderiv ℝ (berryStereographicCoordinates false) p.1 v) =
      (berryCartesianCarrierGauge p)ᴴ *
        berryStereographicReference true (berryStereographicCoordinates true p.1)
          (fderiv ℝ (berryStereographicCoordinates true) p.1 v) *
        berryCartesianCarrierGauge p +
      (berryCartesianCarrierGauge p)ᴴ * fderiv ℝ berryCartesianOverlapGauge p.1 v := by
  let N := berryCartesianCarrierFrame false
  let S := berryCartesianCarrierFrame true
  let W := berryCartesianOverlapGauge
  have hcharts : p.1 ∈ berryCartesianChart false ∩ berryCartesianChart true := hp
  have hU := (berryCartesianChart_open false).inter (berryCartesianChart_open true)
  obtain ⟨c, h0, hc, hcs⟩ :=
    berryCartesian_tangent_curve p.1 v (berryCartesianSphere_of_equation _ p.2) hv
  have hcp : ∀ᶠ t in 𝓝 (0 : ℝ), c t ∈ berryCartesianChart false ∩ berryCartesianChart true :=
    hc.continuousAt.eventually (hU.mem_nhds (h0 ▸ hcharts))
  have hN := ((berryCartesianCarrierFrame_smooth false).contDiffAt
    ((berryCartesianChart_open false).mem_nhds hcharts.1)).differentiableAt (by simp)
  have hS := ((berryCartesianCarrierFrame_smooth true).contDiffAt
    ((berryCartesianChart_open true).mem_nhds hcharts.2)).differentiableAt (by simp)
  have hW := (berryCartesianOverlapGauge_smooth.contDiffAt
    (hU.mem_nhds hcharts)).differentiableAt (by simp)
  rw [← h0] at hN hS hW
  have hn : HasDerivAt (fun t => N (c t)) (fderiv ℝ N p.1 v) 0 := by
    simpa only [Function.comp_def, h0, N] using hN.hasFDerivAt.comp_hasDerivAt 0 hc
  have hs : HasDerivAt (fun t => S (c t)) (fderiv ℝ S p.1 v) 0 := by
    simpa only [Function.comp_def, h0, S] using hS.hasFDerivAt.comp_hasDerivAt 0 hc
  have hw : HasDerivAt (fun t => W (c t)) (fderiv ℝ W p.1 v) 0 := by
    simpa only [Function.comp_def, h0, W] using hW.hasFDerivAt.comp_hasDerivAt 0 hc
  have he : (fun t => N (c t)) =ᶠ[𝓝 (0 : ℝ)] fun t => S (c t) * W (c t) := by
    filter_upwards [hcs, hcp] with t ht ht'
    let q : BlochSphere := ⟨c t, berryCartesianSphere_equation _ ht⟩
    have hq : q ∈ BerryBundle.north ∩ BerryBundle.south := ht'
    change N q.1 = S q.1 * W q.1
    rw [show W q.1 = berryCartesianCarrierGauge q from berryCartesianOverlapGauge_eq q hq]
    exact berryCartesianCarrierFrame_overlap q hq
  have hd := hn.unique ((berryMatrix_deriv_mul _ _ _ _ 0 hs hw).congr_of_eventuallyEq he)
  rw [h0] at hd
  rw [berryStereographicReference_tangent false p hcharts.1 v hv,
    berryStereographicReference_tangent true p hcharts.2 v hv]
  change (N p.1)ᴴ * fderiv ℝ N p.1 v = _
  rw [hd, show W p.1 = berryCartesianCarrierGauge p from berryCartesianOverlapGauge_eq p hp,
    show N p.1 = S p.1 * berryCartesianCarrierGauge p from berryCartesianCarrierFrame_overlap p hp]
  have hss : (S p.1)ᴴ * S p.1 = 1 :=
    berryCartesianCarrierFrame_orthonormal true p hcharts.2
  simp [Matrix.conjTranspose_mul, Matrix.mul_add, Matrix.mul_assoc,
    ← Matrix.mul_assoc (S p.1)ᴴ (S p.1), hss, S, W]

/-- Orthogonal projection to the tangent plane when `p` is on the unit
sphere; the same polynomial formula is defined on all of Cartesian space. -/
def berryCartesianTangentProjection (p : ℝ × ℝ × ℝ) :
    (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) :=
  ContinuousLinearMap.id ℝ _ - (berryCartesianDot p).smulRight p

theorem berryCartesianTangentProjection_smooth :
    ContDiff ℝ ∞ berryCartesianTangentProjection :=
  contDiff_const.sub (berryCartesianDot_smooth.smulRight contDiff_id)

theorem berryCartesianTangentProjection_apply (p v : ℝ × ℝ × ℝ) :
    berryCartesianTangentProjection p v = v - (berryCartesianDot p v) • p := rfl

theorem berryCartesianTangentProjection_tangent (p v : ℝ × ℝ × ℝ)
    (hp : p ∈ berryCartesianSphere) :
    berryCartesianDot p (berryCartesianTangentProjection p v) = 0 := by
  have hp1 : berryCartesianDot p p = 1 := by
    rw [berryCartesianDot_apply]
    have h := berryCartesianSphere_equation p hp
    nlinarith
  simp [berryCartesianTangentProjection_apply, hp1]

theorem berryCartesianTangentProjection_of_tangent (p v : ℝ × ℝ × ℝ)
    (hv : berryCartesianDot p v = 0) : berryCartesianTangentProjection p v = v := by
  simp [berryCartesianTangentProjection_apply, hv]

theorem berryCartesianTangentProjection_radial (p : ℝ × ℝ × ℝ)
    (hp : p ∈ berryCartesianSphere) : berryCartesianTangentProjection p p = 0 := by
  have hp1 : berryCartesianDot p p = 1 := by
    rw [berryCartesianDot_apply]
    have h := berryCartesianSphere_equation p hp
    nlinarith
  simp [berryCartesianTangentProjection_apply, hp1]

/-- A smooth stereographic one-form extends to ambient directions by first
projecting to the tangent plane, then pulling back along the chart. -/
def berryStereographicPullback (south : Bool)
    (a : (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ)
    (p : ℝ × ℝ × ℝ) :
    (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
  ((a (berryStereographicCoordinates south p)).comp
    (fderiv ℝ (berryStereographicCoordinates south) p)).comp
      (berryCartesianTangentProjection p)

theorem berryStereographicPullback_smooth (south : Bool)
    (a : (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ)
    (ha : ContDiff ℝ ∞ a) :
    ContDiffOn ℝ ∞ (berryStereographicPullback south a) (berryCartesianChart south) := by
  have hc := berryStereographicCoordinates_smooth south
  exact ((ha.comp_contDiffOn hc).clm_comp
    (hc.fderiv_of_isOpen (berryCartesianChart_open south) (by simp))).clm_comp
      berryCartesianTangentProjection_smooth.contDiffOn

theorem berryStereographicPullback_skew (south : Bool)
    (a : (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ)
    (ha : ∀ x v, (a x v)ᴴ = -a x v) (p v : ℝ × ℝ × ℝ) :
    (berryStereographicPullback south a p v)ᴴ = -berryStereographicPullback south a p v :=
  ha _ _

/-- On a tangent vector, the ambient extension is the usual chart pullback. -/
theorem berryStereographicPullback_tangent (south : Bool)
    (a : (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ)
    (p v : ℝ × ℝ × ℝ) (hv : berryCartesianDot p v = 0) :
    berryStereographicPullback south a p v =
      a (berryStereographicCoordinates south p)
        (fderiv ℝ (berryStereographicCoordinates south) p v) := by
  simp [berryStereographicPullback, berryCartesianTangentProjection_of_tangent p v hv]

/-- The extension kills radial directions on the unit sphere. -/
theorem berryStereographicPullback_radial (south : Bool)
    (a : (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ)
    (p : ℝ × ℝ × ℝ) (hp : p ∈ berryCartesianSphere) :
    berryStereographicPullback south a p p = 0 := by
  simp [berryStereographicPullback, berryCartesianTangentProjection_radial p hp]

/-- Smooth skew stereographic chart one-forms satisfying the Berry transition
on tangent vectors define a projected connection with the conditional
strict energy bound. -/
theorem berryStereographic_transport_and_bound
    (a : Bool → (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ)
    (hsmooth : ∀ b, ContDiff ℝ ∞ (a b))
    (hskew : ∀ b x v, (a b x v)ᴴ = -a b x v)
    (htransition : ∀ (p : BlochSphere), p ∈ BerryBundle.north ∩ BerryBundle.south →
      ∀ v, berryCartesianDot p.1 v = 0 →
        a false (berryStereographicCoordinates false p.1)
            (fderiv ℝ (berryStereographicCoordinates false) p.1 v) =
          (berryCartesianCarrierGauge p)ᴴ *
            a true (berryStereographicCoordinates true p.1)
              (fderiv ℝ (berryStereographicCoordinates true) p.1 v) *
            berryCartesianCarrierGauge p) :
    ∃ A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      ContDiff ℝ ∞ A ∧ (∀ x v, (A x v)ᴴ = -A x v) ∧
      (∀ b θ φ, berryTheta_sphere θ φ ∈ berryCartesianChart b →
        berryProjectedPolarMeridian A φ θ =
          berryProjectedPolarMeridian
            (fun x => berryLocalFrameLift (berryCartesianCarrierFrame b x)
              (berryStereographicPullback b (a b) x)) φ θ ∧
        berryProjectedPolarLongitude A φ θ =
          berryProjectedPolarLongitude
            (fun x => berryLocalFrameLift (berryCartesianCarrierFrame b x)
              (berryStereographicPullback b (a b) x)) φ θ) ∧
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
  apply berryCartesianFrame_transport_and_bound (fun b => berryStereographicPullback b (a b))
    (fun b => berryStereographicPullback_smooth b (a b) (hsmooth b))
  · intro b p _ _ v
    exact berryStereographicPullback_skew b (a b) (hskew b) p v
  · intro p hp v
    have hs : p.1 ∈ berryCartesianSphere := berryCartesianSphere_of_equation p.1 p.2
    have hv := berryCartesianTangentProjection_tangent p.1 v hs
    exact htransition p hp (berryCartesianTangentProjection p.1 v) hv

/-- A smooth unitary connection in the two stereographic trivializations of
the Berry-plus-trivial carrier. The overlap law is for connection
coefficients, not for their tensorial difference from a reference. -/
structure BerryStereographicConnection where
  coefficient : Bool → (ℝ × ℝ) → (ℝ × ℝ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ
  smooth : ∀ b, ContDiff ℝ ∞ (coefficient b)
  skew : ∀ b x w, (coefficient b x w)ᴴ = -coefficient b x w
  overlap : ∀ (p : BlochSphere), p ∈ BerryBundle.north ∩ BerryBundle.south →
    ∀ v, berryCartesianDot p.1 v = 0 →
      coefficient false (berryStereographicCoordinates false p.1)
          (fderiv ℝ (berryStereographicCoordinates false) p.1 v) =
        (berryCartesianCarrierGauge p)ᴴ *
          coefficient true (berryStereographicCoordinates true p.1)
            (fderiv ℝ (berryStereographicCoordinates true) p.1 v) *
          berryCartesianCarrierGauge p +
        (berryCartesianCarrierGauge p)ᴴ * fderiv ℝ berryCartesianOverlapGauge p.1 v

def BerryStereographicConnection.reference : BerryStereographicConnection where
  coefficient := berryStereographicReference
  smooth := berryStereographicReference_smooth
  skew := berryStereographicReference_skew
  overlap := berryStereographicReference_overlap

/-- The chart formula for the projection of an ambient connection, evaluated
on a chart direction. It includes the derivative of the carrier frame. -/
def berryStereographicProjectedCoefficient
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (b : Bool) (x w : ℝ × ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  let F := berryStereographicReferenceFrame b x
  let p := berryStereographicInverse b x
  berryStereographicReference b x w +
    Fᴴ * A p (fderiv ℝ (berryStereographicInverse b) x w) * F

/-- Projecting a smooth skew ambient connection gives ordinary unitary
chart coefficients with the inhomogeneous Berry overlap law. -/
def BerryStereographicConnection.ofAmbient
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A) (hs : ∀ p v, (A p v)ᴴ = -A p v) :
    BerryStereographicConnection := by
  let F := berryStereographicReferenceFrame
  let r := berryStereographicInverse
  let D b x := (A (r b x)).comp (fderiv ℝ (r b) x)
  let C b x := berryStereographicReference b x + berryLocalFrameLift (F b x)ᴴ (D b x)
  have hC (b : Bool) (x w : ℝ × ℝ) : C b x w = berryStereographicProjectedCoefficient A b x w := by
    simp only [C, berryStereographicProjectedCoefficient, add_apply,
      berryLocalFrameLift_apply, Matrix.conjTranspose_conjTranspose, D, ContinuousLinearMap.comp_apply]
    rfl
  refine ⟨C, ?_, ?_, ?_⟩
  · intro b
    have hF := berryMatrix_smooth_adjoint _ (berryStereographicReferenceFrame_smooth b)
    have hD : ContDiff ℝ ∞ (D b) :=
      (hA.comp (berryStereographicInverse_smooth b)).clm_comp
        ((berryStereographicInverse_smooth b).fderiv_right (by simp))
    exact (berryStereographicReference_smooth b).add
      (contDiffOn_univ.mp (berryLocalFrameLift_smoothOn _ _ hF.contDiffOn hD.contDiffOn))
  · intro b x w
    have hd : (D b x w)ᴴ = -D b x w := hs _ _
    change (berryStereographicReference b x w + berryLocalFrameLift (F b x)ᴴ (D b x) w)ᴴ = _
    rw [Matrix.conjTranspose_add, berryStereographicReference_skew,
      berryLocalFrameLift_skew _ _ _ hd, ← neg_add]
    rfl
  · intro p hp v hv
    rw [hC, hC]
    let x b := berryStereographicCoordinates b p.1
    let w b := fderiv ℝ (berryStereographicCoordinates b) p.1 v
    let W := berryCartesianCarrierGauge p
    let FS := berryCartesianCarrierFrame true p.1
    let FN := berryCartesianCarrierFrame false p.1
    have hx (b : Bool) (hb : p.1 ∈ berryCartesianChart b) :
        berryStereographicInverse b (x b) = p.1 :=
      berryStereographicInverse_coordinates b p hb
    have hw (b : Bool) (hb : p.1 ∈ berryCartesianChart b) :
        fderiv ℝ (berryStereographicInverse b) (x b) (w b) = v :=
      berryStereographicInverse_fderiv_coordinates b p hb v hv
    change berryStereographicProjectedCoefficient A false (x false) (w false) =
      Wᴴ * berryStereographicProjectedCoefficient A true (x true) (w true) * W +
        Wᴴ * fderiv ℝ berryCartesianOverlapGauge p.1 v
    simp only [berryStereographicProjectedCoefficient, hw false hp.1, hw true hp.2]
    have hFN : berryStereographicReferenceFrame false (x false) = FN := by
      unfold berryStereographicReferenceFrame
      rw [hx false hp.1]
    have hFS : berryStereographicReferenceFrame true (x true) = FS := by
      unfold berryStereographicReferenceFrame
      rw [hx true hp.2]
    rw [hFN, hFS, hx false hp.1, hx true hp.2, berryStereographicReference_overlap p hp v hv,
      show FN = FS * W from berryCartesianCarrierFrame_overlap p hp]
    simp only [Matrix.conjTranspose_mul, Matrix.mul_add, Matrix.add_mul, Matrix.mul_assoc]
    abel

theorem BerryStereographicConnection.ofAmbient_coefficient
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A) (hs : ∀ p v, (A p v)ᴴ = -A p v)
    (b : Bool) (x w : ℝ × ℝ) :
    (BerryStereographicConnection.ofAmbient A hA hs).coefficient b x w =
      berryStereographicProjectedCoefficient A b x w := by
  simp only [BerryStereographicConnection.ofAmbient, berryStereographicProjectedCoefficient,
    add_apply, berryLocalFrameLift_apply, Matrix.conjTranspose_conjTranspose,
    ContinuousLinearMap.comp_apply]

/-- Every smooth unitary connection in the two stereographic trivializations
has a globally smooth skew ambient representative. Its projection recovers
the original connection coefficient at every chart point and direction. -/
theorem BerryStereographicConnection.ambient_realization (a : BerryStereographicConnection) :
    ∃ A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      ContDiff ℝ ∞ A ∧ (∀ p v, (A p v)ᴴ = -A p v) ∧
      ∀ b x w, berryStereographicProjectedCoefficient A b x w = a.coefficient b x w := by
  classical
  let d b x := a.coefficient b x - berryStereographicReference b x
  let D b := berryStereographicPullback b (d b)
  let B b p := berryLocalFrameLift (berryCartesianCarrierFrame b p) (D b p)
  have hd b : ContDiff ℝ ∞ (d b) := (a.smooth b).sub (berryStereographicReference_smooth b)
  have hB b : ContDiffOn ℝ ∞ (B b) (berryCartesianChart b) :=
    berryLocalFrameLift_smoothOn _ _ (berryCartesianCarrierFrame_smooth b)
      (berryStereographicPullback_smooth b (d b) (hd b))
  have hD b x w : (d b x w)ᴴ = -d b x w := by
    change (a.coefficient b x w - berryStereographicReference b x w)ᴴ =
      -(a.coefficient b x w - berryStereographicReference b x w)
    rw [Matrix.conjTranspose_sub, a.skew, berryStereographicReference_skew]
    abel
  have hbskew b p v : (B b p v)ᴴ = -B b p v :=
    berryLocalFrameLift_skew _ _ _ (berryStereographicPullback_skew b (d b) (hD b) p v)
  have ht (p : BlochSphere) (hp : p ∈ BerryBundle.north ∩ BerryBundle.south) :
      B false p.1 = B true p.1 := by
    let W := berryCartesianCarrierGauge p
    have hdiff : D false p.1 = berryLocalFrameLift Wᴴ (D true p.1) := by
      apply ContinuousLinearMap.ext
      intro v
      let u := berryCartesianTangentProjection p.1 v
      have hu := berryCartesianTangentProjection_tangent p.1 v
        (berryCartesianSphere_of_equation _ p.2)
      let x b := berryStereographicCoordinates b p.1
      let w b := fderiv ℝ (berryStereographicCoordinates b) p.1 u
      have ha := a.overlap p hp u hu
      have hr := berryStereographicReference_overlap p hp u hu
      rw [berryLocalFrameLift_apply, Matrix.conjTranspose_conjTranspose]
      change a.coefficient false (x false) (w false) -
        berryStereographicReference false (x false) (w false) =
          Wᴴ * (a.coefficient true (x true) (w true) -
            berryStereographicReference true (x true) (w true)) * W
      rw [ha, hr, Matrix.mul_sub, Matrix.sub_mul]
      abel
    dsimp [B]
    rw [hdiff, berryCartesianCarrierFrame_overlap p hp]
    exact ContinuousLinearMap.ext fun v =>
      berryLocalFrameLift_unitary_change _ W _ v (berryCartesianCarrierGauge_unitary p hp)
  let pick (p : ℝ × ℝ × ℝ) : Bool := if p ∈ berryCartesianChart false then false else true
  have hmatch (b : Bool) (p : ℝ × ℝ × ℝ) (hp : p ∈ berryCartesianSphere)
      (hc : p ∈ berryCartesianChart b) : B b p = B (pick p) p := by
    by_cases hn : p ∈ berryCartesianChart false
    · have hpick : pick p = false := ite_eq_left hn
      rw [hpick]
      cases b
      · rfl
      · exact (ht ⟨p, berryCartesianSphere_equation p hp⟩ ⟨hn, hc⟩).symm
    · have hpick : pick p = true := ite_eq_right hn
      rw [hpick]
      cases b
      · exact (hn hc).elim
      · rfl
  obtain ⟨C, hC, hCB⟩ := berrySmooth_glue_linear_observations
    berryCartesianSphere_compact.isClosed berryCartesianChart berryCartesianChart_open
    berryCartesianChart_cover (fun p => B (pick p) p) B hB
    (fun _ => {LinearMap.id}) (by
      intro b p hp hc L hL
      have he : L = LinearMap.id := hL
      rw [he, LinearMap.id_apply, LinearMap.id_apply]
      exact hmatch b p hp hc)
  let A := fun p => berryAmbientSkewPart (C p)
  refine ⟨A, berryAmbientSkewPart_smooth C hC, fun _ v => berryAmbientSkewPart_skew _ v, ?_⟩
  intro b x w
  let p := berryStereographicInverse b x
  let v := fderiv ℝ (berryStereographicInverse b) x w
  let F := berryCartesianCarrierFrame b p
  have hps := berryStereographicInverse_equation b x
  have hp := berryCartesianSphere_of_equation p hps
  have hc := berryStereographicInverse_mem_chart b x
  have he : C p = B b p := (hCB p hp LinearMap.id rfl).trans (hmatch b p hp hc).symm
  have hA : A p v = B b p v := by
    rw [show A p v = (1 / 2 : ℝ) • (C p v - (C p v)ᴴ) from berryAmbientSkewPart_apply _ _,
      he, hbskew]
    module
  have hv := berryStereographicInverse_fderiv_tangent b x w
  have hpb : D b p v = d b x w := by
    change berryStereographicPullback b (d b) p v = _
    rw [berryStereographicPullback_tangent b (d b) p v hv]
    exact congrArg₂ (fun y z => d b y z) (berryStereographicCoordinates_inverse b x)
      (berryStereographicCoordinates_fderiv_inverse b x w)
  have hF : Fᴴ * F = 1 := berryCartesianCarrierFrame_orthonormal b ⟨p, hps⟩ hc
  change berryStereographicReference b x w + Fᴴ * A p v * F = a.coefficient b x w
  rw [hA, show B b p = berryLocalFrameLift F (D b p) from rfl,
    berryLocalFrameLift_compress _ _ _ hF, hpb]
  change berryStereographicReference b x w +
    (a.coefficient b x w - berryStereographicReference b x w) = _
  abel

/-- Recovery of the same chart connection fixes the angular coefficients
of the projected connection, independently of the ambient lift. -/
theorem berryStereographicProjectedCoefficient_polar_unique
    (A B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (heq : ∀ b x w, berryStereographicProjectedCoefficient A b x w =
      berryStereographicProjectedCoefficient B b x w)
    (φ θ : ℝ) :
    berryProjectedPolarMeridian A φ θ = berryProjectedPolarMeridian B φ θ ∧
      berryProjectedPolarLongitude A φ θ = berryProjectedPolarLongitude B φ θ := by
  let p := berryTheta_sphere θ φ
  have hp : p ∈ berryCartesianSphere := berryTheta_sphere_mem_cartesian θ φ
  obtain ⟨b, hb⟩ := Set.mem_iUnion.mp (berryCartesianChart_cover hp)
  let q : BlochSphere := ⟨p, berryCartesianSphere_equation p hp⟩
  let G := BerryBundle.polarCarrierFrame θ φ
  let F := berryCartesianCarrierFrame b p
  have hG : G = F * (Fᴴ * G) := (berryCartesianCarrierFrame_polar_change b θ φ hb).1
  have hcomp (v : ℝ × ℝ × ℝ) (hv : berryCartesianDot p v = 0) :
      Gᴴ * A p v * G = Gᴴ * B p v * G := by
    let x := berryStereographicCoordinates b p
    let w := fderiv ℝ (berryStereographicCoordinates b) p v
    have hx : berryStereographicInverse b x = p := berryStereographicInverse_coordinates b q hb
    have hw : fderiv ℝ (berryStereographicInverse b) x w = v :=
      berryStereographicInverse_fderiv_coordinates b q hb v hv
    have h := heq b x w
    simp only [berryStereographicProjectedCoefficient, berryStereographicReferenceFrame, hx, hw] at h
    have hc : Fᴴ * A p v * F = Fᴴ * B p v * F := add_left_cancel h
    let W := Fᴴ * G
    calc
      Gᴴ * A p v * G = Wᴴ * (Fᴴ * A p v * F) * W := by
        conv_lhs => rw [show G = F * W from hG]
        simp only [Matrix.conjTranspose_mul, Matrix.mul_assoc]
      _ = Wᴴ * (Fᴴ * B p v * F) * W := by rw [hc]
      _ = Gᴴ * B p v * G := by
        conv_rhs => rw [show G = F * W from hG]
        simp only [Matrix.conjTranspose_mul, Matrix.mul_assoc]
  have hm : berryCartesianDot p (berryTheta_meridian θ φ) = 0 := by
    rw [berryCartesianDot_apply]
    simp only [p, berryTheta_sphere, berryTheta_meridian]
    linear_combination Real.sin θ * Real.cos θ * (Real.sin_sq_add_cos_sq φ)
  have hl : berryCartesianDot p (berryTheta_longitude θ φ) = 0 := by
    rw [berryCartesianDot_apply]
    simp only [p, berryTheta_sphere, berryTheta_longitude]
    ring
  have hmer := hcomp _ hm
  have hlon := hcomp _ hl
  simp only [Matrix.mul_assoc] at hmer hlon
  constructor
  · unfold berryProjectedPolarMeridian
    change Gᴴ * (BerryBundle.polarCarrierTheta θ φ + A p (berryTheta_meridian θ φ) * G) =
      Gᴴ * (BerryBundle.polarCarrierTheta θ φ + B p (berryTheta_meridian θ φ) * G)
    rw [Matrix.mul_add, Matrix.mul_add, hmer]
  · unfold berryProjectedPolarLongitude
    change Gᴴ * (BerryBundle.polarCarrierPhi θ φ + A p (berryTheta_longitude θ φ) * G) =
      Gᴴ * (BerryBundle.polarCarrierPhi θ φ + B p (berryTheta_longitude θ φ) * G)
    rw [Matrix.mul_add, Matrix.mul_add, hlon]

/-- The projected Yang--Mills integral of a chart connection is independent
of its choice of smooth skew ambient representative. -/
theorem berryStereographicProjectedCoefficient_energy_unique
    (A B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A) (hB : ContDiff ℝ ∞ B)
    (hAskew : ∀ p v, (A p v)ᴴ = -A p v) (hBskew : ∀ p v, (B p v)ᴴ = -B p v)
    (heq : ∀ b x w, berryStereographicProjectedCoefficient A b x w =
      berryStereographicProjectedCoefficient B b x w) :
    (∫ v, berryAmbientDensity
      (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v ∂berryRoundArea) =
    ∫ v, berryAmbientDensity
      (berryAmbientDual (berryProjectedSphereForm B (fderiv ℝ B))) v ∂berryRoundArea :=
  berryProjectedSmooth_energy_eq_of_coefficients A B hA hB
    (fun θ φ => hAskew (berryTheta_sphere θ φ)) (fun θ φ => hBskew (berryTheta_sphere θ φ))
    (berryStereographicProjectedCoefficient_polar_unique A B heq)

/-- On a chart path, the horizontal equation for an ambient frame of
sections is equivalent to the local connection's transport equation. -/
theorem BerryStereographicConnection.parallel_iff
    (a : BerryStereographicConnection)
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ∀ b x w, berryStereographicProjectedCoefficient A b x w = a.coefficient b x w)
    (b : Bool) (x : ℝ → ℝ × ℝ) (U : ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (t : ℝ) (w : ℝ × ℝ) (X : Matrix (Fin 432) (Fin 432) ℂ)
    (hx : HasDerivAt x w t) (hU : HasDerivAt U X t) :
    let F := berryStereographicReferenceFrame b ∘ x
    let γ := berryStereographicInverse b ∘ x
    (F t)ᴴ * (deriv (fun s => F s * U s) t + A (γ t) (deriv γ t) * (F t * U t)) = 0 ↔
      X = -(a.coefficient b (x t) w * U t) := by
  let F := berryStereographicReferenceFrame b ∘ x
  let γ := berryStereographicInverse b ∘ x
  let Y := fderiv ℝ (berryStereographicReferenceFrame b) (x t) w
  have hF : HasDerivAt F Y t :=
    (((berryStereographicReferenceFrame_smooth b).differentiable (by simp) _).hasFDerivAt)
      |>.comp_hasDerivAt t hx
  have hγ : HasDerivAt γ (fderiv ℝ (berryStereographicInverse b) (x t) w) t :=
    (((berryStereographicInverse_smooth b).differentiable (by simp) _).hasFDerivAt)
      |>.comp_hasDerivAt t hx
  have hprod := berryMatrix_deriv_mul _ _ _ _ t hF hU
  have hone : (F t)ᴴ * F t = 1 :=
    berryCartesianCarrierFrame_orthonormal b
      ⟨γ t, berryStereographicInverse_equation b (x t)⟩
      (berryStereographicInverse_mem_chart b (x t))
  let M := A (γ t) (fderiv ℝ (berryStereographicInverse b) (x t) w)
  have ha : (F t)ᴴ * Y + (F t)ᴴ * M * F t = a.coefficient b (x t) w := hA b (x t) w
  change (F t)ᴴ * (deriv (fun s => F s * U s) t + A (γ t) (deriv γ t) * (F t * U t)) = 0 ↔ _
  rw [hprod.deriv, hγ.deriv]
  change (F t)ᴴ * (Y * U t + F t * X + M * (F t * U t)) = 0 ↔ _
  have hcalc :
      (F t)ᴴ * (Y * U t + F t * X + M * (F t * U t)) =
        ((F t)ᴴ * Y + (F t)ᴴ * M * F t) * U t + X := by
    simp only [Matrix.add_mul, Matrix.mul_add, ← Matrix.mul_assoc, hone, Matrix.one_mul]
    abel
  rw [hcalc, ha]
  exact ⟨eq_neg_of_add_eq_zero_right, fun h => by rw [h, add_neg_cancel]⟩

end CHO
