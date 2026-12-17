# pi/432 Option Map

This is the working map after the probation closeout. It separates what has been
tried from what remains plausible. The goal is to avoid repeating dead routes
while keeping enough lateral freedom to find the actual action.

The Berry half-turn discussed below is a result on a chosen complex `CP1`
slice, not a global `OP2` Berry term. The slice contracts inside `OP2`, so its
`c1 = ±1` Berry line bundle cannot extend to a line bundle on `OP2`. Lean
checks the contraction; the Chern-class implication is not formalized. WZ
level, product carrier, measure normalization and their physical selection
remain open even where older probe summaries describe conditional candidates.

## Already Tried And Ruled Out As Direct Solutions

1. Finite spectral-action heat-kernel coefficient `a4/a2`.
   - Ruled out because the finite moments are exact rationals and cannot equal
     transcendental `pi/432`.

2. KO/topological theta term in the current finite-triple channels.
   - Ruled out because the natural theta data collapse to zero.

3. Any `F4`-invariant potential on `OP2`.
   - Ruled out because `F4` preserves the `J3(O)` spectrum, so all such potentials
     are flat on the rank-one vacuum manifold.

4. Direct cubic norm `N3` on `OP2`.
   - Ruled out because `N3 = 0` on rank-one idempotents.

5. One more Schur / normalized-trace / invariant-average witness.
   - Ruled out as a solution. These explain the `1/(16 x 27)` factor, but do not
     derive the dynamical selection.

6. Single electroweak RG matching scale.
   - Ruled out as a route to the constants: the relevant boundaries require
     incompatible scales.

7. Generic outside big-bet routes.
   - Causal-set counting, entropic gravity, growth dynamics, flavour statistics,
     positive geometry, and adelic patterning supplied form but not CHO content.

## Second-Wave Probes

These are no longer just parked; each has a cheap executable gate in this sandbox.
They remain lower priority than the top three unless they produce an actual action
principle.

- exceptional Chern-Simons / higher gauge theory: `exceptional_cs_higher_gauge.py`;
- Freudenthal cubic universal unfolding: `freudenthal_unfolding.py`;
- exceptional harmonic analysis on `F4/Spin(9)` or `E6` spaces: `exceptional_harmonic_analysis.py`;
- adelic variational principle: `adelic_variational.py`;
- motivic / period geometry: `motivic_period_geometry.py`;
- topological string or enumerative exceptional geometry: `topological_string_geometry.py`;
- exceptional matrix model: `exceptional_matrix_model.py`;
- categorical state-sum / TQFT construction: `categorical_state_sum.py`;
- accept the result as geometric numerology and stop the physics claim.

Current sweep result: no route is solved. The routes that survive all cheap gates
still require an explicit action, descent class, motive, category, matrix saddle,
or unfolding theorem. The top three remain the most concentrated attacks.

## Active Top Three

### 1. Moment-Map / Symplectic Reduction

Best hope: derive the `16 x 27` carrier as quantized orbit data and the bare `pi`
as minimal transition flux, while the same moment map supplies an `F4`-breaking
Hamiltonian whose eigenvalues are not hand-inserted.

The direct `OP^2` Hamiltonian route is now ruled out: `OP^2 = F4/Spin(9)` has
no `Spin(9)`-fixed covector in `f4*`, so an equivariant moment map would be zero.
The surviving question is whether a larger symplectic carrier/reduction derives
the product orbit and its level, rather than choosing them.

Entry probes: `moment_map_orbit_quantization.py` and
`moment_map_op2_obstruction.py`.

### 2. WZ / Anomaly / Inflow

Best hope: derive the action coefficient as a level-one Wess-Zumino or anomaly
inflow term normalized over the `16 x 27` carrier, with the half-turn Berry phase
giving the `pi` numerator.

Entry probe: `anomaly_wz_inflow.py`.

### 3. Jordan / Nonassociative Spectral Action

Best hope: replace the killed associative finite spectral-action coefficient with
a genuinely Jordan/nonassociative action that includes topological flux and cubic
or Peirce dynamics, so the spurion spectrum is generated rather than inserted.

Entry probe: `jordan_nonassoc_spectral_action.py`.

Concrete candidate: `candidate_wz_jordan_entropy_action.py`.
Flux gate: `wz_flux_normalization_gate.py`.
Level/integrality gate: `wz_level_integrality_gate.py`.
Gap derivation gate: `peirce_gap_derivation.py`.
Entropy gate: `entropy_principle_derivation.py`.
Frame lift gate: `frame_lift_f4_breaking.py`.
Unified action candidate: `unified_boundary_wz_jordan_action.py`.
Boundary variation gate: `boundary_variation_gate.py`.
Boundary metric-origin gate: `boundary_metric_origin_gate.py`.
Oriented WZ boundary gate: `oriented_wz_boundary_gate.py`.
WZ chain-origin gate: `wz_chain_origin_gate.py`.
Action-origin unification gate: `action_origin_unification_gate.py`.

This candidate action uses `Phi = pi/432` as a WZ/Schur flux and tests a
Jordan-frame entropy functional

```text
S_seed(rho) = Tr(rho log rho) + Delta_Phi Tr(rho N),
Delta_Phi = -1/2 log(Phi), N = diag(0,1,2).
```

Its Euler-Lagrange equations output the unnormalized seed spectrum
`(1, sqrt(Phi), Phi)`. The Peirce gap probe conditionally derives
`N=(0,1,2)` and `Delta_Phi=-1/2 log(Phi)` from rank-3 primitive grading plus
endpoint flux. The entropy gate derives the Gibbs form from a large-deviation
principle, and the frame-lift gate checks the finite S3 shadow of F4 breaking. It
is therefore the strongest concrete candidate so far, but it remains conditional
until one CHO/WZ/Jordan action derives the flux normalization, entropy principle,
and full F4 frame lift together.

`wz_level_integrality_gate.py` sharpens the flux side: for `S_WZ=(k/2)Omega`,
changing the disk filling by a full sphere shifts the action by `2*pi*k`, so
single-valuedness forces integer `k`. The primitive nonzero level gives the
half-turn `pi`, and Schur normalization gives `pi/432`. This kills the continuous
coefficient but does not derive the oriented WZ term, the carrier, or the choice
of primitive level from CHO dynamics.

`uniqueness_gate.py` finds a unique **dimension split** in its declared catalog:
`16*27`. It does not choose the acting groups or carrier geometry. In particular,
`G2` has a distinct real irreducible 27, `Sym^2_0(R^7)`, with the same Schur
factor as the E6 27, though it is not the Albert Jordan module. `SO(16)` also
has a real irreducible 16-dimensional vector representation. Thus
`Spin(9) × G2` is an explicit competing product representation with the same
dimension and Schur weight, but not the same Jordan geometry. F4's action on
`J3(O)` instead splits `1 + 26`, so it does not give a flat `1/27` average.
Likewise, WZ filling-independence allows every integer level including zero;
`|k|=1` is the primitive nonzero choice, not a result of integrality.

