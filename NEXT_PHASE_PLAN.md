# NEXT PHASE — the resume plan

*Written 2026-06-11, from the parked state ([STATUS.md](STATUS.md)). This is a
research plan, not a promise.*

The project is parked honestly. The Bayes scoreboard
([compute/scoreboard.py](compute/scoreboard.py)) sits at **`ln B = −3.2`** (today's
earned floor — the model is *mildly disfavoured* on closed results), and the whole
verdict hinges on one unbuilt object: an `F4`-breaking dynamical action whose flux
gives `pi/432`. This plan picks three tracks to resume, each chosen for a different
*kind* of payoff:

| Track | What it buys | Can it move the scoreboard? |
|---|---|---|
| **1 — Causal-set / discrete spacetime** | **grows the theory's scope** (gravity + cosmology in one room; live DESI data) | indirectly, and only via the `64` exponent — currently *relocates* the mystery, does not force it |
| **2 — `pi/432` rigidity/uniqueness** | **the scoreboard jump** — the only lever that flips the sign | YES: `−3.2 → +5.6` if `pi/432` is granted; a clean *negative* is still a real result |
| **3 — `sin²θ₂₃ = 4/7` external verdict** | **a verdict you don't control** — the one genuine *forward* bet | no direct Bayes, but the highest-credibility outcome possible (confirmed, not fitted) |

**Discipline carried over from the parked project (do not break):**

- The `pi/432` search stays **quarantined** in `experiments/pi432_action_search/`
  — nothing there is imported by [compute/audit.py](compute/audit.py), nothing
  there moves Bayes credit until it produces a real candidate action with explicit
  assumptions and kill conditions.
- The `θ₂₃` prediction stays **frozen** in
  [compute/prediction_registry.py](compute/prediction_registry.py) (`Q2`,
  hash-locked). New analysis cross-checks the payload read-only; it never retunes it.
- Every new probe carries **a kill condition** and an honest `EXPLORATORY /
  OPEN` verdict. Converging-negatives are recorded, never spun as positive.
- Never raise a public claim above [STATUS.md](STATUS.md). If prose drifts stronger,
  weaken the prose.

---

## The scoreboard, in one place (verified live)

| credit policy | `ln B` | verdict |
|---|---|---|
| historical (only `8/3` closed) | −21.3 | null |
| **today's closed-theorem floor** | **−3.2** | **null (mildly disfavoured)** |
| + geometric `pi/432` credited | +5.6 | CHO favoured |
| target (program complete) | +36.2 | CHO |

The sign flips **only** on the `pi/432` grant. That is why Track 2 is the lever and
Tracks 1 and 3 are scope/credibility plays, not scoreboard plays. Be honest about
which is which.

> **Progress (2026-06-11).** Track 2 step 1 and all of Track 3 are DONE — see the
> `✓ DONE` markers in the steps below. **All of it is diagnostic: the scoreboard is
> unchanged at `ln B = −3.2`.** Track 2 produced the *conditional* uniqueness result
> (not the jackpot), and Track 3 hardened the `theta23` value to an operator
> invariant while the physical `N5` map stays open. Track 1 is not started.

---

## Track 1 — Causal-set / discrete spacetime (grow the theory)

### In plain terms

Right now the framework treats spacetime as a fixed backdrop and gravity is
**out of scope**. But your dark-energy machinery already borrows *causal-set
theory*, where spacetime is a discrete web of events and dark energy comes from
**counting** those events. That same discrete web is, in principle, a theory of
gravity. So gravity and (dynamical) dark energy live in the *same room* — this is
the richest unexplored territory, and it is where the live DESI data is.

### Where it stands

- [compute/causal_set_lambda.py](compute/causal_set_lambda.py) — bridges CHO's
  `Λ¼ ~ M_P/3⁶⁴` to Sorkin's pre-data law `Λ ~ 1/√V` (V = number of spacetime
  atoms), and shows `64 ≈ log₃(V_observed)/8`. **Honest debit:** it uses the
  *observed* 4-volume as input, so it trades "why 64?" for "why is the universe this
  old/large now?" (the cosmic-coincidence problem). It *relocates* the mystery.
- [compute/everpresent_lambda_tracking.py](compute/everpresent_lambda_tracking.py)
  — takes the *everpresent* reading seriously: `Λ(t) ~ H(t)²`, so dark energy
  *tracks* the critical density and the two readings (static `w = −1` vs.
  fluctuating) diverge in the past by `E(z)²` (~70× at z=5). **Honest debit:** CHO
  is a *spectator* — it sets only today's normalization; the time-dynamics is pure
  causal-set content, and a smooth `Λ ~ H²` is degenerate with a rescaled Newton
  constant. The real dark-energy content is in the **sign fluctuations**, which the
  module does *not* simulate.

### Concrete steps

1. **Simulate the fluctuations, not the heuristic.** Build
   `compute/everpresent_lambda_stochastic.py` implementing the actual stochastic
   everpresent-Λ model (Ahmed–Dodelson–Greene–Sorkin 2004; Zwane–Afshordi–Sorkin
   2018) — the Λ *sign* fluctuations, not the Hubble-4-volume order-of-magnitude
   sketch.
   - **Acceptance:** reproduce the published fluctuation magnitude; compute a
     `w₀–wₐ` track and overlay the DESI DR2 contour.
   - **Kill:** if the model cannot sit inside the DESI `w₀–wₐ` contour at all, the
     everpresent reading is dead — and CHO's static `w = −1` is the lone survivor,
     which then must face the 2024–25 evolving-dark-energy hints head-on. Either
     way, record it.

2. **Promote CHO from spectator to participant.** Build
   `compute/cho_labelled_causal_set.py`: put a `C⊗H⊗O` label on each causal-set
   element and ask whether the element-counting law *forces* base-3 and/or the
   exponent `64` from the algebra's own structure, instead of inserting them.
   - **Acceptance:** a counting law in which the `3` (base) or `64` emerges from the
     algebraic labelling — this is the bridge from "CHO sets today's value" to "CHO
     sets the dynamics," and the only way Track 1 earns Bayes credit on the `64`
     exponent (~6 bits).
   - **Kill (already a tripwire):** the divergence shape is currently
     *label-independent* — if the CHO label adds nothing to Sorkin's count, CHO
     stays a spectator. Log the converging-negative; no credit moves.

3. **Reach for a gravity brick from the same web.** Combine
   [compute/gravity_curvature.py](compute/gravity_curvature.py) (the `G2`-covariant
   associator metric) with the CHO-labelled causal set to attempt an emergent
   continuum metric.
   - **Acceptance:** a metric that emerges from the discrete CHO causal set and
     reduces toward `SO(3,1)` — the first step past the parked Phase-5 gravity gate.
   - **Kill:** if the associator metric stays positive-semidefinite (Euclidean) with
     no Lorentzian reduction (the existing Phase-5 finding), gravity stays out of
     scope; record and stop.

### Honest scoreboard impact

**Low** direct Bayes (CHO is a spectator in the dynamics), **high** topical
relevance (live DESI data), and it **grows the theory's scope** to gravity +
cosmology. This is "grow the theory," not "win the scoreboard." The one place it
*could* touch the scoreboard is step 2 (forcing the `64` exponent) — keep that
ambition honest: right now it relocates the mystery, it does not abolish it.

