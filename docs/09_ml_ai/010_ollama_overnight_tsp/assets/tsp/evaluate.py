"""Evaluate one candidate solver: run it, check the tour, measure it.

As a module:  evaluate(Path("attempts/0042.py")) -> dict
From a shell: uv run evaluate.py attempts/0042.py

Safety: we execute code written by a model. Each candidate runs
  - in a separate Python process, killed after a timeout,
  - in isolated mode (-I: no user site-packages, no current folder on sys.path),
  - with a throwaway working folder in %TEMP%, deleted afterwards.
This is not a sandbox (the code could still read or delete files), but the
task is pure computation, the model is local and nothing asks it to touch the
disk or the network. Read the attempts if in doubt: they are all kept.
"""

import json
import subprocess
import sys
import tempfile
import time
from pathlib import Path

from tsp_common import CITIES_FILE, check_tour, load_cities, tour_length

HERE = Path(__file__).resolve().parent
RUNNER = HERE / "runner.py"

TIME_LIMIT = 30.0  # seconds allowed to solve(), as stated in the prompt
GRACE = 10.0  # extra seconds before the hard kill (interpreter start, slow import...)


def evaluate(candidate: Path, time_limit: float = TIME_LIMIT, cities_file: Path = CITIES_FILE) -> dict:
    """Return a dict with at least `status`:

    ok       valid tour, `length` and `seconds` set, `tour` kept for the plots
    invalid  solve() returned something that is not a permutation of the cities
    error    exception (syntax error included), message in `error`
    timeout  killed, or returned after the time limit
    """
    candidate = Path(candidate).resolve()
    cities = load_cities(cities_file)
    t0 = time.perf_counter()

    with tempfile.TemporaryDirectory(prefix="tsp_eval_") as work:
        result_file = Path(work) / "result.json"
        stderr_file = Path(work) / "stderr.txt"
        # -B: no __pycache__ folder next to the attempts.
        cmd = [sys.executable, "-I", "-B", str(RUNNER), str(candidate), str(cities_file), str(result_file)]
        try:
            # stdout is thrown away: a candidate printing in a hot loop must not
            # fill a pipe and block. stderr goes to a file, read only on a crash.
            with open(stderr_file, "w", encoding="utf-8") as err:
                subprocess.run(cmd, cwd=work, stdout=subprocess.DEVNULL, stderr=err,
                               timeout=time_limit + GRACE, check=False)
        except subprocess.TimeoutExpired:
            # subprocess.run() already killed the child.
            # The message goes back to the model: say what to change, not just what happened.
            return {"status": "timeout",
                    "error": f"solve() never returned and was killed after {time_limit + GRACE:.0f} s: "
                             f"a long loop does not check time.perf_counter()",
                    "wall": time.perf_counter() - t0}

        wall = time.perf_counter() - t0
        if not result_file.exists():
            # os._exit(), hard crash, out of memory...: no result written.
            tail = stderr_file.read_text(encoding="utf-8", errors="replace")[-500:].strip()
            return {"status": "error", "error": f"the process died without a result. {tail}".strip(),
                    "wall": wall}
        result = json.loads(result_file.read_text(encoding="utf-8"))

    if result["status"] == "error":
        return {"status": "error", "error": result["error"], "wall": wall}

    seconds = result["seconds"]
    if seconds > time_limit:
        return {"status": "timeout", "error": f"solve() took {seconds:.1f} s, limit is {time_limit:.0f} s: stop the search earlier",
                "seconds": seconds, "wall": wall}

    tour = result["tour"]
    if result["type"] != "list":
        # The prompt asks for a list; a tuple would work, but staying strict
        # keeps the contract simple to state and to check.
        problem = f"solve() must return a list of int, got {result['type']}"
    elif "bad_item" in result:
        problem = f"tour must contain int indices, found {result['bad_item']}"
    else:
        problem = check_tour(tour, len(cities))
    if problem:
        return {"status": "invalid", "error": problem, "seconds": seconds, "wall": wall}

    return {"status": "ok", "length": tour_length(cities, tour), "seconds": seconds,
            "wall": wall, "tour": tour}


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: uv run evaluate.py <candidate.py>")
    r = evaluate(Path(sys.argv[1]))
    r.pop("tour", None)  # 500 integers are not useful on screen
    print(json.dumps(r, indent=2))
