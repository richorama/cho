module

public import Mathlib.Basic.Real.Basic
public import Mathlib.Tactic.LinearCombination
public import Mathlib.Tactic.Ring

public section

namespace CHO

@[expose] def cubic {K : Type*} [CommRing K] (T1 T2 N3 t : K) : K :=
  t ^ 3 - T1 * t ^ 2 + T2 * t - N3

section Ring

variable {K : Type*} [CommRing K]

theorem cubic_factorization (a b c t : K) :
    cubic (a + b + c) (a * b + b * c + c * a) (a * b * c) t =
      (t - a) * (t - b) * (t - c) := by
  unfold cubic
  ring

-- Full factorization, not merely three roots: repeated roots need multiplicities.
theorem vieta_product (T1 T2 N3 a b c : K)
    (hfactor : ∀ t, cubic T1 T2 N3 t = (t - a) * (t - b) * (t - c)) :
    a * b * c = N3 := by
  have h := hfactor 0
  simp [cubic] at h
  linear_combination -h

theorem cubic_at_first_root (a b c : K) :
    cubic (a + b + c) (a * b + b * c + c * a) (a * b * c) a = 0 := by
  rw [cubic_factorization]
  simp

end Ring

section Field

variable {K : Type*} [Field K]

theorem signed_seesaw (a b c N3 : K) (ha : a ≠ 0)
    (hproduct : a * b * c = N3) :
    b * c = N3 / a := by
  apply (eq_div_iff ha).2
  calc
    b * c * a = a * b * c := by ring
    _ = N3 := hproduct

theorem seesaw_of_factorization (T1 T2 N3 a b c : K) (ha : a ≠ 0)
    (hfactor : ∀ t, cubic T1 T2 N3 t = (t - a) * (t - b) * (t - c)) :
    b * c = N3 / a :=
  signed_seesaw a b c N3 ha (vieta_product T1 T2 N3 a b c hfactor)

end Field

theorem magnitude_seesaw (a b c N3 : ℝ) (ha : a ≠ 0)
    (hproduct : a * b * c = N3) :
    |b| * |c| = |N3| / |a| := by
  have h := congrArg abs (signed_seesaw a b c N3 ha hproduct)
  simpa only [abs_mul, abs_div] using h

theorem positive_seesaw (a b c N3 : ℝ) (ha : 0 < a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (hproduct : a * b * c = N3) :
    b * c = |N3| / a := by
  have hn : 0 ≤ N3 := by
    rw [← hproduct]
    exact mul_nonneg (mul_nonneg (le_of_lt ha) hb) hc
  rw [abs_of_nonneg hn]
  exact signed_seesaw a b c N3 (ne_of_gt ha) hproduct

end CHO
