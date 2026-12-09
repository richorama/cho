module

public import CHO.Idempotent
public import CHO.BlochProjector
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
public import Mathlib.Tactic

@[expose] public section

noncomputable section

namespace CHO.Albert

def transitionProjector (x y z w : ℝ) : Albert :=
  ⟨(1 + z) / 2, (1 - z) / 2, 0, Octonion.zero, Octonion.zero,
    ⟨x / 2, y / 2, w / 2, 0, 0, 0, 0, 0⟩⟩

def complexCorner (a : Albert) : Matrix (Fin 2) (Fin 2) ℂ :=
  ![![Complex.ofReal a.d1, ⟨a.z3.c0, a.z3.c1⟩],
    ![⟨a.z3.c0, -a.z3.c1⟩, Complex.ofReal a.d2]]

-- The Bloch convention has -i*y in the upper-right entry.
theorem transitionProjector_complexCorner (x y z : ℝ) :
    complexCorner (transitionProjector x (-y) z 0) = CHO.blochProjector x y z := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    apply Complex.ext <;>
    simp [complexCorner, transitionProjector, CHO.blochProjector] <;>
    ring

theorem transitionProjector_square (x y z w : ℝ)
    (hsphere : x ^ 2 + y ^ 2 + z ^ 2 + w ^ 2 = 1) :
    square (transitionProjector x y z w) = transitionProjector x y z w := by
  apply Albert.ext <;> (try apply Octonion.ext) <;>
    dsimp [square, jordan, transitionProjector, Octonion.inner, Octonion.zero,
      Octonion.scale, Octonion.add, Octonion.conj, Octonion.mul] <;>
    nlinarith [hsphere]

theorem transitionProjector_trace (x y z w : ℝ) :
    trace (transitionProjector x y z w) = 1 := by
  dsimp [trace, transitionProjector]
  ring

theorem transitionProjector_overlap (x y z w x' y' z' w' : ℝ) :
    2 * trace (jordan (transitionProjector x y z w)
      (transitionProjector x' y' z' w')) =
      1 + x * x' + y * y' + z * z' + w * w' := by
  dsimp [trace, jordan, transitionProjector, Octonion.inner, Octonion.zero]
  ring

theorem transitionProjector_complexCorner_overlap (x y z x' y' z' : ℝ) :
    Matrix.trace
      (complexCorner (transitionProjector x (-y) z 0) *
        complexCorner (transitionProjector x' (-y') z' 0)) =
      Complex.ofReal
        (trace (jordan (transitionProjector x (-y) z 0)
          (transitionProjector x' (-y') z' 0))) := by
  rw [transitionProjector_complexCorner x y z,
    transitionProjector_complexCorner x' y' z', CHO.blochProjector_overlap]
  congr 1
  have hoverlap := transitionProjector_overlap x (-y) z 0 x' (-y') z' 0
  nlinarith

theorem transitionProjector_geodesic_overlap (theta : ℝ) :
    trace (jordan (transitionProjector 0 0 1 0)
      (transitionProjector (Real.sin theta) 0 (Real.cos theta) 0)) =
      Real.cos (theta / 2) ^ 2 := by
  have hoverlap := transitionProjector_overlap 0 0 1 0
    (Real.sin theta) 0 (Real.cos theta) 0
  have hcos : Real.cos theta = 2 * Real.cos (theta / 2) ^ 2 - 1 := by
    calc
      Real.cos theta = Real.cos (2 * (theta / 2)) := by congr 1; ring
      _ = 2 * Real.cos (theta / 2) ^ 2 - 1 := Real.cos_two_mul _
  nlinarith [hoverlap, hcos]

theorem transitionProjector_primitive (x y z w : ℝ)
    (hsphere : x ^ 2 + y ^ 2 + z ^ 2 + w ^ 2 = 1) :
    IsPrimitiveIdempotent (transitionProjector x y z w) :=
  primitive_of_idempotent_trace_one
    (transitionProjector_square x y z w hsphere) (transitionProjector_trace x y z w)

def transitionContraction (t : ℝ) (v : Fin 3 → ℝ) : Albert :=
  transitionProjector (Real.cos t * v 0) (Real.cos t * v 1)
    (Real.cos t * v 2) (Real.sin t)

theorem transitionContraction_primitive (t : ℝ) (v : Fin 3 → ℝ)
    (hsphere : (v 0) ^ 2 + (v 1) ^ 2 + (v 2) ^ 2 = 1) :
    IsPrimitiveIdempotent (transitionContraction t v) := by
  apply transitionProjector_primitive
  calc
    (Real.cos t * v 0) ^ 2 + (Real.cos t * v 1) ^ 2 +
        (Real.cos t * v 2) ^ 2 + Real.sin t ^ 2 =
          Real.cos t ^ 2 * ((v 0) ^ 2 + (v 1) ^ 2 + (v 2) ^ 2) +
            Real.sin t ^ 2 := by ring
    _ = 1 := by rw [hsphere, mul_one, add_comm]; exact Real.sin_sq_add_cos_sq t

theorem transitionContraction_start (v : Fin 3 → ℝ) :
    transitionContraction 0 v = transitionProjector (v 0) (v 1) (v 2) 0 := by
  simp [transitionContraction]

theorem transitionContraction_end (v : Fin 3 → ℝ) :
    transitionContraction (Real.pi / 2) v = transitionProjector 0 0 0 1 := by
  simp [transitionContraction]

theorem transitionSphere_injective :
    Function.Injective (fun v : Fin 3 → ℝ =>
      transitionProjector (v 0) (v 1) (v 2) 0) := by
  intro v u h
  have hx := congrArg (fun a : Albert => a.z3.c0) h
  have hy := congrArg (fun a : Albert => a.z3.c1) h
  have hz := congrArg (fun a : Albert => a.d1) h
  dsimp [transitionProjector] at hx hy hz
  funext i
  fin_cases i
  · change v 0 = u 0
    linarith
  · change v 1 = u 1
    linarith
  · change v 2 = u 2
    linarith

def transitionCoordinates (a : Albert) : Fin 27 → ℝ :=
  ![a.d1, a.d2, a.d3,
    a.z1.c0, a.z1.c1, a.z1.c2, a.z1.c3, a.z1.c4, a.z1.c5, a.z1.c6, a.z1.c7,
    a.z2.c0, a.z2.c1, a.z2.c2, a.z2.c3, a.z2.c4, a.z2.c5, a.z2.c6, a.z2.c7,
    a.z3.c0, a.z3.c1, a.z3.c2, a.z3.c3, a.z3.c4, a.z3.c5, a.z3.c6, a.z3.c7]

theorem transitionCoordinates_injective : Function.Injective transitionCoordinates := by
  intro a b h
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

theorem continuous_transitionContraction :
    Continuous (fun p : ℝ × (Fin 3 → ℝ) =>
      transitionCoordinates (transitionContraction p.1 p.2)) := by
  apply continuous_pi
  intro i
  fin_cases i <;> simp [transitionCoordinates, transitionContraction, transitionProjector] <;>
    fun_prop

end CHO.Albert
