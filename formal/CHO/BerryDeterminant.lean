module

public import CHO.BlochProjector
public import CHO.UnitaryLoop
public import CHO.WZLevel
public import Mathlib.Analysis.SpecialFunctions.ExpDeriv
public import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic

@[expose] public section

noncomputable section

namespace CHO

open scoped Interval
open unitInterval

/-- The Bloch equator transition, regarded as a based complex-unitary loop. -/
def blochTransitionUnitaryLoop : Path (1 : unitary ℂ) 1 :=
  (blochEquatorLoop.map continuous_angleToUnitaryComplex).cast
    angleToUnitaryComplex_zero.symm angleToUnitaryComplex_zero.symm

theorem blochTransitionUnitaryLoop_phase (t : I) :
    ((blochTransitionUnitaryLoop t : unitary ℂ) : ℂ) =
      ((AddCircle.toCircle (blochEquatorLoop t) : Circle) : ℂ) := by
  change (AddCircle.homeomorphCircle' (blochEquatorLoop t) : ℂ) =
    (AddCircle.toCircle (blochEquatorLoop t) : Circle)
  have h (x : AddCircle (2 * Real.pi)) :
      AddCircle.homeomorphCircle' x = AddCircle.toCircle x := by
    induction x using QuotientAddGroup.induction_on with
    | _ x =>
      rw [AddCircle.homeomorphCircle'_apply_mk, AddCircle.toCircle_apply_mk]
      have hp : (2 * Real.pi : ℝ) ≠ 0 := by positivity
      rw [div_self hp, one_mul]
  exact congrArg (fun z : Circle => (z : ℂ)) (h _)

theorem blochTransitionUnitaryLoop_winding :
    unitaryComplexLoopWinding blochTransitionUnitaryLoop = 1 := by
  let phase : C(I, ℝ) := ⟨fun t => (t : ℝ) * (2 * Real.pi), by fun_prop⟩
  have hphase : ∀ t, ((blochTransitionUnitaryLoop t : unitary ℂ) : ℂ) =
      Circle.exp (phase t) := by
    intro t
    change (AddCircle.homeomorphCircle' (blochEquatorLoop t) : ℂ) =
      Circle.exp (phase t)
    rw [blochEquatorLoop, AddCircle.zsmulLoop_apply]
    simpa [phase] using congrArg (fun z : Circle => (z : ℂ))
      (AddCircle.homeomorphCircle'_apply_mk ((t : ℝ) * (2 * Real.pi)))
  have hw := unitaryComplexLoopWinding_eq_phase_change blochTransitionUnitaryLoop phase hphase
  have hp : (2 * Real.pi : ℝ) ≠ 0 := by positivity
  have hw' : (unitaryComplexLoopWinding blochTransitionUnitaryLoop : ℝ) = 1 := by
    simpa [phase, hp] using hw
  exact_mod_cast hw'

section
open scoped Matrix Matrix.Norms.L2Operator

/-- Clutching loop for the Bloch line plus 431 trivial complex lines. -/
def berryCarrierTransitionLoop :
    Path (1 : unitary (Matrix (Fin 432) (Fin 432) ℂ)) 1 :=
  (blochTransitionUnitaryLoop.map (continuous_unitaryMatrixFirstPhase (n := 431))).cast
    (unitaryMatrixFirstPhase_one (n := 431)).symm
    (unitaryMatrixFirstPhase_one (n := 431)).symm

theorem berryCarrierTransitionLoop_matrix (t : I) :
    (berryCarrierTransitionLoop t : Matrix (Fin 432) (Fin 432) ℂ) =
      Matrix.diagonal (fun i => if i = 0 then (blochTransitionUnitaryLoop t : ℂ) else 1) :=
  rfl

theorem berryCarrierTransitionLoop_determinant :
    unitaryMatrixDetLoop berryCarrierTransitionLoop = blochTransitionUnitaryLoop := by
  apply Path.ext
  funext t
  exact unitaryMatrixFirstPhase_det _

theorem berryCarrierTransitionLoop_winding :
    unitaryMatrixDetLoopWinding berryCarrierTransitionLoop = 1 := by
  change unitaryComplexLoopWinding (unitaryMatrixDetLoop berryCarrierTransitionLoop) = 1
  rw [berryCarrierTransitionLoop_determinant, blochTransitionUnitaryLoop_winding]

/-- If a matrix holonomy determinant is homotopic to the Bloch transition,
it satisfies the nontriviality hypothesis of the energy bounds. -/
theorem berryMatrix_nontrivial_det_of_bloch_transition {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (h : Path.Homotopic (unitaryMatrixDetLoop γ) blochTransitionUnitaryLoop) :
    ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)) := by
  apply unitaryMatrixLoop_nontrivial_det_of_winding γ
  have hw := unitaryComplexLoopWinding_eq_of_homotopic
    (unitaryMatrixDetLoop γ) blochTransitionUnitaryLoop h
  rw [blochTransitionUnitaryLoop_winding] at hw
  change unitaryMatrixDetLoopWinding γ = 1 at hw
  rw [hw]
  norm_num

/-- A nullhomotopic determinant gauge factor does not remove the Bloch
transition obstruction. -/
theorem berryMatrix_nontrivial_det_of_bloch_with_null_factor {n : ℕ}
    (γ : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (α : Path (1 : unitary ℂ) 1)
    (hα : Path.Homotopic α (Path.refl (1 : unitary ℂ)))
    (hdet : ∀ t, (γ t : Matrix (Fin n) (Fin n) ℂ).det =
      (α t : ℂ) * (blochTransitionUnitaryLoop t : ℂ)) :
    ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)) := by
  apply berryMatrix_nontrivial_det_of_bloch_transition γ
  exact unitaryMatrixDetLoop_homotopic_of_null_factor γ blochTransitionUnitaryLoop α hα hdet

/-- Matrix gauge factors extending over a simply connected space do not
change the determinant transition loop's homotopy class. -/
theorem berryMatrix_detLoop_homotopic_of_disk_gauges {n : ℕ}
    {X : Type*} [TopologicalSpace X] [SimplyConnectedSpace X] {x : X}
    (p : Path x x)
    (north south : C(X, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (γ transition : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hmatrix : ∀ t, (γ t : Matrix (Fin n) (Fin n) ℂ) =
      (north (p t) : Matrix (Fin n) (Fin n) ℂ) *
        (transition t : Matrix (Fin n) (Fin n) ℂ) *
        (south (p t) : Matrix (Fin n) (Fin n) ℂ)) :
    Path.Homotopic (unitaryMatrixDetLoop γ) (unitaryMatrixDetLoop transition) := by
  let f : C(X, unitary ℂ) :=
    ⟨fun y => unitaryMatrixDet (north y) * unitaryMatrixDet (south y),
      (continuous_unitaryMatrixDet.comp north.continuous).mul
        (continuous_unitaryMatrixDet.comp south.continuous)⟩
  have hf : f x = 1 := by
    apply Subtype.ext
    have h := congrArg Matrix.det (hmatrix 0)
    simpa [f, unitaryMatrixDet, Matrix.det_mul, p.source,
      γ.source, transition.source] using h.symm
  let α : Path (1 : unitary ℂ) 1 :=
    (p.map f.continuous).cast hf.symm hf.symm
  have hα : Path.Homotopic α (Path.refl (1 : unitary ℂ)) :=
    unitaryComplexLoop_nullhomotopic_of_extension p f hf α (fun _ => rfl)
  apply unitaryMatrixDetLoop_homotopic_of_null_factor γ (unitaryMatrixDetLoop transition) α hα
  intro t
  rw [hmatrix t, Matrix.det_mul, Matrix.det_mul]
  change _ = (unitaryMatrixDet (north (p t)) : ℂ) *
    (unitaryMatrixDet (south (p t)) : ℂ) *
      (transition t : Matrix (Fin n) (Fin n) ℂ).det
  dsimp [unitaryMatrixDet]
  ring

/-- The two matrix gauge factors may extend over different simply connected
spaces, as for the two hemispheres. -/
theorem berryMatrix_detLoop_homotopic_of_two_disk_gauges {n : ℕ}
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] {x : X} {y : Y}
    (p : Path x x) (q : Path y y)
    (north : C(X, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (south : C(Y, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (γ transition : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hmatrix : ∀ t, (γ t : Matrix (Fin n) (Fin n) ℂ) =
      (north (p t) : Matrix (Fin n) (Fin n) ℂ) *
        (transition t : Matrix (Fin n) (Fin n) ℂ) *
        (south (q t) : Matrix (Fin n) (Fin n) ℂ)) :
    Path.Homotopic (unitaryMatrixDetLoop γ) (unitaryMatrixDetLoop transition) := by
  let : SimplyConnectedSpace (X × Y) := simplyConnectedSpace_product
  let north' : C(X × Y, unitary (Matrix (Fin n) (Fin n) ℂ)) :=
    ⟨fun z => north z.1, north.continuous.comp continuous_fst⟩
  let south' : C(X × Y, unitary (Matrix (Fin n) (Fin n) ℂ)) :=
    ⟨fun z => south z.2, south.continuous.comp continuous_snd⟩
  exact berryMatrix_detLoop_homotopic_of_disk_gauges (p.prod q) north' south'
    γ transition hmatrix

/-- Normalizing the product of two chart transports and a transition loop
preserves the transition determinant's winding. -/
theorem berryMatrix_detWinding_of_normalized_transport {n : ℕ}
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] {x : X} {y : Y}
    (p : Path x x) (q : Path y y)
    (north : C(X, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (south : C(Y, unitary (Matrix (Fin n) (Fin n) ℂ)))
    {g : unitary (Matrix (Fin n) (Fin n) ℂ)} (transition : Path g g) :
    unitaryMatrixDetLoopWinding
      (basedLoop_normalize (((p.map north.continuous).mul transition).mul
        (q.map south.continuous))) =
    unitaryMatrixDetLoopWinding (basedLoop_normalize transition) := by
  let base := north x * g * south y
  let south' : C(Y, unitary (Matrix (Fin n) (Fin n) ℂ)) :=
    ⟨fun z => g * south z * base⁻¹,
      (continuous_const.mul south.continuous).mul continuous_const⟩
  have hmatrix : ∀ t,
      (basedLoop_normalize (((p.map north.continuous).mul transition).mul
        (q.map south.continuous)) t : Matrix (Fin n) (Fin n) ℂ) =
      (north (p t) : Matrix (Fin n) (Fin n) ℂ) *
        (basedLoop_normalize transition t : Matrix (Fin n) (Fin n) ℂ) *
        (south' (q t) : Matrix (Fin n) (Fin n) ℂ) := by
    intro t
    change ((north (p t) * transition t * south (q t) * base⁻¹ :
      unitary (Matrix (Fin n) (Fin n) ℂ)) : Matrix (Fin n) (Fin n) ℂ) =
      ((north (p t) * (transition t * g⁻¹) * (g * south (q t) * base⁻¹) :
        unitary (Matrix (Fin n) (Fin n) ℂ)) : Matrix (Fin n) (Fin n) ℂ)
    congr 1
    simp [mul_assoc]
  have h := berryMatrix_detLoop_homotopic_of_two_disk_gauges p q north south'
    (basedLoop_normalize (((p.map north.continuous).mul transition).mul
      (q.map south.continuous))) (basedLoop_normalize transition) hmatrix
  exact unitaryComplexLoopWinding_eq_of_homotopic _ _ h

/-- Left-normalized chart transport has the same determinant winding as the
normalized transition loop. -/
theorem berryMatrix_detWinding_of_left_normalized_transport {n : ℕ}
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] {x : X} {y : Y}
    (p : Path x x) (q : Path y y)
    (north : C(X, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (south : C(Y, unitary (Matrix (Fin n) (Fin n) ℂ)))
    {g : unitary (Matrix (Fin n) (Fin n) ℂ)} (transition : Path g g) :
    unitaryMatrixDetLoopWinding
      (basedLoop_normalizeLeft (((p.map north.continuous).mul transition).mul
        (q.map south.continuous))) =
    unitaryMatrixDetLoopWinding (basedLoop_normalize transition) := by
  change unitaryComplexLoopWinding
    (unitaryMatrixDetLoop (basedLoop_normalizeLeft
      (((p.map north.continuous).mul transition).mul (q.map south.continuous)))) = _
  rw [unitaryMatrixDetLoop_normalizeLeft_eq_right]
  exact berryMatrix_detWinding_of_normalized_transport p q north south transition

/-- A factorization of the unbased meridian transport induces the
left-normalized lune loop used by the curvature-variation formula. -/
theorem berryMatrix_lune_path_of_transport_factorization {n : ℕ}
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y] {x : X} {y : Y}
    (p : Path x x) (q : Path y y)
    (north : C(X, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (south : C(Y, unitary (Matrix (Fin n) (Fin n) ℂ)))
    {g : unitary (Matrix (Fin n) (Fin n) ℂ)} (transition : Path g g)
    (transport : ℝ → Matrix (Fin n) (Fin n) ℂ)
    (hfactor : ∀ t : I, transport ((2 * Real.pi) * t) =
      ((north (p t) * transition t * south (q t) :
        unitary (Matrix (Fin n) (Fin n) ℂ)) : Matrix (Fin n) (Fin n) ℂ)) :
    ∀ t : I, (transport 0)ᴴ * transport ((2 * Real.pi) * t) =
      (basedLoop_normalizeLeft (((p.map north.continuous).mul transition).mul
        (q.map south.continuous)) t : Matrix (Fin n) (Fin n) ℂ) := by
  have hbase : transport 0 =
      ((north x * g * south y : unitary (Matrix (Fin n) (Fin n) ℂ)) :
        Matrix (Fin n) (Fin n) ℂ) := by
    simpa using hfactor 0
  intro t
  rw [hbase, hfactor t]
  rfl

/-- The explicit Berry carrier clutching loop has determinant winding one
after either hemisphere's arbitrary continuous unitary chart transport. -/
theorem berryCarrier_detWinding_of_normalized_transport
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] {x : X} {y : Y}
    (p : Path x x) (q : Path y y)
    (north : C(X, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (south : C(Y, unitary (Matrix (Fin 432) (Fin 432) ℂ))) :
    unitaryMatrixDetLoopWinding
      (basedLoop_normalize (((p.map north.continuous).mul berryCarrierTransitionLoop).mul
        (q.map south.continuous))) = 1 := by
  rw [berryMatrix_detWinding_of_normalized_transport]
  have h : basedLoop_normalize berryCarrierTransitionLoop = berryCarrierTransitionLoop := by
    apply Path.ext
    funext t
    change berryCarrierTransitionLoop t * (1 : unitary
      (Matrix (Fin 432) (Fin 432) ℂ))⁻¹ = berryCarrierTransitionLoop t
    simp
  rw [h]
  exact berryCarrierTransitionLoop_winding

/-- The left-normalized convention used for lune holonomy has the same
determinant winding. -/
theorem berryCarrier_detWinding_of_left_normalized_transport
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] {x : X} {y : Y}
    (p : Path x x) (q : Path y y)
    (north : C(X, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (south : C(Y, unitary (Matrix (Fin 432) (Fin 432) ℂ))) :
    unitaryMatrixDetLoopWinding
      (basedLoop_normalizeLeft (((p.map north.continuous).mul berryCarrierTransitionLoop).mul
        (q.map south.continuous))) = 1 := by
  change unitaryComplexLoopWinding
    (unitaryMatrixDetLoop (basedLoop_normalizeLeft
      (((p.map north.continuous).mul berryCarrierTransitionLoop).mul
        (q.map south.continuous)))) = 1
  rw [unitaryMatrixDetLoop_normalizeLeft_eq_right]
  exact berryCarrier_detWinding_of_normalized_transport p q north south

/-- The normalized Berry transport loop supplies the topological hypothesis
of the non-Abelian energy bounds. -/
theorem berryCarrier_nontrivial_det_of_normalized_transport
    {X Y : Type*} [TopologicalSpace X] [TopologicalSpace Y]
    [SimplyConnectedSpace X] [SimplyConnectedSpace Y] {x : X} {y : Y}
    (p : Path x x) (q : Path y y)
    (north : C(X, unitary (Matrix (Fin 432) (Fin 432) ℂ)))
    (south : C(Y, unitary (Matrix (Fin 432) (Fin 432) ℂ))) :
    let γ := basedLoop_normalize (((p.map north.continuous).mul berryCarrierTransitionLoop).mul
      (q.map south.continuous))
    ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)) := by
  apply unitaryMatrixLoop_nontrivial_det_of_winding
  rw [berryCarrier_detWinding_of_normalized_transport]
  norm_num

/-- In particular, such gauge factors preserve the Bloch transition's
determinant obstruction. -/
theorem berryMatrix_nontrivial_det_of_bloch_disk_gauges {n : ℕ}
    {X : Type*} [TopologicalSpace X] [SimplyConnectedSpace X] {x : X}
    (p : Path x x)
    (north south : C(X, unitary (Matrix (Fin n) (Fin n) ℂ)))
    (γ transition : Path (1 : unitary (Matrix (Fin n) (Fin n) ℂ)) 1)
    (hmatrix : ∀ t, (γ t : Matrix (Fin n) (Fin n) ℂ) =
      (north (p t) : Matrix (Fin n) (Fin n) ℂ) *
        (transition t : Matrix (Fin n) (Fin n) ℂ) *
        (south (p t) : Matrix (Fin n) (Fin n) ℂ))
    (htransition : ∀ t, (transition t : Matrix (Fin n) (Fin n) ℂ).det =
      (blochTransitionUnitaryLoop t : ℂ)) :
    ¬ Path.Homotopic (γ.map continuous_unitaryMatrixDet)
      (Path.refl (unitaryMatrixDet 1)) := by
  apply berryMatrix_nontrivial_det_of_bloch_transition γ
  have h : unitaryMatrixDetLoop transition = blochTransitionUnitaryLoop := by
    apply Path.ext
    funext t
    apply Subtype.ext
    exact htransition t
  rw [← h]
  exact berryMatrix_detLoop_homotopic_of_disk_gauges p north south γ transition hmatrix

end

/-- Polynomial one-form `x dy - y dx`, evaluated on a velocity. -/
def berryAzimuth (x y dx dy : ℝ) : ℝ := x * dy - y * dx

/-- The real coefficient of the Berry connection in the north frame. -/
def berryNorthForm (x y z dx dy : ℝ) : ℝ := berryAzimuth x y dx dy / (2 * (1 + z))

/-- The real coefficient of the Berry connection in the south frame. -/
def berrySouthForm (x y z dx dy : ℝ) : ℝ := -berryAzimuth x y dx dy / (2 * (1 - z))

/-- Logarithmic phase differential of the transition `(x + i y) / |x + i y|`. -/
def berryTransitionForm (x y dx dy : ℝ) : ℝ := berryAzimuth x y dx dy / (x ^ 2 + y ^ 2)

/-- The imaginary part of `⟨s, ds⟩ / ‖s‖²` is the connection coefficient of
the normalized section, since differentiating its real normalization adds no imaginary part. -/
def berryFrameForm (s ds : Fin 2 → ℂ) : ℝ :=
  (∑ i, star (s i) * ds i).im / ∑ i, Complex.normSq (s i)

theorem berryNorthForm_eq_frame (x y z dx dy dz : ℝ)
    (hs : x ^ 2 + y ^ 2 + z ^ 2 = 1) :
    berryNorthForm x y z dx dy =
      berryFrameForm (blochNorth x y z)
        ![Complex.ofReal dz, Complex.ofReal dx + Complex.I * Complex.ofReal dy] := by
  have hnorm : (1 + z) * (1 + z) + (x * x + y * y) = 2 * (1 + z) := by nlinarith
  simp [berryNorthForm, berryFrameForm, blochNorth, Fin.sum_univ_two, Complex.mul_im,
    Complex.mul_re, Complex.normSq_apply, hnorm, berryAzimuth]
  ring

theorem berrySouthForm_eq_frame (x y z dx dy dz : ℝ)
    (hs : x ^ 2 + y ^ 2 + z ^ 2 = 1) :
    berrySouthForm x y z dx dy =
      berryFrameForm (blochSouth x y z)
        ![Complex.ofReal dx - Complex.I * Complex.ofReal dy, Complex.ofReal (-dz)] := by
  simp [berrySouthForm, berryFrameForm, blochSouth, Fin.sum_univ_two, Complex.mul_im,
    Complex.mul_re, Complex.normSq_apply, berryAzimuth]
  congr 1 <;> nlinarith

theorem berryForms_overlap (x y z dx dy : ℝ)
    (hs : x ^ 2 + y ^ 2 + z ^ 2 = 1) (hn : -1 < z) (hp : z < 1) :
    berryNorthForm x y z dx dy - berrySouthForm x y z dx dy =
      berryTransitionForm x y dx dy := by
  have hr : x ^ 2 + y ^ 2 = (1 + z) * (1 - z) := by nlinarith
  have h₁ : 1 + z ≠ 0 := by linarith
  have h₂ : 1 - z ≠ 0 := by linarith
  unfold berryNorthForm berrySouthForm berryTransitionForm
  rw [hr]
  field_simp
  ring

/-- The undeformed carrier has the Berry connection only on its first line. -/
def berrySparseWeight (i : Fin 432) : ℝ := if i = 0 then 1 else 0

theorem berrySparseWeight_sum : ∑ i, berrySparseWeight i = 1 := by
  simp [berrySparseWeight]

/-- Local diagonal connection coefficients on the Berry line plus 431 trivial lines.
The added term is a multiple of the globally smooth polynomial one-form. -/
def berryCarrierForm (base : ℝ) (w : Fin 432 → ℝ) (x y dx dy : ℝ) (i : Fin 432) : ℝ :=
  berrySparseWeight i * base + (w i - berrySparseWeight i) * berryAzimuth x y dx dy / 2

theorem berryCarrierForm_overlap (w : Fin 432 → ℝ) (x y z dx dy : ℝ)
    (hs : x ^ 2 + y ^ 2 + z ^ 2 = 1) (hn : -1 < z) (hp : z < 1) (i : Fin 432) :
    berryCarrierForm (berryNorthForm x y z dx dy) w x y dx dy i -
      berryCarrierForm (berrySouthForm x y z dx dy) w x y dx dy i =
        berrySparseWeight i * berryTransitionForm x y dx dy := by
  rw [← berryForms_overlap x y z dx dy hs hn hp]
  simp only [berryCarrierForm]
  ring

/-- The trace gives the local determinant connection form, unchanged at every point. -/
theorem berryCarrierForm_trace (base : ℝ) (w : Fin 432 → ℝ) (hw : ∑ i, w i = 1)
    (x y dx dy : ℝ) :
    ∑ i, berryCarrierForm base w x y dx dy i = base := by
  simp only [berryCarrierForm, Finset.sum_add_distrib, ← Finset.sum_mul, ← Finset.sum_div,
    Finset.sum_sub_distrib, berrySparseWeight_sum, hw, one_mul, sub_self, zero_mul,
    zero_div, add_zero]

/-- Pull back the north chart to the clockwise equator, parametrized by angle. -/
def berryEquatorRate (w : Fin 432 → ℝ) (i : Fin 432) (t : ℝ) : ℝ :=
  berryCarrierForm (berryNorthForm (Real.cos t) (-Real.sin t) 0 (-Real.sin t) (-Real.cos t))
    w (Real.cos t) (-Real.sin t) (-Real.sin t) (-Real.cos t) i

theorem berryEquatorRate_eq (w : Fin 432 → ℝ) (i : Fin 432) (t : ℝ) :
    berryEquatorRate w i t = -(w i / 2) := by
  have h : berryAzimuth (Real.cos t) (-Real.sin t) (-Real.sin t) (-Real.cos t) = -1 := by
    unfold berryAzimuth
    nlinarith [Real.sin_sq_add_cos_sq t]
  simp [berryEquatorRate, berryCarrierForm, berryNorthForm, h]
  ring

theorem berryEquator_integral (w : Fin 432 → ℝ) (i : Fin 432) :
    -(∫ t in (0 : ℝ)..(2 * Real.pi), berryEquatorRate w i t) = Real.pi * w i := by
  simp_rw [berryEquatorRate_eq]
  rw [intervalIntegral.integral_const]
  simp
  ring

/-- For `∇ = d + i A`, diagonal transport exponentiates the negative phase integral. -/
def berryEquatorHolonomy (w : Fin 432 → ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => (Circle.exp
    (-(∫ t in (0 : ℝ)..(2 * Real.pi), berryEquatorRate w i t)) : ℂ)

theorem berryEquatorHolonomy_eq (w : Fin 432 → ℝ) :
    berryEquatorHolonomy w = Matrix.diagonal (fun i => (Circle.exp (Real.pi * w i) : ℂ)) := by
  simp only [berryEquatorHolonomy, berryEquator_integral]

theorem berryEquator_parallel (w : Fin 432 → ℝ) (i : Fin 432) (t : ℝ) :
    HasDerivAt (fun s : ℝ => (Circle.exp (s * (w i / 2)) : ℂ))
      (-(berryEquatorRate w i t : ℂ) * Complex.I *
        (Circle.exp (t * (w i / 2)) : ℂ)) t := by
  let c : ℂ := (↑(w i / 2) : ℂ) * Complex.I
  have h := ((Complex.hasDerivAt_exp ((t : ℂ) * c)).comp (t : ℂ)
    ((hasDerivAt_id (t : ℂ)).mul_const c)).comp_ofReal
  simp only [Circle.coe_exp, berryEquatorRate_eq, Complex.ofReal_mul, Complex.ofReal_neg]
  simpa only [c, Function.comp_apply, id_eq, one_mul, neg_neg, mul_assoc, mul_comm, mul_left_comm]
    using h

theorem berryEquatorHolonomy_det (w : Fin 432 → ℝ) (hw : ∑ i, w i = 1) :
    (berryEquatorHolonomy w).det = -1 := by
  rw [berryEquatorHolonomy_eq, Matrix.det_diagonal]
  simp only [Circle.coe_exp, Complex.ofReal_mul]
  rw [← Complex.exp_sum]
  simp_rw [mul_assoc, ← Finset.mul_sum, ← Finset.sum_mul, ← Complex.ofReal_sum, hw]
  simp

/-- Normalized RMS of the principal eigenphases of a diagonal holonomy. -/
def berryEquatorRms (w : Fin 432 → ℝ) : ℝ :=
  Real.sqrt ((∑ i, Complex.arg (berryEquatorHolonomy w i i) ^ 2) / 432)

theorem berryEquatorRms_eq (w : Fin 432 → ℝ) (hlo : ∀ i, 0 ≤ w i) (hhi : ∀ i, w i ≤ 1) :
    berryEquatorRms w = Real.sqrt ((∑ i, (Real.pi * w i) ^ 2) / 432) := by
  unfold berryEquatorRms
  rw [berryEquatorHolonomy_eq]
  congr 2
  apply Finset.sum_congr rfl
  intro i _
  rw [Matrix.diagonal_apply_eq]
  have hlo' : -Real.pi < Real.pi * w i :=
    lt_of_lt_of_le (by linarith [Real.pi_pos]) (mul_nonneg Real.pi_pos.le (hlo i))
  have hhi' : Real.pi * w i ≤ Real.pi := by
    simpa using mul_le_mul_of_nonneg_left (hhi i) Real.pi_pos.le
  exact congrArg (· ^ 2) (Circle.arg_exp hlo' hhi')

theorem berryEquator_sparse_rms :
    berryEquatorRms berrySparseWeight = Real.pi / Real.sqrt 432 := by
  rw [berryEquatorRms_eq _ (by intro i; unfold berrySparseWeight; split <;> norm_num)
    (by intro i; unfold berrySparseWeight; split <;> norm_num)]
  have h (i : Fin 432) : (Real.pi * berrySparseWeight i) ^ 2 =
      if i = 0 then Real.pi ^ 2 else 0 := by
    unfold berrySparseWeight
    split <;> simp only [mul_one, mul_zero, zero_pow (by decide : 2 ≠ 0)]
  rw [Finset.sum_congr rfl (fun i _ => h i), Finset.sum_ite_eq', ite_eq_left (Finset.mem_univ _),
    Real.sqrt_div (sq_nonneg _), Real.sqrt_sq Real.pi_pos.le]

theorem berryEquator_uniform_rms :
    berryEquatorRms (fun _ => 1 / 432) = Real.pi / 432 := by
  rw [berryEquatorRms_eq _ (by intro i; norm_num) (by intro i; norm_num)]
  simp only [Finset.sum_const, Finset.card_fin, nsmul_eq_mul, Nat.cast_ofNat]
  rw [show (432 : ℝ) * (Real.pi * (1 / 432)) ^ 2 / 432 = (Real.pi / 432) ^ 2 by ring]
  exact Real.sqrt_sq (by positivity)

theorem berryEquator_uniform_weight_sum : ∑ _ : Fin 432, (1 / 432 : ℝ) = 1 := by
  simp only [Finset.sum_const, Finset.card_fin, nsmul_eq_mul, Nat.cast_ofNat]
  norm_num

theorem berryEquator_uniform_lt_sparse :
    berryEquatorRms (fun _ => 1 / 432) < berryEquatorRms berrySparseWeight := by
  rw [berryEquator_uniform_rms, berryEquator_sparse_rms]
  apply (div_lt_div_iff_of_pos_left Real.pi_pos (by positivity) (by positivity)).2
  rw [Real.sqrt_lt' (by norm_num : (0 : ℝ) < 432)]
  norm_num

theorem berryEquator_rms_lower_bound (w : Fin 432 → ℝ) (hw : ∑ i, w i = 1)
    (hlo : ∀ i, 0 ≤ w i) (hhi : ∀ i, w i ≤ 1) :
    Real.pi / 432 ≤ berryEquatorRms w := by
  rw [berryEquatorRms_eq w hlo hhi]
  apply wzCarrierRms_phase_lower_bound (fun i => Real.pi * w i)
  refine ⟨0, ?_⟩
  simp [← Finset.mul_sum, hw]

/-- On the same carrier, identical determinant forms and determinant holonomy
do not determine the RMS phase of the carrier holonomy. -/
theorem berryEquator_determinant_nonselection :
    (∀ base x y dx dy : ℝ,
      (∑ i, berryCarrierForm base berrySparseWeight x y dx dy i) =
        ∑ i, berryCarrierForm base (fun _ => 1 / 432) x y dx dy i) ∧
    (berryEquatorHolonomy berrySparseWeight).det = -1 ∧
    (berryEquatorHolonomy (fun _ => 1 / 432)).det = -1 ∧
    berryEquatorRms (fun _ => 1 / 432) < berryEquatorRms berrySparseWeight := by
  refine ⟨?_, berryEquatorHolonomy_det _ berrySparseWeight_sum,
    berryEquatorHolonomy_det _ berryEquator_uniform_weight_sum, berryEquator_uniform_lt_sparse⟩
  intro base x y dx dy
  rw [berryCarrierForm_trace _ _ berrySparseWeight_sum,
    berryCarrierForm_trace _ _ berryEquator_uniform_weight_sum]

/-- Add the same globally defined smooth one-form to every carrier line.
Because it is added in both charts, the clutching law is unchanged. -/
def berryCarrierFormCentralShift (base : ℝ) (w : Fin 432 → ℝ) (cshift x y dx dy : ℝ)
    (i : Fin 432) : ℝ :=
  berryCarrierForm base w x y dx dy i + cshift * berryAzimuth x y dx dy / 2

theorem berryCarrierFormCentralShift_overlap (w : Fin 432 → ℝ) (cshift x y z dx dy : ℝ)
    (hs : x ^ 2 + y ^ 2 + z ^ 2 = 1) (hn : -1 < z) (hp : z < 1) (i : Fin 432) :
    berryCarrierFormCentralShift (berryNorthForm x y z dx dy) w cshift x y dx dy i -
      berryCarrierFormCentralShift (berrySouthForm x y z dx dy) w cshift x y dx dy i =
        berrySparseWeight i * berryTransitionForm x y dx dy := by
  rw [berryCarrierFormCentralShift]
  calc
      (berryCarrierForm (berryNorthForm x y z dx dy) w x y dx dy i +
          cshift * berryAzimuth x y dx dy / 2) -
          (berryCarrierForm (berrySouthForm x y z dx dy) w x y dx dy i +
            cshift * berryAzimuth x y dx dy / 2) =
          berryCarrierForm (berryNorthForm x y z dx dy) w x y dx dy i -
            berryCarrierForm (berrySouthForm x y z dx dy) w x y dx dy i := by ring
      _ = berrySparseWeight i * berryTransitionForm x y dx dy :=
        berryCarrierForm_overlap w x y z dx dy hs hn hp i

theorem berryCarrierFormCentralShift_trace (base : ℝ) (w : Fin 432 → ℝ)
    (hw : ∑ i, w i = 1) (cshift x y dx dy : ℝ) :
    ∑ i, berryCarrierFormCentralShift base w cshift x y dx dy i =
      base + 432 * (cshift * berryAzimuth x y dx dy / 2) := by
  calc
    ∑ i, berryCarrierFormCentralShift base w cshift x y dx dy i =
        (∑ i, berryCarrierForm base w x y dx dy i) +
          ∑ _i : Fin 432, cshift * berryAzimuth x y dx dy / 2 := by
            simp only [berryCarrierFormCentralShift, Finset.sum_add_distrib]
    _ = base + 432 * (cshift * berryAzimuth x y dx dy / 2) := by
      rw [berryCarrierForm_trace base w hw]
      simp

/-- The shift changes determinant holonomy along the equator while retaining
the same winding-one clutching loop. -/
def berryEquatorCentralShiftRate (w : Fin 432 → ℝ) (cshift : ℝ) (i : Fin 432) (_ : ℝ) : ℝ :=
  -(w i + cshift) / 2

theorem berryEquatorCentralShiftRate_eq_form (w : Fin 432 → ℝ) (cshift : ℝ)
    (i : Fin 432) (t : ℝ) :
    berryEquatorCentralShiftRate w cshift i t =
      berryCarrierFormCentralShift
        (berryNorthForm (Real.cos t) (-Real.sin t) 0 (-Real.sin t) (-Real.cos t))
        w cshift (Real.cos t) (-Real.sin t) (-Real.sin t) (-Real.cos t) i := by
  have ha :
      berryAzimuth (Real.cos t) (-Real.sin t) (-Real.sin t) (-Real.cos t) = -1 := by
    unfold berryAzimuth
    nlinarith [Real.sin_sq_add_cos_sq t]
  change -(w i + cshift) / 2 =
    berryEquatorRate w i t +
      cshift * berryAzimuth (Real.cos t) (-Real.sin t) (-Real.sin t) (-Real.cos t) / 2
  rw [berryEquatorRate_eq, ha]
  ring

theorem berryEquatorCentralShiftIntegral (w : Fin 432 → ℝ) (cshift : ℝ) (i : Fin 432) :
    -(∫ t in (0 : ℝ)..(2 * Real.pi), berryEquatorCentralShiftRate w cshift i t) =
      Real.pi * (w i + cshift) := by
  simp_rw [berryEquatorCentralShiftRate]
  rw [intervalIntegral.integral_const]
  simp
  ring

def berryEquatorCentralShiftHolonomy (w : Fin 432 → ℝ) (cshift : ℝ) :
    Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i =>
    (Circle.exp (-(∫ t in (0 : ℝ)..(2 * Real.pi),
      berryEquatorCentralShiftRate w cshift i t)) : ℂ)

theorem berryEquatorCentralShiftHolonomy_det (w : Fin 432 → ℝ)
    (hw : ∑ i, w i = 1) (cshift : ℝ) :
    (berryEquatorCentralShiftHolonomy w cshift).det =
      Complex.exp (((Real.pi * (1 + 432 * cshift) : ℝ) : ℂ) * Complex.I) := by
  rw [berryEquatorCentralShiftHolonomy, Matrix.det_diagonal]
  simp only [Circle.coe_exp, berryEquatorCentralShiftIntegral, Complex.ofReal_mul]
  rw [← Complex.exp_sum]
  have hsum : ∑ i : Fin 432, (w i + cshift) = 1 + 432 * cshift := by
    rw [Finset.sum_add_distrib, hw]
    have hconst : (∑ _i : Fin 432, cshift) = 432 * cshift := by
      rw [Finset.sum_const, Finset.card_fin, nsmul_eq_mul]
      norm_num
    rw [hconst]
  simp_rw [mul_assoc, ← Finset.mul_sum, ← Finset.sum_mul, ← Complex.ofReal_sum, hsum]

theorem berryEquatorCentralShift_det_switch :
    (berryEquatorCentralShiftHolonomy berrySparseWeight 0).det = -1 ∧
      (berryEquatorCentralShiftHolonomy berrySparseWeight (1 / 432)).det = 1 := by
  constructor
  · rw [berryEquatorCentralShiftHolonomy_det _ berrySparseWeight_sum]
    have harg :
        ((Real.pi * (1 + 432 * (0 : ℝ)) : ℝ) : ℂ) * Complex.I =
          (Real.pi : ℂ) * Complex.I := by norm_num
    rw [harg, Complex.exp_pi_mul_I]
  · rw [berryEquatorCentralShiftHolonomy_det _ berrySparseWeight_sum]
    have harg :
        ((Real.pi * (1 + 432 * (1 / 432 : ℝ)) : ℝ) : ℂ) * Complex.I =
          2 * (Real.pi : ℂ) * Complex.I := by norm_num; ring
    rw [harg, Complex.exp_two_pi_mul_I]

end CHO
