"""Overnight loop: a local model improves a TSP solver, one attempt at a time.

    uv run loop.py --iterations 10          # short test run
    uv run loop.py --hours 8                # the night
    uv run loop.py --resume <run folder>    # continue a run after a stop

Each iteration:
  1. build a fresh prompt: problem + current best code + its score + the last attempts,
  2. ask Ollama (HTTP API, no agent, no tools) for a new version of the code,
  3. save it, run it in a subprocess with a timeout (evaluate.py), measure the tour,
  4. keep it if it is valid and shorter, otherwise reject it,
  5. log one human-readable line and one JSON line.

Why not Claude Code with the local model? Claude Code sends ~26k tokens of
system prompt and tool definitions before our first word, and the context
fills up after a few turns. Here the script does what the agent did (save,
run, measure, decide) and the model only writes code. Every iteration starts
from a fresh, short prompt: nothing to compact, nothing to saturate.

Standard library only (urllib for the API), so `uv run loop.py` needs no setup.
"""

import argparse
import csv
import json
import re
import shutil
import signal
import subprocess
import threading
import time
import urllib.error
import urllib.request
from datetime import datetime
from pathlib import Path

from evaluate import TIME_LIMIT, evaluate
from tsp_common import load_cities

HERE = Path(__file__).resolve().parent
SEED_SOLVER = HERE / "seed_solver.py"
# Where each run gets its folder. In the blog repository, <article>/raw_assets
# exists and is git-ignored: the runs go there, out of the published assets.
# Anywhere else (a reader who downloaded this folder), they go in ./runs.
_RAW_ASSETS = HERE.parents[1] / "raw_assets"
RUNS_ROOT = _RAW_ASSETS / "tsp_runs" if _RAW_ASSETS.is_dir() else HERE / "runs"

# 127.0.0.1, never localhost: on Windows localhost tries ::1 first, Ollama only
# listens on IPv4, and every request would lose ~2 s before falling back.
OLLAMA = "http://127.0.0.1:11434"

SYSTEM_PROMPT = (
    "You are an expert in combinatorial optimization and Python. "
    "You improve a Traveling Salesman Problem solver step by step. "
    "Answer with one or two sentences describing your idea, then the complete Python file "
    "in a single ```python code block."
)

PROMPT_TEMPLATE = """## Problem
Write `solve(cities)` in Python. `cities` is a list of {n} (x, y) float tuples in a 1000 x 1000 square.
Return the visiting order: a list of {n} int indices, each city exactly once. The tour is closed
(it goes back to the first city). Goal: the shortest total Euclidean length.

## Rules
- Python standard library only (no numpy, no scipy).
- solve() must return within {limit:.0f} seconds, otherwise the attempt is rejected.
  Record t0 = time.perf_counter() at the start of solve(). Every loop that can run long
  (restarts, improvement passes, annealing steps) must check the elapsed time and return
  the best tour found so far once it exceeds {budget:.0f} seconds. Checking only the outer loop
  is not enough: one local search pass can take 10 s or more in pure Python, so pass the
  deadline to helper functions and check it inside their loops too.
- No file, network or subprocess access. No need to print anything.
- Return the complete file (imports, helpers and solve), not a diff.

## Current best: length {best_length:,.1f}, solve() took {best_seconds:.1f} s
```python
{best_code}
```

## Last attempts (oldest first)
{history}

## Task
Improve the current best. The current best already uses {best_seconds:.1f} s of the {limit:.0f} s:
anything you add must fit in the remaining time. Do not resubmit an idea that failed above
unless you fix the cause of the failure. Explain your idea in one or two sentences,
then give the complete file.
"""


# ----------------------------------------------------------------------- helpers

def now() -> str:
    return datetime.now().strftime("%H:%M:%S")


def ask_ollama(model: str, prompt: str, options: dict) -> dict:
    """One non-streaming /api/generate call. Returns the JSON answer."""
    body = {
        "model": model,
        "system": SYSTEM_PROMPT,
        "prompt": prompt,
        "stream": False,  # one JSON object at the end: simpler, and we wait anyway
        "keep_alive": "30m",  # keep the model in VRAM between iterations
        "options": options,
    }
    req = urllib.request.Request(f"{OLLAMA}/api/generate", data=json.dumps(body).encode("utf-8"),
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=900) as resp:
        return json.loads(resp.read().decode("utf-8"))