`multi_factor_carrier_gate.py` finds five factorizations into catalogued
irreducible dimensions, so two factors are not forced by irreducibility alone.
Once the E6/J3(O) 27-dimensional factor is assumed, `(16,27)` is the only
dimension decomposition containing it. These are conditional arithmetic
constraints, not a derivation of the carrier, group, or level. The exact negative
is that dimension and Schur data alone cannot distinguish the G2 27 from the
Jordan 27 or select a nonzero primitive WZ level. A CHO-derived Jordan carrier
and action-level selection would be needed to separate these alternatives.

`unified_boundary_wz_jordan_action.py` now provides that single effective action
candidate at the sandbox level. It is F4-covariant because the ordered boundary
pair and its completed Jordan frame are transported by `F4`; it breaks `F4` only
through boundary data. It still remains below theorem status because the boundary
free-energy action itself has not been derived from full CHO dynamics.

`boundary_variation_gate.py` attacks the first missing input. On `OP2 x OP2`, the
endpoint-overlap functional `B(P,Q)=Tr(P o Q)` descends toward zero in sampled
trials; this is not a proof of global flow convergence. Lean proves that zero is
a global minimum and is equivalent to Jordan orthogonality for idempotents, and
that trace-one endpoints at zero complete to a primitive Jordan frame. It does
not derive the ordering: `B(P,Q)=B(Q,P)`, so the boundary-data gap remains open.

`boundary_metric_origin_gate.py` narrows the origin of that overlap term. It
checks that `Tr(P o Q)` is the rank-one transition probability, equals
`cos^2(theta/2)` on the boundary `CP1`, and is preserved by `F4`; therefore it is
the canonical invariant two-point contrast on `OP2`. Lean now checks its exact
transition-projector formula and endpoint range in the Albert model. This still
does not derive the boundary action coefficient or explain why CHO dynamics
chooses the linear monotone, but it removes the sense that the overlap cost is
an arbitrary scalar.

`oriented_wz_boundary_gate.py` narrows that gap. It distinguishes the oriented WZ
action `+pi(1-cos theta)` from the reversed action `-pi(1-cos theta)`. At the
great-circle half-turn the unit holonomies coincide because `exp(i*pi)=exp(-i*pi)`,
and the two real action values differ by the allowed `2*pi` filling shift.
Their signs alone do not supply a filling-independent ordering. The code assigns
grades to the already ordered frame; deriving this ordering and the boundary
term from the CHO action remain open.

`wz_chain_origin_gate.py` narrows the WZ origin. The primitive Berry/WZ curvature
on the transition `CP1` has full-sphere action `2*pi`, hence first Chern number
`1`; level one is the primitive nontrivial integral WZ chain, level zero is
trivial, and higher levels are multiples. This connects curvature and
integrality, but ordering remains open and the microscopic CHO action still
has to supply this boundary chain.

`action_origin_unification_gate.py` is the current anti-treadmill check. It
assembles the overlap boundary term, oriented WZ term, integer level, Schur
carrier, Peirce grades, and entropy variation into one effective boundary action
and verifies that the outputs cohere. It also machine-checks the honest negative:
the metric origin of the overlap and the primitive WZ chain are narrowed, but the
full CHO-derived action is still open.

`f4_invariant_action_census.py` attacks the dynamic side head-on by counting the
free continuous parameters of the most general F4-invariant action on
`OP^2 = F4/Spin(9)`. It builds `Spin(9)` explicitly from octonion
left-multiplications (Clifford `Cl(9,0)` on `R^16`) and certifies each invariant
dimension by an exact modular rank. Results: (kinetic) the commutant of `so(9)`
on the 16 is exactly `R.I`, so the invariant metric is unique up to a single
overall scale and there is no invariant 2-form (matching `b_2=0`); (potential)
the 16 has no invariant vector and `dim F4 - dim Spin(9) = 16 = dim OP^2`, so F4
is transitive and every invariant function is constant -- hence no F4-invariant
potential can break F4; (topological) `H*(OP^2;Z)=Z[x]/(x^3)` with Euler
characteristic `|W(F4)|/|W(Spin(9))| = 1152/384 = 3`, so the WZ/theta couplings
in degrees 8 and 16 are integer levels, not continuous coefficients. Net census:
ZERO continuous internal (vacuum-distinguishing) knobs. This bears directly on
the graduation rule below: criterion (3) is structurally satisfiable because the
WZ coefficient cannot be a free continuous knob in this arena, and the F4-breaking
of criterion (2) is necessarily spontaneous (configuration/boundary-selected),
not explicit -- consistent with `boundary_variation_gate.py` and
`frame_lift_f4_breaking.py`. It does NOT derive `pi/432`, achieve the breaking,
or address the seed spectrum (4) or the measure (5); those stay open. Diagnostic
only; moves no Bayes credit. KILL: had the most general invariant action carried
any free continuous internal coefficient (non-unique metric, non-constant
invariant potential, or a continuous topological coupling), `pi/432` could be
dialed and never forced here, killing the route; the census finds none.

`peirce_grade_reflection_gate.py` sharpens the seed-spectrum side, criterion (4).
`peirce_gap_derivation.py` showed rank-3 forces three levels and called `(0,1,2)`
"canonical", but left the non-consecutive primitive gradings (e.g. `(0,1,3)`)
un-excluded and checked the Gibbs law only numerically. This gate builds the
actual Albert algebra `J3(O)` exactly (Fractions) and supplies the missing step:
the boundary reversal that swaps the two ordered WZ endpoints (`E11<->E33`, fixing
the midpoint `E22`) is a genuine Jordan automorphism, and the grade operator obeys
`L_N + L_(sigma N) = 2*Id` -- an identity equivalent to equal grade spacing
`d_0 + d_2 = 2 d_1`. Among primitive rank-3 gradings only `(0,1,2)` is
reversal-covariant, so the grade vector is FORCED, not chosen. (En route it also
shows the octonionic Peirce spaces `J_ij` sit at the half levels `1/2,1,3/2`, the
WZ half-flux appearing intrinsically.) The exact Gibbs minimiser then yields the
geometric-mean seed law `rho_1^2 = rho_0 rho_2`, which is INDEPENDENT of the value
of `Phi` and hence falsifiable on its own; specialising `exp(-Delta)=sqrt(Phi)`
reproduces `(1,sqrt(Phi),Phi)`. It does NOT derive `pi/432` or the locking
`exp(-Delta)=sqrt(Phi)`; those stay open. So criterion (4)'s grade structure is
now derived from the Jordan/Peirce geometry, leaving the flux value and the
entropy principle as the remaining open inputs. Diagnostic only; moves no Bayes
credit.

`seed_spectrum_reduction_gate.py` consolidates that into a reduction theorem. It
realises the full frame-permutation group `S3` as Jordan automorphisms (not just
the one endpoint swap) and computes the exact stabiliser of each grade vector
under the affine grade gauge: equally spaced `(0,1,2)` is fixed by the `Z2`
endpoint reflection, unequal `(0,1,3)` is fixed by nothing, and a constant grade
is fixed by all of `S3`. So requiring the full `S3` would erase the hierarchy
(constant grade), while the endpoint reflection is the unique maximal frame
symmetry that leaves a non-trivial rank-3 hierarchy -- and it selects equal
spacing. It also upgrades the entropy step from a sampled minimum to an exact
uniqueness proof (`S(p)-S(q)=D(q||p)>=0` on a rational Gibbs instance). The net:
given the carrier `J3(O)` (three levels), the residual endpoint reflection (equal
spacing, middle = geometric mean) and the maximum-entropy principle (exponential
weights), the entire seed law `(1,sqrt(Phi),Phi)` is forced up to the SINGLE
number `Phi=rho_2/rho_0`. Criterion (4) therefore reduces to criterion (3) (the
endpoint flux equals `pi/432`) plus two structural postulates; the seed spectrum
carries zero independent continuous parameters beyond that one flux. Still open:
`Phi=pi/432` itself, and that the reflection symmetry and entropy principle are
selected by CHO dynamics rather than postulated. Diagnostic only; moves no Bayes
credit.

