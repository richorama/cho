# pi/432 Action Search Sandbox

This folder is quarantined from the core audit harness. Nothing here is imported
by `compute/audit.py`, nothing here has an `audit_contract`, and nothing here
moves Bayes credit. The purpose is to search laterally for a real derivation of
`eps0^2 = pi/432` without contaminating the theorem/audit core.

Current target:

```text
derive an F4-breaking dynamical action whose flux gives pi/432
and whose spectrum gives the seed
```

That is stricter than recognizing the number. A slice Berry phase `pi` and the
dimension product `16*27` give candidate arithmetic, not a derived physical
coefficient. The slice Berry line bundle cannot extend over `OP2`, and an
action, carrier, normalization, level and seed spectrum remain open.

## Quarantine Rules

- Do not import these files from core code.
- Do not add these files to `compute/audit.py` until a probe produces a real
  candidate action with explicit assumptions and kill conditions.
- Do not update the scoreboard from these probes.
- Treat every successful exact identity here as a target, not a derivation.

## Already Tried

See [ruled_out_routes.md](ruled_out_routes.md). The short version: heat-kernel
`a4/a2`, finite KO theta, F4-invariant OP^2 potentials, more Schur/trace
witnesses, single-scale RG, and the broad big-bets directions have all failed as
direct derivations.

## Top Three Active Probes

1. `moment_map_orbit_quantization.py`
   - Attack: derive `16*27` as selected quantized carrier data and `pi` as
     minimal Berry/WZ flux via moment-map or symplectic-reduction logic.
   - Acceptance target: an action/reduction that selects the `Delta_9 x J3(O)`
     carrier and level-one flux without inserting them.
   - Boundary result: `moment_map_op2_obstruction.py` exactly rules out a
     Hamiltonian `F4` moment map on `OP^2` itself; the remaining route must use
     a larger symplectic carrier or a reduction with additional structure.

2. `anomaly_wz_inflow.py`
   - Attack: treat `pi/432` as a Wess-Zumino/anomaly/inflow coefficient, not as a
     heat-kernel coefficient.
   - Acceptance target: an anomaly polynomial or descent construction whose
     normalized boundary term forces denominator `432` and level `1`.
   - Bounded result: an exact Weyl-reflection calculation finds no cubic
     invariant for `Spin(9)`, `F4`, or `E6`; conventional local 4D
     perturbative gauge-anomaly descent in these groups therefore cannot select
     `1/432`. This does not exclude global anomalies or an intrinsic sigma-model
     WZ term; the factor-product scan remains arithmetic only.
   - Globalization obstruction: the complex transition `CP1` contracts in `OP2`
     through primitive idempotents, as checked in
     [`formal/CHO/BerrySlice.lean`](../../formal/CHO/BerrySlice.lean). By
     homotopy invariance of `c1`, its Berry line bundle with `c1 = ±1` cannot be
     the restriction of a line bundle on `OP2`. The contraction is Lean-checked;
     the Chern-class implication is standard topology, not yet formalized.
     Slice phases remain valid; enlarged targets or additional structure remain
     possible.

3. `jordan_nonassoc_spectral_action.py`
   - Attack: replace the killed finite associative spectral-action route with a
     Jordan/nonassociative action that has an essential period/WZ term and an
     F4-breaking seed functional.
   - Acceptance target: a nonassociative/Jordan variational principle where the
     period term supplies `pi`, Schur geometry supplies `1/432`, and the seed
     spectrum is stationary rather than inserted.

## Run

```bash
PYTHONDONTWRITEBYTECODE=1 python3 experiments/pi432_action_search/run_top3.py
PYTHONDONTWRITEBYTECODE=1 python3 experiments/pi432_action_search/run_everything.py
```

The runners only check exact arithmetic/structure gates and print next
mathematical requirements. Passing means "still plausible enough to pursue," not
"solved."

## Second-Wave Probes

The broader sweep tries parked radical routes without promoting them:

