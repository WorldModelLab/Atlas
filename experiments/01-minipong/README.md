# Experiment 01 · MiniPong

**When does imagining help you catch a ball?**

Use [the interactive viewer](../../docs/index.html) or run [the notebook](Atlas_01.ipynb) on CPU. The four primary methods and two variations are explained in the [project overview](../../README.md).

## Protocol

The agent observes time left, ball lane, ball direction and paddle lane. The ball advances one lane per turn and reverses at 0 and 8. The paddle moves by −1, 0 or +1. Only a lane match after six moves earns a point.

We hold out one of five paddle positions for each of 16 ball phases. That leaves 64 training starts and 16 test starts. Later states can overlap. Each training log samples starts and actions uniformly with replacement. For each of 100 seeds (1000–1099), the smaller budgets use prefixes of the same random log.

| CSV label | Viewer label | How the policy works |
|---|---|---|
| Q replay | Model-free RL | Process real episodes backward, then replay four episodes per logged episode with replacement. |
| Imagined Q | Model-based RL | Replace the extra replay with fresh random actions simulated from the same sampled starts. |
| Known MPC | Known MPC | Search to the deadline with the true transition function. No training data required. |
| Learned MPC | Learned MPC | Learn ball motion by phase and paddle motion by lane and action, then plan. |
| Joint MPC | Joint MPC | Replace the two tables (16 + 27 keys) with one table (16 × 9 × 3 keys). |
| Boundary MPC | Edge practice | Replace the eighth round with a trip toward the nearer wall and back toward the center. On a tie, head toward lane 8. Keep the original starting state. |

The learned tables assume an unknown component stays still. Both Q tables start at zero and use learning rate and discount 1. They make 240 updates each in the eight-round test. All agents break ties in order of staying still, moving down, then moving up. Both Q agents stay still on the first move of every unseen start. The three regular planners and the edge variant cache identical futures within each decision.

## Run the experiment

From this directory with Python 3.12 and the standard library, run the following commands. They regenerate the CSVs and the self-contained page.

```sh
python followup.py
python sweep.py
python build.py
python -m unittest -v
```

Open `docs/index.html` from the repository root. The template is [page.tpl](page.tpl). The builder checks each replay against the recorded catch bits. The viewer only needs the generated HTML, which is also the GitHub Pages entry point for the `main` branch and `/docs` folder.

## Read the data

- [followup.csv](followup.csv) has six policies × 100 seeds at eight rounds. The first four are the primary comparison.
- [budgets.csv](budgets.csv) has five policies × five budgets × 100 seeds. Edge practice was only tested at 48 moves. Known MPC repeats as a ceiling and uses zero training steps.
- [results.csv](results.csv) and [diagnostics.csv](diagnostics.csv) preserve the original 20-seed pilot. Run `python atlas.py` to regenerate them. The pilot is separate from the main charts.

Each row ends in 16 hit bits in test-start order. Read them as text to keep leading zeros. The replay UI numbers starts from 1. Each seed is one paired comparison. The 1,600 attempts reuse the same 16 starts.

Imagined practice gained 3.44 percentage points over replay (approximate 95% interval +2.42 to +4.46). Across seeds it won 43 times, tied 54 times and lost 3 times. Edge practice gained 4.19 points over learned MPC (+2.26 to +6.11). Intervals use the paired mean plus or minus 1.96 standard errors across training seeds. They describe variation on this fixed test set.

The graphs measure real data use and predicted transitions per move. They do not measure latency or memory. The two RL agents still need a table lookup at test time. The eight papers in the reading guide have no benchmark scores here.
