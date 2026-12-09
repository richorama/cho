module

public import Mathlib.InformationTheory.KullbackLeibler.KLFun
public import Mathlib.Tactic

public section

open Finset

namespace CHO

noncomputable def partitionFunction {ι : Type*} [Fintype ι]
    (β : ℝ) (energy : ι → ℝ) : ℝ :=
  ∑ i, Real.exp (-β * energy i)

noncomputable def gibbsState {ι : Type*} [Fintype ι]
    (β : ℝ) (energy : ι → ℝ) (i : ι) : ℝ :=
  Real.exp (-β * energy i) / partitionFunction β energy

noncomputable def freeEnergy {ι : Type*} [Fintype ι]
    (β : ℝ) (energy probability : ι → ℝ) : ℝ :=
  ∑ i, probability i * (Real.log (probability i) + β * energy i)

noncomputable def relativeEntropy {ι : Type*} [Fintype ι]
    (probability reference : ι → ℝ) : ℝ :=
  ∑ i, probability i * Real.log (probability i / reference i)

theorem partitionFunction_pos {ι : Type*} [Fintype ι] [Nonempty ι]
    (β : ℝ) (energy : ι → ℝ) : 0 < partitionFunction β energy := by
  unfold partitionFunction
  apply Finset.sum_pos
  · intro i hi
    exact Real.exp_pos _
  · exact Finset.univ_nonempty

theorem gibbsState_pos {ι : Type*} [Fintype ι] [Nonempty ι]
    (β : ℝ) (energy : ι → ℝ) (i : ι) : 0 < gibbsState β energy i := by
  unfold gibbsState
  exact div_pos (Real.exp_pos _) (partitionFunction_pos β energy)

theorem gibbsState_sum_eq_one {ι : Type*} [Fintype ι] [Nonempty ι]
    (β : ℝ) (energy : ι → ℝ) : (∑ i, gibbsState β energy i) = 1 := by
  unfold gibbsState
  rw [← Finset.sum_div, partitionFunction]
  exact div_self (ne_of_gt (partitionFunction_pos β energy))

theorem gibbsState_zero {ι : Type*} [Fintype ι] [Nonempty ι]
    (energy : ι → ℝ) (i : ι) :
    gibbsState 0 energy i = 1 / (Fintype.card ι : ℝ) := by
  simp [gibbsState, partitionFunction]

theorem log_gibbsState {ι : Type*} [Fintype ι] [Nonempty ι]
    (β : ℝ) (energy : ι → ℝ) (i : ι) :
    Real.log (gibbsState β energy i) =
      -β * energy i - Real.log (partitionFunction β energy) := by
  unfold gibbsState
  rw [Real.log_div (ne_of_gt (Real.exp_pos _))
    (ne_of_gt (partitionFunction_pos β energy)), Real.log_exp]

private theorem klTerm_eq_weighted_klFun {p q : ℝ}
    (hq : 0 < q) :
    p * Real.log (p / q) =
      q * InformationTheory.klFun (p / q) + p - q := by
  have hq0 : q ≠ 0 := ne_of_gt hq
  unfold InformationTheory.klFun
  calc
    p * Real.log (p / q) =
        (q * (p / q)) * Real.log (p / q) + q - q * (p / q) + p - q := by
      rw [mul_div_cancel₀ p hq0]
      ring
    _ = q * (p / q * Real.log (p / q) + 1 - p / q) + p - q := by ring

theorem relativeEntropy_eq_weighted_klFun {ι : Type*} [Fintype ι]
    (probability reference : ι → ℝ)
    (hq : ∀ i, 0 < reference i)
    (hp_sum : (∑ i, probability i) = 1)
    (hq_sum : (∑ i, reference i) = 1) :
    relativeEntropy probability reference =
      ∑ i, reference i * InformationTheory.klFun (probability i / reference i) := by
  unfold relativeEntropy
  calc
    (∑ i, probability i * Real.log (probability i / reference i)) =
        ∑ i, (reference i * InformationTheory.klFun
          (probability i / reference i) + probability i - reference i) := by
      apply Finset.sum_congr rfl
      intro i hi
      exact klTerm_eq_weighted_klFun (hq i)
    _ = (∑ i, reference i * InformationTheory.klFun
          (probability i / reference i)) +
        (∑ i, probability i) - (∑ i, reference i) := by
      simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib]
    _ = ∑ i, reference i * InformationTheory.klFun
          (probability i / reference i) := by rw [hp_sum, hq_sum]; ring

