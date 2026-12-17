# Inverse evidence audit: a shared free parameter

**Overall verdict: inconclusive.** The original repository snapshot made the
seven marginal inverse estimates appear to agree within about 2%, but the
coefficients, assignments and choice of observables were developed after the
measurements. No independently resolved holdout tests the shared-parameter
claim. This is a retrospective compatibility check, not evidence that CHO or
`pi/432` is the mechanism. In particular, do not use the historical CHO
Bayes-factor/scoreboard as an independent evaluation of this inverse model.

**Source-refresh correction (2026-12-09):** using versioned PDG/NuFIT inputs
changes the picture. The old `m_s/m_b` and Georgi-Jarlskog comparisons used
`m_s(2 GeV)` alongside `m_b(m_b)`, which are not a same-scale ratio. A
one-loop conversion to 2 GeV gives `m_s/m_b ~= 0.01985`, not `0.02219`;
the corresponding `e` inferred from `m_s/m_b = 3e²` is `0.08134`.
This is about 10% below the formula's target ratio and also moves the
cross-sector `8/3` comparison by about 11%. These are diagnostic mismatches,
not formal exclusions: the one-loop running is not a precision calculation
and no bridge uncertainty has been established. The prior fit table below is
retained only as the original snapshot calculation.

## Reproduce the evidence

Run `.venv/bin/python compute/inverse_parameter_audit.py` from the repository
root. The program prints a **25-row inventory** from
`compute/summary_table.py`, including every formula, observation, quoted
uncertainty, source class and role, followed by the seven-row inverse table
and model comparisons. The seven input relations and propagated ratio
uncertainties come from `compute/epsilon_knob_consistency.py`; the script does
not silently refresh data. `PYTHONDONTWRITEBYTECODE=1 .venv/bin/python -m
unittest discover -s tests -p test_inverse_parameter_audit.py -q` checks
the inverse fitting on synthetic data. Numbers below are snapshot
diagnostics, **not current experimental averages**.

## Versioned source refresh

The refreshed calculations live in `compute/sourced_parameter_refresh.py`.
Reproduce them with `.venv/bin/python compute/sourced_parameter_refresh.py`;
the common-scale mass comparison is also printed by
`.venv/bin/python compute/mass_ratio_rg_audit.py`. Source pointers:

