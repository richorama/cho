"""Bounded go/no-go for the current WZ/Schur/entropy action candidate.

This gate tests whether the candidate as written has a filling-independent
level-one observable, and records which other pieces it assumes rather than
derives. A negative result kills this normalization of the candidate, not every
possible observable or every possible pi/432 mechanism.

Run:
    PYTHONDONTWRITEBYTECODE=1 python3 \
        experiments/pi432_action_search/action_go_no_go.py
"""

from __future__ import annotations

import cmath
from dataclasses import dataclass
import math


PI = math.pi
LEVEL = 1
CARRIER_DIM = 16 * 27
TOL = 1e-12


@dataclass(frozen=True)
class Gate:
    name: str
    status: str
    evidence: str


def filling_phase(level: int, divisor: int = 1) -> complex:
    """Phase change for a 4*pi filling shift, optionally scaling the action."""
    return cmath.exp(2j * PI * level / divisor)


def phase_residual(level: int, divisor: int = 1) -> float:
    return abs(filling_phase(level, divisor) - 1.0)


def main() -> bool:
    bare_residual = phase_residual(LEVEL)
    divided_residual = phase_residual(LEVEL, CARRIER_DIM)
    density_shift = 2 * PI * LEVEL / CARRIER_DIM
    reverse_phase_gap = abs(cmath.exp(1j * PI) - cmath.exp(-1j * PI))

    gates = (
        Gate(
            "Bare integer-level WZ phase",
            "PASS",
            f"|exp(2*pi*i*k)-1| at k=1 is {bare_residual:.3e}",
        ),
        Gate(
            "Exponentiated WZ action divided by 432",
            "FAIL",
            f"|exp(2*pi*i*k/432)-1| at k=1 is {divided_residual:.6g}",
        ),
        Gate(
            "Real half-turn lift divided by the carrier",
            "FAIL",
            f"a filling change shifts the proposed density by "
            f"2*pi/432 = {density_shift:.12g}",
        ),
        Gate(
            "Level-one selection",
            "OPEN",
            "integrality permits k=0 and every other integer; choosing the "
            "smallest nonzero |k| assumes nonzero primitiveness",
        ),
        Gate(
            "Carrier and democracy selection",
            "OPEN",
            "16*27=432 gives the arithmetic once assumed; the action does not "
            "select this product carrier or the democratic 1/27 trace",
        ),
        Gate(
            "Seed spectrum",
            "CONDITIONAL",
            "the entropy variation gives (1,sqrt(Phi),Phi) once Phi, the "
            "entropy functional, and Peirce grades are supplied",
        ),
        Gate(
            "Oriented frame selection",
            "OPEN",
            f"opposite half-turn phases coincide (gap {reverse_phase_gap:.3e}); "
            "the real-lift sign does not order the frame",
        ),
    )

    print("=" * 78)
    print("BOUNDED PI/432 ACTION GO/NO-GO")
    print("=" * 78)
    for gate in gates:
        print(f"  {gate.status:11} {gate.name}")
        print(f"              {gate.evidence}")

    print("\nVerdict: NO-GO for the candidate's current lift/divide-by-432")
    print("definition as a filling-independent observable.")
    print("This is not a no-go theorem for a separately defined invariant")
    print("observable or for an enlarged carrier/target.")
    print("Resume condition: specify such an observable and derive its carrier,")
    print("level, and frame selection without inserting them.")
    print("=" * 78)

    assert CARRIER_DIM == 432
    assert bare_residual < TOL
    assert divided_residual > 1e-3
    assert density_shift > 0
    assert reverse_phase_gap < TOL
    assert [gate.status for gate in gates] == [
        "PASS", "FAIL", "FAIL", "OPEN", "OPEN", "CONDITIONAL", "OPEN"
    ]
    return True


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)
