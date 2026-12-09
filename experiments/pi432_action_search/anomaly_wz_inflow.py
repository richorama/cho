"""Probe 2: anomaly / WZ / inflow route for pi/432.

The finite KO-theta route is killed. This probe asks whether a boundary
Wess-Zumino or anomaly-inflow normalization can select denominator 432 and
integer level 1. It also checks the conventional four-dimensional perturbative
gauge-anomaly route exactly: there are no cubic Weyl invariants for the candidate
semisimple groups Spin(9), F4, and E6.

The denominator factor search is arithmetic only. The cubic-invariant result
rules out only ordinary local four-dimensional gauge-anomaly descent for these
groups; it does not rule out global anomalies or an independently derived
sigma-model WZ term.
"""

from __future__ import annotations

from dataclasses import dataclass
from fractions import Fraction
import itertools


TARGET_DENOMINATOR = 432


@dataclass(frozen=True)
class Factor:
    label: str
    value: int
    kind: str


FACTORS = (
    Factor("dim H", 4, "division-algebra dimension"),
    Factor("rank F4", 4, "rank"),
    Factor("hvee Spin(9)", 7, "dual Coxeter number"),
    Factor("dim O", 8, "division-algebra dimension"),
    Factor("hvee F4", 9, "dual Coxeter number"),
    Factor("hvee E6", 12, "dual Coxeter number"),
    Factor("dim Delta_9", 16, "carrier dimension"),
    Factor("dim J3(O)", 27, "carrier dimension"),
    Factor("dim F4", 52, "group dimension"),
    Factor("dim E6", 78, "group dimension"),
)

# Cartan matrices in the simple-root basis. For a simple reflection s_i,
# s_i(alpha_j) = alpha_j - A_ij alpha_i.
CARTAN_MATRICES = {
    "A2 control": (
        (2, -1),
        (-1, 2),
    ),
    "Spin(9) (B4)": (
        (2, -1, 0, 0),
        (-1, 2, -1, 0),
        (0, -1, 2, -2),
        (0, 0, -1, 2),
    ),
    "F4": (
        (2, -1, 0, 0),
        (-1, 2, -1, 0),
        (0, -2, 2, -1),
        (0, 0, -1, 2),
    ),
    "E6": (
        (2, 0, -1, 0, 0, 0),
        (0, 2, 0, -1, 0, 0),
        (-1, 0, 2, -1, 0, 0),
        (0, -1, -1, 2, -1, 0),
        (0, 0, 0, -1, 2, -1),
        (0, 0, 0, 0, -1, 2),
    ),
}


def _monomials(total: int, variables: int) -> list[tuple[int, ...]]:
    if variables == 1:
        return [(total,)]
    return [
        (first, *tail)
        for first in range(total + 1)
        for tail in _monomials(total - first, variables - 1)
    ]


def _multiply_polynomials(
    left: dict[tuple[int, ...], int],
    right: dict[tuple[int, ...], int],
) -> dict[tuple[int, ...], int]:
    product: dict[tuple[int, ...], int] = {}
    for left_monomial, left_coefficient in left.items():
        for right_monomial, right_coefficient in right.items():
            monomial = tuple(
                left_power + right_power
                for left_power, right_power in zip(left_monomial, right_monomial)
            )
            product[monomial] = (
                product.get(monomial, 0) + left_coefficient * right_coefficient
            )
    return product


def _exact_rank(rows: list[list[int]]) -> int:
    matrix = [[Fraction(value) for value in row] for row in rows]
    if not matrix:
        return 0

    rank = 0
    for column in range(len(matrix[0])):
        pivot = next(
            (row for row in range(rank, len(matrix)) if matrix[row][column]),
            None,
        )
        if pivot is None:
            continue
        matrix[rank], matrix[pivot] = matrix[pivot], matrix[rank]
        pivot_value = matrix[rank][column]
        matrix[rank] = [value / pivot_value for value in matrix[rank]]
        for row in range(len(matrix)):
            if row == rank or not matrix[row][column]:
                continue
            multiplier = matrix[row][column]
            matrix[row] = [
                value - multiplier * pivot_entry
                for value, pivot_entry in zip(matrix[row], matrix[rank])
            ]
        rank += 1
        if rank == len(matrix):
            break
    return rank


