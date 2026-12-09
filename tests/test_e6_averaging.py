import sys
import unittest
from pathlib import Path

import numpy as np


COMPUTE = Path(__file__).resolve().parents[1] / "compute"
if str(COMPUTE) not in sys.path:
    sys.path.insert(0, str(COMPUTE))

from epsilon_measure_schur import cubic_norm_dilation, e6_averaging_obstruction
from epsilon_state_count import vec_to_jordan


class E6AveragingTests(unittest.TestCase):
    def test_dilation_preserves_cubic_on_dense_elements(self):
        samples = [np.arange(1.0, 28.0), np.linspace(-2.0, 3.0, 27)]
        for scale in (0.5, 1.5, 2.0):
            dilation = cubic_norm_dilation(scale)
            for sample in samples:
                with self.subTest(scale=scale, sample=sample[0]):
                    before = vec_to_jordan(sample).determinant()
                    after = vec_to_jordan(dilation @ sample).determinant()
                    self.assertAlmostEqual(after / before, 1.0, places=12)
            np.testing.assert_allclose(
                cubic_norm_dilation(1.0 / scale) @ dilation, np.eye(27), atol=1e-14,
            )

    def test_orthogonal_projector_and_density_obstructions(self):
        gap = e6_averaging_obstruction()
        self.assertLess(gap["cubic_relative_drift"], 1e-12)
        self.assertGreater(gap["trace_norm_ratio_on_e1"], 1.0)
        self.assertLess(gap["conjugated_projector_idempotency"], 1e-12)
        self.assertGreater(gap["conjugated_projector_asymmetry"], 1.0)
        self.assertGreater(gap["normalized_congruence_flat_drift"], 1e-3)


if __name__ == "__main__":
    unittest.main()
