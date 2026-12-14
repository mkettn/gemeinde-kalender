# Gemeinde-Kalender

Fasting calendar of the parish for the current year (old and new calendar, German and English, switchable), generated with
[byzantine-cal](https://github.com/mkettn/byzantine-cal) and published with GitHub Pages
as one HTML page with a grid of all months, plus an iCalendar file.

- `entries/de/` and `entries/en/`: the entries, one file per language in each folder, with the same name (the `lang` field in the header selects the language, not the folder), `lang/` the texts. byzantine-cal runs once per calendar style and language, into `site/old/de`, `site/old/en`, `site/new/de` and `site/new/en`; an entry with a description gets its own page (`site/<style>/<lang>/<file name>.html`): byzantine-cal (`files` backend, `tpl/pages.sh.inja`) writes a script with one pandoc call per `.md` file, which byzantine-cal runs itself (`postprocess`, only with `--allow-run`). The root `index.html` lists the four and forwards to the old calendar in the language of the browser
- `entries/<lang>/fasting.yaml` the fasting rules (later items win on a day)
- `entries/<lang>/feasts.yaml`, `entries/<lang>/*.md` saints and events: they are listed in `entries.html`, and a day with one is a link in the calendar. Add yours there (see byzantine-cal `docs/entries.md`); `type: saint` or `type: event` puts them in the list
- `project.yaml` the byzantine-cal project file, `tpl/` the templates (`nav.html.inja` is the navigation bar, included by the pages with `{% include "nav.html.inja" %}`), `lang/` the texts
- `pandoc/`: everything that pandoc reads, `tpl/` has only byzantine-cal templates (`*.inja`). `pandoc/entry.html` is the page of a saint, `pandoc/booklet.yaml` (its options) and `pandoc/booklet.tex` (LaTeX preamble) the booklet. The booklet `site/<style>/<lang>/booklet.pdf` (A5) starts with a colour-coded fasting overview (two SVG images of six months each, `tpl/fasting-1.svg.inja` and `tpl/fasting-2.svg.inja` with the shared `tpl/fasting-months.inc.inja`; pandoc converts them with `rsvg-convert`, package `librsvg2-bin`), then has a calendar summary per month (`tpl/booklet.md.inja`, pure Markdown, `calendar` backend) followed by one section per saint: `tpl/saints.md.inja` (`files` backend, `sort: date`) writes the text of every Markdown entry with `read_file_content()`, and the `postprocess` command in `project.yaml` shifts its headings one level down and lets pandoc (pdfLaTeX) make the PDF. Locally it needs pandoc and TeX Live (`texlive-latex-extra`, `texlive-lang-german`, see the workflow)
- `feed.yaml` and `tpl/feed.atom.inja`: the Atom feed `site/<style>/<lang>/feed.atom` with the saints and feasts of the last 7 days, one item per day. It is its own project file because `--range` limits a whole run. The workflow runs every day (cron) to move the window
- `.github/workflows/pages.yml` installs the byzantine-cal release, runs it for all four and deploys `site/`

Locally, with a byzantine-cal release installed in `/usr/local`:
`byzantine-cal --allow-run --year=2026 --old --lang=de_DE --output-dir=site/old/de project.yaml`. The same with `--lang=en_US`, and without `--old` for the new calendar.
For the new calendar leave out `--old`.

Known limitation: the feast-day exceptions in the Apostles' Fast (24.06, 28.06) are also set in years
where the fast is shorter than that (new calendar, very late Pascha).
