"""Compare the Berry lift with the natural tangent x Albert lift. Diagnostic only.

Use the swap in formal/CHO/BerryHalfTurnSymmetry.lean. The equator z=0
and the real great circle y=0 are both reversed, fixing P+ and P- at x=+/-1.
Let S+ and S- be the lifted involutions on those fibers, and U the forward
transport from + to - on one arc. For equivariant transport the other arc
from + to - has transport S- U S+. Thus around the circle

    H = S+ U^{-1} S- U,    det H = (-1)^(m- - m+),

where m is the dimension of the negative eigenspace of S. At least |m- - m+|
modes have H=-1: intersect the larger negative space with the other positive
space after transport. Also S+ H S+ = H^{-1}, excluding any scalar other
than +/-1. This uses full transport equivariance, NOT just even trace curvature.
For a real metric connection the determinant sign alone needs no equivariance:
the orientation character is independent of the connection (compute it with
an invariant one, obtained by averaging). The multiplicity bound still uses
symmetry. Complexifying a real lift preserves the involution multiplicities.

Berry line + 431 trivials: the Bloch eigenlines at +/- have swap eigenvalues
+1 and -1, and the lift fixes all spectators. Hence H is conjugate to exactly
one reflection, regardless of U. This is NOT the diagonal lift on the bundle
E_P = J_{1/2}(P) tensor J, with J the Albert algebra. We compute the latter
on the actual fixed fibers by rational row reduction below, not by assigning
weights to 432 modes. This is one candidate for the physical carrier, not a
proof that every 16 x 27 bundle has this lift.

Subgroup inputs (standard branching, not proved by the row reduction):
* On y=0, G2 fixes every real projector. O = 1 + 7 with 7 real irreducible
  of real type. Only 1 x 1 and 7 x 7 contribute singlets, once per pair.
* On z=0, the pointwise subgroup fixing the chosen imaginary unit is SU(3).
  O = 1 + 1 + 6 over R; 6 is the underlying real 3 of complex type, so
  6 x 6 contributes TWO real singlets (metric and Kahler form) per pair.
The swap acts on slot multiplicities, not on the imaginary-unit labels.
Use transport preserving the corresponding singlet bundle for each subtest.
The SU(3) result tests the analogous projection, not a continuation of the
G2 singlet bundle off the real locus.

An odd determinant is not a count of exactly one negative mode, a reason
to divide by 432 rather than the sector rank, or a seed action. No promotion.
Run: python3 experiments/pi432_action_search/half_turn_carrier_test.py
"""
from fractions import Fraction as F

from f4_breaking_vacuum_gate import DIM, SLOTS, add, basis, jordan, nullspace, scal
from peirce_grade_reflection_gate import mat_to_vec, vec_to_mat


def swap(v):
    m = vec_to_mat(v)
    p = (1, 0, 2)
    return mat_to_vec([[m[i][j] for j in p] for i in p])


def signs(indices, point=None):
    """Return (+,-) multiplicities, optionally imposing 2 L_point v = v."""
    cols = [basis(i) for i in indices]
    rows = []
    if point is not None:
        rows = list(zip(*(add(scal(2, jordan(point, b)), scal(-1, b)) for b in cols)))

    def count(s):
        eq = list(zip(*(add(swap(b), scal(-s, b)) for b in cols)))
        return len(nullspace(rows + eq, len(cols)))

    return count(1), count(-1)


def tensor(a, b):
    return a[0]*b[0] + a[1]*b[1], a[0]*b[1] + a[1]*b[0]


def direct(*pairs):
    return tuple(map(sum, zip(*pairs)))


def fixed_fiber(x):
    # P_x = (e1 + x e2)(e1 + x e2)^T / 2.
    p = scal(F(1, 2), add(add(basis(0), basis(1)), scal(x, basis(SLOTS[0, 1]))))
    assert swap(p) == p and jordan(p, p) == p
    real = [0, 1, 2, *SLOTS.values()]
    imag = [[slot + k for slot in SLOTS.values()] for k in range(1, 8)]

    def blocks(point):
        r = signs(real, point)
        m = signs(imag[0], point)
        assert all(signs(indices, point) == m for indices in imag[1:])
        total = signs(range(DIM), point)
        assert total == direct(r, *([m] * 7))
        return r, m, total

    jr, jm, j = blocks(None)
    tr, tm, t = blocks(p)
    mm = tensor(tm, jm)
    return {
        'J': j,
        'tangent': t,
        'tangent x J': tensor(t, j),
        'G2 singlets (real loop)': direct(tensor(tr, jr), mm),
        'SU3 singlets (complex loop)': direct(tensor(direct(tr, tm), direct(jr, jm)), mm, mm),
    }


def main():
    plus, minus = fixed_fiber(1), fixed_fiber(-1)
    print(f'{"fiber":30} rank   m+   m-  delta  det H')
    for name, expected in {
        'J': (27, 16, 16),
        'tangent': (16, 8, 16),
        'tangent x J': (432, 216, 176),
        'G2 singlets (real loop)': (18, 9, 10),
        'SU3 singlets (complex loop)': (48, 24, 24),
    }.items():
        rank = sum(plus[name])
        a, b = plus[name][1], minus[name][1]
        assert rank == sum(minus[name]) and (rank, a, b) == expected
        print(f'{name:30} {rank:4} {a:4} {b:4} {b-a:+6} {1-2*((b-a)%2):+6}')


if __name__ == '__main__':
    main()
