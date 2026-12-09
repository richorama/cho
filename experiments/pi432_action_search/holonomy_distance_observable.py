"""Test a filling-independent holonomy-distance alternative for pi/432.

Instead of dividing a WZ action lift (which is filling-ambiguous), take a
unitary holonomy, its principal eigenangles theta_j, and the normalized mean
absolute angular displacement:

    D_1(U) = (1/N) * sum_j |theta_j|.

For the assumed carrier holonomy diag(-1, 1, ..., 1), this gives pi/N. The
observable is conjugation-invariant and depends on holonomy itself, not a disk
filling. The gate also checks whether topology and gauge invariance alone select
this prescription; they do not.

Run:
    PYTHONDONTWRITEBYTECODE=1 python3 \
        experiments/pi432_action_search/holonomy_distance_observable.py
"""

from __future__ import annotations

from dataclasses import dataclass
import math


PI = math.pi
N = 16 * 27
ACTIVE_PHASES = 1


@dataclass(frozen=True)
class ObservableResult:
    name: str
    value_over_pi: float
    invariant: str


def spectral_phase_observables(n: int, active: int = 1) -> tuple[ObservableResult, ...]:
    """Compare natural conjugacy-invariant phase norms for active pi modes."""
    if n <= 0 or not 0 <= active <= n:
        raise ValueError("require n > 0 and 0 <= active <= n")

    angles = [PI] * active + [0.0] * (n - active)
    mean_absolute = sum(abs(theta) for theta in angles) / n
    rms = math.sqrt(sum(theta * theta for theta in angles) / n)
    maximum = max((abs(theta) for theta in angles), default=0.0)
    return (
        ObservableResult("normalized trace-norm / mean absolute phase", mean_absolute / PI,
                         "unitary-conjugacy invariant"),
        ObservableResult("normalized Hilbert-Schmidt / RMS phase", rms / PI,
                         "unitary-conjugacy invariant"),
        ObservableResult("operator-norm / maximum phase", maximum / PI,
                         "unitary-conjugacy invariant"),
    )


def main() -> bool:
    results = spectral_phase_observables(N, ACTIVE_PHASES)
    mean, rms, maximum = results

    print("=" * 78)
    print("FILLING-INDEPENDENT HOLONOMY-DISTANCE CANDIDATE")
    print("=" * 78)
    print("Assumed carrier holonomy: diag(-1, 1, ..., 1), rank 432")
    for result in results:
        print(f"  {result.name}: {result.value_over_pi:.12g} * pi")
        print(f"      {result.invariant}; no choice of disk filling enters")

    print("\nThe normalized trace-norm gives pi/432, but the same holonomy also")
    print("gives pi/sqrt(432) with the normalized Hilbert-Schmidt metric, or pi")
    print("with the operator norm. Thus conjugation invariance and filling")
    print("independence alone do not select the target observable.")
    print("Still assumed: rank 432, a carrier holonomy with one net half-turn,")
    print("and the mean-absolute-phase normalization. None is selected by this gate.")
    print("\nVerdict: a viable invariant-observable candidate, not a closed derivation.")
    print("=" * 78)

    assert N == 432
    assert math.isclose(mean.value_over_pi, 1 / 432, rel_tol=0, abs_tol=1e-15)
    assert math.isclose(rms.value_over_pi, 1 / math.sqrt(432), rel_tol=0, abs_tol=1e-15)
    assert maximum.value_over_pi == 1
    assert len({result.value_over_pi for result in results}) == 3
    assert all(result.invariant == "unitary-conjugacy invariant" for result in results)
    return True


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)