`f4_breaking_vacuum_gate.py` attacks criterion (2) head-on. The census proved any
F4-breaking must be spontaneous, and `frame_lift_f4_breaking.py` only tested the
finite `S3` shadow; this gate does the real F4 computation. It builds the actual
52-dimensional `f4 = Der(J3(O))` as the exact rational span of the inner
derivations `[L_a,L_b]`, takes the order parameter to be a primitive idempotent
`<X>=E11`, and computes the unbroken subalgebra `{D in f4 : D(E11)=0}` to be
exactly 36-dimensional (`= dim Spin(9)`, a subalgebra preserving the 16-dim
Peirce-1/2 spinor space) and the broken/Goldstone image `D -> D(E11)` to be
exactly the 16-dimensional Peirce-1/2 spinor (`= dim F4/Spin(9) = dim OP^2`), with
`52 = 36 + 16`. The concrete F4-invariant potential `V(X)=Tr((XoX-X)^2)` vanishes
exactly on the rank-one idempotents (the `OP^2` vacuum manifold) and is strictly
positive off them (`1/8` on a rank-two point, `4/27` on the maximally mixed
state), so the vacuum is selected by an invariant potential and is flat along
precisely the 16 Goldstone directions. The 16 Goldstone and 27 Albert dimensions
multiply to 432, but this does not derive an external tensor-product carrier or
its `1/432` measure. This lifts criterion (2) from "spontaneous in principle /
S3 shadow" to an explicit F4 -> Spin(9) vacuum on the real Lie algebra; the
physical carrier and its normalization remain open. Diagnostic only; moves no
Bayes credit. KILL: had the stabiliser not been
36-dimensional, or the Goldstone image not been exactly the 16-dim spinor, or the
invariant potential not vanished precisely on the rank-one idempotents, the
spontaneous F4 -> Spin(9) breaking with one generation of Goldstones would be
false and this route would die.

`berry_halfturn_pi_gate.py` derives the geometric `pi` half-turn, exactly and
without floating point. On the `OP^2` vacuum manifold the
minimal transition two-sphere is the `CP^1` of rank-one idempotents built from a
complex 2-plane. Five of its points (`|0>,|+>,|+i>,|->,|-i>`) have
Gaussian-rational projectors, verified here to be genuine primitive idempotents of
`J3(O)` (`P o P = P`, `Tr P = 1`) carrying the exact transition metric
`Tr(P o Q) = |<v|w>|^2` (so `|+>,|->` are antipodal orthogonal generations). The
geometric Pancharatnam phase of a closed geodesic polygon is then the exact
argument of a Gaussian-rational Bargmann product. The octant geodesic triangle
gives `<0|+><+|+i><+i|0> = 1+i`, argument exactly `pi/4` = half the `pi/2` octant
solid angle (so the half-solid-angle law is an output, not an assumption); the
equatorial great circle gives `(1+i)^4 = -4`, argument exactly `pi` with loop
holonomy `exp(i pi) = -1` (the SU(2) double-cover sign flip), so the geometric
half-turn flux is exactly `pi` and the chosen Berry line bundle has first Chern
number `c1 = 1`. This hardens the prior float computations
(`compute/berry_pi_intrinsic_op2.py`, `wz_chain_origin_gate.py`, which assume the
`pi(1-cos theta)` law and check it numerically) into an exact statement on the
carrier's own idempotents. The half-turn `pi` is a geometric result and
`16 x 27 = 432` is candidate dimension arithmetic; it does not follow that the
physical coefficient is their quotient. The product-carrier identification,
flux-over-carrier normalisation, and physical WZ integer level remain open.
Diagnostic only; moves no Bayes credit. KILL: had the
octant Bargmann invariant not had argument `pi/4`, or the equatorial 4-gon not
been a negative real (argument `pi`), or the half-solid-angle identity failed at
these exact points, the "numerator = geometric half-turn" identification would be
false and the geometric-half-turn result would fail. The Chern number alone
does not select the integer WZ level in the physical action.

`flux_normalization_uniqueness_gate.py` studies trace normalization conditional
on the selected `Delta_9 x J3(O)` carrier. The unique-trace theorem -- the
commutators in `M_n` span the codimension-one traceless subspace, verified
`n = 2..6` -- makes `Tr/n` the unique normalised tracial functional, so on the
assumed carrier algebra `M_432` the democratic weight `1/432` is forced by
traciality. It does not derive that carrier from CHO dynamics or rule out
dimension-matched alternatives such as `Spin(9) x G2`.
Symmetry alone gives strictly less: `Delta_9` is irreducible under `Spin(9)` (commutant
exactly 1), so the `1/16` IS Schur-forced; but `J3(O)` is reducible (commutant
exactly `6 = 2^2 + 1^2 + 1^2`, two invariant vectors `E11` and `E22+E33`, i.e.
`27 = 1 + 1 + 9 + 16`), so the `1/27` is NOT -- the Spin(9)-invariant
normalisations form a 5-parameter family and the democratic `Tr/27` is singled
out only as the unique tracial one. Thus the trace weight has no remaining
continuous parameter if democracy (= traciality = maximal entropy = the uniform
carrier state) is adopted for this carrier. The physical carrier and selection
of that principle by CHO dynamics remain open. Diagnostic only; moves no Bayes
credit. KILL: had `Delta_9`'s commutant not been 1, or `J3(O)`'s commutant
been 1, the clean "16 = Schur, 27 = democracy" split would be false.

`free_energy_unification_gate.py` collapses the two open "principle" postulates
those gates left -- the flux gate's *democracy* (why the uniform/tracial weight?)
and the seed gate's *Gibbs cascade* (why the max-entropy spectrum?) -- into ONE.
Both are members of a single free-energy functional
`F_beta(rho) = Tr(rho log rho) + beta Tr(rho N)` minimised over states, where `N`
is the genuine `J3(O)` Peirce-grade element (imported from the sibling, diagonal
`(0,1,2)`). The `beta = 0` (infinite-temperature, no grade constraint) member is
the uniform state = the democratic / tracial weight `1/n` of the flux gate; the
`beta = Delta_Phi = -1/2 log Phi` member is the seed cascade `(1, sqrt Phi, Phi)`,
verified exactly at the rational instance `Phi = 1/4 -> (4/7, 2/7, 1/7)` with
exact stationarity `rho_i (sqrt Phi)^{-grade_i} = const`. The Gibbs state is the
UNIQUE minimiser by the exact Gibbs' inequality
`F_beta(rho) - F_beta(rho*) = D(rho || rho*) >= 0` (checked on rational
competitors). The democratic member is moreover singled out intrinsically as the
unique central state (`[rho, x] = 0` for all `x`, verified exactly against the
off-diagonal generators of `M_3`) -- equivalently the unique state with trivial
modular flow, since a tracial state has `rho ~ I`; the cascade is the genuine KMS
state of the grade modular flow. So the residual freedom in criteria (3) and (4)
is ONE principle (max entropy at a prescribed mean grade = the grade KMS state),
not two, sharpening what criterion (1)'s action must supply. The gate is careful
NOT to conflate this with the flux gate's `1/16`, which is forced separately by
`Spin(9)` irreducibility (Schur). Diagnostic only; moves no Bayes credit. KILL:
had the `beta = 0` minimiser not been the democratic uniform state, or the
`beta = Delta_Phi` minimiser not been the seed cascade, or the democratic state
not been the unique central (trivial-modular-flow) one, the unification would be
false.

