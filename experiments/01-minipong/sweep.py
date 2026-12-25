"""Measure the same agents across nested training budgets on the 100 follow-up seeds."""

import csv
from statistics import mean

from atlas import BUDGETS, collect, evaluate
from followup import FRESH


def sweep():
    for seed in FRESH:
        log = collect(seed, max(BUDGETS))
        for n in BUDGETS:
            yield from evaluate(log[:n], seed)


if __name__ == "__main__":
    rows = list(sweep())
    with open("budgets.csv", "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    for m in dict.fromkeys(r["method"] for r in rows):
        print(
            m,
            [
                round(
                    100
                    * mean(
                        r["hit_rate"]
                        for r in rows
                        if r["method"] == m and r["episodes"] == n
                    ),
                    3,
                )
                for n in BUDGETS
            ],
        )
