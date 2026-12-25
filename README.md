# When does imagining help you catch a ball?

**World Model Atlas · Experiment 01 · MiniPong**

With 48 moves of practice, the agent that imagined new rounds caught **55 more balls in 1,600 attempts** than the agent that replayed old rounds. Both updated their scores 240 times.

[**Explore the interactive experiment**](https://worldmodellab.github.io/Atlas/) · [Notebook](experiments/01-minipong/Atlas_01.ipynb) · [Experiment code](experiments/01-minipong/atlas.py)

## Four ways to play

Reinforcement learning (RL) uses rewards to learn which moves work. Model predictive control (MPC) plans ahead, takes one move, then plans again.

| Policy | How it plays |
|---|---|
| Model-free RL | Replays recorded rounds to learn a score for each move. During play, it picks the highest score. |
| Model-based RL | Learns how the ball and paddle move, then practices new rounds in that model. During play, it uses the same kind of score table. |
| Known MPC | Gets the exact rules and searches for a sequence of moves that ends in a catch. |
| Learned MPC | Runs the same search using rules it learned from practice. It assumes unfamiliar moves leave the paddle still. |

## The benchmark

The ball bounces between lanes 0 and 8. The paddle can move up one lane, down one lane or stay still. **A catch counts only if the lanes match on move six.**

- **Practice.** The three learners share eight random rounds of six moves. Known MPC needs no training. After 48 observed moves, each RL agent gets 192 extra updates from replay or imagination.
- **Test.** We repeat training with 100 random seeds. Each time, every policy plays the same 16 starting positions held out of training. A stationary paddle catches one of the 16.
- **Score.** We rank by catch rate. We also count how many future steps each policy predicts per move during play. Planning costs extra computation.

## Two changes to learned MPC

**Joint MPC** stores ball and paddle motion together. The usual planner stores them separately, so it can reuse a paddle move even when the ball is in a different lane.

**Edge practice** changes only the eighth practice round. From the same starting position, the paddle visits the nearer wall and turns back. It still gets 48 moves.

## Watch the same ball six ways

[Open the live replays](https://worldmodellab.github.io/Atlas/#replays) and select **Imagined practice wins** to start all six replays. Watch move three. The model-based agent starts moving toward lane 5, while the replay agent stays in lane 2. Try **Replay wins** to see the opposite outcome, or **Edge test** to compare the two practice routines.

## Results after 48 practice moves

| Policy | Catches out of 1,600 | Catch rate | Predictions per move |
|---|---:|---:|---:|
| Model-free RL | 127 | 7.9% | 0 |
| Model-based RL | 182 | 11.4% | 0 |
| Known MPC | 1,600 | 100% | 42.4 |
| Learned MPC | 1,245 | 77.8% | 37.5 |
| Joint MPC | 203 | 12.7% | 18.3 |
| Edge practice | 1,312 | 82.0% | 38.7 |

Changing one practice round gave learned MPC **67 extra catches**. Separating ball and paddle motion mattered even more. That assumption fits MiniPong because the paddle never changes the ball’s path.

[Compare the graphs](https://worldmodellab.github.io/Atlas/#results) to see catch rates, planning costs and how performance changes across five practice budgets. In the data, **Q replay** is model-free RL, **Imagined Q** is model-based RL and **Boundary MPC** is edge practice. We tested edge practice only at 48 moves.

[48-move results](experiments/01-minipong/followup.csv) · [Five practice budgets](experiments/01-minipong/budgets.csv)

## Run it yourself

From the repository root, use Python 3.12 on CPU. No packages are required.

```sh
cd experiments/01-minipong
python atlas.py
python build.py
python -m unittest -v
```

`atlas.py` regenerates both CSVs. `build.py` checks all 9,600 replays against the results and rebuilds the interactive viewer in `docs/`.