CODE_BLOCK = re.compile(r"```(?:python|py)?[ \t]*\r?\n(.*?)```", re.DOTALL)


def extract_code(text: str) -> tuple[str | None, str]:
    """Return (code, idea). Code = the last fenced block defining solve();
    idea = the prose before the first block, shortened for the log."""
    blocks = [b for b in CODE_BLOCK.findall(text) if "def solve" in b]
    idea = text.split("```", 1)[0].strip().replace("\n", " ")
    idea = re.sub(r"\s+", " ", idea)[:300]
    return (blocks[-1].strip() + "\n" if blocks else None), idea


def same_length(a: float, b: float) -> bool:
    return abs(a - b) < 1e-6


def format_history(history: list[dict]) -> str:
    """Short summary of recent attempts, so the model does not repeat a failed idea."""
    if not history:
        return "(none yet)"
    lines = []
    for h in history:
        if h["status"] == "ok":
            if h["accepted"]:
                verdict = "accepted, new best"
            elif same_length(h["length"], h["best"]):
                # Seen in test runs: a new phase added after a phase that already uses
                # the whole time budget never runs. Tell the model where to look.
                verdict = ("rejected: exactly the same length as the best, the change had no effect "
                           "(did the new part get any time to run?)")
            else:
                verdict = "rejected: longer than the best"
            outcome = f"length {h['length']:,.1f} in {h['seconds']:.1f} s, {verdict}"
        else:
            # The last line of a traceback is usually enough to understand it.
            error = (h.get("error") or "").strip().splitlines()
            outcome = f"{h['status']}: {error[-1][:200] if error else '?'}"
        idea = f" Idea: {h['idea'][:150]}" if h.get("idea") else ""
        lines.append(f"- #{h['iter']}: {outcome}.{idea}")
    return "\n".join(lines)


class PowerSampler(threading.Thread):
    """Reads the GPU power draw every few seconds into power.csv.

    Only the GPU is measured (the CPU, screen and SSD also draw power), so the
    cost computed from it is a lower bound for the whole laptop.
    """

    def __init__(self, path: Path, period: float = 5.0):
        super().__init__(daemon=True)
        self.path, self.period = path, period
        self.stop_event = threading.Event()
        self.available = shutil.which("nvidia-smi") is not None

    def run(self) -> None:
        if not self.available:
            return
        new_file = not self.path.exists()
        with open(self.path, "a", newline="", encoding="utf-8") as f:
            writer = csv.writer(f)
            if new_file:
                writer.writerow(["unix_time", "watts"])
            while not self.stop_event.is_set():
                try:
                    out = subprocess.run(
                        ["nvidia-smi", "--query-gpu=power.draw", "--format=csv,noheader,nounits"],
                        capture_output=True, text=True, timeout=10).stdout.strip()
                    writer.writerow([f"{time.time():.1f}", float(out.splitlines()[0])])
                    f.flush()
                except (subprocess.SubprocessError, ValueError, IndexError):
                    pass  # one missing sample is not worth stopping the night
                self.stop_event.wait(self.period)


def energy_wh(power_csv: Path) -> float:
    """Integrate the power samples (trapezoids) into watt-hours."""
    if not power_csv.exists():
        return 0.0
    with open(power_csv, encoding="utf-8") as f:
        rows = [(float(r["unix_time"]), float(r["watts"])) for r in csv.DictReader(f)]
    joules = 0.0
    for (t1, w1), (t2, w2) in zip(rows, rows[1:]):
        if t2 - t1 < 60:  # a gap means the run was stopped and resumed: do not count it
            joules += (w1 + w2) / 2 * (t2 - t1)
    return joules / 3600


# ----------------------------------------------------------------------- main

