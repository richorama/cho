"""
F0 orbit-geometry audit: do the real CHO orbits identify the coadjoint carriers?

Motivation
----------
`epsilon_symplectic_volume.py` computes representation dimensions 16 and 27
and verifies that dimensions multiply for a chosen direct-product group. It
does not compute Liouville volume or identify the real CHO carriers with the
compact coadjoint orbits used in Borel-Weil quantization.

This module checks a proposed coherent-state identification and makes its
remaining gap explicit. It computes real CHO orbit data, then compares it with
the compact coadjoint orbits used in Borel-Weil quantization.

  [16] Spin(9) acts on the real unit spinor sphere S^15. This odd-dimensional
       orbit is not symplectic. The Spin(9) coadjoint orbit for the spinor
       highest weight has real dimension 20 (ten positive B4 roots pair
       nontrivially with that weight). Its Borel-Weil quantization has dimension
       16, but it is not the sphere orbit. Sampled sphere-orbit tangent ranks do
       not select or identify the coadjoint orbit.

  [27] The real split-form algebra e6(-26) acts on the Albert rank-one cone; its
       nonzero orbit has computed tangent dimension 17, which is odd and hence
       not a coadjoint orbit. The rank-one equation is relevant CHO geometry, but
       it does not identify this real orbit with the compact E6 coadjoint orbit
       whose Borel-Weil quantization has dimension 27.

The F4 orbit OP^2 of a rank-one idempotent has tangent dimension 16, matching
dim Delta_9. This dimensional match is not an identification of the tangent
module with the Spin(9) spinor coadjoint orbit, nor does it provide a moment-map
reduction to the compact coadjoint carriers.

Honest scope (what this does NOT close)
---------------------------------------
* The Spin(9) spinor sphere S^15 and its 20-dimensional spinor coadjoint orbit
  are distinct spaces.
* The real E6(-26) rank-one cone orbit is odd-dimensional; its identification
  with the compact E6 coadjoint orbit used for Borel-Weil quantization is not
  established.
* The action's rank-one selection at the transition-kernel level does not derive
  coherent-state localization or a moment map to the compact coadjoint carriers.
  The external Delta_9 identification remains a module isomorphism, not a
  dynamical identity.

F0 is NOT promoted to DERIVED by this module. The orbit-selection bridge remains
open, including the identification of real CHO geometry with compact
coadjoint-orbit quantization.

Reuses the Spin(9)/J3(O) machinery; no scipy.

Run:
    PYTHONDONTWRITEBYTECODE=1 python3 compute/epsilon_orbit_selection.py
"""

from __future__ import annotations

import math

import numpy as np

from epsilon_weyl_isomorphism import (
    clifford9_generators,
    so9_from_clifford,
    jordan_product_tensor,
    derivation_algebra,
)
from epsilon_symplectic_volume import spin9_spinor_count, e6_minimal_count

PI = math.pi
DIM_DELTA9 = 16
DIM_J3O = 27
DIM_ARENA = DIM_DELTA9 * DIM_J3O          # 432
TOL = 1e-7


# --------------------------------------------------------------------------- #
# [16]  Real spinor sphere versus spinor coadjoint orbit                       #
# --------------------------------------------------------------------------- #
def spin9_spinor_sphere_tangent_samples(n_points: int = 8, seed: int = 0):
    """Sample tangent ranks of Spin(9) orbits on the real unit spinor sphere.

    Returns (tangent_dims, stabiliser_dims, n_generators)."""
    so9 = np.asarray(so9_from_clifford(clifford9_generators())).real  # (36,16,16)
    n_gen = so9.shape[0]
    rng = np.random.default_rng(seed)
    tangent_dims = []
    for _ in range(n_points):
        v = rng.standard_normal(16)
        v /= np.linalg.norm(v)
        tangent = np.array([so9[a] @ v for a in range(n_gen)])      # (36,16)
        tangent_dims.append(int(np.linalg.matrix_rank(tangent, tol=1e-9)))
    stabiliser_dims = [n_gen - d for d in tangent_dims]
    return tangent_dims, stabiliser_dims, n_gen