- `candidate_wz_jordan_entropy_action.py`
- `wz_flux_normalization_gate.py`
- `wz_level_integrality_gate.py`
- `uniqueness_gate.py`
- `multi_factor_carrier_gate.py`
- `f4_invariant_action_census.py`
- `peirce_gap_derivation.py`
- `peirce_grade_reflection_gate.py`
- `seed_spectrum_reduction_gate.py`
- `entropy_principle_derivation.py`
- `frame_lift_f4_breaking.py`
- `f4_breaking_vacuum_gate.py`
- `berry_halfturn_pi_gate.py`
- `flux_normalization_uniqueness_gate.py`
- `free_energy_unification_gate.py`
- `spectral_action_selection_gate.py`
- `product_triple_realisation_gate.py`
- `order_one_obstruction_gate.py`
- `central_simplicity_gate.py`
- `unified_boundary_wz_jordan_action.py`
- `boundary_variation_gate.py`
- `boundary_metric_origin_gate.py`
- `oriented_wz_boundary_gate.py`
- `wz_chain_origin_gate.py`
- `action_origin_unification_gate.py`
- `exceptional_cs_higher_gauge.py`
- `freudenthal_unfolding.py`
- `exceptional_harmonic_analysis.py`
- `adelic_variational.py`
- `motivic_period_geometry.py`
- `topological_string_geometry.py`
- `exceptional_matrix_model.py`
- `categorical_state_sum.py`

Standing result today: no solution. The full sweep keeps several routes alive as
action-principle searches, but none derives the `F4`-breaking action or seed
spectrum.

## First Concrete Candidate

`action_go_no_go.py` is the bounded graduation gate for the current candidate.
It distinguishes the filling-independent bare integer-level phase from the
candidate's carrier-divided half-turn lift: at level one the latter changes by
`2*pi/432` under a change of filling, and exponentiating the WZ action after
dividing by 432 also fails the filling-independence test. Verdict: **no-go for
this observable definition**, not a no-go for a separately derived invariant
observable. Carrier/democracy, nonzero primitive level, and frame ordering
remain unselected; the seed calculation is conditional on its supplied flux and
entropy functional. The gate is included in `run_everything.py`.

`holonomy_distance_observable.py` tests a possible escape: evaluate the
unitary holonomy directly and use its normalized mean absolute eigenphase.
For an assumed rank-432 holonomy with one eigenphase `pi` and the others zero,
this is filling-independent and equals `pi/432`. But the same data give
`pi/sqrt(432)` using the normalized Hilbert--Schmidt phase and `pi` using the
operator norm. The rank, holonomy representation, and choice of observable
therefore remain inputs; this is a candidate, not a derivation. It is also
included in `run_everything.py`.

`holonomy_geodesic_action.py` improves that attempt: instead of fixing a
spectrum, minimize the normalized Hilbert--Schmidt phase length over carrier
holonomies with determinant `-1`. The exact Lean theorem
`wzCarrierMeanSquare_phase_lower_bound` proves the lower bound
`(pi/432)^2`, and `wzCarrierMeanSquare_phase_minimum` proves it is attained by
uniform phases. The Lean theorem `wzCarrier_uniform_beats_sparse_halfTurn`
proves that this squared cost is strictly below the sparse one-mode half-turn
cost, by a factor of 432; the RMS length is lower by `sqrt(432)`. Under
normalized L1, those representatives tie, so the preference depends on the
chosen metric. Lean also proves the minimum for a quadratic cost with
independently chosen positive weights on central and traceless phase directions.
Those are the two independent scales in a bi-invariant Riemannian metric on
`U(N)`; the phase-list theorem says both scales still select uniform
distribution. A sweep of normalized `Lp` costs shows all tested norms with
`p>1` favor it, `p=1` ties, and the non-norm `p=1/2` favors the sparse phase.
Taking the square root gives `pi/432` without dividing a WZ lift. This is a
substantive conditional bridge, not yet a CHO derivation: the
rank-432 carrier, its determinant half-turn sector, and the dynamical choice
of a shortest holonomy action still need independent justification. It is a
different functional from sphere Yang--Mills energy and does not overturn its
result. The carrier bundle
realizing the determinant sector also needs construction; if its determinant
line is the nontrivial Berry line, it inherits the known obstruction to
extension over `OP^2`. For factorized `16 x 27` holonomy, Lean checks that a
determinant sign on the 27-factor cancels and that determinant-one factors
cannot yield the required sector. Connected real-orthogonal representations
containing the identity are determinant one, even after complexification.
For a half-turn on the 16-factor repeated across the 27-factor, Lean proves a
phase-list RMS minimum of `pi/16`, not `pi/432`; the matrix-spectral
interpretation is not formalized. More general complex or non-factorized
connections remain possible. Separately, Lean rules out continuous closed
27th and 432nd roots of the unit-winding Berry transition, with any initial
phase; local roots and other Berry data or carrier constructions are not
excluded. The probe is included in `run_everything.py`.

