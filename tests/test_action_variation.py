import sys
import unittest
from pathlib import Path


COMPUTE = Path(__file__).resolve().parents[1] / "compute"
if str(COMPUTE) not in sys.path:
    sys.path.insert(0, str(COMPUTE))

from action_derivation import (  # noqa: E402
    audit_berry_action_candidate,
    full_action_equator_variation,
)


class BerryActionVariationTests(unittest.TestCase):
    def test_equator_has_slice_phase_but_is_not_full_action_stationary(self):
        result = audit_berry_action_candidate()
        self.assertTrue(result.kinetic_term_selects_geodesic)
        self.assertTrue(result.slice_phase_is_pi)
        self.assertFalse(result.full_action_stationary)
        self.assertAlmostEqual(result.full_action_variation, -3.141592653589793 / 2, places=6)

    def test_area_term_causes_variation(self):
        self.assertAlmostEqual(full_action_equator_variation(0.0), 0.0, places=7)
        self.assertAlmostEqual(full_action_equator_variation(3.141592653589793), -3.141592653589793 / 2, places=6)


if __name__ == "__main__":
    unittest.main()