`spectral_action_selection_gate.py` names the principle behind the free-energy
unification and shows it is the SPECTRAL ACTION PRINCIPLE -- the carrier action
depends only on the spectrum of a self-adjoint operator (unitary invariance) and
is extensive over orthogonal sectors. (i) The space of unitarily-invariant linear
functionals on `M_n` is exactly 1-dimensional `= span Tr` (verified `n = 2..6` by
exact rational nullspace of the commutator constraints), so a spectral linear
action term IS the trace. (ii) Extensivity forces one weight per mode: a rank-one
projector has spectrum `{1,0,...}` regardless of which sector it sits in, so a
spectral functional must assign it the same value -- forcing the democratic
`1/27`; the flux gate's 5-parameter family of non-democratic Spin(9)-invariant
weights is sector-dependent and fails this rank-one spectral test, while `Tr`
passes. So democracy is not an extra arbitrary choice -- it is exactly
"the normalisation is a spectral invariant". (iii) The spectral action's heat
kernel `Z(t) = Tr exp(-tD)` IS the Gibbs family of free_energy_unification: the
`t -> 0` member is the uniform/democratic weight and the `t = Delta_Phi` member
with `D` the genuine `J3(O)` grade `(0,1,2)` is the exact cascade
`(4/7, 2/7, 1/7)`. (iv) It respects the finite-spectral-action kill recorded in
`jordan_nonassoc_spectral_action.py`: `Tr(D^k)` is an integer for `k = 1..6`, so no
finite spectral moment can be the transcendental `pi`. The division of labour is
thus exact -- the spectral action supplies the rational MEASURE (`1/432`, the
inverse of the leading heat-kernel coefficient `Z(0) = dim = 432`) and the rational
STATE (the cascade), while `pi` remains the WZ/Berry period. Net: the residual
"why democracy / why Gibbs" of criteria (3)/(4) reduces to ONE named,
independently-motivated principle (Connes-Chamseddine spectral action), sharpening
exactly what criterion (1)'s action must satisfy. Diagnostic only; moves no Bayes
credit. KILL: had the invariant-functional space not been 1-dimensional, or a
non-democratic Spin(9)-invariant weight passed the rank-one spectral test, or the
spectral moments been irrational, the "democracy = the action is a spectral
invariant" identification would be false.

`product_triple_realisation_gate.py` sharpens the SHAPE the spectral action must
have, with an exact no-go. A finite-dimensional spectral triple has spectral (KO)
dimension 0, so every spectral invariant of it -- the moments `Tr(D^k)`, the eta
invariant / spectral asymmetry `eta(D) = sum sign(lambda_i)`, the zeta-regularised
determinant `det'(D) = prod lambda` -- is an algebraic function of the eigenvalues,
hence a rational number for the integer-spectrum carrier (verified exactly:
`Tr(N^k)` for `k = 1..6`, `eta` an integer on several spectra, `det'` integer).
But `pi` is transcendental (Lindemann 1882; cited, not computed), so `pi` is NOT a
spectral invariant of any finite triple. The `1/432`, by contrast, IS the leading
LOCAL invariant: the Seeley-DeWitt heat coefficient `a_0 = Tr(1) = dim = 432`. So
the rational denominator is exactly what a finite spectral triple supplies, and the
transcendental numerator cannot come from there. The resolution is a PRODUCT
spectral triple -- `(finite carrier; dim 432; spectral data rational)` tensor
`(continuous CP^1 monopole; topological index c1 = 1; period pi)` -- whose spectral
action factorises: the finite factor contributes its dimension `432`, the
continuous factor contributes the period `pi = (1/2)(2 pi c1)` via Chern-Weil (an
integral over the continuum, not a local heat coefficient), and `Phi = period/dim
= pi/432`. The `c1 = 1` is cross-checked by importing `berry_halfturn_pi_gate`'s
exact Gaussian-rational Bargmann machinery (equatorial loop `(1+i)^4 = -4`, argument
exactly `pi`). One Dirac operator, two channels -- LOCAL heat-kernel coefficients
(rational, `-> 432`) and the TOPOLOGICAL index (`-> pi`) -- which is why the project
always splits `pi` (a period) from `432` (a dimension): they live in different
spectral dimensions of the same triple. Net: criterion (1)'s target is now not just
"a spectral action" but specifically "a spectral action on a finite-`(x)`-continuous
product triple", and the continuous OP^2 geometry is shown to be IRREDUCIBLE (a
finite/combinatorial carrier alone provably cannot produce `pi`). Diagnostic only;
moves no Bayes credit. KILL: had any finite spectral invariant of the carrier
equalled `pi` (impossible -- algebraic vs transcendental), the continuous factor
would be unnecessary; had the CP^1 index not been `c1 = 1`, the period would not be
`pi`; either way the product-triple shape would be wrong.

`order_one_obstruction_gate.py` stress-tests the FINITE factor of that product
triple against the defining structural axiom of a spectral triple -- the order-one
(first-order) condition `[[D, a], b^circ] = 0` -- and finds exactly where
non-associativity bites. A spectral triple needs an associative *-algebra; the
carrier's natural algebra `J3(O)` is non-associative (the associator
`(E11,E11,e3) = (1/4) e3 != 0`; equivalently `L_E11 != L_E11^2`, so `a -> L_a` is
not a homomorphism), so `J3(O)` is represented by left multiplications `L_a` on
`H = J`. For the naive finite Dirac `D = L_N` (`N = diag(0,1,2)` the grade) the
order-one defect has the exact closed form `[[L_N, L_a], L_b] = L_{[L_N, L_a](b)}`,
because `[L_a, L_b]` is always a derivation of `J` (an element of `f4 = Der(J)`)
and `[delta, L_b] = L_{delta(b)}` for any derivation `delta` (the bridge identity,
verified exactly by matrix equality). That defect is NON-zero on all 24 octonionic
off-diagonal directions -- the naive finite triple is NOT order-one -- but VANISHES
for every element of the associative diagonal frame `Delta = <E11,E22,E33>`
(the frame multiplication operators commute, so `[L_N, L_{E_i}] = 0`). So the
order-one condition holds on the 3-dimensional associative algebra of the three
generation grades and fails exactly on the 24-dim octonionic Peirce-1/2 space where
the continuous `OP^2` geometry lives: `27 = 3 + 24`. The obstruction to a purely
finite triple is therefore precisely `f4 = Der(J3(O)) != 0`, and the order-one
axiom INDEPENDENTLY re-derives the finite-`(x)`-continuous split that
`product_triple_realisation_gate` inferred from the transcendence of `pi`: the
finite associative factor is the generation frame, the continuous factor is the
octonionic `OP^2`. Net: criterion (1)'s residual is now not just "a spectral action
on a product triple" but specifically one whose finite factor lives on the
associative frame and whose order-one-breaking octonionic directions are carried by
the continuous geometry -- a sharp, falsifiable target. Diagnostic only; moves no
Bayes credit. KILL: had the defect not vanished on the associative frame, even the
generation-grade finite triple would be order-one-inconsistent and the spectral
route dead; had it vanished everywhere, `J3(O)` would be associative (false). The
defect is nonzero exactly off the frame -- the informative outcome. OPEN: the full
real (even) spectral triple with an off-diagonal/chiral finite Dirac and a real
structure realising the opposite algebra, the genuine criterion (1) theorem.