| Input | Exact source/version and value used |
|---|---|
| CKM matrix | [PDG Review 2026, CKM matrix](https://pdgweb.lbl.gov/2026/reviews/rpp2026-rev-ckm-matrix.pdf): displayed fit matrix `|V_us| = 0.22517 ± 0.00068`, `|V_cb| = 0.04189 +0.00081/-0.00069`. These are correlated *fit outputs* (the review notes unitarity correlations), not independent raw measurements. |
| Neutrino angle and splittings | [NuFIT 5.3 parameter table](https://www.nu-fit.org/sites/default/files/v53.tbl-parameters.pdf), data through March 2024, normal ordering without SK-atm: `sin²θ13 = 0.02203 +0.00056/-0.00058`, `Δm²21 = 7.41 +0.21/-0.20 × 10⁻⁵ eV²`, `Δm²31 = +2.505 +0.024/-0.026 × 10⁻³ eV²`. These are 1D profile intervals from a joint fit. NuFIT 5.3 [release notes](https://www.nu-fit.org/sites/default/files/v53.release-notes.pdf) publish multidimensional Δχ² tables; the covariance has not been reconstructed here. NuFIT 6.1 (data through November 2025) is available, but this refresh does not substitute its numerical table; do not call the NuFIT inputs current. |
| Quark masses | [PDG Summary Tables 2026: quarks](https://pdg.lbl.gov/2026/tables/rpp2026-sum-quarks.pdf): `m_s(2 GeV)=92.9±0.7 MeV`, `m_c(m_c)=1.2729±0.0045 GeV`, `m_b(m_b)=4.186±0.006 GeV`, all mass-summary errors labelled 90% CL. The [PDG top listing](https://pdg.lbl.gov/2026/listings/rpp2026-list-t-quark.pdf) gives a direct average `172.60±0.27 GeV`; that direct/Monte-Carlo mass is not an unambiguous MS-bar input, so `m_c/m_t` is excluded. |
| Lepton masses | [PDG Summary Tables 2026: leptons](https://pdg.lbl.gov/2026/tables/rpp2026-sum-leptons.pdf): `m_mu=105.6583755±0.0000023 MeV`, `m_tau=1776.93±0.09 MeV`. |
| QCD running input | Existing repository one-loop convention, `alpha_s(M_Z)=0.1179` from the PDG 2024 input in `compute/rg_running.py`; its uncertainty is not propagated in the mass diagnostic. |

| Independently inverted row | Inferred `e` (marginal error only) | Limitation |
|---|---:|---|
| `|V_us| = sqrt(7)e` | `0.08511 ± 0.00026` | PDG CKM fit output |
| `|V_cb| = e/2` | `0.08378 ± 0.00162` | Same correlated PDG CKM fit; larger asymmetric error used |
| `sin²θ13 = 3e²` | `0.08569 ± 0.00113` | NuFIT 5.3 one-dimensional interval |
| `Δm²21/Δm²31 = 4e²` | `0.08600 ± 0.00126` | Approximate propagation assumes independent NuFIT marginals; covariance omitted |
| `m_s(2)/m_b(2) = 3e²` | `0.08134` (mass-only error `±0.00019`) | One-loop running; omits `alpha_s`, higher-loop, threshold and theory errors |
| `m_mu/m_tau = 8e²` | `0.08621 ± 0.0000022` | PDG physical masses; no model uncertainty included |

No values above are combined into a pooled estimate or model-comparison
statistic: the CKM and NuFIT covariance matrices and an independently
justified theory-error model are not included. The very small experimental
error on `m_mu/m_tau` is not a license to assign equally small uncertainty
to the CHO relation. Thus the source refresh supplies a stronger
scale-consistent warning for the mass bridge, but the overall statistical
verdict remains **inconclusive** pending higher-order running, the precise
top-mass scheme, joint fit covariances, and theory uncertainties.

### Covariance/provenance record

| Data group | Shared inputs / covariance status | How treated |
|---|---|---|
| PDG CKM matrix | `V_us` and `V_cb` come from one unitarity-constrained global fit. PDG notes matrix-element correlations; the displayed marginal intervals do not give their covariance. | Report each implied `e` separately; never multiply the two marginal likelihoods. |
| NuFIT 5.3 | The mixing angle and mass splittings come from the same global oscillation fit. Its multidimensional Δχ² projections are published, but not digitized/reconstructed for this audit. | Show marginal-derived values only; `Δm²21/Δm²31` error propagation is explicitly a diagonal approximation, not a joint likelihood. |
| PDG quark masses | `m_s`, `m_b`, `m_c` summaries use different schemes/scales and quoted 90% CL uncertainties. Covariance across underlying determinations is not supplied in the summary table. | Exclude `m_c/m_t`; run `m_b` to the `m_s` scale at one loop; display mass-only propagated uncertainty separately and do not use it as full uncertainty. |
| PDG lepton masses | Separate mass summaries; no joint covariance is used. | Use the ratio only as a marginal diagnostic; its measured precision is not the theory error. |

For each measured `y`, fit `y = c e^p` with `e` free. The constants `c` are
*empirical hypotheses*, not derived inputs; `pi/432` is absent from the fit.
The experimental-only error shown for each `e` is the first-order propagation
`sigma_e/e = sigma_y/(p y)`. Ratios are formed from distinct source masses
with independent-error propagation only, not a published joint covariance.

| Relation (ledger ID) | `c`, `p` | Snapshot `y ± sigma_y` | Inferred `e ± sigma_e` | Source and history |
|---|---:|---:|---:|---|
| `abs(V_us)` (C1) | `sqrt(7)`, 1 | `0.2243 ± 0.0005` | `0.084777 ± 0.000189` | CKM/PDG-class snapshot; formula in `21efbf6` (2026-06-03) |
| `abs(V_cb)` (C2) | `1/2`, 1 | `0.0422 ± 0.0008` | `0.084400 ± 0.001600` | Same class; formula in `21efbf6` |
| `sin²(theta13)` (N3) | `3`, 2 | `0.02203 ± 0.00056` | `0.085693 ± 0.001089` | NuFIT-class snapshot; formula in `16cbd7d` (2026-06-03) |
| `Delta m²21 / Delta m²31` (N2) | `4`, 2 | `0.02950 ± 0.00086` | `0.085878 ± 0.001252` | NuFIT-class snapshot; formula in `ecbf8d8` (2026-06-03) |
| `m_c/m_t` (M1) | `1`, 2 | `0.007351 ± 0.000116` | `0.085739 ± 0.000679` | `1.27 ± 0.02` / `172.76 ± 0.30` GeV from local mass snapshot; relation present by `ecbf8d8` |
| `m_s/m_b` (M2) | `3`, 2 | `0.022344 ± 0.000250` | `0.086303 ± 0.000482` | `0.0934 ± 0.0008` / `4.18 ± 0.03` GeV; same snapshot |
| `m_mu/m_tau` (M3) | `8`, 2 | `0.059460 ± 0.000010` | `0.086212 ± 0.000007` | `0.10566 ± 0.00001` / `1.77700 ± 0.00024` GeV; same snapshot |

The source in every row is **the repository snapshot**, not a verified
measurement citation for that exact value and uncertainty. The labels above
identify the apparent experimental family only. For a primary-source
reconstruction consult the [PDG 2024 quark summary](https://pdgaws.lbl.gov/2024/tables/rpp2024-sum-quarks.pdf),
[PDG 2024 CKM review](https://pdgweb.lbl.gov/2024/reviews/rpp2024-rev-ckm-matrix.pdf),
and [NuFIT 5.3 parameter table](http://www.nu-fit.org/sites/default/files/v53.tbl-parameters.pdf).
These sources **do not authenticate the snapshot**: for example NuFIT 5.3
lists `7.41` rather than `7.42` in units of `10^-5 eV²` for the solar
splitting, and `2.505` rather than `2.510` in units of `10^-3 eV²` for the
normal-ordering atmospheric splitting (without SK-atm). The snapshot's CKM
fit release, covariance and mass conventions are not specified.

The repository's earliest recorded formulas were written in June 2026,
well after the underlying measurements. The original intent cannot be
established from git history; none of these seven is an untouched
discovery-era holdout. The two CKM elements share fit assumptions, neutrino
angle and splitting estimates share oscillation data, and the mass inputs
reappear in other rows. A ratio is scale independent under *common-scale*
QCD running within the quark sector, but `m_c(m_c)` and `m_s(2 GeV)` are
combined here with `m_b(m_b)` and a top mass from event kinematics. Without
conversion to a common renormalization scheme and scale, the two quark
ratios are not precision tests. The `m_mu/m_tau` row dominates an
experimental-error-only fit; its assigned theoretical accuracy is unknown.

**Other 18 of 25 snapshot rows:** the three inter-sector mass ratios
(M6–M8) repeat the same mass information and their quoted errors have no
traced covariance; `m_t`, `m_b`, `m_tau` are also denominators in the fit
and separately claimed predictions. `m_H`, `alpha^-1`, `sin²theta_W`, `M_W`,
`m_nu3`, `J_CKM`, `m_u`, `m_d`, `m_e`, `abs(V_ub)`, `sin²theta12` and
`sin²theta23` have other formulas or extra parameters and are **not**
independent measurements of this simple shared power law. In particular,
`m_nu3 = 50.2 ± 1.3 meV` in the audit is an oscillation-derived floor, not
a direct absolute mass measurement. The script prints all 25 observed
values, uncertainties, and classification so none disappear from the audit.

## Compare alternatives, without pretending to discover the formulas

Fit `log(y) = log(c) + p log(e)` by weighted least squares using
`var(log y) = (sigma_y/y)^2 + f^2`. Here `f` is an **assumed**, independent
fractional model-error floor on each observation, tested at 0%, 1%, 3%.
It is not a measured theoretical uncertainty. All numbers use the same seven
rows; log-space linearization is an approximation to the experimental
likelihood. `BIC* = chi² + k log(7)` omits a common Gaussian normalization:
differences within one floor are descriptive only, and the comparison does
not charge for choosing the coefficients, models and rows after seeing data.

| Assumed floor `f` | Shared `e` (1 parameter) | Amplitude/probability (2) | CKM/neutrino/mass (3) | Separate `e` (7) | Retrospective leave-one-row-out RMS |
|---|---|---|---|---|---:|
| 0% | `e=0.086210`, `chi²=58.63`, `BIC*=60.57` | `chi²=0.87`, `BIC*=4.76` | `chi²=0.58`, `BIC*=6.42` | `chi²=0`, `BIC*=13.62` | 3.90 |
| 1% | `e=0.085928 ± 0.000286`, `chi²=3.30`, `BIC*=5.25` | `chi²=0.55`, `BIC*=4.44` | `chi²=0.38`, `BIC*=6.22` | `chi²=0`, `BIC*=13.62` | 0.75 |
| 3% | `e=0.085865 ± 0.000630`, `chi²=0.61`, `BIC*=2.55` | `chi²=0.15`, `BIC*=4.05` | `chi²=0.11`, `BIC*=5.94` | `chi²=0`, `BIC*=13.62` | 0.31 |

The non-CHO phenomenological **power-split** and **sector-split** baselines
reuse the same post-hoc coefficients but allow two or three parameter values.
With experimental errors alone a shared value is inconsistent (driven by
the muon/tau precision); with an assumed 1% floor both shared and split
models fit, with negligible BIC separation (`0.81`). At 3% the shared fit
is unsurprising because the floor exceeds the observed differences. The
naive count-free baseline (`c=1` for every row) fails badly, but is not a
serious null: it ignores the different observable scales. Leave-one-row-out
uses the same historical data/formulas and is **not** an independent holdout.
There is no defensible Bayes factor from this audit.

## What would change the verdict

Before any further data, fix the coefficients and scheme/scale, identify an
actual common-scale quark-mass input set and a joint covariance for CKM and
oscillation fits, and specify a quantitative, externally justified theory
error. This would make the *retrospective* consistency verdict interpretable,
but could not turn those observations into prospective evidence. For
positive evidence, register a **new observable's equation and uncertainty
band before its decisive measurement**, without using that measurement to
choose the coefficient, power or channel. Compare its out-of-sample
likelihood to a specified non-CHO baseline (e.g. power- or sector-split).
The locked future targets in `FUTURE_TESTS.md` are not currently settled
holdouts for *this* claim: Q2 is independent of `e`; Q1 rests on other scale
assumptions; Q3 imports `pi/432` and measured neutrino splittings. A stable,
independently estimated sector/power difference beyond justified theory
uncertainty would disfavor the shared parameter. Multiple pre-registered,
independent cross-sector agreements with a single freely fitted `e`, using
common-scale inputs, would support it; neither would by itself establish CHO.
