module

public import CHO.BerryAmbientDensity
public import Mathlib.Analysis.Calculus.FDeriv.Symmetric
public import Mathlib.LinearAlgebra.Matrix.Bilinear

@[expose] public section

noncomputable section
open scoped Matrix
namespace CHO

/-- Algebraic Gauss formula for an isometric frame in a unitary ambient
connection. `X`, `Y` are frame derivatives and `B`, `C` are the ambient
connection coefficients in the two directions. -/
theorem berryProjected_curvature_algebra
    {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [DecidableEq κ]
    (U X Y : Matrix ι κ ℂ) (B C : Matrix ι ι ℂ)
    (hX : Xᴴ * U + Uᴴ * X = 0) (hY : Yᴴ * U + Uᴴ * Y = 0)
    (hB : Bᴴ = -B) (hC : Cᴴ = -C) :
    let a := Uᴴ * (X + B * U)
    let b := Uᴴ * (Y + C * U)
    Xᴴ * Y - Yᴴ * X + Xᴴ * C * U - Yᴴ * B * U +
        Uᴴ * (C * X - B * Y) + a * b - b * a =
      Uᴴ * (B * C - C * B) * U +
        (X + B * U)ᴴ * (1 - U * Uᴴ) * (Y + C * U) -
        (Y + C * U)ᴴ * (1 - U * Uᴴ) * (X + B * U) := by
  let D := X + B * U
  let E := Y + C * U
  have hx : Xᴴ * U = -(Uᴴ * X) := eq_neg_of_add_eq_zero_left hX
  have hy : Yᴴ * U = -(Uᴴ * Y) := eq_neg_of_add_eq_zero_left hY
  have hd : Dᴴ * U = -(Uᴴ * D) := by
    simp only [D, Matrix.conjTranspose_add, Matrix.conjTranspose_mul, hB,
      Matrix.add_mul, Matrix.mul_add, Matrix.neg_mul, Matrix.mul_neg,
      Matrix.mul_assoc, hx]
    abel
  have he : Eᴴ * U = -(Uᴴ * E) := by
    simp only [E, Matrix.conjTranspose_add, Matrix.conjTranspose_mul, hC,
      Matrix.add_mul, Matrix.mul_add, Matrix.neg_mul, Matrix.mul_neg,
      Matrix.mul_assoc, hy]
    abel
  have hp (A K : Matrix ι κ ℂ) :
      Aᴴ * (U * Uᴴ) * K = (Aᴴ * U) * (Uᴴ * K) := by
    simp only [Matrix.mul_assoc]
  have hproj :
      Dᴴ * (1 - U * Uᴴ) * E - Eᴴ * (1 - U * Uᴴ) * D =
        Dᴴ * E - Eᴴ * D + (Uᴴ * D) * (Uᴴ * E) - (Uᴴ * E) * (Uᴴ * D) := by
    simp only [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_one]
    rw [hp D E, hp E D, hd, he]
    simp only [Matrix.neg_mul]
    abel
  have hbase :
      Uᴴ * (B * C - C * B) * U + Dᴴ * E - Eᴴ * D =
        Xᴴ * Y - Yᴴ * X + Xᴴ * C * U - Yᴴ * B * U +
          Uᴴ * (C * X - B * Y) := by
    simp only [D, E, Matrix.conjTranspose_add, Matrix.conjTranspose_mul,
      hB, hC, Matrix.add_mul, Matrix.mul_add,
      Matrix.sub_mul, Matrix.mul_sub, Matrix.neg_mul, Matrix.mul_neg, Matrix.mul_assoc]
    abel
  change _ = Uᴴ * (B * C - C * B) * U +
    Dᴴ * (1 - U * Uᴴ) * E - Eᴴ * (1 - U * Uᴴ) * D
  conv_rhs => rw [add_sub_assoc, hproj]
  rw [show (X + B * U) = D from rfl, show (Y + C * U) = E from rfl]
  rw [← hbase]
  abel

/-- The normal-frame term depends only on the projector, its derivatives,
and the ambient connection, rather than a choice of frame. -/
theorem berryProjected_normal_algebra
    {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [DecidableEq κ]
    (U X Y : Matrix ι κ ℂ) (B C : Matrix ι ι ℂ)
    (hU : Uᴴ * U = 1)
    (hX : Xᴴ * U + Uᴴ * X = 0) (hY : Yᴴ * U + Uᴴ * Y = 0) :
    let S := 1 - U * Uᴴ
    let K := X * Uᴴ + U * Xᴴ + S * B
    let L := Y * Uᴴ + U * Yᴴ + S * C
    (X + B * U)ᴴ * S * (Y + C * U) -
        (Y + C * U)ᴴ * S * (X + B * U) =
      Uᴴ * (Kᴴ * L - Lᴴ * K) * U := by
  let S := 1 - U * Uᴴ
  have hs : Sᴴ = S := by simp [S, Matrix.conjTranspose_sub, Matrix.conjTranspose_mul]
  have hs2 : S * S = S := by
    have hp : U * (Uᴴ * (U * Uᴴ)) = U * Uᴴ := by
      rw [← Matrix.mul_assoc Uᴴ U Uᴴ, hU, Matrix.one_mul]
    dsimp [S]
    simp only [Matrix.sub_mul, Matrix.mul_sub, Matrix.one_mul, Matrix.mul_one,
      Matrix.mul_assoc, hp]
    abel
  have hx : Xᴴ * U = -(Uᴴ * X) := eq_neg_of_add_eq_zero_left hX
  have hy : Yᴴ * U = -(Uᴴ * Y) := eq_neg_of_add_eq_zero_left hY
  have hnormal (T : Matrix ι κ ℂ) (M : Matrix ι ι ℂ)
      (ht : Tᴴ * U = -(Uᴴ * T)) :
      S * (T + M * U) = (T * Uᴴ + U * Tᴴ + S * M) * U := by
    simp only [Matrix.mul_add, Matrix.add_mul, Matrix.mul_assoc, hU, Matrix.mul_one, ht,
      Matrix.mul_neg]
    dsimp only [S]
    simp only [Matrix.sub_mul, Matrix.one_mul, Matrix.mul_assoc]
    abel
  have hinner (D E : Matrix ι κ ℂ) :
      Dᴴ * S * E = (S * D)ᴴ * (S * E) := by
    simp only [Matrix.conjTranspose_mul, hs, Matrix.mul_assoc]
    rw [← Matrix.mul_assoc S S E, hs2]
  dsimp only
  rw [hinner (X + B * U) (Y + C * U),
    hinner (Y + C * U) (X + B * U),
    hnormal X B hx, hnormal Y C hy]
  dsimp only [S]
  simp only [Matrix.conjTranspose_mul, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_assoc]

/-- The derivative of the affine ambient extension of the global carrier
projector. -/
def berryCarrierProjectorDifferential :
    (ℝ × ℝ × ℝ) →ₗ[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ where
  toFun v := Matrix.fromBlocks
    (blochProjector v.1 v.2.1 v.2.2 - blochProjector 0 0 0) 0 0 0
  map_add' v w := by
    ext i j
    cases i with
    | inl i =>
      cases j with
      | inl j =>
        simp only [Matrix.fromBlocks_apply₁₁, Matrix.add_apply, Matrix.sub_apply]
        fin_cases i <;> fin_cases j <;>
          simp [blochProjector, Complex.ofReal_add] <;> ring
      | inr j => simp
    | inr i => cases j <;> simp
  map_smul' c v := by
    ext i j
    cases i with
    | inl i =>
      cases j with
      | inl j =>
        simp only [Matrix.fromBlocks_apply₁₁, Matrix.smul_apply, Matrix.sub_apply]
        fin_cases i <;> fin_cases j <;>
          simp [blochProjector, Complex.ofReal_mul] <;> ring
      | inr j => simp
    | inr i => cases j <;> simp

theorem berryCarrierProjector_affine (v : BerryRoundSphere) :
    berryCarrierProjector v =
      Matrix.fromBlocks (blochProjector 0 0 0) 0 0 1 +
        berryCarrierProjectorDifferential (v.1 0, v.1 1, v.1 2) := by
  ext i j
  cases i with
  | inl i => cases j <;> simp [berryCarrierProjector, berryCarrierProjectorDifferential]
  | inr i => cases j <;> simp [berryCarrierProjector, berryCarrierProjectorDifferential]

section Derivatives
open scoped Matrix.Norms.Frobenius

local instance (ι κ : Type*) [Fintype ι] [Fintype κ] :
    TopologicalSpace (Matrix ι κ ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

/-- Differentiation of a rectangular matrix product. -/
theorem berryMatrix_deriv_mul
    {ι κ ν : Type*} [Fintype ι] [Fintype κ] [Fintype ν]
    (A : ℝ → Matrix ι κ ℂ) (B : ℝ → Matrix κ ν ℂ)
    (A' : Matrix ι κ ℂ) (B' : Matrix κ ν ℂ) (t : ℝ)
    (hA : HasDerivAt A A' t) (hB : HasDerivAt B B' t) :
    HasDerivAt (fun s => A s * B s) (A' * B t + A t * B') t := by
  let L : Matrix ι κ ℂ →L[ℝ] Matrix κ ν ℂ →L[ℝ] Matrix ι ν ℂ :=
    (LinearMap.toContinuousLinearMap.comp (mulLinearMap ℝ)).toContinuousLinearMap
  have h := (L.hasFDerivAt.comp_hasDerivAt t hA).clm_apply hB
  simpa [L] using h

/-- Real differentiation commutes with the Hermitian adjoint. -/
theorem berryMatrix_deriv_adjoint
    {ι κ : Type*} [Fintype ι] [Fintype κ]
    (A : ℝ → Matrix ι κ ℂ) (A' : Matrix ι κ ℂ) (t : ℝ)
    (hA : HasDerivAt A A' t) :
    HasDerivAt (fun s => (A s)ᴴ) A'ᴴ t := by
  let L : Matrix ι κ ℂ →ₗ[ℝ] Matrix κ ι ℂ := {
    toFun := Matrix.conjTranspose
    map_add' := Matrix.conjTranspose_add
    map_smul' := by
      intro c M
      simp }
  have h := L.toContinuousLinearMap.hasFDerivAt.comp_hasDerivAt t hA
  convert h using 1
  · rfl
  · rfl

/-- Differentiating an orthonormal frame gives the infinitesimal
skew-adjointness needed in the projected curvature formula. -/
theorem berryMatrix_deriv_orthonormal
    {ι κ : Type*} [Fintype ι] [Fintype κ] [DecidableEq κ]
    (U : ℝ → Matrix ι κ ℂ) (X : Matrix ι κ ℂ) (t : ℝ)
    (hU : HasDerivAt U X t) (horth : ∀ s, (U s)ᴴ * U s = 1) :
    Xᴴ * U t + (U t)ᴴ * X = 0 := by
  have h := berryMatrix_deriv_mul _ _ _ _ t (berryMatrix_deriv_adjoint U X t hU) hU
  have he : (fun s => (U s)ᴴ * U s) = fun _ => 1 := funext horth
  rw [he] at h
  exact h.unique (hasDerivAt_const t _)

theorem berryPolarCarrier_deriv_orthonormal (θ φ : ℝ) :
    (BerryBundle.polarCarrierTheta θ φ)ᴴ * BerryBundle.polarCarrierFrame θ φ +
        (BerryBundle.polarCarrierFrame θ φ)ᴴ * BerryBundle.polarCarrierTheta θ φ = 0 ∧
      (BerryBundle.polarCarrierPhi θ φ)ᴴ * BerryBundle.polarCarrierFrame θ φ +
        (BerryBundle.polarCarrierFrame θ φ)ᴴ * BerryBundle.polarCarrierPhi θ φ = 0 := by
  constructor
  · exact berryMatrix_deriv_orthonormal _ _ θ
      (BerryBundle.polarCarrierFrame_theta_deriv θ φ)
      (fun t => BerryBundle.polarCarrierFrame_orthonormal t φ)
  · exact berryMatrix_deriv_orthonormal _ _ φ
      (BerryBundle.polarCarrierFrame_phi_deriv θ φ)
      (fun t => BerryBundle.polarCarrierFrame_orthonormal θ t)

/-- The global projector differential agrees with the derivatives of the
polar carrier frame projection in both coordinate directions. -/
theorem berryCarrierProjectorDifferential_polar (θ φ : ℝ) :
    berryCarrierProjectorDifferential (berryTheta_meridian θ φ) =
        BerryBundle.polarCarrierTheta θ φ * (BerryBundle.polarCarrierFrame θ φ)ᴴ +
          BerryBundle.polarCarrierFrame θ φ * (BerryBundle.polarCarrierTheta θ φ)ᴴ ∧
      berryCarrierProjectorDifferential (berryTheta_longitude θ φ) =
        BerryBundle.polarCarrierPhi θ φ * (BerryBundle.polarCarrierFrame θ φ)ᴴ +
          BerryBundle.polarCarrierFrame θ φ * (BerryBundle.polarCarrierPhi θ φ)ᴴ := by
  let D := berryCarrierProjectorDifferential.toContinuousLinearMap
  let P₀ : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
    Matrix.fromBlocks (blochProjector 0 0 0) 0 0 1
  have hp (t u : ℝ) :
      P₀ + D (berryTheta_sphere t u) =
        BerryBundle.polarCarrierFrame t u * (BerryBundle.polarCarrierFrame t u)ᴴ := by
    rw [← berryCarrierProjector_polar, berryCarrierProjector_affine]
    rw [berrySphericalUnit_eq_berryTheta_sphere]
    rfl
  constructor
  · have hd := (D.hasFDerivAt.comp_hasDerivAt θ
      (berryTheta_sphere_meridian_deriv θ φ)).const_add P₀
    have hu := berryMatrix_deriv_mul _ _ _ _ θ
      (BerryBundle.polarCarrierFrame_theta_deriv θ φ)
      (berryMatrix_deriv_adjoint _ _ θ (BerryBundle.polarCarrierFrame_theta_deriv θ φ))
    have he : (fun t => P₀ + D (berryTheta_sphere t φ)) =
        fun t => BerryBundle.polarCarrierFrame t φ *
          (BerryBundle.polarCarrierFrame t φ)ᴴ := funext (fun t => hp t φ)
    change HasDerivAt (fun t => P₀ + D (berryTheta_sphere t φ)) _ θ at hd
    rw [he] at hd
    simpa [D] using hd.unique hu
  · have hd := (D.hasFDerivAt.comp_hasDerivAt φ
      (berryTheta_sphere_longitude_deriv θ φ)).const_add P₀
    have hu := berryMatrix_deriv_mul _ _ _ _ φ
      (BerryBundle.polarCarrierFrame_phi_deriv θ φ)
      (berryMatrix_deriv_adjoint _ _ φ (BerryBundle.polarCarrierFrame_phi_deriv θ φ))
    have he : (fun t => P₀ + D (berryTheta_sphere θ t)) =
        fun t => BerryBundle.polarCarrierFrame θ t *
          (BerryBundle.polarCarrierFrame θ t)ᴴ := funext (fun t => hp θ t)
    change HasDerivAt (fun t => P₀ + D (berryTheta_sphere θ t)) _ φ at hd
    rw [he] at hd
    simpa [D] using hd.unique hu

/-- The normal ambient derivative of the carrier projection. -/
def berryProjectedNormalMap
    (P : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (A : (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :
    (ℝ × ℝ × ℝ) →ₗ[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  berryCarrierProjectorDifferential +
    (mulLeftLinearMap (Fin 2 ⊕ Fin 431) ℝ (1 - P)).comp A.toLinearMap

/-- Ambient alternating form whose compression is the projected curvature. -/
def berryProjectedAmbientForm
    (P : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (A : (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (DA : (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ) :
    (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  let K := berryProjectedNormalMap P A
  LinearMap.mk₂ ℝ
    (fun x y => DA x y - DA y x + A x * A y - A y * A x +
      (K x)ᴴ * K y - (K y)ᴴ * K x)
    (by
      intro x y z
      simp only [map_add, add_apply, Matrix.conjTranspose_add,
        Matrix.add_mul, Matrix.mul_add]
      abel)
    (by
      intro c x y
      simp only [map_smul, smul_apply, Matrix.conjTranspose_smul,
        star_trivial, Matrix.smul_mul, Matrix.mul_smul, smul_add, smul_sub])
    (by
      intro x y z
      simp only [map_add, add_apply, Matrix.conjTranspose_add,
        Matrix.add_mul, Matrix.mul_add]
      abel)
    (by
      intro c x y
      simp only [map_smul, smul_apply, Matrix.conjTranspose_smul,
        star_trivial, Matrix.smul_mul, Matrix.mul_smul, smul_add, smul_sub])

theorem berryProjectedAmbientForm_alternating
    (P : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (A : (ℝ × ℝ × ℝ) →L[ℝ] Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (DA : (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (x : ℝ × ℝ × ℝ) : berryProjectedAmbientForm P A DA x x = 0 := by
  simp [berryProjectedAmbientForm]

set_option maxHeartbeats 1000000 in
/-- Smoothness of the actual carrier frame supplies equal mixed derivatives. -/
theorem berryPolarCarrier_mixed_deriv (θ φ : ℝ) :
    ∃ Z : Matrix (Fin 2 ⊕ Fin 431) (Fin 432) ℂ,
      HasDerivAt (fun t => BerryBundle.polarCarrierPhi t φ) Z θ ∧
      HasDerivAt (fun t => BerryBundle.polarCarrierTheta θ t) Z φ := by
  let F := fun z : ℝ × ℝ => BerryBundle.polarCarrierFrame z.1 z.2
  let v : ℝ × ℝ := (1, 0)
  let w : ℝ × ℝ := (0, 1)
  have hs : ContDiff ℝ ⊤ F := BerryBundle.polarCarrierFrame_smooth
  have hf : Differentiable ℝ F := hs.differentiable (by simp)
  have hd : Differentiable ℝ (fderiv ℝ F) :=
    (hs.fderiv_right (m := 1) (by simp)).differentiable (by simp)
  have hθ (t u : ℝ) :
      BerryBundle.polarCarrierTheta t u = fderiv ℝ F (t, u) v := by
    have h := (hf (t, u)).hasFDerivAt.comp_hasDerivAt t
      ((hasDerivAt_id t).prodMk (hasDerivAt_const t u))
    have h' : HasDerivAt (fun s => BerryBundle.polarCarrierFrame s u)
        (fderiv ℝ F (t, u) v) t := by
      convert h using 1; rfl
    exact (BerryBundle.polarCarrierFrame_theta_deriv t u).unique h'
  have hφ (t u : ℝ) :
      BerryBundle.polarCarrierPhi t u = fderiv ℝ F (t, u) w := by
    have h := (hf (t, u)).hasFDerivAt.comp_hasDerivAt u
      ((hasDerivAt_const u t).prodMk (hasDerivAt_id u))
    have h' : HasDerivAt (fun s => BerryBundle.polarCarrierFrame t s)
        (fderiv ℝ F (t, u) w) u := by
      convert h using 1; rfl
    exact (BerryBundle.polarCarrierFrame_phi_deriv t u).unique h'
  have hy : HasDerivAt (fun t => fderiv ℝ F (t, φ) w)
      (fderiv ℝ (fderiv ℝ F) (θ, φ) v w) θ := by
    have h := ((hd (θ, φ)).hasFDerivAt.comp_hasDerivAt θ
      ((hasDerivAt_id θ).prodMk (hasDerivAt_const θ φ))).clm_apply
        (hasDerivAt_const θ w)
    simpa [v] using h
  have hx : HasDerivAt (fun t => fderiv ℝ F (θ, t) v)
      (fderiv ℝ (fderiv ℝ F) (θ, φ) w v) φ := by
    have h := ((hd (θ, φ)).hasFDerivAt.comp_hasDerivAt φ
      ((hasDerivAt_const φ θ).prodMk (hasDerivAt_id φ))).clm_apply
        (hasDerivAt_const φ v)
    simpa [w] using h
  have hsymm : fderiv ℝ (fderiv ℝ F) (θ, φ) v w =
      fderiv ℝ (fderiv ℝ F) (θ, φ) w v :=
    (hs.contDiffAt.isSymmSndFDerivAt (by simp)).eq v w
  refine ⟨fderiv ℝ (fderiv ℝ F) (θ, φ) v w, ?_, ?_⟩
  · convert hy using 1
    funext t
    exact hφ t φ
  · rw [hsymm]
    convert hx using 1
    funext t
    exact hθ θ t

/-- The projected curvature formula follows from first derivatives of the
frame and ambient coefficients, and equality of the mixed frame derivatives. -/
theorem berryProjected_curvature_of_jets
    {ι κ : Type*} [Fintype ι] [DecidableEq ι] [Fintype κ] [DecidableEq κ]
    (U X Y : ℝ × ℝ → Matrix ι κ ℂ) (B C : ℝ × ℝ → Matrix ι ι ℂ)
    (θ φ : ℝ) (Z : Matrix ι κ ℂ) (dB dC : Matrix ι ι ℂ)
    (hUθ : HasDerivAt (fun t => U (t, φ)) (X (θ, φ)) θ)
    (hUφ : HasDerivAt (fun t => U (θ, t)) (Y (θ, φ)) φ)
    (hYθ : HasDerivAt (fun t => Y (t, φ)) Z θ)
    (hXφ : HasDerivAt (fun t => X (θ, t)) Z φ)
    (hCθ : HasDerivAt (fun t => C (t, φ)) dC θ)
    (hBφ : HasDerivAt (fun t => B (θ, t)) dB φ)
    (hX : (X (θ, φ))ᴴ * U (θ, φ) + (U (θ, φ))ᴴ * X (θ, φ) = 0)
    (hY : (Y (θ, φ))ᴴ * U (θ, φ) + (U (θ, φ))ᴴ * Y (θ, φ) = 0)
    (hB : (B (θ, φ))ᴴ = -B (θ, φ))
    (hC : (C (θ, φ))ᴴ = -C (θ, φ)) :
    ∃ da db : Matrix κ κ ℂ,
      HasDerivAt (fun t => (U (t, φ))ᴴ *
        (Y (t, φ) + C (t, φ) * U (t, φ))) da θ ∧
      HasDerivAt (fun t => (U (θ, t))ᴴ *
        (X (θ, t) + B (θ, t) * U (θ, t))) db φ ∧
      da - db +
          ((U (θ, φ))ᴴ * (X (θ, φ) + B (θ, φ) * U (θ, φ))) *
            ((U (θ, φ))ᴴ * (Y (θ, φ) + C (θ, φ) * U (θ, φ))) -
          ((U (θ, φ))ᴴ * (Y (θ, φ) + C (θ, φ) * U (θ, φ))) *
            ((U (θ, φ))ᴴ * (X (θ, φ) + B (θ, φ) * U (θ, φ))) =
        (U (θ, φ))ᴴ * (dC - dB + B (θ, φ) * C (θ, φ) -
          C (θ, φ) * B (θ, φ)) * U (θ, φ) +
        (X (θ, φ) + B (θ, φ) * U (θ, φ))ᴴ *
          (1 - U (θ, φ) * (U (θ, φ))ᴴ) *
          (Y (θ, φ) + C (θ, φ) * U (θ, φ)) -
        (Y (θ, φ) + C (θ, φ) * U (θ, φ))ᴴ *
          (1 - U (θ, φ) * (U (θ, φ))ᴴ) *
          (X (θ, φ) + B (θ, φ) * U (θ, φ)) := by
  have ha := berryMatrix_deriv_mul _ _ _ _ θ
    (berryMatrix_deriv_adjoint _ _ θ hUθ)
    (hYθ.add (berryMatrix_deriv_mul _ _ _ _ θ hCθ hUθ))
  have hb := berryMatrix_deriv_mul _ _ _ _ φ
    (berryMatrix_deriv_adjoint _ _ φ hUφ)
    (hXφ.add (berryMatrix_deriv_mul _ _ _ _ φ hBφ hUφ))
  refine ⟨_, _, ha, hb, ?_⟩
  have hg := berryProjected_curvature_algebra (U (θ, φ)) (X (θ, φ)) (Y (θ, φ))
    (B (θ, φ)) (C (θ, φ)) hX hY hB hC
  dsimp only [Pi.add_apply] at hg ⊢
  simp only [Matrix.mul_add, Matrix.add_mul, Matrix.mul_sub, Matrix.sub_mul,
    Matrix.mul_assoc] at hg ⊢
  rw [← sub_eq_zero] at hg ⊢
  abel_nf at hg ⊢
  exact hg

/-- Curvature of the actual cut-frame projection of an ambient unitary
connection, including the second-fundamental-form contribution. -/
theorem berryPolarCarrier_projected_curvature
    (B C : ℝ × ℝ → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (θ φ : ℝ) (dB dC : Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hCθ : HasDerivAt (fun t => C (t, φ)) dC θ)
    (hBφ : HasDerivAt (fun t => B (θ, t)) dB φ)
    (hB : (B (θ, φ))ᴴ = -B (θ, φ))
    (hC : (C (θ, φ))ᴴ = -C (θ, φ)) :
    let U := BerryBundle.polarCarrierFrame θ φ
    let X := BerryBundle.polarCarrierTheta θ φ
    let Y := BerryBundle.polarCarrierPhi θ φ
    let a := Uᴴ * (X + B (θ, φ) * U)
    let b := Uᴴ * (Y + C (θ, φ) * U)
    ∃ da db : Matrix (Fin 432) (Fin 432) ℂ,
      HasDerivAt (fun t => (BerryBundle.polarCarrierFrame t φ)ᴴ *
        (BerryBundle.polarCarrierPhi t φ + C (t, φ) *
          BerryBundle.polarCarrierFrame t φ)) da θ ∧
      HasDerivAt (fun t => (BerryBundle.polarCarrierFrame θ t)ᴴ *
        (BerryBundle.polarCarrierTheta θ t + B (θ, t) *
          BerryBundle.polarCarrierFrame θ t)) db φ ∧
      da - db + a * b - b * a =
        Uᴴ * (dC - dB + B (θ, φ) * C (θ, φ) - C (θ, φ) * B (θ, φ)) * U +
        (X + B (θ, φ) * U)ᴴ * (1 - U * Uᴴ) * (Y + C (θ, φ) * U) -
        (Y + C (θ, φ) * U)ᴴ * (1 - U * Uᴴ) * (X + B (θ, φ) * U) := by
  obtain ⟨Z, hYθ, hXφ⟩ := berryPolarCarrier_mixed_deriv θ φ
  obtain ⟨hX, hY⟩ := berryPolarCarrier_deriv_orthonormal θ φ
  exact berryProjected_curvature_of_jets
    (fun z => BerryBundle.polarCarrierFrame z.1 z.2)
    (fun z => BerryBundle.polarCarrierTheta z.1 z.2)
    (fun z => BerryBundle.polarCarrierPhi z.1 z.2) B C θ φ Z dB dC
    (BerryBundle.polarCarrierFrame_theta_deriv θ φ)
    (BerryBundle.polarCarrierFrame_phi_deriv θ φ)
    hYθ hXφ hCθ hBφ hX hY hB hC

/-- The angular curvature of an ambient one-form projected onto the Berry
carrier, with ambient curvature and normal-frame contributions separated. -/
theorem berryPolarCarrier_ambient_curvature
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (DA : (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (θ φ : ℝ) (hA : HasFDerivAt A DA (berryTheta_sphere θ φ))
    (hskew : ∀ v, (A (berryTheta_sphere θ φ) v)ᴴ =
      -A (berryTheta_sphere θ φ) v) :
    let U := BerryBundle.polarCarrierFrame θ φ
    let X := BerryBundle.polarCarrierTheta θ φ
    let Y := BerryBundle.polarCarrierPhi θ φ
    let B := A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
    let C := A (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
    let a := Uᴴ * (X + B * U)
    let b := Uᴴ * (Y + C * U)
    ∃ da db : Matrix (Fin 432) (Fin 432) ℂ,
      HasDerivAt (fun t => (BerryBundle.polarCarrierFrame t φ)ᴴ *
        (BerryBundle.polarCarrierPhi t φ +
          A (berryTheta_sphere t φ) (berryTheta_longitude t φ) *
            BerryBundle.polarCarrierFrame t φ)) da θ ∧
      HasDerivAt (fun t => (BerryBundle.polarCarrierFrame θ t)ᴴ *
        (BerryBundle.polarCarrierTheta θ t +
          A (berryTheta_sphere θ t) (berryTheta_meridian θ t) *
            BerryBundle.polarCarrierFrame θ t)) db φ ∧
      da - db + a * b - b * a =
        Uᴴ * (Real.sin θ •
          (DA (berryTheta_meridian θ φ) (berryTheta_unit_longitude φ) -
            DA (berryTheta_unit_longitude φ) (berryTheta_meridian θ φ) +
            B * A (berryTheta_sphere θ φ) (berryTheta_unit_longitude φ) -
            A (berryTheta_sphere θ φ) (berryTheta_unit_longitude φ) * B)) * U +
        (X + B * U)ᴴ * (1 - U * Uᴴ) * (Y + C * U) -
        (Y + C * U)ᴴ * (1 - U * Uᴴ) * (X + B * U) := by
  let B := fun z : ℝ × ℝ => A (berryTheta_sphere z.1 z.2)
    (berryTheta_meridian z.1 z.2)
  let C := fun z : ℝ × ℝ => A (berryTheta_sphere z.1 z.2)
    (berryTheta_longitude z.1 z.2)
  obtain ⟨hC, hB, hdiff⟩ := berryTheta_pullback_exterior_deriv A DA θ φ hA
  obtain ⟨da, db, ha, hb, hcurv⟩ := berryPolarCarrier_projected_curvature B C θ φ
    _ _ hC hB (hskew _) (hskew _)
  refine ⟨da, db, ha, hb, ?_⟩
  dsimp only [B, C] at hcurv ⊢
  rw [hcurv]
  congr 2
  rw [hdiff, berryTheta_longitude_eq_smul]
  simp only [map_smul, Matrix.mul_smul, Matrix.smul_mul, smul_sub, smul_add]

/-- The projected angular curvature is the compression of the alternating
ambient form built from the global carrier projector and its differential. -/
theorem berryPolarCarrier_global_form_curvature
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (DA : (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (θ φ : ℝ) (hA : HasFDerivAt A DA (berryTheta_sphere θ φ))
    (hskew : ∀ v, (A (berryTheta_sphere θ φ) v)ᴴ =
      -A (berryTheta_sphere θ φ) v) :
    let U := BerryBundle.polarCarrierFrame θ φ
    let X := BerryBundle.polarCarrierTheta θ φ
    let Y := BerryBundle.polarCarrierPhi θ φ
    let B := A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
    let C := A (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
    let a := Uᴴ * (X + B * U)
    let b := Uᴴ * (Y + C * U)
    let Ω := berryProjectedAmbientForm (berryCarrierProjector (berrySphericalUnit θ φ))
      (A (berryTheta_sphere θ φ)) DA
    ∃ da db : Matrix (Fin 432) (Fin 432) ℂ,
      HasDerivAt (fun t => (BerryBundle.polarCarrierFrame t φ)ᴴ *
        (BerryBundle.polarCarrierPhi t φ +
          A (berryTheta_sphere t φ) (berryTheta_longitude t φ) *
            BerryBundle.polarCarrierFrame t φ)) da θ ∧
      HasDerivAt (fun t => (BerryBundle.polarCarrierFrame θ t)ᴴ *
        (BerryBundle.polarCarrierTheta θ t +
          A (berryTheta_sphere θ t) (berryTheta_meridian θ t) *
            BerryBundle.polarCarrierFrame θ t)) db φ ∧
      da - db + a * b - b * a =
        Real.sin θ • (Uᴴ * Ω (berryTheta_meridian θ φ)
          (berryTheta_unit_longitude φ) * U) := by
  let U := BerryBundle.polarCarrierFrame θ φ
  let X := BerryBundle.polarCarrierTheta θ φ
  let Y := BerryBundle.polarCarrierPhi θ φ
  let B := A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ)
  let C := A (berryTheta_sphere θ φ) (berryTheta_longitude θ φ)
  let K := berryProjectedNormalMap (berryCarrierProjector (berrySphericalUnit θ φ))
    (A (berryTheta_sphere θ φ))
  have hK (v : ℝ × ℝ × ℝ) :
      K v = berryCarrierProjectorDifferential v + (1 - U * Uᴴ) *
        A (berryTheta_sphere θ φ) v := by
    simp [K, berryProjectedNormalMap, berryCarrierProjector_polar, U]
  have hθ : K (berryTheta_meridian θ φ) =
      X * Uᴴ + U * Xᴴ + (1 - U * Uᴴ) * B := by
    rw [hK, (berryCarrierProjectorDifferential_polar θ φ).1]
  have hφ : K (berryTheta_longitude θ φ) =
      Y * Uᴴ + U * Yᴴ + (1 - U * Uᴴ) * C := by
    rw [hK, (berryCarrierProjectorDifferential_polar θ φ).2]
  have hn := berryProjected_normal_algebra U X Y B C
    (BerryBundle.polarCarrierFrame_orthonormal θ φ)
    (berryPolarCarrier_deriv_orthonormal θ φ).1
    (berryPolarCarrier_deriv_orthonormal θ φ).2
  have hn' : (X + B * U)ᴴ * (1 - U * Uᴴ) * (Y + C * U) -
        (Y + C * U)ᴴ * (1 - U * Uᴴ) * (X + B * U) =
      Uᴴ * ((K (berryTheta_meridian θ φ))ᴴ * K (berryTheta_longitude θ φ) -
        (K (berryTheta_longitude θ φ))ᴴ * K (berryTheta_meridian θ φ)) * U := by
    simpa only [hθ, hφ] using hn
  obtain ⟨da, db, ha, hb, hc⟩ := berryPolarCarrier_ambient_curvature A DA θ φ hA hskew
  refine ⟨da, db, ha, hb, ?_⟩
  rw [hc]
  change Uᴴ * (Real.sin θ • _) * U +
      (X + B * U)ᴴ * (1 - U * Uᴴ) * (Y + C * U) -
        (Y + C * U)ᴴ * (1 - U * Uᴴ) * (X + B * U) = _
  rw [add_sub_assoc, hn']
  rw [berryTheta_longitude_eq_smul, map_smul]
  simp only [Matrix.conjTranspose_smul, star_trivial, Matrix.mul_smul, Matrix.smul_mul,
    ← smul_sub, ← smul_add]
  simp only [berryProjectedAmbientForm, LinearMap.mk₂_apply, Matrix.mul_add,
    Matrix.add_mul, Matrix.mul_sub, Matrix.sub_mul]
  dsimp only [U, K]
  abel

/-- The projected curvature form, expressed without choosing a polar frame. -/
def berryProjectedSphereForm
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (DA : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (v : BerryRoundSphere) :
    (ℝ × ℝ × ℝ) →ₗ[ℝ] (ℝ × ℝ × ℝ) →ₗ[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ :=
  let x := (v.1 0, v.1 1, v.1 2)
  berryProjectedAmbientForm (berryCarrierProjector v) (A x) (DA x)

theorem berryProjectedSphereForm_alternating
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (DA : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (v : BerryRoundSphere) (x : ℝ × ℝ × ℝ) :
    berryProjectedSphereForm A DA v x x = 0 :=
  berryProjectedAmbientForm_alternating _ _ _ _

set_option maxHeartbeats 1000000 in
/-- Entrywise continuity of the ambient one-form and its derivative makes
the projected sphere curvature form entrywise continuous. -/
theorem berryProjectedSphereForm_entry_continuous
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (DA : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ∀ x i j, Continuous (fun v : BerryRoundSphere =>
      A (v.1 0, v.1 1, v.1 2) x i j))
    (hDA : ∀ x y i j, Continuous (fun v : BerryRoundSphere =>
      DA (v.1 0, v.1 1, v.1 2) x y i j))
    (x y : ℝ × ℝ × ℝ) (i j : Fin 2 ⊕ Fin 431) :
    Continuous (fun v => berryProjectedSphereForm A DA v x y i j) := by
  have hK (z : ℝ × ℝ × ℝ) (i j : Fin 2 ⊕ Fin 431) :
      Continuous (fun v : BerryRoundSphere =>
        berryProjectedNormalMap (berryCarrierProjector v)
          (A (v.1 0, v.1 1, v.1 2)) z i j) := by
    simp only [berryProjectedNormalMap, LinearMap.add_apply, LinearMap.comp_apply,
      mulLeftLinearMap_apply, ContinuousLinearMap.coe_coe, Matrix.add_apply,
      Matrix.mul_apply, Matrix.sub_apply]
    apply Continuous.add continuous_const
    apply continuous_finsetSum
    intro k _
    exact (continuous_const.sub (berryCarrierProjector_entry_continuous i k)).mul (hA z k j)
  have hprod
      (F G : BerryRoundSphere → Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
      (hF : ∀ i j, Continuous (fun v => F v i j))
      (hG : ∀ i j, Continuous (fun v => G v i j)) :
      Continuous (fun v => (F v * G v) i j) := by
    simp only [Matrix.mul_apply]
    apply continuous_finsetSum
    intro k _
    exact (hF i k).mul (hG k j)
  let F := fun (z : ℝ × ℝ × ℝ) (v : BerryRoundSphere) => A (v.1 0, v.1 1, v.1 2) z
  let K := fun (z : ℝ × ℝ × ℝ) (v : BerryRoundSphere) =>
    berryProjectedNormalMap (berryCarrierProjector v)
    (A (v.1 0, v.1 1, v.1 2)) z
  have hKstar (z : ℝ × ℝ × ℝ) (i j : Fin 2 ⊕ Fin 431) :
      Continuous (fun v : BerryRoundSphere => (K z v)ᴴ i j) := by
    convert Complex.continuous_conj.comp (hK z j i) using 1
    rfl
  have hresult :=
    ((((hDA x y i j).sub (hDA y x i j)).add
      (hprod (F x) (F y) (hA x) (hA y))).sub
      (hprod (F y) (F x) (hA y) (hA x))).add
      (hprod (fun v => (K x v)ᴴ) (K y) (hKstar x) (hK y))
  have hresult := hresult.sub
    (hprod (fun v => (K y v)ᴴ) (K x) (hKstar y) (hK x))
  convert hresult using 1
  funext v
  simp only [berryProjectedSphereForm, berryProjectedAmbientForm, LinearMap.mk₂_apply,
    Matrix.add_apply, Matrix.sub_apply, Pi.add_apply, Pi.sub_apply]
  rfl

/-- The global form supplies the polar curvature equation used by the
sphere-energy bridge. -/
theorem berryProjectedSphereForm_polar_curvature
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (DA : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (θ φ : ℝ) (hA : HasFDerivAt A (DA (berryTheta_sphere θ φ)) (berryTheta_sphere θ φ))
    (hskew : ∀ v, (A (berryTheta_sphere θ φ) v)ᴴ =
      -A (berryTheta_sphere θ φ) v) :
    let U := BerryBundle.polarCarrierFrame θ φ
    let a := Uᴴ * (BerryBundle.polarCarrierTheta θ φ +
      A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ) * U)
    let b := Uᴴ * (BerryBundle.polarCarrierPhi θ φ +
      A (berryTheta_sphere θ φ) (berryTheta_longitude θ φ) * U)
    ∃ da db : Matrix (Fin 432) (Fin 432) ℂ,
      HasDerivAt (fun t => (BerryBundle.polarCarrierFrame t φ)ᴴ *
        (BerryBundle.polarCarrierPhi t φ +
          A (berryTheta_sphere t φ) (berryTheta_longitude t φ) *
            BerryBundle.polarCarrierFrame t φ)) da θ ∧
      HasDerivAt (fun t => (BerryBundle.polarCarrierFrame θ t)ᴴ *
        (BerryBundle.polarCarrierTheta θ t +
          A (berryTheta_sphere θ t) (berryTheta_meridian θ t) *
            BerryBundle.polarCarrierFrame θ t)) db φ ∧
      da - db + a * b - b * a =
        Real.sin θ • berryPolarAmbientCurvature (berryProjectedSphereForm A DA) φ θ := by
  obtain ⟨da, db, ha, hb, hc⟩ :=
    berryPolarCarrier_global_form_curvature A (DA (berryTheta_sphere θ φ)) θ φ hA hskew
  refine ⟨da, db, ha, hb, ?_⟩
  rw [hc]
  simp only [berryPolarAmbientCurvature,
    berryAmbientDual_polar _ (berryProjectedSphereForm_alternating A DA)]
  simp only [berryProjectedSphereForm, berrySphericalUnit_eq_berryTheta_sphere]

/-- Angular coefficients of the projected ambient connection. -/
def berryProjectedPolarMeridian
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (φ θ : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  let U := BerryBundle.polarCarrierFrame θ φ
  Uᴴ * (BerryBundle.polarCarrierTheta θ φ +
    A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ) * U)

def berryProjectedPolarLongitude
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (φ θ : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  let U := BerryBundle.polarCarrierFrame θ φ
  Uᴴ * (BerryBundle.polarCarrierPhi θ φ +
    A (berryTheta_sphere θ φ) (berryTheta_longitude θ φ) * U)

/-- For a projected ambient unitary connection the curvature equation,
skewness, polar endpoint condition and actual seam law are automatic. -/
theorem berryProjectedSphereForm_central_energy_strict
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (DA : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ∀ x i j, Continuous (fun v : BerryRoundSphere =>
      A (v.1 0, v.1 1, v.1 2) x i j))
    (hDA : ∀ x y i j, Continuous (fun v : BerryRoundSphere =>
      DA (v.1 0, v.1 1, v.1 2) x y i j))
    (hderiv : ∀ θ φ, HasFDerivAt A (DA (berryTheta_sphere θ φ)) (berryTheta_sphere θ φ))
    (hunitary : ∀ θ φ v, (A (berryTheta_sphere θ φ) v)ᴴ =
      -A (berryTheta_sphere θ φ) v)
    (p da db : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
    (hmid : (p 0 Real.pi)ᴴ * p Real.pi Real.pi =
      Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1)
    (ha : ContinuousOn (fun z : ℝ × ℝ => berryProjectedPolarMeridian A z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (hdb : ContinuousOn (fun z : ℝ × ℝ => db z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (fun y => berryProjectedPolarMeridian A y θ) (db φ θ) φ)
    (hpstart : ∀ φ ∈ Set.Icc l r, p φ 0 = 1)
    (hp : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (p φ) (-(berryProjectedPolarMeridian A φ θ * p φ θ)) θ)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (berryProjectedPolarLongitude A φ) (da φ θ) θ) :
    Real.pi + Real.pi * (431 / 432) <
      ∫ v, berryAmbientDensity (berryAmbientDual (berryProjectedSphereForm A DA)) v
        ∂berryRoundArea := by
  apply berryAmbientTwoForm_central_energy_strict_of_curvature
    (berryProjectedSphereForm A DA) (berryProjectedSphereForm_entry_continuous A DA hA hDA)
    (berryProjectedSphereForm_alternating A DA) p (berryProjectedPolarMeridian A)
    (berryProjectedPolarLongitude A) da db hl hr hmid ha hdb haderiv hpstart hp
  · intro φ _ θ _
    have h := (BerryBundle.polarCarrierFrame_perturbed_skew θ φ
      (A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ))
      (A (berryTheta_sphere θ φ) (berryTheta_longitude θ φ))
      (hunitary θ φ _) (hunitary θ φ _)).1
    simpa only [berryProjectedPolarMeridian, Matrix.mul_add, Matrix.mul_assoc] using h
  · exact hb
  · intro φ hφ θ hθ
    obtain ⟨d₁, d₂, hd₁, hd₂, hc⟩ :=
      berryProjectedSphereForm_polar_curvature A DA θ φ (hderiv θ φ) (hunitary θ φ)
    have he₁ : da φ θ = d₁ := (hb φ hφ θ hθ).unique hd₁
    have hφ' : φ ∈ Set.Icc l r := ⟨le_trans hl.le hφ.1, le_trans hφ.2 hr.le⟩
    have he₂ : db φ θ = d₂ := (haderiv φ hφ' θ hθ).unique hd₂
    simpa only [he₁, he₂, berryProjectedPolarMeridian, berryProjectedPolarLongitude] using hc
  · intro φ _
    have hbase := (BerryBundle.polarCarrierFrame_projected_coefficients 0 φ).2
    have hbase' := (BerryBundle.polarCarrierFrame_projected_coefficients Real.pi φ).2
    have hz := berryTheta_longitude_poles (fun φ θ => A (berryTheta_sphere θ φ)) φ
    simp only [berryProjectedPolarLongitude, hz.1, hz.2, Matrix.zero_mul, add_zero]
    exact ⟨hbase, hbase'⟩
  · intro θ _
    have h := BerryBundle.polarCarrierFrame_perturbed_meridian_seam θ
      (A (berryTheta_sphere θ 0) (berryTheta_meridian θ 0))
    simpa [berryProjectedPolarMeridian, Matrix.mul_add, Matrix.mul_assoc,
      berryTheta_sphere, berryTheta_meridian] using h

/-- Regular projected coefficients construct their own continuous unitary
transport; the strict bound holds if its midpoint is central. -/
theorem berryProjectedSphereForm_transport_and_central_bound
    (A : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (DA : (ℝ × ℝ × ℝ) → (ℝ × ℝ × ℝ) →L[ℝ] (ℝ × ℝ × ℝ) →L[ℝ]
      Matrix (Fin 2 ⊕ Fin 431) (Fin 2 ⊕ Fin 431) ℂ)
    (hA : ∀ x i j, Continuous (fun v : BerryRoundSphere =>
      A (v.1 0, v.1 1, v.1 2) x i j))
    (hDA : ∀ x y i j, Continuous (fun v : BerryRoundSphere =>
      DA (v.1 0, v.1 1, v.1 2) x y i j))
    (hderiv : ∀ θ φ, HasFDerivAt A (DA (berryTheta_sphere θ φ)) (berryTheta_sphere θ φ))
    (hunitary : ∀ θ φ v, (A (berryTheta_sphere θ φ) v)ᴴ =
      -A (berryTheta_sphere θ φ) v)
    (da db : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    {l r : ℝ} (hl : l < 0) (hr : 2 * Real.pi < r)
    (ha : ContinuousOn (fun z : ℝ × ℝ => berryProjectedPolarMeridian A z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (hdb : ContinuousOn (fun z : ℝ × ℝ => db z.1 z.2)
      (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi))
    (haderiv : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (fun y => berryProjectedPolarMeridian A y θ) (db φ θ) φ)
    (hb : ∀ φ ∈ Set.Icc (0 : ℝ) (2 * Real.pi), ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      HasDerivAt (berryProjectedPolarLongitude A φ) (da φ θ) θ) :
    ∃ p : ℝ → ℝ → Matrix (Fin 432) (Fin 432) ℂ,
      ContinuousOn (fun z : ℝ × ℝ => p z.1 z.2)
        (Set.Icc l r ×ˢ Set.Icc (0 : ℝ) Real.pi) ∧
      (∀ φ ∈ Set.Icc l r, p φ 0 = 1 ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
          HasDerivAt (p φ) (-(berryProjectedPolarMeridian A φ θ * p φ θ)) θ) ∧
        (∀ θ ∈ Set.Icc (0 : ℝ) Real.pi, p φ θ * (p φ θ)ᴴ = 1)) ∧
      ((p 0 Real.pi)ᴴ * p Real.pi Real.pi =
          Complex.exp (((Real.pi / 432 : ℝ) : ℂ) * Complex.I) • 1 →
        Real.pi + Real.pi * (431 / 432) <
          ∫ v, berryAmbientDensity (berryAmbientDual (berryProjectedSphereForm A DA)) v
            ∂berryRoundArea) := by
  have hskew : ∀ φ ∈ Set.Icc l r, ∀ θ ∈ Set.Icc (0 : ℝ) Real.pi,
      (berryProjectedPolarMeridian A φ θ)ᴴ = -berryProjectedPolarMeridian A φ θ := by
    intro φ _ θ _
    have h := (BerryBundle.polarCarrierFrame_perturbed_skew θ φ
      (A (berryTheta_sphere θ φ) (berryTheta_meridian θ φ))
      (A (berryTheta_sphere θ φ) (berryTheta_longitude θ φ))
      (hunitary θ φ _) (hunitary θ φ _)).1
    simpa only [berryProjectedPolarMeridian, Matrix.mul_add, Matrix.mul_assoc] using h
  obtain ⟨p, hpcont, hp⟩ :=
    berryMatrix_transport_continuous_family_exists (berryProjectedPolarMeridian A)
      (Set.Icc l r) Real.pi_pos.le isCompact_Icc ha hskew
  refine ⟨p, hpcont, hp, ?_⟩
  intro hmid
  exact berryProjectedSphereForm_central_energy_strict A DA hA hDA hderiv hunitary
    p da db hl hr hmid ha hdb haderiv (fun φ hφ => (hp φ hφ).1)
    (fun φ hφ => (hp φ hφ).2.1) hb

end Derivatives
end CHO
