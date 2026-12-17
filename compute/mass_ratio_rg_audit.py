"""Check mass relations using compatible renormalization scales.

Same-sector quark-mass ratios are QCD invariant only when both masses are
evaluated at the same scale and scheme. Earlier audit rows divided PDG masses
quoted at different scales, notably m_s(2 GeV)/m_b(m_b). Those values are not
valid RG-invariant comparisons. The one-loop results below are diagnostics,
not precision determinations.
"""
import math

import rg_running as rg


# PDG 2026 central values (GeV), at the stated scales/schemes.
M_T_DIRECT = 172.60  # Direct/Monte-Carlo mass; not an MS-bar mass.
M_B = 4.186          # m_b(m_b), MS-bar.
M_C = 1.2729         # m_c(m_c), MS-bar.
M_S = 0.0929         # m_s(2 GeV), MS-bar.
M_TAU = 1.77693
M_MU = 0.1056583755


def m_b_at(mu):
    """Run m_b(m_b) to scale mu at one loop."""
    a_mb = rg.alpha_s_running(M_B, rg.M_Z, rg.ALPHA_S_MZ, nf=5)
    if mu >= M_B:
        return rg.mass_running(M_B, M_B, mu, a_mb, nf=5)
    return rg.mass_running(M_B, M_B, mu, a_mb, nf=4)


M_B_2GEV = m_b_at(2.0)
R_SB_2GEV = M_S / M_B_2GEV
R_MU_TAU = M_MU / M_TAU

# (label, observed value or unavailable, target, status, note)
RELATIONS = [
    ("m_c/m_t = eps0^2", None, math.pi / 432, "NOT EVALUATED",
     "m_c(m_c) is MS-bar; direct top mass has no unique MS-bar conversion"),
    ("m_s/m_b = 3 eps0^2", R_SB_2GEV, 3 * math.pi / 432,
     "COMMON SCALE: 2 GeV (1-loop)",
     "m_s(2 GeV) divided by m_b evolved from m_b to 2 GeV"),
    ("m_mu/m_tau = 8 eps0^2", R_MU_TAU, 8 * math.pi / 432,
     "PHYSICAL MASSES",
     "PDG 2026 central values; QED running is not included"),
    ("m_s m_t/(m_b m_c) = 3", None, 3.0, "NOT EVALUATED",
     "requires m_c/m_t at a common scale and scheme"),
    ("m_mu m_b/(m_tau m_s) = 8/3", R_MU_TAU / R_SB_2GEV, 8 / 3,
     "COMMON SCALE: 2 GeV (1-loop)",
     "(m_mu/m_tau) times m_b(2 GeV)/m_s(2 GeV)"),
    ("m_b/m_tau = 7/3", M_B / M_TAU, 7 / 3, "SCALE-DEPENDENT at mu=m_b",
     "m_b(m_b) divided by the physical tau mass"),
]


def main():
    print("=" * 84)
    print("  CHO MASS-RELATION SCALE AUDIT (PDG 2026 central values)")
    print("  Matched-scale one-loop values are diagnostics, not precision fits.")
    print("=" * 84)
    print(f"  {'Relation':<31}{'CHO':>10}{'obs':>10}{'error':>9}  status")
    print("  " + "-" * 80)
    for label, obs, target, status, _note in RELATIONS:
        if obs is None:
            print(f"  {label:<31}{target:>10.5f}{'n/a':>10}{'n/a':>9}  {status}")
        else:
            error = (target - obs) / obs * 100
            print(f"  {label:<31}{target:>10.5f}{obs:>10.5f}{error:>+8.1f}%  {status}")
    print("  " + "-" * 80)
    print("\n  Input-scale correction:")
    print(f"    m_s(2 GeV) = {M_S:.4f} GeV")
    print(f"    m_b(m_b)   = {M_B:.4f} GeV")
    print(f"    m_b(2 GeV) = {M_B_2GEV:.4f} GeV (one-loop QCD)")
    print(f"    m_s(2)/m_b(2) = {R_SB_2GEV:.5f}; old mixed-scale ratio "
          f"m_s(2)/m_b(m_b) = {M_S/M_B:.5f}")
    print(f"    m_c(m_c) = {M_C:.4f} GeV (90% CL); direct top mass = "
          f"{M_T_DIRECT:.2f} GeV (not MS-bar)")
    print("\n  Caveats:")
    print("    * PDG 2026 quark-mass summary errors are quoted at 90% CL.")
    print("    * One-loop running omits alpha_s uncertainty, higher loops and")
    print("      threshold-matching uncertainty.")
    print("    * Same-sector QCD cancellation is valid only for same-scale,")
    print("      same-scheme masses; it does not license mixing quoted scales.")
    print("    * m_c/m_t remains unevaluated: the direct top mass is not an")
    print("      unambiguous MS-bar mass, and converting the charm input to a")
    print("      top-like convention needs a stated prescription.")
    print()


if __name__ == "__main__":
    main()