`candidate_wz_jordan_entropy_action.py` is the first actual action-functional
attempt. It tests

```text
S_seed(rho) = Tr(rho log rho) + Delta_Phi Tr(rho N)
Delta_Phi  = -1/2 log(Phi)
Phi        = pi/432
N          = diag(0,1,2)
```

The Euler-Lagrange equations output the seed ratios
`(1, sqrt(Phi), Phi)`. This is a conditional candidate mechanism, not a final
derivation. Supporting gates now reduce the assumptions:

- `wz_flux_normalization_gate.py`: `Phi = pi/432` follows conditionally from WZ
  half-flux normalized over the Schur carrier `16*27`. The half-flux is a
  filling-dependent real lift, so defining this as an invariant observable
  requires an additional prescription. Dividing the WZ action itself by 432
  before exponentiation instead requires its integer level to be divisible by
  432 for filling independence; Lean checks this conditional obstruction.
- `wz_level_integrality_gate.py`: filling-independence quantizes the WZ
  coefficient to an integer level; the primitive nonzero level gives half-flux
  `pi`, so the continuous coefficient is killed, while level-one primitiveness
  and the carrier still need the full CHO action.
- `uniqueness_gate.py`: finds a unique **dimension split** `(16,27)` within its
  declared module-dimension catalog, not a unique pair of groups or carrier
  geometries. In particular, `Spin(9) × G2` gives a competing 16×27 product:
  the real irreducible G2 module `Sym^2_0(R^7)` has dimension 27 but is not the
  Albert Jordan module. Even the 16-dimensional factor is not unique by
  dimension (`SO(16)` has its real vector representation). WZ integrality
  allows every integer level, including zero; it does not select the primitive
  nonzero `|k|=1`.
- `multi_factor_carrier_gate.py`: enumerates every irreducible-dimension
  decomposition of 432 and finds five, so two factors are not forced by
  irreducibility alone. If `J3(O)` is already specified as an irreducible
  27-dimensional factor, `(16,27)` is the only matching decomposition. The
  reducible `3*3*3` alternative is excluded by Schur flatness, but a distinct
  irreducible `G2` 27 remains dimensionally viable and is not the Albert module.
  The E6/J3(O) carrier identity and WZ level therefore remain open inputs.
  Diagnostic; moves no credit.
- `f4_invariant_action_census.py`: attacks the DYNAMIC side. Builds `Spin(9)`
  explicitly from octonion left-multiplications (Clifford `Cl(9,0)` on `R^16`)
  and counts the free continuous parameters of the most general F4-invariant
  action on `OP^2 = F4/Spin(9)` (kinetic + potential + Wess-Zumino, leading
  order). Exact (modular-certified) linear algebra shows: the invariant metric
  is unique up to one overall scale (the commutant of `so(9)` on the 16 is
  exactly `R.I`); there is no invariant potential (F4 is transitive, so invariant
  functions are constant) so F4 cannot be broken by the action -- only
  spontaneously; and the topological coefficients are integer-quantized (because
  `H*(OP^2)=Z[x]/x^3`, with Euler characteristic `1152/384=3`). Net: ZERO
  continuous internal knobs. So criterion (3) (force `pi/432` without a tunable
  coefficient) is structurally satisfiable, and the F4-breaking of criterion (2)
  must be spontaneous. Seed spectrum (4) and measure (5) stay open. Diagnostic;
  moves no credit.
- `peirce_gap_derivation.py`: rank-3 primitive Peirce grading gives `N=(0,1,2)`,
  and endpoint flux gives `Delta_Phi=-1/2 log(Phi)`.
