"""Atlas 01. A single interception in nine lanes. Python standard library only."""

import csv
import random
from functools import lru_cache
from statistics import mean, stdev

STEPS = 6
ACTIONS = (0, -1, 1)  # Ties prefer staying, then moving toward lane zero.
BUDGETS = (2, 8, 32, 128, 512)
SEEDS = range(20)
EXTRA = 4


# States hold ticks left, target lane, direction, catcher lane.
def starts():
    train, test = [], []
    # One held-out catcher position for each of the 16 phases of the target.
    phases = [(y, 1) for y in range(8)] + [(y, -1) for y in range(8, 0, -1)]
    for phase, (y, v) in enumerate(phases):
        for p in range(2, 7):
            split = test if p == 2 + phase % 5 else train
            split.append((STEPS, y, v, p))
    return train, test


TRAIN, TEST = starts()


def real(s, a):
    t, y, v, p = s
    y += v
    if y in (0, 8):
        v = -v
    return t - 1, y, v, max(0, min(8, p + a))


def hit(s):
    t, y, _, p = s
    return int(t == 0 and y == p)


def episode(start, policy, step=real):
    path = []
    s = start
    while s[0]:
        a = policy(s)
        nxt = step(s, a)
        path.append((s, a, nxt))
        s = nxt
    return path


def collect(seed, n):
    rng = random.Random(seed)
    return [episode(rng.choice(TRAIN), lambda s: rng.choice(ACTIONS)) for _ in range(n)]


class Lookup:
    """Both variants learn deterministic transitions. Unknown components hold still."""

    def __init__(self, log, split=True):
        self.split = split
        self.ball, self.catch, self.joint = {}, {}, {}
        for path in log:
            for (t, y, v, p), a, (_, Y, V, P) in path:
                if split:
                    self.ball[y, v] = Y, V
                    self.catch[p, a] = P
                else:
                    self.joint[y, v, p, a] = Y, V, P

    def __call__(self, s, a):
        t, y, v, p = s
        if self.split:
            Y, V = self.ball.get((y, v), (y, v))
            P = self.catch.get((p, a), p)
        else:
            Y, V, P = self.joint.get((y, v, p, a), (y, v, p))
        return t - 1, Y, V, P


def learn(log, seed, model=None, extra=EXTRA):
    """Tabular Q-learning, alpha = gamma = 1. Replay each trajectory backwards."""
    q = {}

    def update(path):
        for s, a, nxt in reversed(path):
            q.setdefault(s, [0, 0, 0])[ACTIONS.index(a)] = (
                hit(nxt) if not nxt[0] else max(q.get(nxt, (0, 0, 0)))
            )

    for path in log:
        update(path)
    rng = random.Random(seed + 10000)
    actions = random.Random(seed + 20000)
    for _ in range(extra * len(log)):
        path = rng.choice(log)
        if model is not None:
            path = episode(path[0][0], lambda s: actions.choice(ACTIONS), model)
        update(path)

    def policy(s):
        scores = q.get(s, (0, 0, 0))
        return ACTIONS[scores.index(max(scores))]

    return policy


def planner(step):
    """Re-solve to the deadline at each tick. Cache only within one decision."""

    def act(s):
        @lru_cache(None)
        def value(state):
            if state[0] == 0:
                return hit(state)
            return max(value(step(state, a)) for a in ACTIONS)

        scores = [value(step(s, a)) for a in ACTIONS]
        # Each cache request evaluates one transition before the lookup.
        info = value.cache_info()
        act.calls += info.hits + info.misses
        return ACTIONS[scores.index(max(scores))]

    act.calls = 0
    return act


def diagnose(log, seed):
    """Separately repair each part of the split model for diagnosis only."""
    probe = [
        ((1, y, v, p), a) for _, y, v, _ in TEST for p in range(9) for a in ACTIONS
    ]
    for variant in ("joint", "split", "true ball", "true paddle", "both true"):
        m = Lookup(log, split=variant != "joint")
        for s, a in probe:
            _, y, v, p = s
            _, Y, V, P = real(s, a)
            if variant in ("true ball", "both true"):
                m.ball[y, v] = Y, V
            if variant in ("true paddle", "both true"):
                m.catch[p, a] = P
        act = planner(m)
        yield {
            "seed": seed,
            "episodes": len(log),
            "variant": variant,
            "exact_next": mean(m(s, a) == real(s, a) for s, a in probe),
            "hit_rate": mean(hit(episode(s, act)[-1][2]) for s in TEST),
        }


def policies(log, seed):
    model = Lookup(log)
    return {
        "Q replay": learn(log, seed),
        "Imagined Q": learn(log, seed, model),
        "Learned MPC": planner(model),
        "Known MPC": planner(real),
        "Joint MPC": planner(Lookup(log, split=False)),
    }


def evaluate(log, seed):
    for method, policy in policies(log, seed).items():
        trials = [episode(s, policy) for s in TEST]
        wins = "".join(str(hit(path[-1][-1])) for path in trials)
        yield {
            "seed": seed,
            "episodes": len(log),
            "real_steps": 0 if method == "Known MPC" else len(log) * STEPS,
            "method": method,
            "hit_rate": wins.count("1") / len(TEST),
            "q_updates": (EXTRA + 1) * len(log) * STEPS if "Q" in method else 0,
            "imagined_train_steps": EXTRA * len(log) * STEPS
            if method == "Imagined Q"
            else 0,
            "model_calls_per_move": getattr(policy, "calls", 0) / (len(TEST) * STEPS),
            "held_out_hits": wins,
        }


def benchmark():
    rows = []
    for seed in SEEDS:
        log = collect(seed, max(BUDGETS))
        for n in BUDGETS:
            rows.extend(evaluate(log[:n], seed))
    return rows


if __name__ == "__main__":
    rows = benchmark()
    with open("results.csv", "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    repairs = [row for seed in SEEDS for row in diagnose(collect(seed, 8), seed)]
    with open("diagnostics.csv", "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(repairs[0]))
        writer.writeheader()
        writer.writerows(repairs)
    for n in BUDGETS:
        for method in dict.fromkeys(r["method"] for r in rows):
            selected = [r for r in rows if r["episodes"] == n and r["method"] == method]
            rates = [r["hit_rate"] for r in selected]
            calls = mean(r["model_calls_per_move"] for r in selected)
            print(
                f"{n:3} {method:14} {mean(rates):6.1%}   SD {stdev(rates):5.1%}   calls/move {calls:.1f}"
            )
