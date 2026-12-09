# The CHO Spurion Action and the Derivation of ε₀² = π/432

Created: 2026-06-06 (legacy repair-pass Tier 1, items T1.0-T1.2)

Status: **candidate action with one partial derivation.** This note writes down
an explicit functional `S` and uses it to upgrade *one* step — the `π` holonomy —
from "minimal geometric loop" to "stationary configuration of `S`." It does **not**
claim `ε₀² = π/432` is now a closed theorem. The honest residuals are listed in §6.

Companion code: [`compute/action_derivation.py`](../compute/action_derivation.py).
This note supersedes the weakest sentence of [`SPURION_BRIDGE.md`](../SPURION_BRIDGE.md)
Block 4 ("the minimal non-contractible loop is a great circle") by giving the loop a
variational origin.

---

## 1. Why this note exists

The framework's central credibility gap (see [`METHODOLOGY_LIMITS.md`](../METHODOLOGY_LIMITS.md),
"Dimensional Counting Warning") is that factors like `π`, `432`, `16`, `27` are only
meaningful if they fall out of an **explicit operator, trace, path integral, or
action** — not if they are assembled from convenient algebraic pieces. Until now the
project had no written-down action at all; `A4` in the
[`DERIVATION_LEDGER.md`](../DERIVATION_LEDGER.md) invoked "the CHO lattice/information
action" by name only.

This note writes one down at the minimal level needed to test `ε₀² = π/432`, and
reports honestly which symbols it forces and which it still assumes.

---

## 2. The state space

From [`SPURION_BRIDGE.md`](../SPURION_BRIDGE.md) Block 2, the triality-breaking spurion
lives on

$$
\mathcal{H} \;=\; \mathcal{A}_{\mathrm{Weyl}} \otimes J_3(\mathbb{O}),
\qquad \dim_{\mathbb{R}}\mathcal{H} \;=\; 16 \times 27 \;=\; 432 .
$$

The factor `16` is one full complex CHO Weyl generation (`dim_ℂ = 16`); the factor
`27` is the full exceptional Jordan algebra `J₃(𝕆)` (including the trace direction,
not the traceless `26`). The selection of this space by equivariance + Jordan closure +
trace direction is checked arithmetically in `spurion_bridge.py` Block 2. **We take
`dim 𝓗 = 432` as the arena here; deriving it from `S` itself is residual R3 in §6.**

The vacuum is the idempotent
$$
\omega \;=\; \tfrac{1}{2}\bigl(1 + i\,e_7\bigr),
$$
which fixes the imaginary unit `e₇` and leaves an `SU(3)` colour stabilizer
(`01_algebra.md` §2). The single triality-breaking object is the rank-one spurion

$$
T_{\mathrm{break}} \;=\; \theta\,\lvert\tau\rangle\langle\tau\rvert ,
\qquad
\varepsilon_0^2 \;=\; \frac{\operatorname{Tr} T_{\mathrm{break}}}{432} \;=\; \frac{\theta}{432}.
$$

Everything now reduces to one question: **what fixes `θ`?**

---

## 3. The candidate action

Write the rank-one configuration as a unit ray `|γ⟩ ∈ ℂP¹`, the Bloch sphere `S²` of
the two-level `{occupied, broken}` transition subspace selected by the vacuum
stabilizer (`spurion_bridge.py` Blocks 1+3). A triality-breaking history is a closed
path `γ: [0,1] → S²` that exchanges the occupied ray with its triality-adjacent
partner and returns. Define the candidate action as the sum of a **free (kinetic)
term** and a **geometric (Wess–Zumino / Berry) term**:

$$
S[\gamma] \;=\; \underbrace{\frac{1}{2}\int_0^1 \big\langle \dot\gamma,\dot\gamma\big\rangle_{g}\, dt}_{S_{\mathrm{free}}}
\;-\;
\underbrace{\theta \cdot \frac{1}{2\pi}\,\Omega[\gamma]}_{S_{\mathrm{WZ}}},
$$

where `g` is the round (Fubini–Study) metric on `ℂP¹` and `Ω[γ]` is the solid angle
enclosed by `γ`. The Berry phase of a transported rank-one projector is exactly
`γ_Berry = -½ Ω`, so the WZ coefficient `θ` is the holonomy the spurion accumulates.

This is the **free particle on the transition sphere with a topological θ-term** — the
simplest non-trivial action consistent with the rank-one transition structure.

---

## 4. The Berry term changes the variation

