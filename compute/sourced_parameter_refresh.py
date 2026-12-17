"""Reproduce the external-source refresh for the inverse-parameter audit.

Run: .venv/bin/python compute/sourced_parameter_refresh.py

The script deliberately reports marginal inverse estimates, not a pooled
likelihood: covariance between the CKM and NuFIT fit outputs is unavailable.
"""

import math


# PDG 2026 CKM review, central values and marginal uncertainties from its
# displayed CKM matrix. These are fit outputs, not independent measurements.
V_US = (0.22517, 0.00068)
V_CB = (0.04189, 0.00081, 0.00069)  # value, +error, -error

# NuFIT 5.3 (March 2024), NO, without SK atmospheric data; its v5.3 parameter
# table gives 1D Delta-chi-square intervals. NuFIT 6.1 exists, but its exact
# parameter table values are not transcribed in this auditable snapshot.
SIN2_TH13 = (0.02203, 0.00056, 0.00058)
DM21 = (7.41, 0.21, 0.20)       # units 1e-5 eV^2
DM31 = (2.505, 0.024, 0.026)   # units 1e-3 eV^2, NO: Delta m^2_31

# PDG 2026. Quark masses are MS-bar at the indicated scales. Quark-mass
# summary uncertainties are quoted at 90% CL, not 1 sigma.
MS_2GEV = (0.0929, 0.0007)      # GeV, m_s(2 GeV), 90% CL
MB_MB = (4.186, 0.006)          # GeV, m_b(m_b), 90% CL
MC_MC = (1.2729, 0.0045)        # GeV, m_c(m_c), 90% CL
MT_DIRECT = (172.60, 0.27)      # GeV, direct top mass average; MC-mass caveat
M_MU = (0.1056583755, 0.0000000023)  # GeV
M_TAU = (1.77693, 0.00009)      # GeV

COVARIANCE_RECORD = {
    "CKM": (
        "V_us and V_cb share the PDG global CKM fit and unitarity constraints; "
        "the displayed matrix gives marginal intervals, not a covariance matrix."
    ),
    "NuFIT": (
        "sin^2(theta13), Delta m^2_21 and Delta m^2_31 are from one joint fit. "
        "NuFIT 5.3 publishes multidimensional Delta-chi-square tables; this "
        "audit has not reconstructed their local covariance."
    ),
    "quark masses": (
        "PDG 90%-CL summary values may aggregate overlapping determinations; "
        "no input-level covariance was identified or propagated."
    ),
    "lepton masses": (
        "Separate PDG mass marginals; no joint covariance is used."
    ),
}

# PDG 2024 alpha_s(M_Z), matching the existing repository's documented
# one-loop running input; its uncertainty is not propagated in the diagnostic.
ALPHA_MZ = 0.1179
M_Z = 91.1876


def alpha_running(alpha_ref, mu_ref, mu, nf):
    beta0 = 11.0 - 2.0 * nf / 3.0
    denominator = 1.0 + beta0 * alpha_ref * math.log(mu / mu_ref) / (2 * math.pi)
    if denominator <= 0:
        raise ValueError("one-loop alpha_s running reached a pole")
    return alpha_ref / denominator


def mb_at_2gev():
    """Run m_b(m_b) to 2 GeV at one-loop with nf=5 then nf=4."""
    beta05 = 11.0 - 2.0 * 5 / 3.0
    beta04 = 11.0 - 2.0 * 4 / 3.0
    alpha_mb = alpha_running(ALPHA_MZ, M_Z, MB_MB[0], 5)
    alpha_2 = alpha_running(alpha_mb, MB_MB[0], 2.0, 4)
    return MB_MB[0] * (alpha_2 / alpha_mb) ** (4.0 / beta04)


M_B_2GEV = mb_at_2gev()
R_SB_2GEV = MS_2GEV[0] / M_B_2GEV


def infer_e(value, power, count, sigma=None):
    estimate = (value / count) ** (1.0 / power)
    if sigma is None:
        return estimate, None
    return estimate, estimate * sigma / (power * value)


