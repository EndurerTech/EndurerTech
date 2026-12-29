# endurer.tech

The company website of Endurer Technologies, served on endurer.tech, endurer.nl and endurer.net.
Plain static files: no build step, no dependencies.

```
index.html                              home page (inline styles and scripts)
assets/site.css, assets/site.js         styles and mobile menu for the inner pages
favicon.ico, favicon.svg, apple-touch-icon.png   the icons
assets/og/*.png                         link preview pictures (scripts/og-card.sh)
research/index.html                     /research/ — list of papers
research/who-checks-the-ai/index.html   /research/who-checks-the-ai/ — paper page
research/who-checks-the-ai/who-checks-the-ai.pdf
```

The inner pages link from the site's root (`/assets/…`, `/research/…`), so a page works with and without
a slash at the end of its address. The host serves `index.html` for a folder.

## Preview locally

```sh
nice python3 -m http.server 8080
# open http://localhost:8080/
```

## Add another paper

1. Copy `research/who-checks-the-ai/` to a new folder and edit its `index.html`: the text, and in the
   `<head>` the title, description, addresses, dates and `citation_*` tags.
2. Make its link preview picture: `scripts/og-card.sh assets/og/<slug>.png "KICKER" "TITLE" "SUBTITLE" "endurer.tech/research"`.
3. Add an `<li>` with a `paper-card` to `research/index.html`.

A new version of a paper: copy the PDF over the old one (keep the file name) and update the abstract and
key points on its page.

## Deploy

The site runs on the "Endurer - Endurer.tech .net .nl" server on the Endurer Hosting panel (nginx
static-site egg) in release mode: on every start it downloads `endurer-site.tar.gz` from the newest
GitHub release of this repository, empties its web root `/www` and unpacks the archive there.

To publish:

1. Merge to `main` and push.
2. On `main`, run `scripts/release.sh vX.Y.Z` (the next version). It packs `index.html`, the icons, `assets/`
   and `research/` (never `README.md` or `scripts/`) and creates the GitHub release.
3. Restart the server in the panel. endurer.tech, .nl, .net and .org serve the new release.

To roll back, delete the bad release on GitHub (the server then takes the previous one) or set the
server's `GIT_RELEASE_VERSION` to an older tag, and restart.
