import unittest

import numpy as np

from experiments.chain_theory import (
    bottleneck_loop,
    closed_transfer,
    link_amplitude,
    path_amplitude,
    walk_response,
)


class ChainNetworkTests(unittest.TestCase):
    def test_pairs_have_normalized_equal_schmidt_coefficients(self):
        for source, target in ((2, 2), (3, 2), (2, 3), (4, 3)):
            with self.subTest(source=source, target=target):
                pair = link_amplitude(source, target)
                np.testing.assert_allclose(np.linalg.norm(pair), 1)
                np.testing.assert_allclose(
                    np.linalg.svd(pair, compute_uv=False),
                    np.ones(min(source, target)) / np.sqrt(min(source, target)),
                )

    def test_three_link_path_matches_explicit_bell_contractions(self):
        first = link_amplitude(3, 2)
        middle = link_amplitude(
            2, 3, target_frame=np.diag([1, 1j, -1])
        )
        last = link_amplitude(3, 4)
        expected = np.einsum(
            "ai,bj,ck,aj,bk->ci",
            first,
            middle,
            last,
            np.eye(2) / np.sqrt(2),
            np.eye(3) / np.sqrt(3),
        )
        np.testing.assert_allclose(
            path_amplitude([first, middle, last]), expected
        )

    def test_frame_changes_cancel_at_a_join(self):
        qubit = np.array([[1, 1j], [1j, 1]]) / np.sqrt(2)
        qutrit = np.array([[0, 1, 0], [0, 0, 1j], [1, 0, 0]])
        original = closed_transfer([link_amplitude(3, 2), link_amplitude(2, 3)])
        reframed = closed_transfer(
            [
                link_amplitude(3, 2, source_frame=qutrit, target_frame=qubit),
                link_amplitude(2, 3, source_frame=qubit, target_frame=qutrit),
            ]
        )
        np.testing.assert_allclose(
            reframed, qutrit @ original @ qutrit.conj().T, atol=1e-12
        )

    def test_reversing_path_conjugates_its_endpoint_amplitude(self):
        edges = [
            link_amplitude(3, 2),
            link_amplitude(2, 4, target_frame=np.diag([1j, 1, -1, -1j])),
        ]
        np.testing.assert_allclose(
            path_amplitude([edge.conj().T for edge in reversed(edges)]),
            path_amplitude(edges).conj().T,
        )

    def test_loop_cut_preserves_closed_contraction(self):
        edges = [link_amplitude(3, 2), link_amplitude(2, 3)]
        np.testing.assert_allclose(
            np.trace(closed_transfer(edges)),
            np.trace(closed_transfer(list(reversed(edges)))),
        )

    def test_bottleneck_loop_has_geometric_modes_at_every_circuit(self):
        for theta in (0, np.pi / 3, np.pi / 2, np.pi):
            transport = np.sqrt(24) * bottleneck_loop(theta)
            for circuits in (1, 2, 5):
                with self.subTest(theta=theta, circuits=circuits):
                    np.testing.assert_allclose(
                        np.trace(np.linalg.matrix_power(transport, circuits)),
                        1 + np.cos(theta) ** circuits,
                        atol=1e-12,
                    )

    def test_response_matches_finite_walk_sum_with_tail_bound(self):
        transfer = bottleneck_loop(np.pi / 3)
        z = 0.7
        term = np.eye(3, dtype=complex)
        total = term.copy()
        terms = 15
        for _ in range(1, terms):
            term = z * transfer @ term
            total += term
        q = abs(z) * np.linalg.norm(transfer, 2)
        error = np.linalg.norm(walk_response(transfer, z) - total, 2)
        self.assertLessEqual(error, q**terms / (1 - q) + 1e-14)

    def test_response_retains_the_two_loop_modes(self):
        theta, z = np.pi / 3, 0.7
        a = np.sqrt(24)
        expected = 1 + 1 / (1 - z / a) + 1 / (1 - z * np.cos(theta) / a)
        np.testing.assert_allclose(
            np.trace(walk_response(bottleneck_loop(theta), z)), expected
        )

    def test_invalid_network_inputs_are_rejected(self):
        for source, target in ((1, 2), (2, 0), (2.5, 3), (True, 2)):
            with self.assertRaises(ValueError):
                link_amplitude(source, target)
        with self.assertRaises(ValueError):
            link_amplitude(2, 3, source_frame=np.ones((2, 2)))
        for edges in ([], [np.eye(1)], [np.eye(2), np.eye(3)], [np.eye(2) * np.nan]):
            with self.assertRaises(ValueError):
                path_amplitude(edges)
        with self.assertRaises(ValueError):
            closed_transfer([link_amplitude(3, 2)])
        for transfer, z in ((np.ones((2, 3)), 1), (np.eye(2), np.nan)):
            with self.assertRaises(ValueError):
                walk_response(transfer, z)
        with self.assertRaises(np.linalg.LinAlgError):
            walk_response(np.eye(2), 1)
        with self.assertRaises(ValueError):
            bottleneck_loop(np.nan)


if __name__ == "__main__":
    unittest.main()
