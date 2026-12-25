# When does imagining help you catch a ball?

**World Model Atlas · Experiment 01 · MiniPong**

[**Open the interactive experiment**](https://worldmodellab.github.io/Atlas/) · [Run in Colab](https://colab.research.google.com/github/WorldModelLab/Atlas/blob/main/experiments/01-minipong/Atlas_01.ipynb) · [See the results](https://worldmodellab.github.io/Atlas/#results)

Two agents saw the same 48 practice moves. The one that imagined new rounds caught **55 more balls in 1,600 attempts** than the one that replayed old rounds. Both updated their scores 240 times.

## File guide

| File | What to use it for |
|---|---|
| [Atlas_01.ipynb](experiments/01-minipong/Atlas_01.ipynb) | Start here. Predict a move, watch six policies play, then remove one learned move to see why a planner misses. |
| [atlas.py](experiments/01-minipong/atlas.py) | Read the game rules, train the agents and run the benchmark. |
| [followup.csv](experiments/01-minipong/followup.csv) | Check the 48-move results for all six policies, including each catch and miss. |
| [budgets.csv](experiments/01-minipong/budgets.csv) | Compare five policies as practice increases from 12 to 3,072 moves. |
| [page.tpl](experiments/01-minipong/page.tpl) | Edit the webpage text, layout, replay controls and graphs. |
| [build.py](experiments/01-minipong/build.py) | Verify 9,600 replays and build the [live viewer](https://worldmodellab.github.io/Atlas/) in [docs/](docs/). |
| [test_atlas.py](experiments/01-minipong/test_atlas.py) | Check the physics, training data and decisions each policy makes. |
| [test_viewer.py](experiments/01-minipong/test_viewer.py) | Check the replays and graph values against the CSV files. |
| [docs/media/](docs/media/) | Find the replay, its looping preview and the graph screenshot below. |

[.gitignore](.gitignore) keeps caches and local environments out of Git. [docs/.nojekyll](docs/.nojekyll) tells GitHub Pages to serve the built site directly.

## Watch the same ball six ways

[![Six MiniPong policies play seed 1000, start 6. Model-based RL moves on turn three and catches the ball. Model-free RL stays in lane 2 and misses.](docs/media/replay.gif)](https://worldmodellab.github.io/Atlas/media/minipong.mp4)

[Watch the 8-second video](https://worldmodellab.github.io/Atlas/media/minipong.mp4) · [Try another round](https://worldmodellab.github.io/Atlas/#replays)

Watch the top two paddles on **move three**. Model-based RL starts moving toward lane 5. Model-free RL stays in lane 2. Select **Replay wins** on the live page to see a round where the outcome reverses.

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

## What changes with more practice?

[![The five learning curves at 192 practice moves. Model-based RL catches 31.5% and model-free RL catches 12.9%.](docs/media/curve.png)](https://worldmodellab.github.io/Atlas/#results)

[Explore the curves](https://worldmodellab.github.io/Atlas/#results) and select **768 moves**. The gap between the two RL agents is widest there. Edge practice appears only in the 48-move test.

In the CSV files, `Q replay` means model-free RL, `Imagined Q` means model-based RL and `Boundary MPC` means edge practice.

## Run it yourself

From the repository root, use Python 3.12 on CPU. No packages are required.

```sh
cd experiments/01-minipong
python atlas.py
python build.py
python -m unittest -v
```
