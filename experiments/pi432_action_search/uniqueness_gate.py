"""Conditional dimension-uniqueness gate for the pi/432 carrier.

This probe sharpens the carrier question. `moment_map_orbit_quantization.py`
already checks that `Delta_9 x J3(O) = 16 * 27` is the unique product equal to
432 *within a hand-curated 12-element catalog* of CHO dimensions. That is honest
but soft: the catalog selection is itself a choice. Here we ask the harder,
filter-based question that the durable decomposition

    eps0^2 = Phi = (Berry/WZ half-flux pi) * (1/432),   432 = 16 * 27

actually rests on:

    Of ALL ways to split 432, which pairs have BOTH entries in the declared
    irreducible-module dimension catalog, so Schur's lemma fixes each factor's
    averaging weight to 1/dim (Theorem B)?

Conditional dimension result and unresolved selection
------------------------------------------------------
The point of this gate is NOT to produce 432 again (every gate here can). It
checks how many dimension splits survive a Schur-flat / irreducible-module
filter. The unique pair of dimensions in the catalog is not a unique pair of
groups or carrier geometries: the same dimension and Schur factors have other
origins.

What this gate establishes (exact arithmetic)
---------------------------------------------
  [A] Integer-factorization freedom: 432 has nine nontrivial factor pairs.
  [B] Loose CHO numerology is NON-unique: at least two of those pairs are built
      from CHO-meaningful integers (e.g. 16*27 AND 18*24 and 6*72), so "432 is
      obviously 16*27" is KILLED as a standalone argument.
  [C] Schur-irreducibility filter: among factor pairs of 432, only (16, 27)
      has BOTH entries in the declared CHO irreducible-module dimension catalog.
      Several other divisors are irreducible-module dimensions by themselves.
      Thus (16, 27) is the unique two-factor DIMENSION split in this catalog.
  [D] Group-origin ambiguity: 16 and 27 each have other irreducible real
      realizations (e.g. the SO(16) vector and the G2 27). Dimensions and Schur
      flatness do not choose Spin(9) or E6.
  [E] Level ambiguity: integrality permits every k in Z, not just k=+-1.
  [F] Look-elsewhere base rate: how special is "factors into two irreps" anyway?

Honest scope / kill condition
-----------------------------
The result in [C] is only a dimension-pair statement within the declared
catalog. It does not choose the acting groups or identify the 27-space with the
Albert algebra. For example, the real irreducible G2 module Sym^2_0(R^7) has dimension 27, and
the SO(16) vector has dimension 16. Thus SO(16) x G2 supplies another real
orthogonal 432-dimensional irreducible product representation with the same
Schur weight. It is not the OP^2 x J3(O) carrier; distinguishing the geometries
requires deriving the Jordan carrier, not just its dimensions or irreducibility.
The gate also does not select a nonzero primitive WZ level: integrality permits
k=0 and all integer multiples, while |k|=1 is a minimal-nonzero-level choice.

KILL: any inequivalent carrier/group/level choice shown to arise from the full
CHO dynamics would invalidate a uniqueness claim; this gate alone cannot rule
such alternatives out.

Quarantined: imports nothing from the core model, moves no Bayes credit.
No scipy / no numpy. Pure exact arithmetic.
Run:
    PYTHONDONTWRITEBYTECODE=1 python3 experiments/pi432_action_search/uniqueness_gate.py
"""

from __future__ import annotations

from dataclasses import dataclass
from fractions import Fraction
import itertools


TARGET = 432  # the eps0^2 = pi/432 denominator; 432 = 16 * 27 = 2^4 * 3^3
SPIN9_SPINOR_DIM = 16
J3O_DIM = 27
SCHUR_WEIGHT = Fraction(1, SPIN9_SPINOR_DIM) * Fraction(1, J3O_DIM)


# ----------------------------------------------------------------------------
# Dimensions of IRREDUCIBLE modules of the CHO structure-group chain, with
# provenance. On each such module Schur's lemma forces a FLAT averaging weight
# 1/dim (this is exactly what makes the 1/432 of Theorem B rigid). Standard
# rep-theory facts (Adams, "Lectures on Exceptional Lie Groups"; Fulton-Harris).
# ----------------------------------------------------------------------------
IRREP_DIMS: dict[int, str] = {
    3: "SU(3) fundamental 3",
    6: "SU(3) sextet 6 / Spin(6) vector",
    7: "G2 fundamental = Im(O)",
    8: "Spin(8) vector 8v (octonions)",
    9: "Spin(9) vector 9",
    14: "G2 adjoint 14",
    16: "Spin(9) real spinor Delta_9 (= OP^2 tangent space)",
    26: "F4 fundamental (traceless Albert) 26",
    27: "E6 minuscule 27 = J3(O)  (also the G2 27)",
    28: "Spin(8) adjoint so(8) 28",
    36: "Spin(9) adjoint so(9) 36",
    52: "F4 adjoint 52",
    78: "E6 adjoint 78",
}

