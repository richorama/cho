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


def normalized_lp_phase_cost(angles: tuple[float, ...], p: float) -> float:
    if not angles or p <= 0:
        raise ValueError("require a nonempty carrier and p > 0")
    return (sum(abs(angle) ** p for angle in angles) / len(angles)) ** (1 / p)


def main() -> bool:
    uniform = (PI / N,) * N
    sparse = (PI,) + (0.0,) * (N - 1)
    spinor_only = tuple(PI / 16 for _ in range(N))
    uniform_costs = normalized_phase_costs(uniform)
    sparse_costs = normalized_phase_costs(sparse)
    spinor_costs = normalized_phase_costs(spinor_only)
    rms_advantage = sparse_costs[1] / uniform_costs[1]

    print("=" * 78)
    print("DETERMINANT-SECTOR HOLONOMY GEODESIC ACTION")
    print("=" * 78)
    print("Constraint: determinant holonomy -1, so a phase lift sums to an odd*pi.")
    print(f"Carrier dimension: N = 16*27 = {N} (assumed)")
    print(f"Uniform minimizing representative: theta_j = pi/{N}")
    print("Normalized mean-absolute / RMS / maximum phase costs:")
    print("  uniform: " + ", ".join(f"{value / PI:.12g} * pi" for value in uniform_costs))
    print("  sparse:  " + ", ".join(f"{value / PI:.12g} * pi" for value in sparse_costs))
    print(f"\nUnder the RMS / Hilbert-Schmidt cost, the uniform phase is "
          f"{rms_advantage:.12g} times cheaper in length than the sparse half-turn.")
    print(f"Equivalently, its squared cost is {rms_advantage ** 2:.12g} times smaller.")
    print("\nThe normalized RMS cost has minimum pi/N = pi/432, attained when")
    print("the determinant half-turn is distributed equally across the carrier.")
    print("This strict advantage is metric-dependent: the sparse and uniform")
    print("representatives tie under normalized L1; L-infinity favors uniform.")
    print("\nLp sensitivity (sparse cost / uniform cost):")
    lp_ratios = {}
    for p in (0.5, 1.0, 1.5, 2.0, 4.0):
        ratio = normalized_lp_phase_cost(sparse, p) / normalized_lp_phase_cost(uniform, p)
        lp_ratios[p] = ratio
        qualifier = " (not a norm)" if p < 1 else ""
        print(f"  p={p:g}: {ratio:.12g}{qualifier}")
    print(f"  p=infinity: {sparse_costs[2] / uniform_costs[2]:.12g}")
    print("Thus every tested norm with p>1 favors spreading, p=1 is neutral,")
    print("and the non-norm p=1/2 favors the sparse phase.")
    print("\nConditional bridge: determinant half-turn + rank N + shortest normalized")
    print("carrier phase length => pi/N. CHO has not yet selected these inputs or")
    print("derived this action principle. This loop cost is not the sphere")
    print("Yang-Mills energy, so it does not overturn that theorem.")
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
    assert math.isclose(rms_advantage, math.sqrt(N), rel_tol=0, abs_tol=1e-12)
    assert math.isclose(lp_ratios[0.5], 1 / N, rel_tol=0, abs_tol=1e-12)
    assert math.isclose(lp_ratios[1.0], 1.0, rel_tol=0, abs_tol=1e-12)
    assert all(lp_ratios[p] > 1 for p in (1.5, 2.0, 4.0))
    assert math.isclose(sparse_costs[2] / uniform_costs[2], N, rel_tol=0, abs_tol=1e-12)
    assert 1 ** 27 * (-1) ** 16 == 1
    assert (-1) ** 27 * 1 ** 16 == -1
    assert (-1) ** N == 1
    assert math.isclose(spinor_costs[1], PI / 16, rel_tol=0, abs_tol=1e-12)
    assert math.isclose(spinor_costs[1] / uniform_costs[1], 27, rel_tol=0, abs_tol=1e-10)
    return True


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)
