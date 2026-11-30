"""Fill empty alt="" attributes of <img> tags from a {filename: alt} map.

Usage: uv run python tools/alt_text/apply_alt.py <map.json> <file.md> [<file.md> ...]
Only <img> tags whose src ends with a mapped filename AND whose alt is empty are changed.
See tools/alt_text/INSTRUCTIONS.md for the whole workflow.
"""
import json
import re
import sys

alts = json.load(open(sys.argv[1], encoding="utf-8"))
for v in alts.values():
    assert '"' not in v, v

for path in sys.argv[2:]:
    text = open(path, "rb").read().decode("utf-8")
    count = 0

    def fix(m):
        global count
        tag = m.group(0)
        src = re.search(r'src="([^"]+)"', tag)
        if not src or 'alt=""' not in tag:
            return tag
        name = src.group(1).rsplit("/", 1)[-1]
        if name not in alts:
            return tag
        count += 1
        return tag.replace('alt=""', 'alt="' + alts[name] + '"', 1)

    text = re.sub(r"<img\b[^>]*>", fix, text)
    open(path, "wb").write(text.encode("utf-8"))
    print(f"{count:3d} {path}")
