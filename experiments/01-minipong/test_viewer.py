"""Check the exported data independently of the animation."""

import csv
import json
import re
import unittest

from atlas import TEST, episode, hit
from build import HERE, METHODS


class ViewerTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.page = (HERE.parents[1] / "docs" / "index.html").read_text(encoding="utf8")
        cls.data = json.JSONDecoder().raw_decode(cls.page.split("const DATA=", 1)[1])[0]

    def test_page_structure(self):
        ids = re.findall(r'\bid="([a-zA-Z0-9-]+)"', self.page)
        self.assertEqual(len(ids), len(set(ids)))
        self.assertFalse(
            set(re.findall(r"\$\('([A-Za-z0-9-]+)'\)", self.page)) - set(ids)
        )
        self.assertIn("When does imagining", self.page)
        self.assertNotIn("__DATA__", self.page)
        self.assertNotIn("localhost", self.page)

    def test_replays(self):
        self.assertEqual(len(self.data["runs"]), 100)
        self.assertEqual(self.data["csv"], (HERE / "followup.csv").read_text())
        for row in csv.DictReader(self.data["csv"].splitlines()):
            track = self.data["runs"][row["seed"]][METHODS.index(row["method"])]
            self.assertEqual(len(track), 96)
            for j, expected in enumerate(row["held_out_hits"]):
                paddle = str(TEST[j][3]) + track[6 * j : 6 * j + 6]
                ball = self.data["balls"][j]
                self.assertEqual(str(int(paddle[-1] == ball[-1])), expected)
                self.assertTrue(
                    all(abs(int(a) - int(b)) <= 1 for a, b in zip(paddle, paddle[1:]))
                )
        for j, s in enumerate(TEST):
            self.assertEqual(
                self.data["balls"][j],
                str(s[1]) + "".join(str(n[1]) for _, _, n in episode(s, lambda _: 0)),
            )
        self.assertEqual(sum(hit(episode(s, lambda _: 0)[-1][2]) for s in TEST), 1)

    def test_examples_and_graphs(self):
        samples = re.search(r"const examples=(\[.+\]);", self.page)
        for (seed, start), (win, loss) in zip(
            json.loads(samples[1]), [(1, 0), (0, 1), (5, 3)]
        ):
            moves = self.data["runs"][str(seed)]
            target = self.data["balls"][start - 1][-1]
            self.assertEqual(moves[win][6 * start - 1], target)
            self.assertNotEqual(moves[loss][6 * start - 1], target)
        self.assertEqual(self.data["curve"]["8"], self.data["summary"][:5])
        self.assertEqual(
            [x["wins"] for x in self.data["summary"]], [127, 182, 1600, 1245, 203, 1312]
        )
        with (HERE / "budgets.csv").open() as f:
            rows = list(csv.DictReader(f))
        for n, group in self.data["curve"].items():
            for name, point in zip(METHODS, group):
                tests = [r for r in rows if r["method"] == name and r["episodes"] == n]
                self.assertEqual(len(tests), 100)
                self.assertAlmostEqual(
                    point["catch"], sum(float(t["hit_rate"]) for t in tests)
                )
