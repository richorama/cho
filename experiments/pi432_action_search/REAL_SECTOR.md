# The real-loop sign survives; the proposed physical selection does not

**Decision: stop at test 2.** The real G₂ singlet bundle has an intrinsic
orientation sign. But the whole singlet sector cannot be a charge-invariant
channel in the one-leg model below. Projecting to the neutral vacuum instead
is possible; it neither singles out the real loop nor protects its sign against
complex excursions. No normalization or seed claim follows.

This is a conditional calculation for the **diagonal** action on
`E_P = J_{1/2}(P) ⊗ J`, `J = J₃(O)`, not the construction of a fermion map.
The topology and operator arguments below are pencil-and-paper results, not
Lean proofs. The scripts check the finite algebra. For pointwise fixed groups
we use the usual real branching of the octonions under G₂ and SU(3).

## 1. Orientation without a connection ansatz

Entrywise G₂ fixes exactly the real symmetric matrices. Their primitive
idempotents are `P = uuᵀ` for real unit `u` up to sign: the base is RP².
Write `L` for the tautological line, `M = L^⊥` in the trivial real three-plane,
and `A = Hom(L,M) = T RP²`. On this base, with `V = Im O` the real 7,

```
J              = Sym² R³ ⊕ (Λ² R³ ⊗ V),
J_{1/2}(P)     ≅ A ⊗ (1 ⊕ V).
```

Indeed `2P ∘ X = X` keeps exactly the off-block entries between `L` and `M`.
The symmetric and skew versions of these blocks are both copies of `A`
(complete the lower block by its transpose or negative transpose). This works
without orienting `L` or choosing a basis in `M`.

The 7 has no fixed vector and a one-dimensional invariant pairing. Thus

```
B = E^G₂ ≅ A ⊗ (Sym² R³ ⊕ Λ² R³) ≅ A^{⊕9},   rank B = 18.
```

Let `a = w₁(L)`. Since `A ⊕ 1 ≅ 3L`, `w₁(A) = 3a = a`, so
**`w₁(B) = 9a = a`**. The loop of lines `[cos(t/2), sin(t/2), 0]` for
`0 ≤ t ≤ 2π` reverses a lift to the unit sphere. Consequently every real
metric connection on B has determinant holonomy **−1** around that loop.
No symmetry of the connection, choice of Berry gauge or energy minimization
is needed. This does not imply a single negative eigenvalue. For example,
taking nine copies of a metric connection on `A` gives nine negative modes.

Controls on the **same** real loop: the full bundle is `A^{⊕216}`. For a
fixed imaginary unit `f`, the SU(3) branching is `O = 2·1 ⊕ W₆` with `W₆`
of complex type. The singlet count per copy of `A` is `2·9 + 2·3 = 24`,
so `E^SU(3) ≅ A^{⊕24}`. Both bundles are orientable. The independent
fixed-point calculation in `half_turn_carrier_test.py` agrees. The swap
reverses either great circle; the two circles have identical fixed points.

## 2. Does the physical vacuum select B?

The [candidate action](../../foundations/02_action.md) fixes
`ω = (1 + i e₇)/2`, leaving SU(3), not G₂. It permits **complex** projectors.
The real loop bounds a hemisphere already in their CP¹: in Bloch coordinates
`(x,y,z) = (cos s sin t, sin s, cos s cos t)` contracts it as `s` goes from
0 to `π/2`. Thus B cannot extend over this disk as a real bundle. An exact
restriction to the real locus would need a dynamical or boundary reason.

### A frame-independent obstruction for the one-leg charge action

Test the [ladder number operator](../../compute/ladder_charges.py) on the
two complexified tangent octonions, with `J` neutral under this operator.
This is an explicit hypothesis, not the full signed SM charge assignment;
the [physics map](../../foundations/07_physics_map.md) has not identified
the tangent spinors with all fields. Work over C in this paragraph.

At one point write `T = U ⊕ (D ⊗ V)` and `J = R ⊕ (F ⊗ V)`, where
`dim(U,D,R,F) = (2,2,6,3)` and the multiplicity spaces are trivial under G₂.
Then `B = (U ⊗ R) ⊕ (D ⊗ F ⊗ δ)` with `δ = Σ eᵢ ⊗ eᵢ` on the sevens.
If `X ⊗ I` preserves B, the first summand forces `XU ⊆ U`. Applying it to
the second and comparing coefficients of each Jordan `eᵢ` forces
`X(d ⊗ eᵢ) = (Yd) ⊗ eᵢ` for one and the same `Y` for every `i`.
Hence an eigenvalue of X must have multiplicity at least seven.