def degree_three_weyl_invariant_dimension(cartan: tuple[tuple[int, ...], ...]) -> int:
    """Compute cubic Weyl invariants by exact reflection-matrix elimination."""
    variables = len(cartan)
    monomials = _monomials(3, variables)
    monomial_index = {monomial: index for index, monomial in enumerate(monomials)}
    constraints: list[list[int]] = []

    for simple_root in range(variables):
        reflection = [
            [
                int(row == column)
                - (cartan[simple_root][column] if row == simple_root else 0)
                for column in range(variables)
            ]
            for row in range(variables)
        ]
        action = [[0] * len(monomials) for _ in monomials]

        for column, exponent in enumerate(monomials):
            polynomial = {(0,) * variables: 1}
            for variable, power in enumerate(exponent):
                linear_form = {
                    tuple(int(index == term) for index in range(variables)):
                        reflection[variable][term]
                    for term in range(variables)
                    if reflection[variable][term]
                }
                for _ in range(power):
                    polynomial = _multiply_polynomials(polynomial, linear_form)
            for monomial, coefficient in polynomial.items():
                action[monomial_index[monomial]][column] = coefficient

        constraints.extend(
            [
                [
                    action[row][column] - int(row == column)
                    for column in range(len(monomials))
                ]
                for row in range(len(monomials))
            ]
        )

    return len(monomials) - _exact_rank(constraints)


def exact_channels(max_width: int = 3) -> list[tuple[Factor, ...]]:
    found = []
    for width in range(2, max_width + 1):
        for combo in itertools.combinations(FACTORS, width):
            product = 1
            for factor in combo:
                product *= factor.value
            if product == TARGET_DENOMINATOR:
                found.append(combo)
    return found


def labels(combo: tuple[Factor, ...]) -> tuple[str, ...]:
    return tuple(factor.label for factor in combo)


def main() -> bool:
    channels = exact_channels()
    label_sets = {labels(combo) for combo in channels}
    cubic_dimensions = {
        group: degree_three_weyl_invariant_dimension(cartan)
        for group, cartan in CARTAN_MATRICES.items()
    }

    print("[A] Conventional four-dimensional perturbative gauge anomaly")
    print("  finite KO theta: killed in core; do not restart it here")
    print("  Exact degree-three Weyl-invariant dimensions:")
    for group in ("Spin(9) (B4)", "F4", "E6"):
        print(f"    {group}: {cubic_dimensions[group]}")
    print(f"    A2 positive control: {cubic_dimensions['A2 control']}")
    print("  By Chevalley restriction, no cubic invariant means no tr(F^3) term.")
    print("  Semisimple groups also have no linear invariant for a mixed term.")

    print("\n[B] Exact denominator factor combinations (arithmetic only)")
    for combo in channels:
        product = 1
        for factor in combo:
            product *= factor.value
        joined = " * ".join(f"{factor.label}={factor.value}" for factor in combo)
        kinds = "; ".join(f"{factor.label}: {factor.kind}" for factor in combo)
        print(f"  {joined} -> {product}")
        print(f"    {kinds}")

    print("\n[C] Scope of this negative result")
    print("  Ordinary local 4D gauge-anomaly descent for Spin(9), F4, E6 cannot")
    print("  select 1/432: its required cubic invariant is absent.")
    print("  Global anomalies and an intrinsic boundary sigma-model WZ term remain open.")
    print("  The arithmetic factor combinations do not identify either mechanism.")

    print("\n[V] Sandbox verdict")
    print("  exact cubic-invariant no-go: PASS")
    print("  arithmetic factor search: PASS, non-derivational")
    print("  broader WZ/inflow derivation: OPEN")

    assert cubic_dimensions["A2 control"] == 1
    assert all(cubic_dimensions[group] == 0 for group in ("Spin(9) (B4)", "F4", "E6"))
    assert ("dim Delta_9", "dim J3(O)") in label_sets
    assert ("dim H", "hvee F4", "hvee E6") in label_sets
    assert channels, "no exact WZ/anomaly denominator channels found"
    return True


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)