- `peirce_grade_reflection_gate.py`: closes the gap `peirce_gap_derivation.py`
  left open -- *why* the consecutive grade `(0,1,2)` rather than another
  primitive triple like `(0,1,3)`. Builds the actual Albert algebra `J3(O)`
  exactly (Fractions), verifies the Peirce decomposition (diagonal idempotents at
  integer levels `0,1,2`, octonionic Peirce spaces `J_ij` at the HALF levels
  `1/2,1,3/2`), and shows the boundary reversal (swap the ordered endpoints
  `E11<->E33`, fix `E22`) is a Jordan automorphism with `L_N + L_(sigma N) = 2 Id`
  -- an identity that holds iff the grades are equally spaced. So `(0,1,2)` is the
  UNIQUE reversal-covariant primitive grading: the grade vector is forced, not
  chosen. The exact Gibbs minimiser then gives the falsifiable, Phi-INDEPENDENT
  seed law `rho_1^2 = rho_0 rho_2` (it survives even if `pi/432` is wrong);
  specialising `exp(-Delta)=sqrt(Phi)` reproduces `(1,sqrt(Phi),Phi)`. Diagnostic;
  moves no credit. `Phi` itself stays open.
- `seed_spectrum_reduction_gate.py`: consolidates criterion (4). Realises the
  full frame-permutation group `S3` as Jordan automorphisms of `J3(O)` (not just
  the single endpoint swap) and computes, exactly, the stabiliser of each grade
  vector: equally spaced `(0,1,2)` keeps the `Z2` endpoint reflection, unequal
  `(0,1,3)` keeps nothing, constant keeps all of `S3`. So equal spacing is the
  UNIQUE rank-3 grade compatible with a residual reflection, and full `S3` would
  force a constant grade (no hierarchy). It then proves Gibbs UNIQUENESS exactly
  on a rational instance (`S(p)-S(q)=D(q||p)>=0`, not just a sampled minimum). Net
  reduction: given carrier `J3(O)` + reflection + max-entropy, the seed law is
  fixed up to the SINGLE number `Phi=rho_2/rho_0`, so criterion (4) reduces to
  criterion (3) plus two structural postulates -- the seed spectrum has zero
  independent continuous knobs beyond the one flux. Diagnostic; moves no credit.
- `entropy_principle_derivation.py`: relative entropy is the canonical Gibbs
  free-energy form once the seed problem is posed as a large-deviation problem.
- `frame_lift_f4_breaking.py`: the fixed-frame candidate passes the finite S3
  frame-selection shadow, but the full F4 lift is still open.
- `f4_breaking_vacuum_gate.py`: does that full F4 lift. It builds the real
  52-dimensional Lie algebra `f4 = Der(J3(O))` as the span of the inner
  derivations `[L_a,L_b]`, picks the order parameter `<X>=E11` (a primitive
  idempotent), and computes -- exactly, over the rationals -- the unbroken
  subalgebra `{D: D(E11)=0}` to be 36-dimensional (`= so(9)`) and the Goldstone
  image `D -> D(E11)` to be exactly the 16-dimensional Peirce-1/2 spinor space
  (`= dim F4/Spin(9) = OP^2`), with `52 = 36 + 16`. A concrete invariant
  potential `V(X)=Tr((XoX-X)^2)` vanishes precisely on the rank-one idempotents
  (`OP^2`) and is positive off them, so the vacuum is dynamically selected and is
  flat along exactly those 16 Goldstone directions. This computes 16 Goldstone
  directions and the 27-dimensional ambient Albert algebra; their dimensions
  multiply to 432, but the gate does not derive an external tensor product or a
  physical `1/432` measure. So criterion (2)'s spontaneous F4 -> Spin(9) is
  exhibited on the real f4, not just the S3 shadow; the physical carrier and
  normalization remain open.
- `berry_halfturn_pi_gate.py`: derives the geometric half-turn `pi`, exactly. On
  the `OP^2` vacuum manifold the minimal transition two-sphere is the `CP^1` of
  rank-one idempotents; five of its points (`|0>,|+>,|+i>,|->,|-i>`) have
  Gaussian-rational projectors, verified here to be genuine primitive idempotents
  of `J3(O)` with the exact transition metric `Tr(P o Q)=|<v|w>|^2`. The
  geometric (Pancharatnam) phase of a closed geodesic polygon is then the exact
  argument of a Gaussian-rational Bargmann product -- no floats anywhere. The
  octant triangle gives `<0|+><+|+i><+i|0> = 1+i` (argument exactly `pi/4`, half
  the `pi/2` octant solid angle), and the equatorial great circle gives
  `(1+i)^4 = -4` (argument exactly `pi`, holonomy `exp(i pi) = -1`, the SU(2)
  sign flip), so the minimal half-turn flux is exactly `pi` and this Berry bundle
  has first Chern number `c1 = 1`. This hardens the prior float computations
  (`berry_pi_intrinsic_op2.py`, `wz_chain_origin_gate.py`) to exactness on the
  chosen slice. Together with `16 x 27 = 432` this gives candidate arithmetic
  `pi/432`, but not the physical product carrier, measure normalization, or
  action-level WZ integer level.
