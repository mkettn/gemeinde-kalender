#!/usr/bin/env python3
"""Concatenate Markdown entry files into one Markdown text for the booklet.

usage: saints.py HEADING FILE.md...

Each file is "YAML header + body". The header's `name` becomes a `##` heading,
the body follows, its own headings moved one level down. The files are sorted by
the first date in their `days` list. Everything is written to stdout.
"""
import re
import sys

import yaml


def split(path):
    text = open(path, encoding="utf-8").read()
    m = re.match(r"---\n(.*?)\n---\n(.*)", text, re.S)
    return yaml.safe_load(m.group(1)), m.group(2).strip()


def first_date(header):
    for day in header.get("days", []):
        key = next(iter(day)) if isinstance(day, dict) else day
        d, mo = str(key).split(".")[:2]
        return int(mo), int(d)
    return 13, 1


heading, paths = sys.argv[1], sys.argv[2:]
entries = sorted((split(p) for p in paths), key=lambda e: first_date(e[0]))
print(f"# {heading}\n")
for header, body in entries:
    body = re.sub(r"^(#+) ", r"#\1 ", body, flags=re.M)
    print(f"## {header['name']}\n\n{body}\n")
