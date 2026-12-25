"""Produce a portable viewer with the recorded decisions for every 8-round test."""

import csv
import json
from pathlib import Path
from statistics import mean, stdev

from atlas import BUDGETS, STEPS, TEST, Lookup, collect, episode, hit, planner, policies
from followup import FRESH, boundary_episode

HERE = Path(__file__).resolve().parent
METHODS = (
    "Q replay",
    "Imagined Q",
    "Known MPC",
    "Learned MPC",
    "Joint MPC",
    "Boundary MPC",
)


def read(name):
    with (HERE / name).open(encoding="utf-8", newline="") as stream:
        return list(csv.DictReader(stream))


def summary(rows, method, rounds):
    group = [r for r in rows if r["method"] == method and int(r["episodes"]) == rounds]
    assert len(group) == len(FRESH)
    assert {int(r["seed"]) for r in group} == set(FRESH)
    rates = [float(r["hit_rate"]) for r in group]
    for row, rate in zip(group, rates):
        bits = row["held_out_hits"]
        assert len(bits) == len(TEST) and set(bits) <= set("01")
        assert bits.count("1") == rate * len(TEST)
        assert int(row["real_steps"]) == (
            0 if method == "Known MPC" else rounds * STEPS
        )
    return {
        "catch": 100 * mean(rates),
        "sd": 100 * stdev(rates),
        "wins": sum(r["held_out_hits"].count("1") for r in group),
        "calls": mean(float(r["model_calls_per_move"]) for r in group),
    }


def paths(rows, seed):
    log = collect(seed, 8)
    agents = policies(log, seed)
    agents["Boundary MPC"] = planner(
        Lookup(log[:-1] + [boundary_episode(log[-1][0][0])])
    )
    moves = []
    for name in METHODS:
        trials = [episode(s, agents[name]) for s in TEST]
        bits = "".join(str(hit(path[-1][2])) for path in trials)
        assert bits == rows[seed, name]["held_out_hits"]
        # Each paddle lane fits in one digit. The initial lane comes from TEST.
        moves.append("".join(str(nxt[3]) for path in trials for _, _, nxt in path))
    return moves


def build():
    fixed = read("followup.csv")
    sweep = read("budgets.csv")
    indexed = {(int(r["seed"]), r["method"]): r for r in fixed}
    assert len(fixed) == len(indexed) == len(FRESH) * len(METHODS)
    assert len(sweep) == len(FRESH) * len(BUDGETS) * 5
    assert all(
        r == indexed[int(r["seed"]), r["method"]] for r in sweep if r["episodes"] == "8"
    )
    balls = ["".join(str(x[2][1]) for x in episode(s, lambda _: 0)) for s in TEST]
    data = {
        "summary": [summary(fixed, m, 8) for m in METHODS],
        "curve": {
            str(n): [summary(sweep, m, n) for m in METHODS[:-1]] for n in BUDGETS
        },
        "balls": [str(s[1]) + tail for s, tail in zip(TEST, balls)],
        "starts": [s[3] for s in TEST],
        "runs": {str(seed): paths(indexed, seed) for seed in FRESH},
        "csv": (HERE / "followup.csv").read_text(encoding="utf8"),
    }
    page = (HERE / "page.tpl").read_text(encoding="utf8")
    assert page.count("__DATA__") == 1
    out = HERE.parents[1] / "docs"
    out.mkdir(exist_ok=True)
    (out / "index.html").write_text(
        page.replace("__DATA__", json.dumps(data, separators=(",", ":"))),
        encoding="utf8",
    )
    print(
        f"Verified {len(FRESH) * len(TEST) * len(METHODS):,} six-move traces against the CSV."
    )


if __name__ == "__main__":
    build()
