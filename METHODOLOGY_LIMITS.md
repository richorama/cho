# Methodology and Limitations

Frozen date: 2026-06-06

This project should be presented as a **few-input algebraic framework**, not as a completed zero-parameter theory. The strongest current result is the interlocking pattern of low-energy relations. The weakest current layer is the derivation of the continuum action, RG matching, and several algebra-to-physics bridge rules.

## Probation Policy

Preserve and polish the theorem-level mathematics: `PAPER_JORDAN_THEOREMS.md`,
the `J3(O)` idempotent-frame result, the Schur weights `1/16` and `1/27`, the
Freudenthal cubic seesaw, and the `OP^2` / Berry geometry. These are the durable
core even if the physical interpretation is rejected.

The SM-constant physics claim is on probation. The only internal route worth
more time is the one named in `compute/f0_sigma_model_closeout.py`: derive an
`F4`-breaking dynamical action whose flux gives `pi/432` and whose spectrum gives
the seed. Heat-kernel `a4/a2`, topological theta, single-scale RG matching,
big-bets outside routes, and more invariance/trace witnesses are preserved as
null records, not active proof routes. If the `F4`-breaking action cannot be
derived without inserting the scale or seed by hand, public prose should demote
the program to structured algebraic numerology rather than call it a theory of
nature.

## Parameter Language

Use this wording:

> The current CHO audit uses a few explicit inputs and bridge assumptions. It does not fit continuous low-energy parameters separately for each observable.

Avoid this wording except when quoting older titles:

> zero free parameters

Current explicit inputs/assumptions include:

- the choice of algebra `A = C x H x O`
- the physical identification of fermions with minimal left ideals
- the triality-to-generation bridge
- the CHO lattice/information action
- the Planck scale as the dimensional input
- continuum/RG matching prescriptions for `alpha`, `sin^2(theta_W)`, and threshold corrections
- flavour bridge rules such as `epsilon0^2 = pi/432` and first-generation NNI factors, until derived from an operator

## Postdictions vs Predictions

Most numerical agreements in the current table are **postdictions**: the experimental constants were known before these formulas were written. They are still useful if the formulas are constrained, interlocking, and hard to vary, but they should not be described as confirmed predictions.

Use separate categories:

| Category | Meaning | Examples |
|---|---|---|
| Retrodictive relation | Formula compared to already-known data | `m_H`, `m_t`, CKM magnitudes, PMNS angles |
| Bridge test | A relation that tests an algebra-to-physics rule | first-generation NNI factors, `epsilon0^2` |
| Future-facing prediction | Target not yet decisively measured | neutrino ordering, `sum m_nu`, Higgs self-coupling |
| Null exclusion claim | Absence of a class of new physics | no WIMP, no axion, no SUSY, no proton decay |

## Statistical Independence

The 25 audit rows are not 25 independent measurements. Several rows share the same inputs or are algebraic consequences of the same relation:

- `m_c`, `m_s`, `m_mu`, and the inter-sector ratios all reuse `epsilon0^2` and overlapping masses.
- CKM magnitudes share `epsilon0` and the same triality bridge.
- PMNS angles and neutrino splitting share `epsilon0` plus the corrected-TBM bridge.
- Some rows use masses that also appear in ratio rows.

Therefore the summary statistics are descriptive diagnostics, not a formal global likelihood. A stronger next statistical artifact should define a minimal independent observable set and include covariance for mass-derived ratios.

**Update (2026-06-06): this is now done.** `compute/covariance_gof.py` builds the full covariance with a shared-`eps0` common-mode error (each row enters with sensitivity equal to the power of `eps0` in its CHO formula). Result: the 22 independent rows collapse to an effective `N_eff ~ 10` observables, and the correlated reduced `chi^2 ~ 1.8` against `N_eff` (`p ~ 0.06`) -- statistically consistent but borderline, and notably less impressive than the diagonal figure. Quote `N_eff ~ 10` and the correlated `chi^2`, not the raw row count, for any external goodness-of-fit claim.

**Correction (2026-12-09):** the covariance/GoF work above is a model-based
diagnostic, not a source-level joint likelihood. Its mass inputs include
measurements at different renormalization scales. In particular,
`m_s(2 GeV)/m_b(m_b)` is not the RG-invariant same-sector ratio described in
the old `mass_ratio_rg_audit.py`; the masses must first be run to a common
scale in the same scheme. The updated audit uses PDG 2026 central values and
one-loop running to compare at 2 GeV, but omits higher-loop, threshold,
`alpha_s`, covariance and theory uncertainties. It finds `m_s/m_b ~= 0.01985`
versus `3 pi/432 ~= 0.02182` and the resulting `m_mu m_b/(m_tau m_s) ~= 3.00`
versus `8/3`. Treat those as scale-corrected diagnostics, not precision
falsifications; the older correlated GoF and mass-ratio agreement claims do
not validate these relations.

## Continuum/RG Status

The continuum action and RG matching are not yet strong enough to carry the whole theory. In particular:

- `alpha^-1 = 128 pi / 3 + VP` needs a controlled lattice-to-continuum derivation.
- `sin^2(theta_W) = 1/4 + RG` needs a fixed matching scale and threshold treatment derived from CHO rather than inferred from the observed value.
- `M_W = M_P / 3^36` needs a normalization derivation that does not use the electroweak scale as hidden input.
- The cosmological-constant formula needs a more rigorous derivation of free-energy factorization and the `11/12` screening factor.

**Update (2026-06-07): Phase 4 gate added.** `compute/rg_matching_audit.py`
separates algebraic boundary terms, standard one-loop running, VP/threshold
inputs, and target-implied scales. It finds `sin^2(theta_W)=1/4` at
`mu_* = 3.679e3 GeV` by inverse running, not from a CHO-derived scale. For
`alpha^-1`, `128 pi/3` needs `Delta alpha^-1 = +2.995`; the legacy `0.700 GeV`
QCD-scale example still needs a hadronic VP remainder of about `1.061`. This is
useful bookkeeping, not a status upgrade.

## Gravity Status

Gravity is explicitly out of scope for the present framework. The kinematic
metric brick in `compute/gravity_curvature.py` is real and useful: it gives a
positive-semidefinite, `G2`-covariant internal rank-4 metric from the octonion
associator. But the Phase 5 gate `compute/gravity_gate_audit.py` shows the
missing pieces are still load-bearing: no canonical invariant 4D spacetime plane
is selected, the internal metric is not Lorentzian, and no field equation or
Newton constant emerges. Public prose should not say CHO derives gravity or GR.

## Three Generations: Count vs Spectrum

The `N_gen = 3` result (`compute/three_generations_frame.py`, ledger G1) is a
COUNT-and-CHIRALITY result: generations are the three primitive idempotents of a
`J3(O)` frame, three `F4`-equivalent IDENTICAL points of `OP^2`. Precisely
because they are identical, the construction does not yet explain anything that
DISTINGUISHES the generations -- the mass hierarchy and the mixing angles. All
of that lives in the Yukawa SPECTRUM, which is OPEN (a flavour-diagonal element
still returns only its seeded diagonal; Lever A `jordan_eigenvalue_generations.py`
C4 is an honest negative). Public prose should say CHO derives that there are
three chiral families, not yet why their masses differ.

