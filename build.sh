#!/bin/sh
# Builds the whole site into site/: old and new calendar, German and English, the feeds.
# Needs byzantine-cal (a release), pandoc, rsvg-convert and TeX Live, see README.md.
# YEAR=2027 ./build.sh builds another year than the current one.
set -e
cd "$(dirname "$0")"
year="${YEAR:-$(date +%Y)}"

rm -rf site && mkdir site && cp index.html site/

# After byzantine-cal: the pages of the saints (pages.sh) and the booklet of one output directory, then the temporary
# files go. pandoc only makes LaTeX of the Markdown (summary and saints), latex/booklet.tex is the document.
finish() {
  sh "$1"/pages.sh
  pandoc -f markdown -t latex --top-level-division=chapter "$1"/summary.md -o "$1"/summary.tex
  pandoc -f markdown -t latex --top-level-division=chapter "$1"/saints.md -o "$1"/saints.tex
  rsvg-convert -f pdf -o "$1"/half-1/fasting.pdf "$1"/half-1/fasting.svg
  rsvg-convert -f pdf -o "$1"/half-2/fasting.pdf "$1"/half-2/fasting.svg
  TEXINPUTS="$1": pdflatex -interaction=nonstopmode -halt-on-error -output-directory="$1" -jobname=booklet latex/booklet.tex > "$1"/booklet.log || { tail -30 "$1"/booklet.log; exit 1; }
  rm -r "$1"/pages.sh "$1"/summary.md "$1"/saints.md "$1"/summary.tex "$1"/saints.tex "$1"/meta.tex "$1"/half-1 "$1"/half-2 "$1"/booklet.log "$1"/booklet.aux "$1"/booklet.out
}

# Each variant: the fasting overview of the booklet (the halves of the year), then the site, then finish.
byzantine-cal --year="$year" --old --lang=de_DE --range=01.01..30.06 --output-dir=site/old/de/half-1 fasting.yaml
byzantine-cal --year="$year" --old --lang=de_DE --range=01.07..31.12 --output-dir=site/old/de/half-2 fasting.yaml
byzantine-cal --year="$year" --old --lang=de_DE --output-dir=site/old/de project.yaml
finish site/old/de
byzantine-cal --year="$year" --old --lang=en_US --range=01.01..30.06 --output-dir=site/old/en/half-1 fasting.yaml
byzantine-cal --year="$year" --old --lang=en_US --range=01.07..31.12 --output-dir=site/old/en/half-2 fasting.yaml
byzantine-cal --year="$year" --old --lang=en_US --output-dir=site/old/en project.yaml
finish site/old/en
byzantine-cal --year="$year" --lang=de_DE --range=01.01..30.06 --output-dir=site/new/de/half-1 fasting.yaml
byzantine-cal --year="$year" --lang=de_DE --range=01.07..31.12 --output-dir=site/new/de/half-2 fasting.yaml
byzantine-cal --year="$year" --lang=de_DE --output-dir=site/new/de project.yaml
finish site/new/de
byzantine-cal --year="$year" --lang=en_US --range=01.01..30.06 --output-dir=site/new/en/half-1 fasting.yaml
byzantine-cal --year="$year" --lang=en_US --range=01.07..31.12 --output-dir=site/new/en/half-2 fasting.yaml
byzantine-cal --year="$year" --lang=en_US --output-dir=site/new/en project.yaml
finish site/new/en

# The feeds: the last 7 days (from 1 January at the start of a year).
start="$(date -d '-6 days' +%d.%m)"
[ "$(date -d '-6 days' +%Y)" = "$year" ] || start=01.01
range="$start..$(date +%d.%m)"
byzantine-cal --year="$year" --old --lang=de_DE --range="$range" --output-dir=site/old/de feed.yaml
byzantine-cal --year="$year" --old --lang=en_US --range="$range" --output-dir=site/old/en feed.yaml
byzantine-cal --year="$year" --lang=de_DE --range="$range" --output-dir=site/new/de feed.yaml
byzantine-cal --year="$year" --lang=en_US --range="$range" --output-dir=site/new/en feed.yaml