# Integers that are CHO-"meaningful" but are NOT irreducible-module dimensions:
# root/structure counts that loose dimensional numerology would also accept.
# Their presence is what shows integer-level counting is non-unique. Provenance
# from the repo's own usage (higgs_quartic_geometry.py and the root lattices).
STRUCTURE_COUNTS: dict[int, str] = {
    18: "lambda/eps0^2 = 432/24 (appears in the Higgs-quartic geometry)",
    24: "|roots(D4 = so(8))| = Higgs quartic lambda integer (pi/24)",
    72: "|roots(E6)| = 72",
}

# Standard representation-theory inputs; the arithmetic below does not prove
# these module classifications or their compatibility with a CHO action.
REPRESENTATION_ORIGINS = {
    16: ("Spin(9) real spinor Delta_9", "SO(16) real vector"),
    27: ("E6 minuscule / J3(O)", "G2 real Sym^2_0(R^7)"),
}
WZ_LEVELS = (-2, -1, 0, 1, 2)

MEANINGFUL = {**{d: ("irrep", t) for d, t in IRREP_DIMS.items()},
              **{d: ("structure", t) for d, t in STRUCTURE_COUNTS.items()}}


@dataclass(frozen=True)
class Pair:
    a: int
    b: int

    @property
    def product(self) -> int:
        return self.a * self.b