def spinor_coadjoint_orbit_dimension() -> tuple[int, int]:
    """Count active positive B4 roots for the Spin(9) spinor highest weight."""
    roots = []
    for i in range(4):
        short = [0] * 4
        short[i] = 1
        roots.append(short)
    for i in range(4):
        for j in range(i + 1, 4):
            plus = [0] * 4
            plus[i] = plus[j] = 1
            minus = [0] * 4
            minus[i], minus[j] = 1, -1
            roots.extend((plus, minus))
    active_roots = sum(sum(root) != 0 for root in roots)
    return active_roots, 2 * active_roots


# --------------------------------------------------------------------------- #
# [27]  Real E6(-26) rank-one orbit versus compact coadjoint orbit             #
# --------------------------------------------------------------------------- #
#
# Convention (epsilon_weyl_isomorphism.jordan_product_tensor): a J3(O) element is
# a 27-vector whose three diagonal real entries sit at indices 0,1,2; the
# identity is e0+e1+e2.  The Jordan product is (X o Y)_k = sum_ij T[k,i,j] X_i Y_j.
_T = jordan_product_tensor()
_IDENT = np.zeros(27)
_IDENT[0] = _IDENT[1] = _IDENT[2] = 1.0


def _jordan_square(x):
    return np.einsum("kij,i,j->k", _T, x, x)


def _trace(x):
    return x[0] + x[1] + x[2]


def freudenthal_sharp(x):
    """X# = X o X - tr(X) X + sigma2(X) I, with sigma2 = (tr(X)^2 - tr(X o X))/2.
    For a 3x3 Jordan algebra X# is (up to transpose) the matrix of cofactors, so
    X# = 0 iff X has rank <= 1. This describes the real Albert rank-one locus."""
    xsq = _jordan_square(x)
    t1 = _trace(x)
    sigma2 = 0.5 * (t1 * t1 - _trace(xsq))
    return xsq - t1 * x + sigma2 * _IDENT


def _diag(a, b, c):
    v = np.zeros(27)
    v[0], v[1], v[2] = a, b, c
    return v


def primitive_idempotents():
    """The three diagonal primitive (rank-one) idempotents E1,E2,E3 of J3(O).
    These are the three generations (epsilon_rank_one_kernel, Lever A): each is
    rank one, mutually orthogonal, and E1+E2+E3 = I."""
    return [_diag(1, 0, 0), _diag(0, 1, 0), _diag(0, 0, 1)]


def sharp_rank_one_table():
    """|X#| on representatives of each Jordan rank."""
    reps = {
        "E1 = diag(1,0,0)  rank1": _diag(1, 0, 0),
        "diag(2,0,0)       rank1": _diag(2, 0, 0),
        "diag(1,1,0)       rank2": _diag(1, 1, 0),
        "I = diag(1,1,1)   rank3": _diag(1, 1, 1),
    }
    return {name: float(np.linalg.norm(freudenthal_sharp(x))) for name, x in reps.items()}


# --------------------------------------------------------------------------- #
#  Orbit-tangent dimensions: rank-one is the MINIMAL orbit; f4-tangent = 16     #
# --------------------------------------------------------------------------- #
def _left_mult(x):
    """(L_X)_{k,j} = sum_i T[k,i,j] X_i, the Jordan left-multiplication matrix."""
    return np.einsum("kij,i->kj", _T, x)


def _e6_generators():
    """A basis of the reduced structure algebra e6(-26) = der(J) (+) {L_X : trX=0}
    acting on the real 27: 52 derivations (f4) plus 26 traceless left-multiplications."""
    f4, _ = derivation_algebra(_T)
    f4 = [np.asarray(g) for g in f4]
    traceless_dirs = [_diag(1, -1, 0), _diag(1, 1, -2)]
    traceless_dirs += [np.eye(27)[i] for i in range(3, 27)]
    boosts = [_left_mult(x) for x in traceless_dirs]
    return f4 + boosts, f4


def orbit_tangent_dim(generators, x):
    tangent = np.array([g @ x for g in generators])
    return int(np.linalg.matrix_rank(tangent, tol=1e-7))


def e6_orbit_dimensions():
    """Orbit-tangent dimensions for the real e6(-26) and f4 actions."""
    e6, f4 = _e6_generators()
    rank_one = _diag(1, 0, 0)
    rank_three = _diag(1, 1, 1)
    return {
        "n_e6": len(e6),
        "n_f4": len(f4),
        "e6_tangent_rank_one": orbit_tangent_dim(e6, rank_one),
        "e6_tangent_rank_three": orbit_tangent_dim(e6, rank_three),
        "f4_tangent_rank_one": orbit_tangent_dim(f4, rank_one),
    }


