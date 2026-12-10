"""Child process: import one candidate file, call solve(), report the result.

Launched by evaluate.py as:  python -I runner.py <candidate.py> <cities.json> <result.json>

It runs in its own process so that a crash, an infinite loop or a
sys.exit() in the model's code cannot take the orchestrator down: the parent
just kills us after the timeout.

The result goes to a file, not to stdout, because the candidate is free to
print whatever it wants.
"""

import importlib.util
import json
import sys
import time
import traceback


def main() -> None:
    candidate, cities_file, result_file = sys.argv[1:4]
    result: dict = {}
    try:
        with open(cities_file, encoding="utf-8") as f:
            cities = [(float(x), float(y)) for x, y in json.load(f)["cities"]]

        spec = importlib.util.spec_from_file_location("candidate", candidate)
        module = importlib.util.module_from_spec(spec)
        t0 = time.perf_counter()
        spec.loader.exec_module(module)  # top-level code counts in the time budget too
        if not hasattr(module, "solve"):
            raise AttributeError("the file does not define solve(cities)")
        # Pass a copy: the candidate may mutate it, the check uses the original.
        tour = module.solve(list(cities))
        result["seconds"] = time.perf_counter() - t0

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
        # Keep only the last lines: the model needs the error, not 40 frames.
        tb = traceback.format_exc().strip().splitlines()
        result = {"status": "error", "error": "\n".join(tb[-6:])}

    with open(result_file, "w", encoding="utf-8") as f:
        json.dump(result, f)


if __name__ == "__main__":
    main()
