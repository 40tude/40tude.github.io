# /// script
# requires-python = ">=3.12"
# ///
# Inline script metadata (PEP 723), read by `uv run`. No dependency: only the
# Python version. Version 2 measures the code that never ran with
# sys.monitoring, which appeared in Python 3.12. Without this line, uv would
# take any Python it finds, and on 3.10 or 3.11 that measure would silently
# be missing. With it, uv picks (or downloads) a Python 3.12 or newer.
"""Check the evaluator against the ways a model's code can go wrong.

Run: uv run test_evaluate.py

The loop runs unattended all night: if the evaluator accepts a bad tour or
crashes on a strange answer, the whole night is wasted. Each case below is a
small candidate file written to a temp folder and evaluated for real.

Version 2 adds the checks of the new features: several runs per candidate
(mean, spread, flaky code), the report of the code that never ran, and the
detection of repeated ideas.
"""

import tempfile
import textwrap
from pathlib import Path

from evaluate import evaluate, evaluate_many
from loop import repeated_idea, similar
from tsp_common import load_cities, tour_length

CASES = [
    # (name, code, expected status, short time limit?)
    ("identity", "def solve(cities):\n    return list(range(len(cities)))", "ok", False),
    ("prints a lot", "def solve(cities):\n    for i in range(100000): print(i)\n    return list(range(len(cities)))", "ok", False),
    ("tuple", "def solve(cities):\n    return tuple(range(len(cities)))", "invalid", False),
    ("None", "def solve(cities):\n    pass", "invalid", False),
    ("too short", "def solve(cities):\n    return list(range(len(cities) - 1))", "invalid", False),
    ("duplicate", "def solve(cities):\n    t = list(range(len(cities))); t[1] = 0; return t", "invalid", False),
    ("out of range", "def solve(cities):\n    return list(range(1, len(cities) + 1))", "invalid", False),
    ("floats", "def solve(cities):\n    return [float(i) for i in range(len(cities))]", "invalid", False),
    ("bools", "def solve(cities):\n    return [True] * len(cities)", "invalid", False),
    ("coordinates", "def solve(cities):\n    return list(cities)", "invalid", False),
    ("no solve", "def other(cities):\n    return []", "error", False),
    ("syntax error", "def solve(cities)\n    return []", "error", False),
    ("exception", "def solve(cities):\n    return 1 / 0", "error", False),
    ("sys.exit", "import sys\ndef solve(cities):\n    sys.exit(3)", "error", False),
    ("os._exit", "import os\ndef solve(cities):\n    os._exit(3)", "error", False),
    ("import numpy", "import numpy\ndef solve(cities):\n    return list(range(len(cities)))", "error", False),
    ("infinite loop", "def solve(cities):\n    while True: pass", "timeout", True),
    ("slow but returns", "import time\ndef solve(cities):\n    time.sleep(3)\n    return list(range(len(cities)))", "timeout", True),
    ("mutates input", "def solve(cities):\n    cities.reverse(); cities.clear()\n    return list(range(500))", "ok", False),
]


def main() -> None:
    failures = 0
    cities = load_cities()
    with tempfile.TemporaryDirectory(prefix="tsp_test_") as tmp:
        for i, (name, code, expected, short) in enumerate(CASES):
            path = Path(tmp) / f"case_{i:02d}.py"
            path.write_text(textwrap.dedent(code) + "\n", encoding="utf-8")
            # Short limit (2 s + 10 s grace) so the timeout cases do not take a minute each.
            r = evaluate(path, time_limit=2.0) if short else evaluate(path)
            ok = r["status"] == expected
            if ok and expected == "ok":
                # The length must be recomputed from the cities, never trusted.
                ok = abs(r["length"] - tour_length(cities, list(range(len(cities))))) < 1e-6
            failures += not ok
            detail = r.get("error", "").splitlines()[-1] if r.get("error") else f"length {r.get('length', 0):,.1f}"
            print(f"{'PASS' if ok else 'FAIL'}  {name:<17} {r['status']:<8} {r['wall']:5.1f} s  {detail[:70]}")
    failures_v2, total_v2 = version2_checks()
    total = len(CASES) + total_v2
    failures += failures_v2
    print(f"\n{total - failures}/{total} passed")
    raise SystemExit(1 if failures else 0)


# ----------------------------------------------------------------------- version 2

