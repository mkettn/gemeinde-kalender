#!/usr/bin/env python3
"""Second step after byzantine-cal: turn entry-pages.txt into one HTML page per entry.

The template entry-pages.html.inja writes the pages one after the other, each starting with a line
<!--page: name.html--> and with the description (Markdown) between <!--md--> and <!--/md-->.
This script renders the Markdown with pandoc and writes the pages next to the file.

Usage: entry_pages.py <output dir>
"""
import re
import subprocess
import sys
from pathlib import Path

out = Path(sys.argv[1])
text = (out / "entry-pages.txt").read_text(encoding="utf-8")
parts = re.split(r"<!--page: (.*?)-->\n", text)
written = set()
for name, page in zip(parts[1::2], parts[2::2]):
    if not re.fullmatch(r"[a-z0-9-]+\.html", name):
        sys.exit(f"invalid page name: {name!r}")
    if name in written:   # an entry on several days is in the file once per day
        continue
    written.add(name)

    def markdown(match):
        return subprocess.run(["pandoc", "-f", "commonmark", "-t", "html", "--wrap=none"],
                              input=match.group(1), capture_output=True, text=True,
                              check=True).stdout

    html = re.sub(r"<!--md-->\n(.*?)<!--/md-->", markdown, page, flags=re.S)
    (out / name).write_text(html, encoding="utf-8")
(out / "entry-pages.txt").unlink()
print(f"{len(written)} entry pages in {out}")
