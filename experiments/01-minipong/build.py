"""Generate the standalone, offline HTML page from this pilot’s two CSVs."""

import csv
import json
from pathlib import Path

from atlas import TEST, Lookup, collect, episode, planner


def data(f):
    def cast(k, v):
        return (
            v
            if k in ("method", "variant", "held_out_hits")
            else float(v)
            if "." in v
            else int(v)
        )

    with open(f, newline="", encoding="utf-8") as stream:
        return [
            {k: cast(k, v) for k, v in row.items()} for row in csv.DictReader(stream)
        ]


paths = []
for repair in (False, True):
    m = Lookup(collect(0, 8))
    if repair:
        m.catch[7, 1] = 8
    s = TEST[2]
    path = episode(s, planner(m))
    paths.append([[state[1], state[3]] for state in [s] + [x[2] for x in path]])
out = {
    "r": data("results.csv"),
    "d": data("diagnostics.csv"),
    "paths": paths,
    "rRaw": Path("results.csv").read_text(),
    "dRaw": Path("diagnostics.csv").read_text(),
}
Path("../../docs/index.html").write_text(
    Path("page.tpl")
    .read_text(encoding="utf-8")
    .replace("__DATA__", json.dumps(out, separators=(",", ":"))),
    encoding="utf-8",
)