def main():
    estimates = []

    e_vus, s_vus = infer_e(V_US[0], 1, math.sqrt(7), V_US[1])
    estimates.append(("CKM |V_us|, PDG matrix", e_vus, s_vus))

    e_vcb, s_vcb = infer_e(V_CB[0], 1, 0.5,
                           max(V_CB[1], V_CB[2]))
    estimates.append(("CKM |V_cb|, PDG matrix", e_vcb, s_vcb))

    e_13, s_13 = infer_e(SIN2_TH13[0], 2, 3,
                         max(SIN2_TH13[1], SIN2_TH13[2]))
    estimates.append(("NuFIT 5.3 sin^2(theta13)", e_13, s_13))

    ratio_dm = (DM21[0] / DM31[0]) * 1e-2
    # Marginal 1D errors only; this independence propagation is diagnostic,
    # since the joint NuFIT covariance is not included here.
    sig_dm21 = (DM21[1] + DM21[2]) / 2
    sig_dm31 = (DM31[1] + DM31[2]) / 2
    sig_ratio_dm = ratio_dm * math.hypot(sig_dm21 / DM21[0],
                                         sig_dm31 / DM31[0])
    e_dm, s_dm = infer_e(ratio_dm, 2, 4, sig_ratio_dm)
    estimates.append(("NuFIT 5.3 Delta m21^2/Delta m31^2", e_dm, s_dm))

    # Common-scale m_s/m_b comparison. Convert the 90% CL mass errors to
    # Gaussian-equivalent 1 sigma only for the displayed mass-only error.
    ratio_sb = R_SB_2GEV
    e_sb, _ = infer_e(ratio_sb, 2, 3)
    rel_mass_err = math.hypot(
        (MS_2GEV[1] / 1.645) / MS_2GEV[0],
        (MB_MB[1] / 1.645) / MB_MB[0],
    )
    s_sb_mass_only = e_sb * rel_mass_err / 2
    estimates.append(("PDG 2026 m_s/m_b at 2 GeV (1-loop)", e_sb,
                      s_sb_mass_only))

    ratio_mu_tau = M_MU[0] / M_TAU[0]
    sigma_ratio_mu_tau = ratio_mu_tau * math.hypot(
        M_MU[1] / M_MU[0], M_TAU[1] / M_TAU[0]
    )
    e_mu_tau, s_mu_tau = infer_e(ratio_mu_tau, 2, 8,
                                  sigma_ratio_mu_tau)
    estimates.append(("PDG 2026 m_mu/m_tau", e_mu_tau, s_mu_tau))

    print("Sourced inverse estimates; e is fitted separately to each row.")
    print("No joint likelihood: covariance and independent theory errors are absent.")
    print(f"{'row':49} {'e':>11} {'marginal sigma*':>17}")
    print("-" * 80)
    for label, estimate, sigma in estimates:
        print(f"{label:49} {estimate:11.6f} "
              f"{sigma if sigma is not None else float('nan'):17.6g}")

    print("\nMass-scale diagnostic:")
    print(f"  m_s(2 GeV) = {MS_2GEV[0]:.4f} GeV (PDG 2026, 90% CL)")
    print(f"  m_b(m_b)   = {MB_MB[0]:.4f} GeV (PDG 2026, 90% CL)")
    print(f"  m_b(2 GeV) = {M_B_2GEV:.4f} GeV (one-loop QCD; alpha_s(MZ)={ALPHA_MZ})")
    print(f"  m_s(2)/m_b(2) = {ratio_sb:.6f}; implied e = {e_sb:.6f}")
    print("  The displayed e error uses mass errors only, assumes Gaussianized")
    print("  90% intervals and independent masses; it excludes alpha_s, higher")
    print("  loops, threshold matching, and model uncertainty.")
    print("  m_c/m_t is not fitted: m_c(m_c) is MS-bar, while the direct top")
    print("  average is a Monte-Carlo mass and has no unambiguous MS-bar conversion.")

    print("\nInterpretation:")
    print("  Covariance record:")
    for source, note in COVARIANCE_RECORD.items():
        print(f"    {source}: {note}")
    print("  CKM matrix elements are correlated global-fit outputs; do not combine")
    print("  their marginal errors as independent. NuFIT parameters are joint-fit")
    print("  outputs; this script does not use a covariance matrix. No arbitrary")
    print("  theory floor is introduced. These marginal estimates are not a test")
    print("  of shared-e consistency; a sourced joint covariance and fixed theory")
    print("  error model are prerequisites for that test.")


if __name__ == "__main__":
    main()
