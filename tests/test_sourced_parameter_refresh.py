import math
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "compute"))
from sourced_parameter_refresh import (  # noqa: E402
    M_B_2GEV,
    R_SB_2GEV,
    mb_at_2gev,
    infer_e,
)
from mass_ratio_rg_audit import (  # noqa: E402
    M_B_2GEV as AUDIT_MB_2GEV,
    R_SB_2GEV as AUDIT_R_SB_2GEV,
)


class SourcedParameterRefreshTests(unittest.TestCase):
    def test_mass_running_uses_common_scale(self):
        mb2 = mb_at_2gev()
        self.assertGreater(mb2, 4.186)
        ratio = 0.0929 / mb2
        self.assertLess(ratio, 0.0929 / 4.186)
        self.assertAlmostEqual(M_B_2GEV, AUDIT_MB_2GEV)
        self.assertAlmostEqual(R_SB_2GEV, AUDIT_R_SB_2GEV)

    def test_inverse_transform_round_trip(self):
        e = 0.087
        for power, count in ((1, math.sqrt(7)), (2, 3), (2, 4), (2, 8)):
            recovered, _ = infer_e(count * e**power, power, count)
            self.assertAlmostEqual(recovered, e)


if __name__ == "__main__":
    unittest.main()
