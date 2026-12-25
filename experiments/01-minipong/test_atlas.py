import unittest

from atlas import (
    SEEDS,
    TEST,
    TRAIN,
    Lookup,
    boundary_episode,
    collect,
    episode,
    evaluate,
    hit,
    learn,
    planner,
    policies,
    real,
)


class Checks(unittest.TestCase):
    def test_split(self):
        self.assertFalse(set(TRAIN) & set(TEST))
        self.assertEqual(len(set(TRAIN + TEST)), 80)
        self.assertEqual(collect(5, 8), collect(5, 32)[:8])
        self.assertTrue(all(path[0][0] in TRAIN for path in collect(5, 100)))

    def test_physics(self):
        self.assertEqual(real((4, 7, 1, 0), -1), (3, 8, -1, 0))
        self.assertEqual(real((3, 1, -1, 8), 1), (2, 0, 1, 8))
        self.assertEqual(hit((1, 2, 1, 2)), 0)
        self.assertEqual(hit((0, 2, 1, 2)), 1)

    def test_oracle(self):
        act = planner(real)
        for s in TRAIN + TEST:
            self.assertEqual(hit(episode(s, act)[-1][2]), 1)

    def test_logging(self):
        log = collect(3, 8)
        for split in (False, True):
            m = Lookup(log, split)
            for path in log:
                for s, a, nxt in path:
                    self.assertEqual(m(s, a), nxt)
        self.assertEqual(Lookup([])((5, 1, 1, 2), 1), (4, 1, 1, 2))

    def test_call_accounting(self):
        calls = []

        def step(s, a):
            calls.append(1)
            return real(s, a)

        act = planner(step)
        episode(TEST[2], act)
        self.assertEqual(len(calls), act.calls)

    def test_q(self):
        log = collect(0, 8)
        self.assertTrue(all(learn(log, 0)(s) == 0 for s in TEST))
        self.assertEqual(
            learn([[((1, 1, 1, 1), 1, (0, 2, 1, 2))]], 0, extra=0)((1, 1, 1, 1)), 1
        )

    def test_repair(self):
        s = TEST[2]
        model = Lookup(collect(0, 8))
        self.assertNotIn((7, 1), model.catch)
        self.assertEqual(hit(episode(s, planner(model))[-1][-1]), 0)
        model.catch[7, 1] = 8
        self.assertEqual(hit(episode(s, planner(model))[-1][-1]), 1)

    def test_data_budget(self):
        self.assertNotIn("Boundary MPC", policies(collect(1000, 2), 1000))
        for seed in SEEDS:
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
        rows = {r["method"]: r for r in evaluate(collect(1000, 8), 1000)}
        self.assertEqual(rows["Q replay"]["q_updates"], rows["Imagined Q"]["q_updates"])
        self.assertEqual(len(rows["Q replay"]["held_out_hits"]), len(TEST))
        for a, b, index in [
            ("Q replay", "Imagined Q", 5),
            ("Learned MPC", "Boundary MPC", 2),
        ]:
            self.assertEqual(rows[a]["held_out_hits"][index], "0")
            self.assertEqual(rows[b]["held_out_hits"][index], "1")


if __name__ == "__main__":
    unittest.main()
