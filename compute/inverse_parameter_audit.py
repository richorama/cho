"""Retrospective inverse fit of seven relations involving one common epsilon.

Run with .venv/bin/python compute/inverse_parameter_audit.py. All observations
come from the historical in-repository snapshot, NOT a new experimental release.
No fit here earns prospective or CHO-specific evidence.
"""

import math
from dataclasses import dataclass

from epsilon_knob_consistency import RELATIONS
from summary_table import predictions


@dataclass(frozen=True)
class Row:
    name: str
    power: int
    count: float
    value: float
    sigma: float
    sector: str


SECTOR_BY_NAME = {
    "|V_us|": "CKM", "|V_cb|": "CKM",
    "sin^2(th13)": "neutrino", "dm21^2/dm31^2": "neutrino",
    "m_c/m_t": "mass", "m_s/m_b": "mass", "m_mu/m_tau": "mass",
}
ROWS = tuple(
    Row(r.name, r.power, r.count, r.value, r.sigma, SECTOR_BY_NAME[r.name])
    for r in RELATIONS
)
assert len(ROWS) == len(SECTOR_BY_NAME)

CORE_NAMES = {
    "|V_us|", "|V_cb|", "sin²θ₁₃", "Δm²₂₁/Δm²₃₁", "m_c", "m_s", "m_μ"
}
DERIVED_NAMES = {
    "m_s·m_t/(m_b·m_c)", "m_μ·m_t/(m_τ·m_c)", "m_μ·m_b/(m_τ·m_s)"
}
NEUTRINO_NAMES = {"sin²θ₁₂", "sin²θ₂₃"}
INPUT_NAMES = {"m_t", "m_b", "m_τ"}
CKM_NAMES = {"J_CKM", "|V_us|", "|V_cb|", "|V_ub|"}
PMNS_NAMES = {"sin²θ₁₃", "sin²θ₁₂", "sin²θ₂₃", "Δm²₂₁/Δm²₃₁"}


def fit(rows, floor=0.01, grouping="shared", counts=True):
    """Weighted log-space fit: log(y) = log(count) + power * log(epsilon).

    floor is a *hypothetical*, independent per-row fractional model error, not
    an inferred uncertainty. Published cross-observable covariances are absent.
    """
    if floor < 0:
        raise ValueError("the theory floor cannot be negative")
    if grouping == "shared":
        keys = ["shared"] * len(rows)
    elif grouping == "power":
        keys = [str(r.power) for r in rows]
    elif grouping == "sector":
        keys = [r.sector for r in rows]
    elif grouping == "separate":
        keys = [str(i) for i in range(len(rows))]
    else:
        raise ValueError("unknown grouping")

    estimates = {}
    for key in dict.fromkeys(keys):
        subset = [r for r, k in zip(rows, keys) if k == key]
        weights = [1 / ((r.sigma / r.value) ** 2 + floor ** 2)
                   for r in subset]
        numerator = sum(w * r.power *
                        (math.log(r.value) - (math.log(r.count) if counts else 0))
                        for w, r in zip(weights, subset))
        denominator = sum(w * r.power ** 2 for w, r in zip(weights, subset))
        estimates[key] = (numerator / denominator, 1 / math.sqrt(denominator))

    chi2 = sum(
        (math.log(r.value) - (math.log(r.count) if counts else 0)
         - r.power * estimates[key][0]) ** 2
        / ((r.sigma / r.value) ** 2 + floor ** 2)
        for r, key in zip(rows, keys)
    )
    # Same row variances in all compared fits; the omitted Gaussian
    # normalization cancels in differences. BIC is descriptive for n=7.
    return estimates, chi2, chi2 + len(estimates) * math.log(len(rows))


def holdout_error(rows, floor):
    """Fit six old observations and score the seventh; NOT a temporal holdout."""
    scores = []
    for i, row in enumerate(rows):
        estimates, _, _ = fit(rows[:i] + rows[i + 1:], floor)
        theta = estimates["shared"][0]
        variance = (row.sigma / row.value) ** 2 + floor ** 2
        variance += row.power ** 2 * estimates["shared"][1] ** 2
        scores.append((math.log(row.value / row.count) - row.power * theta)
                      / math.sqrt(variance))
    return math.sqrt(sum(x * x for x in scores) / len(scores))


def main():
    print("Inverse audit: frozen repository snapshot; seven post-hoc relations")
    print("Sources: compute/epsilon_knob_consistency.py (ratios, propagated errors);")
    print("compute/summary_table.py (25 original values); no independent holdouts.")
    print("\nRelation | measured ± 1σ | epsilon inferred ± experimental 1σ | sector")
    print("---|---:|---:|---")
    for row in ROWS:
        epsilon = (row.value / row.count) ** (1 / row.power)
        se = epsilon * row.sigma / (row.power * row.value)
        print(f"{row.name} | {row.value:.6g} ± {row.sigma:.2g} | "
              f"{epsilon:.6f} ± {se:.6f} | {row.sector}")

    print("\nSnapshot inventory (all 25 original rows, no double-counting):")
    print("Observable | formula | snapshot value ± quoted 1σ | source class | role")
    print("---|---|---:|---|---")
    rows = predictions()
    assert len(rows) == 25
    for name, formula, _, obs, sigma, unit in rows:
        if name in CORE_NAMES:
            role = "inverse fit (same data as above)"
        elif name in DERIVED_NAMES:
            role = "dependent ratio; excluded"
        elif name in INPUT_NAMES:
            role = "denominator/input to inverse fit; also a separate claim"
        elif name in NEUTRINO_NAMES:
            role = "other PMNS claim; not same power law"
        else:
            role = "other claim; not same power law"
        if name in DERIVED_NAMES:
            source = "derived from overlapping mass inputs; quoted σ untraced"
        elif name == "m_ν₃":
            source = "oscillation floor, not direct mass measurement"
        elif name in PMNS_NAMES:
            source = "NuFIT-class local snapshot, exact release unverified"
        elif name in CKM_NAMES:
            source = "CKM/PDG-class local snapshot, exact release unverified"
        else:
            source = "PDG-class local snapshot, exact release unverified"
        print(f"{name} | {formula} | {obs:.6g} ± {sigma:.2g} {unit} | "
              f"{source} | {role}")

    print("\nModel comparisons (all seven historically known rows; log-space Gaussian")
    print("diagnostics, fixed counts selected after the data; NOT Bayes factors):")
    for floor in (0, 0.01, 0.03):
        print(f"Assumed independent theory floor on observed y: {floor:.0%}")
        for label, grouping, counts in (
            ("shared with chosen counts", "shared", True),
            ("amplitude / probability", "power", True),
            ("CKM / neutrino / mass", "sector", True),
            ("one parameter per relation", "separate", True),
            ("naive no-count baseline", "shared", False),
        ):
            est, chi2, bic = fit(ROWS, floor, grouping, counts)
            parameters = ", ".join(f"{key}={math.exp(theta):.6f}±"
                                   f"{math.exp(theta) * se:.6f}"
                                   for key, (theta, se) in est.items())
            print(f"  {label}: chi2={chi2:.2f}, k={len(est)}, "
                  f"BIC*={bic:.2f}; {parameters}")
        print(f"  retrospective leave-one-row-out RMS standardized residual: "
              f"{holdout_error(ROWS, floor):.2f}")
    print("* BIC omits the identical likelihood normalization; compare differences")
    print("  only within a floor. It does NOT charge for selecting the seven counts,")
    print("  the formulas, or the rows after seeing their observed values. The")
    print("  no-count baseline is deliberately crude, not a competitive null.")


if __name__ == "__main__":
    main()