`central_simplicity_gate.py` settles a sharp binary question that the order-one
gate raised: is the chiral doubling (real structure + opposite algebra) an OPTIONAL
modelling choice or mathematically FORCED? A real structure needs a nontrivial
opposite (right) action `b^circ` commuting with the left action -- an element of
the COMMUTANT of the multiplication algebra `M = alg{L_a}`. This gate computes that
commutant EXACTLY (rational nullspace of `[T, L_a] = 0`, pinned to dimension 1
after 12 generators) and finds it is just the scalars: `J3(O)` is CENTRAL SIMPLE.
Because the `L_a` are self-adjoint for the positive-definite trace form, `M` is a
*-algebra, so the double-commutant theorem gives `M = M'' = End(J) = M_27(R)`
(dim `729 = 27^2`) -- the multiplication algebra is the full matrix algebra.
Consequently `H = J` admits no nontrivial opposite algebra, a single-copy real
spectral triple is impossible, and the doubling `H = J (+) J` is FORCED, with the
finite Dirac necessarily off-diagonal `D = [[0,T*],[T,0]]` (the Standard-Model
finite-triple shape) -- which is exactly why the naive diagonal `D = L_N` of
`order_one_obstruction_gate` had to fail. So three independent lines now converge
on the same doubled finite-`(x)`-continuous structure: the transcendence of `pi`
(`product_triple_realisation_gate`), the order-one defect being `f4`-valued
(`order_one_obstruction_gate`), and central simplicity forcing the doubling (this
gate). Net: criterion (1)'s realisation target is now not just sharp but rigidly
constrained -- a doubled triple with an off-diagonal finite Dirac is the only
option -- which both narrows the remaining construction and is a strong
internal-consistency signal. Diagnostic only; moves no Bayes credit. KILL: had the
commutant been larger than the scalars, a single-copy real structure would be
possible and the doubling an optional choice rather than a theorem, leaving the
product/doubled-triple shape under-determined. OPEN: the explicit off-diagonal `T`
(the finite Dirac / Yukawa block) and the proof the doubled triple satisfies
order-one with a concrete real structure -- the genuine criterion (1) realisation
theorem; this gate proves the doubling necessary, it does not construct the
operator.

## Bounded Action Go/No-Go (2026-12-04)

`action_go_no_go.py` turns the current candidate's promotion conditions into a
bounded gate. It separates the filling-independent bare integer-level phase
from the candidate's actual use of a carrier-divided real half-turn lift:
changing the filling shifts the proposed `pi/432` density by `2*pi/432`, and
exponentiating the WZ action after division by 432 likewise fails at level one.
Therefore the present lift/division is a **no-go as a filling-independent
observable**. This does not rule out a separately defined invariant observable
or an enlarged target.

The other conditions remain explicit: integrality does not select nonzero
primitive level one; the action does not select the `16 x 27` carrier or the
democratic `1/27` trace; and opposite half-turn phases do not select an ordered
frame. The Gibbs calculation yields the seed only after its flux and entropy
functional are supplied. Resume this candidate only if a filling-independent
observable is specified and these choices are derived without insertion.
The gate is diagnostic, quarantined, and moves no Bayes credit.

## Filling-Independent Holonomy Candidate (2026-12-04)

`holonomy_distance_observable.py` tests a distinct observable rather than
dividing the WZ action. For an assumed rank-432 holonomy with one eigenphase
`pi` and the rest zero, the normalized mean absolute eigenphase is exactly
`pi/432`; it is conjugation-invariant and depends on the holonomy, not a disk
filling. This avoids the previous filling-lift failure for that specified
observable.

It does **not** close the physical bridge. The candidate assumes the rank-432
carrier and its holonomy representation, and symmetry/filling-independence do
not select the mean-absolute-phase metric: normalized Hilbert--Schmidt phase
and operator norm are also conjugation-invariant but give different values.
The next decisive requirement is an independent CHO action or measurement
principle that selects this observable and derives its carrier holonomy. Until
then, treat it as a viable reformulation, not a derivation or a promotion.

## Determinant-Sector Geodesic Bridge (2026-12-04)

`holonomy_geodesic_action.py` and Lean's
`wzCarrierMeanSquare_phase_lower_bound`/`wzCarrierMeanSquare_phase_minimum`
give a sharper conditional construction. For `N=432` carrier phases with
determinant holonomy `−1`, every phase lift sums to an odd multiple of `pi`.
The normalized Hilbert--Schmidt phase length has minimum `pi/N`, attained
when the phase is distributed equally. Lean's `CHO/WZMatrixHolonomy.lean`
now encodes a phase lift as a diagonal matrix with determinant equal to the
exponential of the total phase, and proves that the matrix is unitary and has
determinant `−1` exactly when the phase sum is an odd multiple of `pi`. Its
diagonal skew-Hermitian generator has squared Frobenius norm exactly the sum
of squared phases, and this normalized generator cost is invariant under
unitary conjugation. Thus the phase-list bound is also a matrix-generator norm
bound. This does **not** establish that the norm is the shortest geodesic
distance to a particular holonomy or formalize path length on `U(n)`. For
normalized L1 and operator-norm phase lengths, the minimum value is also
`pi/N`, although the minimizing vectors need not coincide.

This avoids the fractional WZ-phase ambiguity at the level of a phase-lift
norm, rather than a divided action lift. It closes the **conditional scaling
step** from determinant half-turn plus rank `N` to `pi/N` for this generator
cost, but not the shortest-geodesic claim. It does not derive that the CHO carrier has rank 432, that its
determinant holonomy is `−1`, or that CHO dynamics minimizes this geodesic
action. Those remain the bridge obligations; this is not yet a physical
derivation of `pi/432`. The carrier bundle and connection realizing this
determinant sector must also be constructed. If its determinant line is the
slice Berry line with `c₁=±1`, the existing `OP²` contraction obstructs
extending that ordinary line bundle over the full target; the route would then
be a boundary action or require an enlarged target/extra structure.

### Clutching does not select the determinant half-turn

