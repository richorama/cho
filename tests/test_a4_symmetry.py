import sys
import unittest
from pathlib import Path


COMPUTE = Path(__file__).resolve().parents[1] / "compute"
if str(COMPUTE) not in sys.path:
    sys.path.insert(0, str(COMPUTE))

from epsilon_a4_two_level import a4_invariant_quartic_audit  # noqa: E402


class A4SymmetryTests(unittest.TestCase):
    def test_a4_invariant_potential_can_be_anisotropic(self):
        values = a4_invariant_quartic_audit()
        self.assertAlmostEqual(values["axis"], 1.0)
        self.assertAlmostEqual(values["diagonal"], 1.0 / 3.0)
        self.assertLess(values["invariance_residual"], 1e-10)
        self.assertTrue(values["nonconstant"])


if __name__ == "__main__":
    unittest.main()
