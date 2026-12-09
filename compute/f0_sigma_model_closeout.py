"""
F0 SIGMA-MODEL CLOSEOUT — the OP^2 topological-action route, consolidated.
==========================================================================

Why this module exists
----------------------
The pi/432 (F0) lever — the single internal object that could flip the scoreboard
sign — has now been probed from every internal angle. The Connes spectral-triple
route is closed out by `f0_phase1_closeout` (heat-kernel a4/a2 REFUTED, L_X-spectrum
ratios PARTIAL; both converge on ONE missing dynamical seed-selection action), and
the topological-theta route by `f0_theta_reality_gate` (KO-6 forces theta = 0).

A SEPARATE route — a Berry/Wess-Zumino sigma-model on the triality-vacuum manifold
OP^2 = F4/Spin(9), the "topological not analytic" object that BOTH the heat-kernel
refutation (Phase 1.3) and the adelic keeper (big_bets_closeout) point at — was run
across three EXPLORATORY modules:

  #86 berry_sigma_model_op2  — tests a candidate Berry/WZ kinetic term and N3
       potential. On the chosen complex slice the great-circle holonomy is pi.
       Its Berry line bundle cannot extend to OP^2 because the slice contracts.
       CONTENT fails STRUCTURALLY and that failure IS a NEW NO-GO: N3 (and every
       F4-INVARIANT, since F4 preserves the J3(O) spectrum) is CONSTANT on OP^2, so
       no F4-invariant potential can lift the vacuum degeneracy to a hierarchy.
  #87 berry_pi_intrinsic_op2 — computes the slice half-turn and tests F4
       preservation of real overlaps; this does not establish a Berry connection
       or a transported holonomy on OP^2.
  #88 f4_breaking_seed_op2   — tests the frame-breaking height
       V_A(P) = Tr(P o A). A distinct-spectrum spurion has three critical
       points, but the values are spec(A), so the magnitudes stay input.
       A rank-one spurion alone leaves a degenerate critical set.

This module is the CLOSEOUT of that route. Like `f0_phase1_closeout` for the NCG
route and `big_bets_closeout` for the big-bets arc, it is NOT another derivation
attempt — hunting yet another internal derivation of pi/432 is the treadmill the
standing notes warn against. It is the opposite: a REPORTER that RECORDS the
sigma-model route as a converging-negative so the ground is never re-covered, and
states the one genuinely-new SHARPENING the route contributes.

The convergence (the closeout result)
-------------------------------------
The sigma-model, spectral-triple and topological-theta probes leave a dynamical
action producing pi/432 and selecting the seeds open. Their contract entries
are checked here, but neither their independence nor a unique action is proved.

The one new thing this route adds (the SHARPENING)
--------------------------------------------------
It constrains a potential on OP^2: #86's no-go says every F4-INVARIANT
potential is flat there, so selecting a hierarchy on that target requires
symmetry-breaking data. This does not rule out spontaneous breaking by an
invariant action on a larger configuration space. #88 tests a frame-breaking
height: for a distinct-spectrum spurion its critical points give the frame, but
its critical values are the input spectrum. The rank-one spurion alone has a
degenerate critical set. A physical action, global Berry term, carrier, and seed
magnitudes remain open.

The honest fork outcome (bounded, moves no credit)
--------------------------------------------------
The scoreboard sign does NOT flip: neither a global kinetic term nor seed
selection has been derived. pi/432 stays GEOMETRIC/open in the existing ledger, F0 stays
GEOMETRIC/open, the standing null is unchanged. No Bayes credit moves; the ladder
(-21.3 / -3.2 / +5.6 / +36.2) and the frozen registry are untouched. Standing
position: the standalone math (PAPER_JORDAN_THEOREMS.md) + the honest null + the
one live EXTERNAL lever (sin^2 theta23 = 4/7, DUNE / Hyper-K).

What it imports (source of truth, never re-derived here)
--------------------------------------------------------
* `audit_contract.CONTRACTS` -> the three sigma-model contracts AND the four
  converging-negative contracts; this module asserts each sigma-model probe is
  STATUS_EXPLORATORY / VERDICT_OPEN and still humble (>=1 open bridge AND >=1 kill
  condition), and that the four converging-negative routes are all real artifacts.
* `scoreboard.scoreboard()` -> the headline ln B ladder; this module asserts the
  EARNED floor is still -3.2 < 0, i.e. the whole sigma-model route moved no credit.

The assertions are a TRIPWIRE against silent drift, not a cage: they catch a probe
quietly promoted or the floor quietly moved, and force any change to be DELIBERATE.
REPORTER, not a source: credit is earned in physics artifacts, never granted here.

No scipy. Run:
    PYTHONDONTWRITEBYTECODE=1 python3 compute/f0_sigma_model_closeout.py
"""

