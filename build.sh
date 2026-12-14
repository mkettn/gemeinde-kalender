#!/bin/sh
# Builds the whole site into site/: old and new calendar, German and English, the feeds.
# Needs byzantine-cal (a release), pandoc, rsvg-convert and TeX Live, see README.md.
# YEAR=2027 ./build.sh builds another year than the current one.
set -e
cd "$(dirname "$0")"
year="${YEAR:-$(date +%Y)}"

rm -rf site && mkdir site && cp index.html site/

# Each variant: the fasting overview of the booklet (the halves of the year), then the site, which makes the booklet.
byzantine-cal --year="$year" --old --lang=de_DE --range=01.01..30.06 --output-dir=site/old/de/half-1 fasting.yaml
byzantine-cal --year="$year" --old --lang=de_DE --range=01.07..31.12 --output-dir=site/old/de/half-2 fasting.yaml
byzantine-cal --allow-run --year="$year" --old --lang=de_DE --output-dir=site/old/de project.yaml
byzantine-cal --year="$year" --old --lang=en_US --range=01.01..30.06 --output-dir=site/old/en/half-1 fasting.yaml
byzantine-cal --year="$year" --old --lang=en_US --range=01.07..31.12 --output-dir=site/old/en/half-2 fasting.yaml
byzantine-cal --allow-run --year="$year" --old --lang=en_US --output-dir=site/old/en project.yaml
byzantine-cal --year="$year" --lang=de_DE --range=01.01..30.06 --output-dir=site/new/de/half-1 fasting.yaml
byzantine-cal --year="$year" --lang=de_DE --range=01.07..31.12 --output-dir=site/new/de/half-2 fasting.yaml
byzantine-cal --allow-run --year="$year" --lang=de_DE --output-dir=site/new/de project.yaml
byzantine-cal --year="$year" --lang=en_US --range=01.01..30.06 --output-dir=site/new/en/half-1 fasting.yaml
byzantine-cal --year="$year" --lang=en_US --range=01.07..31.12 --output-dir=site/new/en/half-2 fasting.yaml
byzantine-cal --allow-run --year="$year" --lang=en_US --output-dir=site/new/en project.yaml

# The feeds: the last 7 days (from 1 January at the start of a year).
start="$(date -d '-6 days' +%d.%m)"
[ "$(date -d '-6 days' +%Y)" = "$year" ] || start=01.01
range="$start..$(date +%d.%m)"
byzantine-cal --year="$year" --old --lang=de_DE --range="$range" --output-dir=site/old/de feed.yaml
byzantine-cal --year="$year" --old --lang=en_US --range="$range" --output-dir=site/old/en feed.yaml
byzantine-cal --year="$year" --lang=de_DE --range="$range" --output-dir=site/new/de feed.yaml
byzantine-cal --year="$year" --lang=en_US --range="$range" --output-dir=site/new/en feed.yaml