theorem relativeEntropy_nonneg {ι : Type*} [Fintype ι]
    (probability reference : ι → ℝ)
    (hp : ∀ i, 0 ≤ probability i) (hq : ∀ i, 0 < reference i)
    (hp_sum : (∑ i, probability i) = 1)
    (hq_sum : (∑ i, reference i) = 1) :
    0 ≤ relativeEntropy probability reference := by
  rw [relativeEntropy_eq_weighted_klFun probability reference hq hp_sum hq_sum]
  apply Finset.sum_nonneg
  intro i hi
  exact mul_nonneg (le_of_lt (hq i))
    (InformationTheory.klFun_nonneg (div_nonneg (hp i) (le_of_lt (hq i))))

theorem relativeEntropy_eq_zero_iff {ι : Type*} [Fintype ι] [DecidableEq ι]
    (probability reference : ι → ℝ)
    (hp : ∀ i, 0 ≤ probability i) (hq : ∀ i, 0 < reference i)
    (hp_sum : (∑ i, probability i) = 1)
    (hq_sum : (∑ i, reference i) = 1) :
    relativeEntropy probability reference = 0 ↔ probability = reference := by
  rw [relativeEntropy_eq_weighted_klFun probability reference hq hp_sum hq_sum]
  constructor
  · intro hsum
    funext i
    have hterm_nonneg (j : ι) :
        0 ≤ reference j * InformationTheory.klFun
          (probability j / reference j) :=
      mul_nonneg (le_of_lt (hq j))
        (InformationTheory.klFun_nonneg
          (div_nonneg (hp j) (le_of_lt (hq j))))
    have hterm_le :
        reference i * InformationTheory.klFun (probability i / reference i) ≤
          ∑ j, reference j * InformationTheory.klFun
            (probability j / reference j) :=
      Finset.single_le_sum (fun j hj => hterm_nonneg j) (Finset.mem_univ i)
    have hterm_zero :
        reference i * InformationTheory.klFun (probability i / reference i) = 0 :=
      le_antisymm (by simpa [hsum] using hterm_le) (hterm_nonneg i)
    have hkl_zero :
        InformationTheory.klFun (probability i / reference i) = 0 :=
      (mul_eq_zero.mp hterm_zero).resolve_left (ne_of_gt (hq i))
    have hratio :
        probability i / reference i = 1 :=
      (InformationTheory.klFun_eq_zero_iff
        (div_nonneg (hp i) (le_of_lt (hq i)))).mp hkl_zero
    exact (div_eq_one_iff_eq (ne_of_gt (hq i))).mp hratio
  · intro h
    subst probability
    apply Finset.sum_eq_zero
    intro i hi
    simp [InformationTheory.klFun, ne_of_gt (hq i)]

theorem gibbs_freeEnergy_eq_kl {ι : Type*} [Fintype ι] [Nonempty ι]
    (β : ℝ) (energy probability : ι → ℝ)
    (hp : ∀ i, 0 ≤ probability i)
    (hp_sum : (∑ i, probability i) = 1) :
    freeEnergy β energy probability -
      freeEnergy β energy (gibbsState β energy) =
        relativeEntropy probability (gibbsState β energy) := by
  let q := gibbsState β energy
  have hq : ∀ i, 0 < q i := fun i => gibbsState_pos β energy i
  have hq_sum : (∑ i, q i) = 1 := gibbsState_sum_eq_one β energy
  have hpoint (i : ι) :
      probability i * (Real.log (probability i) + β * energy i) =
        probability i * Real.log (probability i / q i) -
          probability i * Real.log (partitionFunction β energy) := by
    rcases (hp i).eq_or_lt with hzero | hpos
    · simp [← hzero]
    · rw [Real.log_div (ne_of_gt hpos) (ne_of_gt (hq i)),
        show Real.log (q i) =
          -β * energy i - Real.log (partitionFunction β energy) from
            log_gibbsState β energy i]
      ring
  have hprob_free :
      freeEnergy β energy probability =
        relativeEntropy probability q - Real.log (partitionFunction β energy) := by
    unfold freeEnergy relativeEntropy
    calc
      (∑ i, probability i * (Real.log (probability i) + β * energy i)) =
          ∑ i, (probability i * Real.log (probability i / q i) -
            probability i * Real.log (partitionFunction β energy)) := by
        apply Finset.sum_congr rfl
        intro i hi
        exact hpoint i
      _ = (∑ i, probability i * Real.log (probability i / q i)) -
          (∑ i, probability i) * Real.log (partitionFunction β energy) := by
        simp only [Finset.sum_sub_distrib, Finset.sum_mul]
      _ = relativeEntropy probability q - Real.log (partitionFunction β energy) := by
        change (∑ i, probability i * Real.log (probability i / q i)) -
            (∑ i, probability i) * Real.log (partitionFunction β energy) =
          (∑ i, probability i * Real.log (probability i / q i)) -
            Real.log (partitionFunction β energy)
        simp [hp_sum]
  have hq_free :
      freeEnergy β energy q = -Real.log (partitionFunction β energy) := by
    unfold freeEnergy
    calc
      (∑ i, q i * (Real.log (q i) + β * energy i)) =
          ∑ i, -(q i * Real.log (partitionFunction β energy)) := by
        apply Finset.sum_congr rfl
        intro i hi
        rw [log_gibbsState β energy i]
        ring
      _ = -(∑ i, q i) * Real.log (partitionFunction β energy) := by
        calc
          (∑ i, -(q i * Real.log (partitionFunction β energy))) =
              ∑ i, (-q i) * Real.log (partitionFunction β energy) := by
            apply Finset.sum_congr rfl
            intro i hi
            ring
          _ = (∑ i, -q i) * Real.log (partitionFunction β energy) := by
            rw [← Finset.sum_mul]
          _ = -(∑ i, q i) * Real.log (partitionFunction β energy) := by
            rw [Finset.sum_neg_distrib]
      _ = -Real.log (partitionFunction β energy) := by rw [hq_sum]; ring
  rw [hprob_free, hq_free]
  ring