# A random tour: each run gives a different length, so the spread must be > 0.
RANDOM_SOLVER = """
import random
def solve(cities):
    tour = list(range(len(cities)))
    random.shuffle(tour)
    return tour
"""

# A helper that is never called, and a phase that never runs because the
# first one uses all the time: the two kinds of dead code seen in the long run.
DEAD_CODE_SOLVER = """
import time
def never_called(tour):
    tour.reverse()
    return tour

def solve(cities):
    t0 = time.perf_counter()
    tour = list(range(len(cities)))
    while time.perf_counter() - t0 < 0.5:
        pass
    if time.perf_counter() - t0 < 0.1:
        tour.reverse()
        tour.reverse()
    return tour
"""

# Fails in exactly one of the parallel runs: the first run to create the
# marker file next to the candidate crashes, the others find it and succeed.
FLAKY_SOLVER = """
import os
def solve(cities):
    marker = os.path.join(os.path.dirname(__file__), "flaky.marker")
    try:
        os.close(os.open(marker, os.O_CREAT | os.O_EXCL))
    except FileExistsError:
        return list(range(len(cities)))
    raise ValueError("unlucky run")
"""


def version2_checks() -> tuple[int, int]:
    """Return (failures, number of checks)."""
    checks: list[tuple[str, bool, str]] = []
    with tempfile.TemporaryDirectory(prefix="tsp_test_v2_") as tmp:
        def write(name: str, code: str) -> Path:
            path = Path(tmp) / name
            path.write_text(textwrap.dedent(code).lstrip(), encoding="utf-8")
            return path

        r = evaluate_many(write("random.py", RANDOM_SOLVER), runs=3)
        checks.append(("3 runs, mean, spread", r["status"] == "ok" and len(r["lengths"]) == 3 and r["spread"] > 0
                       and abs(r["length"] - sum(r["lengths"]) / 3) < 1e-6,
                       f"lengths {[round(x) for x in r.get('lengths', [])]}"))
        checks.append(("all code ran", r["status"] == "ok" and r["dead_code"] is None, str(r.get("dead_code"))))

        r = evaluate_many(write("dead.py", DEAD_CODE_SOLVER), runs=2)
        dead = r.get("dead_code") or ""
        checks.append(("dead code found", r["status"] == "ok" and "4 statements never ran" in dead
                       and "tour.reverse()" in dead, dead[:70]))

        # Regression: 3 infinite loops in parallel. Under `uv run`, the first
        # night of version 2 crashed here (a launcher process was killed, not
        # the real interpreter, which kept its files locked).
        r = evaluate_many(write("loop.py", "def solve(cities):\n    while True: pass\n"), runs=3, time_limit=2.0)
        checks.append(("3 infinite loops", r["status"] == "timeout" and "(3 of 3 runs failed)" in r["error"],
                       (r.get("error") or "")[-60:]))

        r = evaluate_many(write("flaky.py", FLAKY_SOLVER), runs=3)
        checks.append(("flaky, 1 of 3 fails", r["status"] == "error" and "(1 of 3 runs failed)" in r["error"],
                       (r.get("error") or "").splitlines()[-1][:70]))

    # Repeated ideas: three rephrasings of the same idea and two different ones.
    same = ["I will refactor two_opt_optimization from Best Improvement to First Improvement to save time.",
            "I will switch the local search in two_opt_optimization from Best Improvement to First Improvement.",
            "Refactor two_opt_optimization: First Improvement instead of Best Improvement, it is faster."]
    other = ["I will add an Or-opt move that relocates segments of 1 to 3 cities.",
             "I will start from a greedy edge matching construction instead of nearest neighbor."]
    checks.append(("similar ideas", similar(same[0], same[1]) and not similar(same[0], other[0]), ""))
    records = [{"iter": 0}] + [{"idea": i, "accepted": False} for i in other + same + same[:1]]
    found = repeated_idea(records, window=8, min_count=4)
    checks.append(("repetition detected", found is not None and found[1] == 4, str(found and found[1])))
    found = repeated_idea(records[:-1], window=8, min_count=4)
    checks.append(("no false alarm", found is None, str(found and found[1])))

    print()
    for name, ok, detail in checks:
        print(f"{'PASS' if ok else 'FAIL'}  {name:<22} {detail}")
    return sum(not ok for _, ok, _ in checks), len(checks)


if __name__ == "__main__":
    main()
