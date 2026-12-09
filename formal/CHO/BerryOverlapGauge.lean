module

public import CHO.BerryBundle

@[expose] public section

noncomputable section
open scoped Topology
namespace CHO.BerryBundle

def planarPhase (x y : ℝ) : ℂ :=
  ((x : ℂ) + Complex.I * (y : ℂ)) / (Real.sqrt (x ^ 2 + y ^ 2) : ℂ)

theorem planarPhase_deriv (x y : ℝ → ℝ) (dx dy t : ℝ)
    (hx : HasDerivAt x dx t) (hy : HasDerivAt y dy t)
    (hxy : 0 < x t ^ 2 + y t ^ 2) :
    HasDerivAt (fun s => planarPhase (x s) (y s))
      (Complex.I * (berryTransitionForm (x t) (y t) dx dy : ℂ) *
        planarPhase (x t) (y t)) t := by
  have hr := ((hx.pow 2).add (hy.pow 2)).sqrt (ne_of_gt hxy)
  have hx' := Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt t hx
  have hy' := (Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt t hy).const_mul Complex.I
  have hd := Complex.ofRealCLM.hasFDerivAt.comp_hasDerivAt t hr
  have hn := hx'.add hy'
  have hroot : Real.sqrt (x t ^ 2 + y t ^ 2) ≠ 0 :=
    ne_of_gt (Real.sqrt_pos.mpr hxy)
  have hc : (Real.sqrt (x t ^ 2 + y t ^ 2) : ℂ) ≠ 0 := by exact_mod_cast hroot
  have h := hn.div hd hc
  convert h using 1
  · rfl
  · simp only [planarPhase, berryTransitionForm, berryAzimuth, Function.comp_apply,
      Pi.add_apply, Pi.pow_apply, Complex.ofRealCLM_apply, Nat.reduceSub, pow_one]
    have hs : (Real.sqrt (x t ^ 2 + y t ^ 2) : ℂ) ^ 2 =
        ((x t : ℂ) ^ 2 + (y t : ℂ) ^ 2) := by
      exact_mod_cast (Real.sq_sqrt hxy.le)
    have hxyc : (x t : ℂ) ^ 2 + (y t : ℂ) ^ 2 ≠ 0 := by
      exact_mod_cast ne_of_gt hxy
    push_cast
    field_simp [hc, hxyc]
    rw [hs]
    ring_nf
    rw [Complex.I_sq]
    ring

theorem planarPhase_eq_bundle (p : BlochSphere) :
    planarPhase p.1.1 p.1.2.1 = BerryBundle.phase p := by
  simp [planarPhase, BerryBundle.phase, BerryBundle.xy, Complex.norm_def,
    Complex.normSq_apply, pow_two]

section
open scoped Matrix Matrix.Norms.Frobenius
local instance gaugeTopology (n : ℕ) :
    TopologicalSpace (Matrix (Fin n) (Fin n) ℂ) :=
  @UniformSpace.toTopologicalSpace _
    (@PseudoMetricSpace.toUniformSpace _
      (@SeminormedAddCommGroup.toPseudoMetricSpace _
        (@NormedAddCommGroup.toSeminormedAddCommGroup _ Matrix.frobeniusNormedAddCommGroup)))

