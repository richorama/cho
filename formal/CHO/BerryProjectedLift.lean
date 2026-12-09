module

public import CHO.BerryProjectedRegularity
public import Mathlib.Analysis.Calculus.ContDiff.FiniteDimension
public import Mathlib.Geometry.Manifold.PartitionOfUnity

@[expose] public section

noncomputable section
open scoped ContDiff Manifold Matrix Matrix.Norms.Frobenius Topology
namespace CHO

/-- A smooth field on a neighborhood of a compact set extends globally
without changing its values on that set. -/
theorem berrySmooth_extend_of_compact
    {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F]
    {K U : Set E} (hK : IsCompact K) (hU : IsOpen U) (hKU : K ⊆ U)
    (B : E → F) (hB : ContDiffOn ℝ ∞ B U) :
    ∃ C : E → F, ContDiff ℝ ∞ C ∧ ∀ x ∈ K, C x = B x := by
  classical
  obtain ⟨V, hV, hKV, hVU⟩ :=
    hK.exists_isOpen_closure_subset (hU.mem_nhdsSet.2 hKU)
  obtain ⟨f, hf, _, hsupport, hone⟩ :=
    exists_contDiff_support_eq_eq_one_iff (n := ⊤) hV hK.isClosed hKV
  let C : E → F := fun x => if x ∈ U then f x • B x else 0
  have hC : ContDiff ℝ ∞ C := by
    rw [contDiff_iff_contDiffAt]
    intro x
    by_cases hx : x ∈ U
    · apply (hf.contDiffAt.smul (hB.contDiffAt (hU.mem_nhds hx))).congr_of_eventuallyEq
      filter_upwards [hU.mem_nhds hx] with y hy
      simp [C, hy]
    · have hnot : x ∉ closure V := fun hxV => hx (hVU hxV)
      have hnhds : (closure V)ᶜ ∈ 𝓝 x := isClosed_closure.isOpen_compl.mem_nhds hnot
      apply (contDiffAt_const : ContDiffAt ℝ ∞ (fun _ : E => (0 : F)) x).congr_of_eventuallyEq
      filter_upwards [hnhds] with y hy
      have hyv : y ∉ V := fun h => hy (subset_closure h)
      have hfzero : f y = 0 := by
        have : y ∉ Function.support f := by simpa [hsupport] using hyv
        simpa [Function.mem_support] using this
      simp [C, hfzero]
  refine ⟨C, hC, ?_⟩
  intro x hx
  simp [C, hKU hx, (hone x).1 hx]

/-- Local smooth representatives can be glued while preserving any chosen
family of linear observations on a closed set. Representatives need not
agree outside those observations. -/
theorem berrySmooth_glue_linear_observations
    {E F G ι : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [FiniteDimensional ℝ E] [NormedAddCommGroup F] [NormedSpace ℝ F]
    [AddCommGroup G] [Module ℝ G]
    {K : Set E} (hK : IsClosed K)
    (U : ι → Set E) (hU : ∀ i, IsOpen (U i)) (hcover : K ⊆ ⋃ i, U i)
    (B : E → F) (localB : ι → E → F)
    (hlocal : ∀ i, ContDiffOn ℝ ∞ (localB i) (U i))
    (observations : E → Set (F →ₗ[ℝ] G))
    (hmatch : ∀ i x, x ∈ K → x ∈ U i → ∀ L ∈ observations x,
      L (localB i x) = L (B x)) :
    ∃ C : E → F, ContDiff ℝ ∞ C ∧
      ∀ x ∈ K, ∀ L ∈ observations x, L (C x) = L (B x) := by
  classical
  obtain ⟨ρ, hρ⟩ :=
    SmoothPartitionOfUnity.exists_isSubordinate (I := 𝓘(ℝ, E)) hK U hU hcover
  let C : E → F := fun x => ∑ᶠ i, ρ i x • localB i x
  have hC : ContDiff ℝ ∞ C := by
    rw [contDiff_iff_contDiffAt]
    intro x
    exact ρ.contDiffAt_finsum (fun i hi =>
      (hlocal i).contDiffAt ((hU i).mem_nhds (hρ i hi)))
  refine ⟨C, hC, ?_⟩
  intro x hx L hL
  change L (∑ᶠ i, ρ i x • localB i x) = L (B x)
  rw [← ρ.sum_finsupport_smul_eq_finsum x localB, map_sum]
  calc
    ∑ i ∈ ρ.finsupport x, L (ρ i x • localB i x) =
        ∑ i ∈ ρ.finsupport x, ρ i x • L (B x) := by
          apply Finset.sum_congr rfl
          intro i hi
          rw [map_smul, hmatch i x hx
            (hρ i (subset_closure ((ρ.mem_finsupport x).1 hi))) L hL]
    _ = L (B x) := by rw [← Finset.sum_smul, ρ.sum_finsupport x hx, one_smul]

/-- The round sphere in the Cartesian coordinates used by the ambient
connection one-forms. -/
def berryCartesianSphere : Set (ℝ × ℝ × ℝ) :=
  (fun v : BerryRoundSphere => (v.1 0, v.1 1, v.1 2)) '' Set.univ

theorem berryCartesianSphere_compact : IsCompact berryCartesianSphere := by
  have hc (k : Fin 3) : Continuous (fun v : BerryRoundSphere => v.1 k) :=
    (PiLp.continuous_apply 2 (fun _ : Fin 3 => ℝ) k).comp continuous_subtype_val
  exact isCompact_univ.image ((hc 0).prodMk ((hc 1).prodMk (hc 2)))

theorem berryTheta_sphere_mem_cartesian (θ φ : ℝ) :
    berryTheta_sphere θ φ ∈ berryCartesianSphere := by
  refine ⟨berrySphericalUnit θ φ, Set.mem_univ _, ?_⟩
  exact berrySphericalUnit_eq_berryTheta_sphere θ φ

local instance berryProjectedLiftTopology (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _
          Matrix.frobeniusNormedAddCommGroup)))

