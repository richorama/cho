from math import exp
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "compute"))
from inverse_parameter_audit import ROWS, Row, fit
from summary_table import predictions


class InverseParameterAuditTests(unittest.TestCase):
    def test_synthetic_shared_parameter_recovers_input(self):
        eps = 0.093
        rows = tuple(Row(r.name, r.power, r.count, r.count * eps ** r.power,
                         r.sigma, r.sector) for r in ROWS)
        estimates, chi2, _ = fit(rows)
        self.assertAlmostEqual(exp(estimates["shared"][0]), eps)
        self.assertAlmostEqual(chi2, 0)

    def test_sector_shift_is_detected_without_splitting_each_row(self):
        eps = 0.093
        rows = tuple(Row(r.name, r.power, r.count,
                         r.count * (eps * (1.1 if r.sector == "CKM" else 1))
                         ** r.power, r.sigma, r.sector) for r in ROWS)
        _, shared_chi2, _ = fit(rows, 0.01)
        _, sector_chi2, _ = fit(rows, 0.01, "sector")
        self.assertGreater(shared_chi2, sector_chi2)
        self.assertAlmostEqual(sector_chi2, 0)

    def test_invalid_floor_rejected(self):
        with self.assertRaises(ValueError):
            fit(ROWS, -0.01)

    def test_mass_ratios_reconstruct_snapshot_inputs(self):
        observed = {name: value for name, _, _, value, _, _ in predictions()}
        for relation, numerator, denominator in (
            ("m_c/m_t", "m_c", "m_t"),
            ("m_s/m_b", "m_s", "m_b"),
            ("m_mu/m_tau", "m_μ", "m_τ"),
        ):
            with self.subTest(relation=relation):
                row = next(r for r in ROWS if r.name == relation)
                self.assertAlmostEqual(
                    row.value, observed[numerator] / observed[denominator]
                )


if __name__ == "__main__":
    unittest.main()