def planarGauge (x y : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => if i = 0 then star (planarPhase x y) else 1

def planarGaugeDeriv (x y dx dy : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i => if i = 0 then
    -Complex.I * (berryTransitionForm x y dx dy : ℂ) * star (planarPhase x y) else 0

theorem planarGauge_deriv (x y : ℝ → ℝ) (dx dy t : ℝ)
    (hx : HasDerivAt x dx t) (hy : HasDerivAt y dy t)
    (hxy : 0 < x t ^ 2 + y t ^ 2) :
    HasDerivAt (fun s => planarGauge (x s) (y s))
      (planarGaugeDeriv (x t) (y t) dx dy) t := by
  let D : (Fin 432 → ℂ) →L[ℝ] Matrix (Fin 432) (Fin 432) ℂ :=
    (Matrix.diagonalLinearMap (Fin 432) ℂ ℂ).toContinuousLinearMap.restrictScalars ℝ
  have hf : HasDerivAt
      (fun s (i : Fin 432) => if i = 0 then star (planarPhase (x s) (y s)) else 1)
      (fun i => if i = 0 then
        -Complex.I * (berryTransitionForm (x t) (y t) dx dy : ℂ) *
          star (planarPhase (x t) (y t)) else 0) t := by
    apply hasDerivAt_pi.mpr
    intro i
    by_cases hi : i = 0
    · simp only [hi, ite_true]
      have h := (planarPhase_deriv x y dx dy t hx hy hxy).star
      simpa [map_mul, mul_assoc] using h
    · simp only [hi, ite_false]
      exact hasDerivAt_const t 1
  change HasDerivAt (fun s => D (fun i => if i = 0 then
    star (planarPhase (x s) (y s)) else 1))
    (D (fun i => if i = 0 then
      -Complex.I * (berryTransitionForm (x t) (y t) dx dy : ℂ) *
        star (planarPhase (x t) (y t)) else 0)) t
  have hD : HasFDerivAt D D
      (fun i => if i = 0 then star (planarPhase (x t) (y t)) else 1) := D.hasFDerivAt
  have hh := HasFDerivAt.comp_hasDerivAt
    (f := fun s (i : Fin 432) => if i = 0 then star (planarPhase (x s) (y s)) else 1)
    t hD hf
  exact hh

def northChartCoefficient (a x y u dx dy : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i =>
    (berrySmoothChartForm (berryNorthForm x y u dx dy)
      (berrySparseWeight i) (berrySmoothCentralCoefficient a i) a x y u dx dy : ℂ) * Complex.I

def southChartCoefficient (a x y u dx dy : ℝ) : Matrix (Fin 432) (Fin 432) ℂ :=
  Matrix.diagonal fun i =>
    (berrySmoothChartForm (berrySouthForm x y u dx dy)
      (berrySparseWeight i) (berrySmoothCentralCoefficient a i) a x y u dx dy : ℂ) * Complex.I

theorem planarGauge_equation (a x y u dx dy : ℝ)
    (hs : x ^ 2 + y ^ 2 + u ^ 2 = 1) (hn : -1 < u) (hp : u < 1) :
    planarGaugeDeriv x y dx dy =
      planarGauge x y * southChartCoefficient a x y u dx dy -
        northChartCoefficient a x y u dx dy * planarGauge x y := by
  rw [planarGaugeDeriv, planarGauge, southChartCoefficient, northChartCoefficient,
    Matrix.diagonal_mul_diagonal, Matrix.diagonal_mul_diagonal, Matrix.diagonal_sub]
  apply congrArg Matrix.diagonal
  funext i
  have hr := berrySmoothChartForm_overlap (berrySparseWeight i)
    (berrySmoothCentralCoefficient a i) a x y u dx dy hs hn hp
  by_cases hi : i = 0
  · simp only [hi, ite_true, berrySparseWeight, one_mul] at hr ⊢
    have hc : (berrySmoothChartForm (berryNorthForm x y u dx dy) 1
        (berrySmoothCentralCoefficient a 0) a x y u dx dy : ℂ) -
        (berrySmoothChartForm (berrySouthForm x y u dx dy) 1
        (berrySmoothCentralCoefficient a 0) a x y u dx dy : ℂ) =
          (berryTransitionForm x y dx dy : ℂ) := by
      exact_mod_cast hr
    linear_combination (star (planarPhase x y) * Complex.I) * hc
  · simp only [hi, ite_false, berrySparseWeight, zero_mul] at hr ⊢
    have hc : (berrySmoothChartForm (berryNorthForm x y u dx dy) 0
        (berrySmoothCentralCoefficient a i) a x y u dx dy : ℂ) -
        (berrySmoothChartForm (berrySouthForm x y u dx dy) 0
        (berrySmoothCentralCoefficient a i) a x y u dx dy : ℂ) = 0 := by
      exact_mod_cast hr
    linear_combination Complex.I * hc

theorem planarGauge_path_deriv (a : ℝ) (x y u : ℝ → ℝ) (dx dy t : ℝ)
    (hx : HasDerivAt x dx t) (hy : HasDerivAt y dy t)
    (hs : x t ^ 2 + y t ^ 2 + u t ^ 2 = 1) (hn : -1 < u t) (hp : u t < 1) :
    HasDerivAt (fun s => planarGauge (x s) (y s))
      (planarGauge (x t) (y t) * southChartCoefficient a (x t) (y t) (u t) dx dy -
        northChartCoefficient a (x t) (y t) (u t) dx dy * planarGauge (x t) (y t)) t := by
  have hxy : 0 < x t ^ 2 + y t ^ 2 := by nlinarith
  rw [← planarGauge_equation a (x t) (y t) (u t) dx dy hs hn hp]
  exact planarGauge_deriv x y dx dy t hx hy hxy

/-- Along any differentiable overlap path, the actual gauge intertwines
the south and north chart transport equations. -/
theorem planarGauge_transport_deriv (a : ℝ) (x y u : ℝ → ℝ) (dx dy t : ℝ)
    (hx : HasDerivAt x dx t) (hy : HasDerivAt y dy t)
    (hs : x t ^ 2 + y t ^ 2 + u t ^ 2 = 1) (hn : -1 < u t) (hp : u t < 1)
    (q : ℝ → Matrix (Fin 432) (Fin 432) ℂ)
    (hq : HasDerivAt q (-(southChartCoefficient a (x t) (y t) (u t) dx dy * q t)) t) :
    HasDerivAt (fun s => planarGauge (x s) (y s) * q s)
      (-(northChartCoefficient a (x t) (y t) (u t) dx dy *
        (planarGauge (x t) (y t) * q t))) t :=
  berryLocal_gauge_transport_deriv q (fun s => planarGauge (x s) (y s))
    (fun _ => southChartCoefficient a (x t) (y t) (u t) dx dy)
    (fun _ => northChartCoefficient a (x t) (y t) (u t) dx dy) t hq
    (planarGauge_path_deriv a x y u dx dy t hx hy hs hn hp)

theorem planarGauge_unitary (p : BlochSphere) (hp : p ∈ north ∩ south) :
    planarGauge p.1.1 p.1.2.1 * (planarGauge p.1.1 p.1.2.1)ᴴ = 1 := by
  rw [planarGauge, Matrix.diagonal_conjTranspose, Matrix.diagonal_mul_diagonal]
  ext i j
  by_cases hij : i = j
  · subst j
    by_cases hi : i = 0
    · simp only [Matrix.diagonal_apply_eq, Pi.star_apply, hi, ite_true, Matrix.one_apply_eq,
        star_star, planarPhase_eq_bundle]
      rw [mul_comm, phase_unit p hp]
    · simp [hi]
  · simp [hij]

theorem planarGauge_clockwiseEquator (t : ℝ) :
    planarGauge (Real.cos t) (-Real.sin t) = berrySmoothEquatorTransition t := by
  have hp := clockwiseEquator_phase_star t
  change star (phase (clockwiseEquator t)) = (Circle.exp t : ℂ) at hp
  rw [← planarPhase_eq_bundle] at hp
  change star (planarPhase (Real.cos t) (-Real.sin t)) = (Circle.exp t : ℂ) at hp
  simp [planarGauge, berrySmoothEquatorTransition, hp]

/-- The south-to-north gauge is the actual rank-432 bundle transition on
the entire overlap. -/
theorem carrier_planarGauge (p : BlochSphere) (hp : p ∈ north ∩ south) (v : CarrierModel) :
    let w := (Bundle.Trivialization.coordChangeL ℂ
      ((core.localTriv true).prod
        (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((core.localTriv false).prod
        (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))) p) v
    Fin.cons w.1 w.2 = (planarGauge p.1.1 p.1.2.1).mulVec (Fin.cons v.1 v.2) := by
  have hp0 : p ∈ (core.localTriv false).baseSet := hp.1
  have hp1 : p ∈ (core.localTriv true).baseSet := hp.2
  rcases v with ⟨v₀, v₁⟩
  change Fin.cons (((Bundle.Trivialization.coordChangeL ℂ
      ((core.localTriv true).prod
        (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((core.localTriv false).prod
        (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      p : CarrierModel →L[ℂ] CarrierModel)) (v₀, v₁)).1
    (((Bundle.Trivialization.coordChangeL ℂ
      ((core.localTriv true).prod
        (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      ((core.localTriv false).prod
        (Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ)))
      p : CarrierModel →L[ℂ] CarrierModel)) (v₀, v₁)).2 =
    (planarGauge p.1.1 p.1.2.1).mulVec (Fin.cons v₀ v₁)
  have htrans := Bundle.Trivialization.coordChangeL_prod
    (e₁ := core.localTriv true) (e₁' := core.localTriv false)
    (e₂ := Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))
    (e₂' := Bundle.Trivial.trivialization BlochSphere (Fin 431 → ℂ))
    (b := p) (𝕜 := ℂ) (by simp [hp0, hp1])
  rw [htrans]
  simp only [Bundle.Trivial.trivialization.coordChangeL, ContinuousLinearMap.coe_prodMap',
    Prod.map_apply]
  change (Fin.cons ((core.localTriv true).coordChangeL ℂ (core.localTriv false) p v₀) v₁ :
    Fin 432 → ℂ) = _
  rw [core.localTriv_coordChange_eq true false ⟨hp1, hp0⟩]
  change (Fin.cons (star (phase p) * v₀) v₁ : Fin 432 → ℂ) = _
  rw [planarGauge]
  funext i
  rw [Matrix.mulVec_diagonal]
  refine Fin.cases ?_ (fun j => ?_) i
  · simp [planarPhase_eq_bundle]
  · simp

end
end CHO.BerryBundle
