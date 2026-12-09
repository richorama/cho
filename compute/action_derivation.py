"""
Variation audit for the triality-breaking Berry-plus-kinetic action.
=====================================================================

This module supports `foundations/02_action.md`. It separates two claims that
were previously conflated: the equator is a closed geodesic of the kinetic
term, and the equator is stationary for the full action including Berry area.
The first is true; the second is false for the proposed nonzero Berry
coefficient.

Why this matters
----------------
`spurion_bridge.py` Block 4 computes the Berry phase pi by *choosing* the
great-circle loop because it is the shortest non-contractible loop. A skeptic
correctly objects that "shortest geometric loop" is an assumption, not a
dynamical principle. This module removes that objection one level: it defines

    S_free[gamma] = (1/2) * integral |gamma'(t)|_g^2 dt           (free particle)

on the unit transition sphere with the round (Fubini-Study) metric g, and shows
the CLOSED extremals of S_free are exactly the great circles, because a curve is
an extremal of S_free iff it is a geodesic iff its geodesic curvature vanishes.

The test uses a smooth closed-loop deformation that keeps the equator's start,
end, and antipodal midpoint fixed. Its first variation of the full action is
`-pi/2`, so the Berry term changes the equations of motion. The phase `pi`
remains a valid geometric holonomy of the chosen equator, but this action does
not select it as a stationary path.

Run:
    PYTHONDONTWRITEBYTECODE=1 python3 compute/action_derivation.py
"""

from __future__ import annotations

from dataclasses import dataclass

import numpy as np


BRIDGE_DIM = 16 * 27  # A_Weyl x J3(O) = 432, the exact trace space


# --------------------------------------------------------------------------
# Geometry of the transition two-level sphere
# --------------------------------------------------------------------------
#
# A rank-one transition kernel K = |tau><tau| lives in CP^1, the Bloch sphere of
# the two-level {occupied, broken} subspace. We use the unit 2-sphere with the
# round metric (the Fubini-Study metric on CP^1 is the round metric of radius
# 1/2; the factor only rescales the action uniformly and does not move the
# extremals). A latitude loop at colatitude theta encloses solid angle
# Omega(theta) = 2 pi (1 - cos theta) toward the north pole.


def latitude_loop(colatitude: float, samples: int = 4000) -> np.ndarray:
    """Cartesian points of a latitude circle at given colatitude on S^2."""
    phis = np.linspace(0.0, 2.0 * np.pi, samples, endpoint=False)
    sin_t = np.sin(colatitude)
    cos_t = np.cos(colatitude)
    return np.stack(
        [sin_t * np.cos(phis), sin_t * np.sin(phis), np.full_like(phis, cos_t)],
        axis=1,
    )


def solid_angle_of_latitude(colatitude: float) -> float:
    """Solid angle enclosed toward the north pole by a latitude circle."""
    return 2.0 * np.pi * (1.0 - np.cos(colatitude))


def geodesic_curvature_of_latitude(colatitude: float) -> float:
    """Exact geodesic curvature of a latitude circle on the unit sphere.

    For a circle of colatitude theta on S^2 the geodesic curvature is
    kappa_g = cot(theta). It vanishes only on the equator (theta = pi/2),
    which is the great circle. This is the analytic check; the numerical
    routine below reproduces it from the discretized curve.
    """
    return 1.0 / np.tan(colatitude)


def numerical_geodesic_curvature(loop: np.ndarray) -> float:
    """Mean geodesic curvature of a closed loop on the unit sphere.

    Computed intrinsically: at each vertex, kappa_g is the component of the
    curve's acceleration tangent to the sphere but normal to the velocity,
    divided by speed squared. Returned as the RMS over the loop, so a closed
    geodesic (great circle) returns ~0 and any latitude returns |cot theta|.
    """
    count = len(loop)
    # Arc-length spacing (uniform parameter -> uniform spacing on a circle).
    velocity = np.gradient(loop, axis=0)
    speed = np.linalg.norm(velocity, axis=1, keepdims=True)
    unit_tangent = velocity / speed
    accel = np.gradient(unit_tangent, axis=0)

    kappas = np.empty(count)
    for i in range(count):
        point = loop[i]
        normal = point / np.linalg.norm(point)          # outward sphere normal
        tangent = unit_tangent[i]
        # in-surface normal direction (binormal within the tangent plane)
        side = np.cross(normal, tangent)
        side /= np.linalg.norm(side)
        # kappa_g = (dT/ds) . side, with dT/ds = (dT/di)/(ds/di) = accel/speed.
        kappas[i] = float(np.dot(accel[i], side) / speed[i, 0])
    return float(np.sqrt(np.mean(np.square(kappas))))