The equator is a closed geodesic of the **kinetic term alone**, and its chosen
orientation encloses a hemisphere with `Ω = 2π`. Its Berry holonomy is therefore
`π` on this `CP¹` slice. But the full action above is not the free action:
varying the enclosed area contributes to its equations of motion.

For an explicit smooth variation, take
`α(t) = π/2 + η sin²(2πt)` and `φ(t) = 2πt`. It preserves the closed-loop
endpoints and the antipodal midpoint. The kinetic-action derivative vanishes at
`η = 0`, but

```text
dΩ/dη |η=0 = 2π ∫₀¹ sin²(2πt) dt = π
dS_WZ/dη |η=0 = -(θ/2π) dΩ/dη = -θ/2.
```

Thus for the proposed coefficient `θ = π`, `dS/dη = -π/2 ≠ 0`: the equator is
not a stationary path of the full candidate action. The Berry term acts as a
curvature/force term; it cannot be discarded as locally irrelevant merely
because it is called topological. This refutes the previous action-selection
claim. It does **not** refute the geometric slice holonomy `π`.

`compute/action_derivation.py` checks this first variation by finite differences
of the full kinetic-plus-area functional. The free-geodesic curvature check
remains a check of the kinetic term only; it is not evidence that the full action
selects that loop. A different, physically derived action might select a
half-turn, but no such derivation is supplied here.

---

## 5. The result

If one separately assumes the slice half-turn `θ = π` and the `432`-dimensional
trace space:

$$
\boxed{\;\varepsilon_0^2 \;=\; \frac{\theta}{432} \;=\; \frac{\pi}{432} \;=\; 0.00727221\;}
$$

the arithmetic gives the candidate `ε₀² = π/432`. `action_derivation.py` no
longer presents this as an output of the candidate action. The physical
normalization and the CHO derivation of the carrier remain open.

---

## 6. Honest residuals (what is NOT yet derived)

The model still **takes key ingredients as inputs**. These are
the proof obligations that keep F0 short of theorem status, and they are tracked in
[`OPERATOR_GAP_AUDIT.md`](../OPERATOR_GAP_AUDIT.md) and the ledger.

| ID | Residual input | What would close it |
|---|---|---|
| R1 | The configuration space **is** the rank-one two-level transition sphere `ℂP¹`. | **Reframed (`compute/epsilon_rank_one_kernel.py`).** The rank-one kernel `|τ⟩⟨τ|` is a *primitive idempotent* of `J₃(𝕆)` (spectrum `(1,0,0)`, a zero-entropy pure vacuum) — the same rank-3 spectral fact that forces `N_gen=3`. Rank one = primitive = one generation = pure; a rank-`r` kernel is `r` generations at once (`ε₀²→r·π/432`, no hierarchy). Residual shrinks to vacuum **purity** (the breaking selects one ray). |
| R2 | The candidate dynamics are a free kinetic term plus Berry area. | Two-level symmetry can constrain an invariant metric and rule out nonconstant invariant scalar potentials, but it does not eliminate the invariant Berry-curvature term or other allowed dynamics. The full candidate action has nonzero first variation at the equator (`-π/2` for coefficient `π`); its stationary paths and microscopic CHO origin remain open. |
| R3 | The trace space has `dim = 432 = 16 × 27`. | **Substantially closed (`epsilon_state_count`/`product_space`/`weyl_isomorphism`/`spin9_embedding`).** `16 = dim OP²` and `27 = dim J₃(𝕆)` are geometric; the gauge `A_Weyl` and flavour `T(OP²)` are the *same* octonionic Spin(9) spinor `Δ₉` (isomorphism discharged, embedding seam closed to one frame choice on the octonion pair). Residual shrinks to that single **frame choice**. |

**Verdict.** The selected slice loop has Berry phase `π`, and the conditional
trace arithmetic gives `π/432` if the `432`-dimensional carrier and normalized
measure are supplied. The displayed kinetic-plus-Berry action does not select
that loop: its Berry term contributes a nonzero first variation. Neither the
physical action nor the coefficient `ε₀²` has been derived. F0 remains open.

---

## 7. Reproduce

```bash
PYTHONDONTWRITEBYTECODE=1 python3 compute/action_derivation.py
```

Expected: a kinetic geodesic-curvature scan, the slice Berry phase `π`, a
nonzero full-action variation `-π/2`, and conditional `π/432` arithmetic. The
script must not claim that this action selects the half-turn.