/-- Observe an ambient one-form through a carrier frame in a chosen direction. -/
def berryProjectedObservation (θ φ : ℝ) (v : ℝ × ℝ × ℝ) :
    ((ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) →ₗ[ℝ]
      Matrix (Fin 432) (Fin 432) ℂ where
  toFun B := (BerryBundle.polarCarrierFrame θ φ)ᴴ * B v *
    BerryBundle.polarCarrierFrame θ φ
  map_add' B C := by simp [Matrix.mul_add, Matrix.add_mul]
  map_smul' c B := by simp [Matrix.mul_smul, Matrix.smul_mul]

/-- Extend a carrier-valued one-form by zero on the orthogonal complement
of a rectangular frame. -/
def berryLocalFrameLift
    {V ι κ : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [Fintype ι] [Fintype κ]
    (F : Matrix ι κ ℂ) (D : V →L[ℝ] Matrix κ κ ℂ) :
    V →L[ℝ] Matrix ι ι ℂ := by
  let L : Matrix κ κ ℂ →ₗ[ℝ] Matrix ι ι ℂ :=
    { toFun := fun M => F * M * Fᴴ
      map_add' := by intro A B; simp [Matrix.mul_add, Matrix.add_mul]
      map_smul' := by intro c A; simp [Matrix.mul_smul, Matrix.smul_mul] }
  exact L.toContinuousLinearMap.comp D

theorem berryLocalFrameLift_apply
    {V ι κ : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [Fintype ι] [Fintype κ]
    (F : Matrix ι κ ℂ) (D : V →L[ℝ] Matrix κ κ ℂ) (v : V) :
    berryLocalFrameLift F D v = F * D v * Fᴴ := rfl

/-- Compression of the extension recovers every carrier coefficient. -/
theorem berryLocalFrameLift_compress
    {V ι κ : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [Fintype ι] [Fintype κ] [DecidableEq κ]
    (F : Matrix ι κ ℂ) (D : V →L[ℝ] Matrix κ κ ℂ) (v : V)
    (hF : Fᴴ * F = 1) :
    Fᴴ * berryLocalFrameLift F D v * F = D v := by
  rw [berryLocalFrameLift_apply]
  simp [Matrix.mul_assoc, ← Matrix.mul_assoc Fᴴ F, hF]

/-- A skew carrier coefficient has a skew ambient extension. -/
theorem berryLocalFrameLift_skew
    {V ι κ : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [Fintype ι] [Fintype κ]
    (F : Matrix ι κ ℂ) (D : V →L[ℝ] Matrix κ κ ℂ) (v : V)
    (hD : (D v)ᴴ = -D v) :
    (berryLocalFrameLift F D v)ᴴ = -berryLocalFrameLift F D v := by
  simp [berryLocalFrameLift_apply, Matrix.conjTranspose_mul, Matrix.mul_assoc, hD]

/-- The ambient extension is independent of a unitary change of carrier
frame when the one-form transforms tensorially. -/
theorem berryLocalFrameLift_unitary_change
    {V ι κ : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [Fintype ι] [Fintype κ] [DecidableEq κ]
    (F : Matrix ι κ ℂ) (W : Matrix κ κ ℂ) (D : V →L[ℝ] Matrix κ κ ℂ)
    (v : V) (hW : W * Wᴴ = 1) :
    berryLocalFrameLift (F * W) (berryLocalFrameLift Wᴴ D) v =
      berryLocalFrameLift F D v := by
  simp [berryLocalFrameLift_apply, Matrix.conjTranspose_mul,
    Matrix.mul_assoc, ← Matrix.mul_assoc W Wᴴ, hW]

/-- Smooth local frames and smooth carrier one-forms yield smooth ambient
one-forms, without imposing any condition away from the local patch. -/
theorem berryLocalFrameLift_smoothOn
    {E V ι κ : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]
    [Fintype ι] [Fintype κ] {n : ℕ∞ω} {s : Set E}
    (F : E → Matrix ι κ ℂ) (D : E → V →L[ℝ] Matrix κ κ ℂ)
    (hF : ContDiffOn ℝ n F s) (hD : ContDiffOn ℝ n D s) :
    ContDiffOn ℝ n (fun x => berryLocalFrameLift (F x) (D x)) s := by
  apply contDiffOn_clm_apply.mpr
  intro v
  let adj : Matrix ι κ ℂ →ₗ[ℝ] Matrix κ ι ℂ :=
    { toFun := Matrix.conjTranspose
      map_add' := Matrix.conjTranspose_add
      map_smul' := by intro c M; simp }
  have hAdj : ContDiffOn ℝ n (fun x => (F x)ᴴ) s :=
    adj.toContinuousLinearMap.contDiff.comp_contDiffOn hF
  let mul₁ : Matrix ι κ ℂ →L[ℝ] Matrix κ κ ℂ →L[ℝ] Matrix ι κ ℂ :=
    (LinearMap.toContinuousLinearMap.comp (mulLinearMap ℝ)).toContinuousLinearMap
  let mul₂ : Matrix ι κ ℂ →L[ℝ] Matrix κ ι ℂ →L[ℝ] Matrix ι ι ℂ :=
    (LinearMap.toContinuousLinearMap.comp (mulLinearMap ℝ)).toContinuousLinearMap
  have hFD : ContDiffOn ℝ n (fun x => F x * D x v) s :=
    (mul₁.contDiff.comp_contDiffOn hF).clm_apply (hD.clm_apply contDiffOn_const)
  exact (mul₂.contDiff.comp_contDiffOn hFD).clm_apply hAdj

/-- Local ambient representatives that agree only after compression in
tangent directions have a single global smooth representative with the
same polar connection coefficients. -/
theorem berryProjected_local_lift
    {ι : Type*} (U : ι → Set (ℝ × ℝ × ℝ)) (hU : ∀ i, IsOpen (U i))
    (hcover : berryCartesianSphere ⊆ ⋃ i, U i)
    (B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (localB : ι → (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hlocal : ∀ i, ContDiffOn ℝ ∞ (localB i) (U i))
    (hmatch : ∀ i θ φ, berryTheta_sphere θ φ ∈ U i →
      berryProjectedPolarMeridian (localB i) φ θ = berryProjectedPolarMeridian B φ θ ∧
      berryProjectedPolarLongitude (localB i) φ θ = berryProjectedPolarLongitude B φ θ) :
    ∃ C : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      ContDiff ℝ ∞ C ∧
      ∀ φ θ, berryProjectedPolarMeridian C φ θ = berryProjectedPolarMeridian B φ θ ∧
        berryProjectedPolarLongitude C φ θ = berryProjectedPolarLongitude B φ θ := by
  let observations (x : ℝ × ℝ × ℝ) := {L |
    ∃ θ φ v, berryTheta_sphere θ φ = x ∧
      (v = berryTheta_meridian θ φ ∨ v = berryTheta_longitude θ φ) ∧
      L = berryProjectedObservation θ φ v}
  obtain ⟨C, hC, hCmatch⟩ :=
    berrySmooth_glue_linear_observations berryCartesianSphere_compact.isClosed
      U hU hcover B localB hlocal observations (by
        intro i x _ hx L hL
        obtain ⟨θ, φ, v, rfl, hv, rfl⟩ := hL
        rcases hv with rfl | rfl
        · have h := (hmatch i θ φ hx).1
          simpa [berryProjectedPolarMeridian, berryProjectedObservation,
            Matrix.mul_add, Matrix.mul_assoc] using h
        · have h := (hmatch i θ φ hx).2
          simpa [berryProjectedPolarLongitude, berryProjectedObservation,
            Matrix.mul_add, Matrix.mul_assoc] using h)
  refine ⟨C, hC, ?_⟩
  intro φ θ
  have hm := hCmatch (berryTheta_sphere θ φ) (berryTheta_sphere_mem_cartesian θ φ)
    (berryProjectedObservation θ φ (berryTheta_meridian θ φ))
    ⟨θ, φ, _, rfl, Or.inl rfl, rfl⟩
  have hl := hCmatch (berryTheta_sphere θ φ) (berryTheta_sphere_mem_cartesian θ φ)
    (berryProjectedObservation θ φ (berryTheta_longitude θ φ))
    ⟨θ, φ, _, rfl, Or.inr rfl, rfl⟩
  constructor
  · simpa [berryProjectedPolarMeridian, berryProjectedObservation, Matrix.mul_add,
      Matrix.mul_assoc] using congrArg
        (fun M => (BerryBundle.polarCarrierFrame θ φ)ᴴ *
          BerryBundle.polarCarrierTheta θ φ + M) hm
  · simpa [berryProjectedPolarLongitude, berryProjectedObservation, Matrix.mul_add,
      Matrix.mul_assoc] using congrArg
        (fun M => (BerryBundle.polarCarrierFrame θ φ)ᴴ *
          BerryBundle.polarCarrierPhi θ φ + M) hl

/-- Taking the skew-Hermitian part is real-linear on ambient one-forms. -/
def berryAmbientSkewPart :
    ((ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) →ₗ[ℝ]
      ((ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) where
  toFun B :=
    (1 / 2 : ℝ) • (B -
      (show Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ →ₗ[ℝ]
          Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ from
        { toFun := Matrix.conjTranspose
          map_add' := Matrix.conjTranspose_add
          map_smul' := by intro c M; simp }).toContinuousLinearMap.comp B)
  map_add' B C := by
    apply ContinuousLinearMap.ext
    intro v
    change (1 / 2 : ℝ) • ((B v + C v) - (B v + C v)ᴴ) =
      (1 / 2 : ℝ) • (B v - (B v)ᴴ) + (1 / 2 : ℝ) • (C v - (C v)ᴴ)
    rw [Matrix.conjTranspose_add, ← smul_add]
    congr 1
    abel
  map_smul' c B := by
    apply ContinuousLinearMap.ext
    intro v
    change (1 / 2 : ℝ) • (c • B v - (c • B v)ᴴ) =
      c • ((1 / 2 : ℝ) • (B v - (B v)ᴴ))
    simp [Matrix.conjTranspose_smul, smul_sub, smul_smul, mul_comm]

theorem berryAmbientSkewPart_apply
    (B : (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (v : ℝ × ℝ × ℝ) :
    berryAmbientSkewPart B v = (1 / 2 : ℝ) • (B v - (B v)ᴴ) := rfl

theorem berryAmbientSkewPart_skew
    (B : (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (v : ℝ × ℝ × ℝ) :
    (berryAmbientSkewPart B v)ᴴ = -berryAmbientSkewPart B v := by
  simp [berryAmbientSkewPart_apply, Matrix.conjTranspose_smul, ← smul_neg, neg_sub]

/-- Skew symmetrization commutes with compression, including off-diagonal
carrier entries. -/
theorem berryAmbientSkewPart_compress
    {ι κ : Type*} [Fintype ι] [Fintype κ]
    (U : Matrix ι κ ℂ) (M : Matrix ι ι ℂ)
    (hM : (Uᴴ * M * U)ᴴ = -(Uᴴ * M * U)) :
    Uᴴ * ((1 / 2 : ℝ) • (M - Mᴴ)) * U = Uᴴ * M * U := by
  have hstar : Uᴴ * Mᴴ * U = -(Uᴴ * M * U) := by
    simpa [Matrix.conjTranspose_mul, Matrix.mul_assoc] using hM
  simp only [Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_sub, Matrix.sub_mul]
  rw [hstar]
  module

/-- A smooth ambient extension need only be skew after compression in the
two tangent directions: its skew part gives the identical polar connection. -/
theorem berryProjected_skewPart_coefficients
    (B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (θ φ : ℝ)
    (hmeridian : let U := BerryBundle.polarCarrierFrame θ φ
      let M := B (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
      (Uᴴ * M * U)ᴴ = -(Uᴴ * M * U))
    (hlongitude : let U := BerryBundle.polarCarrierFrame θ φ
      let M := B (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
      (Uᴴ * M * U)ᴴ = -(Uᴴ * M * U)) :
    berryProjectedPolarMeridian (fun x => berryAmbientSkewPart (B x)) φ θ =
        berryProjectedPolarMeridian B φ θ ∧
      berryProjectedPolarLongitude (fun x => berryAmbientSkewPart (B x)) φ θ =
        berryProjectedPolarLongitude B φ θ := by
  constructor
  · simp only [berryProjectedPolarMeridian, berryAmbientSkewPart_apply, Matrix.mul_add]
    rw [← Matrix.mul_assoc, berryAmbientSkewPart_compress _ _ hmeridian]
    rw [Matrix.mul_assoc]
  · simp only [berryProjectedPolarLongitude, berryAmbientSkewPart_apply, Matrix.mul_add]
    rw [← Matrix.mul_assoc, berryAmbientSkewPart_compress _ _ hlongitude]
    rw [Matrix.mul_assoc]

theorem berryAmbientSkewPart_smooth
    (B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hB : ContDiff ℝ ∞ B) :
    ContDiff ℝ ∞ (fun x => berryAmbientSkewPart (B x)) :=
  berryAmbientSkewPart.toContinuousLinearMap.contDiff.comp hB

/-- A smooth ambient extension whose carrier compression is skew in tangent
directions has the same transport as a globally skew ambient connection.
The strict energy bound remains conditional on its central midpoint. -/
theorem berryProjectedSmooth_skew_lift_transport_and_bound
    (B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hB : ContDiff ℝ ∞ B)
    (hunitary : ∀ θ φ,
      (let U := BerryBundle.polarCarrierFrame θ φ
       let M := B (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
       (Uᴴ * M * U)ᴴ = -(Uᴴ * M * U)) ∧
      (let U := BerryBundle.polarCarrierFrame θ φ
       let M := B (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
       (Uᴴ * M * U)ᴴ = -(Uᴴ * M * U))) :
    ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2)
        (Set.Icc (-1 : ℝ) (2 * Real.pi + 1) ×ˢ Set.Icc (0 : ℝ) Real.pi) ∧
      (∀ φ ∈ Set.Icc (-1 : ℝ) (2 * Real.pi + 1), p φ 0 = 1 ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
          HasDerivAt (p φ) (-(berryProjectedPolarMeridian B φ θ * p φ θ)) θ) ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1)) ∧
      ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
          Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
        Real.pi + Real.pi * (431 / 432) <
          ∫ v, berryAmbientDensity
            (berryAmbientDual (berryProjectedSphereForm (fun x => berryAmbientSkewPart (B x))
              (fderiv ℝ (fun x => berryAmbientSkewPart (B x))))) v ∂berryRoundArea) := by
  let A := fun x => berryAmbientSkewPart (B x)
  have hA : ContDiff ℝ ∞ A := berryAmbientSkewPart_smooth B hB
  have hskew : ∀ θ φ v, (A (berryTheta_sphere θ φ) v)ᴴ =
      -A (berryTheta_sphere θ φ) v :=
    fun θ φ v => berryAmbientSkewPart_skew _ v
  have heq (φ θ : ℝ) : berryProjectedPolarMeridian A φ θ =
      berryProjectedPolarMeridian B φ θ :=
    (berryProjected_skewPart_coefficients B θ φ
      (hunitary θ φ).1 (hunitary θ φ).2).1
  obtain ⟨p, hpcont, hp, hbound⟩ :=
    berryProjectedSmooth_transport_and_central_bound A hA hskew
  refine ⟨p, hpcont, ?_, hbound⟩
  intro φ hφ
  obtain ⟨hp0, hpderiv, hpunit⟩ := hp φ hφ
  refine ⟨hp0, ?_, hpunit⟩
  intro θ hθ
  rw [← heq φ θ]
  exact hpderiv θ hθ

/-- Equal projected polar connections have equal compressed curvatures,
independently of their ambient extensions. -/
theorem berryProjectedSmooth_curvature_eq_of_coefficients
    (A B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A) (hB : ContDiff ℝ ∞ B)
    (hAskew : ∀ θ φ v, (A (berryTheta_sphere θ φ) v)ᴴ =
      -A (berryTheta_sphere θ φ) v)
    (hBskew : ∀ θ φ v, (B (berryTheta_sphere θ φ) v)ᴴ =
      -B (berryTheta_sphere θ φ) v)
    (heq : ∀ φ θ, berryProjectedPolarMeridian A φ θ = berryProjectedPolarMeridian B φ θ ∧
      berryProjectedPolarLongitude A φ θ = berryProjectedPolarLongitude B φ θ)
    (φ θ : ℝ) (hs : Real.sin θ ≠ 0) :
    berryPolarAmbientCurvature (berryProjectedSphereForm A (fderiv ℝ A)) φ θ =
      berryPolarAmbientCurvature (berryProjectedSphereForm B (fderiv ℝ B)) φ θ := by
  have hdA : HasFDerivAt A (fderiv ℝ A (berryTheta_sphere θ φ)) (berryTheta_sphere θ φ) :=
    ((hA.differentiable (by simp)) _).hasFDerivAt
  have hdB : HasFDerivAt B (fderiv ℝ B (berryTheta_sphere θ φ)) (berryTheta_sphere θ φ) :=
    ((hB.differentiable (by simp)) _).hasFDerivAt
  obtain ⟨da, db, hda, hdb, hcA⟩ :=
    berryProjectedSphereForm_polar_curvature A (fderiv ℝ A) θ φ hdA (hAskew θ φ)
  obtain ⟨da', db', hda', hdb', hcB⟩ :=
    berryProjectedSphereForm_polar_curvature B (fderiv ℝ B) θ φ hdB (hBskew θ φ)
  change HasDerivAt (berryProjectedPolarLongitude A φ) da θ at hda
  change HasDerivAt (berryProjectedPolarLongitude B φ) da' θ at hda'
  change HasDerivAt (fun t => berryProjectedPolarMeridian A t θ) db φ at hdb
  change HasDerivAt (fun t => berryProjectedPolarMeridian B t θ) db' φ at hdb'
  have hb : berryProjectedPolarLongitude A φ = berryProjectedPolarLongitude B φ :=
    funext (fun t => (heq φ t).2)
  have ha : (fun t => berryProjectedPolarMeridian A t θ) =
      fun t => berryProjectedPolarMeridian B t θ := funext (fun t => (heq t θ).1)
  rw [hb] at hda
  rw [ha] at hdb
  change da - db + berryProjectedPolarMeridian A φ θ * berryProjectedPolarLongitude A φ θ -
    berryProjectedPolarLongitude A φ θ * berryProjectedPolarMeridian A φ θ = _ at hcA
  change da' - db' + berryProjectedPolarMeridian B φ θ * berryProjectedPolarLongitude B φ θ -
    berryProjectedPolarLongitude B φ θ * berryProjectedPolarMeridian B φ θ = _ at hcB
  rw [hda.unique hda', hdb.unique hdb', (heq φ θ).1, (heq φ θ).2] at hcA
  exact smul_right_injective _ hs (hcA.symm.trans hcB)

/-- Equal projected polar connections have equal global Yang--Mills
energies, even if their smooth skew ambient extensions differ. -/
theorem berryProjectedSmooth_energy_eq_of_coefficients
    (A B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ContDiff ℝ ∞ A) (hB : ContDiff ℝ ∞ B)
    (hAskew : ∀ θ φ v, (A (berryTheta_sphere θ φ) v)ᴴ =
      -A (berryTheta_sphere θ φ) v)
    (hBskew : ∀ θ φ v, (B (berryTheta_sphere θ φ) v)ᴴ =
      -B (berryTheta_sphere θ φ) v)
    (heq : ∀ φ θ, berryProjectedPolarMeridian A φ θ = berryProjectedPolarMeridian B φ θ ∧
      berryProjectedPolarLongitude A φ θ = berryProjectedPolarLongitude B φ θ) :
    (∫ v, berryAmbientDensity
      (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v ∂berryRoundArea) =
    ∫ v, berryAmbientDensity
      (berryAmbientDual (berryProjectedSphereForm B (fderiv ℝ B))) v ∂berryRoundArea := by
  apply MeasureTheory.integral_congr_ae
  filter_upwards [berrySphericalUnit_ae_surjective] with v hv
  obtain ⟨θ, hθ, φ, _, rfl⟩ := hv
  have hs : Real.sin θ ≠ 0 := ne_of_gt (Real.sin_pos_of_pos_of_lt_pi hθ.1 hθ.2)
  simp only [berryAmbientDensity_polar]
  change ‖berryPolarAmbientCurvature _ φ θ‖ ^ 2 = ‖berryPolarAmbientCurvature _ φ θ‖ ^ 2
  rw [berryProjectedSmooth_curvature_eq_of_coefficients A B hA hB hAskew hBskew heq φ θ hs]

/-- A carrier-skew one-form defined only near the sphere has a global
smooth skew lift with the same projected polar connection and transport.
The energy bound still requires central midpoint holonomy. -/
theorem berryProjected_neighborhood_lift_transport_and_bound
    (U : Set (ℝ × ℝ × ℝ)) (hU : IsOpen U) (hSphere : berryCartesianSphere ⊆ U)
    (B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hB : ContDiffOn ℝ ∞ B U)
    (hunitary : ∀ θ φ,
      (let F := BerryBundle.polarCarrierFrame θ φ
       let M := B (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
       (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F)) ∧
      (let F := BerryBundle.polarCarrierFrame θ φ
       let M := B (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
       (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F))) :
    ∃ A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      ContDiff ℝ ∞ A ∧ (∀ x v, (A x v)ᴴ = -A x v) ∧
      (∀ φ θ, berryProjectedPolarMeridian A φ θ = berryProjectedPolarMeridian B φ θ ∧
        berryProjectedPolarLongitude A φ θ = berryProjectedPolarLongitude B φ θ) ∧
      ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ,
        ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2)
          (Set.Icc (-1 : ℝ) (2 * Real.pi + 1) ×ˢ Set.Icc (0 : ℝ) Real.pi) ∧
        (∀ φ ∈ Set.Icc (-1 : ℝ) (2 * Real.pi + 1), p φ 0 = 1 ∧
          (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
            HasDerivAt (p φ) (-(berryProjectedPolarMeridian B φ θ * p φ θ)) θ) ∧
          (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1)) ∧
        ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
            Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
          Real.pi + Real.pi * (431 / 432) <
            ∫ v, berryAmbientDensity
              (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v
                ∂berryRoundArea) := by
  obtain ⟨C, hC, hCe⟩ :=
    berrySmooth_extend_of_compact berryCartesianSphere_compact hU hSphere B hB
  have he (θ φ : ℝ) : C (berryTheta_sphere θ φ) = B (berryTheta_sphere θ φ) :=
    hCe _ (berryTheta_sphere_mem_cartesian θ φ)
  let A := fun x => berryAmbientSkewPart (C x)
  have hmatch (φ θ : ℝ) :
      berryProjectedPolarMeridian A φ θ = berryProjectedPolarMeridian B φ θ ∧
      berryProjectedPolarLongitude A φ θ = berryProjectedPolarLongitude B φ θ := by
    have hc := berryProjected_skewPart_coefficients C θ φ
      (by rw [he]; exact (hunitary θ φ).1)
      (by rw [he]; exact (hunitary θ φ).2)
    simpa [A, berryProjectedPolarMeridian, berryProjectedPolarLongitude, he θ φ] using hc
  obtain ⟨p, hpcont, hp, hbound⟩ :=
    berryProjectedSmooth_transport_and_central_bound A (berryAmbientSkewPart_smooth C hC)
      (fun _ _ v => berryAmbientSkewPart_skew _ v)
  refine ⟨A, berryAmbientSkewPart_smooth C hC, fun _ v => berryAmbientSkewPart_skew _ v,
    hmatch, p, hpcont, ?_, hbound⟩
  intro φ hφ
  obtain ⟨hp0, hpderiv, hpunit⟩ := hp φ hφ
  refine ⟨hp0, ?_, hpunit⟩
  intro θ hθ
  rw [← (hmatch φ θ).1]
  exact hpderiv θ hθ

/-- Compatible local smooth ambient representatives suffice for the skew lift,
transport, and conditional strict energy bound. Their full ambient values
may disagree, provided their polar carrier coefficients agree. -/
theorem berryProjected_local_lift_transport_and_bound
    {ι : Type*} (U : ι → Set (ℝ × ℝ × ℝ)) (hU : ∀ i, IsOpen (U i))
    (hcover : berryCartesianSphere ⊆ ⋃ i, U i)
    (B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (localB : ι → (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hlocal : ∀ i, ContDiffOn ℝ ∞ (localB i) (U i))
    (hmatch : ∀ i θ φ, berryTheta_sphere θ φ ∈ U i →
      berryProjectedPolarMeridian (localB i) φ θ = berryProjectedPolarMeridian B φ θ ∧
      berryProjectedPolarLongitude (localB i) φ θ = berryProjectedPolarLongitude B φ θ)
    (hunitary : ∀ θ φ,
      (let F := BerryBundle.polarCarrierFrame θ φ
       let M := B (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
       (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F)) ∧
      (let F := BerryBundle.polarCarrierFrame θ φ
       let M := B (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
       (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F))) :
    ∃ A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      ContDiff ℝ ∞ A ∧ (∀ x v, (A x v)ᴴ = -A x v) ∧
      (∀ φ θ, berryProjectedPolarMeridian A φ θ = berryProjectedPolarMeridian B φ θ ∧
        berryProjectedPolarLongitude A φ θ = berryProjectedPolarLongitude B φ θ) ∧
      ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ,
        ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2)
          (Set.Icc (-1 : ℝ) (2 * Real.pi + 1) ×ˢ Set.Icc (0 : ℝ) Real.pi) ∧
        (∀ φ ∈ Set.Icc (-1 : ℝ) (2 * Real.pi + 1), p φ 0 = 1 ∧
          (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
            HasDerivAt (p φ) (-(berryProjectedPolarMeridian B φ θ * p φ θ)) θ) ∧
          (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1)) ∧
        ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
            Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
          Real.pi + Real.pi * (431 / 432) <
            ∫ v, berryAmbientDensity
              (berryAmbientDual (berryProjectedSphereForm A (fderiv ℝ A))) v
                ∂berryRoundArea) := by
  obtain ⟨C, hC, hCB⟩ := berryProjected_local_lift U hU hcover B localB hlocal hmatch
  have hunitaryC (θ φ : ℝ) :
      (let F := BerryBundle.polarCarrierFrame θ φ
       let M := C (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
       (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F)) ∧
      (let F := BerryBundle.polarCarrierFrame θ φ
       let M := C (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
       (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F)) := by
    have hm := (hCB φ θ).1
    have hl := (hCB φ θ).2
    simp only [berryProjectedPolarMeridian, berryProjectedPolarLongitude, Matrix.mul_add] at hm hl
    have hm' := add_left_cancel hm
    have hl' := add_left_cancel hl
    rw [← Matrix.mul_assoc, ← Matrix.mul_assoc] at hm' hl'
    constructor
    · dsimp only
      rw [hm']
      exact (hunitary θ φ).1
    · dsimp only
      rw [hl']
      exact (hunitary θ φ).2
  obtain ⟨A, hA, hAskew, hAC, p, hpcont, hp, hbound⟩ :=
    berryProjected_neighborhood_lift_transport_and_bound Set.univ isOpen_univ
      (Set.subset_univ _) C hC.contDiffOn hunitaryC
  have hAB (φ θ : ℝ) :
      berryProjectedPolarMeridian A φ θ = berryProjectedPolarMeridian B φ θ ∧
      berryProjectedPolarLongitude A φ θ = berryProjectedPolarLongitude B φ θ :=
    ⟨(hAC φ θ).1.trans (hCB φ θ).1, (hAC φ θ).2.trans (hCB φ θ).2⟩
  refine ⟨A, hA, hAskew, hAB, p, hpcont, ?_, hbound⟩
  intro φ hφ
  obtain ⟨hp0, hpderiv, hpunit⟩ := hp φ hφ
  refine ⟨hp0, ?_, hpunit⟩
  intro θ hθ
  rw [← (hCB φ θ).1]
  exact hpderiv θ hθ

/-- Compatible carrier-skew local ambient representatives determine a global
smooth skew lift and its transport, without a pre-existing global ambient
field. The strict energy bound remains conditional on the midpoint. -/
theorem berryProjected_compatible_local_transport_and_bound
    {ι : Type*} (U : ι → Set (ℝ × ℝ × ℝ)) (hU : ∀ i, IsOpen (U i))
    (hcover : berryCartesianSphere ⊆ ⋃ i, U i)
    (localB : ι → (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hlocal : ∀ i, ContDiffOn ℝ ∞ (localB i) (U i))
    (hcompat : ∀ i j θ φ, berryTheta_sphere θ φ ∈ U i →
      berryTheta_sphere θ φ ∈ U j →
      berryProjectedPolarMeridian (localB i) φ θ =
          berryProjectedPolarMeridian (localB j) φ θ ∧
      berryProjectedPolarLongitude (localB i) φ θ =
          berryProjectedPolarLongitude (localB j) φ θ)
    (hunitary : ∀ i θ φ, berryTheta_sphere θ φ ∈ U i →
      (let F := BerryBundle.polarCarrierFrame θ φ
       let M := localB i (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
       (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F)) ∧
      (let F := BerryBundle.polarCarrierFrame θ φ
       let M := localB i (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
       (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F))) :
    ∃ A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
        Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ,
      ContDiff ℝ ∞ A ∧ (∀ x v, (A x v)ᴴ = -A x v) ∧
      (∀ i θ φ, berryTheta_sphere θ φ ∈ U i →
        berryProjectedPolarMeridian A φ θ = berryProjectedPolarMeridian (localB i) φ θ ∧
        berryProjectedPolarLongitude A φ θ = berryProjectedPolarLongitude (localB i) φ θ) ∧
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
  classical
  let B : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ := fun x =>
    if h : x ∈ ⋃ i, U i then localB (Classical.choose (Set.mem_iUnion.mp h)) x else 0
  have hselect (x : ℝ × ℝ × ℝ) (hx : x ∈ berryCartesianSphere) :
      ∃ i, x ∈ U i ∧ B x = localB i x := by
    have hc := hcover hx
    refine ⟨Classical.choose (Set.mem_iUnion.mp hc),
      Classical.choose_spec (Set.mem_iUnion.mp hc), ?_⟩
    simp only [B, dite_eq_left hc]
  have hmatch (i : ι) (θ φ : ℝ) (hi : berryTheta_sphere θ φ ∈ U i) :
      berryProjectedPolarMeridian (localB i) φ θ = berryProjectedPolarMeridian B φ θ ∧
      berryProjectedPolarLongitude (localB i) φ θ = berryProjectedPolarLongitude B φ θ := by
    obtain ⟨j, hj, hB⟩ := hselect _ (berryTheta_sphere_mem_cartesian θ φ)
    have hc := hcompat i j θ φ hi hj
    have hm : berryProjectedPolarMeridian B φ θ =
        berryProjectedPolarMeridian (localB j) φ θ := by
      simp [berryProjectedPolarMeridian, hB]
    have hl : berryProjectedPolarLongitude B φ θ =
        berryProjectedPolarLongitude (localB j) φ θ := by
      simp [berryProjectedPolarLongitude, hB]
    exact ⟨hc.1.trans hm.symm, hc.2.trans hl.symm⟩
  have hunitaryB (θ φ : ℝ) :
      (let F := BerryBundle.polarCarrierFrame θ φ
       let M := B (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
       (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F)) ∧
      (let F := BerryBundle.polarCarrierFrame θ φ
       let M := B (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
       (Fᴴ * M * F)ᴴ = -(Fᴴ * M * F)) := by
    obtain ⟨j, hj, hB⟩ := hselect _ (berryTheta_sphere_mem_cartesian θ φ)
    simpa [hB] using hunitary j θ φ hj
  obtain ⟨A, hA, hAskew, hAB, p, hpcont, hp, hbound⟩ :=
    berryProjected_local_lift_transport_and_bound U hU hcover B localB hlocal hmatch hunitaryB
  refine ⟨A, hA, hAskew, ?_, p, hpcont, ?_, hbound⟩
  · intro i θ φ hi
    exact ⟨(hAB φ θ).1.trans (hmatch i θ φ hi).1.symm,
      (hAB φ θ).2.trans (hmatch i θ φ hi).2.symm⟩
  · intro φ hφ
    obtain ⟨hp0, hpderiv, hpunit⟩ := hp φ hφ
    refine ⟨hp0, ?_, hpunit⟩
    intro θ hθ
    rw [(hAB φ θ).1]
    exact hpderiv θ hθ

end CHO
