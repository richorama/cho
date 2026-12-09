"""Multi-factor carrier gate (Track 2): is the pi/432 carrier forced to TWO factors?

This probe attacks residual knob (1) that `uniqueness_gate.py` named but did NOT
remove.  That gate proved:

    among factor PAIRS of 432, only (16, 27) has both entries in the declared
    irreducible-module dimension catalog. Other divisors (3, 6, 8, 9, 36) are
    irreducible-module dimensions individually.

But it flagged, honestly, that the result is conditional on a *two-factor ansatz*:
"why a tensor of exactly TWO irreducibles?"  If the carrier were allowed three or
more irreducible factors, is 16 * 27 still forced?  This gate answers that exactly.

The question
------------
Enumerate EVERY multiplicative decomposition

    432 = d_1 * d_2 * ... * d_k        (k >= 1, each d_i > 1)

in which every factor d_i is an irreducible-module dimension of the CHO
structure-group chain (the same IRREP_DIMS the uniqueness gate uses, imported here
so there is one source of truth).  Then ask whether k = 2 is forced.

What this gate establishes (exact integer arithmetic)
-----------------------------------------------------
  [A] The complete list: 432 has exactly FIVE irrep-dimension decompositions --
      one with k=2, two with k=3, two with k=4 (none with k=1 or k>=5).
  [B] So "exactly two factors" is NOT forced by irreducibility alone: there are
      genuine 3- and 4-factor carriers (e.g. 3*9*16 and 6*8*9). Knob (1) is REAL.
  [C] BUT if the carrier is already required to contain the Jordan module
      J3(O) as an irreducible 27, that dimension occurs in exactly ONE of the
      five decompositions: (16, 27). This is a conditional dimension result,
      not a choice of group or a derivation of the Jordan carrier.
  [D] Why the dim-27 look-alike is not Schur-equivalent: 3 (x) 3 (x) 3 has the
      right dimension (27) but is REDUCIBLE as an SU(3) module,
          3 (x) 3 (x) 3 = 10 (+) 8 (+) 8 (+) 1   (Fulton-Harris),
      so Schur's lemma gives BLOCK weights (1/10, 1/8, 1/8, 1) on it, never the
      flat 1/27 that the irreducible 27 carries (Theorem B). The flat-1/27 weight
      -- the very thing that fixes the 1/432 of eps0^2 -- rules out this
      reducible tensor-cube look-alike, but does not choose among irreducible
      27-dimensional modules such as E6's and G2's.
  [E] Conditional consequence: once the carrier is specified to contain the
      E6/J3(O) 27, the two-factor shape follows arithmetically. This does not
      derive why CHO must use that module: G2 has a distinct real irreducible 27
      (Sym^2_0(R^7)) with the same dimension and Schur weight, but without the
      Albert Jordan structure. F4's 27 instead splits 1+26, and 26 does not
      divide 432. The group/carrier identity remains open.

Honest scope / what this does NOT do
------------------------------------
This sharpens a conditional dimension result; it does not manufacture a positive.
It does NOT derive that the carrier is J3(O), select E6 rather than another
group acting irreducibly in dimension 27, select the WZ level, or derive pi/432
from a CHO action. It moves NO Bayes credit and does NOT flip the scoreboard.

Quarantined: imports only the irrep table from uniqueness_gate (same sandbox),
nothing from the core model, moves no Bayes credit. No scipy / no numpy. Pure
exact integer / Fraction arithmetic.
Run:
    PYTHONDONTWRITEBYTECODE=1 python3 experiments/pi432_action_search/multi_factor_carrier_gate.py
"""

from __future__ import annotations

from collections import Counter
from fractions import Fraction

from uniqueness_gate import IRREP_DIMS, TARGET


# Irreducible-module dimensions that DIVIDE 432 -- the only ones that can appear
# as a factor in a multiplicative decomposition of 432.
IRREP_DIVISORS: tuple[int, ...] = tuple(sorted(d for d in IRREP_DIMS if TARGET % d == 0))