@dataclass(frozen=True)
class GeodesicScan:
    colatitudes: np.ndarray
    geodesic_curvatures: np.ndarray
    solid_angles: np.ndarray
    great_circle_index: int


def scan_closed_geodesics(samples: int = 25) -> GeodesicScan:
    """Scan latitude loops; the closed geodesic is the curvature zero crossing."""
    colats = np.linspace(0.15 * np.pi, 0.85 * np.pi, samples)
    kappas = np.array([numerical_geodesic_curvature(latitude_loop(t)) for t in colats])
    omegas = np.array([solid_angle_of_latitude(t) for t in colats])
    great_idx = int(np.argmin(np.abs(colats - np.pi / 2.0)))
    return GeodesicScan(colats, kappas, omegas, great_idx)


# --------------------------------------------------------------------------
# Berry phase of a chosen slice loop
# --------------------------------------------------------------------------


def bloch_spinor(colatitude: float, phi: float) -> np.ndarray:
    return np.array(
        [np.cos(colatitude / 2.0), np.exp(1j * phi) * np.sin(colatitude / 2.0)],
        dtype=complex,
    )


def berry_phase_of_latitude(colatitude: float, samples: int = 4000) -> float:
    """Pancharatnam-Berry phase = -(1/2) * enclosed solid angle, via Bargmann."""
    phis = np.linspace(0.0, 2.0 * np.pi, samples, endpoint=False)
    states = [bloch_spinor(colatitude, p) for p in phis]
    product = 1.0 + 0.0j
    for i in range(samples):
        overlap = np.vdot(states[i], states[(i + 1) % samples])
        product *= overlap / abs(overlap)
    return float(-np.angle(product))


@dataclass(frozen=True)
class ActionResult:
    great_circle_curvature: float
    nongeodesic_curvature: float
    selected_solid_angle: float
    theta: float
    eps0_sq: float
    kinetic_term_selects_geodesic: bool
    slice_phase_is_pi: bool
    full_action_variation: float
    full_action_stationary: bool


def deformed_equator_action(
    amplitude: float,
    theta_coefficient: float = np.pi,
    samples: int = 20000,
) -> float:
    """Evaluate the proposed full action on a smooth equator deformation.

    In spherical coordinates, alpha(t)=pi/2+amplitude*sin(2*pi*t)^2 and
    phi(t)=2*pi*t. The deformation fixes the loop endpoints and its
    antipodal midpoint. The area is evaluated in the north-pole gauge.
    """
    t = (np.arange(samples, dtype=float) + 0.5) / samples
    profile = np.sin(2.0 * np.pi * t) ** 2
    profile_dot = 2.0 * np.pi * np.sin(4.0 * np.pi * t)
    alpha = np.pi / 2.0 + amplitude * profile
    alpha_dot = amplitude * profile_dot
    phi_dot = 2.0 * np.pi
    kinetic_density = 0.5 * (
        alpha_dot**2 + np.sin(alpha) ** 2 * phi_dot**2
    )
    solid_angle_density = (1.0 - np.cos(alpha)) * phi_dot
    dt = 1.0 / samples
    return float(
        np.sum(kinetic_density - theta_coefficient * solid_angle_density / (2.0 * np.pi))
        * dt
    )


def full_action_equator_variation(
    theta_coefficient: float = np.pi,
    step: float = 1e-4,
) -> float:
    """Centered finite-difference variation; the analytic value is -theta/2."""
    return (
        deformed_equator_action(step, theta_coefficient)
        - deformed_equator_action(-step, theta_coefficient)
    ) / (2.0 * step)


def audit_berry_action_candidate() -> ActionResult:
    # The kinetic term alone has the equator as a closed geodesic.
    great_kappa = numerical_geodesic_curvature(latitude_loop(np.pi / 2.0))
    off_kappa = numerical_geodesic_curvature(latitude_loop(np.pi / 3.0))
    kinetic_term_selects_geodesic = bool(great_kappa < 1e-2 and off_kappa > 1e-1)

    # The selected closed geodesic encloses a hemisphere: Omega = 2 pi.
    selected_omega = solid_angle_of_latitude(np.pi / 2.0)
    # The equator's geometric Berry phase is pi; this does not imply stationarity.
    theta = abs(berry_phase_of_latitude(np.pi / 2.0))
    slice_phase_is_pi = bool(abs(theta - np.pi) < 1e-3)

    conditional_eps0_sq = theta / BRIDGE_DIM
    full_action_variation = full_action_equator_variation()
    return ActionResult(
        great_circle_curvature=great_kappa,
        nongeodesic_curvature=off_kappa,
        selected_solid_angle=selected_omega,
        theta=theta,
        eps0_sq=conditional_eps0_sq,
        kinetic_term_selects_geodesic=kinetic_term_selects_geodesic,
        slice_phase_is_pi=slice_phase_is_pi,
        full_action_variation=full_action_variation,
        full_action_stationary=abs(full_action_variation) < 1e-6,
    )


