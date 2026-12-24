import unittest

from atlas import (
    TEST,
    TRAIN,
    Lookup,
    collect,
    diagnose,
    episode,
    hit,
    learn,
    planner,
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
        self.assertEqual(list(diagnose(collect(1, 8), 1))[-1]["hit_rate"], 1)


if __name__ == "__main__":
    unittest.main()
