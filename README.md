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
static-site egg). Its web root is `/www`. The server has no Git repository configured, so the
files there were uploaded by hand. To publish, upload `index.html`, `assets/` and `research/` into
`/www` through the panel's file manager (or SFTP), keeping the folder structure. No restart is needed
for static files.
