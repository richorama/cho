module

public import CHO.Albert
public import Mathlib.Tactic.FieldSimp
public import Mathlib.Tactic.Linarith

@[expose] public section

noncomputable section

namespace CHO.Albert

-- Congruence by diag(s, 1/s, 1); s > 0 gives the identity-connected family.
def cubicDilation (s : ℝ) (x : Albert) : Albert :=
  ⟨s ^ 2 * x.d1, x.d2 / s ^ 2, x.d3,
   Octonion.scale (1 / s) x.z1, Octonion.scale s x.z2, x.z3⟩

def firstIdempotent : Albert :=
  ⟨1, 0, 0, Octonion.zero, Octonion.zero, Octonion.zero⟩

theorem cubicDilation_one (x : Albert) : cubicDilation 1 x = x := by
  ext <;> simp [cubicDilation, Octonion.scale]

set_option maxHeartbeats 800000 in
theorem determinant_cubicDilation (s : ℝ) (hs : s ≠ 0) (x : Albert) :
    determinant (cubicDilation s x) = determinant x := by
  dsimp [determinant, cubicDilation, Octonion.scale, Octonion.normSq, Octonion.mul]
  field_simp [hs]

theorem cubicDilation_inverse (s : ℝ) (hs : s ≠ 0) (x : Albert) :
    cubicDilation (1 / s) (cubicDilation s x) = x := by
  ext <;> dsimp [cubicDilation, Octonion.scale] <;> field_simp [hs]

theorem cubicDilation_first (s : ℝ) :
    cubicDilation s firstIdempotent = scale (s ^ 2) firstIdempotent := by
  ext <;> simp [cubicDilation, firstIdempotent, scale, Octonion.scale, Octonion.zero]

-- No change of positive-definite quadratic metric can make this family orthogonal.
theorem no_positive_invariant_quadratic_form (q : Albert → ℝ)
    (hscale : ∀ (r : ℝ) (x : Albert), q (scale r x) = r ^ 2 * q x)
    (hpositive : 0 < q firstIdempotent) :
    ¬ (∀ x, q (cubicDilation 2 x) = q x) := by
  intro hinvariant
  have h := hinvariant firstIdempotent
  rw [cubicDilation_first, hscale] at h
  norm_num at h
  linarith

theorem cubicDilation_not_trace_isometry :
    ¬ (∀ x, trace (square (cubicDilation 2 x)) = trace (square x)) := by
  intro h
  have he := h firstIdempotent
  norm_num [trace, square, jordan, cubicDilation, firstIdempotent,
    Octonion.scale, Octonion.inner, Octonion.zero] at he

end CHO.Albert