- `flux_normalization_uniqueness_gate.py`: sharpens exactly that open
  normalisation -- the *division* itself. The earlier
  `wz_flux_normalization_gate.py` declared a single "Schur weight 1/432" for
  both factors; this gate proves what is actually forced, and the answer splits.
  (i) Unique-trace theorem: on `M_n` the commutators span the codimension-one
  traceless subspace (verified `n = 2..6`), so the only normalised tracial
  functional is `Tr/n`; on the carrier algebra `M_432` that is `Tr/432`, the
  maximally-mixed equal-weight state. (ii) `Delta_9` (the 16-dim Peirce-1/2
  spinor) is irreducible under `Spin(9)` -- its commutant is exactly
  1-dimensional -- so the `1/16` is genuinely Schur-forced. (iii) But `J3(O)` is
  REDUCIBLE under `Spin(9)`: its commutant has dimension exactly `6 = 2^2+1^2+1^2`
  with exactly two invariant vectors (`E11` and `E22+E33`), i.e.
  `27 = 1 + 1 + 9 + 16`, so the `1/27` is NOT forced by invariance -- the
  Spin(9)-invariant normalisations form a 5-parameter family and the democratic
  `Tr/27` is singled out only as the unique tracial one. Thus the trace
  normalization has no free continuous parameter once democracy is adopted for
  this selected carrier; CHO selection of the carrier and that principle remain
  open.
- `free_energy_unification_gate.py`: shows the residual that the previous two
  gates left -- the flux gate's *democracy* and the seed gate's *Gibbs cascade* --
  is a SINGLE principle. Both are members of one free-energy functional
  `F_beta(rho) = Tr(rho log rho) + beta Tr(rho N)` minimised over states: the
  `beta = 0` member is the uniform/democratic weight `1/n` (the flux gate's
  `1/27`), and the `beta = Delta_Phi = -1/2 log Phi` member with the genuine
  `J3(O)` grade `N = (0,1,2)` is the seed cascade `(1, sqrt Phi, Phi)` -- verified
  exactly at the rational instance `Phi = 1/4 -> (4/7, 2/7, 1/7)`, with the Gibbs
  state pinned as the unique minimiser by the exact identity
  `F_beta(rho) - F_beta(rho*) = D(rho || rho*) >= 0`. The democratic member is
  singled out intrinsically as the unique central state (`[rho, x] = 0`), i.e. the
  one with trivial modular flow, while the cascade is the genuine KMS state of the
  grade flow. So the two open "why this normalisation / why this spectrum"
  postulates collapse to one max-entropy/KMS principle. (It deliberately does NOT
  fold in the flux gate's `1/16`, which is Schur/irreducibility -- a separate
  symmetry input.) What stays open is that CHO dynamics must SELECT that one
  principle (criterion (1)).
- `spectral_action_selection_gate.py`: names that one principle and shows it is
  the SPECTRAL ACTION PRINCIPLE (the action depends only on the spectrum of a
  self-adjoint carrier operator and is extensive over orthogonal sectors). (i) A
  unitarily-invariant linear functional on `M_n` is exactly `Tr` -- the invariant
  functional space is 1-dimensional, verified `n = 2..6` by exact rational
  nullspace -- so a spectral action term IS the trace. (ii) Extensivity fixes one
  weight per mode: a rank-one projector (a single mode) has spectrum `{1,0,...}`
  wherever it sits, so a spectral functional must give it the same value, forcing
  the democratic `1/27`; the flux gate's non-democratic Spin(9)-invariant weights
  are sector-dependent and fail this rank-one test. (iii) The heat kernel
  `Z(t) = Tr exp(-tD)` is the Gibbs family of free_energy_unification: `t -> 0`
  gives the uniform/democratic weight, `t = Delta_Phi` with `D = (0,1,2)` gives the
  exact cascade `(4/7, 2/7, 1/7)`. (iv) It respects the finite-spectral-action
  kill: `Tr(D^k)` is integer for `k = 1..6`, so no finite spectral moment can be
  the transcendental `pi`; the spectral action supplies the rational MEASURE
  (`1/432`, the inverse leading heat-kernel coefficient `Z(0) = dim = 432`) and the
  rational STATE (the cascade), while `pi` stays the WZ/Berry period. So the
  residual postulate of criteria (3)/(4) reduces to one named, independently
  motivated principle; what stays open is whether the CHO action actually IS such a
  spectral action (criterion (1)).
