# The World Model Atlas

Small experiments in how agents learn, predict and act.

## Experiment 01 · MiniPong

**The planner knew where the ball would land. Why did it stay still?**

[**Open the interactive experiment**](https://world-model-atlas-minipong.thrivingpuffin256.chatgpt.site) · [Notebook](experiments/01-minipong/Atlas_01.ipynb) · [Protocol](experiments/01-minipong/) · [Raw results](experiments/01-minipong/results.csv)

[![Two real six-tick traces. The original paddle stays in lane four. With one corrected transition it meets the ball in lane eight.](experiments/01-minipong/replay.svg)](https://world-model-atlas-minipong.thrivingpuffin256.chatgpt.site)

In this run, the planner had never seen the paddle move from lane 7 to lane 8. Its model treated the move as impossible. Every plan scored zero, so it stayed still. Supply that one transition and the same planner starts moving on tick three.

Try **Add 7 → 8** in the replay, then switch between five training budgets. The hosted page is private to its owner. Anyone with repository access can also download [index.html](docs/index.html) and open it directly in a browser. The entire experiment viewer works offline.

### What changed across 20 training seeds?

After eight random episodes, the same planner caught **80.6%** of targets when it learned ball and paddle motion separately and **15.3%** when it stored each combination together. The split model won on all 20 paired logs. Its advantage comes with a strong assumption that these motions are independent.

| Method | Catch rate after 8 episodes | Model calls per move |
|---|---:|---:|
| Q-learning with replay | 8.8% | 0 |
| Q-learning with imagined experience | 14.4% | 0 |
| MPC with separate learned tables | 80.6% | 38.3 |
| MPC with a joint learned table | 15.3% | 18.3 |
| MPC with known dynamics | 100% | 42.4 |

Each learner saw 48 real transitions per seed. The known-dynamics planner needs no training. These methods spend different amounts of compute. The figures apply to a six-tick, fully observed interception task. The eight papers in the viewer are a separate reading guide.

### Reproduce the experiment

Use Python 3.12 on CPU. The scripts use only the standard library.

```sh
cd experiments/01-minipong
python -m unittest -v
python atlas.py
python build.py
```

Open `docs/index.html` from the repository root. Rebuilding updates the local page. The hosted copy is a separate deployment.