---

## Track 2 — The `pi/432` rigidity / uniqueness theorem (the scoreboard jump)

### In plain terms

`pi/432` is the number the whole verdict hinges on. The good news: it is **not**
three lucky coincidences. Two of its three pieces already have real reasons —
the `π` has a candidate geometric "Berry phase" half-twist, and Schur's lemma fixes
the flat normalization **if** the `16 × 27` product carrier and its factor-wise
symmetries are assumed. The factorization ranking does not derive that physical
product symmetry or select the carrier. The missing piece is the
*dynamical rule* (an "action") whose natural resting state produces this twist on
these two spaces. The user's sharpening is the key move: don't just **find an**
action that gives `pi/432` — prove the action is **essentially the only one**.
That is a *rigidity / uniqueness* theorem, and it is what actually convinces a
skeptic.

### Where it stands

- The durable decomposition is `pi/432 = (Berry/WZ π) × 1/(16·27)`. What is missing
  is the `F4`-breaking action that *selects* the flux, the carrier, and the seed
  spectrum.
- The quarantined sandbox
  [experiments/pi432_action_search/](experiments/pi432_action_search/) has the
  state of play: [ruled_out_routes.md](experiments/pi432_action_search/ruled_out_routes.md)
  (heat-kernel `a4/a2`, finite KO-θ, `F4`-invariant `OP²` potentials, single-scale
  RG — all killed as *direct* routes), the top-3 live probes (moment-map orbit
  quantization, anomaly/WZ inflow, Jordan-nonassociative spectral action), and a
  first actual action functional,
  [candidate_wz_jordan_entropy_action.py](experiments/pi432_action_search/candidate_wz_jordan_entropy_action.py),
  whose conditional Euler–Lagrange equations output the seed ratios
  `(1, √Φ, Φ)` once `Φ = pi/432` is supplied. Supporting gates already quantize
  the WZ coefficient to an integer
  *level* (primitive nonzero level → half-flux `π`), but **level-one primitiveness
  and the `Δ₉ × J₃(𝕆)` carrier still have to be derived from the CHO action**, not
  inserted.
- **Exact Lean WZ arithmetic (2026-12-04).** `formal/CHO/WZLevel.lean` now proves
  the supplied disk action changes by `2πk` under the `4π` solid-angle filling
  shift, making phase single-valuedness equivalent to an integer level. Given
  the half-turn action and a 432-dimensional carrier, it also proves that every
  nonzero signed integral level has absolute normalized density at least
  `π/432`, with equality exactly at levels `±1`. The same module checks that
  the existing conditional `16`- and `27`-dimensional trace normalizations
  combine to this `1/432` weight. It also checks that levels zero and two are
  filling-independent, so neither the integer condition nor this arithmetic
  characterization shows that CHO selects a primitive level or the carrier.
- **WZ orientation correction (2026-12-04).** Lean proves opposite half-turn
  action lifts have identical phases for every integer level. At level one,
  `+π` and `-π` also differ by exactly the `2π` filling ambiguity, so their
  real-valued signs alone cannot physically select a frame ordering. The
  sandbox assigns grades to an already ordered pair; it does not derive that
  ordering from the WZ phase. Additional structure or dynamics remain needed.
- **Normalized WZ filling ambiguity (2026-12-04).** Lean proves that if the
  WZ action itself is divided by 432 before exponentiation, filling independence
  holds at integer level `k` exactly when `432` divides `k`; in particular it
  fails at level one. Even without exponentiating the divided action, the
  real half-turn lifts `±π` yield different normalized numbers. The current
  candidate inserts `π/432` into the entropy gap but supplies no
  filling-independent prescription for that choice of lift. This does not
  rule out a separately defined gauge-invariant observable or extra structure.
- **Determinant-sector geodesic bridge (2026-12-04).** A new conditional route
  replaces the divided WZ lift by the shortest normalized phase distance of a
  carrier holonomy. For 432 phase angles whose sum is an odd multiple of `π`
  (determinant holonomy `−1`), Lean proves that the normalized mean-square
  phase is at least `(π/432)²`, with equality at the uniform phases
  `π/432`; hence the RMS phase is `π/432`. The connection between real phase
  lists, matrix holonomy, and geodesic distance is not formalized in Lean.
  The `L1` and `L∞` normalized phase
  distances have the same minimum by triangle inequalities. This closes the
  **conditional scaling step** without a filling-dependent phase lift, but it
  does not derive the carrier rank, its determinant holonomy sector, or the
  geodesic action/minimum principle from CHO dynamics.
- **Product-carrier determinant test (2026-12-04).** Lean proves
  `det(A ⊗ B) = det(A)^27 det(B)^16` for the proposed `16 × 27` carrier.
  A determinant `−1` on the 27-factor alone is repeated an even number of
  times and cancels; one on the 16-factor survives because 27 is odd. A global
  `−1` on all 432 modes also has determinant `+1`. Lean further proves a
  continuous real-orthogonal family over a preconnected space containing a
  determinant-one point stays determinant one, and that complexifying and
  tensoring determinant-one real factors preserves this. Consequently, a
  factorized holonomy lying in such connected real-orthogonal symmetry
  representations cannot supply the assumed `−1` determinant sector. This
  does not rule out more general complex connections, disconnected or
  non-factorized structures, or independently supplied boundary holonomy.
- **Spinor-only phase test (2026-12-04).** Lean now proves the odd-total-phase
  lower bound for any positive finite dimension. If the determinant half-turn
  is placed on 16 phase angles and those same angles are repeated across all
  27 other modes, their normalized RMS minimum is `π/16`, exactly 27 times
  `π/432`; equality is attained. Thus the product's odd determinant alone
  does not deliver the unrestricted phase minimum. This is a phase-list
  theorem modeling a spinor-only factor with identity on the 27-factor; Lean
  does not yet identify the lists with unitary matrix spectra. More general
  complex phases on both factors are not excluded by this restricted test.
- **Berry transition root obstruction.** Lean proves that its unit-winding
  equatorial `U(1)` transition has no continuous closed `n`th root for any
  `n > 1`, including 27 and 432, allowing any initial root phase. Thus the
  uniform fractional phase cannot be obtained by globally taking such a
  root of this transition. This does not exclude local roots, different
  Berry data, or other carrier and connection constructions, and does not
  resolve the physical action or determinant-sector obligations.
- **Determinant connection does not select the phase minimum.**
  `formal/CHO/BerryDeterminant.lean` checks explicit diagonal connection forms
  on the Berry line plus 431 trivial lines. A global trace-free deformation
  leaves the clutching and determinant connection unchanged, while spreading
  the equatorial half-turn from one eigenphase to all 432. Both holonomies
  have determinant `−1`, but the principal-phase RMS costs are `π/√432` and
  `π/432`, respectively. The uniform holonomy is attained on this loop
  without choosing a global root of the Berry transition. The rank-432
  carrier is supplied here; selecting the uniform connection or holonomy
  still requires independent CHO dynamics or symmetry.
