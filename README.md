# Gemeinde-Kalender

Fasting calendar of the parish for the current year (old and new calendar, German and English, switchable), generated with
[byzantine-cal](https://github.com/mkettn/byzantine-cal) and published with GitHub Pages
as one HTML page with a grid of all months, plus an iCalendar file.

- `entries/de/` and `entries/en/`: the entries, one file per language in each folder, with the same name (the `lang` field in the header selects the language, not the folder), `lang/` the texts. byzantine-cal runs once per calendar style and language, for last year, this year and next year, into `site/<year>/<style>/<lang>/` (e.g. `site/2026/old/de/`; every page has a year switch, `-D LAST_YEAR=... -D THIS_YEAR=... -D NEXT_YEAR=...` tells the templates the years); an entry with a description gets its own page (`site/<year>/<style>/<lang>/<file name>.html`): byzantine-cal (`files` backend, `tpl/pages.sh.inja`) writes a script with one pandoc call per `.md` file, which `build.sh` runs after byzantine-cal. The root `index.html` lists the four (this year) and forwards to the old calendar in the language of the browser
- `entries/<lang>/fasting.yaml` the fasting rules (later items win on a day)
- `entries/<lang>/feasts.yaml`, `entries/<lang>/*.md` saints and events: they are listed in `entries.html`, and a day with one is a link in the calendar. Add yours there (see byzantine-cal `docs/entries.md`); `type: saint` or `type: event` puts them in the list
- `project.yaml` the byzantine-cal project file, `tpl/` the templates (`nav.html.inja` is the navigation bar, included by the pages with `{% include "nav.html.inja" %}`), `lang/` the texts
- `pandoc/entry.html` is the pandoc template of the page of a saint, `tpl/` has only byzantine-cal templates (`*.inja`). The booklet `site/<year>/<style>/<lang>/booklet.pdf` (A5) is a LaTeX document, `latex/booklet.tex` (preamble, layout, title page, the two images of the fasting overview). byzantine-cal writes its texts: `tpl/meta.tex.inja` (the names of the parts), `tpl/summary.md.inja` (a calendar summary per month, Markdown) and `tpl/saints.md.inja` (`files` backend, `sort: date`: the text of every Markdown entry by date, with `read_file_content(path, 1)` for headings one level down). `build.sh` lets pandoc make LaTeX of the two Markdown files (`pandoc -t latex`, nothing else), and runs pdfLaTeX. The two images of the fasting overview are TikZ pictures (`tpl/fasting.tex.inja`, run twice with `--range` through `fasting.yaml`), and `latex/booklet.tex` includes them. Locally it needs pandoc and TeX Live (`texlive-latex-extra`, `texlive-pictures`, `texlive-lang-german`, see the workflow)
- `feed.yaml` and `tpl/feed.atom.inja`: the Atom feed `site/<style>/<lang>/feed.atom` (next to the year folders, it is not repeated per year) with the saints and feasts of the last 7 days, one item per day. It is its own project file because `--range` limits a whole run. The workflow runs every day (cron) to move the window
- `.github/workflows/pages.yml` installs the byzantine-cal release and the tools, runs `build.sh` and deploys `site/`

Locally, with a byzantine-cal release installed in `/usr/local` (and pandoc and TeX Live, see the workflow): `./build.sh` builds the whole site into `site/` (`YEAR=2027 ./build.sh` takes another year as "this year"; it needs a byzantine-cal with `-D`, newer than v0.6.0).

Known limitation: the feast-day exceptions in the Apostles' Fast (24.06, 28.06) are also set in years
where the fast is shorter than that (new calendar, very late Pascha).
