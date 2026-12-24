# Experiment 01 · MiniPong

**Question.** How much does the way a model stores transitions affect a planner with a small amount of experience?

**Primary comparison.** Hold the random training log, reward, search algorithm and starting states fixed. Change how the learned dynamics represent a transition. This is an exploratory pilot.

## Task

The state contains ticks remaining, ball lane, direction and paddle lane. The ball moves one lane per tick and bounces at 0 and 8. The paddle moves by −1, 0 or +1 within those bounds. A catch earns one point when the two lanes coincide after exactly six ticks. Earlier contact has no effect.

We reserve one of five initial paddle positions per ball phase. That gives 64 training starts and 16 fixed test starts, all solvable. Later states can overlap. For each seed from 0 to 19, we collect 512 episodes with uniformly random training starts and actions. Smaller budgets take prefixes of that same log.

## What the agents know

* **Q replay** processes each real episode backward and replays four additional episodes per logged episode with replacement. The learning rate and discount are both 1.
* **Imagined Q** replaces the extra replay with random rollouts from the split model. It samples the same logged starts for these updates. Both Q tables start at zero and choose to stay still on every unseen initial state.
* **Learned MPC** stores ball motion by phase and paddle motion by lane and action. It has 16 + 27 possible keys. It searches to the deadline, executes one action and replans. Identical states share a cached value within each decision.
* **Joint MPC** uses the same search with one lookup table indexed by phase, paddle lane and action. It has 16 × 9 × 3 possible keys.
* **Known MPC** uses the true simulator as an upper bound.

All methods know the clock and reward. Unknown transitions keep the missing component unchanged. The joint model keeps both components unchanged for a missing key. Ties favor staying, then moving toward lane 0. These choices affect performance.

## Audit the result

[results.csv](results.csv) contains 500 rows covering 20 seeds, five budgets and five methods. Each row averages 16 starts. Read `held_out_hits` as a 16-character string in the order returned by `starts()`. The viewer reports sample standard deviation across the 20 training logs. The fixed starts repeat, so those outcomes are paired.

[diagnostics.csv](diagnostics.csv) contains 100 rows at eight episodes. We replace the learned ball rule, paddle rule or both with ground truth. Next-state accuracy weights all 432 possible keys equally. Catch rate uses the 16 reserved starts. The repairs use privileged information and are excluded from benchmark scores.

The replay uses seed 0 and the third held-out start, `TEST[2]`. It corrects one paddle entry. The diagnostic table replaces an entire rule. [The tests](test_atlas.py) check the split, dynamics, oracle, logged transitions, planning cost, Q updates and replay intervention.

## Run or extend

Open [the notebook](Atlas_01.ipynb) for a guided walkthrough. To run the scripts, follow the [root instructions](../../README.md#reproduce-the-experiment). [atlas.py](atlas.py) writes both CSVs. [build.py](build.py) embeds the results and recorded traces in [the template](page.tpl) to produce the standalone viewer.

**Next question.** At a fixed 48-step budget, does choosing one episode to explore boundary moves improve catch rate on fresh seeds? Decide how to choose that episode before collecting the new logs.
