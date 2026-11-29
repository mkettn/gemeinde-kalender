#!/bin/bash
# Usage: build.sh <byzantine-cal binary> [year...]   (default: this year and the next)
# Writes the website to site/<old|new>/<de|en>/fasting-<year>.{html,ics} and site/index.html.
set -euo pipefail
cd "$(dirname "$0")"
bin=$1; shift
years=("$@")
[ ${#years[@]} -gt 0 ] || years=($(date +%Y) $(($(date +%Y) + 1)))
rm -rf site && mkdir site
cp style.css site/
declare -A langs=([de]=de_DE [en]=en_US)
declare -A flags=([old]=--old [new]=)
for y in "${years[@]}"; do
  for style in old new; do
    for l in de en; do
      # shellcheck disable=SC2086
      "$bin" -q --year="$y" ${flags[$style]} --lang="${langs[$l]}" --output-dir="site/$style/$l" project.yaml
    done
  done
done
{
  cat <<'HTML'
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Gemeinde-Kalender</title>
<link rel="stylesheet" href="style.css">
</head>
<body>
<h1>Gemeinde-Kalender</h1>
<h2>Fastenkalender / Fasting calendar</h2>
<table>
<tr><th></th><th>Deutsch</th><th>English</th></tr>
HTML
  for y in "${years[@]}"; do
    for style in old new; do
      label=$([ $style = old ] && echo "Alter Stil / Old calendar" || echo "Neuer Stil / New calendar")
      echo "<tr><td>$y &ndash; $label</td>"
      for l in de en; do
        echo "<td><a href=\"$style/$l/fasting-$y.html\">HTML</a> &middot; <a href=\"$style/$l/fasting-$y.ics\">iCal</a></td>"
      done
      echo "</tr>"
    done
  done
  echo "</table></body></html>"
} > site/index.html
