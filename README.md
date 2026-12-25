# When does imagining help you catch a ball?

**World Model Atlas · Experiment 01 · MiniPong**

[Interactive preview (owner access)](https://world-model-atlas-minipong.thrivingpuffin256.chatgpt.site) · [Download the standalone page](docs/index.html) · [Notebook](experiments/01-minipong/Atlas_01.ipynb) · [Protocol and code](experiments/01-minipong/)

## Four ways to play

| Method | How it chooses a move |
|---|---|
| Model-free RL | Replay recorded rounds to learn which moves earn a reward. Look up the highest score. |
| Model-based RL | Learn how the ball and paddle move, practice new rounds in that model, then look up the highest score. |
| Known MPC | Use the exact physics to search for a catch. Take one move and plan again. |
| Learned MPC | Use the same search with physics learned from practice. |

RL means reinforcement learning. MPC means model predictive control.

## Benchmark

A paddle has six moves to meet a bouncing ball. It can move up one lane, move down one or stay. A catch counts only when both are in the same lane on move six.

Each learner sees **48 real practice moves** in the main comparison. Known MPC already has the rules. Each agent faces the same 16 held-out starts. We repeat training with 100 seeds and rank policies by catch rate across 1,600 attempts. A paddle that stays still catches 6.25%.

## Two variations

**Joint MPC** remembers ball and paddle motion together. The usual learned planner stores them separately. **Edge practice** changes just the final practice round so the paddle visits the nearest wall.

## Watch the policies

Open [the viewer](docs/index.html) using **Download raw file** and open the saved HTML in a browser. Select **Play all**. Switch between the two RL examples to see imagined practice help and hurt. In **Edge test**, watch the learned planner and the paddle that practiced at the wall.

![Recorded example of a miss and a catch after correcting the missing move](experiments/01-minipong/replay.svg)

The diagram shows a separate diagnostic from the pilot. We manually supplied one missing transition. The edge-practice test on the website instead collects a real practice round.

## Results

| Policy | Catches out of 1,600 | Catch rate | Predictions per move |
|---|---:|---:|---:|
| Model-free RL | 127 | 7.9% | 0 |
| Model-based RL | 182 | 11.4% | 0 |
| Known MPC | 1,600 | 100% | 42.4 |
| Learned MPC | 1,245 | 77.8% | 37.5 |
| Joint MPC | 203 | 12.7% | 18.3 |
| Edge practice | 1,312 | 82.0% | 38.7 |

Imagined practice added **55 catches** with the same number of score updates. Planning caught more balls but used extra computation during play. The learned planner also benefits from knowing that ball motion is independent of the paddle.

[48-move results](experiments/01-minipong/followup.csv) · [Five practice budgets](experiments/01-minipong/budgets.csv)