Lean's `berryCarrierFormCentralShift_overlap` and
`berryEquatorCentralShift_det_switch` in `CHO/BerryDeterminant.lean` establish
a useful negative result at the chart-form level. Adding the same globally
defined one-form to all 432 carrier components leaves the north/south
clutching equation unchanged, while the modeled equatorial determinant
holonomy is `exp(i*pi*(1 + 432*c))`: it is `−1` at `c=0` and `+1` at
`c=1/432`. Thus the winding-one clutching loop alone does not force the
determinant holonomy to be `−1`; an independent symmetry or dynamical
selection rule is needed for the geodesic bridge.

This is not a formal Chern-class argument, a packaged bundled smooth
connection, or a CHO-derived selection rule. It shows that the determinant
sector is additional connection data even with the clutching law fixed; it
does not supply the missing physical principle.

### A CHO half-turn symmetry: conditional success, selection still missing

`CHO/BerryHalfTurnSymmetry.lean` finds an explicit symmetry of the Albert
Jordan algebra: exchange its first two matrix coordinates. Lean verifies
linearity, the unit, involution and the Jordan product. On the constructed
Berry sphere it acts as the orientation-preserving rotation
`(x,y,z) -> (x,-y,-z)`, exchanging the two hemispheres and preserving the
equator. A constant unitary also intertwines the Berry-plus-431-trivial
carrier projectors at the rotated points. These are genuine geometric and
fiber symmetries of this model, not yet a symmetry of a selected connection.

Lean proves the conditional flux argument for continuous axisymmetric
determinant-curvature profiles: if the profile is invariant under the
half-turn (`f(-z)=f(z)`) and its normalized total flux is one, each
hemisphere has normalized flux `1/2`. If the determinant holonomy is the
exponential of the hemisphere flux, it is therefore `−1`. The flux-to-holonomy
identity is an explicit hypothesis in the general statement, not a formal
general Stokes theorem.

The test also identifies what the symmetry must rule out. For the earlier
fixed-clutching central-shift family, the added global one-form changes sign
under the half-turn. Its determinant-curvature profile is `1/2 + 432*c*z`;
it is invariant exactly when `c=0`. Lean checks that the total normalized flux
remains one for every `c`, that the hemisphere flux agrees with the
independently computed chart holonomy, and that `c=1/432` gives determinant
`+1`. Thus the Albert and carrier symmetries do not by themselves establish
connection invariance: the current construction permits a symmetry-breaking
connection form with the same clutching data. The counterexample remains at
chart-form level, not a bundled Chern-class or CHO-dynamics theorem.

**Verdict:** this is a viable *conditional* route to the determinant
half-turn, not a derivation from CHO. A further principle must select the
slice and loop and require the relevant determinant connection or curvature
to respect the half-turn. Even then, a separate action must favor the
uniformly distributed phases; the Yang--Mills result remains unchanged.

### Selection test: the information-link action cannot see the determinant

The normalized `log cos` action in
[`PRIMITIVE_PROJECTOR_BRIDGE.md`](../../PRIMITIVE_PROJECTOR_BRIDGE.md) compares
projectors, not phases. `CHO/BerrySelectionPrinciple.lean` verifies that it gives
exactly the same score after any unit scalar multiplies a link transport:
the transported ray kernel `(Tv)(Tv)*` does not change. For the explicit
fixed-clutching equator family, this holds at every angular increment and for
every test projector and input ray, while the complete loop can have
determinant `−1` or `+1`. The same score is invariant under positive rescaling
of the transition operator. In particular, a rank-selection result obtained
with `Tr(O)=pi` imposed does not select that trace.

An unconstrained loop cost also fails on this family: take all `w_i=1/432`
and the common shift `c=-1/432`. The winding-one clutching is unchanged and
the whole equatorial holonomy is the identity. Any nonnegative distance to the
identity then has minimum zero, not `pi/432`. This concerns a loop cost alone,
not an action with other independently motivated terms.

The existing projected derivative `P d` is a geometric rule for the chosen
complex slice. Its reference forms exchange under the half-turn, and it does
produce determinant `−1`. Lean checks that the full holonomy is
`diag(−1,1,…,1)`, with principal-phase RMS `pi/sqrt(432)`, not the equally
distributed phase. The normalized information action does not pick `P d`;
the kinetic-plus-Berry action separately fails the equator stationarity test,
and the assembled boundary WZ action imports its Berry term. The separate
two-state quantization gate can fix its level conditional on the carrier
identification, but does not choose the carrier connection or the loop.

**Decision:** keep the half-turn as an input to loop-cost minimization. A
productive next test would require an independently derived phase-sensitive
transport or boundary term, with the oriented Bargmann product on the chosen
slice as a reference. It must distinguish the fixed-clutching central shifts
without inserting determinant `−1`, and selecting the slice, loop and carrier
would still need justification. The no-go here is for the tested score and
unconstrained loop cost, not all actions built from projectors.

The bounded comparison adds a concrete variational advantage: the uniform
phase's squared RMS cost is strictly below the sparse one-mode half-turn
(`(pi/432)^2` versus `pi^2/432`), a factor `432` in squared cost. Its RMS
length is lower by `sqrt(432)`. This preference is metric-dependent: normalized
L1 cost ties the sparse representative, while the operator norm also favors
the uniform one. A sweep of normalized `Lp` phase costs finds that every
tested norm with `p>1` favors equal distribution, `p=1` is indifferent, and
the non-norm `p=1/2` favors concentration. Stronger still, Lean now proves
the minimum for a quadratic phase cost with independent positive weights on
the central (mean-phase) and traceless (phase-deviation) directions. These
are the two independent scales in a bi-invariant Riemannian metric on `U(N)`;
both weights still select equal phases in the determinant half-turn sector.
The matrix-geodesic identification is standard but not formalized here. This
removes the arbitrary choice of relative center/traceless weighting, but it
does not derive why CHO should minimize a group metric at all. The route is a
plausible replacement variational mechanism, not a derivation from CHO, and
does not change the separate Yang--Mills energy theorem.

For factorized `16 × 27` holonomy, Lean now verifies
`det(A ⊗ B) = det(A)^27 det(B)^16`: a determinant `−1` on the 27-factor
alone cancels, whereas one on the 16-factor survives. A global scalar `−1`
on the full even-dimensional carrier also has determinant `+1`. Lean proves
that a continuous real-orthogonal family on a connected space cannot change
determinant sign and that complexifying determinant-one real factors preserves
the product determinant. Thus a connection whose holonomy is in those
connected real-orthogonal representations cannot realize the proposed
determinant sector. This restriction does not exclude other complex
connections, non-factorized structures, or extra boundary data.

There is a further distinction between reaching the determinant sector and
reaching its unrestricted minimum. For 16 phase angles with odd-`pi` total,
repeated identically across the 27 modes (the phase model for `A ⊗ I` with
`det(A) = −1`), Lean proves the normalized RMS phase is at least `pi/16`
and that this bound is attained. It is therefore 27 times the unrestricted
`pi/432` minimum. This theorem concerns repeated real phase lists; the link
to unitary eigenvalues is not formalized. Complex phases on both factors are
not covered by the spinor-only restriction.

Lean also proves that the unit-winding Berry transition admits no continuous
closed `n`th root for any `n > 1`, including 27 and 432, regardless of the
initial root phase. A globally defined uniform fractional phase therefore
cannot be obtained by rooting this transition. Local roots, different Berry
data, and other carrier constructions remain possible.

