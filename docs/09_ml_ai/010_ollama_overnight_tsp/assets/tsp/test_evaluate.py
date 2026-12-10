"""Check the evaluator against the ways a model's code can go wrong.

Run: uv run test_evaluate.py

The loop runs unattended all night: if the evaluator accepts a bad tour or
crashes on a strange answer, the whole night is wasted. Each case below is a
small candidate file written to a temp folder and evaluated for real.
"""

import tempfile
import textwrap
from pathlib import Path

from evaluate import evaluate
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
    print(f"\n{len(CASES) - failures}/{len(CASES)} passed")
    raise SystemExit(1 if failures else 0)


if __name__ == "__main__":
    main()
