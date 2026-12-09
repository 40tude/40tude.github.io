"""Normalize heading separators in a Jekyll article, in place.

Usage: uv run python .claude/skills/refresh-article/scripts/separators.py <article.md>

* Before each `##`: 4 blank lines, then 3 `<!-- ### -->` lines.
* Before each `###`: 2 blank lines, then 1 `<!-- ### -->` line.
* Before each `####` and deeper: 2 blank lines, then 1 `<!-- --- -->` line.
* Adds `{: .no_toc }` under `###` and deeper, and a blank line after the heading block.
* Idempotent: existing separators and blank lines before a heading are replaced.
* Headings inside code fences (also commented-out fences `<!-- ``` `) are ignored.
"""
import re
import sys

H = "<!-- " + "#" * 70 + " -->"
D = "<!-- " + "-" * 70 + " -->"
FENCE = re.compile(r"^\s*(<!--\s*)?```")
HEADING = re.compile(r"^(#{2,6}) ")


def main(path: str) -> None:
    lines = open(path, encoding="utf-8").read().split("\n")
    end = lines.index("---", 1) + 1  # skip front matter
    out, fence, i = lines[:end], False, end
    while i < len(lines):
        ln = lines[i]
        if FENCE.match(ln):
            fence = not fence
        m = None if fence else HEADING.match(ln)
        if not m:
            out.append(ln)
            i += 1
            continue
        lvl = len(m.group(1))
        while out and (out[-1].strip() == "" or out[-1] in (H, D)):
            out.pop()
        if lvl == 2:
            out += ["", "", "", "", H, H, H]
        elif lvl == 3:
            out += ["", "", H]
        else:
            out += ["", "", D]
        out.append(ln)
        nxt = lines[i + 1] if i + 1 < len(lines) else ""
        if lvl >= 3 and not nxt.startswith("{: .no_toc"):
            out.append("{: .no_toc }")
        if nxt.startswith("{: .no_toc"):
            out.append(nxt)
            i += 1
            nxt = lines[i + 1] if i + 1 < len(lines) else ""
        if nxt.strip() != "":
            out.append("")
        i += 1
    open(path, "w", encoding="utf-8", newline="\n").write("\n".join(out))


if __name__ == "__main__":
    main(sys.argv[1])