The determinant connection alone does not select the minimum:
`formal/CHO/BerryDeterminant.lean` checks a trace-free deformation of the
diagonal connection on the Berry line plus 431 trivial lines. The unchanged
determinant connection yields determinant `−1` on the same equator for both
the sparse and central holonomies, but their principal-phase RMS costs are
`pi/sqrt(432)` and `pi/432`. Central holonomy on this particular loop does
not require a global phase root. This is a counterexample to selection from
determinant data alone, not a CHO-derived carrier or action.

The global Yang–Mills test in `formal/CHO/BerryYangMills.lean` sharpens this
nonselection result for this explicit family. The split summands keep normalized
fluxes `(1,0,…,0)`, and the energy is
`pi + (4*pi/3) Σᵢ(wᵢ-sᵢ)²`; it is uniquely minimized by the sparse connection.
The uniform-equator representative costs `pi + (4*pi/3)(431/432)`, despite
minimizing the equatorial RMS phase. Thus this natural global action selects
against the candidate `pi/432` representative in the tested family. This is
not a no-go for other actions, all connections, or CHO dynamics.

`formal/CHO/BerryYangMillsBounds.lean` extends the lower bound to arbitrary
continuous axisymmetric diagonal profiles with the same linewise fluxes.
For central equatorial holonomy `exp(i*pi/432)`, it proves
`E > pi*(1+431/432)`, even allowing all integer phase branches; sparse
energy is `pi`. Continuity prevents the unequal hemisphere means from
both saturating their square bounds. The holonomy-to-hemisphere-integral
identity is assumed. A Lean-checked infinitely differentiable sigmoid family
preserves those constraints and approaches the bound, so it is an unattained
infimum in both the smooth and continuous profile classes. The profiles are
realized by explicit smooth north/south chart-form expressions with the
Berry overlap law. The north chart's clockwise equatorial matrix transport
equation has a unique identity-based solution with holonomy
`exp(i*pi/432) I` and determinant `-1`, including for profiles arbitrarily
near the bound. An explicit unitary equatorial gauge is the winding-one
carrier transition and intertwines the north/south matrix transport
equations; an explicit south solution has the same holonomy. The smooth
deformation preserves the chart-form trace pointwise and its profile trace
is constant. Lean now constructs a topological Berry line bundle and its
rank-432 direct sum, with unit Bloch eigenframes and the actual winding-one
matrix transition on the equator; the line bundle has no continuous
nowhere-zero section. In the clockwise orientation its reverse transition
matches the chart-transport gauge. A base-preserving homeomorphism identifies
the line with the Bloch projector eigenvectors, fiberwise complex-linearly and
norm-preservingly; it also identifies the Albert slice's complex-corner
eigenvectors after reversing `y`. The actual unitary carrier transition
satisfies the matrix gauge equation throughout the overlap, intertwining the
chart transport equations along differentiable overlap paths. Their exterior
derivatives on sphere tangents agree with the central curvature profile,
including at the covered poles; the diagonal commutator vanishes and the
pointwise squared Frobenius norm is the area factor squared times the sum of
profile squares. Explicit oriented orthonormal latitude frames give a
longitude-independent curvature density whose latitude–longitude integral
equals the near-bound profile energy, with central holonomy for the same
parameter. A smooth structure, bundled connection, identification of this
coordinate integral with global sphere energy, and bundle transport remain open.
The later loop and local-transport theorems include off-diagonal matrices:
Lean proves `E >= pi` and the **strict** central bound
`E > pi*(1+431/432)` under the stated loop, transport, variation and
regularity hypotheses, without geodesic-lift assumptions. Continuity of
frame speed excludes equality, including for off-diagonal curvature. The
strict result also follows for regular cut-rectangle data with nonzero
loop winding and pole conditions. Explicit regular rectangle matrix
transports now realize winding one, the central midpoint and energies
arbitrarily close to the strict bound, making it an unattained infimum for
that rectangle class even with off-diagonal competitors. The explicit
witnesses have unequal curvature norms at the longitude edges, so no
unitary seam gauge can glue them into sphere connections. This does not
exclude different sphere-compatible near-bound families, and the hypotheses
are not derived for arbitrary smooth sphere connections. The rank-432 Bloch clutching loop has winding one;
two arbitrary chart factors extending over independent simply connected domains
preserve it. Lean constructs unitary meridian transport for continuous
skew-adjoint matrix coefficients and proves uniqueness, concatenation, gauge
covariance and a two-chart factorization. A sharp integral stability estimate
gives joint continuity of the transport family for jointly continuous
coefficients on a compact parameter set and closed interval. With jointly
continuous longitude derivatives of the coefficients, Lean proves interior
longitude differentiability, the mixed transport equation and the local
holonomy–curvature variation formula. With regular coefficient data on an
extended longitude rectangle, it derives endpoint velocity continuity and
the integration conditions needed for both bounds. A polar-angle formulation
now transfers both bounds to the weighted angular integral without requiring
the singular `u`-coordinate meridian coefficient to extend continuously.
For a differentiable ambient matrix one-form it derives the polar-coordinate
derivatives and the `sin θ` curvature pullback including its commutator. From
regular angular coefficients it constructs the transport and derives the
longitude and mixed derivatives and integration conditions for the strict
central bound. An explicit smooth polar cut eigenframe realizes a continuous
nowhere-zero Berry-bundle frame, constant at both poles. Its right-to-left
frame seam has winding `-1`, while the inverse rank-432 coordinate seam has
winding `+1`. Its explicit angular gauge is unitary and differentiable; a
unitary transport square with angular coefficients obeying the gauge-change
equation has endpoint determinant winding `+1`. For that general coefficient
theorem, the connection equation and regularity remain assumptions. For compatible regular angular coefficients,
Lean constructs the transport and winding-one loop and proves the strict
central bound without a separate winding hypothesis. A sparse noncentral
angular regression satisfies the same coefficient and seam conditions and
has coordinate energy `pi`. Lean derives its coefficients from the Bloch
projector acting on derivatives in the explicit cut eigenframe, with 431
trivial factors. The rank-432 ambient frame is orthonormal. Any skew-adjoint
carrier matrix is the compression of a skew-adjoint ambient matrix at a
point. The frame and lifted smooth skew carrier families are smooth in polar
coordinates. The explicit lifts of seam-related carrier values agree across
the seam; full longitude equivariance makes the lifts periodic, but matching
seam values alone does not establish derivative matching. Ambient perturbations with matching seam values obey the
full non-Abelian meridian and longitude connection gauge equations, including
off-diagonal terms; skew perturbations give skew coefficients. This does not
yet give a global smooth ambient representation or a bundled smooth connection.
Indeed, `sin θ` is smooth in polar coordinates, periodic in longitude and
zero at both poles, yet Lean proves it has no differentiable ambient
extension at the north pole: on a smooth meridian through the pole it becomes
`sin |t|`.
Any ambient alternating curvature form evaluated in the oriented polar frame
has longitude-independent pole values; the north and south frame orientations
have opposite signs.
The smooth bundled connection, coefficient and midpoint hypotheses and the
global energy identification remain unproved for arbitrary sphere
connections. A supplied two-chart
transport factorization with a nonzero-winding transition supplies the
holonomy-loop winding. An explicit sparse cut-rectangle regression has the
winding-one Bloch endpoint loop and energy exactly `pi`; it is not a
construction of a smooth sphere bundle connection.
Nonzero winding requires a seam, rather than a single periodic frame with
equal seam coefficients. Lean now constructs the continuous transport square
and proves that a compatible based seam gauge and the normalized endpoint
holonomy have the same determinant winding; only one-sided gauge derivatives
are needed. A nonzero-winding seam gauge therefore supplies the topological
hypothesis for both regular energy bounds. The based seam and holonomy loops,
gauge-change equation and regular rectangle coefficients are still supplied
in the general coefficient theorem.
A cut-sphere Stokes theorem and Jacobi's determinant derivative
relate non-Abelian curvature trace flux to seam determinant winding. Lean
constructs the determinant phase, rather than assuming it, for a `C¹` unitary
seam gauge on the closed interval, including one-sided endpoint derivatives,
under explicit field, gauge-change and pole assumptions. With a supplied
two-chart transport factorization and compatible seam gauge, Lean proves
that seam and normalized clutching windings agree, and that normalized trace
flux equals this winding under the additional flux hypotheses. No separate
periodic deformation is needed. A sparse cut-rectangle regression checks
unit flux for the winding-one Bloch transition.

