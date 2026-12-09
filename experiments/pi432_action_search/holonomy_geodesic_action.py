"""A variational holonomy bridge from a determinant half-turn to pi/432.

For N carrier phases theta_j with determinant holonomy -1,

    sum_j theta_j = (2k+1)*pi.

Minimizing the normalized Hilbert-Schmidt phase length
sqrt(sum_j theta_j^2 / N) gives pi/N, attained at the central holonomy
theta_j = +/- pi/N. The corresponding exact lower bound and attainment at
N=432 are proved in formal/CHO/WZLevel.lean.

This closes the scaling step conditionally. It does not derive the carrier,
the determinant half-turn sector on that carrier, or selection of the
geodesic action from CHO dynamics. For a factorized 16-by-27 holonomy,
det(A tensor B) = det(A)^27 det(B)^16: a minus sign on the 27-dimensional
factor cancels, and determinant-one factors cannot enter this sector. If the
16-factor alone has determinant -1 and the 27-factor is identity, its 16 phase
angles repeat 27 times; their normalized RMS minimum is pi/16, not pi/432.

Run:
    PYTHONDONTWRITEBYTECODE=1 python3 \
        experiments/pi432_action_search/holonomy_geodesic_action.py
"""

from __future__ import annotations

import math


PI = math.pi
N = 16 * 27


def normalized_phase_costs(angles: tuple[float, ...]) -> tuple[float, float, float]:
    n = len(angles)
    if n == 0:
        raise ValueError("the carrier must be nonempty")
    mean_absolute = sum(abs(angle) for angle in angles) / n
    rms = math.sqrt(sum(angle * angle for angle in angles) / n)
    maximum = max(abs(angle) for angle in angles)
    return mean_absolute, rms, maximum


def main() -> bool:
    uniform = (PI / N,) * N
    sparse = (PI,) + (0.0,) * (N - 1)
    spinor_only = tuple(PI / 16 for _ in range(N))
    uniform_costs = normalized_phase_costs(uniform)
    sparse_costs = normalized_phase_costs(sparse)
    spinor_costs = normalized_phase_costs(spinor_only)

    print("=" * 78)
    print("DETERMINANT-SECTOR HOLONOMY GEODESIC ACTION")
    print("=" * 78)
    print("Constraint: determinant holonomy -1, so a phase lift sums to an odd*pi.")
    print(f"Carrier dimension: N = 16*27 = {N} (assumed)")
    print(f"Uniform minimizing representative: theta_j = pi/{N}")
    print("Normalized mean-absolute / RMS / maximum phase costs:")
    print("  uniform: " + ", ".join(f"{value / PI:.12g} * pi" for value in uniform_costs))
    print("  sparse:  " + ", ".join(f"{value / PI:.12g} * pi" for value in sparse_costs))
    print("\nThe normalized RMS cost has minimum pi/N = pi/432, attained when")
    print("the determinant half-turn is distributed equally across the carrier.")
    print("For the normalized L1 and L-infinity costs, the minimum value is also")
    print("pi/N, though their minimizing phase distributions need not be unique.")
    print("\nConditional bridge: determinant half-turn + rank N + shortest normalized")
    print("carrier phase length => pi/N. CHO has not yet selected these inputs or")
    print("derived this action principle.")
    print("\nFactorized 16 x 27 determinant check:")
    print("  det(A tensor B) = det(A)^27 * det(B)^16")
    print("  det(A)=1, det(B)=-1: +1 (the sign is repeated 16 times)")
    print("  det(A)=-1, det(B)=1: -1 (the sign is repeated 27 times)")
    print("  determinant-one factors or a global -1 on all 432 modes: +1")
    print("  A real orthogonal representation of a connected symmetry group is")
    print("  determinant one if it is identity at the identity element.")
    print("\nIf the 16-factor alone has determinant -1 and the 27-factor is identity:")
    print(f"  16-fold uniform phase pi/16 repeated 27 times: RMS = {spinor_costs[1] / PI:.12g} * pi")
    print("  the exact RMS minimum is pi/16, 27 times the unrestricted pi/432.")
    print("  Lean proves this for repeated real phase lists; the connection from")
    print("  matrix eigenvalues to those lists is not formalized.")
    print("=" * 78)

    assert N == 432
    assert math.isclose(sum(uniform), PI, rel_tol=0, abs_tol=1e-12)
    assert math.isclose(uniform_costs[0], PI / N, rel_tol=0, abs_tol=1e-12)
    assert math.isclose(uniform_costs[1], PI / N, rel_tol=0, abs_tol=1e-12)
    assert math.isclose(uniform_costs[2], PI / N, rel_tol=0, abs_tol=1e-12)
    assert math.isclose(sparse_costs[0], PI / N, rel_tol=0, abs_tol=1e-12)
    assert math.isclose(sparse_costs[1], PI / math.sqrt(N), rel_tol=0, abs_tol=1e-12)
    assert math.isclose(sparse_costs[2], PI, rel_tol=0, abs_tol=1e-12)
    assert 1 ** 27 * (-1) ** 16 == 1
    assert (-1) ** 27 * 1 ** 16 == -1
    assert (-1) ** N == 1
    assert math.isclose(spinor_costs[1], PI / 16, rel_tol=0, abs_tol=1e-12)
    assert math.isclose(spinor_costs[1] / uniform_costs[1], 27, rel_tol=0, abs_tol=1e-10)
    return True


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)
