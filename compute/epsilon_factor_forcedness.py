"""
F0 conditional factorization ranking: how does 16 x 27 rank among splits of 432?

Motivation
----------
`epsilon_symplectic_volume.py` shows that IF the group is Spin(9) x E6 and the
chosen irreducibles have dimensions 16 and 27, their product representation has
dimension 432. No symplectic volume is computed there.
That leaves two narrower questions this module addresses:

    of the ten ways to write 432 as a x b, which split best matches
    independently-derived carriers?
    and how does the product representation compare with selected
    simple-group fundamental representations?

This is the same "hardness to vary" discipline as `look_elsewhere.py`: a number
that factors many ways is weak evidence unless a factorization matches
independently-derived structure. Two complementary checks:

  R3  CARRIER-RANKING AUDIT. Enumerate every factor pair of 432. Score each factor
      by whether the framework already DERIVES a transition carrier of that
      dimension (16 = Delta_9 = dim OP^2 = Spin(9) spinor; 27 = dim J3(O) = E6
      minimal -- both derived elsewhere in the project).  Result: 16 x 27 is the
      UNIQUE factor pair whose BOTH factors are independently-derived carriers.
      Every other split has at most one meaningful factor (8 = dim O, 4 = dim H,
      36 = dim so(9), ...) and a structureless partner.

  R4  CATALOG SCAN. Scan the fundamental/minimal irreducible representations of
      selected simple Lie groups (su(n), so(n), and the
      exceptionals G2, F4, E6, E7, E8), recomputing each dimension from its root
      system with the Weyl formula. 432 is absent from the scanned lists, whereas
      it is exactly the (spinor) x (minimal) representation of Spin(9) x E6.
      This gives a product-group realization, but does not establish that the
      physical arena has product symmetry or exclude other simple-group reps.

The result is conditional: 16 x 27 is the unique split whose two factors are
marked as independently-derived carriers in this registry, and 432 is absent
from the scanned fundamental-representation lists. Neither result derives the
physical product symmetry or selects the carrier from CHO dynamics.

Honest scope (what this does NOT close)
---------------------------------------
* R3 ranks factor pairs against this module's carrier registry; the result
  depends on those prior classifications and does not derive either dimension.
* R4 is limited to the listed families and scan ranges. Large non-fundamental
  irreps can have dimension 432, and this scan does not establish a general
  single-simple-group no-go or favor product symmetry physically.

F0 is NOT promoted to DERIVED by this module.

Run:
    PYTHONDONTWRITEBYTECODE=1 python3 compute/epsilon_factor_forcedness.py
"""

from __future__ import annotations

import numpy as np

from epsilon_symplectic_volume import (
    positive_roots_from_cartan,
    simply_laced_dim,
    euclidean_dim,
    so9_positive_roots,
    e6_cartan,
)

DIM_ARENA = 432
DIM_DELTA9 = 16
DIM_J3O = 27


# --------------------------------------------------------------------------- #
#  R3 -- carrier-ranking registry                                              #
# --------------------------------------------------------------------------- #
#
# status meaning:
#   DERIVED_CARRIER  the framework derives a transition trace-space (phase-space
#                    carrier) of this dimension  -> score 2
#   ALGEBRA          a genuine C(x)H(x)O / symmetry dimension, but NOT a derived
#                    transition carrier (a count, a base algebra, or the symmetry
#                    Lie algebra itself)                                -> score 1
#   NONE             no canonical single object of this dimension       -> score 0
#
# A legitimate "phase space = carrier_A (x) carrier_B" factorization needs BOTH
# factors to be DERIVED_CARRIER.

DERIVED_CARRIER = "DERIVED_CARRIER"
ALGEBRA = "ALGEBRA"
NONE = "NONE"
SCORE = {DERIVED_CARRIER: 2, ALGEBRA: 1, NONE: 0}