def factor_pairs(n: int) -> tuple[Pair, ...]:
    """All unordered factor pairs (a, b) with 1 < a <= b and a*b == n."""
    out = []
    a = 2
    while a * a <= n:
        if n % a == 0:
            out.append(Pair(a, n // a))
        a += 1
    return tuple(out)


def both_in(pair: Pair, table) -> bool:
    return pair.a in table and pair.b in table


def irrep_factor_pairs(n: int) -> tuple[Pair, ...]:
    return tuple(p for p in factor_pairs(n) if both_in(p, IRREP_DIMS))


def meaningful_factor_pairs(n: int) -> tuple[Pair, ...]:
    return tuple(p for p in factor_pairs(n) if both_in(p, MEANINGFUL))


def base_rate(window_hi: int) -> tuple[int, int, int]:
    """Over n in [2, window_hi]: (#with >=1 irrep split, #with exactly 1, total)."""
    total = window_hi - 1
    has_any = 0
    has_exactly_one = 0
    for n in range(2, window_hi + 1):
        k = len(irrep_factor_pairs(n))
        if k >= 1:
            has_any += 1
        if k == 1:
            has_exactly_one += 1
    return has_any, has_exactly_one, total


def g2_dimension(a: int, b: int) -> Fraction:
    """Weyl dimension formula for G2 highest weight a*w1 + b*w2."""
    numerator = (
        (a + 1) * (b + 1) * (a + b + 2)
        * (a + 2 * b + 3) * (a + 3 * b + 4)
        * (2 * a + 3 * b + 5)
    )
    return Fraction(numerator, 120)


def main() -> bool:
    print("=" * 78)
    print("PI/432 CARRIER UNIQUENESS GATE")
    print("=" * 78)

    all_pairs = factor_pairs(TARGET)
    meaningful = meaningful_factor_pairs(TARGET)
    irreps = irrep_factor_pairs(TARGET)

    print("\n[A] Integer-factorization freedom of 432")
    print(f"  432 = 2^4 * 3^3 ; nontrivial unordered factor pairs: {len(all_pairs)}")
    for p in all_pairs:
        print(f"    {p.a:>3} * {p.b:<3}")

    print("\n[B] Loose CHO numerology is NON-unique")
    print("  Pairs whose BOTH factors are CHO-meaningful (irrep dim OR structure count):")
    for p in meaningful:
        ka, _ = MEANINGFUL[p.a]
        kb, _ = MEANINGFUL[p.b]
        print(f"    {p.a:>3} ({ka:<9}) * {p.b:<3} ({kb})")
    print(f"  => {len(meaningful)} CHO-meaningful splits exist, so 'obviously 16*27' is KILLED.")

    print("\n[C] Schur-irreducibility filter (dimension pairs in the declared catalog)")
    print("  Only these factors of 432 are irreducible-module dimensions:")
    for d in sorted(d for d in _divisors(TARGET) if d in IRREP_DIMS):
        print(f"    {d:>3} : {IRREP_DIMS[d]}")
    print("  Pairs with BOTH factors irreducible-module dimensions:")
    for p in irreps:
        print(f"    {p.a} * {p.b}  ->  weight 1/{p.a} * 1/{p.b} = {Fraction(1, p.a) * Fraction(1, p.b)}")
    if len(irreps) == 1:
        print("  => UNIQUE two-factor dimension split: (16, 27), within this catalog.")
    else:
        print(f"  => {len(irreps)} two-factor dimension splits survive.")

    print("\n[D] Group-origin ambiguity not resolved by the dimension filter")
    for dim, origins in REPRESENTATION_ORIGINS.items():
        print(f"  dim {dim}: " + " ; ".join(origins))
    print(f"  G2 highest weight 2*w1 has Weyl dimension {g2_dimension(2, 0)}.")
    print("  Spin(9) x G2 also has an irreducible 16x27 product (same Schur weight).")
    print("  SO(16) x G2 gives another real irreducible product representation of dimension 432.")
    print(f"  Its Schur weight is 1/16 * 1/27 = {Fraction(1, 16) * Fraction(1, 27)}.")
    print("  This is not OP^2 x J3(O); selecting that carrier needs extra structure.")

    print("\n[E] WZ level ambiguity")
    print("  Filling independence permits every integer k, including k=0.")
    for k in WZ_LEVELS:
        print(f"  k={k:>2}: normalized coefficient = ({k}/432) * pi")
    print("  |k|=1 is the primitive nonzero level, not selected by integrality alone.")

    has_any, has_one, total = base_rate(2 * TARGET)
    print("\n[F] Look-elsewhere base rate (how special is 'two irreps' alone?)")
    print(f"  integers n in [2, {2 * TARGET}] : {total}")
    print(f"  with >= 1 two-irrep split       : {has_any} ({100.0 * has_any / total:.1f}%)")
    print(f"  with exactly one such split     : {has_one} ({100.0 * has_one / total:.1f}%)")
    print("  => a unique two-irrep split is a real but not rare property (~5%):")
    print("     it is shared by dozens of integers here, so it does not single out")
    print("     432 by itself. Any forcing argument must derive the specific module")
    print("     identities (Delta_9 and J3(O)), not rely on unique factorability.")

    print("\n[V] Sandbox verdict")
    print("  naive '432 factors uniquely'        : KILLED (9 splits; >=2 CHO-meaningful)")
    print("  dimension split (16,27)             : UNIQUE in the declared catalog")
    print("  group/carrier and primitive level    : NOT selected by this filter")
    print("  pi/432 forced from CHO dynamics      : OPEN")
    print("=" * 78)

    # --- tripwires (exact) -------------------------------------------------
    assert TARGET == SPIN9_SPINOR_DIM * J3O_DIM == 432
    assert SCHUR_WEIGHT == Fraction(1, 432)
    # [A] nine nontrivial factor pairs of 432
    assert len(all_pairs) == 9
    # [B] integer numerology is non-unique: more than one CHO-meaningful split
    assert len(meaningful) >= 2
    assert Pair(16, 27) in meaningful and Pair(18, 24) in meaningful
    # [C] The catalog has one two-factor dimension split, not one group origin.
    assert irreps == (Pair(16, 27),)
    assert 16 in IRREP_DIMS and 27 in IRREP_DIMS
    assert "G2" in IRREP_DIMS[27]
    assert 16 * 27 == TARGET
    assert Fraction(1, 16) * Fraction(1, 27) == Fraction(1, TARGET)
    # [D] Group choice and WZ level are not selected by dimensions/integrality.
    assert "SO(16)" in REPRESENTATION_ORIGINS[16][1]
    assert "G2" in REPRESENTATION_ORIGINS[27][1]
    assert "J3(O)" in REPRESENTATION_ORIGINS[27][0]
    assert g2_dimension(1, 0) == 7
    assert g2_dimension(0, 1) == 14
    assert g2_dimension(2, 0) == 27
    assert 7 * 8 // 2 - 1 == g2_dimension(2, 0)
    assert 0 in WZ_LEVELS and 2 in WZ_LEVELS and -2 in WZ_LEVELS
    assert {Fraction(k, TARGET) for k in WZ_LEVELS} == {
        Fraction(-2, TARGET), Fraction(-1, TARGET), Fraction(0, 1),
        Fraction(1, TARGET), Fraction(2, TARGET),
    }
    # robustness: no OTHER divisor of 432 is an irreducible-module dimension
    other_divisor_irreps = [d for d in _divisors(TARGET)
                            if d in IRREP_DIMS and d not in (16, 27)]
    for d in other_divisor_irreps:
        assert (TARGET // d) not in IRREP_DIMS, (d, TARGET // d)
    # [D] the F4-vs-E6 knob is real: 27 = 1 + 26 under F4
    assert 1 + 26 == 27
    return True


def _divisors(n: int) -> tuple[int, ...]:
    out = []
    d = 1
    while d * d <= n:
        if n % d == 0:
            out.append(d)
            if d != n // d:
                out.append(n // d)
        d += 1
    return tuple(sorted(out))


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)
