"""Child process: import one candidate file, call solve(), report the result.

Launched by evaluate.py as:  python -I runner.py <candidate.py> <cities.json> <result.json>

It runs in its own process so that a crash, an infinite loop or a
sys.exit() in the model's code cannot take the orchestrator down: the parent
just kills us after the timeout.

The result goes to a file, not to stdout, because the candidate is free to
print whatever it wants.

Version 2: line coverage.
    The best solver of the first long run had 100 lines that never ran (a bug
    in its 2-opt kept it busy until the deadline), and nothing in our feedback
    could tell the model. Now we also record which lines of the candidate's
    functions were executed, and the parent reports the ones that never ran.

    We use sys.monitoring (Python 3.12+), not cProfile: each line reports
    itself once, then its event is switched off (DISABLE). After the first pass
    the code runs at full speed, so the measure does not change what it
    measures. This matters here: a profiler that slows the code 2x would make a
    deadline-based solver stop earlier and run different parts of its code.
"""

import json
import sys
import time
import traceback
import types


def function_lines(code: types.CodeType) -> set[int]:
    """Lines that hold instructions, in every function of a compiled file.

    The module-level code object itself is skipped: it runs at import, and an
    `if __name__ == "__main__":` block would always be reported as dead code.
    """
    lines: set[int] = set()
    stack = [c for c in code.co_consts if isinstance(c, types.CodeType)]
    while stack:
        c = stack.pop()
        lines.update(line for _, _, line in c.co_lines() if line is not None)
        stack.extend(k for k in c.co_consts if isinstance(k, types.CodeType))  # nested functions
    return lines


def start_coverage(filename: str) -> set[int] | None:
    """Record the lines of `filename` that run. None if sys.monitoring is missing (Python < 3.12)."""
    mon = getattr(sys, "monitoring", None)
    if mon is None:
        return None
    executed: set[int] = set()

    def on_line(code: types.CodeType, line: int):
        if code.co_filename == filename:
            executed.add(line)
        return mon.DISABLE  # this line will never call us again: no slowdown after the first pass

    mon.use_tool_id(mon.COVERAGE_ID, "tsp-coverage")
    mon.register_callback(mon.COVERAGE_ID, mon.events.LINE, on_line)
    mon.set_events(mon.COVERAGE_ID, mon.events.LINE)
    return executed


def stop_coverage() -> None:
    mon = getattr(sys, "monitoring", None)
    if mon is not None:
        mon.set_events(mon.COVERAGE_ID, 0)


def main() -> None:
    candidate, cities_file, result_file = sys.argv[1:4]
    result: dict = {}
    try:
        with open(cities_file, encoding="utf-8") as f:
            cities = [(float(x), float(y)) for x, y in json.load(f)["cities"]]

        with open(candidate, encoding="utf-8") as f:
            source = f.read()
        # Version 2: we compile the file ourselves (instead of importlib) to get
        # its code objects, hence the list of lines that *could* run.
        code = compile(source, candidate, "exec")
        module = types.ModuleType("candidate")
        module.__file__ = candidate
        executed = start_coverage(candidate)
        t0 = time.perf_counter()
        exec(code, module.__dict__)  # top-level code counts in the time budget too
        if not hasattr(module, "solve"):
            raise AttributeError("the file does not define solve(cities)")
        # Pass a copy: the candidate may mutate it, the check uses the original.
        tour = module.solve(list(cities))
        result["seconds"] = time.perf_counter() - t0
        stop_coverage()
        if executed is not None:
            result["unexecuted"] = sorted(function_lines(code) - executed)

        # Only JSON-friendly scalars travel back to the parent, which decides
        # whether it is a valid tour. Anything else (tuples of coordinates,
        # numpy-like objects...) is described, so the model learns what it sent.
        result["type"] = type(tour).__name__
        result["tour"] = None
        if isinstance(tour, (list, tuple)):
            odd = next((c for c in tour if not isinstance(c, (int, float, str, bool)) and c is not None), None)
            if odd is None:
                result["tour"] = list(tour)
            else:
                result["bad_item"] = f"{type(odd).__name__} ({odd!r:.40})"
        result["status"] = "returned"
    except BaseException:  # noqa: BLE001 - SystemExit and KeyboardInterrupt included on purpose
        stop_coverage()
        # Keep only the last lines: the model needs the error, not 40 frames.
        tb = traceback.format_exc().strip().splitlines()
        result = {"status": "error", "error": "\n".join(tb[-6:])}

    with open(result_file, "w", encoding="utf-8") as f:
        json.dump(result, f)


if __name__ == "__main__":
    main()
