"""Exact obstruction to a Hamiltonian F4 moment map directly on OP^2.

The homogeneous space OP^2 = F4/Spin(9) is not itself a coadjoint orbit.
This gate certifies the key representation-theoretic obstruction in the
project's exact Albert model: the Spin(9) stabilizer has no fixed covector in
f4*. A larger symplectic space or a reduction involving additional factors is
not ruled out. For compact semisimple F4, a Hamiltonian moment map can be
chosen equivariant, so this rules out the direct Hamiltonian action.
"""

from __future__ import annotations

from fractions import Fraction

import f4_breaking_vacuum_gate as algebra


def linear_combination(
    basis: list[list[list[Fraction]]], coefficients: list[Fraction]
) -> list[list[Fraction]]:
    out = [[Fraction(0)] * algebra.DIM for _ in range(algebra.DIM)]
    for coefficient, matrix in zip(coefficients, basis):
        if coefficient:
            for row in range(algebra.DIM):
                for column in range(algebra.DIM):
                    if matrix[row][column]:
                        out[row][column] += coefficient * matrix[row][column]
    return out


def main() -> bool:
    f4 = algebra.build_f4()
    assert len(f4) == 52

    e11 = algebra.frame_idempotent(0)
    images = [algebra.apply_op(derivation, e11) for derivation in f4]
    stabilizer_map = [
        [images[column][row] for column in range(len(f4))]
        for row in range(algebra.DIM)
    ]
    stabilizer_basis = algebra.nullspace(stabilizer_map, len(f4))
    assert len(stabilizer_basis) == 36

    stabilizer_matrices = [
        linear_combination(f4, coordinates) for coordinates in stabilizer_basis
    ]
    first = linear_combination(
        stabilizer_matrices, [index + 2 for index in range(len(stabilizer_basis))]
    )
    second = linear_combination(
        stabilizer_matrices,
        [index * index + 3 * index + 3 for index in range(len(stabilizer_basis))],
    )

    assert algebra.apply_op(first, e11) == [Fraction(0)] * algebra.DIM
    assert algebra.apply_op(second, e11) == [Fraction(0)] * algebra.DIM

    first_commutators = [algebra.commutator(first, derivation) for derivation in f4]
    second_commutators = [algebra.commutator(second, derivation) for derivation in f4]
    constraints = []
    for commutators in (first_commutators, second_commutators):
        for row in range(algebra.DIM):
            for column in range(algebra.DIM):
                constraints.append(
                    [matrix[row][column] for matrix in commutators]
                )
    common_centralizer = algebra.nullspace(constraints, len(f4))
    assert len(common_centralizer) == 0

    print("Moment-map obstruction on OP^2 (exact rational linear algebra)")
    print(f"  dim f4: {len(f4)}")
    print(f"  dim stabilizer of E11: {len(stabilizer_basis)}")
    print("  common centralizer of two stabilizer elements in f4: 0")
    print("  => (f4*)^Spin(9) = 0, under the invariant form on compact f4.")
    print("  => an equivariant F4 moment map on OP^2 would vanish everywhere.")
    print("  => transitivity would force its symplectic form to vanish: impossible.")
    print("  direct Hamiltonian OP^2 route: KILLED")
    print("  larger symplectic carrier/reduction route: OPEN")
    return True


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)