# --------------------------------------------------------------------------- #
#  Driver                                                                      #
# --------------------------------------------------------------------------- #
def main() -> bool:
    tangent_dims, stab_dims, n_gen = spin9_spinor_sphere_tangent_samples()
    active_roots, spinor_coadjoint_dim = spinor_coadjoint_orbit_dimension()
    spin9 = spin9_spinor_count()
    e6 = e6_minimal_count()
    sharp = sharp_rank_one_table()
    orb = e6_orbit_dimensions()
    primitives = primitive_idempotents()

    # the action's selected vacua (rank-one primitive idempotents) all sit on the
    # E6 minimal (sharp-zero) orbit, and resolve the identity:
    prim_sharp = [float(np.linalg.norm(freudenthal_sharp(E))) for E in primitives]
    prim_sum = sum(primitives)
    prim_idempotent = [float(np.linalg.norm(_jordan_square(E) - E)) for E in primitives]

    bs_product = spin9["spinor"] * e6["fundamental_27"]

    print("=" * 78)
    print("  F0 ORBIT-GEOMETRY AUDIT")
    print("  Do the real CHO orbits identify the coadjoint carriers?")
    print("=" * 78)
    print()
    print("  [16]  Spin(9) real spinor sphere versus spinor coadjoint orbit")
    print("  " + "-" * 74)
    print(f"  sampled sphere-orbit tangent dimensions: {tangent_dims}")
    print(f"  sampled stabiliser dimensions:            {stab_dims}")
    print("  S^15 is 15-dimensional and odd; it is not symplectic.")
    print(f"  spinor highest weight pairs with {active_roots} positive B4 roots")
    print(f"  => its coadjoint orbit has real dimension {spinor_coadjoint_dim}, not 15.")
    print(f"  Borel-Weil spinor representation dimension = {spin9['spinor']:>3}  "
          f"(checks: vector {spin9['vector']}, adjoint {spin9['adjoint']})")
    print()
    print("  [27]  Real E6(-26) rank-one cone versus compact E6 coadjoint orbit")
    print("  " + "-" * 74)
    width = max(len(k) for k in sharp)
    for name, val in sharp.items():
        flag = "X# = 0  (rank at most one)" if val < TOL else "X# != 0"
        print(f"  |X#|  {name:<{width}} = {val:.3e}   {flag}")
    print(f"  the action's selected vacua = the 3 primitive idempotents E1,E2,E3:")
    print(f"     |E_i#|             = {[f'{v:.1e}' for v in prim_sharp]}  (rank-one real locus)")
    print(f"     |E_i o E_i - E_i|  = {[f'{v:.1e}' for v in prim_idempotent]}  (idempotent)")
    print(f"     |E1+E2+E3 - I|     = {np.linalg.norm(prim_sum - _IDENT):.1e}  (resolve identity)")
    print(f"  real e6(-26) rank-one cone orbit tangent dimension = {orb['e6_tangent_rank_one']}")
    print("  This is odd, so it is not a coadjoint orbit. The compact E6")
    print("  coadjoint orbit quantized to 27 has not been identified with it.")
    print(f"  Borel-Weil minimal representation dimension = {e6['fundamental_27']:>3}  "
          f"(check: adjoint {e6['adjoint_78']})")
    print()
    print("  Interlock: the F4 orbit OP^2 = F4/Spin(9) of a rank-one idempotent")
    print("  " + "-" * 74)
    print(f"  real e6(-26) tangent dim @ rank-one  = {orb['e6_tangent_rank_one']:>2}")
    print(f"  e6-orbit tangent dim @ rank-three= {orb['e6_tangent_rank_three']:>2}   (generic, larger)")
    print(f"  f4-orbit tangent dim @ rank-one  = {orb['f4_tangent_rank_one']:>2}   = dim Delta_9 = 16")
    print("  => this dimension match does not identify a real orbit with a")
    print("     compact coadjoint orbit or supply a moment-map reduction.")
    print()
    print("  Synthesis")
    print("  " + "-" * 74)
    print(f"  product of representation dimensions = 16 x 27 = {bs_product}")
    print(f"  pi / {bs_product} = {PI / bs_product:.10f}; arithmetic only, not a derived measure")
    print()

    checks = {
        "sampled Spin(9) spinor-sphere tangent dimensions are 15":
            all(d == 15 for d in tangent_dims),
        "sampled Spin(9) spinor-sphere stabiliser dimensions are 21":
            all(s == 21 for s in stab_dims),
        "spinor-weight B4 coadjoint orbit is 20-dimensional, not S^15":
            active_roots == 10 and spinor_coadjoint_dim == 20
            and spinor_coadjoint_dim != 15,
        "Spin(9) spinor representation dimension = 16": spin9["spinor"] == DIM_DELTA9,
        "Spin(9) method checks (vector 9, adjoint 36)":
            spin9["vector"] == 9 and spin9["adjoint"] == 36,
        "Freudenthal sharp vanishes on the real Albert rank-one locus":
            sharp["E1 = diag(1,0,0)  rank1"] < TOL and sharp["diag(2,0,0)       rank1"] < TOL,
        "Freudenthal sharp non-zero on rank-two and rank-three":
            sharp["diag(1,1,0)       rank2"] > TOL and sharp["I = diag(1,1,1)   rank3"] > TOL,
        "the 3 primitive idempotents lie on the real Albert rank-one locus":
            all(v < TOL for v in prim_sharp),
        "the 3 primitive idempotents resolve the identity E1+E2+E3 = I":
            np.linalg.norm(prim_sum - _IDENT) < TOL,
        "E6 minuscule representation dimension = 27": e6["fundamental_27"] == DIM_J3O,
        "E6 method check (adjoint 78)": e6["adjoint_78"] == 78,
        "real E6(-26) rank-one cone is smaller than rank-three orbit":
            orb["e6_tangent_rank_one"] < orb["e6_tangent_rank_three"],
        "real E6(-26) rank-one cone is not symplectic":
            orb["e6_tangent_rank_one"] == 17 and orb["e6_tangent_rank_one"] % 2 == 1,
        "f4-orbit (OP^2) tangent at rank-one = 16 = dim Delta_9":
            orb["f4_tangent_rank_one"] == DIM_DELTA9,
        "product of Borel-Weil representation dimensions = 16 x 27 = 432":
            bs_product == DIM_ARENA,
    }
    width = max(len(k) for k in checks)
    for name, ok_ in checks.items():
        print(f"  [{'PASS' if ok_ else 'FAIL'}] {name:<{width}}")
    ok = all(checks.values())
    print()
    print("  AUDIT STATUS:", "PASS" if ok else "FAIL",
          "- real orbit computations and dimension distinctions check.")
    print("  BRIDGE STATUS: coadjoint-orbit selection is NOT established. The")
    print("                 Spin(9) spinor sphere and its 20D coadjoint orbit differ;")
    print("                 the real E6(-26) rank-one cone is not the compact orbit")
    print("                 quantized to 27. Full CHO dynamics must still supply")
    print("                 the carrier identification. F0 NOT promoted.")
    print()

    # Stable arithmetic / geometric theorems (regression guards):
    assert all(d == 15 for d in tangent_dims)
    assert all(s == 21 for s in stab_dims)
    assert active_roots == 10 and spinor_coadjoint_dim == 20
    assert spinor_coadjoint_dim != 15
    assert spin9["spinor"] == 16 and spin9["vector"] == 9 and spin9["adjoint"] == 36
    assert sharp["E1 = diag(1,0,0)  rank1"] < TOL
    assert sharp["diag(2,0,0)       rank1"] < TOL
    assert sharp["diag(1,1,0)       rank2"] > TOL
    assert sharp["I = diag(1,1,1)   rank3"] > TOL
    assert all(v < TOL for v in prim_sharp)
    assert np.linalg.norm(prim_sum - _IDENT) < TOL
    assert e6["fundamental_27"] == 27 and e6["adjoint_78"] == 78
    assert orb["e6_tangent_rank_one"] == 17
    assert orb["e6_tangent_rank_one"] % 2 == 1
    assert orb["f4_tangent_rank_one"] == 16
    assert orb["e6_tangent_rank_one"] < orb["e6_tangent_rank_three"]
    assert bs_product == 432
    return ok


if __name__ == "__main__":
    raise SystemExit(0 if main() else 1)