REGISTRY = {
    1: ("trivial line", NONE),
    2: ("dim_R C", ALGEBRA),
    3: ("N_gen = rank J3(O) (a count, not a carrier)", ALGEBRA),
    4: ("dim_R H", ALGEBRA),
    6: ("-", NONE),
    8: ("dim_R O", ALGEBRA),
    9: ("Spin(9) vector R^9", ALGEBRA),
    12: ("-", NONE),
    16: ("dim Delta_9 = dim_R OP^2 = Spin(9) spinor", DERIVED_CARRIER),
    18: ("-", NONE),
    24: ("-", NONE),
    27: ("dim J3(O) = E6 minimal rep", DERIVED_CARRIER),
    36: ("dim so(9) = Spin(9) adjoint (symmetry, not carrier)", ALGEBRA),
    48: ("-", NONE),
    54: ("2 x 27 (not a single carrier)", NONE),
    72: ("hierarchy exponent (not a dimension)", NONE),
    108: ("-", NONE),
    144: ("-", NONE),
    216: ("-", NONE),
    432: ("the product arena itself", NONE),
}


def divisor_pairs(n):
    pairs = []
    for a in range(1, int(n ** 0.5) + 1):
        if n % a == 0:
            pairs.append((a, n // a))
    return pairs


def status_of(d):
    return REGISTRY.get(d, ("-", NONE))


def carrier_ranking_table(n=DIM_ARENA):
    rows = []
    for a, b in divisor_pairs(n):
        la, sa = status_of(a)
        lb, sb = status_of(b)
        rows.append({
            "pair": (a, b),
            "score": SCORE[sa] + SCORE[sb],
            "both_derived_carrier": sa == DERIVED_CARRIER and sb == DERIVED_CARRIER,
            "a": (a, la, sa),
            "b": (b, lb, sb),
        })
    rows.sort(key=lambda r: (-r["score"], r["pair"]))
    return rows


# --------------------------------------------------------------------------- #
#  R4 -- selected fundamental-representation catalog scan                     #
# --------------------------------------------------------------------------- #
def _cartan(n, edges):
    c = [[2 if i == j else 0 for j in range(n)] for i in range(n)]
    for a, b in edges:
        c[a][b] = -1
        c[b][a] = -1
    return c


def _fundamental_dims(n, edges):
    roots = positive_roots_from_cartan(_cartan(n, edges))
    out = []
    for m in range(n):
        hw = tuple(1 if i == m else 0 for i in range(n))
        out.append(round(simply_laced_dim(roots, hw)))
    return out


def _a_chain(n):                       # A_n : su(n+1)
    return [(i, i + 1) for i in range(n - 1)]


def _d_fork(n):                        # D_n : so(2n)
    return [(i, i + 1) for i in range(n - 2)] + [(n - 3, n - 1)]


def candidate_minimal_irreps(bound=2000):
    """Fundamental-representation dimensions (<= bound) of the candidate simple
    Lie groups, recomputed from root systems where simply-laced, plus the
    standard minimal dims of the non-simply-laced exceptionals.  Returns
    {label: sorted list of fundamental dims <= bound}."""
    groups = {}

    # A_n = su(n+1): fundamentals are the binomial dims
    for n in range(1, 9):
        groups[f"A{n}=su({n+1})"] = sorted(
            d for d in _fundamental_dims(n, _a_chain(n)) if d <= bound)

    # D_n = so(2n): vector, adjoint, exterior powers, two spinors
    for n in range(4, 9):
        groups[f"D{n}=so({2*n})"] = sorted(
            d for d in _fundamental_dims(n, _d_fork(n)) if d <= bound)

    # so(9) = B4 spinor (non-simply-laced): explicit Euclidean Weyl, highest
    # weights given directly in the orthogonal e_i basis.
    b4 = so9_positive_roots()
    groups["B4=so(9)"] = sorted({
        round(euclidean_dim(b4, [1, 0, 0, 0])),          # vector 9
        round(euclidean_dim(b4, [1, 1, 0, 0])),          # adjoint 36
        round(euclidean_dim(b4, [0.5, 0.5, 0.5, 0.5])),  # spinor 16
    })

    # E6 (simply-laced)
    groups["E6"] = sorted(
        d for d in [round(simply_laced_dim(positive_roots_from_cartan(e6_cartan()),
                    tuple(1 if i == m else 0 for i in range(6)))) for m in range(6)]
        if d <= bound)

    # E7, E8 (simply-laced)
    groups["E7"] = sorted(
        d for d in _fundamental_dims(7, [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (2, 6)])
        if d <= bound)
    groups["E8"] = sorted(
        d for d in _fundamental_dims(8,
            [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (2, 7)])
        if d <= bound)

    # Non-simply-laced exceptionals: standard minimal irrep dims (cited facts)
    groups["G2"] = [7, 14]
    groups["F4"] = [26, 52, 273, 1274]

    return groups


# --------------------------------------------------------------------------- #
#  Driver                                                                      #
# --------------------------------------------------------------------------- #
def main():
    rows = carrier_ranking_table()
    groups = candidate_minimal_irreps()

    print("=" * 78)
    print("  F0 CONDITIONAL FACTORIZATION-RANKING AUDIT")
    print("  How 16 x 27 ranks in the carrier registry and selected rep scan")
    print("=" * 78)
    print()
    print("  R3  Every factorization 432 = a x b, ranked by registry carrier score")
    print("  " + "-" * 74)
    print(f"  {'pair':>9}  {'score':>5}  {'both carriers':>13}   factors")
    for r in rows:
        a, la, sa = r["a"]
        b, lb, sb = r["b"]
        flag = "YES" if r["both_derived_carrier"] else ""
        print(f"  {r['pair'][0]:>4} x {r['pair'][1]:<3} {r['score']:>5}  "
              f"{flag:>13}   {a}:{sa}, {b}:{sb}")
    print()
    winners = [r for r in rows if r["both_derived_carrier"]]
    top = rows[0]
    print(f"  unique both-derived-carrier split : "
          f"{[r['pair'] for r in winners]}")
    print(f"  top score {top['score']} held by      : "
          f"{[r['pair'] for r in rows if r['score'] == top['score']]}")
    print(f"  16 = {REGISTRY[16][0]}")
    print(f"  27 = {REGISTRY[27][0]}")
    print()

    print("  R4  Is 432 in the scanned fundamental-representation lists?")
    print("  " + "-" * 74)
    all_fund = set()
    for label, dims in groups.items():
        all_fund.update(dims)
        marker = "  <-- contains 432" if DIM_ARENA in dims else ""
        print(f"  {label:<11}: {dims}{marker}")
    has_16 = 16 in all_fund
    has_27 = 27 in all_fund
    print()
    print(f"  432 in scanned fundamental reps       : {DIM_ARENA in all_fund}")
    print(f"  16 present (Spin(9) spinor)          : {has_16}")
    print(f"  27 present (E6 minimal)              : {has_27}")
    print(f"  => 16 x 27 is a (spinor)x(minimal) representation of Spin(9) x E6.")
    print("     This is a product-group realization, not a derived physical symmetry.")
    print()

    checks = {
        "exactly one factor pair has both factors as derived carriers":
            len(winners) == 1,
        "that unique pair is 16 x 27":
            winners and winners[0]["pair"] == (16, 27),
        "16 x 27 is the strict top-scoring split":
            top["pair"] == (16, 27)
            and sum(1 for r in rows if r["score"] == top["score"]) == 1,
        "16 is a derived carrier (Delta_9 = dim OP^2)":
            status_of(16)[1] == DERIVED_CARRIER,
        "27 is a derived carrier (dim J3(O))":
            status_of(27)[1] == DERIVED_CARRIER,
        "432 is absent from the scanned fundamental-representation lists":
            DIM_ARENA not in all_fund,
        "16 appears as a single-group fundamental (Spin(9) spinor)": has_16,
        "27 appears as a single-group fundamental (E6 minimal)": has_27,
        "E6 fundamental scan reproduces 27 and 78":
            27 in groups["E6"] and 78 in groups["E6"],
        "E7 scan reproduces 56 and 133":
            56 in groups["E7"] and 133 in groups["E7"],
        "E8 scan reproduces 248":
            248 in groups["E8"],
    }
    width = max(len(k) for k in checks)
    for name, ok_ in checks.items():
        print(f"  [{'PASS' if ok_ else 'FAIL'}] {name:<{width}}")
    ok = all(checks.values())
    print()
    print("  AUDIT STATUS:", "PASS" if ok else "FAIL",
          "- unique both-carrier split in the declared registry;")
    print("                  432 absent from the scanned fundamental-rep lists.")
    print("  F0 not promoted: physical product symmetry and carrier selection")
    print("                   remain to be derived from CHO dynamics.")
    print()
    return ok


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)
