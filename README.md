# endurer.tech

The company website of Endurer Technologies, served on endurer.tech, endurer.nl and endurer.net.
Plain static files: no build step, no dependencies.

```
index.html                              home page (inline styles and scripts)
assets/site.css, assets/site.js         styles and mobile menu for the inner pages
research/index.html                     /research/ — list of papers
research/who-checks-the-ai/index.html   /research/who-checks-the-ai/ — paper page
research/who-checks-the-ai/who-checks-the-ai.pdf
```

All links between pages are relative, so the site works from any static host that serves
`index.html` for a folder (nginx `index index.html`).

## Preview locally

```sh
nice python3 -m http.server 8080
# open http://localhost:8080/
```

## Publish the final paper

"Who checks the AI?" is published as a **draft**: the paper page, the /research/ listing and the
card on the home page carry a small "Draft" marker. When the paper is final:

1. **Replace the PDF.** Copy the final PDF over `research/who-checks-the-ai/who-checks-the-ai.pdf`
   (keep the file name, so every link keeps working).
2. **Remove the draft marker.** Delete every line that contains `data-draft`:

   ```sh
   grep -rn 'data-draft' --include='*.html' .    # 4 lines: home card, listing, paper page badge and note
   sed -i '/data-draft/d' index.html research/index.html research/who-checks-the-ai/index.html
   ```

   If the final abstract or numbers changed, update the abstract and key points in
   `research/who-checks-the-ai/index.html` and the summaries in `research/index.html` and `index.html`.

The `.draft-badge` and `.draft-note` styles can stay; they are unused once the markers are gone.

## Add another paper

Copy `research/who-checks-the-ai/` to a new folder, edit its `index.html`, and add an `<li>` with a
`paper-card` to `research/index.html`.

## Deploy

The site runs on the "Endurer - Endurer.tech .net .nl" server on the Endurer Hosting panel (nginx
static-site egg) in release mode: on every start it downloads `endurer-site.tar.gz` from the newest
GitHub release of this repository, empties its web root `/www` and unpacks the archive there.

To publish:

1. Merge to `main` and push.
2. On `main`, run `scripts/release.sh vX.Y.Z` (the next version). It packs `index.html`, `assets/`
   and `research/` (never `README.md` or `scripts/`) and creates the GitHub release.
3. Restart the server in the panel. endurer.tech, .nl, .net and .org serve the new release.

To roll back, delete the bad release on GitHub (the server then takes the previous one) or set the
server's `GIT_RELEASE_VERSION` to an older tag, and restart.
