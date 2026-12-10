# /// script
# requires-python = ">=3.11"
# dependencies = ["matplotlib"]
# ///
"""Plots and figures of one run, for the article.

    uv run plot.py <run folder>
    uv run plot.py <run folder> --at 00:00 --price 0.20

Writes into <run folder>/plots/:
  length.webp       tour length vs iteration (every valid attempt + the best so far)
  length_zoom.webp  the same, zoomed on the end of the run (after the big first drop)
  tours.webp        the best tour at the start, at --at (default: mid-run) and at the end
  summary.txt       counts, gain, GPU energy and its cost

The inline block above lets uv install matplotlib in a throwaway environment:
the solver and the loop stay standard library only.
"""

import argparse
import json
from collections import Counter
from datetime import datetime, timedelta
from pathlib import Path

import matplotlib

matplotlib.use("Agg")  # no window: files only
import matplotlib.pyplot as plt  # noqa: E402

from loop import energy_wh  # noqa: E402
from tsp_common import load_cities  # noqa: E402

BEST_COLOR = "#d1495b"
ATTEMPT_COLOR = "#8a8a8a"


def best_at(records: list[dict], t: float) -> dict:
    """Last new best found at or before unix time t."""
    accepted = [r for r in records if r.get("accepted") and r["time"] <= t]
    return accepted[-1] if accepted else records[0]


def plot_length(records: list[dict], out: Path, log_scale: bool, zoom: bool = False) -> None:
    """Length vs iteration. zoom=True: linear axis close to the final best.

    Why a zoom: the first good idea (nearest neighbor + 2-opt) divides the
    length by ~15, so on the full curve the rest of the night looks flat.
    """
    fig, ax = plt.subplots(figsize=(10, 5.5), dpi=120)
    final = records[-1]["best"]
    if zoom:
        # Keep the records after the big drop, and show 2% below to 25% above the final best.
        records = [r for r in records if r["best"] < 1.25 * final]
        log_scale = False
        ax.set_ylim(0.98 * final, 1.25 * final)
    ok = [r for r in records if r["status"] == "ok"]
    ax.scatter([r["iter"] for r in ok], [r["length"] for r in ok], s=10, color=ATTEMPT_COLOR,
               alpha=0.6, label="valid attempt")
    # Step line: the best only changes when an attempt is accepted.
    ax.step([r["iter"] for r in records], [r["best"] for r in records], where="post",
            color=BEST_COLOR, linewidth=2, label="best so far")
    if log_scale:
        ax.set_yscale("log")
    ax.set_xlabel("iteration")
    ax.set_ylabel("tour length")
    ax.set_title(f"Tour length over {records[-1]['iter']} iterations" + (" (zoom)" if zoom else ""))
    ax.grid(alpha=0.3)
    ax.legend()
    fig.tight_layout()
    fig.savefig(out, bbox_inches="tight")
    plt.close(fig)


def plot_tours(cities, run_dir: Path, snapshots: list[tuple[str, dict]], out: Path) -> None:
    fig, axes = plt.subplots(1, len(snapshots), figsize=(5 * len(snapshots), 5.4), dpi=120)
    for ax, (label, rec) in zip(axes, snapshots):
        tour = json.loads((run_dir / "attempts" / f"{rec['iter']:04d}.tour.json").read_text(encoding="utf-8"))
        xs = [cities[i][0] for i in tour] + [cities[tour[0]][0]]  # close the loop
        ys = [cities[i][1] for i in tour] + [cities[tour[0]][1]]
        ax.plot(xs, ys, color=BEST_COLOR, linewidth=0.8)
        ax.scatter([c[0] for c in cities], [c[1] for c in cities], s=4, color="black", zorder=3)
        ax.set_title(f"{label}\niteration {rec['iter']}, length {rec['length']:,.0f}", fontsize=10)
        ax.set_aspect("equal")
        ax.set_xticks([])
        ax.set_yticks([])
    fig.tight_layout()
    fig.savefig(out, bbox_inches="tight")
    plt.close(fig)


def main() -> None:
    parser = argparse.ArgumentParser(description="Plots of one TSP run.")
    parser.add_argument("run_dir", type=Path)
    parser.add_argument("--at", help="time of the middle snapshot, HH:MM (default: middle of the run)")
    parser.add_argument("--price", type=float, default=0.20, help="electricity price per kWh")
    parser.add_argument("--currency", default="EUR")
    parser.add_argument("--linear", action="store_true", help="linear y axis instead of log")
    args = parser.parse_args()

    run_dir = args.run_dir.resolve()
    records = [json.loads(line) for line in (run_dir / "log.jsonl").read_text(encoding="utf-8").splitlines() if line]
    cities = load_cities()
    out_dir = run_dir / "plots"
    out_dir.mkdir(exist_ok=True)

    plot_length(records, out_dir / "length.webp", log_scale=not args.linear)
    plot_length(records, out_dir / "length_zoom.webp", log_scale=False, zoom=True)

    t_start, t_end = records[0]["time"], records[-1]["time"]
    if args.at:
        # HH:MM after the start of the run (the night crosses midnight).
        start = datetime.fromtimestamp(t_start)
        h, m = map(int, args.at.split(":"))
        mid = start.replace(hour=h, minute=m, second=0)
        if mid < start:
            mid += timedelta(days=1)
        t_mid, mid_label = mid.timestamp(), f"at {args.at}"
    else:
        t_mid = (t_start + t_end) / 2
        mid_label = f"at {datetime.fromtimestamp(t_mid):%H:%M}"
    snapshots = [(f"start {datetime.fromtimestamp(t_start):%H:%M}", records[0]),
                 (mid_label, best_at(records, t_mid)),
                 (f"end {datetime.fromtimestamp(t_end):%H:%M}", best_at(records, t_end))]
    plot_tours(cities, run_dir, snapshots, out_dir / "tours.webp")

    # ----------------------------------------------------------- summary
    attempts = records[1:]
    statuses = Counter(r["status"] for r in attempts)
    hours = (t_end - t_start) / 3600
    wh = energy_wh(run_dir / "power.csv")
    tokens = sum(r.get("eval_count") or 0 for r in attempts)
    first, last = records[0]["length"], records[-1]["best"]
    lines = [
        f"run            {run_dir.name}",
        f"duration       {hours:.2f} h, {len(attempts)} model calls ({len(attempts) / max(hours, 1e-9):.0f}/h)",
        f"statuses       " + ", ".join(f"{k} {v}" for k, v in statuses.most_common()),
        f"improvements   {sum(1 for r in attempts if r.get('accepted'))}",
        f"length         {first:,.1f} -> {last:,.1f} ({(last / first - 1) * 100:+.1f}%)",
        f"tokens         {tokens:,} generated",
        f"GPU energy     {wh:.0f} Wh, {wh / 1000 * args.price:.3f} {args.currency} at {args.price} {args.currency}/kWh"
        " (GPU only: a lower bound for the laptop)",
    ]
    (out_dir / "summary.txt").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines))
    print(f"\nplots in {out_dir}")


if __name__ == "__main__":
    main()