Two copies of the ladder spectrum have multiplicities **2,6,6,2** at
`0,1/3,2/3,1`. No change of frame on the 16 can make this action preserve B.
This concerns the **whole** B as a channel; it does not prohibit a singlet
insertion in a larger invariant interaction.

### What the aligned operator actually selects

Choose the three oriented pairs `e_a e_b = f` through the fixed imaginary
unit. With `α = (L_a + i L_b)/2` and `Q = Σ α†α/3`, define
`K = i(6Q − 3I) = Σ L_a L_b`. Exact octonion multiplication gives

```
K = 3 L_f  on span(1,f),    K = −L_f  on W₆.
```

In particular `K` commutes with the stabilizer of `f`. Even replacing the
charge by `Q ⊗ I + I ⊗ Z` for arbitrary Jordan charge Z **in this aligned
frame** cannot preserve B: on `1 ⊗ r` with real Jordan slot `r ≠ 0`, the
component `f ⊗ r` from Q is outside B and cannot cancel against `1 ⊗ Zr`.

For the one-leg model the smallest Q-stable space containing the complexified
B is exactly the complexified **48** SU(3) singlets. A real slot generates
two directions (`1,f`); an imaginary contraction generates four, since its
`f` and `W₆` parts see distinct `K² = −9, −1` and each has two independent
iterates. This gives `2(6·2 + 3·4) = 48`. The ranks through successive
powers are `18 → 36 → 42 → 48 → 48`. Equality of dimensions suffices here
because K commutes with SU(3). This completion loses the real orientation
sign; we are not asserting a fixed holonomy for arbitrary unitary connections.

**Convention check.** The first CAR solution returned by `search_witt_basis()`
fixes index 1 but uses `(2,3),(4,5),(6,7)`. Its `−K²` splits the orthogonal
six as four eigenvalues 1 and two eigenvalues 9, incompatible with the
irreducible real six of the entrywise SU(3) fixing `e₁`. Reversing the last
pair aligns it. The spectrum alone does not check color alignment. The core
search and all credit policies are unchanged.

### Escape check: project to the neutral vacuum instead of closing under Q

The line `C(1 + i f)` really is neutral for the aligned convention. Its
projection on the first leg sends the real slots and the `f` part of each
imaginary contraction onto the nine SU(3)-fixed Jordan slots. This gives a
**different** charge-stable complex rank-18 sector `A_C^{⊕9}` over RP².
It is not B. It can inherit a sign on the real loop. But even this choice
does not force the loop:

* The SU(3)-fixed projectors are CP². At real projectors the neutral
  combination of symmetric and imaginary skew tangent blocks is one of the
  two complex tangent types (up to conjugation). Hence a possible extension
  is nine copies of `T^{1,0} CP²` or its conjugate. This is an extension of
  the projected complex bundle, **not** a derived charge connection.
* By the projective Euler sequence its determinant on CP¹ has degree `±27`.
  For the standard homogeneous connection the curvature is proportional to
  round area, so the determinant phase is `±27 Ω/2` modulo `2π`. Take
  `y = η sin² t`, `(x,z) = sqrt(1−y²)(sin t,cos t)`, `|η| < 1`. This keeps
  both original frame endpoints at `t = 0, π` and stays SU(3)-fixed.
  The cap area is `∫(1−y)dt = 2π−πη`, so the sign at `η=0` changes continuously
  as a complex phase. This variation need not preserve the swap as a symmetry
  of the path; the existing candidate action does not impose that constraint.
* In fact the kinetic term alone has zero first variation there, while the
  supplied nonzero area term has nonzero first variation, as in
  [the action audit](../../foundations/02_action.md#4-the-berry-term-changes-the-variation).
  Restricting the paths to be real would discard the variation by assumption.

Thus the topology test passes but physical selection does not. A new action
would need to protect a real or otherwise quantized transition **and** explain
its coupling to charge. Do not infer `π/432`, or even `π/18`, from the sign.

## Reproduce

From the repository root, Python standard library only:

```sh
python3 experiments/pi432_action_search/half_turn_carrier_test.py
python3 experiments/pi432_action_search/real_sector_charge.py
```
