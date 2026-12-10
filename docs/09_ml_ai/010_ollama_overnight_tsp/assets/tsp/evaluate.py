# /// script
# requires-python = ">=3.12"
# ///
# Inline script metadata (PEP 723), read by `uv run`. No dependency: only the
# Python version. Version 2 measures the code that never ran with
# sys.monitoring, which appeared in Python 3.12. Without this line, uv would
# take any Python it finds, and on 3.10 or 3.11 that measure would silently
# be missing. With it, uv picks (or downloads) a Python 3.12 or newer.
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

Version 2: several runs per candidate, and dead code.
    In the first long run, the best solver scored 17,831 once, then
    18,106 to 18,361 (mean 18,239) on 10 reruns: it was a lucky draw, and the
    model spent 3 hours trying to beat luck. Now evaluate_many() runs each
    candidate 3 times, in parallel, and the loop compares the *mean* lengths.
    A solver that crashes in one run out of three is rejected too: we want
    code that works every time, not once.
    It also turns the lines that never ran (reported by runner.py) into a short
    text for the prompt: "lines 214-275 never ran: `while ...`".
"""

import json
import statistics
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from runner import function_lines
from tsp_common import CITIES_FILE, check_tour, load_cities, tour_length

HERE = Path(__file__).resolve().parent
RUNNER = HERE / "runner.py"

TIME_LIMIT = 30.0  # seconds allowed to solve(), as stated in the prompt
GRACE = 10.0  # extra seconds before the hard kill (interpreter start, slow import...)

# The Python that runs the candidates. Not always sys.executable: when uv runs
# a script with a PEP 723 header, sys.executable is the python.exe of a
# temporary virtual environment, and on Windows that python.exe is only a
# launcher that starts the real interpreter as a *second* process. On a
# timeout we would kill the launcher, while the real interpreter, stuck in the
# candidate's infinite loop, keeps running and keeps its files open. Seen on
# the first night of version 2: the loop crashed at iteration 4. The runner
# needs the standard library only, so the base interpreter is enough.
PYTHON = getattr(sys, "_base_executable", None) or sys.executable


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

    # ignore_cleanup_errors: if a file of the throwaway folder is still locked
    # (antivirus scan, slow process exit...), leave it in %TEMP% rather than
    # crash a loop that must run all night.
    with tempfile.TemporaryDirectory(prefix="tsp_eval_", ignore_cleanup_errors=True) as work:
        result_file = Path(work) / "result.json"
        stderr_file = Path(work) / "stderr.txt"
        # -B: no __pycache__ folder next to the attempts.
        cmd = [PYTHON, "-I", "-B", str(RUNNER), str(candidate), str(cities_file), str(result_file)]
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
            "wall": wall, "tour": tour, "unexecuted": result.get("unexecuted")}


# ----------------------------------------------------------------------- version 2

# When the runs disagree, report the most serious failure first.
_SEVERITY = {"error": 0, "timeout": 1, "invalid": 2}


def evaluate_many(candidate: Path, runs: int = 3, time_limit: float = TIME_LIMIT,
                  cities_file: Path = CITIES_FILE) -> dict:
    """Evaluate `candidate` `runs` times in parallel and merge the results.

    Why in parallel: one run takes up to 30 s, three in a row would triple the
    time of an iteration. The laptop has many cores and the solvers are
    single-threaded Python, so three processes side by side cost almost the
    same wall time as one.

    Same keys as evaluate(), plus:
      lengths    the length of each run (ok only)
      spread     their standard deviation, 0 for a single run
      dead_code  short text on the lines that never ran in any run, or None
    `length` is the mean, `seconds` the slowest run, `tour` the shortest one.
    """
    with ThreadPoolExecutor(max_workers=runs) as pool:
        results = list(pool.map(lambda _: evaluate(candidate, time_limit, cities_file), range(runs)))

    failed = [r for r in results if r["status"] != "ok"]
    if failed:
        worst = min(failed, key=lambda r: _SEVERITY.get(r["status"], 0))
        if runs > 1:
            # "1 of 3" tells the model its code is flaky, not always broken. At the end,
            # because the history and the log only keep the last line of an error.
            worst = {**worst, "error": f"{worst.get('error', '')} ({len(failed)} of {runs} runs failed)".strip()}
        return worst

    lengths = [r["length"] for r in results]
    best_run = min(results, key=lambda r: r["length"])
    # A line counts as dead only if it ran in none of the runs: a branch that
    # depends on randomness may legitimately run in one run and not another.
    dead = None
    if all(r.get("unexecuted") is not None for r in results):
        dead = set(results[0]["unexecuted"]).intersection(*(r["unexecuted"] for r in results[1:]))
    return {"status": "ok", "length": statistics.mean(lengths), "lengths": lengths,
            "spread": statistics.stdev(lengths) if runs > 1 else 0.0,
            "seconds": max(r["seconds"] for r in results), "wall": max(r["wall"] for r in results),
            "tour": best_run["tour"], "dead_code": describe_dead_code(candidate, dead)}


def describe_dead_code(candidate: Path, lines: set[int] | None, max_blocks: int = 3) -> str | None:
    """Turn a set of line numbers into a short text for the model.

    Consecutive lines are grouped into blocks; only the biggest blocks are
    shown, each with its first line of code, because the model does not see
    line numbers in the prompt: `while time.perf_counter() - t0 < 25:` speaks
    to it, "line 214" does not. Lines that hold no instruction (blank lines,
    comments, `else:`, docstrings...) never report themselves, so they do not
    break a block.
    """
    if not lines:
        return None
    text = Path(candidate).read_text(encoding="utf-8")
    source = text.splitlines()
    executable = function_lines(compile(text, str(candidate), "exec"))

    blocks: list[list[int]] = []
    for n in sorted(lines):
        # Same block if no executed line lies between the previous dead line and this one.
        if blocks and all(k not in executable for k in range(blocks[-1][-1] + 1, n)):
            blocks[-1].append(n)
        else:
            blocks.append([n])
    blocks.sort(key=len, reverse=True)
    parts = []
    for b in blocks[:max_blocks]:
        first = source[b[0] - 1].strip()[:70]
        span = f"line {b[0]}" if len(b) == 1 else f"lines {b[0]}-{b[-1]}"
        parts.append(f"{span} ({len(b)} statement{'s' * (len(b) > 1)}, starting with `{first}`)")
    rest = len(blocks) - max_blocks
    more = f", and {rest} smaller block{'s' * (rest > 1)}" if rest > 0 else ""
    total = sum(len(b) for b in blocks)
    return f"{total} statement{'s' * (total > 1)} never ran in any run: " + "; ".join(parts) + more


if __name__ == "__main__":
    if len(sys.argv) not in (2, 3):
        raise SystemExit("usage: uv run evaluate.py <candidate.py> [runs]")
    r = evaluate_many(Path(sys.argv[1]), runs=int(sys.argv[2]) if len(sys.argv) == 3 else 3)
    r.pop("tour", None)  # 500 integers are not useful on screen
    print(json.dumps(r, indent=2))
