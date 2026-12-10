"""Generate the fixed set of cities, once: uv run make_cities.py

The seed is fixed, so every run of the night (and every reader) works on the
same 500 cities. Coordinates are in a 0..1000 square, rounded to 0.1 to keep
cities.json small and readable.
"""

import argparse
import json
import random

from tsp_common import CITIES_FILE

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--n", type=int, default=500, help="number of cities")
parser.add_argument("--seed", type=int, default=42)
parser.add_argument("--force", action="store_true", help="overwrite cities.json")
args = parser.parse_args()

if CITIES_FILE.exists() and not args.force:
    # Regenerating would silently invalidate every score already logged.
    raise SystemExit(f"{CITIES_FILE.name} already exists (use --force to overwrite)")

rng = random.Random(args.seed)
cities = [[round(rng.uniform(0, 1000), 1), round(rng.uniform(0, 1000), 1)] for _ in range(args.n)]

with open(CITIES_FILE, "w", encoding="utf-8") as f:
    # One city per line: diff-friendly and easy to eyeball.
    f.write('{\n  "seed": %d,\n  "cities": [\n' % args.seed)
    f.write(",\n".join(f"    [{x}, {y}]" for x, y in cities))
    f.write("\n  ]\n}\n")

print(f"wrote {len(cities)} cities to {CITIES_FILE}")
