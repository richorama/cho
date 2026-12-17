"""Exact charge-closure check for the real G2 singlets. See REAL_SECTOR.md.

Quarantined. Run from the repository root:
    python3 experiments/pi432_action_search/real_sector_charge.py

Work on one tangent octonion at a time. For a real Jordan slot the G2
singlet is 1. For an imaginary slot it is sum_i e_i tensor e_i, represented
by the 8 x 7 matrix with columns e_1,...,e_7. Charge acts on the left only.
Use K = i(6Q - 3I), a REAL integral matrix, so K and Q generate the same
complex invariant subspaces. All ranks use rational row reduction.
"""

from f4_breaking_vacuum_gate import nullspace
from peirce_grade_reflection_gate import FANO_TRIPLES, e_unit, oct_mult


UNITS = [e_unit(i) for i in range(8)]


def aligned_pairs(f):
    """Orient all three Fano lines through f so that e_a e_b = e_f."""
    pairs = []
    for line in FANO_TRIPLES:
        if f in line:
            i = line.index(f)
            pairs.append((line[(i + 1) % 3], line[(i + 2) % 3]))
    assert sorted(u for pair in pairs for u in pair) == [i for i in range(1, 8) if i != f]
    return pairs


def charge_generator(pairs, v):
    # alpha=(L_a+iL_b)/2 gives alpha^dag alpha=(I-i L_a L_b)/2.
    # Compose left multiplications; do not reassociate octonion products.
    terms = [oct_mult(UNITS[a], oct_mult(UNITS[b], v)) for a, b in pairs]
    return [sum(row) for row in zip(*terms)]


def rank(columns):
    return len(columns) - len(nullspace(list(zip(*columns)), len(columns)))


def cyclic_ranks(pairs, columns):
    """Ranks of the spans through powers 0,...,4 on one tensor generator."""
    powers = []
    ranks = []
    for _ in range(5):
        powers.append([x for col in columns for x in col])
        ranks.append(rank(powers))
        columns = [charge_generator(pairs, v) for v in columns]
    return ranks


def check_aligned(f):
    pairs = aligned_pairs(f)
    for i, v in enumerate(UNITS):
        # This form also proves commutation with the SU(3) fixing e_f.
        scale = 3 if i in (0, f) else -1
        assert charge_generator(pairs, v) == [scale*x for x in oct_mult(UNITS[f], v)]

    real = cyclic_ranks(pairs, UNITS[:1])
    imag = cyclic_ranks(pairs, UNITS[1:])
    assert real == [1, 2, 2, 2, 2] and imag == [1, 2, 3, 4, 4]
    # At each real point, two tangent copies. J has six real and three
    # imaginary multiplicity slots. Different slots are independent.
    ranks = [2*(6*r + 3*m) for r, m in zip(real, imag)]
    assert ranks == [18, 36, 42, 48, 48]
    return ranks


def main():
    for f in range(1, 8):
        print(f'e{f}: ranks through K^0,...,K^4: {check_aligned(f)}')
    # Regression: the first CAR solution in compute/ladder_charges.py has
    # the right spectrum but does NOT respect the declared e1 stabilizer.
    first = [(2, 3), (4, 5), (6, 7)]
    assert charge_generator(first, UNITS[0]) == UNITS[1]
    assert charge_generator(aligned_pairs(1), UNITS[0]) == [3*x for x in UNITS[1]]
    # The orthogonal six must carry an SU(3)-invariant K^2 if K commutes
    # with that group. The first solution splits it instead.
    for i in range(2, 8):
        kv = charge_generator(first, UNITS[i])
        assert sum(x*x for x in kv) == (9 if i in (6, 7) else 1)
    print('First CAR pairing splits the color six; use aligned pairs for the SU(3) test.')
    print('The 18 singlets are not charge-stable. Aligned one-leg closure: 48.')


if __name__ == '__main__':
    main()
