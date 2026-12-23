"""Print aggregate metrics only. Run from the private benchmark directory."""

import math
import re
from collections import Counter
from pathlib import Path
from statistics import median

from review import read
from run import snapshot, synthetic


def words(x):
    return re.findall(r"\w+", x.lower())


def times(xs):
    return [round(median(xs), 1), round(sorted(xs)[math.ceil(0.95 * len(xs)) - 1], 1)]


def normalized(x):
    x = re.sub(r"\b2:00\b", "two", x.lower())
    return [{"20": "twenty", "2nd": "second"}.get(w, w) for w in words(x)]


refs = {(b, i): ref for b, i, x, ref in synthetic()}
for path in sorted(Path(".").glob("*-*.jsonl")):
    if path.name.startswith("review"):
        continue
    rows = read(path.stem)
    real = "real" in path.name
    print(path.stem, len(rows), "invalid", sum(not r.get("ok", True) for r in rows))
    for band in [None, 0, 1, 2]:
        group = [r for r in rows if band is None or band == r["band"]]
        if not group:
            continue
        ts = [t for r in group for t in r.get("timings", [])]
        speed = (
            [
                round(median(t[k + "_per_second"] for t in ts))
                for k in ["prompt", "predicted"]
            ]
            if ts
            else []
        )
        print(band, len(group), times([r["ms"] for r in group]), speed)
    if real:
        raw = snapshot()
        print(
            "changed vs raw, vs saved",
            *[
                sum(words(r["text"]) != words(raw[r["i"]][j]) for r in rows)
                for j in (0, 1)
            ],
        )
        print(
            "over 250,500,1000 ms",
            *[sum(r["ms"] > n for r in rows) for n in (250, 500, 1000)],
        )
        if path.name.startswith("stream"):
            baseline = {r["i"]: r["ms"] for r in read("hex-real")}
            print("paired delta", times([r["ms"] - baseline[r["i"]] for r in rows]))
    else:
        print(
            "reference mismatches by item",
            Counter(
                r["i"]
                for r in rows
                if normalized(r["text"]) != normalized(refs[r["band"], r["i"]])
            ),
        )
for path in sorted(Path(".").glob("review-*.jsonl")):
    rows = read(path.stem)
    print(path.stem, Counter(r["kind"] for r in rows))
    for i in range(3):
        for k in [None, 0, 1, 2]:
            scores = [
                r["scores"][i]
                for r in rows
                if r["kind"] != 3 and k in (None, r["kind"])
            ]
            print(i, k, len(scores), Counter(scores))
