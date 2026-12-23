"""Surface changes only. A deletion is not by itself a cleanup error."""

import re
from collections import Counter

from review import read
from run import snapshot

inputs = snapshot()
outputs = [
    {r["i"]: r["text"] for r in read(name + "-real")}
    for name in ["hex", "stream-1-mini-gpu", "stream-1-gpu"]
]
for label, pattern in [
    ("hesitation", r"\b(?:um|uh|erm)\b"),
    ("like", r"\blike\b"),
    (
        "likely intentional like",
        r"\b(?:would|look[s]?|feel[s]?|sound[s]?|seem[s]?|something|things) like\b|[’']d like\b",
    ),
    ("negation", r"\b(?:not|never|no)\b|n['’]t\b"),
    ("digits", r"\d+"),
]:

    def tokens(x, pattern=pattern):
        return Counter(re.findall(pattern, x.lower()))

    indices = [i for i, (x, _) in enumerate(inputs) if tokens(x)]
    print(label, len(indices))
    for results in outputs:
        print(
            "any remain",
            sum(bool(tokens(results[i])) for i in indices),
            "fewer",
            sum(
                sum(tokens(results[i]).values()) < sum(tokens(inputs[i][0]).values())
                for i in indices
            ),
            "lost distinct",
            sum(
                bool(set(tokens(inputs[i][0])) - set(tokens(results[i])))
                for i in indices
            ),
        )
