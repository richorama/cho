module

public import CHO.TraceForm
public import CHO.JordanMinimal
public import Mathlib.Analysis.InnerProductSpace.GramMatrix

@[expose] public section

noncomputable section

namespace CHO.Albert

@[instance_reducible] def traceInnerCore : InnerProductSpace.Core ℝ Albert where
  inner x y := trace (jordan x y)
  conj_inner_symm x y := by
    simpa using congrArg trace (jordan_comm y x)
  re_inner_nonneg x := by
    simpa [square] using trace_square_nonneg x
  definite x h := eq_zero_of_trace_square_eq_zero x h
  add_left x y z := by
    have h := map_add (leftMul z) x y
    simp only [leftMul_apply] at h
    calc
      trace (jordan (x + y) z) = trace (jordan z (x + y)) := by rw [jordan_comm]
      _ = trace (jordan z x + jordan z y) := congrArg trace h
      _ = trace (jordan z x) + trace (jordan z y) := map_add traceLinear _ _
      _ = trace (jordan x z) + trace (jordan y z) := by rw [jordan_comm z x, jordan_comm z y]
  smul_left x y r := by
    have h := map_smul (leftMul y) r x
    simp only [leftMul_apply] at h
    calc
      trace (jordan (r • x) y) = trace (jordan y (r • x)) := by rw [jordan_comm]
      _ = trace (r • jordan y x) := congrArg trace h
      _ = r * trace (jordan y x) := map_smul traceLinear r _
      _ = _ := by simp [jordan_comm y x]

local instance : InnerProductSpace.Core ℝ Albert := traceInnerCore
local instance : NormedAddCommGroup Albert :=
  InnerProductSpace.Core.toNormedAddCommGroup (𝕜 := ℝ)
local instance : InnerProductSpace ℝ Albert := InnerProductSpace.ofCore _

def traceGram (x : Albert) : Matrix (Fin 3) (Fin 3) ℝ :=
  fun i j => trace (jordan (powers x i) (powers x j))

set_option maxHeartbeats 800000 in
theorem traceGram_pos_iff_powers_independent (x : Albert) :
    0 < (traceGram x).det ↔ LinearIndependent ℝ (powers x) := by
  have heq : Matrix.gram ℝ (powers x) = traceGram x := rfl
  constructor
  · intro h
    apply Matrix.linearIndependent_of_det_gram_ne_zero
    rw [heq]
    exact ne_of_gt h
  · intro h
    have hp := Matrix.posDef_gram_of_linearIndependent h
    rw [heq] at hp
    exact hp.det_pos

theorem traceGram_pos_of_diagonalMinor (x : Albert) (h : diagonalMinor x ≠ 0) :
    0 < (traceGram x).det :=
  (traceGram_pos_iff_powers_independent x).mpr
    (powers_linear_independent_of_diagonalMinor x h)

theorem exists_small_perturbation_traceGram_pos (x : Albert) {ε : ℝ} (hε : 0 < ε) :
    ∃ t : ℝ, |t| < ε ∧ 0 < (traceGram (diagonalPerturb x t)).det := by
  obtain ⟨t, ht, hminor⟩ := exists_small_perturbation_minor x hε
  exact ⟨t, ht, traceGram_pos_of_diagonalMinor _ hminor⟩

end CHO.Albert
