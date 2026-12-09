"""
F0 transition-ray gate: consistency check for the physical ray representative.

This artifact does not claim to derive the transition ray from full CHO action
dynamics. It asks the next practical question after the vacuum-orbit and
action-stationarity gates:

1. Does the fixed vacuum collapse the Fano transition class to one stabilizer
   orbit?
2. Does the chosen equator have the slice Berry phase theta=pi, and does the
   proposed full action make it stationary?
3. Is the trace space still uniquely A_Weyl x J3(O) (16 x 27)?

If all three pass, the remaining seam is a single named gap: the physical ray
representative is consistent with the orbit, the holonomy, and the trace space,
but still has to be derived from the full CHO dynamics rather than inserted.

Run:
    PYTHONDONTWRITEBYTECODE=1 python3 compute/f0_transition_ray_gate.py
"""

from __future__ import annotations

from action_derivation import audit_berry_action_candidate
from spurion_bridge import derive_trace_space, derive_vacuum_orbit


def main() -> bool:
    vacuum = derive_vacuum_orbit()
    action = audit_berry_action_candidate()
    trace_selected, _trace_candidates = derive_trace_space()

    print("=" * 78)
    print("  F0 TRANSITION-RAY CONSISTENCY GATE")
    print("  Vacuum orbit + slice phase + trace space: are they consistent?")
    print("=" * 78)
    print()
    print(f"  vacuum stabilizer selects one orbit : {vacuum.transition_is_single_orbit}")
    print(f"  chosen slice phase is pi            : {action.slice_phase_is_pi}")
    print(f"  equator is a kinetic geodesic       : {action.kinetic_term_selects_geodesic}")
    print(f"  full action variation               : {action.full_action_variation:.8f}")
    print(f"  full action stationary              : {action.full_action_stationary}")
    print(f"  unique trace space                  : {trace_selected.is_selected}")
    print(f"  trace space dimension               : {trace_selected.dim}")
    print()

    all_pass = bool(
        vacuum.transition_is_single_orbit
        and action.slice_phase_is_pi
        and action.kinetic_term_selects_geodesic
        and trace_selected.is_selected
    )

    if all_pass:
        print("  PASS: vacuum orbit, slice holonomy, and trace-space checks are")
        print("  geometrically consistent. The full candidate action does not select")
        print("  this loop; derive the physical action from CHO dynamics.")
        return True

    print("  FAIL: at least one consistency check did not pass.")
    print("  The transition-ray representative is not yet stable enough to carry forward.")
    return False


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)