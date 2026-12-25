import unittest

from atlas import SEEDS, TEST, TRAIN, collect
from followup import FRESH, boundary_episode, run_pair


class FollowupTests(unittest.TestCase):
    def test_data_budget(self):
        self.assertTrue(set(SEEDS).isdisjoint(FRESH))
        for seed in FRESH:
            log = collect(seed, 8)
            probe = boundary_episode(log[-1][0][0])
            self.assertEqual(probe[0][0], log[-1][0][0])
            self.assertEqual(len(probe), len(log[-1]))
            self.assertEqual(
                [s[:3] for s, _, _ in probe], [s[:3] for s, _, _ in log[-1]]
            )

    def test_edge_rule(self):
        for start in TRAIN:
            path = boundary_episode(start)
            edge = 8 if start[3] >= 4 else 0
            self.assertEqual(path[abs(start[3] - edge) - 1][-1][3], edge)
            self.assertTrue(any(a != path[0][1] for _, a, _ in path))

    def test_demo(self):
        rows = {r["method"]: r for r in run_pair(1000)}
        self.assertEqual(rows["Q replay"]["q_updates"], rows["Imagined Q"]["q_updates"])
        self.assertEqual(len(rows["Q replay"]["held_out_hits"]), len(TEST))
        for a, b, index in [
            ("Q replay", "Imagined Q", 5),
            ("Learned MPC", "Boundary MPC", 2),
        ]:
            self.assertEqual(rows[a]["held_out_hits"][index], "0")
            self.assertEqual(rows[b]["held_out_hits"][index], "1")
