"""Shared helpers: load the cities, check a tour, measure its length.

The orchestrator never trusts a length reported by the model's code: it
receives the visiting order and recomputes the length here.
"""

import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
CITIES_FILE = HERE / "cities.json"


def load_cities(path: Path = CITIES_FILE) -> list[tuple[float, float]]:
    """Return the cities as a list of (x, y) tuples."""
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    return [(float(x), float(y)) for x, y in data["cities"]]


def check_tour(tour, n: int) -> str | None:
    """Return None if `tour` visits each of the n cities exactly once, else the reason.

    The messages are sent back to the model, so they say what to fix.
    """
    if not isinstance(tour, list):
        return f"solve() must return a list, got {type(tour).__name__}"
    if len(tour) != n:
        return f"tour has {len(tour)} entries, expected {n} (each city exactly once)"
    # bool is a subclass of int: reject it explicitly, True/False are not city indices.
    bad = [c for c in tour if not isinstance(c, int) or isinstance(c, bool)]
    if bad:
        return f"tour must contain int indices, found {type(bad[0]).__name__} ({bad[0]!r})"
    out_of_range = [c for c in tour if c < 0 or c >= n]
    if out_of_range:
        return f"index {out_of_range[0]} out of range 0..{n - 1}"
    if len(set(tour)) != n:
        missing = sorted(set(range(n)) - set(tour))
        return f"{n - len(set(tour))} duplicated indices, missing cities e.g. {missing[:5]}"
    return None


def tour_length(cities, tour) -> float:
    """Length of the closed tour (back to the first city at the end)."""
    total = 0.0
    for i in range(len(tour)):
        x1, y1 = cities[tour[i - 1]]  # i - 1 = -1 for i = 0: closes the loop
        x2, y2 = cities[tour[i]]
        total += math.hypot(x2 - x1, y2 - y1)
    return total
