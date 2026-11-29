# Gemeinde-Kalender

Fasting calendar of the parish, generated with [byzantine-cal](https://github.com/mkettn/byzantine-cal)
and published with GitHub Pages: old and new calendar, German and English, as HTML and iCalendar.

- `entries/` the fasting rules (`fasting.de.yaml`, `fasting.en.yaml`; later items win on a day)
- `project.yaml` the byzantine-cal project file, `tpl/` and `lang/` our templates and texts
- `build.sh` generates the site into `site/`, `.github/workflows/pages.yml` builds and deploys it

Locally: install a byzantine-cal release (see its README, extract to /usr/local), then `./build.sh byzantine-cal`.

Known limitation: the feast-day exceptions in the Apostles' Fast (24.06, 28.06) are also set in years
where the fast is shorter than that (new calendar, very late Pascha).