A standard-geometric loop argument in `NEXT_PHASE_PLAN.md` applies the bounds
to arbitrary smooth unitary connections with Chern number one, but Lean does
not yet derive the chart and pole-gauge data, transport factorization or
regular rectangle hypotheses from an arbitrary smooth connection, derive
its connection gauge-change equation, derive the required clutching
factorization, or identify the winding with the topological Chern class.
Equality of windings does not identify the loops themselves.
In particular, Lean checks that the smooth exact form `dx` has a meridian
coefficient with no continuous extension to the poles in `u = cos θ`;
smoothness of a connection in a sphere frame alone is insufficient for the
old `u`-coordinate hypotheses. The new polar-angle formulation avoids that
specific requirement and derives its local curvature formula for an ambient
one-form, but its global chart and seam hypotheses still need a geometric derivation.
Lean now constructs the Euclidean sphere measure, proves its cone formula and
total mass `4π`, and verifies the polar formula for constant densities.
The three-dimensional spherical map has Jacobian `r² sin θ`, is injective on
the standard open chart, and covers the sphere modulo a null set. Lean now
proves that round area is the pushforward of `sin θ`-weighted angular
measure, including the shift to longitude `0..2π`. It transfers the strict
central bound to the sphere integral of a continuous density when that
density matches the supplied polar curvature norm and the existing loop,
transport, variation and regularity hypotheses hold. Deriving these
hypotheses and the density matching for an arbitrary smooth bundled
connection remains open. For the smooth central profiles, Lean identifies a
continuous sphere density with the squared chart-curvature norms on the two
hemispheres, and proves its sphere integral approaches the threshold. This
does not yet assemble those charts into a bundled connection or establish
global sharpness.
More generally, Lean now constructs a continuous global density for any
continuous ambient alternating matrix two-form projected to the
Berry-plus-trivial carrier, and proves its sphere integral equals the polar
integral of its full compressed norm. Compatible regular polar data and a
central midpoint imply the strict bound for that density when their
curvature equation uses the ambient two-form's compression. The continuity
and density match of that compression are proved; deriving the connection
curvature equation and regular data from arbitrary bundled connections is
still open. An explicit continuous ambient alternating two-form family
compresses to the central curvature profiles and has sphere energies
approaching the threshold. A later projected-connection construction
realizes the same compressed profile and energy, without claiming equality
of the full ambient two-forms.
Lean has now constructed a global alternating projected curvature form
from the carrier projector and a differentiable skew ambient one-form.
It proves continuity under ambient continuity assumptions, identifies the
polar curvature equation, and derives the coefficient skewness, pole and
seam conditions. With regular polar coefficients, Lean constructs unitary
transport; if its midpoint is central, the strict bound follows for its
sphere energy. A nonzero off-diagonal example checks the normal term's
sign. This step assumes coefficient regularity and does not identify
the transport with bundled holonomy.
For globally smooth skew ambient one-forms, Lean now derives the polar
coefficient regularity rather than assuming it. The constructed transport
and its strict conditional energy bound therefore apply directly to that
ambient class; the bundled comparison is described below.
The ambient regularity theorem now assumes `ContDiff ℝ ∞` (genuine `C∞`),
not `ContDiff ℝ ⊤` (analytic in this mathlib version); a non-analytic smooth
connection checks the distinction. Lean also extends smooth ambient fields
from a neighborhood of the sphere, converts carrier-skew tangent
compressions to a global skew lift, and proves that projected curvature and
energy are independent of the chosen lift. Compatible local ambient
representatives now suffice: a smooth partition of unity glues them even
when their full ambient values differ. Smooth carrier-frame one-forms have
smooth ambient lifts that preserve compression and skewness and agree under
tensorial unitary frame changes. Lean now constructs actual smooth north and south Cartesian
carrier frames, proves their projector and unitary overlap, and derives the
conditional bound from skew local one-forms obeying that overlap. Smooth
stereographic chart one-forms now extend to ambient directions by tangent
projection and pullback; their overlap law need only hold on tangent vectors.
The projected reference connection satisfies the inhomogeneous Berry overlap
law. Every smooth unitary connection in the two-chart model has a smooth
ambient realization, and Lean identifies its chart curvature, round energy,
and meridian ODE with the projected ones. The strict bound therefore
holds in the chart model conditional on the two-meridian holonomy.
Lean also constructs a globally smooth skew ambient deformation whose
projected curvature has the central profile and energy approaching the
threshold strictly from above.
Its clockwise equatorial transport has central holonomy after the actual
cut-frame seam is included. This establishes realizability in the projected
ambient model. The cyclic rotation in `BerryCentralRotation.lean` preserves
the energy and gives exactly the target holonomy on the two-meridian loop
of the strict bound. Thus `π(1+431/432)` is the unattained infimum in the
smooth unitary two-chart model. Lean now proves that smooth unitary
mathlib covariant derivatives yield connections in that model, including
the local `d + A` formula and the full overlap law. The curvature
commutator of the bundled derivative gives the same round-area energy,
and bundled parallel lifts give the same two-meridian holonomy. Thus
the strict bound also holds for smooth unitary bundled derivatives.
`BerryBundledRealization.lean` realizes every smooth unitary chart connection
as a smooth unitary mathlib bundled derivative with the same coefficients.
The near-threshold family therefore has the same energies and exact
holonomy in the bundled model, where `π(1+431/432)` is also the unattained
infimum.
The sparse matrix-curvature
witness has energy `pi`, but is not itself a general connection construction.
Neither the carrier nor the Yang–Mills action is derived from CHO.

## Graduation Rule

A track may affect core code only after it supplies all of the following:

1. an explicit action functional;
2. a derivation of the `F4`-breaking term;
3. flux `pi/432` without hand-normalizing the coefficient;
4. a seed spectrum or hierarchy without inserting `spec(A)`;
5. a kill condition that would falsify the route.