CARRIER = (16, 27)                 # spinor Delta_9 (x) Jordan J3(O)
JORDAN_DIM = 27                    # E6-minuscule J3(O); irreducible => flat 1/27 (Theorem B)
SPINOR_DIM = 16                    # Spin(9) real spinor Delta_9 = OP^2 tangent
F4_FUNDAMENTAL = 26                # traceless Albert algebra; the F4 reading of the 27-space

# SU(3) Clebsch-Gordan for the fundamental cube (Fulton-Harris, "Representation
# Theory"): 3 (x) 3 = 6 (+) 3bar; then (6 (+) 3bar) (x) 3 = 10 (+) 8 (+) 8 (+) 1.
# The dim-27 tensor cube is REDUCIBLE; this is its irreducible content.
SU3_CUBE_BRANCHING = (10, 8, 8, 1)   # dims sum to 27, four irreducible blocks


def irrep_decompositions(n: int, factors: tuple[int, ...], min_factor: int = 2) -> list[tuple[int, ...]]:
    """All non-decreasing multisets drawn from `factors` (each > 1) with product n.

    Each multiset is generated exactly once (factors kept non-decreasing via
    `min_factor`). The length-1 decomposition (n,) is included iff n itself is an
    allowed factor.
    """
    out: list[tuple[int, ...]] = []
    for f in factors:
        if f < min_factor:
            continue
        if f == n:
            out.append((f,))
        elif n % f == 0 and f < n:
            for tail in irrep_decompositions(n // f, factors, f):
                out.append((f,) + tail)
    return out


def schur_weight(decomp: tuple[int, ...]) -> Fraction:
    """Flat Schur averaging weight of a tensor product of irreducibles = prod 1/d_i."""
    w = Fraction(1, 1)
    for d in decomp:
        w *= Fraction(1, d)
    return w


def main() -> bool:
    ok = True

    print("=" * 78)
    print("MULTI-FACTOR CARRIER GATE: is pi/432 forced to TWO irreducible factors?")
    print("=" * 78)
    print(f"  target 432 = {TARGET};  irreducible-module dims dividing it:")
    print(f"    {IRREP_DIVISORS}")
    print(f"    ({', '.join(f'{d}={IRREP_DIMS[d]}' for d in IRREP_DIVISORS)})")

    decomps = irrep_decompositions(TARGET, IRREP_DIVISORS, 2)
    by_k: dict[int, list[tuple[int, ...]]] = {}
    for d in decomps:
        by_k.setdefault(len(d), []).append(d)

    # ---- [A] the complete list -------------------------------------------
    print("\n[A] Every irrep-dimension decomposition of 432")
    for k in sorted(by_k):
        for d in sorted(by_k[k]):
            print(f"    k={k}: {' * '.join(map(str, d)):<16} weight = prod 1/d_i = {schur_weight(d)}")
    print(f"  total decompositions: {len(decomps)}  (by k: "
          f"{ {k: len(v) for k, v in sorted(by_k.items())} })")

    # ---- [B] two-factor is not forced by irreducibility alone ------------
    two_factor = sorted(by_k.get(2, []))
    multi_factor = [d for d in decomps if len(d) >= 3]
    print("\n[B] Is k=2 forced by 'every factor irreducible' alone?")
    print(f"  k=2 carriers .............. {two_factor}")
    print(f"  k>=3 carriers ............. {sorted(multi_factor)}")
    print(f"  => NO: {len(multi_factor)} carriers with 3+ irreducible factors exist,")
    print(f"     so 'exactly two factors' is a genuine ansatz (knob 1 is real).")

    # ---- [C] the J3(O) 27 dimension occurs in one decomposition -----------
    contain_27 = sorted(d for d in decomps if JORDAN_DIM in d)
    contain_16 = sorted(d for d in decomps if SPINOR_DIM in d)
    print("\n[C] If J3(O) is already required as an irreducible 27")
    print(f"  decompositions containing the irreducible 27 : {contain_27}")
    print(f"  decompositions containing the spinor 16 ..... : {contain_16}")
    print(f"  => the dimension 27 occurs in {len(contain_27)} decomposition; "
          f"16 occurs in {len(contain_16)}.")
    print("  The unique such factorization is (16, 27), conditional on selecting J3(O).")

    # ---- [D] the dim-27 look-alike is reducible --------------------------
    cube_sum = sum(SU3_CUBE_BRANCHING)
    print("\n[D] Why 3*3*3 (same dim 27) is not a Schur-equivalent substitute")
    print(f"  3 (x) 3 (x) 3 = {' (+) '.join(map(str, SU3_CUBE_BRANCHING))}  "
          f"(dims sum to {cube_sum}); REDUCIBLE.")
    print(f"  irreducible 27 -> flat Schur weight 1/27 (Theorem B).")
    print(f"  reducible 3^(x)3 -> block weights {tuple(f'1/{b}' for b in SU3_CUBE_BRANCHING)}, "
          f"never a single 1/27.")
    print("  The flat 1/27 rules out this reducible cube, but not other irrep 27s.")

    # ---- [E] group-origin ambiguity --------------------------------------
    f4_divides = (TARGET % F4_FUNDAMENTAL == 0)
    print("\n[E] Group/carrier identity is not fixed by dimension or irreducibility")
    print("  G2 has a distinct real irreducible 27 = Sym^2_0(R^7), not the Albert module.")
    print(f"  Supporting exact fact: the F4 alternative dim 26 divides 432? {f4_divides} "
          f"(432/26 = {TARGET / F4_FUNDAMENTAL:.3f}).")
    print("  The E6/J3(O) identity must be derived; F4's reducible 1+26 is distinct.")

    # ---- [V] verdict ------------------------------------------------------
    print("\n[V] Sandbox verdict")
    print("  two-factor forced by irreducibility alone : NO (5 carriers; k=2,3,4)")
    print("  two-factor given J3(O) as a factor        : YES (dimension arithmetic)")
    print("  group/carrier identity from dimensions    : NOT selected (G2 also has an irrep 27)")
    print("  pi/432 forced from CHO dynamics           : still OPEN (no dynamics derived here)")
    print("=" * 78)

    # --- tripwires (exact) -------------------------------------------------
    assert SPINOR_DIM * JORDAN_DIM == TARGET == 432
    assert set(IRREP_DIVISORS) == {3, 6, 8, 9, 16, 27, 36}
    # [A] exactly five decompositions, distributed 1/2/2 across k = 2/3/4
    assert len(decomps) == 5
    assert {k: len(v) for k, v in by_k.items()} == {2: 1, 3: 2, 4: 2}
    assert 1 not in by_k and not any(k >= 5 for k in by_k)
    # [B] k=2 unique dimension decomposition, but 3+ factor decompositions exist
    assert two_factor == [(16, 27)]
    assert (3, 9, 16) in decomps and (6, 8, 9) in decomps
    assert (3, 3, 3, 16) in decomps and (3, 3, 6, 8) in decomps
    assert len(multi_factor) == 4
    # [C] the J3(O) dimension occurs in only the two-factor decomposition
    assert contain_27 == [(16, 27)]
    assert len(contain_16) == 3
    # every decomposition has the SAME flat weight 1/432 (dim identity), so the
    # weight cannot distinguish them -- only irreducibility of the FACTOR can:
    assert all(schur_weight(d) == Fraction(1, 432) for d in decomps)
    # [D] the dim-27 look-alike really is reducible into >1 block, none of dim 27
    assert cube_sum == JORDAN_DIM
    assert len(SU3_CUBE_BRANCHING) > 1 and JORDAN_DIM not in SU3_CUBE_BRANCHING
    assert "G2" in IRREP_DIMS[JORDAN_DIM]
    # [E] the F4 26 reading cannot even multiplicatively reach 432
    assert TARGET % F4_FUNDAMENTAL != 0
    return ok


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)
