# Lean verification

This Lean 4 / mathlib project checks a concrete algebraic slice of
[PAPER_JORDAN_THEOREMS.md](../PAPER_JORDAN_THEOREMS.md). It supplements, rather
than replaces, the Python numerical audits. The toolchain, mathlib release, and
transitive dependency revisions are pinned in `lean-toolchain`, `lakefile.toml`,
and `lake-manifest.json`.

## Run

Install [elan](https://github.com/leanprover/elan#installation), then:

```sh
cd formal
lake exe cache get
lake build
```

The first run downloads the pinned Lean toolchain and mathlib dependencies.
`lake build` checks all proofs and regression examples, treating warnings
(including proof placeholders) as errors. The independent `Lean proofs` GitHub
Actions workflow runs the same build and rejects placeholder/axiom/unsafe
declarations in the project sources. No Python dependencies are needed.
In this mathlib version, `ContDiff ℝ ∞` means infinitely differentiable,
whereas `ContDiff ℝ ⊤` means analytic.

## What is proved

| File | Result | Explicit assumptions |
| --- | --- | --- |
| `CHO/Cubic.lean` | Expansion of the monic cubic into three linear factors; Vieta's product | A commutative ring; Vieta assumes the full factorization, including multiplicities |
| `CHO/Cubic.lean` | Signed seesaw `b*c = N3/a` | A field, `a != 0`, and `a*b*c = N3` |
| `CHO/Cubic.lean` | Magnitude seesaw `abs(b)*abs(c) = abs(N3)/abs(a)` | Real inputs, `a != 0`, and the signed product identity |
| `CHO/Cubic.lean` | Positive version `b*c = abs(N3)/a` | Also `a > 0`, `b >= 0`, `c >= 0` |
| `CHO/Normalization.lean` | A scalar real matrix of trace one has weight `1/d` | Nonzero finite dimension; scalarity is supplied, not derived |
| `CHO/Normalization.lean` | Conditional weights `1/16`, `1/27`, and their product `1/432` | The respective normalization equations `16*u = 1`, `27*v = 1` |
| `CHO/A4Anisotropy.lean` | The quartic `x₁⁴+x₂⁴+x₃⁴` is invariant under signed coordinate permutations, which preserve the unit sphere; exact unit vectors have distinct quartic values | The module proves the signed-permutation statement. Applying it to the standard tetrahedral `A₄` subgroup uses its usual coordinate embedding, not separately formalized here |
| `CHO/WZLevel.lean` | A supplied WZ disk action shifts by `2πk` when the filling solid angle changes by `4π`; phase single-valuedness is equivalent to `k ∈ ℤ`. The existing conditional `16`- and `27`-dimensional trace normalizations combine to a WZ density whose minimum nonzero absolute value `π/432` occurs exactly at levels `±1` | The WZ action and solid-angle change, half-turn action, carrier factors, and factor normalization equations are supplied. Integrality permits levels 0 and 2, so the module does not select level `±1` or derive `π/432` physically |
| `CHO/WZLevel.lean` | Opposite half-turn WZ actions have the same phase at every integer level | A sign of a real action lift therefore cannot by itself distinguish the opposite half-turns; extra structure or a dynamical argument is needed for an ordered frame |
| `CHO/WZLevel.lean` | For any positive integer normalization factor `N`, dividing the WZ action by `N` before exponentiation is filling-independent exactly when the original integer level is divisible by `N`; the 432 case is a specialization, and level one fails there. Opposite half-turn action lifts divided by 432 are distinct | This applies to exponentiating the normalized action and to the chosen real lifts, not to an independently defined filling-invariant observable |
| `CHO/WZLevel.lean` | For 432 real phases whose sum is an odd multiple of `π`, the normalized RMS phase is at least `π/432`, with equality for equal phases. The uniform distribution strictly beats the sparse half-turn in squared RMS cost. More generally, a quadratic phase cost with arbitrary positive central and traceless weights is minimized by equal phase distribution | This is a conditional phase-list/geodesic candidate, not the sphere Yang–Mills energy. The identification with all bi-invariant Riemannian metrics is not formalized; neither the carrier, determinant sector, nor physical selection of this action is derived from CHO |
| `CHO/WZLevel.lean` | If 16 real phases with odd-`π` total are each repeated 27 times, their normalized RMS minimum is `π/16`, strictly above `π/432`; both signs of the minimal total are checked | The phase-list result models a spinor-only determinant half-turn with identity on the 27-factor; the eigenvalue-to-phase correspondence and physical holonomy are not formalized |
| `CHO/WZLevel.lean` | For factorized `16 × 27` matrices, the determinant is `det(A)^27 det(B)^16`. A determinant sign on the 27-factor cancels; one on the 16-factor survives. Connected real-orthogonal families containing a determinant-one point remain determinant one, including after complexification and tensoring | These are conditional matrix/topology results, not a construction or classification of CHO connections or holonomies |
| `CHO/Gibbs.lean` | The finite Gibbs state uniquely minimizes `Σ ρᵢ log ρᵢ + β Σ ρᵢ Eᵢ`; the free-energy gap is relative entropy | Finite nonempty index set; competitors are nonnegative normalized probability vectors, including zero components. This is conditional on the supplied functional |
| `CHO/Gibbs.lean` | At `β = 0`, the Gibbs state is uniform | Finite nonempty index set; no physical symmetry or carrier is selected |
| `CHO/Gibbs.lean` | For grades `(0,1,2)`, ratios to the grade-zero weight are `exp(-β)` and `exp(-2β)`; for `β = -log(Φ)/2` they are `√Φ` and `Φ` | Grade energies and positive `Φ` are supplied; no flux or physical scale is derived |
| `CHO/BlochProjector.lean` | The complex 2×2 Bloch matrix is Hermitian, idempotent, and trace one on the unit sphere; its pairwise trace overlap is `(1 + x·y)/2` | This is an exact matrix model for the complex two-level slice |
| `CHO/BlochProjector.lean` | Continuous nonzero north and south eigenvectors span the corresponding projector image away from their respective excluded poles. On the equator their transition phase is the unit-winding loop `cos θ + i sin θ`, with a non-nullhomotopy proof in the angle circle | Chern-class identification and the extension obstruction are not formalized |
| `CHO/BlochProjector.lean` | For every integer `n > 1`, the equatorial transition has no continuous closed `U(1)`-valued `n`th root, even with arbitrary root basepoint; in particular this holds for 27 and 432. The `n`th-power map on `U(1)` has no continuous global right inverse | The obstruction is to a global root on the full equator; local roots, other Berry data, and other carrier constructions are not excluded |
| `CHO/BlochProjector.lean` | The unit-winding Bloch transition phase on the boundary of the closed complex unit disk has no continuous extension into that disk, either as an angle-circle or a `U(1)`-valued map; the plane case also follows | This is a simply-connected-domain versus winding-one obstruction, not a formal line-bundle classification or an extension obstruction over `OP²` |
| `CHO/BlochProjector.lean` | Every continuous complex Bloch-projector eigenvector field on the whole unit sphere vanishes somewhere | Proved using continuous disk parametrizations of both hemispheres and a gauge-independent clutching obstruction; no line-bundle classification or Chern-class theorem is assumed |
| `CHO/BlochProjector.lean` | The normalized-spinor Bloch map is continuous and surjective onto `S²`; equal images are exactly unit-phase-related spinors, and their phase quotient is homeomorphic to `S²`. The map has no continuous global section | Identification of the constructed line bundle with this quotient, its Chern class, and the `OP²` extension remain open |
| `CHO/BerryDeterminant.lean` | Explicit local connection forms for the Berry line plus 431 trivial lines obey the same clutching law and have the same determinant connection under a trace-free deformation. The rank-432 Bloch clutching loop has determinant winding one; two arbitrary unitary factors extending over independent simply connected chart domains preserve normalized determinant winding. A common smooth one-form added to every carrier line preserves the clutching law but changes the modeled equatorial determinant holonomy from `−1` to `+1`, showing that winding-one clutching alone does not select a determinant half-turn | These are chart-level forms and transport calculations, not a packaged bundled smooth connection or a Chern-class computation; the central shift and determinant sector are not derived from CHO |
| `CHO/WZMatrixHolonomy.lean` | Encodes any real phase lift as a diagonal unitary matrix; its determinant is the exponential of the summed phase, and determinant `−1` is equivalent to an odd-`pi` phase sum. The diagonal skew-Hermitian generator has squared Frobenius norm equal to the sum of squared phases, so the determinant-sector lower bound is an actual normalized generator-norm bound, invariant under unitary conjugation | This is the norm of a chosen logarithm lift, not a proof of shortest geodesic distance on `U(n)` or invariance of a globally selected logarithm; no CHO action selects this norm |
| `CHO/BerryBundle.lean`, `CHO/BerryBundleRealization.lean` | Constructs a topological complex line bundle and its direct sum with 431 trivial lines. Its unit Bloch eigenframes have the specified full-overlap transition; the line has no continuous nowhere-zero section. The equatorial transition is the winding-one matrix loop, whose clockwise inverse is the chart-transport gauge. A base-preserving, fiberwise complex-linear and norm-preserving homeomorphism identifies the line with the Bloch projector eigenvectors, equivalently those of the Albert slice's complex corner after reversing `y` | This is not a bundled smooth isomorphism or an identification with the spinor quotient or a full Albert-bundle construction. A smooth bundle structure, connection, Chern-class computation and global sphere energy theorem remain open |
| `CHO/BerryOverlapGauge.lean` | The actual south-to-north carrier transition is unitary on the entire overlap, equals the previously used gauge on the clockwise equator, and satisfies the matrix gauge equation for the smooth chart forms. Along any differentiable overlap path, it intertwines the north and south transport equations | This is chart-level compatibility; the chart forms have not been assembled into a bundled smooth connection, and arbitrary sphere connections remain outside the proof |
| `CHO/BerryChartCurvature.lean` | Computes the exterior derivatives of the smooth chart forms on arbitrary sphere tangent vectors, including at the covered poles. Both charts give the same central-profile coefficient times the oriented area form; their matrix commutators vanish, and the pointwise squared Frobenius norm is the area factor squared times the sum of profile squares | The calculation is in ambient coordinates, not yet a bundled curvature |
| `CHO/BerryHalfTurnSymmetry.lean` | Interchanging the first two Albert matrix coordinates is a linear, unital Jordan automorphism. It rotates the constructed Berry sphere by `(x,y,z) ↦ (x,−y,−z)`, preserving oriented area and exchanging hemispheres; a constant unitary intertwines the corresponding rank-432 ambient carrier projectors. For an even continuous latitude profile with normalized total flux one, each hemisphere has flux one-half, and the determinant is `−1` if boundary holonomy equals the flux exponential. In the fixed-clutching central-shift family, the determinant-curvature profile is even exactly when the shift vanishes; a nonzero shift preserves total flux but gives determinant `+1` in the exhibited case | The algebraic symmetry and carrier-fiber lift do not prove that a CHO-selected connection is invariant. The general flux-to-holonomy relation is assumed; it is checked directly for the explicit diagonal shifted family. This is not a general Stokes theorem or a CHO-derived selection of the sphere, loop, connection, or action |
| `CHO/BerrySelectionPrinciple.lean` | The normalized `log cos` projector link score is invariant under positive operator rescaling and central twists of the transport. Two explicit equatorial chart propagators give identical transported-projector link scores but opposite determinant holonomies. The same clutching family also admits identity equatorial holonomy. The projected reference on the chosen slice exchanges north and south forms under the Albert half-turn and gives the sparse holonomy `diag(−1,1,…,1)`, of principal-phase RMS `π/√432` | These tests concern the given link score and diagonal chart model, not all phase-sensitive actions. They do not derive the reference connection, slice, loop, or carrier from CHO dynamics |
| `CHO/BerryLatitudeEnergy.lean` | Explicit oriented orthonormal latitude frames show that the chart curvature density is longitude-independent. Its latitude–longitude integral equals the earlier profile integral and approaches `π(1+431/432)` while the same parameter gives central equatorial holonomy | `BerrySphereArea.lean` identifies this with the sphere integral of a continuous scalar density, but not yet with the energy of a bundled connection; global sharpness and the bound for arbitrary connections remain open |
| `CHO/BerryYangMills.lean` | The explicit diagonal family has fixed linewise fluxes `(1,0,…,0)`. Its round-sphere Yang–Mills energy is `π + (4π/3) Σᵢ(wᵢ−sᵢ)²`, uniquely minimized by the sparse weights; the uniform-equator holonomy costs `π + (4π/3)(431/432)`. Constant central curvature is impossible in this split family | The spherical curvature profile, flux integrals, and energies are verified. The minimization is only over the stated diagonal affine family; no classification of all unitary connections or CHO action selection is claimed |
| `CHO/BerryYangMillsBounds.lean` | Among all continuous axisymmetric diagonal curvature profiles with fixed linewise flux `(1,0,…,0)`, the sparse energy `π` is globally minimal. If their equatorial holonomy is the central phase `exp(iπ/432)`, the energy is **strictly greater** than `π(1+431/432)`, including every integer phase branch: unequal hemisphere means and continuity rule out equality. Integer windings summing to one have square sum at least one, with equality only at a single unit winding | Fluxes and the holonomy–hemisphere-integral relation are hypotheses; the strict result does not cover off-diagonal connections. The winding result and a conditional loop-length inequality isolate ingredients for, but do not prove, the non-Abelian global result |
| `CHO/BerryYangMillsSharpness.lean` | An infinitely differentiable sigmoid family has the prescribed linewise flux and approaches `π(1+431/432)` from above. Explicit north and south Cartesian chart forms are smooth, obey the Berry overlap law, and preserve the Berry trace; the profile trace is constant. Their equatorial matrix transition equals the winding-one carrier loop and intertwines the two transport equations. Both charts have explicit identity-based solutions with the same central holonomy `exp(iπ/432) I` and determinant `−1` | The chart forms are not assembled into a formal sphere bundle connection, and their chart transport is not yet identified with bundle transport. These profile results alone do not classify off-diagonal connections |
| `CHO/BerryLuneSharpness.lean` | Explicit regular cut-rectangle matrix transports have determinant-loop winding one, central midpoint `exp(iπ/432) I`, and curvature energies strictly above but arbitrarily close to `π(1+431/432)`. Their edge curvature norms differ, so no unitary seam gauge can identify them | These particular rectangle data cannot directly descend to a sphere connection across the seam. This does not exclude other sphere-compatible near-bound families |
| `CHO/BerryYangMillsBounds.lean` | For independent integer phase branches on two half-paths with total winding one, the central-midpoint squared-phase sum is at least `863/864`, and the bound is attained; the corresponding energy bound is proved conditional on the geodesic-energy reduction | The integer arithmetic is unconditional, but the existence of the branches and their relationship to a non-Abelian connection's energy are not formalized |
| `CHO/BerryHolonomyEstimate.lean` | Vector-valued Cauchy–Schwarz bounds and unitary invariance of the Frobenius norm give `L² ≤ 4π E` under the curvature-variation identity. A sparse matrix-curvature profile and any constant unitary conjugate have energy `π` and normalized imaginary trace flux one, including an explicit off-diagonal 2×2 witness | The profile witness is matrix-valued curvature data, not a construction of an arbitrary connection. Transport, variation and regularity remain explicit hypotheses |
| `CHO/BerryHolonomyVariation.lean` | Picard–Lindelöf and finite gluing construct unitary transport on a whole interval for every continuous skew-adjoint matrix coefficient, including full endpoint derivatives. A family exists pointwise in its parameter. Transport is unique, concatenates and transforms covariantly under differentiable gauge changes. The non-Abelian variation retains the commutator, while its trace vanishes in the cut-rectangle Stokes identity. Jacobi's determinant derivative and unitarity give the gauge trace's phase derivative; a `C¹` unitary interval path starting at the identity has a constructed determinant-phase lift. Lean proves that even the smooth exact form `dx` has no continuous meridian coefficient in the `u = cos θ` coordinate at a pole | Sphere chart and frame data, pole conditions and other regularity remain hypotheses. An arbitrary sphere connection has not been reduced to these coefficients; a suitable pole gauge or weaker regularity is needed |
| `CHO/BerryPolarEnergy.lean` | A vector-valued `u = cos θ` substitution transfers the nonzero-winding bound `E ≥ π` and the strict central bound to the weighted polar-angle integral. For an ambient differentiable matrix one-form, the coordinate derivatives, oriented orthonormal frame, vanishing longitude vector at both poles, and curvature pullback with its `sin θ` factor and non-Abelian commutator are proved. From regular polar coefficients Lean constructs transport and proves the strict central bound. The smooth longitude-independent polar scalar `sin θ` vanishes at both poles but has no differentiable ambient extension at the north pole | Polar smoothness and pole values alone do not ensure smooth sphere descent. The ambient calculation is local to a frame, not a global sphere-bundle construction. The coefficient, curvature, pole, winding and midpoint hypotheses must still be derived for arbitrary connections, and the coordinate integral has not been identified with their global round-sphere energy |
| `CHO/BerrySphereArea.lean` | Defines mathlib's Euclidean sphere measure and proves its cone formula and total area `4π`. Proves the spherical Jacobian, chart injectivity and coverage up to a null set, and the weighted angular pushforward measure identity. Sphere integrals of continuous densities equal the iterated polar integral on `0 ≤ θ ≤ π`, `0 ≤ φ ≤ 2π`; the earlier strict central bound therefore applies to the actual sphere integral whenever its density agrees with the supplied polar curvature norm. For the smooth central profiles, a continuous sphere density equals both hemisphere chart-curvature norms, has the previously computed chart energy, and approaches the central threshold | The global-energy bound remains conditional: Lean has not derived the density matching, regular polar data, holonomy and winding hypotheses from an arbitrary smooth bundled sphere connection, or identified the density with its bundled Yang–Mills curvature. The explicit scalar family alone does not establish global sharpness for bundled connections |
| `CHO/BerryAmbientDensity.lean` | Constructs the global Berry-plus-trivial ambient projector and proves that the polar carrier frame spans it. For any continuous ambient alternating matrix two-form, its normal contraction defines a continuous global scalar density whose sphere integral is exactly the polar integral of the full compressed curvature norm, including off-diagonal entries. The compressed polar matrix is continuous; compatible regular polar coefficients with central midpoint satisfy the strict bound for that global density when their curvature equation uses this matrix. A concrete continuous ambient two-form family compresses to the previously computed central-profile curvature matrix and has sphere energies approaching the threshold | This module supplies the ambient two-form and its connection-curvature equation. `BerryCentralProjected.lean` realizes the same compressed profile and energy by a smooth projected connection with central equatorial holonomy; it does not identify the full ambient forms or arbitrary bundled connections |
| `CHO/BerryProjectedCurvature.lean` | Proves the non-Abelian projected-connection Gauss formula and constructs the global alternating curvature form from the carrier projector, its explicitly verified differential, an ambient one-form and its derivative. Proves its entrywise continuity under ambient continuity assumptions and identifies its compression with the actual polar projected curvature. For regular coefficients Lean constructs continuous unitary transport and proves the strict sphere-energy bound if its midpoint is central; the curvature equation, coefficient skewness, pole condition and actual seam law are derived. An off-diagonal example checks the normal term's sign | The ambient representation has not been derived for arbitrary bundled connections. Continuity and derivative regularity of the polar coefficients and the central holonomy remain hypotheses; the result is not yet a decisive verdict for all smooth sphere connections or a global sharpness construction |
| `CHO/BerryProjectedRegularity.lean` | Proves the carrier-frame derivatives and projected angular coefficients are jointly smooth for every `C∞` ambient one-form. Constructs the angular derivatives and their continuity, derives continuity of the ambient form and its derivative on the sphere, and obtains continuous unitary transport and the strict global energy bound conditional on its central midpoint. A non-analytic `C∞` off-diagonal connection exercises the theorem | Requires a globally smooth ambient one-form with skew values on the sphere. Lean has not shown that every smooth bundled connection admits such a representation or identified the constructed transport with arbitrary bundled holonomy. The central midpoint remains a condition, and global sharpness remains unproved |
| `CHO/BerryProjectedLift.lean` | Smooth fields defined near a compact set extend globally using a smooth cutoff. A smooth carrier-frame one-form has a smooth ambient lift; compression recovers the coefficient, skewness is preserved, and tensorial unitary frame changes leave the lift unchanged. A smooth partition of unity glues local ambient representatives that agree only in their polar carrier coefficients, even when their full ambient values differ. Compatible carrier-skew local representatives therefore yield a global smooth skew lift, transport, and the conditional strict bound without a supplied global field. Equal projected polar coefficients give equal compressed curvature away from the poles and equal sphere energy, independently of the chosen skew lift | Compatible carrier one-forms are not yet derived from an arbitrary intrinsic bundled connection. The midpoint condition and identification with intrinsic curvature and holonomy remain open |
| `CHO/BerryCartesianFrames.lean` | Constructs smooth Cartesian north and south carrier frames, including at the poles, and proves they are orthonormal, span the full Berry-plus-trivial projector, have the Berry unitary overlap, and are related to the polar frame by unitary changes. Smooth skew carrier one-forms on these neighborhoods that transform tensorially give a global projected connection and the conditional strict bound. A nonzero off-diagonal example exercises this construction | This theorem assumes ambient-direction extensions; `BerryCartesianCoordinates.lean` constructs them from stereographic chart one-forms |
| `CHO/BerryCartesianCoordinates.lean` | Constructs smooth stereographic charts and tangent differential inverses. The reference connection obeys the inhomogeneous Berry overlap law. Every smooth unitary connection in the two-chart model has a smooth skew ambient representative, and its chart transport equation agrees locally with projected horizontality | The passage from ambient representatives to mathlib bundled derivatives is in `BerryBundledRealization.lean` |
| `CHO/BerryCartesianCurvature.lean` | Identifies the chart curvature `d a + a ∧ a` with the projected Gauss form, including at the poles. The chart Hilbert–Schmidt density and round energy equal the projected density and energy. Proves that the meridians share their pole frames and that any normalized meridian transports with the specified central loop holonomy imply the strict energy bound | Sharpness for this loop is proved in `BerryCentralRotation.lean` |
| `CHO/BerryCentralProjected.lean` | Constructs a globally smooth skew ambient one-form and its projected connection. Proves that its compressed curvature is the smooth central profile away from the poles and that its global curvature energy approaches `π(1+431/432)` strictly from above. Along the clockwise equator, it constructs unitary transport and proves holonomy `exp(iπ/432) I`, including the actual cut-frame seam | The clockwise equator is a different great circle from the meridian loop; `BerryCentralRotation.lean` transfers the examples |
| `CHO/BerryCentralRotation.lean` | Proves that a cyclic rotation preserves round area and conjugates the projected curvature, so the near-threshold family's energy is unchanged. Computes its exact central holonomy on the two-meridian loop. Concludes that `π(1+431/432)` is the unattained infimum over all smooth unitary connections in the two-chart model with this holonomy | The bundled version is in `BerryBundledRealization.lean` |
| `CHO/BerrySmoothBundle.lean` | Registers the two stereographic charts as a smooth manifold atlas on the Bloch sphere. Restricts the Berry bundle core to real scalars with the same transition maps, and registers its direct sum with the 431 trivial lines as a smooth vector bundle over that real manifold | Does not construct a covariant derivative |
| `CHO/BerryBundledConnection.lean` | Uses cutoffs and germ locality to extract smooth chart coefficients from the bundled derivative. For derivatives that preserve multiplication by `i` and satisfy the Hermitian product rule, proves the full `d + A` formula on differentiable sections, skew-Hermitian values, and the inhomogeneous overlap law for the actual Berry transition. Packages these as a `BerryStereographicConnection` without an ambient hypothesis | This is the bundled-to-chart direction only |
| `CHO/BerryBundledCurvature.lean` | Computes curvature by commuting the actual bundled derivatives along the constant coordinate directions on any smooth local section. The curvature matrix agrees with the extracted chart curvature, its squared norm agrees on the overlap, and its energy equals the earlier chart energy and round-area integral | The transport comparison is in `BerryBundledTransport.lean` |
| `CHO/BerryBundledTransport.lean` | Evaluates the bundled derivative along the actual manifold meridian tangent and identifies its horizontal lifts with the polar ODE. Normalized lifts exist and are unitary; the two meridians share their pole frames. Proves `E > π(1+431/432)` for smooth unitary bundled derivatives with the prescribed central holonomy | Paired with the sharpness result below |
| `CHO/BerryBundledRealization.lean` | Proves that projected ambient differentiation defines a smooth unitary bundled covariant derivative and recovers the original chart coefficients. Realizes every smooth unitary chart connection, and proves `berryBundledCentralMeridian_energy_infimum`: the exact infimum is `π(1+431/432)`, is approached arbitrarily closely with the prescribed holonomy, and is never attained | The rank-432 Berry-plus-trivial bundle, central two-meridian holonomy, and round Yang–Mills energy are specified inputs; the theorem does not derive them from CHO |
| `CHO/BerryPolarFrame.lean` | An explicit smooth, unit Bloch eigenframe on the polar cut is constant at both poles and realizes a continuous nowhere-zero frame in the constructed topological Berry line. Its right-to-left frame phase winds `−1`; the inverse coordinate-change phase winds `+1`, including in the rank-432 direct sum. The actual fiber-coordinate seam yields that matrix. Its explicit angular gauge is unitary and differentiable. For compatible regular angular coefficients, Lean constructs transport and its winding-one endpoint loop and proves the strict central energy bound without assuming a loop or winding. A sparse noncentral regression satisfies the coefficient and actual seam conditions and has coordinate energy `π` | The bundle frame is only proved continuous, not smooth in a bundled smooth structure. The coefficient regularity, gauge-change equation, curvature and pole conditions and central midpoint remain hypotheses, not derived for an arbitrary sphere connection. The sparse regression does not satisfy the central midpoint. This is not a Chern-class identification or a global sphere-energy theorem |
| `CHO/BerryPolarProjected.lean` | Computes the projected derivative of the cut eigenframe and constructs a jointly smooth, orthonormal rank-432 ambient carrier frame. Its projected meridian coefficient is `−φ sin θ B`, and its longitude coefficient is zero. A smooth skew carrier family has an entrywise smooth skew ambient lift; seam-related values lift to equal values, and full longitude equivariance yields a periodic lift. Matching ambient perturbations, including off-diagonal ones, obey the full non-Abelian seam equations; skew perturbations give skew angular coefficients. At either pole, an ambient alternating two-form evaluated in the oriented polar frame is longitude-independent | Smoothness here is in polar coordinates; matching seam values alone do not assert matching derivatives. These results do not prove global smooth sphere descent or a representation of arbitrary connections, especially at the poles. This is not a bundled smooth-connection structure or a derivation of the remaining regularity, curvature, pole and midpoint hypotheses |
| `CHO/UnitaryLoop.lean` | Non-nullhomotopic based unitary loops reach the `−1` spectral cut. Complex-unitary winding is homotopy-invariant, equals phase change divided by `2π`, and vanishes exactly for nullhomotopic loops. A continuous transport square starting at the identity has equal determinant windings for its normalized endpoint loop and right-to-left seam ratio. Normalizing a continuous periodic family of loops with moving basepoints gives a based homotopy and preserves matrix determinant winding | These results do not construct the transport or seam gauge from a sphere connection or identify winding with Chern number |
| `CHO/SphereLength.lean` | Antipodal sphere paths give a `2π` lower bound on nontrivial determinant-loop length. For regular extended cut-rectangle coefficient data with the stated transport, pole and nonzero-winding loop hypotheses, Lean derives the velocity and integral regularity and proves `E ≥ π`, plus the **strict** bound `E > π(1+431/432)` at the rank-432 central midpoint, including off-diagonal matrices. Either a two-chart factorization with nonzero-winding transition or a compatible nonzero-winding seam gauge supplies the holonomy winding. Given both, the seam and normalized clutching determinant windings agree. Under additional local field and pole assumptions, normalized trace flux equals that clutching winding without a separate periodic deformation or assumed phase lift. A sparse regression verifies winding and flux one and energy exactly `π` | The longitude extension, closed-interval coefficient regularity, chart data, factorization, pole conditions and compatible based seam gauge are not derived from arbitrary smooth sphere connections. Equality of windings does not identify the loops or prove their winding is the topological first Chern class. The sparse regression is cut-rectangle data, not a constructed smooth sphere bundle connection. The global equality classification and applicability of central nonattainment to every smooth sphere connection remain unproved |
| `CHO/BerrySlice.lean` | An explicit continuous contraction of the Bloch `S²` through primitive Albert idempotents; the complex corner of the slice projector agrees with the Bloch matrix after reversing the `y` orientation, including equality of their overlap traces. The transition-projector overlap is `(1 + x·y)/2`, specializing to `cos²(θ/2)` on the geodesic arc | Continuity is checked in all 27 real coordinates. The complex-corner eigenvector identification is formalized separately; a full Albert-bundle construction and the Chern-class consequence remain open |
| `CHO/BoundaryFrame.lean` | The trace overlap of trace-one Albert idempotents has exact range `[0,1]`: zero iff Jordan-orthogonal, one iff equal; both extrema are attained. Zero-overlap endpoints complete uniquely to an orthogonal primitive frame via `1 - p - q` | The inputs must be idempotents with trace one; no boundary action or dynamical selection is derived |
| `CHO/Octonion.lean` | Conjugation reverses products; conjugate products give the squared norm; the squared norm is multiplicative; the real triple product is association-independent; left and right alternativity | Explicit eight-real-coordinate multiplication, with oriented Fano lines `123, 145, 176, 246, 257, 347, 365` |
| `CHO/Albert.lean` | The 27-coordinate model embeds injectively into Hermitian octonionic matrices; its product agrees with `(XY + YX)/2` | Three real diagonal entries and three arbitrary octonions; matrix multiplication has explicit parentheses and makes no associativity assumption |
| `CHO/Albert.lean` | `2*T2 = T1^2 - trace(X o X)`; the quadratic adjoint is `X^2 - T1*X + T2*I`; `X o adjoint(X) = det(X)*I` | The explicit coordinate definitions; no spectral or group-theoretic hypotheses |
| `CHO/Albert.lean` | **Cayley--Hamilton:** `X^3 - T1*X^2 + T2*X - det(X)*I = 0` | Every element of the concrete model, with `X^2 = X o X` and `X^3 = X o (X o X)` |
| `CHO/AlbertLinear.lean`, `CHO/Jordan.lean` | Real module and linear multiplication; associative trace form; **general Jordan identity** `(X o Y) o X^2 = X o (Y o X^2)`; fourth-power associativity | All elements of the concrete model; registers mathlib's `CommMagma` and `IsCommJordan` interfaces |
| `CHO/JordanMinimal.lean` | Exact cubic degree for any element with nonzero diagonal-coordinate minor: its characteristic cubic annihilates it and no nonzero polynomial of lower degree does | Evaluations through degree three use explicitly parenthesized Jordan powers; the minor criterion is sufficient, not necessary |
| `CHO/JordanMinimal.lean` | Every Albert element has arbitrarily small diagonal perturbations satisfying that criterion; along `X + t*diag(0,1,2)` only finitely many `t` fail it | General 27-coordinate elements, including non-diagonal ones; this is a precise genericity statement without a formal topology on `Albert` |
| `CHO/TraceForm.lean` | The trace form is positive definite; a finite sum of Jordan squares is zero only when every summand is zero | Concrete real Albert model; no spectral or group-theoretic hypotheses |
| `CHO/TraceGram.lean` | The trace Gram determinant of `1, X, X^2` is positive exactly when these elements are linearly independent; positive cases occur after arbitrarily small diagonal perturbations | Uses a local inner-product-space structure induced by the trace form; no global topology instance is installed |
| `CHO/Spectral.lean` | The characteristic polynomial splits into three real linear factors (counting multiplicity); a complex root is exactly a real scalar with a nonzero Jordan eigen-idempotent | All Albert elements, including repeated-root and scalar cases; this is not the spectrum of the full left-multiplication map |
| `CHO/DiagonalSpectral.lean` | The three canonical diagonal idempotents are primitive in the full Albert algebra, form a complete orthogonal Jordan frame, and decompose every diagonal element, including repeated diagonal values | Primitivity rules out splittings in the full algebra |
| `CHO/Idempotent.lean` | An idempotent has trace 0, 1, 2, or 3; trace-one idempotents are primitive; an element whose characteristic cubic has a triple root is scalar | All elements of the concrete model |
| `CHO/GeneralSpectral.lean` | Distinct characteristic roots give a primitive orthogonal spectral frame via polynomial projectors; a nonzero diagonal minor forces distinct roots | The explicit projector construction assumes distinct roots |
| `CHO/SpectralCompletion.lean` | Every element has a primitive orthogonal spectral frame and decomposition, with characteristic-polynomial factorization counting multiplicity; every trace-two idempotent splits into two orthogonal primitive idempotents | Includes repeated roots and scalar elements; the general existence proof uses compactness and classical choice |
| `CHO/CubicNormSymmetry.lean` | Invertible cubic-preserving dilation; no positive quadratic metric invariant under its `s = 2` member | Explicit real coordinate action; the metric obstruction needs only quadratic scaling and positivity on the first diagonal idempotent |

These are universal exact proofs, not random samples or floating-point tests.
`CHO/Checks.lean` includes counterexamples to dropping sign/nonzero assumptions
and examples with a negative leading value, a zero subleading value, repeated
roots, a nonzero octonion associator, non-diagonal exact-degree coverage, and
non-diagonal repeated-root frames, trace-two idempotent splittings, and
completion of antipodal non-diagonal transition projectors.
It also prints the axioms used by the
main results: only Lean/mathlib's standard logical foundations are permitted,
not project-specific axioms or `sorryAx`.

## Concrete model and conventions

The octonion coordinates use the oriented Fano lines in
[`compute/octonion_toolkit.py`](../compute/octonion_toolkit.py). The Albert
coordinates use the dense matrix layout from
[`compute/jordan_eigenvalue_generations.py`](../compute/jordan_eigenvalue_generations.py):

```text
        [ d1        z3        conj(z2) ]
X =     [ conj(z3)  d2        z1       ]
        [ z2        conj(z1)  d3       ]
```

In particular, `z2` is the lower-left entry, not the upper-right entry.
`Albert.toMatrix_hermitian` checks conjugate symmetry, and
`Albert.toMatrix_jordan` independently checks the coordinate product against
ordinary three-term octonionic matrix multiplication followed by
symmetrization. `Albert.cayley_hamilton` then proves the cubic identity by
exact polynomial normalization over all 27 real coordinates, not by assuming
the identity, a spectral decomposition, or genericity.
`Albert.jordan_identity` uses a checked linearized cubic identity and the
associative trace form together with Cayley--Hamilton, avoiding a direct
degree-four coordinate expansion.

## Boundary of the verification

Theorem C's polynomial algebra uses a full factorization, which is now
proved for every concrete Albert element. The signed seesaw still requires
a nonzero denominator. `Albert.characteristicPolynomial_complex_root_iff`
identifies every complex root with a real Jordan eigenvalue: `X o e = r*e`
for a nonzero idempotent `e`. The proof uses the shifted determinant, the
positive trace form, and the adjoint to handle singular shifts, including
those with zero adjoint. `Albert.spectral_frame` proves that every element
has a complete orthogonal frame of primitive idempotents, with each frame
member an eigen-idempotent, and a corresponding spectral decomposition.
`Albert.spectral_frame_characteristicPolynomial` identifies the frame
eigenvalues with the characteristic roots, including multiplicities. For
distinct roots the proof constructs polynomial projectors; the general
existence proof takes a compactness limit of frames for arbitrarily small
generic perturbations, using a local topology induced by the positive trace
form. It is nonconstructive and also covers repeated roots. Separately, every
trace-two idempotent splits into two orthogonal primitive idempotents, and an
element with a triple characteristic root is scalar.

The octonions, Hermitian coordinate model, and invariant formulas are now
explicit, and Theorem D's **cubic element identity** is proved for that model.
There is not yet a formal classification of minimal degree for every
element. The general Jordan identity and
fourth-power associativity are proved, and mathlib's multiplicative
`IsCommJordan` interface is registered. A full Jordan ring/algebra interface
and all-order power associativity are not yet formalized. For arbitrary `X`,
Lean proves exact degree three when its diagonal-coordinate minor is nonzero,
and proves that such elements occur arbitrarily close along a fixed diagonal
direction. The trace Gram determinant is proved positive exactly for those
elements whose `1, X, X^2` are independent. This establishes generic degree
in the explicit perturbative sense, not a complete minimal-degree
classification or a formal open-dense topology theorem.
The evaluation functions ignore coefficients above their stated degree; the
minimal-degree theorem applies only to polynomials of degree at most three.
There is also no proof of the asymptotic order-cascade diagnostic. Shared
coordinate conventions do not constitute a formal verification of the Python
implementations or their floating-point arithmetic.

For Theorem B the normalization proof remains conditional on scalarity.
We now also prove a concrete **obstruction** to the earlier averaging claim:
the cubic-norm symmetries include
`D_s = (s^2*d1, d2/s^2, d3; z1/s, s*z2, z3)`. They preserve the determinant,
but `D_2` scales the first diagonal idempotent by four. Any quadratic form
positive there therefore cannot be invariant. The Lean proof does not need
a formal identification of the whole group with `E6`.

The Python audit and Theorem B now distinguish the compact `Spin(9)` mean
`I_16/16` from the real cubic-norm group's algebraic commutant projection
`I_27/27`. A normalized compact Haar average on the latter carrier is not
justified. Under conjugation an orthogonal projector can cease to be
self-adjoint; under trace-normalized congruence the flat density need not be
fixed. This leaves H4 transition-measure normalization open. We do not yet
formalize Schur's lemma, Haar integration, or irreducibility.

The Gibbs variational theorem is also conditional: Lean proves uniqueness over
the whole probability simplex, including zero weights, once the finite
free-energy functional and energy grades are supplied. Zero-weight entropy
terms use the continuous convention `0 log 0 = 0`. It does not derive the
entropy principle, its inverse temperature, the carrier, or its use in CHO
dynamics; the theorem concerns diagonal probability vectors, not general
noncommuting density matrices.

`CHO/BerrySlice.lean` contracts the complex two-level projector sphere through
primitive idempotents, by moving its three Bloch coordinates into an extra
octonionic direction: for `x² + y² + z² = 1`, the coordinates follow
`(cos(t)x, cos(t)y, cos(t)z, sin(t))` from `t = 0` to `π/2`. The initial
parameterization is injective, the endpoint is constant, and the coordinate
map is continuous. Its complex corner is the standard Bloch projector with
the imaginary `y` coordinate reversed, and the matrix and Jordan trace
overlaps agree exactly. By the standard
homotopy-invariance of Chern classes, a line bundle over `OP²` cannot restrict
to the slice Berry bundle with `c₁ = ±1`; that topological implication and the
identification with a full Albert bundle and its Chern class are not yet
formalized in Lean. The complex-corner eigenvector identification is proved
below. Slice holonomies
remain valid, and this does not exclude other enlarged-target constructions.

The Bloch eigenspaces now have explicit continuous north and south spanning
vectors, nonzero away from their respective excluded poles. Their equatorial
transition factor is `cos θ + i sin θ`. Lean connects this factor to the
standard angle-circle loop, proves its winding number is `1`, and proves the
angle loop is not nullhomotopic. Lean identifies the same phase on the boundary
of the closed complex unit disk and proves it cannot extend continuously over
that disk, whether represented in the angle circle or `U(1)`. Even allowing
arbitrary nonvanishing continuous complex gauge factors on both disks, the
equatorial transition cannot be glued away. Consequently, Lean proves every
continuous Bloch-projector eigenvector field on the sphere vanishes somewhere.
Lean also constructs the normalized complex spinor-to-Bloch map, identifies
its projector as the spinor outer product, proves it is surjective and that
two spinors have the same image exactly when they differ by a unit complex
phase, and proves that the phase quotient with its quotient topology is
homeomorphic to the Bloch sphere. It has no continuous global section.
Lean also constructs the topological line bundle and its rank-432 direct sum,
checks the full-overlap unit eigenframe transition and equatorial matrix
clutching, and proves the line bundle has no nowhere-zero section. A
base-preserving, fiberwise complex-linear and norm-preserving homeomorphism
identifies its total space with the Bloch projector eigenvectors and with
those of the Albert slice's complex corner, with `y` reversed.
Line-bundle classification and the Chern-class computation remain open.

Theorem A (exceptional-group/frame symmetry), physical bridge assumptions,
`pi/432`, and empirical predictions are **not** Lean-verified. A green build
does not promote the status of any physics claim.