- `product_triple_realisation_gate.py`: sharpens the SHAPE that spectral action
  must have, with an exact no-go. A finite-dimensional spectral triple has spectral
  dimension 0, so all of its spectral invariants -- the moments `Tr(D^k)`, the eta
  invariant / spectral asymmetry `eta(D) = sum sign(lambda_i)`, the zeta-determinant
  `prod lambda` -- are algebraic in the eigenvalues, hence rational for the
  integer-spectrum carrier (verified exactly). But `pi` is transcendental
  (Lindemann), so `pi` is NOT a finite spectral invariant of the carrier; the
  `1/432`, by contrast, IS the leading local heat coefficient `a_0 = Tr(1) = dim`.
  The resolution is a PRODUCT spectral triple `(finite carrier, dim 432, data
  rational) (x) (continuous CP^1 monopole, index c1 = 1, period pi)`: the finite
  factor supplies the dimension `432`, the continuous factor supplies the
  topological period `pi = (1/2)(2 pi c1)` via Chern-Weil (an integral over the
  continuum, NOT a local heat coefficient), and the product spectral action gives
  `Phi = period/dim = pi/432`. The `c1 = 1` is cross-checked here by importing
  `berry_halfturn_pi_gate`'s exact Bargmann machinery (the equatorial loop
  `(1+i)^4 = -4`, argument exactly `pi`). One Dirac operator, two channels: local
  heat (`-> 432`) and topological index (`-> pi`). This explains WHY the project
  always splits `pi` (a period) from `432` (a dimension) -- different spectral
  dimensions of one triple. OPEN: that CHO dynamics produces exactly this product
  triple (the genuine realisation theorem).
- `order_one_obstruction_gate.py`: stress-tests the FINITE factor against the
  defining axiom of a spectral triple -- the order-one (first-order) condition
  `[[D, a], b^circ] = 0` -- and finds exactly where it bites. A spectral triple
  needs an associative algebra, but `J3(O)` is non-associative (the associator
  `(E11,E11,e3) = (1/4) e3 != 0`, so `a -> L_a` is not a homomorphism:
  `L_E11 != L_E11^2`), so it is represented by left multiplications `L_a` on
  `H = J`. For the naive finite Dirac `D = L_N` (`N = diag(0,1,2)` the grade) the
  order-one defect has the closed form `[[L_N, L_a], L_b] = L_{[L_N, L_a](b)}`
  (because `[L_a, L_b]` is always a derivation in `f4 = Der(J)` and
  `[delta, L_b] = L_{delta(b)}`; verified exactly). That defect is NON-zero on all
  24 octonionic off-diagonal directions (order-one fails for the naive triple) but
  VANISHES for every element of the associative diagonal frame
  `Delta = <E11,E22,E33>` (the frame multiplication operators commute). So
  order-one holds on the 3-dimensional associative algebra of the generation grades
  and fails exactly on the 24-dim octonionic Peirce-1/2 space where `OP^2` lives:
  `27 = 3 + 24`. The obstruction to a purely finite triple is precisely
  `f4 = Der(J3(O)) != 0`, and the order-one axiom INDEPENDENTLY re-derives the
  finite-`(x)`-continuous split that `product_triple` inferred from `pi`'s
  transcendence. OPEN: the full real/chiral finite Dirac with a real structure
  realising the opposite algebra (how genuine NCG triples satisfy order-one).