- **Yang–Mills selection test.** `formal/CHO/BerryYangMills.lean` derives the
  curvature profiles of that diagonal affine family from its spherical
  potentials. Each summand keeps its normalized flux `(1,0,…,0)`, although
  their sum—and hence the determinant connection—stays fixed. The computed
  round-sphere energy is
  `π + (4π/3) Σᵢ(wᵢ−sᵢ)²`, with a unique minimum `π` at the sparse connection.
  The uniform-equator representative instead has energy
  `π + (4π/3)(431/432)`, despite its smaller equatorial RMS holonomy phase.
  The uniform central-curvature profile is impossible in this split family.
  This is a meaningful no-go for using this Yang–Mills functional on this
  family to select the `π/432` holonomy; it is not a classification of all
  connections or a derivation of the CHO action.
- **Beyond the affine family.** `formal/CHO/BerryYangMillsBounds.lean` proves
  by an integral square inequality that `π` is a lower bound for *all*
  continuous axisymmetric diagonal curvature profiles with linewise flux
  `(1,0,…,0)`, attained by the sparse connection. If the holonomy on the
  equator is the uniform central phase `exp(iπ/432)`, the same class has
  energy strictly greater than `π(1+431/432)`, for every integer phase
  branch. Lean proves that equality would force incompatible hemisphere
  means at their common boundary for a continuous profile. This is
  stronger than comparing two chosen connections, but it does not cover
  off-diagonal connections. The theorem explicitly assumes the linewise
  flux and the relation between the equatorial holonomy and hemisphere
  integral. `formal/CHO/BerryYangMillsSharpness.lean` constructs infinitely
  differentiable sigmoid profiles with those exact constraints and energy
  arbitrarily close to that bound, making it an unattained infimum in both
  the smooth and continuous profile classes. Lean also supplies explicit
  smooth north/south Cartesian chart forms obeying the Berry overlap law,
  and checks their latitude potentials differentiate to the profiles. For
  the same near-bound profiles, the clockwise equatorial north-chart
  matrix transport equation has a unique identity-based solution with
  holonomy `exp(iπ/432) I` and determinant `−1`. The chart forms are not
  yet assembled into a formal sphere bundle connection, and chart transport
  is not identified with bundle transport; these profile results alone do
  not decide equality for off-diagonal connections.

  **Global test, using standard geometry (not yet a Lean theorem).** For a
  smooth `U(432)` connection of first Chern number `+1` on the round unit
  sphere, put `E = ∫ ||F||²_HS darea`, with no trace or energy normalization,
  using the orientation convention in which the holonomy loop below has
  determinant winding `+1`.
  The following argument includes off-diagonal connections: `E ≥ π`, attained
  by the sparse Berry connection. For equatorial holonomy
  `exp(iπ/432) I`, with the compatible orientation, it gives the stronger
  `E ≥ π(1+431/432) > π`. Thus this Yang–Mills functional does not select
  the central `π/432` holonomy even among arbitrary smooth connections.
  This is a mathematical argument using external differential geometry, not
  a complete Lean verification and not a derivation of the CHO action.

  To see the normalization, take the poles on the chosen equator and let
  `γ(s)` be the based holonomy around the lune between longitude zero and
  longitude `2πs`. Then `γ(0) = γ(1) = I`, `γ(1/2)` is the equatorial
  holonomy, and the determinant winding is `+1`. The holonomy-variation
  formula expresses the longitude derivative as the meridian integral of
  parallel-transported curvature. Writing `F = f sin θ dθ∧dφ`, Cauchy–Schwarz
  and `∫₀^π sin θ dθ = 2` give
  `∫₀¹ ||γ'(s)||²_HS ds ≤ 4π E`. This is the sphere loop reduction
  discussed by [Fine](https://arxiv.org/abs/math/0002072), §§I–III.
  `CHO/BerryHolonomyEstimate.lean` now checks the analytic part: if a
  matrix-valued longitude velocity equals the integral of unitary-conjugated
  curvature over `u ∈ [-1,1]`, then `L² ≤ 4π E`. It proves Frobenius-norm
  invariance under unitary conjugation and does not assume diagonal
  curvature. `CHO/BerryHolonomyVariation.lean` derives the local variation
  identity from the transport and mixed-derivative equations, retaining the
  curvature commutator, proves unitarity from skew-Hermitian transport with
  identity initial value, and combines these with the length estimate. The
  transport equations, initial value, endpoint velocity relation, and identification of
  the supplied fields with an actual connection and its holonomy remain
  hypotheses.

  Lift `γ` to the universal cover of `U(432)` with its lifted
  Hilbert–Schmidt metric. Completeness and bi-invariance give minimizing
  geodesics that project to one-parameter subgroups; compare the unitary
  geodesic and logarithm formulas in
  [Pertici–Dolcetti](https://arxiv.org/abs/2402.12209), §1. The endpoint
  over `I` for winding one has logarithm eigenphases `2πkᵢ`, where
  `Σkᵢ = 1`, so its squared distance is at least `4π²`. Hence `E ≥ π`.
  Equality forces a constant-speed shortest geodesic; Lean proves the
  required integer equality case, where exactly one `kᵢ` is one. Its
  halfway point is conjugate to `diag(-1,1,…,1)`, not central.

  For the central midpoint, minimize the two half-path lengths separately
  in the universal cover. The two geodesic logarithms have eigenphases
  `2π(aᵢ + 1/864)` and `2π(bᵢ - 1/864)`, with integer branches satisfying
  `Σaᵢ + Σbᵢ = 1`; the two eigenbases need not agree. Cauchy–Schwarz on
  each half gives
  `E ≥ 2π Σ[(aᵢ+1/864)²+(bᵢ-1/864)²]`.
  `berryCentral_midpoint_branch_bound` proves in Lean that the sum is at
  least `863/864`, for all branches, and
  `berryCentral_midpoint_branch_sharp` checks that this arithmetic bound is
  attained. This yields the stated central energy bound if the geometric
  reduction holds; arithmetic sharpness alone does not establish a smooth
  connection attaining it.

  Independently, `CHO/UnitaryLoop.lean` proves that every non-nullhomotopic
  based unitary loop over a unital C*-algebra reaches the `-1` spectral
  cut, using the contractible principal-logarithm ball.
  `CHO/SphereLength.lean` turns this into a sharp `2π` Frobenius-length
  bound for every differentiable based unitary matrix loop with
  non-nullhomotopic determinant: an antipodal eigenvector follows a unit
  sphere loop, whose length is at least `2π`. This proof does not assume
  diagonal matrices or use the geodesic-lift theorem. Lean also proves the
  central gap without geodesic or integer-branch assumptions: extend the
  antipodal vector to an orthonormal frame. Every frame vector travels at
  least `π/432` on each half; one travels at least `2π - π/432` on one
  half. Summing squared frame lengths, using the Frobenius trace identity
  and Cauchy–Schwarz, gives `E ≥ π(1+431/432)`. Lean strengthens this to
  `E > π(1+431/432)` under the same continuous-speed hypotheses: equality
  would force constant speeds on each half, continuity would equate the
  antipodal frame member's half-lengths, and those equal lengths cannot
  saturate the central geometric bound. This includes off-diagonal matrices.
  The unrestricted `E ≥ π` and strict central gap both hold under explicit
  holonomy-loop, transport, variation and regularity hypotheses; left-trivialization is
  proved to preserve speed. The central result is also composed directly
  with the local transport equations and retains the curvature commutator.
  The determinant non-nullhomotopy hypothesis can now be supplied by
  nonzero determinant winding: Lean constructs a continuous real phase lift
  of every determinant loop, proves its phase-change formula, and proves
  zero scalar winding is equivalent to nullhomotopy. The actual Bloch
  transition loop has winding one; any matrix determinant loop homotopic to
  it, or equal to it times a nullhomotopic phase factor, satisfies the
  topological hypothesis. Such a factor is nullhomotopic when it extends
  across a simply connected space, including the checked Bloch disk.
  The explicit rank-432 Bloch clutching loop has determinant winding one.
  Two arbitrary, potentially off-diagonal chart factors extending over
  independent simply connected domains preserve the normalized winding.
  Lean derives the normalized lune endpoint relation from fixed initial
  transport and vanishing pole terms, and combines it with the local
  transport equations and clutching factorization to prove both bounds.
  Picard–Lindelöf, uniform local bounds and finite gluing now construct
  unitary transport on the whole interval for every continuous skew-adjoint
  matrix coefficient, including full endpoint derivatives. A sharp
  Frobenius-norm stability estimate now gives a jointly continuous transport
  family for jointly continuous coefficients on any compact parameter set
  and closed interval, including off-diagonal coefficients. If the longitude
  derivative of the coefficient exists and is jointly continuous, Lean now
  constructs the longitude derivative of the transport for interior
  parameter values and proves its mixed transport equation and local
  holonomy–curvature variation formula. It constructs a continuous
  endpoint-transport derivative and derives the velocity and integral
  regularity needed for both energy bounds from jointly continuous regular
  coefficient data on an extended longitude rectangle. The strict central
  gap also follows directly for this regular data and nonzero loop winding.
  The extension, pole conditions and an appropriate topological hypothesis
  remain; applicability to arbitrary smooth sphere connections is unproved.
  `CHO/BerryLuneSharpness.lean` now constructs explicit regular rectangle
  transports with winding one and the central midpoint whose energies lie
  strictly above and arbitrarily close to the bound. The reparameterized
  smooth-profile energy equals the matrix curvature energy exactly. Thus
  the bound is an unattained infimum for the stated regular rectangle
  class, including off-diagonal competitors. Their edge curvature norms
  differ, so no unitary seam gauge can glue these particular witnesses
  into sphere connections. Other sphere-compatible near-bound families
  remain possible; sphere-bundle assembly and pole smoothness remain open.
  For the separate smooth Cartesian chart family, Lean now identifies the
  equatorial matrix gauge with the winding-one carrier transition, proves
  its unitary gauge equation, and constructs north and south equatorial
  transports with the same central endpoint. It also checks that the
  deformation preserves the chart-form trace pointwise and has constant
  profile trace. This is equatorial chart compatibility, not yet bundle
  construction or global bundle transport.
  `CHO/BerryBundle.lean` constructs a topological complex line bundle and
  its direct sum with 431 trivial lines. Its unit Bloch eigenframes have
  the bundle transition on the entire overlap, and its actual equatorial
  rank-432 transition is the winding-one carrier matrix loop. The line
  bundle has no continuous nowhere-zero section. With the clockwise
  equator and reverse chart direction, its actual transition matches the
  gauge used in the explicit transport equations. On the full overlap the
  actual unitary matrix transition satisfies the smooth chart-form gauge
  equation, and it intertwines their transport equations along any
  differentiable overlap path. Lean now computes their exterior derivatives
  on arbitrary sphere tangent vectors, including the covered poles: both
  charts yield the central profile times the oriented area form, the
  diagonal commutator vanishes, and the pointwise Frobenius norm squared is
  the area factor squared times the sum of profile squares. This does not
  yet identify a bundled curvature or the profile integral with the global
  sphere integral. Explicit oriented orthonormal latitude frames now prove
  the chart curvature density is longitude-independent; its latitude–longitude
  integral equals the near-bound profile integral, for the same parameter
  giving central equatorial holonomy. A base-preserving
  homeomorphism identifies the line with the Bloch projector's eigenvector
  subspace, with fiberwise complex-linear and norm-preserving maps; this also
  identifies it with the Albert slice's complex-corner eigenvectors after
  reversing `y`. A full Albert-bundle construction, smooth bundle structure,
  and bundled connection are not yet constructed.
  Alternatively, a supplied two-chart transport factorization with a
  nonzero-winding transition supplies the loop and its winding directly.
  A regression explicitly constructs sparse cut-rectangle coefficients
  and transport with the winding-one Bloch endpoint loop and energy `π`;
  it does not construct a smooth connection on a sphere bundle.
  Lean also proves transport uniqueness, concatenation,
  gauge covariance, and a two-chart transport factorization with explicit
  endpoint frame changes.
  A constant diagonal matrix curvature, and any constant unitary conjugate,
  has energy `π` and normalized imaginary trace flux one; an explicit 2×2
  conjugate has an off-diagonal entry. This curvature witness is not a
  construction of an arbitrary connection.

  Nonzero winding requires a longitude seam in any continuous matrix
  transport family starting with a fixed initial matrix: a periodic family
  would contract the normalized loop. Lean also proves that equal seam
  connection coefficients force equal seam transports, so a nontrivial
  clutching sector cannot be modeled by simply imposing periodic coefficients
  in one global frame. The construction must account for frame changes.
  For a continuous transport square starting at the identity, Lean proves
  that the normalized endpoint loop and the right-to-left seam ratio have
  equal determinant winding. For jointly continuous skew-adjoint
  coefficients, it constructs the transport square and derives that seam
  ratio from the compatible unitary gauge-change equation, allowing one-sided
  gauge derivatives at the meridian endpoints. Thus the regular energy
  bounds also follow from a nonzero-winding based seam gauge, without a
  separately supplied winding for the holonomy loop. The gauge loop and the
  endpoint holonomy loop must both be based; the theorem does not construct
  their pole gauges. Regressions include a winding-one matrix seam with a
  nonzero off-diagonal entry and a gauge that is only regular on the closed
  meridian interval.
  Lean now proves a cut-rectangle Stokes identity: the trace of non-Abelian
  curvature has no commutator contribution, and its integral is the seam
  trace jump when pole terms cancel. Jacobi's determinant derivative and
  unitarity identify the jump for a differentiable seam gauge with the
  derivative of its determinant phase. Lean constructs that phase for a
  `C¹` unitary path on the closed interval starting at the identity, with
  one-sided endpoint derivatives, and proves that normalized imaginary trace
  flux equals seam-loop winding without assuming a separate phase lift or a
  unitary extension outside the interval. Given the compatible seam gauge and
  a two-chart transport factorization through a transition and chart factors
  extending over simply connected spaces, Lean now proves that the seam and
  normalized transition have equal determinant winding. Under the additional
  local field, integration and pole hypotheses, normalized trace flux equals
  this clutching winding too; no separate periodic deformation is required.
  A sparse cut-rectangle regression discharges these hypotheses for the
  winding-one Bloch transition and obtains unit flux.
  Lean still does not construct the required regular rectangle coefficients,
  sphere chart frames, frame changes and transport factorization for an
  arbitrary smooth connection,
  derive the compatible seam and clutching data or identify their winding
  with the topological Chern class. Equality of winding is not equality of
  the two loops.
  In particular, closed-interval regularity in `u = cos θ` can fail even
  for a smooth exact form: along longitude zero, the coefficient of `dx`
  is the derivative of `sqrt(1-u²)`, and Lean proves it has no continuous
  extension to the closed interval. Multiplying by `i` gives a smooth flat
  unitary connection in that frame; this is a coordinate/gauge obstruction,
  not a curvature singularity. `BerryPolarEnergy.lean` avoids imposing that
  `u`-coordinate regularity: it transfers the nonzero-winding and strict
  central bounds to the weighted polar-angle integral. For an ambient
  differentiable matrix one-form it derives the coordinate derivatives, pole
  longitude zeros, oriented orthonormal frame, and the `sin θ` curvature
  pullback including the commutator. From regular angular coefficients it
  constructs unitary meridian transport, its longitude and mixed derivatives,
  and the integrability needed for the strict bound. A noncommuting 2×2
  regression checks a nonzero commutator. An explicit smooth cut eigenframe
  now gives a continuous nowhere-zero frame in the constructed Berry line,
  constant at both poles. Its frame seam winds `−1`; the inverse
  coordinate-change seam and its rank-432 extension wind `+1`. The actual
  fiber coordinate change is verified. Lean constructs the unitary,
  differentiable angular seam gauge and derives transport compatibility
  from the angular connection gauge equation; a compatible continuous
  unitary transport square then has endpoint winding `+1`. For compatible
  regular angular coefficients Lean now constructs the transport and loop
  and proves the strict central bound without separately assuming winding.
  An explicit sparse angular regression obeys those coefficient and actual
  seam conditions and has energy `π`; accordingly, it cannot have the
  central midpoint. Lean now also derives its meridian and longitude
  coefficients by projecting derivatives of arbitrary scalar multiples of
  the explicit Bloch cut eigenframe: they are `−i φ sin θ/2` and zero.
  Their rank-432 direct sum agrees with the sparse matrix regression.
  The explicit ambient carrier frame is orthonormal; every skew-adjoint
  carrier matrix is the compression of a skew-adjoint ambient matrix at a
  point. The ambient frame is jointly smooth in the polar variables, and
  smooth skew carrier families have coordinatewise smooth skew ambient lifts.
  The lifts agree at the seam when the carrier values transform by the seam
  gauge; full longitude equivariance makes them periodic. Seam value matching
  alone is not a proof of derivative matching. Its projected derivatives give the sparse meridian coefficient
  and zero longitude coefficient. For arbitrary ambient perturbations with
  matching seam values, Lean derives the full non-Abelian connection seam
  equations, including off-diagonal terms; skew perturbations give skew
  coefficients. A regression exhibits an actual off-diagonal skew
  perturbation. An arbitrary ambient alternating two-form has longitude-independent values
  in the oriented polar frame at each pole; the frame orientations have
  opposite signs.
  This does not yet construct a smooth bundled frame or connection, or
  derive a global smooth ambient representation, regular coefficients,
  curvature, pole conditions and midpoint for an arbitrary smooth connection.
  Polar smoothness does not suffice at the poles: Lean proves that the
  smooth, longitude-independent scalar `sin θ`, which vanishes at both
  poles, has no differentiable ambient extension at the north pole. Along
  a smooth signed meridian through that pole it becomes `sin |t|`, which
  is not differentiable at zero. The smooth polar lifts and seam calculations
  therefore do not establish global sphere smoothness.
  `BerrySphereArea.lean` now defines the Euclidean sphere measure via cone
  volume, proves its total area is `4π`, and matches the polar integral
  for constant densities, including sparse density energy `π`. It also
  proves the full spherical-coordinate derivative has determinant
  `r² sin θ`, proves the open chart is injective and covers the sphere
  modulo a null set, and factors its cone integral to establish the sphere
  measure as the pushforward of `sin θ`-weighted angular measure. Every
  continuous sphere density has the corresponding iterated polar integral
  with longitude `0..2π`. The strict central bound consequently applies to
  the sphere integral when the supplied density matches the polar curvature
  norm and the earlier loop, transport, variation and regularity hypotheses
  hold. The smooth central-profile family also has a continuous sphere
  density whose value agrees with the squared curvature norm computed in each
  hemisphere chart. Its sphere integral is the chart energy and approaches
  the central threshold. This does not yet identify a bundled smooth
  connection or its holonomy and curvature with those chart calculations,
  so global sharpness remains unproved. Lean has not derived the polar
  hypotheses or the density matching for an arbitrary smooth bundled
  connection. The equality classification is also open.
  `BerryAmbientDensity.lean` strengthens the density bridge: the global
  Berry-plus-trivial projector is exactly the projection onto the polar
  carrier frame. Every continuous ambient alternating matrix two-form has a
  continuous scalar density obtained by contracting it with the outward
  normal and projecting to the carrier. Its sphere integral equals the
  polar integral of the complete compressed two-form norm, including
  off-diagonal entries. The strict central bound now applies to that global
  density whenever compatible regular polar data and transport are supplied
  and their curvature equation uses the ambient two-form's compression. The
  compressed polar curvature's continuity and scalar density match are
  proved rather than assumed. Constructing the regular data and their
  curvature equation from an arbitrary smooth bundled connection remains open.
  The central-profile family is now also realized by continuous ambient
  alternating two-forms whose polar compressions are the explicit central
  curvature matrices and whose sphere energies approach the threshold. This
  is a global two-form construction; the later projected-connection
  construction realizes the same compressed profile and energy, not an
  asserted equality of the full ambient two-forms.
  `BerryProjectedCurvature.lean` proves the projected-connection Gauss
  formula for the actual smooth polar carrier frame and a differentiable
  skew ambient one-form. It constructs a global alternating curvature
  form from the global projector, its explicit differential and the ambient
  one-form, establishes continuity under entrywise continuity assumptions,
  and identifies its compression with projected polar curvature. For
  regular polar coefficients Lean constructs continuous unitary transport
  and proves the strict sphere-energy bound when its midpoint is central;
  the curvature equation, skewness, pole condition and seam law are derived.
  A nonzero off-diagonal example checks the normal term's sign. Deriving an
  ambient representation from arbitrary bundled connections, polar
  coefficient regularity and central holonomy remains open.
  `BerryProjectedRegularity.lean` closes the polar regularity gap for any
  globally smooth skew ambient one-form: it derives both angular coefficient
  derivatives, their required continuity and ambient density continuity
  directly from smoothness. The transport and strict bound then follow
  conditional only on the constructed midpoint being central. It remains
  open to represent arbitrary smooth bundled connections this way and
  identify their intrinsic curvature and holonomy with these constructions.
  The regularity assumptions have been corrected from `ContDiff ℝ ⊤`,
  which means analytic in this mathlib version, to `ContDiff ℝ ∞`. A
  non-analytic smooth off-diagonal connection now exercises the bound.
  `BerryProjectedLift.lean` extends a smooth ambient field from a neighborhood
  of the compact sphere and skew-symmetrizes it without changing its
  compressed tangent coefficients. It constructs transport and obtains the
  conditional strict bound, and proves that curvature and energy do not
  depend on the chosen smooth skew ambient lift when the projected
  coefficients agree. A smooth partition of unity also glues compatible
  local ambient representatives into a global skew lift and transport
  without requiring their full ambient values to agree or supplying a
  global field. A regression uses two distinct radial representatives.
  Smooth carrier-frame one-forms now have smooth ambient extensions that
  preserve their compression and skewness; tensorial unitary changes of
  frame leave those extensions unchanged. Deriving compatible carrier
  one-forms from an arbitrary intrinsic bundled connection remains open.
  `BerryCartesianFrames.lean` constructs the smooth north and south
  rank-432 carrier frames on Cartesian neighborhoods, proves their full
  projector and unitary overlap and relates them to the polar frame.
  Smooth skew local one-forms with the tensorial overlap law now produce
  the global projected connection, transport and conditional strict bound.
  `BerryCartesianCoordinates.lean` proves the stereographic charts and
  their inverses are smooth and mutually inverse on the sphere. Smooth
  chart one-forms extend to ambient directions by tangent projection and
  pullback, preserving tangent values and killing radial vectors. The
  projected reference connection satisfies the inhomogeneous Berry overlap
  law, and subtracting it realizes every smooth unitary two-chart
  connection by a smooth skew ambient representative. The local chart
  transport equation agrees with projected horizontality.
  `BerryCartesianCurvature.lean` identifies the full chart curvature,
  Hilbert–Schmidt density, round energy and polar meridian coefficient
  with their projected counterparts. The strict two-meridian bound now
  applies directly to the chart model without an ambient lift hypothesis,
  for any normalized meridian transports. The common pole frames remove
  any additional gauge factor from the loop product.
  `BerryCentralProjected.lean` constructs a globally smooth skew ambient
  deformation whose projected curvature compresses to the central profile
  away from the poles and whose sphere energy approaches the threshold
  strictly from above.
  Its clockwise equatorial transport, including the actual cut-frame seam,
  has holonomy `exp(iπ/432) I`. This is a genuine projected-connection
  construction, not just a supplied curvature form.
  `BerryCentralRotation.lean` rotates that family from the clockwise
  equator onto the two-meridian loop, proves its round energy is unchanged,
  and computes the required central holonomy on this loop. With the strict
  bound, this gives the exact, unattained infimum over smooth unitary
  two-chart connections. `BerrySmoothBundle.lean` registers the smooth
  Bloch sphere atlas and proves smoothness of the real restriction of the
  Berry-plus-trivial bundle. `BerryBundledConnection.lean` extracts a
  `BerryStereographicConnection` from any smooth mathlib derivative
  preserving the complex structure and the Hermitian metric. It proves
  the local `d + A` formula and derives the full inhomogeneous overlap
  law from the actual bundle transition. `BerryBundledCurvature.lean`
  identifies the actual curvature commutator with the chart curvature on
  arbitrary smooth local sections and transfers the round-area energy.
  `BerryBundledTransport.lean` identifies bundled parallel lifts with
  the two-meridian ODE and proves the strict Yang--Mills bound for
  smooth unitary bundled derivatives with the specified holonomy.
  `BerryBundledRealization.lean` constructs a smooth unitary bundled
  derivative for every smooth unitary stereographic connection, recovering
  its coefficients. It transfers the sharpness family and proves the exact
  unattained infimum `π(1+431/432)` for the bundled problem. The
  central-midpoint geodesic/lift claims remain unformalized and are not
  needed for this verdict. The bundle, action and prescribed holonomy are
  inputs, not derived from CHO.
- **Exact boundary overlap and completion (2026-12-04).**
  `formal/CHO/BoundaryFrame.lean` proves that Albert idempotents have nonnegative
  trace overlap, and that zero overlap is equivalent to Jordan orthogonality.
  When the second idempotent has trace one, overlap is at most one; for
  trace-one idempotents, equality at one occurs exactly when the idempotents
  coincide. Explicit diagonal idempotents attain both global extrema. Two
  trace-one idempotents with zero overlap complete uniquely to a primitive
  orthogonal frame, with an antipodal non-diagonal example. This verifies the
  global-extremum algebra. `formal/CHO/BerrySlice.lean` also proves the exact
  transition-projector overlap `(1+x·y)/2`, including the CP1 geodesic law
  `cos²(θ/2)`. These results do not prove the numerical descent's general
  convergence or the boundary action's origin in CHO.
- **Bounded anomaly result (2026-12-03).** The exact Weyl-reflection calculation
  in `anomaly_wz_inflow.py` finds no degree-three invariant for `Spin(9)`, `F4`,
  or `E6`. By Chevalley restriction, the conventional local four-dimensional
  perturbative gauge-anomaly route (including its semisimple mixed
  gauge-gravitational term) cannot select `1/432` for these candidate groups.
  This does not rule out global anomalies or an intrinsic sigma-model WZ term;
  the arithmetic factor combinations remain non-derivational.
- **Conditional entropy result (2026-12-03).** `formal/CHO/Gibbs.lean` proves
  that, for a finite nonempty set of energy grades and nonnegative normalized
  probabilities, the Gibbs distribution is the unique free-energy minimizer;
  the gap is exactly relative entropy, including at the boundary. For grades
  `(0,1,2)`, the ratios to the grade-zero weight are `exp(-β)` and `exp(-2β)`,
  or `√Φ` and `Φ` if the positive `Φ` and `β = -log(Φ)/2` are supplied.
  This formalizes a variational consequence of the candidate action, but does
  not derive the entropy functional, β, or Peirce grades from CHO dynamics.
- **Action and finite-symmetry correction (2026-12-04).** The simpler proposed
  kinetic-plus-Berry action on the transition sphere does **not** make its
  equatorial half-turn stationary: the explicit closed-loop variation is
  `-π/2` at Berry coefficient `π`. Its `π` remains the holonomy of a chosen
  slice, not an action-selected value. Separately, Burnside's theorem gives a
  full linear span for the finite A₄/Q₈ representation, not continuous SU(2)
  symmetry; `x⁴+y⁴+z⁴` is an explicit nonconstant invariant under signed
  coordinate permutations. Lean now checks the signed-permutation invariance
  and nonconstancy. These correct R2 claims but do not invalidate the separate
  conditional Jordan/WZ boundary-action candidate or close its action-origin
  gap.
- **Berry globalization obstruction (2026-12-03).** The complex transition
  sphere contracts in `OP²` through primitive Albert idempotents, by the
  explicit coordinate homotopy in `formal/CHO/BerrySlice.lean`. Consequently,
  by homotopy invariance of Chern classes, its `c₁ = ±1` Berry line bundle
  cannot extend to a line bundle on the full `OP²` target. Lean now also checks
  the standard complex 2×2 Bloch matrix's Hermitian, idempotent, trace-one, and
  overlap identities in `formal/CHO/BlochProjector.lean`. Its complex corner
  agrees with the Albert transition projector (after reversing the imaginary
  coordinate), including overlap traces. Lean also verifies continuous north
  and south spanning eigenvectors and their equatorial transition factor
  `cos θ + i sin θ`: the corresponding angle-circle loop has winding one and
  is not nullhomotopic. Its `U(1)` phase on the boundary of the closed complex
  unit disk has no continuous extension across that disk (the plane case
  follows too). Lean now proves that no pair of nonzero continuous hemisphere
  gauge factors can trivialize this transition and, using explicit hemisphere
  maps, that every continuous Bloch-projector eigenvector field on the sphere
  vanishes somewhere. The explicit normalized-spinor Bloch map is continuous
  and surjective; two spinors have the same image exactly when they differ by
  a unit complex phase. Lean gives a homeomorphism between the phase quotient
  and the Bloch sphere and proves the map has no continuous global section.
  The topological Berry line bundle and the rank-432 direct sum are now
  constructed, with compatible unit eigenframes and no nowhere-zero line
  section. Its total space is identified with the Bloch projector eigenvectors
  by a base-preserving, fiberwise linear and norm-preserving homeomorphism,
  including the Albert slice's complex corner with reversed `y`. A full
  Albert-bundle identification, the Chern-class computation, and the extension
  implication over `OP²` remain unformalized.
  The slice phase remains valid;
  an enlarged carrier or extra structure is not excluded.

### Concrete steps

1. **Reframe the question from existence to rigidity.** Build
   `experiments/pi432_action_search/uniqueness_gate.py`. Instead of "find an action
   that gives `pi/432`," characterize the *space* of admissible WZ/period actions on
   the `Δ₉ × J₃(𝕆)` carrier and ask: is `pi/432` + the seed spectrum **forced**, or
   is it one of many?
   - **Acceptance (the jackpot):** prove that level-one + the carrier are forced by
     the CHO arena, so the action is essentially unique → `pi/432` becomes
     **derived** → scoreboard `−3.2 → +5.6`.
   - **Acceptance (the honest negative, still valuable):** exhibit inequivalent
     carrier/action/level choices that reproduce the same arithmetic, and state
     which extra structure would distinguish them. Keep the scoreboard at `−3.2`;
     do not assume there is only one residual choice.
   - **✓ DONE (2026-12-03, conditional dimension result).**
     [uniqueness_gate.py](experiments/pi432_action_search/uniqueness_gate.py)
     finds `(16,27)` as the unique two-factor dimension split in its declared
     catalog, not a unique pair of groups or carrier geometry. `Spin(9) × G2`
     gives a competing 16×27 irreducible product: `G2`'s real 27
     (`Sym²₀(ℝ⁷)`) is not the Albert Jordan module, and `SO(16)` supplies another
     real irreducible origin for dimension 16. Integrality permits all WZ levels,
     including zero; it does not select primitive nonzero `|k|=1`. The
     `pi/432`-from-CHO claim stays **OPEN** and the scoreboard stays `−3.2`.

2. **Attack the carrier-selection via the moment-map route.** The top probe
   [moment_map_orbit_quantization.py](experiments/pi432_action_search/moment_map_orbit_quantization.py)
   is precisely about whether the carrier data is *selected* by symplectic
   reduction rather than chosen. This is the natural engine for step 1's positive
   branch.
   - **Acceptance:** a moment-map / symplectic reduction that lands on the
     `Δ₉ × J₃(𝕆)` carrier and level-one flux **without inserting them**.
   - **Boundary result (2026-12-03).** The exact rational gate
     [moment_map_op2_obstruction.py](experiments/pi432_action_search/moment_map_op2_obstruction.py)
     shows the direct Hamiltonian `F₄` action on `OP² = F₄/Spin(9)` is impossible:
     the stabilizer has no fixed covector in `𝔣₄*`, so an equivariant moment map
     would vanish and contradict symplectic nondegeneracy. This kills the direct
     `OP²` route, not a larger symplectic carrier/reduction. The carrier, level,
     and action remain underived; no Bayes credit moves.
   - **Orbit-identification correction (2026-12-03).** The existing
     [epsilon_orbit_selection.py](compute/epsilon_orbit_selection.py) conflated
     real representation orbits with the compact coadjoint orbits used in
     quantization. The Spin(9) real spinor sphere is 15-dimensional, whereas
     the spinor-weight coadjoint orbit is 20-dimensional; the real E6(-26)
     rank-one cone orbit has odd dimension 17. The audit now checks these
     distinctions and no longer claims the coadjoint carriers are selected.
     The larger symplectic reduction remains the open problem.
   - **Normalization correction (2026-12-03).** The legacy
     [epsilon_symplectic_volume.py](compute/epsilon_symplectic_volume.py) computes
     Weyl dimensions and tensor-product dimension multiplicativity; it does not
     integrate a symplectic form or compute Liouville volume. The `432` result is
     therefore a conditional representation dimension, not a phase-space volume
     or physical measure. The audit contract and output now say this explicitly.

3. **Rule out the alternative origins (the trap).** The companion result
   [compute/higgs_quartic_geometry.py](compute/higgs_quartic_geometry.py) shows the
   lesson the whole program keeps hitting: every integer in the theory (24, 64, 432)
   has *three or four* equally-good origins. A uniqueness theorem must therefore
   explicitly **rule out the rival origins** of `16`, `27`, and the level, or it has
   not proved uniqueness.
   - **Acceptance:** an enumeration of the candidate origins with a forcing argument
     (or an honest statement that they cannot be separated → the negative branch of
     step 1).
   - **✓ DONE (2026-12-03, honest negative).** The uniqueness and multi-factor
     gates record the explicit `Spin(9) × G2` 16-by-27 Schur alternative, the
     `SO(16)` vector as another 16-dimensional real module, and the integer-level
     ambiguity. These are not full CHO countermodels: the G2 module is not
     `J₃(𝕆)`, and whether CHO dynamics selects the Jordan carrier and primitive
     WZ level remains unproved. Dimension/Schur data alone do not distinguish
     these origins, so no uniqueness or Bayes credit is claimed.

### Honest scoreboard impact

**This is the only track that can flip the sign.** Highest reward, highest risk.
The decisive, *new* conceptual move is the uniqueness framing: a clean *negative*
("the current assumptions do not uniquely force `pi/432`") is itself useful. It
surfaces the actual residual choices instead of pretending there are none or
compressing them into an unsupported single knob. Keep the quarantine: nothing
here moves the scoreboard until a real candidate action exists with assumptions
and a kill condition.

---

## Track 3 — `sin²θ₂₃ = 4/7`, the external verdict (the forward bet)

### In plain terms

Almost every number the framework quotes is a *postdiction* — it explains a value
already measured. **One** number is a genuine *forward* bet on something not yet
decided: the neutrino "atmospheric" mixing angle, predicted to be `sin²θ₂₃ = 4/7`
(the *upper octant*). DUNE and Hyper-Kamiokande will decide it this decade. This is
the first thing that could be **confirmed rather than fitted** — the most credible
outcome a theory can have, because you don't control the experiment.

### Where it stands

This track is the *most developed* on the theory side already:

- The value is **frozen** as `Q2` in
  [compute/prediction_registry.py](compute/prediction_registry.py) (hash-locked).
- The value is **proved canonical**:
  [compute/theta23_fano_invariance.py](compute/theta23_fano_invariance.py) shows
  `4/7` is a finite-geometry invariant — vacuum-independent (every point of the
  Fano plane lies on exactly 3 lines) and convention-independent (under
  `Aut(Fano) = PSL(2,7)`, order 168). No referee can say "you picked the labels."
- The reach is **quantified**:
  [compute/theta23_experimental_reach.py](compute/theta23_experimental_reach.py)
  — at DUNE/Hyper-K precision `σ ~ 0.01`, `4/7` separates from maximal at `7.1σ`
  and from the `3/7` mirror at `14.3σ`; a `5σ` octant verdict needs only
  `σ ≤ 0.0143`. Current data is in genuine tension (the normal-ordering global
  minimum sits on the `3/7` side), so this is a real bet under live pressure.
- The "sharpest claim" status is **machine-checked**, not editorial
  ([compute/prediction_defensibility.py](compute/prediction_defensibility.py)).

The **one open obligation** is the `N5` bridge: the physical map
"atmospheric mixing probability = (Fano lines avoiding the vacuum)/(all lines)".
The *value* `4/7` is forced; the *bridge* to physics is not yet an operator theorem.

### Concrete steps

1. **Sharpen the `N5` bridge from a count to an operator.** Extend
   [compute/epsilon_mixing_coefficients.py](compute/epsilon_mixing_coefficients.py)
   toward a PMNS mixing *operator* whose atmospheric entry is *forced* to `4/7`,
   rather than read off the Fano incidence table.
   - **Acceptance:** a mixing operator on the neutrino sector whose `θ₂₃` entry is
     `4/7` by construction, with the other entries consistent with the measured
     `θ₁₂`, `θ₁₃`.
   - **Kill:** if the operator can produce other octant ratios just as naturally,
     `N5` stays an open bridge — say so; the forward bet still stands on the frozen
     value.
   - **✓ DONE (2026-06-11).** [theta23_mixing_operator.py](compute/theta23_mixing_operator.py)
     recasts `4/7` as the normalized trace of an explicit rank-`4` Fano-line
     projector and proves it is a single-orbit **symmetry-class invariant** under
     all `168` automorphisms (`Pi_g P(v) Pi_g^T = P(g(v))`, point-transitive). The
     *value-half* is now an operator invariant; the **physical map** (oscillation
     probability = projector trace) is *not* derived, so `N5` stays the one open
     bridge, exactly as the kill clause anticipated. Diagnostic; no row promoted.

2. **Freeze and track — the discipline of a verdict you don't control.** Build a
   thin `compute/theta23_data_tracker.py` that ingests each new
   NuFIT / DUNE / Hyper-K release and recomputes the live tension and `σ`
   **without touching the frozen `Q2` payload**. The whole point is that the
   prediction was registered *before* the data; the tracker only watches.
   - **Acceptance:** a dated, append-only log of the octant tension over time,
     cross-checking `Q2` read-only.
   - **✓ DONE (2026-06-11).** [theta23_data_tracker.py](compute/theta23_data_tracker.py):
     dated, append-only snapshot log scored read-only against the frozen `Q2`;
     current representative data is honestly **UNRESOLVED**.

3. **Pre-register the decision rule (formalize what already exists).** Lock the
   verdict protocol from `theta23_experimental_reach.py` as the registered rule:
   `σ ≤ 0.0143` ⇒ `5σ` octant verdict; a stable lower-octant resolution ⇒ **KILL**;
   an upper-octant value far from `4/7` ⇒ value killed, octant survives.
   - **Acceptance:** the rule lives in the registry as a dated, hash-locked decision
     protocol, so no post-hoc reinterpretation is possible.
   - **✓ DONE (2026-06-11).** Implemented as a **SHA-256 hash-locked `DECISION_RULE`**
     inside [theta23_data_tracker.py](compute/theta23_data_tracker.py) (folded into
     step 2's module rather than a separate registry entry): `sigma <= 1/70` ⇒ `5s`
     octant verdict; a stable lower octant ⇒ KILL; a far-upper value ⇒ value killed,
     octant survives. Editing the rule after the fact trips the lock.

### Honest scoreboard impact

**Zero direct Bayes** — it is a forward bet, not yet decided, and it is deliberately
`ε₀`-independent so it stands clear of the `pi/432` seam. But it is the single
highest-*credibility* outcome available: an experiment you don't control either
confirms or kills it. The value-half is already as hardened as it can be without
data; the only remaining theory work is the `N5` bridge (step 1).

---

## How the three tracks interact (and the recommended order)

There is a real link between Tracks 1 and 2. Both are attacks on the **same hole**:
the parked project proved that *static algebra fixes kinematics but never dynamics*
— it can give states, charges, chirality, and the generation count, but it cannot
emit a **measure or a scale**. Track 2 hunts that missing dynamical object in the
*continuous* language (a WZ/Berry-flux action); Track 1 hunts it in the *discrete*
language (a causal-set counting law). A `C⊗H⊗O`-labelled counting dynamics that
produces a measure (Track 1, step 2) is a *candidate* for exactly the dynamical
principle Track 2 needs. **Caveat (honest):** causal-set counting has so far
supplied *form, not CHO content* — so treat the link as "two attacks on one hole,"
not "Track 1 will solve Track 2."

**Recommended order:**

1. **Track 3, step 1 + freeze/track first.** Cheapest, and it is the live forward
   bet — the `N5`-bridge work is bounded and the rest is "register and wait for
   DUNE." Lowest effort, highest credibility.
2. **Track 2 (the uniqueness gate).** The scoreboard lever and the genuinely new
   conceptual move. Highest reward; a clean negative is still a real result.
3. **Track 1 (stochastic everpresent-Λ + CHO-labelled counting).** Grows the scope
   into gravity + cosmology and feeds Track 2's "where does CHO get a measure?"
   question. Most open-ended; pursue with DESI data in hand.

**A combined kill condition for the whole phase:** if (a) the uniqueness gate shows
`pi/432` cannot be uniquely forced, **and** (b) the CHO-labelled causal set adds
nothing to Sorkin's counting, **and** (c) the octant resolves to the lower (`3/7`)
side — then the honest conclusion is that `C⊗H⊗O` is a constrained *parametrization*
with one irreducible knob and no dynamical core, and the right move is to publish the
durable Jordan-algebra theorems (A–D) on their own merit and stop the
theory-of-everything claim. That outcome would be disappointing but **not** a
failure of method — it is the honest-null discipline doing its job.

---

*Status of this plan: a ranked set of bets with kill conditions, in the same spirit
as [BIG_BETS_PLAN.md](BIG_BETS_PLAN.md). It promotes nothing, freezes nothing new,
and moves no Bayes credit. Resuming any track means building the first module listed
under it and recording an honest `EXPLORATORY / OPEN` verdict.*
