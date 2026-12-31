#!/bin/sh
# Builds the whole site into site/<style>/<lang>/<year>/: old and new calendar, German and English, for last year,
# this year and next year, and the feeds. Needs byzantine-cal (a release with -D), pandoc and TeX Live, see README.md.
# YEAR=2027 ./build.sh takes 2027 as "this year" instead of the current one.
set -e
cd "$(dirname "$0")"
this="${YEAR:-$(date +%Y)}"
# The year switch of the pages: last, this and next year.
years="-D LAST_YEAR=$((this - 1)) -D THIS_YEAR=$this -D NEXT_YEAR=$((this + 1))"

rm -rf site && mkdir site && sed "s/THIS_YEAR/$this/" index.html > site/index.html

# After byzantine-cal: the pages of the saints (pages.sh) and the booklet of one output directory, then the temporary
# files go. pandoc only makes LaTeX of the Markdown (summary and saints), latex/booklet.tex is the document.
finish() {
  sh "$1"/pages.sh
  pandoc -f markdown -t latex --top-level-division=chapter "$1"/summary.md -o "$1"/summary.tex
  pandoc -f markdown -t latex --top-level-division=chapter "$1"/saints.md -o "$1"/saints.tex
  TEXINPUTS="$1": pdflatex -interaction=nonstopmode -halt-on-error -output-directory="$1" -jobname=booklet latex/booklet.tex > "$1"/booklet.log || { tail -30 "$1"/booklet.log; exit 1; }
  rm -r "$1"/pages.sh "$1"/summary.md "$1"/saints.md "$1"/summary.tex "$1"/saints.tex "$1"/meta.tex "$1"/half-1 "$1"/half-2 "$1"/booklet.log "$1"/booklet.aux "$1"/booklet.out
}

# One year, each variant: the fasting overview of the booklet (the halves of the year), then the site, then finish.
build_year() {
  year="$1"
  byzantine-cal --year="$year" --old --lang=de_DE --range=01.01..30.06 --output-dir=site/old/de/"$year"/half-1 fasting.yaml
  byzantine-cal --year="$year" --old --lang=de_DE --range=01.07..31.12 --output-dir=site/old/de/"$year"/half-2 fasting.yaml
  byzantine-cal --year="$year" --old --lang=de_DE $years --output-dir=site/old/de/"$year" project.yaml
  finish site/old/de/"$year"
  byzantine-cal --year="$year" --old --lang=en_US --range=01.01..30.06 --output-dir=site/old/en/"$year"/half-1 fasting.yaml
  byzantine-cal --year="$year" --old --lang=en_US --range=01.07..31.12 --output-dir=site/old/en/"$year"/half-2 fasting.yaml
  byzantine-cal --year="$year" --old --lang=en_US $years --output-dir=site/old/en/"$year" project.yaml
  finish site/old/en/"$year"
  byzantine-cal --year="$year" --lang=de_DE --range=01.01..30.06 --output-dir=site/new/de/"$year"/half-1 fasting.yaml
  byzantine-cal --year="$year" --lang=de_DE --range=01.07..31.12 --output-dir=site/new/de/"$year"/half-2 fasting.yaml
  byzantine-cal --year="$year" --lang=de_DE $years --output-dir=site/new/de/"$year" project.yaml
  finish site/new/de/"$year"
  byzantine-cal --year="$year" --lang=en_US --range=01.01..30.06 --output-dir=site/new/en/"$year"/half-1 fasting.yaml
  byzantine-cal --year="$year" --lang=en_US --range=01.07..31.12 --output-dir=site/new/en/"$year"/half-2 fasting.yaml
  byzantine-cal --year="$year" --lang=en_US $years --output-dir=site/new/en/"$year" project.yaml
  finish site/new/en/"$year"
}
build_year $((this - 1))
build_year "$this"
build_year $((this + 1))

# The feeds, next to the years (site/<style>/<lang>/feed.atom): the last 7 days (from 1 January at the start of a year).
start="$(date -d '-6 days' +%d.%m)"
[ "$(date -d '-6 days' +%Y)" = "$this" ] || start=01.01
range="$start..$(date +%d.%m)"
byzantine-cal --year="$this" --old --lang=de_DE --range="$range" --output-dir=site/old/de feed.yaml
byzantine-cal --year="$this" --old --lang=en_US --range="$range" --output-dir=site/old/en feed.yaml
byzantine-cal --year="$this" --lang=de_DE --range="$range" --output-dir=site/new/de feed.yaml
byzantine-cal --year="$this" --lang=en_US --range="$range" --output-dir=site/new/en feed.yaml