- `central_simplicity_gate.py`: settles whether the chiral doubling that fix needs
  is OPTIONAL or FORCED -- and it is forced. A real structure needs a nontrivial
  opposite (right) action commuting with the left action, i.e. an element of the
  COMMUTANT of the multiplication algebra `M = alg{L_a}`. That commutant is
  computed exactly (rational nullspace of `[T, L_a] = 0`) to be 1-dimensional --
  only the scalars -- so `J3(O)` is CENTRAL SIMPLE. Since the `L_a` are
  self-adjoint for the (positive-definite) trace form, `M` is a *-algebra, so by
  the double-commutant theorem `M = M'' = End(J) = M_27(R)` (dim `729 = 27^2`).
  Hence `H = J` carries no nontrivial opposite algebra: a single-copy real spectral
  triple is impossible and the doubling `H = J (+) J` is FORCED, with the finite
  Dirac necessarily OFF-DIAGONAL `D = [[0,T*],[T,0]]` (the Standard-Model
  finite-triple shape) -- which is exactly why the naive diagonal `D = L_N` of the
  order-one gate had to fail. Three independent lines (pi's transcendence,
  order-one defect = f4, central simplicity) now force the same doubled
  finite-`(x)`-continuous structure. OPEN: the explicit off-diagonal `T` and the
  proof the doubled triple satisfies order-one -- the genuine criterion (1)
  realisation theorem (this gate proves the doubling necessary, it does not build
  the operator).

The remaining theorem is to derive all of these gates from one CHO/Jordan/WZ
action rather than postulating them separately.

`unified_boundary_wz_jordan_action.py` is the current unified candidate. It uses
an ordered orthogonal primitive boundary pair `(P0,P2)` in `OP^2`, completes it
to the Jordan frame `P1=I-P0-P2`, normalizes the minimal WZ half-flux over the
`16*27` carrier, and runs the Gibbs/Peirce seed action on that moving frame. It
checks covariance under random `F4` automorphisms using the existing core F4
machinery. This is the best sandbox answer so far, but it still has to be
derived from full CHO dynamics before touching core claims.

`boundary_variation_gate.py` is the next hinge. It varies the boundary endpoints
on `OP2 x OP2` with the overlap functional `B(P,Q)=Tr(P o Q)`. Sampled gradient
descents approach `B=0`; they do not prove global convergence. Lean now proves
that zero is a global minimum, that it implies Jordan orthogonality, and that
trace-one idempotents at zero overlap complete to a primitive Jordan frame.
It also proves that the global maximum is one and occurs exactly for equal
idempotents.
The overlap term is symmetric, so the WZ orientation/order remains open.

`boundary_metric_origin_gate.py` narrows why the overlap term is the natural
boundary cost. For primitive idempotents, `Tr(P o Q)` is the rank-one transition
probability; on the boundary `CP1` it is `cos^2(theta/2)`, so minimizing it
maximizes Fubini-Study endpoint distance. It is preserved by `F4`, so it is the
canonical two-point contrast. Lean proves its full `[0,1]` range for trace-one
idempotents, with zero exactly at orthogonal pairs and one exactly at equal
idempotents; it also proves the exact `cos²(theta/2)` formula on the transition
CP1. What remains open is the dynamical choice of the linear monotone/coefficient
and its coupling to the WZ term.

`oriented_wz_boundary_gate.py` addresses that orientation gap. At the geodesic
half-turn `exp(i*pi)=exp(-i*pi)=-1`. The signs of the real action lifts differ,
but so do two fillings of the same loop by `2*pi`; the sign alone is not a
filling-independent orientation. The code assigns grades `(0,1,2)` and
`(2,1,0)` to opposite orderings rather than deriving them. The ordering mechanism
and the boundary term's origin in CHO dynamics remain open.

`wz_chain_origin_gate.py` connects curvature and integrality. On the transition
`CP1`, the primitive Berry/WZ curvature is half the solid-angle form, so its
full-sphere action is `2*pi` and its first Chern number is `1`. Thus level one is
the primitive nontrivial integral WZ chain rather than a continuous coefficient;
level zero is trivial and higher levels are multiples. The remaining open step is
deriving that CHO dynamics includes this WZ chain in the boundary action.

`action_origin_unification_gate.py` assembles the current gates into one
effective boundary action and audits their origin. It confirms that the overlap
boundary variation, oriented WZ term, integer WZ level, Schur carrier density,
Peirce grading, and Gibbs seed law are mutually compatible. It also refuses the
overclaim: the metric gate makes the overlap cost canonical but not dynamical;
the WZ-chain gate makes the oriented level-one sector canonical on the transition
`CP1` but not yet dynamical; the `Delta_9 x J3(O)` carrier and entropy principle
are still imported effective ingredients until derived from CHO dynamics.