theorem gibbs_freeEnergy_minimal {ι : Type*} [Fintype ι] [Nonempty ι]
    (β : ℝ) (energy probability : ι → ℝ)
    (hp : ∀ i, 0 ≤ probability i)
    (hp_sum : (∑ i, probability i) = 1) :
    freeEnergy β energy (gibbsState β energy) ≤
      freeEnergy β energy probability := by
  have hgap := gibbs_freeEnergy_eq_kl β energy probability hp hp_sum
  have hnonneg := relativeEntropy_nonneg probability (gibbsState β energy)
    hp (fun i => gibbsState_pos β energy i) hp_sum
    (gibbsState_sum_eq_one β energy)
  linarith

theorem gibbs_freeEnergy_eq_iff {ι : Type*} [Fintype ι] [DecidableEq ι] [Nonempty ι]
    (β : ℝ) (energy probability : ι → ℝ)
    (hp : ∀ i, 0 ≤ probability i)
    (hp_sum : (∑ i, probability i) = 1) :
    freeEnergy β energy probability =
      freeEnergy β energy (gibbsState β energy) ↔
        probability = gibbsState β energy := by
  constructor
  · intro h
    have hzero :
        freeEnergy β energy probability -
          freeEnergy β energy (gibbsState β energy) = 0 :=
      sub_eq_zero.mpr h
    rw [gibbs_freeEnergy_eq_kl β energy probability hp hp_sum] at hzero
    exact (relativeEntropy_eq_zero_iff probability (gibbsState β energy)
      hp (fun i => gibbsState_pos β energy i) hp_sum
      (gibbsState_sum_eq_one β energy)).mp hzero
  · intro h
    subst probability
    rfl

theorem peirce_gibbs_ratios (β : ℝ) :
    gibbsState β (fun i : Fin 3 => (i.val : ℝ)) 1 /
      gibbsState β (fun i : Fin 3 => (i.val : ℝ)) 0 = Real.exp (-β) ∧
    gibbsState β (fun i : Fin 3 => (i.val : ℝ)) 2 /
      gibbsState β (fun i : Fin 3 => (i.val : ℝ)) 0 = Real.exp (-2 * β) := by
  constructor
  · simp [gibbsState, partitionFunction]
    field_simp [ne_of_gt (partitionFunction_pos β (fun i : Fin 3 => (i.val : ℝ)))]
  · simp [gibbsState, partitionFunction]
    field_simp [ne_of_gt (partitionFunction_pos β (fun i : Fin 3 => (i.val : ℝ)))]

theorem peirce_gibbs_flux_ratios (Φ : ℝ) (hΦ : 0 < Φ) :
    gibbsState (-Real.log Φ / 2) (fun i : Fin 3 => (i.val : ℝ)) 1 /
      gibbsState (-Real.log Φ / 2) (fun i : Fin 3 => (i.val : ℝ)) 0 = Real.sqrt Φ ∧
    gibbsState (-Real.log Φ / 2) (fun i : Fin 3 => (i.val : ℝ)) 2 /
      gibbsState (-Real.log Φ / 2) (fun i : Fin 3 => (i.val : ℝ)) 0 = Φ := by
  obtain ⟨hfirst, hsecond⟩ := peirce_gibbs_ratios (-Real.log Φ / 2)
  rw [show -(-Real.log Φ / 2) = Real.log Φ / 2 by ring,
    ← Real.log_sqrt (le_of_lt hΦ), Real.exp_log (Real.sqrt_pos.2 hΦ)] at hfirst
  rw [show -2 * (-Real.log Φ / 2) = Real.log Φ by ring, Real.exp_log hΦ] at hsecond
  exact ⟨hfirst, hsecond⟩

end CHO