def main() -> None:
    parser = argparse.ArgumentParser(description="Overnight TSP improvement loop with a local model.")
    parser.add_argument("--model", default="gemma4:e4b")
    parser.add_argument("--iterations", type=int, help="stop after this many model calls")
    parser.add_argument("--hours", type=float, help="stop after this many hours")
    parser.add_argument("--resume", type=Path, help="run folder to continue")
    parser.add_argument("--runs-dir", type=Path, default=RUNS_ROOT, help=f"parent of the run folders (default {RUNS_ROOT})")
    parser.add_argument("--history", type=int, default=8, help="attempts shown in the prompt")
    parser.add_argument("--temperature", type=float, default=0.8)
    # The default context is only 4k tokens on an 8 GB GPU; best code + history can exceed it.
    parser.add_argument("--num-ctx", type=int, default=16384)
    # Cap on generated tokens (thinking included): a runaway answer costs at most ~1 min.
    parser.add_argument("--num-predict", type=int, default=6000)
    args = parser.parse_args()

    cities = load_cities()
    options = {"num_ctx": args.num_ctx, "num_predict": args.num_predict, "temperature": args.temperature}

    # --------------------------------------------------------------- run folder
    if args.resume:
        run_dir = args.resume.resolve()
        records = [json.loads(line) for line in (run_dir / "log.jsonl").read_text(encoding="utf-8").splitlines() if line]
    else:
        run_dir = args.runs_dir / datetime.now().strftime("%Y%m%d_%H%M%S")
        (run_dir / "attempts").mkdir(parents=True)
        records = []
        (run_dir / "config.json").write_text(json.dumps(
            {"model": args.model, "options": options, "time_limit": TIME_LIMIT, "history": args.history,
             "cities": len(cities), "system_prompt": SYSTEM_PROMPT, "prompt_template": PROMPT_TEMPLATE},
            indent=2), encoding="utf-8")

    log_txt = open(run_dir / "log.txt", "a", encoding="utf-8")
    log_jsonl = open(run_dir / "log.jsonl", "a", encoding="utf-8")

    def log(record: dict, line: str) -> None:
        print(line, flush=True)
        log_txt.write(line + "\n")
        log_txt.flush()
        log_jsonl.write(json.dumps(record) + "\n")
        log_jsonl.flush()  # flushed every time: a crash at 4 am must not lose the night

    # --------------------------------------------------------------- iteration 0
    # The starting point is the trivial solver (cities in file order), so the
    # curve shows the whole journey, not just the end.
    if not records:
        shutil.copy(SEED_SOLVER, run_dir / "attempts" / "0000.py")
        r = evaluate(run_dir / "attempts" / "0000.py")
        if r["status"] != "ok":
            raise SystemExit(f"the seed solver fails: {r}")
        (run_dir / "attempts" / "0000.tour.json").write_text(json.dumps(r["tour"]), encoding="utf-8")
        shutil.copy(SEED_SOLVER, run_dir / "best.py")
        record = {"iter": 0, "time": time.time(), "status": "ok", "accepted": True, "length": r["length"],
                  "seconds": r["seconds"], "best": r["length"], "idea": "seed: cities in file order"}
        records.append(record)
        log(record, f"{now()} | iter 000 | length {r['length']:,.0f} | seed solver (file order)")

    start_length = records[0]["length"]
    best = max((r for r in records if r.get("accepted")), key=lambda r: r["iter"])
    best_length, best_seconds = best["length"], best["seconds"]
    best_code = (run_dir / "best.py").read_text(encoding="utf-8")
    iteration = records[-1]["iter"]

    # --------------------------------------------------------------- stop handling
    stop = {"requested": False}

    def on_ctrl_c(signum, frame):  # noqa: ARG001
        if stop["requested"]:
            raise KeyboardInterrupt  # second Ctrl+C: leave now
        stop["requested"] = True
        print(f"\n{now()} | Ctrl+C: stopping after this iteration (press again to stop now)", flush=True)

    signal.signal(signal.SIGINT, on_ctrl_c)
    deadline = time.time() + args.hours * 3600 if args.hours else None
    calls = 0

    sampler = PowerSampler(run_dir / "power.csv")
    sampler.start()
    started = time.time()
    print(f"{now()} | run folder {run_dir}\n{now()} | model {args.model}, best so far {best_length:,.0f}", flush=True)

    # --------------------------------------------------------------- the loop
    try:
        while not stop["requested"]:
            if args.iterations is not None and calls >= args.iterations:
                break
            if deadline and time.time() >= deadline:
                break
            iteration += 1
            calls += 1
            tag = f"{iteration:04d}"

            prompt = PROMPT_TEMPLATE.format(
                n=len(cities), limit=TIME_LIMIT, budget=TIME_LIMIT - 5, best_length=best_length,
                best_seconds=best_seconds, best_code=best_code.strip(),
                history=format_history(records[1:][-args.history:]))

            # 1-2. ask the model
            t0 = time.time()
            try:
                answer = ask_ollama(args.model, prompt, options)
            except (urllib.error.URLError, TimeoutError, ConnectionError) as e:
                # Ollama restarting, driver hiccup...: wait and try again rather than die.
                record = {"iter": iteration, "time": time.time(), "status": "api_error", "accepted": False,
                          "error": str(e), "best": best_length}
                records.append(record)
                log(record, f"{now()} | iter {tag[1:]} | API error: {e} (retry in 30 s)")
                time.sleep(30)
                continue
            gen_seconds = time.time() - t0

            text = answer.get("response", "")
            (run_dir / "attempts" / f"{tag}.response.md").write_text(
                f"<!-- thinking -->\n{answer.get('thinking', '')}\n\n<!-- response -->\n{text}\n", encoding="utf-8")
            code, idea = extract_code(text)
            stats = {"eval_count": answer.get("eval_count"), "prompt_eval_count": answer.get("prompt_eval_count"),
                     "gen_seconds": round(gen_seconds, 1), "done_reason": answer.get("done_reason")}

            # 3. run and measure
            if code is None:
                truncated = answer.get("done_reason") == "length"
                r = {"status": "no_code", "error": "answer truncated (num_predict reached)" if truncated
                     else "no ```python block defining solve() in the answer"}
            elif code.strip() == best_code.strip():
                r = {"status": "no_change", "error": "the code is identical to the current best"}
            else:
                (run_dir / "attempts" / f"{tag}.py").write_text(code, encoding="utf-8")
                r = evaluate(run_dir / "attempts" / f"{tag}.py")
                if stop["requested"] and "KeyboardInterrupt" in (r.get("error") or ""):
                    # Ctrl+C reaches the child too: not the model's fault, keep it out of the history.
                    r = {"status": "interrupted", "error": "stopped by the user during the evaluation"}

            # 4. decide
            accepted = r["status"] == "ok" and r["length"] < best_length
            if accepted:
                best_length, best_seconds, best_code = r["length"], r["seconds"], code
                (run_dir / "best.py").write_text(code, encoding="utf-8")
                # The tour itself is kept only for new bests: the plots need them, not the others.
                (run_dir / "attempts" / f"{tag}.tour.json").write_text(json.dumps(r["tour"]), encoding="utf-8")

            # 5. log
            record = {"iter": iteration, "time": time.time(), "status": r["status"], "accepted": accepted,
                      "length": r.get("length"), "seconds": r.get("seconds"), "error": r.get("error"),
                      "best": best_length, "idea": idea, **stats}
            records.append(record)
            gain = (best_length / start_length - 1) * 100
            if r["status"] == "ok":
                verdict = ("NEW BEST" if accepted else
                           "rejected: same length" if same_length(r["length"], best_length) else "rejected: worse")
                what = f"length {r['length']:,.0f}"
            else:
                verdict = f"rejected: {(r.get('error') or '').strip().splitlines()[-1][:60] if r.get('error') else ''}"
                what = r["status"]
            log(record, f"{now()} | iter {tag[1:]} | {what} | best {best_length:,.0f} ({gain:+.1f}% vs start) | "
                        f"{verdict} | gen {gen_seconds:.0f} s, {stats['eval_count']} tok, "
                        f"prompt {stats['prompt_eval_count']} tok")
            if stats["prompt_eval_count"] and stats["prompt_eval_count"] > 0.9 * args.num_ctx:
                print(f"{now()} | WARNING: the prompt nearly fills num_ctx, Ollama may truncate it", flush=True)
    except KeyboardInterrupt:
        print(f"{now()} | stopped", flush=True)
    finally:
        sampler.stop_event.set()
        sampler.join(timeout=15)
        log_txt.close()
        log_jsonl.close()

    # --------------------------------------------------------------- summary
    hours = (time.time() - started) / 3600
    accepted_count = sum(1 for r in records[1:] if r.get("accepted"))
    print(f"\n{now()} | {calls} model calls in {hours:.2f} h this session, {accepted_count} improvements in total")
    print(f"{now()} | best {best_length:,.1f} ({(best_length / start_length - 1) * 100:+.1f}% vs start)")
    if sampler.available:
        print(f"{now()} | GPU energy for the whole run: {energy_wh(run_dir / 'power.csv'):.0f} Wh")
    print(f"{now()} | outputs in {run_dir}")


if __name__ == "__main__":
    main()