# --------------------------------------------------------------------------
# Reporting
# --------------------------------------------------------------------------


def main() -> None:
    print("=" * 78)
    print("  BERRY + KINETIC ACTION VARIATION AUDIT")
    print("=" * 78)
    print()
    print("Candidate free-particle action on the transition sphere S^2:")
    print("    S_free[gamma] = (1/2) * integral |gamma'(t)|^2 dt")
    print("The equator is a closed geodesic of the kinetic term alone.")
    print("The Berry area term contributes to the full Euler-Lagrange variation.")
    print()

    scan = scan_closed_geodesics()
    print("Geodesic-curvature scan over latitude loops (kappa_g = 0 <=> geodesic):")
    print(f"  {'colatitude/deg':>14} {'kappa_g(num)':>13} {'kappa_g(exact)':>15} {'Omega/2pi':>10}")
    print("  " + "-" * 56)
    for colat, kappa, omega in zip(scan.colatitudes, scan.geodesic_curvatures, scan.solid_angles):
        exact = geodesic_curvature_of_latitude(colat)
        marker = "  <- closed geodesic" if abs(colat - np.pi / 2.0) < 1e-6 else ""
        print(
            f"  {np.degrees(colat):>14.1f} {kappa:>13.4f} {exact:>15.4f} "
            f"{omega / (2.0 * np.pi):>10.4f}{marker}"
        )
    print()

    result = audit_berry_action_candidate()
    print("Chosen equator (a kinetic geodesic, not a full-action extremal):")
    print(f"  geodesic curvature (great circle) = {result.great_circle_curvature:.4e}  (target 0)")
    print(f"  geodesic curvature (60 deg loop)  = {result.nongeodesic_curvature:.4e}  (nonzero)")
    print(f"  enclosed solid angle Omega        = {result.selected_solid_angle:.6f}  (= 2 pi)")
    print(f"  Berry phase |gamma| = Omega/2     = {result.theta:.6f}  (pi = {np.pi:.6f})")
    print(f"  full-action variation along fixed-endpoint deformation = "
          f"{result.full_action_variation:.8f} (analytic: {-np.pi/2:.8f})")
    print()
    print("Conditional arithmetic only (the action does not select this path):")
    print(f"  epsilon0^2 = theta / dim(A_Weyl x J3(O)) = {result.theta:.6f} / {BRIDGE_DIM}")
    print(f"             = {result.eps0_sq:.8f}")
    print(f"  pi / 432   = {np.pi / 432.0:.8f}")
    print()

    checks = [
        ("kinetic term has the equator as a closed geodesic",
         result.kinetic_term_selects_geodesic),
        ("selected loop encloses Omega = 2 pi (hemisphere)",
         abs(result.selected_solid_angle - 2.0 * np.pi) < 1e-9),
        ("chosen equator has geometric Berry phase pi", result.slice_phase_is_pi),
        ("Berry term gives the predicted nonzero variation -pi/2",
         abs(result.full_action_variation + np.pi / 2.0) < 1e-6),
        ("the equator is not stationary for the full candidate action",
         not result.full_action_stationary),
        ("if theta=pi and dim=432 are supplied, theta/dim=pi/432",
         abs(result.eps0_sq - np.pi / 432.0) < 1e-9),
    ]
    print("FAILURE-CLOSED CHECKS")
    print("-" * 78)
    for label, ok in checks:
        print(f"  [{'PASS' if ok else 'FAIL'}] {label}")
    print()

    all_pass = all(ok for _, ok in checks)
    if all_pass:
        print("VERDICT: the variation check confirms the candidate full action")
        print("does not make the equator stationary. The phase pi is geometric,")
        print("not selected by this action.")
    else:
        print("VERDICT: the variation audit failed; inspect the checks above.")
    print()
    print("HONEST RESIDUAL:")
    print("  * derive a physical action and its configuration space from CHO dynamics;")
    print("  * derive a global/appropriate Berry or WZ structure (the slice bundle")
    print("    does not extend over OP^2);")
    print("  * derive the carrier and normalized measure, not just 16*27 arithmetic.")


if __name__ == "__main__":
    main()
