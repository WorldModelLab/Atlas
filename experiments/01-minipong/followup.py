"""Fresh training logs, same 16 test starts. Keep 48 simulator steps per log."""

import csv
from statistics import mean, stdev

from atlas import TEST, Lookup, collect, episode, evaluate, hit, planner

FRESH = range(1000, 1100)


def boundary_episode(start):
    """Visit the nearest wall, breaking the center tie toward lane 8, then return."""
    direction = 1 if start[3] >= 4 else -1
    distance = min(start[3], 8 - start[3])
    return episode(
        start, lambda s: direction if start[0] - s[0] < distance else -direction
    )


def run_pair(seed):
    random_log = collect(seed, 8)
    directed_log = random_log[:-1] + [boundary_episode(random_log[-1][0][0])]
    rows = list(evaluate(random_log, seed))
    # Only the final training path changes. No intervention at evaluation time.
    policy = planner(Lookup(directed_log))
    bits = "".join(str(hit(episode(s, policy)[-1][2])) for s in TEST)
    rows.append(
        {
            "seed": seed,
            "episodes": 8,
            "real_steps": 48,
            "method": "Boundary MPC",
            "hit_rate": bits.count("1") / len(TEST),
            "q_updates": 0,
            "imagined_train_steps": 0,
            "model_calls_per_move": policy.calls / sum(s[0] for s in TEST),
            "held_out_hits": bits,
        }
    )
    return rows


def contrast(records, treatment, reference):
    """Normal approximation for the paired mean across independent training logs."""
    a = {r["seed"]: r["hit_rate"] for r in records if r["method"] == treatment}
    b = {r["seed"]: r["hit_rate"] for r in records if r["method"] == reference}
    assert a.keys() == b.keys()
    delta = [(a[i] - b[i]) * 100 for i in a]
    gap = mean(delta)
    half = 1.96 * stdev(delta) / len(delta) ** 0.5
    print(
        f"{treatment} vs {reference}   {gap:+.2f} pp   approx. 95% CI [{gap - half:.2f}, {gap + half:.2f}]"
        f"   wins/ties/losses {sum(d > 0 for d in delta)}/{delta.count(0)}/{sum(d < 0 for d in delta)}"
    )


if __name__ == "__main__":
    records = [r for seed in FRESH for r in run_pair(seed)]
    with open("followup.csv", "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(records[0]))
        writer.writeheader()
        writer.writerows(records)
    for method in dict.fromkeys(r["method"] for r in records):
        group = [r for r in records if r["method"] == method]
        print(
            f"{method:15} {mean(r['hit_rate'] for r in group):7.3%}   {mean(r['model_calls_per_move'] for r in group):.2f} calls/move"
        )
    contrast(records, "Imagined Q", "Q replay")
    contrast(records, "Learned MPC", "Joint MPC")
    contrast(records, "Boundary MPC", "Learned MPC")