import math

import audit_contract
import scoreboard


PI = math.pi
EPS0_SQ = PI / 432.0                       # assumed eps0^2 = pi/432

# No credit moved: today's EARNED scoreboard floor (a tripwire vs SILENT drift,
# not a frozen constant -- when the science earns a different floor, update and
# re-verify deliberately; this only forbids the sigma-model route moving it).
LNB_FLOOR = -3.2
LNB_TOL = 0.25


# The three OP^2 sigma-model EXPLORATORY modules, in build order (artifacts #86-#88).
SIGMA_MODEL_MODULES = (
    "berry_sigma_model_op2",   # #86 slice phase and invariant-potential no-go
    "berry_pi_intrinsic_op2",  # #87 slice phase and F4 metric transport
    "f4_breaking_seed_op2",    # #88 F4-breaking: generations = Morse critical points
)

# Four previously reported negative routes.
# Each row: (route, source-of-truth contract, what that route found).
CONVERGING_NEGATIVES = (
    ("prefactor (heat-kernel a4/a2)", "f0_spectral_action_heatkernel",
     "the finite spectral action's a4/a2 = 0.00582895 is a pi-FREE rational, so it "
     "can never equal the transcendental pi/432 -- pi/432 is NOT an analytic output"),
    ("ratios (L_X spectrum)", "spectral_action_432",
     "the octonionic averaging-law spectrum forces the mass STRUCTURE but the best "
     "single-knob eps0 ladder misses the absolute charged-lepton hierarchy by ~1.40 decades"),
    ("topological theta", "f0_theta_reality_gate",
     "the KO-6 / real-structure data force theta = 0 (eta = 0, mod-2 index 0, no "
     "Kramers Z2), so no topological theta-term carries the constant either"),
    ("sigma-model on OP^2 (this route)", "f4_breaking_seed_op2",
     "the chosen slice has Berry holonomy pi, but its line bundle cannot extend to "
     "OP^2; every F4-INVARIANT potential is flat there"),
)

# The sigma-model route's one genuinely-new SHARPENING of the missing object.
SHARPENING = (
    "FORM: the chosen complex slice has Berry holonomy pi; its nontrivial line "
    "bundle cannot extend over OP^2 because the slice contracts. F4 metric "
    "transport alone does not establish a global connection or phase.",
    "NO-GO: no F4-INVARIANT potential can select a hierarchical seed -- N3 and "
    "every F4-invariant is constant on the rank-one vacuum manifold. This does "
    "not exclude spontaneous breaking in a larger space.",
    "DIRECTION: a distinct-spectrum frame spurion A gives three critical points "
    "of V_A(P) = Tr(P o A); a rank-one A alone leaves a degenerate critical set.",
    "MAGNITUDE (open): the critical values are spec(A), so the seed magnitudes "
    "are input; the action and normalization of pi/432 remain open.",
)


# --------------------------------------------------------------------------
def sigma_model_contracts():
    """The (name, AuditContract) pairs for the three OP^2 sigma-model modules."""
    return [(m, audit_contract.CONTRACTS[m]) for m in SIGMA_MODEL_MODULES]


def all_exploratory_open():
    """True iff every sigma-model module is EXPLORATORY/OPEN and still humble.

    'Still humble' = it carries at least one open bridge AND at least one kill
    condition, so a silent promotion (which would strip those) is caught.
    """
    for _name, c in sigma_model_contracts():
        if c.status != audit_contract.STATUS_EXPLORATORY:
            return False
        if c.verdict != audit_contract.VERDICT_OPEN:
            return False
        if not c.open_bridges or not c.kill_conditions:
            return False
    return True


def converging_negatives_are_real():
    """True iff all four converging-negative routes name real audited contracts."""
    return all(name in audit_contract.CONTRACTS for _route, name, _found in CONVERGING_NEGATIVES)


def scoreboard_floor():
    """Today's EARNED ln B floor from the source-of-truth scoreboard."""
    _gain, _n, _n_eff, rows = scoreboard.scoreboard(F=3.0)
    for label, _k, ln_b in rows:
        if "closed theorems" in label:
            return float(ln_b)
    raise KeyError("closed-theorem floor row not found in scoreboard")