The decisive follow-up is `compute/spectral_action_432.py` (the cross-generation
counterpart of `spectral_action.py`'s one-generation negative). It tests the
algebra-internal Yukawa on the generation factor `J3(O)` as Jordan left-
multiplication `L_X`. The result is a STRICT improvement on the one-generation
result, but still a PARTIAL: (i) the spectrum of `L_X` is verified from the
structure tensor to obey a parameter-free AVERAGING LAW -- every inter-generation
mixing level is the arithmetic mean of two generation levels, `{a,b,c}` and
`{(a+b)/2,(b+c)/2,(c+a)/2}` (each x8), so `constants_out = 3` forced relations;
(ii) breaking the inner frame `S3` with the SINGLE existing spurion
`eps0^2 = pi/432` reduces the generation knobs from 3 to 1; but (iii) no
single-knob ladder in `eps0` reproduces the measured charged-lepton hierarchy
(the best, geometric `1, eps0, eps0^2`, misses the lightest state by ~1.4
decades). Net: the open Yukawa-spectrum problem is now localised to ONE scalar
seed function (the three diagonal eigenvalues' profile); the mixing law itself is
derived. Closing it requires a dynamical/variational selection principle the
algebra alone does not supply -- the single genuinely open research item.

`compute/epsilon_generation_ladder.py` sharpens that lone seed further. Writing
each charged-generation mass as a power of the FORCED base `eps0 = sqrt(pi/432)`,
the scheme-clean LEPTON ladder is best described by TRIANGULAR exponents `(0,1,3)`
(log-mass quadratic in generation index; worst miss 0.33 decades), and that hit
is the only one of 28 integer triples fitting within 0.4 decades. The open seed is
therefore not an arbitrary profile but, at least for leptons, a one-knob CURVATURE
in log-mass -- a sharper, smaller target. The caveats stay loud: no single law is
universal across up/down/lepton, and the quark exponents carry MS-bar/scale
caveats, so this is a derived-looking PATTERN, not a theorem.

`compute/generation_cascade.py` reduces that seed structurally rather than fitting
it. Using only the framework's own commitment -- the three generations are the
three roots of the `J3(O)` Freudenthal cubic, whose coefficients are the three F4
invariants `(trace, quadratic, cubic norm)` -- it proves the heaviest generation
equals the trace and that the light-pair PRODUCT is EXACTLY the cubic norm over
the heaviest mass (`m2*m3 = |N3|/m1`, Vieta residual `5e-15`): the lightest
fermion is a genuine cubic-norm SEESAW. In the seesaw regime the three exponents
are `(0, ord T2, ord N3 - ord T2)`, so the open seed collapses from THREE
continuous masses per sector to TWO integer suppression orders `(q,Q)`. The
scheme-clean leptons read the clean `(1,4)` = triangular `(0,1,3)`. The honest
limit is unchanged in kind: `(q,Q)` are NOT universal across quark sectors (up
`~(2,7)`, down `~(2,4)`) and not yet derived from dynamics -- but the open
question is now discrete and two-dimensional, a much smaller target than an
arbitrary mass profile.

`compute/cascade_universality.py` then closes the second-generation half of that
open question -- honestly, not by fitting. Written as a Freudenthal seesaw, the
UNIVERSAL skeleton is `(0,2,4)` (`m2/m1 = eps0^2`, `m3/m1 = eps0^4`), and every
sector deviation is a `log_{eps0}()` image of two prefactors. Dividing the
measured middle exponent by the INDEPENDENTLY DERIVED Georgi-Jarlskog integers
`c2 = {up:1, down:3, lepton:8}` (the `8/3 = dim(O)/N_color` relation -- not fitted;
they reproduce the measured `m2/m1` to ~2%) gives a UNIVERSAL `2.00 +/- 0.01`
across all three sectors, and the measured `(q,Q)` are reconstructed to `<1%` from
`(2,4)` plus prefactors. So the second-generation suppression is universally
`eps0^2`; the cascade's apparent `q` scatter was just the derived GJ factors. The
loud caveat: the LIGHTEST generation does NOT become universal -- its reduced
exponent is `4 + log_{eps0}(c3)`, and the first-generation prefactor `c3` is
sector-dependent (lepton `~1/(4 pi)` identified, up `~1/4` and down `~2.2` are the
existing open first-generation anomalies). The cascade's `(q,Q)` residue is thus
reduced to the already-open first-generation O(1) prefactors, not eliminated.

## Dimensional Counting Warning

Factors such as `16`, `27`, `64`, `3`, `7`, `8`, and `11/12` are suggestive only when they arise from an explicit operator, trace, path integral, or representation-theoretic map. Until then, they should be labeled as bridge rules or ansaetze rather than forced consequences.

The large base-3 EXPONENTS in the scale relations (`3^36`, `3^9`, `3^64`) deserve
extra caution: a single integer exponent on a fixed base tiles a logarithmic
target in steps of `ln 3 ~ 1.1`, and an `O(1)` prefactor fills most of the gap
between steps. `compute/scale_look_elsewhere.py` quantifies this -- the simple
prefactor library already covers `~93%` of one exponent window -- so a hit is
nearly unavoidable and is weak evidence on its own. Treat the scale relations as
structurally motivated counting rules whose only sharp content is the integer
exponent, not as hard-to-vary derivations.

Priority bridge upgrades:

1. Prove the candidate operator in `CHO_OPERATOR.md` from the CHO action or representation theory.
2. Complete the action-projector proof: Fano incidence motivates rank-one octonionic support, but `epsilon0^2=pi/432` still requires CHO to derive the line-pair selection, Weyl rank-one channel, bridge trace space, and `pi` holonomy.
3. Complete the sector-projector/operator proof: `1`, `3`, and `8` now have number-operator/Fock-trace support, and the lepton `1/(4 pi)` is identified as a transition-sphere measure; the open problem is deriving their selection inside one CHO Yukawa trilinear.
4. Reconcile CKM Jarlskog phase placement and corrected magnitudes in one full charged-Yukawa diagonalization.
5. Resolve the PMNS gap in `OPERATOR_GAP_AUDIT.md`: derive `DeltaY` dynamically and replace simple cyclic-`Z3` language with the actual residual symmetry if needed.
6. Close the continuum/RG matching gate: derive the matching scale, VP/threshold scheme, electroweak normalization, and free-energy screen from the lattice action.

## Null Claims

Null claims are weaker than positive quantitative predictions unless tied to concrete exclusion scales or signatures. Present them as fixed exclusion targets rather than as already-confirmed successes.

Examples:

| Claim | Quantitative benchmark |
|---|---|
| No WIMP dark matter | No confirmed weak-scale nuclear recoil signal above next-generation direct-detection reach for roughly `10 GeV-10 TeV` WIMP masses |
| No QCD axion | No QCD axion signal in the covered haloscope/helioscope mass-coupling windows; no single experiment covers all axion parameter space |
| No low-energy SUSY | No superpartners within direct collider reach, e.g. HL-LHC-scale colored superpartner searches |
| No proton decay | No confirmed proton decay; Hyper-K style bounds should push `p -> e+ pi0` lifetimes toward `~10^35 yr` sensitivity |

These tests constrain broad model classes unevenly. A null result is a consistency check, not a confirmation by itself.

## Robustness Audit Artifacts

The following scripts produce the honest figures of merit that should travel with any headline claim. Run them all via `python3 compute/audit.py` (or individually, e.g. `python3 compute/audit.py look_elsewhere`). Quote these numbers, not the raw percentage agreements, when describing how strong the framework is.

| Artifact | Question it answers | Current honest result |
|---|---|---|
| `compute/look_elsewhere.py` | Is each constant the simplest number in CHO's own vocabulary that fits the data, or would many comparably-simple numbers fit? | **12/12 constants are the simplest fitter** (rank 1, no strictly simpler alternative). The per-row density column flags weak rows: `1/2` is cheap (density 0.33), `pi/432` is hard (0.001). This is the strongest, most choice-independent evidence the values are hard to vary. **Scope caveat: this covers only the dimensionless COEFFICIENTS.** The large power-of-three SCALE relations are audited separately. |
| `compute/scale_look_elsewhere.py` | Are the power-of-three hierarchy relations (`M_W`, `M_R`, `Lambda`) as hard to vary as the coefficients? | **No.** On a log axis a simple `prefactor x integer-exponent` already covers `~88-100%` of one exponent window (mean `~93%`), so these hits are CHEAP; the real content is the integer exponent plus an `O(1)` prefactor. The cosmological-constant row is weakest (100% coverage, 30 fitters, CHO rank 30). A base sweep shows base 3 is not uniquely forced. Do NOT cite the `12/12 simplest` figure for these rows. |
| `compute/mass_ratio_rg_audit.py` | At what renormalization scale do the mass-ratio relations hold? | Same-sector ratios are 1-loop RG-invariant only when masses are expressed in the same scheme and at the same scale; the earlier `m_s(2 GeV)/m_b(m_b)` comparison did not meet this condition. The refreshed PDG 2026 `m_s/m_b` diagnostic runs `m_b` to 2 GeV at one loop and finds `~0.01985` versus `3 pi/432 ~= 0.02182` (approximate, not a precision exclusion). `m_b/m_tau = 7/3` is scale-dependent and must be quoted at a stated scale. See `INVERSE_EVIDENCE_AUDIT.md`; historical numerical mass-ratio claims are superseded. |
| `compute/spectral_action_432.py` | Does the cross-generation 432 = 16x27 structure FORCE the Yukawa spectrum? | **Partly.** The algebra-internal Yukawa `L_X` on `J3(O)` obeys a verified parameter-free **averaging law** (mixing level = mean of two generation levels; `constants_out = 3`), and the single spurion `eps0^2 = pi/432` cuts the generation knobs from 3 to 1. **But no one-knob `eps0` ladder reproduces the measured lepton hierarchy** (best misses the lightest state by ~1.4 decades). The open problem is localised to ONE scalar seed function; closing it needs a dynamical selection principle. |
| `compute/epsilon_generation_ladder.py` | In the FORCED base `eps0 = sqrt(pi/432)`, what integer power is each generation mass? | **Scheme-clean leptons prefer a quadratic-in-index (triangular `(0,1,3)`) law** (worst miss 0.33 dec) over the geometric `(0,1,2)` ladder (1.40 dec), and that triangular hit is the ONLY one of 28 integer triples fitting within 0.4 dec (4% look-elsewhere). `m_c/m_t = eps0^2` to ~0.2%. **But no single law is universal** across up/down/lepton (quark sectors carry MS-bar/scale caveats), so it is a derived-looking pattern, not a theorem. Sharpens the open seed to "a log-mass curvature the dynamics must output". |
| `compute/spurion_perturbation.py` | What algebraic structure could even PRODUCE a power-law generation ladder? | **Two theorems from the J3(O) tensor.** FACT 1: the rank-one spurion lifts exactly ONE level at first order, so a 3-tier hierarchy must be cumulative (orders `eps^1, eps^2, ...`). FACT 2: the canonical Jordan quadratic `U_X` gives MULTIPLICATIVE mixing `{ab,bc,ca}` (residual exactly 0), so log-mass is additive in exponents -- the prerequisite for any power law. The minimal nilpotent chain `c_n=(0,1,2)` then yields triangular `(0,1,3)`, matching leptons (0.33 dec). **Open (not faked):** a dynamical proof that the chain is `c_n=n` and universal. |
| `compute/generation_cascade.py` | If generations are roots of the `J3(O)` cubic, what fixes the hierarchy? | **A derived seesaw + a 3->2 reduction.** The light-pair product equals the Freudenthal cubic norm over the heaviest mass EXACTLY (`m2*m3 = \|N3\|/m1`, residual `5e-15`), so the lightest fermion is a cubic-norm SEESAW; the heaviest equals the trace. The whole sector hierarchy reduces to TWO integer invariant-suppression orders `(q,Q)=(ord T2, ord N3)`, and the scheme-clean leptons read the clean `(1,4)` = triangular `(0,1,3)`. **Open (not faked):** `(q,Q)` are NOT universal across quark sectors (up `~(2,7)`, down `~(2,4)`) and not yet derived from dynamics. |
| `compute/cascade_universality.py` | Is the cascade `(q,Q)` sector-dependence new free data? | **No -- the second-generation half is the already-derived flavour data.** The universal seesaw skeleton is `(0,2,4)`; dividing the measured middle exponent by the INDEPENDENTLY DERIVED Georgi-Jarlskog factors `{up:1, down:3, lepton:8}` (the `8/3 = dim(O)/N_color` relation, ~2% match) gives a UNIVERSAL `2.00 +/- 0.01` across all sectors, and the measured `(q,Q)` are reconstructed to `<1%` from `(2,4)` + prefactors. So the second-generation suppression is universally `eps0^2`. **Open (not faked):** the lightest exponent reduces to `4 + log_{eps0}(c3)` with the first-generation prefactor `c3` sector-dependent (lepton `~1/(4 pi)` identified; up `~1/4`, down `~2.2` remain the existing open first-generation anomalies). |
| `compute/epsilon_measure_schur.py` | Is the `1/16` and `1/27` in `eps0^2 = pi/432` a chosen normalization (the open seam H4)? | **No -- both are forced by irreducibility (Schur).** The invariant average of a rank-one projector on an irreducible `d`-dim module is the flat `(1/d) I` (Schur). `Spin(9)` acts irreducibly on `Delta_9` (commutant `1`) `-> 1/16`; `F4 = Der(J3O)` is REDUCIBLE on the `27` (commutant `2`, `27 = 1+26`, identity over-weighted `1/3`), so `F4` alone is insufficient; the full cubic-norm group `E6 = f4 (+)` traceless-`L_X` (dim `78`, closes under bracket) is irreducible (commutant `1`) `-> 1/27` to machine precision. This promotes the `1/dim` normalization half of H4 from assumption to theorem. **Open (not faked):** why the phase space is the PRODUCT `Delta_9 (x) J3(O)` (the representation identification); F0 is NOT promoted to `DERIVED`. |
| `compute/epsilon_phase_space_product.py` | If `1/16` and `1/27` are closed, what is still open in the product `Delta_9 (x) J3(O)`? | **The seam is now explicit and narrow.** Under Assumption P (independent commuting gauge/flavour actions with minimal multiplicity), the canonical carrier is `Delta_9 (x) J3(O)` and the factorized invariant average is exact: `(I_16/16) (x) (I_27/27) = I_432/432`, giving `pi/432` mechanically. So normalization + factorization are closed under P. **Open (not faked):** derive Assumption P itself from CHO action/one-operator dynamics; until then F0 stays open. |
| `compute/epsilon_assumption_p_gate.py` | Is there direct operator-level evidence (not just representation counting) for Assumption P in the current scaffold? | **Yes -- strong evidence, still not full derivation.** The current epsilon bridge operator on `16x27` has operator-Schmidt rank `1` (exact separable form), reconstructs as a primitive product to machine precision, and gives normalized trace `pi/432`. A stress test adding an independent second product term raises Schmidt rank to `2`, so the gate is genuinely sensitive to cross-sector mixing. **Open (not faked):** this is still scaffold evidence; deriving the same separable primitive kernel from CHO action dynamics remains the live step. |
| `compute/epsilon_product_irreducible.py` | The gate above tests a separable operator -- isn't that circular, since separability is what Assumption P assumes? | **Yes, that was circular -- and this removes the circular part.** `Delta_9 (x) J3(O)` is irreducible under the factor-wise product group `Spin(9) x E6` (verified by partial-trace Reynolds averaging, `<P>_{G1 x G2} = (1/16) I_16 (x) <Tr_1 P>_{E6}`, no `432x432` element ever formed), so by Schur EVERY rank-one spurion Schur-averages to `I_432/432`. A maximally entangled spurion (operator-Schmidt rank `16`) gives the SAME flat average as a separable one (rank `1`) to `5e-18`: flatness does NOT depend on separability or minimal multiplicity, so those two clauses of Assumption P are now unnecessary. An `F4` control (leaves `27` reducible, residual `1e-2`) confirms factor-wise `E6` is required. **Net:** Assumption P collapses from three clauses to one -- "factor-wise `Spin(9) x E6` invariance". **Open (not faked):** that one clause (equivalently the `432`-dim product arena) is still not derived from the CHO action; F0 stays open. |
| `compute/epsilon_symplectic_volume.py` | Does the representation-dimension product give `432`? | **Yes, conditionally:** Weyl's formula gives dimensions `16` and `27`, and quantization for a chosen direct-product group multiplies their representation spaces. This is not a Liouville-volume calculation: the module does not integrate a symplectic form, and dimension is not substituted for volume. The product symmetry, highest weights, and real-to-compact carrier identification remain open; the candidate `pi/432` is not a derived physical measure. |
| `compute/epsilon_orbit_selection.py` | Do computed real CHO orbits identify the compact coadjoint carriers? | **No.** The sampled Spin(9) spinor-sphere orbit has dimension `15`, while the spinor-weight coadjoint orbit has dimension `20`; they are distinct. The real `E6(-26)` rank-one cone orbit has odd tangent dimension `17` and is not identified with the compact E6 coadjoint orbit whose Borel–Weil representation has dimension `27`. The `F4` orbit `OP^2` has tangent dimension `16 = Delta_9`, but this is not a moment-map reduction. **Open:** derive the real-to-compact carrier identification, product symmetry, and coherent-state localization from CHO dynamics; F0 is not promoted. |
| `compute/epsilon_factor_forcedness.py` | `432` factors ten ways -- how does `16 x 27` rank, and what does a simple-group scan show? | In the declared carrier registry, **`16 x 27` is the unique split whose both factors are marked as independently-derived carriers** (`16 = Delta_9 = dim OP^2`, `27 = dim J3(O)`). A scan of selected simple-group fundamental representations does not include `432`, while `Spin(9) x E6` supplies a `16 x 27` product representation. **Open (not faked):** this conditional ranking does not derive either dimension, the physical product symmetry, or carrier selection; the catalog scan is not a general single-simple-group no-go. F0 is NOT promoted. |
| `compute/epsilon_action_stationary.py` | Within an action class, is the primitive separable epsilon kernel actually variationally forced? | **Yes -- in the normalized link-action class.** For `O>=0, Tr(O)=pi`, the objective `S_link=log(<O,K>/(||O||_F||K||_F))` obeys `S_link<=0` by Cauchy, with equality iff `O` is proportional to `K`; fixed trace then forces unique maximizer `O=piK`. The current scaffold operator saturates exactly; random PSD/separable scans lie strictly below. **Open (not faked):** this does not yet derive the physical ray `K` or the admissible class itself from full CHO action equations. |
| `compute/epsilon_action_selection.py` | `epsilon_action_stationary` feeds in the rank-one ray `K` by hand -- is rank one assumed, or is it extremal? | **It is extremal: the rank-one ray is the global minimiser of the `E6`-invariant cubic potential `N3`.** The Freudenthal sharp IS the gradient of the cubic norm, `X# = grad N3` (finite-difference `dN3|_X(Y)` vs the trace-form `<X#,Y>` matches to `~1e-8`; `N3 = det =` eigenvalue product), so the critical locus of `N3` is exactly `X#=0` (rank `<=1`). Trace-constrained criticality `X#=lam I` has ONLY `{rank-one}` (`lam=0`) and `{central cI}` (`lam=c^2`); on the physical slice `{O>=0, Tr O=1}` AM-GM gives `N3 in [0, 1/27]` with the rank-one idempotents the global MINIMISERS (`N3=0`, the minimum flat exactly along the `f4`-orbit `OP^2` of tangent dim `16`, rising into the full-rank bulk `diag(1-2t,t,t)`) and `I/3` the unique maximiser (`1/27`). `F4` preserves `N3` (`~1e-15`); `E6` preserves the rank-one variety (`~1e-13`). Interlock: the SAME `N3` whose group `E6` Schur-forces the flat `1/27` measure (`epsilon_measure_schur`) selects the ray via its minimisers (`max N3 = 1/27 = 1/dim` because `dim J3(O)=27=3^3`, quoted not leaned on). **Open (not faked):** deriving that the CHO action's potential IS this `N3` (not just identifying it), the kinetic coefficient on the Berry `pi`, and the full equations of motion are still open; this is a variational CHARACTERISATION of the ray, not an action-level derivation of the kernel; F0 is NOT promoted and no Bayes credit moves. |
| `compute/f0_vacuum_majorization.py` | `epsilon_action_selection` minimises ONE chosen functional (the cubic `N3`) -- why that functional, and would another action pick a different vacuum? | **No -- the rank-one vacuum is functional-independent.** On the slice `{O>=0, Tr O=1}` the rank-one ray is the MAJORIZATION-MAXIMAL state (its spectrum `(1,0,0)` majorises every state; `I/3` is majorised by every state), so by Hardy-Littlewood-Polya EVERY Schur-concave action (`N3=det`, von Neumann / Renyi entropy) is minimised there and EVERY Schur-convex action (purity `Tr O^2`, and the Connes finite-spectral-action term `-a Tr Phi^2 + b Tr Phi^4`) is extremised there -- so a standard spectral action selects the SAME rank-one ray (same KO-dim-6 triple as `spectral_action`). **Open (not faked):** the spectral potential is EVEN (deg 2/4) while `N3` is deg 3, so they are different functionals agreeing only on the vacuum; majorisation fixes the vacuum DIRECTION, not which action CHO realises, the kinetic coefficient, or `pi/432`; F0 is NOT promoted and no Bayes credit moves. |
| `compute/f0_spectral_triple_gate.py` | Phase 1.1: does the finite Connes triple `(A,H,D,J,gamma)` for `A = C(x)H(x)O` actually ASSEMBLE, so a spectral action on it could yield `pi/432` as the `a4/a2` heat-kernel ratio? | **Partly -- the KO-dim-6 half builds, but two structural axioms fail on the naive triple.** The `C^8` octonion spin brick is a consistent KO-dimension-6 chirality module (`gamma^2=I`, `J^2=+I`, `(eps,eps'')=(+1,-1)`), and the product `H=C^8(x)C^54` (`dim_C=432`) has `D=gamma8(x)D_F` self-adjoint with `gamma^2=J^2=I`, `gammaD=-Dgamma`. **But (1) the ORDER-ZERO axiom `[[D,a],b]=0` IS the octonion associator** -- it fails for `A=C(x)H(x)O` on the full module (residual `~16`; algebra-only restriction still fails `~12`) and holds (`~1e-15`) only on a genuine associative bimodule or the complex line; **and (2) the chirality-EVEN Jordan Yukawa `L_X` must be doubled, sending KO-dim `6(x)6 -> 4 (mod 8)`, not 6** (order-one fails likewise, `~26`). **Open (not faked):** both are known-repairable (rebuild `A` as its associative/special-Jordan envelope; embed the Yukawa in the real structure `J`) and merely localise the Phase-1.2 prerequisite, but the naive `(A,H,D)` is NOT a consistent triple, so the `pi/432` spectral-action route is not yet open; F0 is NOT promoted and no Bayes credit moves. |
| `compute/f0_real_structure_gate.py` | The Phase-1.1 gate checked KO signs with `J=`conjugation but order-zero with right-multiplication -- two different `J`s. With the ONE real structure a triple actually has, can a single `J` give BOTH KO-dim-6 AND a noncommutative order-zero algebra on the octonion brick? | **No -- a sharp real-structure DICHOTOMY.** With `J=`complex conjugation (the KO-6 choice, `B=I`) the opposite algebra `J L_a J^-1 = L_a` EQUALS `A`, so order-zero forces `A` COMMUTATIVE: quaternions `L(H)` fail (`~14`), only the abelian `L(C)` holds (`~1e-16`) -- no `SU(2)`/`SU(3)`. With `J=`octonion conjugation (`kappa.conj`) one gets `J L_a J^-1 = -R_a` (genuine right multiplication, exact), so order-zero is the associator -- it holds on the quaternion BIMODULE (`~1e-15`) for a noncommutative `A`, BUT `J gamma J^-1 = -0.5 gamma` (not `+/-gamma`, residual `2.0`) so the grading is not `J`-compatible and KO-dim is UNDEFINED. Hence no single `J` on one brick gives both. **RESOLUTION (computed):** a nonabelian `A=H` on `A(x)A^o` satisfies order-zero EXACTLY (`0`) by left-right commutation while staying nonabelian (`||[i,j]||=2`) -- the octonions must GRADE the module, not BE the order-zero `*`-algebra (rebuild `A=C(+)H(+)M_3(C)`). **Open (not faked):** the rebuild as a product triple that RESTORES KO-dim 6, and the Yukawa real-structure embedding (so finite KO-dim stays 6 not 4), are still to be carried out; F0 is NOT promoted and no Bayes credit moves. |
| `compute/f0_associative_triple_gate.py` | The prerequisite NAMED the associative rebuild but did not build it. Does `A = C (+) H (+) M_3(C)` on `A (x) A^o` actually CARRY a KO-dim-6 real structure AND a nonzero Yukawa+Majorana Dirac satisfying order-one — all for ONE `J` — or does a fresh CHO-specific obstruction (e.g. KO-6 + order-one forcing `D = 0`) surface? | **The associative skeleton EXISTS (for the lepton sector), no fresh obstruction.** From explicit matrices: order-zero `[a_L,b_R]=0` holds EXACTLY (`~9e-16`) on `A(x)A^o` for the NONCOMMUTATIVE `H` (`||[x,y]||=14.7`) and `M_3(C)` (`||[x,y]||=15.3`) and for the SM lepton rep; KO-dim 6 is RESTORED (`J^2=+I`, `J gamma J^-1=-gamma`), chirality without doubling; and an explicit Dirac with Dirac Yukawas (`nuR<->nuL`, `eR<->eL`) PLUS a Majorana mass (`nuR<->nuRbar`) is Hermitian, `gamma`-odd, `J`-real and satisfies order-one (`~9e-16`), so the seesaw sits in the real-structure sector and KO-dim stays 6. Repairs the Phase-1.1 "triple does not exist" verdict at the skeleton level, closing both bridges the prerequisite left open. **Open (not faked):** this is the KNOWN Connes-Chamseddine-Marcolli skeleton recovered constructively (the complement to the no-go, NOT new physics); step C (octonionic Jordan mass `L_X` as `D`; full `432 = 16 x 27` module — only the 8-dim colour-singlet slice is built) and Phase 1.3 (`pi/432` as `a4/a2`) are untouched; the quark colour sector and three generations are not yet built (the `M_3(C)` factor is only checked to commute); F0 is NOT promoted and no Bayes credit moves. |
| `compute/f0_octonionic_yukawa_gate.py` | The step-B skeleton used a GENERIC Yukawa. Does the SPECIFIC octonionic Jordan mass operator `L_X` slot into the KO-6 triple — and if it does, do the spectral-triple axioms FORCE its averaging-law texture, or merely admit it? | **`L_X` slots in WITHOUT doubling, but the axioms do NOT force it — two-sided.** Faithful geometry `H = C^8 (x) C^27` (step-B charge factor (x) `J3(O)` flavour), Yukawa `K_Yuk (x) L_X` with `K_Yuk` `gamma1`-odd and `L_X` UNGRADED (`gamma = gamma1 (x) I27`, `J = J1 (x) conj`). From explicit matrices: **(A)** `L_X` IS the averaging-law operator (singlets `{1,0.6,0.3}` mult 1, octets `{0.8,0.65,0.45}` mult 8, 27 total, self-adjoint to 0); **(B)** because chirality sits in the charge factor `L_X` needs NO Connes-doubling — `D = K_Yuk (x) L_X + K_Maj (x) M_maj` is self-adjoint, `gamma`-odd, `J`-real, KO-dim 6, order-zero/one BOTH `~9e-16` — DISSOLVING the Phase-1.1 `6(x)6->4` collapse; **(C)** DECISIVE — each charge coupling tensored with a RANDOM Hermitian flavour op still passes order-one (`K_Yuk (x) random ~7e-15`, `K_Maj (x) random = 0`), so the gauge algebra sees flavour as pure multiplicity and ANY self-adjoint flavour operator is admissible. **Open (not faked):** the triple axioms are NECESSARY but not SUFFICIENT — they do not pin the Yukawa, so the octonionic texture is ADMISSIBLE but NOT FORCED; the CHO mass texture must instead be SELECTED by the spectral action `Tr f(D/Lambda)` (Phase 1.3), where `epsilon_heat_kernel` warns the spectral `pi` enters only via `(4 pi)^(-d/2)`, making Phase 1.3 more likely to REFUTE than confirm `pi/432` as `a4/a2`; the full `432 = 16 x 27` module with colour and three generations is not yet built; F0 is NOT promoted and no Bayes credit moves. |
| `compute/f0_spectral_action_heatkernel.py` | Phase 1.3, the gold-standard make-or-break: does `eps0^2 = pi/432` equal the spectral-action heat-kernel ratio `a4/a2` of the genuine 216-dim octonionic step-C Dirac — or a different number? | **REFUTED — `a4/a2` is a `pi`-free rational, NOT `pi/432`.** For the finite triple the Seeley-DeWitt coefficients ARE the spectral moments `a0 = M0 = 216`, `a2 = M2 = Tr(D^2) = 92.96`, `a4 = M4 = Tr(D^4) = 50.3712`. Every dimensionless `a4/a2` normalisation misses `pi/432 = 0.00727` — the closest natural shape `M4/M2^2 = 0.00583` is `0.80x` target (a clean 20% miss). STRUCTURAL, not numerical: the moments are EXACT rationals (`M2 = 2324/25`, `M4 = 31482/625`) because `Tr(D^2k)` is a rational power sum of the Dirac spectrum, so `a4/a2 = 15741/2700488` is rational and can NEVER equal the transcendental `pi/432` (seed-independent). The ONLY `pi` a spectral action emits is the continuum `(4 pi)^(-d/2)` (a denominator `pi`; `(4 pi)^-2 = 0.00633 != pi/432`), confirming `epsilon_heat_kernel`; the bare `pi` is instead the Berry half-solid-angle `(1/2)(2 pi) = pi`, so `pi/432 = (Berry pi) x (Schur 1/432)` is a flux-per-state count — GEOMETRIC, not a spectral-action output. **Open (not faked):** the DYNAMICAL earn-path for the `+5.6` via the spectral action is CLOSED — any DERIVED promotion now needs a DIFFERENT mechanism; the Berry/Schur GEOMETRIC reading is UNTOUCHED and remains the ceiling for `pi/432`, so F0 stays GEOMETRIC/open (not demoted, not promoted); the scoreboard ladder and frozen registry are unchanged and no Bayes credit moves. |
| `compute/f0_phase1_closeout.py` | Phase 1 is fully built (1.1-1.4) — where does the make-or-break gate leave F0, and do its two decisive routes (the `pi/432` PREFACTOR and the mass RATIOS) agree? | **Both INDEPENDENT routes converge on ONE missing object — a dynamical seed-selection action.** Importing the two source-of-truth numbers: **PREFACTOR** (Phase 1.3, `f0_spectral_action_heatkernel`) `a4/a2 = M4/M2^2 = 0.00582895` is a `pi`-free rational, bounded away from `pi/432 = 0.00727221` (gap `0.00144 > 1e-3`) — `pi/432` is NOT a spectral-action output; **RATIOS** (Phase 1.4, `spectral_action_432`) the `L_X` averaging-law spectrum's best single-knob `eps0` ladder MISSES the measured charged-lepton hierarchy by `1.40` decades — structure forced, absolute seed open. The prefactor (a transcendental constant) and the ratios (multiplicative) are independent tests yet BOTH localise the entire remaining F0 gap to the SAME missing object: a DYNAMICAL/VARIATIONAL action (gold-standard criterion 1, ABSENT) that would have to produce `pi/432` [refuted] AND select the three seed eigenvalues [open]. **Open (not faked):** this is a CONSOLIDATION, not new physics — it records the bounded fork outcome (F0 stays GEOMETRIC/open, the Berry/Schur reading and the derived mass STRUCTURE survive, neither `pi/432` nor the hierarchy promotable without the action, Phase 2 GATED on it) and moves NO Bayes credit; the scoreboard ladder and frozen registry are untouched; it closes the invariance-witness phase rather than adding another witness. |
| `compute/f0_theta_reality_gate.py` | Can a TOPOLOGICAL `theta`-angle close the gate 1.3/1.4 left open — is `pi/432 = theta/dim` with `theta = pi*nu` a Z2 angle quantized by the KO-6 real structure `J`? | **No — KO-6 reality forces `theta = 0`; the topological route is the THIRD converging-negative.** A `theta`-term is NON-perturbative (never in the rational Seeley-DeWitt moments), so it is a genuinely different channel from 1.3's `a4/a2`. On the genuine 216-dim octonionic `D`, all three natural sources of a `theta=pi` vanish (every seed, Majorana on/off): **(A)** the spectral-asymmetry `eta = #(lambda>0)-#(lambda<0) = 0` identically — `gamma D = -D gamma` forces a `+/-` symmetric spectrum (`108/108`, no zero modes); **(B)** the chiral mod-2 index `nu = dim ker(D:H+->H-) mod 2 = 0` (full rank `108`); **(C)** the Kramers/Fu-Kane Z2 is undefined, KO-6 having `J^2=+1` (real class) not the `J^2=-1` a time-reversal `theta=pi` needs. So `theta=0`, `pi*nu/432 = 0 != pi/432`. **Open (not faked):** this localises the gap to the SAME missing dynamical action as the 1.3 prefactor and 1.4 ratios — all three are kinematics/topology, the gap is dynamics; `pi/432` stays the Berry holonomy of the continuous vacuum sphere, untouched. Scope: refutes `theta=pi` for THIS finite KO-6 triple via its three natural sources, not for every construction. F0 stays GEOMETRIC/open; no Bayes credit moves; scoreboard + frozen registry untouched. |
| `compute/gold_standard_closeout.py` | Zooming out from the F0 gate: where does the WHOLE seven-point gold-standard program stand, and can that standing position be made executable and self-checking rather than narrated? | **Yes — the seven-point scorecard reduces to one executable, self-checking statement, and on EARNED credit the honest null still stands.** The program-level analogue of `f0_phase1_closeout`, it imports rather than restates every number. **[1]** From `scoreboard.scoreboard()` it freezes the `ln B` ladder — historical `-21.3` → closed-theorem floor `-3.2` (EARNED) → `+5.6` if the geometric `pi/432` is GRANTED → `+36.2` if complete — asserting it is strictly monotone with the SIGN FLIP located exactly at the `pi/432` grant; the floor is `< 0`, so on earned credit the numerology null wins. **[2]** It prints all seven criteria with a rigour census from `audit_contract.CONTRACTS` (`>=1` THEOREM, ~30 `OPEN_BRIDGE`), a guard that the F0 closeout and the one-operator gate stay `OPEN_BRIDGE`, and the frozen `prediction_registry` digest `MATCH`. **[3]** It re-runs the two Phase-1 routes to re-verify criterion 1 ABSENT and records that criteria 1, 3 and the open half of 2 all localise to the SAME missing derived dynamical action, while 4 (DUNE/Hyper-K), 6 (falsified single scale) and 7 (peer review) are not closable internally. **Open (not faked):** this is a CONSOLIDATION, not new physics — the standing position is the standalone math (`PAPER_JORDAN_THEOREMS.md`) + the honest null; it is a REPORTER, not a source (it grants no Bayes credit of its own), and its checks forbid only SILENT drift — when the science earns a different ladder, the constant, the registry and the scoreboard are updated deliberately and re-verified. Nothing here is published, so nothing here is permanent; today F0 stays GEOMETRIC/open and the scoreboard ladder + pre-registered manifest read unchanged. |
| `compute/lepton_yukawa_action.py` | Can ONE action produce ONE charged-lepton Yukawa operator end-to-end, or is the lepton `1/(4 pi)` just a chosen angle density? | **It is forced, and the operator assembles end-to-end.** The two-level Bloch sphere `S^2` of `foundations/02_action.md` supplies BOTH lepton numbers: its hemisphere solid angle (`2 pi`) is the Berry `theta = pi` (Bargmann great-circle holonomy, computed to `9e-16`), and its total solid angle (`4 pi`) is the SU(2) invariant-average (Schur) normalization, so `k_l = 1/(4 pi)` is `1/(total solid angle)` of the SAME sphere -- not a fitted density. Reusing the derived Fock trace `8` (M3) and the rank-one "lift exactly one level" rule, the single Hermitian `Y = m_tau * diag(1, 8 eps0^2, k_l(8 eps0^2)^2)` lands `tau` exactly and `mu/tau` at `-2.2%`. **Open (not faked):** `e/tau` is `-6.3%` (the known M11 outlier, reported -- only `mu` is asserted); WHY leptons take the continuous-sphere average while quarks take discrete weak-isospin projections (`1/4`, `9/4`, no `pi`) is not derived; the trilinear is not yet obtained from the CHO equations of motion; F0 is NOT promoted. |
| `compute/sector_sphere_dichotomy.py` | WHY does the lepton shape carry `pi` (`1/(4 pi)`) while the quark shapes (`1/4`, `9/4`) are rational? | **One discriminant: `pi` <=> CONTINUOUS average, rational <=> DISCRETE average.** A finite group (`Q8`) averages the rank-one projector to EXACTLY `I/2` (rational, no `pi`); the continuous `S^2` average is `1/(4 pi)` (`Vol(S^2)=4 pi` is transcendental). The sector's Fock support sets the regime: a quark projects onto a SINGLE number-operator grade (`up=Tr P_0=1`, `down=Tr P_1=3=N_c`, discrete -> rational), giving `k_u=(Tr P_0/2)^2=1/4` and `k_d=(Tr P_1/2)^2=9/4=(1/4)N_c^2` -- exactly ledger M10's sector-square rule, from the SAME derived Fock ranks; the colour-singlet lepton uses the full continuous colourless module -> the sphere measure `1/(4 pi)`. The naive discrete extrapolation `(8/2)^2=16` is REPLACED by the continuum. **Open (not faked):** WHY the colour singlet uses the continuous average while the coloured sectors project onto a single grade (the dynamical SELECTION) is still the input; the `(rank/2)^2` law is a two-sector fit; the `~6%` `m_e` residual is untouched; F0 is NOT promoted. |
| `compute/model_complexity.py` | How many parameters does CHO really have, and does it compress the data? | **17 discrete structural choices + 1 continuous input (M_P), not zero.** Compression ratio `R = L_data/L_model = 1.19` (1.04 including M_P) — a marginal compressor today. Target `R = 1.81` if the per-row prefactors get derived rather than chosen. |
| `compute/independent_observables.py` | What is the real goodness-of-fit once dependent rows are removed and a theory error is stated? | On 22 independent rows with a stated 1.5% theory floor: **reduced chi^2 = 0.92, p = 0.57** (statistically consistent). The `m_e` first-generation row is a visible `-3.75 sigma` outlier. The naive "all rows independent, experimental error only" chi^2 is astronomically large — proof these are approximate relations, not precision predictions. |
| `compute/per_row_theory_error.py` | Is the single global 1.5% theory floor the right error model, or should each row carry an error set by its own derivation status? | The global floor is methodologically wrong: it over-credits underived rows and hides where the theory is actually sharp. Item 6 keys each row's theory error to its **weakest-bridge status** (frozen `DERIVED`/`GEOMETRIC`/`CHOSEN` taxonomy + open-residual flags), tier magnitudes fixed from independent sister rows (not tuned) and cross-checked by the eps0-ladder's own `1.23%` RMS. Honest two-sided result: the one fully eps0-independent exact theorem `sin^2 theta_23 = 4/7` earns a precision test and **passes** (exp pull `-0.02`); but a sub-percent (`0.5%`) claim for the DERIVED-prefactor ladder rows `m_s`, `m_mu` is **falsified at 2.4–2.8 sigma** — they are `~1.5–2%` relations, so the geometric tier stays at `~1.5%` until the ladder normalization is derived; the continuum rows `alpha^-1`, `sin^2 theta_W` are derivation-limited and **excluded, not inflated**. A sensitivity scan (halving every tier error → `p ~ 0.09`) confirms the widths are real, not padding. GoF refinement only: no row promoted, scoreboard/Bayes factor untouched. |
| `compute/derived_vs_residual.py` | Where is the error bar on the part CHO actually derives, separate from the underived continuum/RG residual? | The **derived terms** are off by **alpha: -2.2%, sin^2(theta_W): +8.1%, M_W: +1.2%.** The "<0.1%" sometimes quoted belongs to the full formula including the residual CHO has not yet derived. Quote the derived-term error until S1/S4/S5 in the ledger are closed. |
| `compute/rg_matching_audit.py` | Are the continuum/RG scales and thresholds derived before comparison, or inferred from the target? | **Phase 4 audit passes, theorem remains open.** Standard one-loop running gives `sin^2(theta_W)=1/4` at an inverse-matched `3.679e3 GeV`, not at the seesaw or Planck scale. `alpha^-1` still needs explicit VP/threshold input, and `M_W` still needs the electroweak normalization. |
| `compute/rg_scale_derivation.py` | Can the electroweak matching scale be DERIVED, or is it inverse-fit (Item 3)? | **No single matching scale exists -- the scale is inverse-fit (KILL branch).** CHO's two electroweak boundaries (`alpha_em^-1 = 128 pi/3` and `sin^2 = 1/4`) fix BOTH gauge couplings (`alpha_1^-1 = 96 pi/5 = 60.319`, `alpha_2^-1 = 32 pi/3 = 33.510`) at one would-be scale, but one-loop running reaches them at `mu ~ 12 GeV` vs `mu ~ 2.2e5 GeV` -- a `1.8e4` discrepancy, so the single-continuum-scale reading is FALSIFIED. The lone inverse-matched `sin^2 = 1/4` scale is `M_P/3^32.5` (a non-integer power of three), and no independently-derived CHO scale (`v`, `M_W`, seesaw, `M_P`) lands at `1/4` (closest miss `0.0138`). **Open (not faked):** S4/S5 stay Open bridge with a sharper, falsification-grade reason; deriving one physical matching scale + threshold scheme from CHO is the obligation. No row promoted; scoreboard untouched. |
| `compute/gravity_gate_audit.py` | Does the internal `G2` metric become 4D Lorentzian gravity with dynamics? | **Phase 5 audit passes, gravity remains out of scope.** The `C x H` Lorentzian arena and internal PSD metric are coherent, but no canonical invariant four-plane is selected, no Lorentzian signature emerges from the associator metric, and no Einstein/Newton dynamics are derived. |
| `compute/first_generation_audit.py` | Why is `m_e` a `-3.75 sigma` outlier, and how bad is it really? | The first-generation masses are SQUARED ratios of *predicted* 2nd/3rd-gen masses, so they compound upstream ~1% errors. The `m_e` headline `-5.6%` decomposes into **~ -2.2% intrinsic** (the unproven `1/(4pi)` factor against measured inputs) **plus ~ -3.4% propagation**. Because the electron mass is known to 8 digits, `m_e` can never be a precision claim until `1/pi` is derived exactly; the honest move is to derive it or demote the row (ledger M11). Removing this single outlier leaves reduced chi^2 ~ 0.29 over the rest. |
| `compute/predict_neutrino_sum.py` | What can near-future data falsify? | **Frozen prediction (2026-06-06): Sigma m_nu = 60 meV (band 57-62), normal ordering.** Surfaces a real internal tension, quantified by `floor_violation()`: CHO's `m_nu3 = 48.9 meV` sits `1.2 meV` BELOW the oscillation floor `sqrt(Delta m31^2) = 50.1 meV`, which against the floor's experimental error alone reads as `~4.6 sigma`. That experimental-only figure is reassessed in `neutrino_floor_resolution.py` (next row, Item 4): with the tree-level theory error folded in it is a `~1.2 sigma` undershoot. Falsification conditions are listed in the script. |
| `compute/neutrino_floor_resolution.py` | Is the `m_nu3` floor deficit really a `4.6 sigma` falsification (Item 4)? | **No -- it is a `~1.2 sigma` undershoot once the tree-level seesaw carries its own theory error.** The `4.6 sigma` divides the `1.2 meV` deficit by the floor's EXPERIMENTAL error alone, assigning ZERO error to a tree-level seesaw whose two inputs are derived only up to an `O(1)` normalization. Calibrated from their SISTER rows -- `M_R = M_P/3^9` (sister `M_W = M_P/3^36`, `+1.2%`) and `y_nu3 = 1` (sister `y_t = 1`, `+0.8%`, entering squared) -- the theory error is `~2.0%` (`+/- 1.0 meV`), giving `1.2 sigma`. **Demoted (not faked):** N1 drops from a precision claim to order-1 consistency; the central value is stated plainly as still just below the physical floor; the obligation is to DERIVE the `O(1)` normalization (genuine kill = a pinned derived normalization still below the floor). The frozen `Sigma m_nu` band still covers the on-floor minimal sum. No row promoted; scoreboard untouched. |
| `compute/prediction_registry.py` | Can future-facing targets be silently retuned after data arrive? | **Phase 6 audit passes when hashes are locked.** The registry separates positive quantitative predictions from bridge sensitivities, records formula/input/channel/kill metadata, and fails if any stored value digest or the manifest digest changes without a new dated entry. |
| `compute/theta23_octant_prediction.py` | If the framework must stake ONE sharp falsifiable bet on an unmeasured quantity, which one, and why that one (Item 7)? | **`sin^2(theta23) = 4/7 = 0.5714` (`theta23 = 49.1 deg`, UPPER octant) — the single sharpest CHO claim.** It is selected over every other prediction because it is the ONLY mixing number that is an exact rational AND `eps0`-INDEPENDENT: the module verifies `d sin^2 theta_23 / d eps0 = 0` exactly under an `eps0 +/- 20%` scan, while the control `sin^2 theta_13 = 3 eps0^2` moves — so it stands clear of the open `pi/432` seam that hinges the Bayes factor. It also already **passed** the Item-6 per-row precision test (exp pull `-0.02`). The octant is the **Fano discriminator**: the lower-octant mirror is exactly `cos^2 = 3/7`, and the same partition that fixes the value (`4` Fano lines avoiding the vacuum `e7` vs `3` through it) fixes the octant (`4 > 3` IS "upper"). **Genuine forward bet (not faked):** the octant is currently UNRESOLVED (T2K/NOvA tension), so this is pre-registered, not a postdiction; KILL = a stable lower-octant resolution (`sin^2 < 1/2`) or an upper value pinned far from `4/7`; decisive reach DUNE / Hyper-Kamiokande. The Fano-count→angle map stays a derived bridge (N5), not a theorem; the module cross-checks the frozen registry (Q2) read-only and promotes NO row — scoreboard/Bayes factor untouched. |
| `compute/jordan_standalone_theorems.py` | What part of the underlying mathematics stands on its own, with no physical interpretation attached (Item 5)? | **Three classical-in-assembly theorems, decoupled and machine-verified.** (A) The Jordan-frame `S3` is INNER in the connected `F4` (preserves all three F4 invariants, drift `~1e-14`), so it permutes three congruent `OP^2 = F4/Spin(9)` points carrying the SAME real spinor `Delta_9` -- categorically unlike the OUTER `Spin(8)` triality on the inequivalent `8v,8s,8c`, so no mirror/Distler-Garibaldi obstruction applies. (B) Schur forces the flat `1/16` and `1/27` (the latter needs `E6`, not `F4`), product `1/432`. (C) Vieta on the Freudenthal cubic is the exact seesaw `m2*m3 = |N3|/m1` (`5e-15`). Every ingredient is classical and cited; the contribution is the clean decoupled assembly. **Decoupled (not faked):** registered `diagnostic`; it does NOT close G1/F0/A3 and must not be cited as physical evidence. See `PAPER_JORDAN_THEOREMS.md`. |

Bottom line for external-facing material: CHO's dimensionless COEFFICIENTS are
genuinely hard to vary, but the power-of-three SCALE relations are not (`~93%`
log-axis coverage), and it is a few-input (~17 discrete parameters) framework
with marginal compression and 2-8% errors on the underived continuum terms. The
one genuine forward prediction, `m_nu3`, sits `1.2 meV` below the neutrino-mass
floor -- a `~1.2 sigma` undershoot once the tree-level seesaw carries its own
theory error (`neutrino_floor_resolution.py`), so N1 is demoted to order-1
consistency rather than a precision claim, with its central value still just
below the physical floor. The decisive upgrade -- and the entire upside in `R`
and goodness-of-fit -- is gated on deriving the prefactors, exactly as tracked
in `DERIVATION_LEDGER.md`.