# --------------------------------------------------------------------------
def main():
    print("=" * 78)
    print("F0 SIGMA-MODEL CLOSEOUT: the OP^2 topological-action route, consolidated")
    print("=" * 78)

    # ---- [A] the route --------------------------------------------------
    print("\n[A] THE ROUTE -- candidate Berry/WZ sigma-model on OP^2, 3 modules")
    print("    #86 berry_sigma_model_op2  : slice holonomy = pi; potential no-go")
    print("                                 (N3 and every F4-invariant flat on OP^2)")
    print("    #87 berry_pi_intrinsic_op2 : F4 preserves real overlap data, not a")
    print("                                 constructed global Berry connection")
    print("    #88 f4_breaking_seed_op2   : distinct-spectrum frame spurion -> critical")
    print("                                 points; values = spec(A) (input)")

    # ---- [B] the four converging-negatives ------------------------------
    print("\n[B] FOUR REFERENCED NEGATIVE ROUTES")
    for route, src, found in CONVERGING_NEGATIVES:
        print(f"\n    {route}")
        print(f"      <- {src}")
        for line in _wrap(found, 70):
            print(f"      {line}")
    print("\n    A derived dynamical action must produce pi/432 and select the seeds.")
    print("    These probes do not establish that the action or its carrier is unique.")

    # ---- [C] the sharpening ---------------------------------------------
    print("\n[C] THE ONE NEW THING THIS ROUTE ADDS -- what KIND of action is missing")
    for item in SHARPENING:
        for j, line in enumerate(_wrap(item, 70)):
            print(f"    {'- ' if j == 0 else '  '}{line}")
    print("\n    Selecting a hierarchy needs symmetry-breaking data; whether and how")
    print("    a physical action supplies them, including spontaneous breaking, is open.")

    # ---- [D] tamper-evident standing position ---------------------------
    expl_open = all_exploratory_open()
    cn_real = converging_negatives_are_real()
    floor = scoreboard_floor()
    n_modules = len(SIGMA_MODEL_MODULES)
    print("\n[D] STANDING POSITION (tamper-evident)")
    print(f"    all {n_modules} sigma-model probes still EXPLORATORY/OPEN (and humble): {expl_open}")
    print(f"    the four converging-negative routes are all real artifacts  : {cn_real}")
    print(f"    EARNED scoreboard floor (this route moved no credit)        : ln B = {floor:+.1f}")
    print(f"    the floor is still negative (the null still wins)           : {floor < 0.0}")
    print(f"    assumed absolute scale                                      : eps0^2 = pi/432 = {EPS0_SQ:.6f}")

    print("\n    Verdict: the OP^2 sigma-model route is an HONEST CONVERGING-NEGATIVE.")
    print("    The slice phase is pi, but its line bundle cannot extend over OP^2.")
    print("    A global kinetic term, carrier, action, and seed selection remain open.")
    print("    No constant is promoted and no Bayes credit moves.")
    print("=" * 78)

    # ---- tripwire assertions (forbid SILENT drift only) -----------------
    # [1] every sigma-model module exists, is EXPLORATORY/OPEN, and stays humble.
    names = {n for n, _c in sigma_model_contracts()}
    assert names == set(SIGMA_MODEL_MODULES), "a sigma-model module is missing from CONTRACTS"
    assert len(SIGMA_MODEL_MODULES) == 3, "the sigma-model module count changed -- re-confirm the arc"
    assert expl_open, (
        "a sigma-model probe is no longer EXPLORATORY/OPEN-and-humble -- if one was "
        "genuinely promoted, move its credit deliberately on the scoreboard and update "
        "this reporter; do NOT let it drift silently")
    # [2] the reporter still references four real contracts.
    assert len(CONVERGING_NEGATIVES) == 4, "the converging-negative count changed -- re-confirm the convergence"
    assert cn_real, "a converging-negative route no longer names a real audited contract"
    # [3] the sharpening keeps the slice, no-go, direction and magnitude clauses.
    assert len(SHARPENING) == 4, "the sharpening lost a clause -- FORM/no-go/direction/magnitude"
    assert EPS0_SQ > 0.0, "the assumed eps0^2 = pi/432 must stay positive"
    # [4] the whole route moved NO credit: the earned floor is unchanged and < 0.
    assert abs(floor - LNB_FLOOR) < LNB_TOL, (
        "the scoreboard floor moved -- the sigma-model route must not change earned credit; "
        "if the science earned a new floor, update LNB_FLOOR deliberately and re-verify")
    assert floor < 0.0, "the earned floor went non-negative without being earned"
    # [5] this reporter must itself stay EXPLORATORY (it grants no credit).
    assert (audit_contract.CONTRACTS["f0_sigma_model_closeout"].status
            == audit_contract.STATUS_EXPLORATORY), \
        "the closeout reporter must stay EXPLORATORY -- it grants no Bayes credit"
    return True


def _wrap(text, width):
    """Tiny word-wrapper (no textwrap dependency needed)."""
    words, line, out = text.split(), "", []
    for w in words:
        if line and len(line) + 1 + len(w) > width:
            out.append(line)
            line = w
        else:
            line = f"{line} {w}".strip()
    if line:
        out.append(line)
    return out


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)
