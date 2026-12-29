#!/usr/bin/env bash
# Publish the website as a GitHub release. The hosting server (Pterodactyl, nginx egg, release mode) downloads the
# newest release's endurer-site.tar.gz on every start, empties /www and unpacks it there.
#
#   scripts/release.sh v1.2.0        then restart the server in the panel
#
# Only the public site goes into the archive: index.html, the icons and the assets/ and research/ folders as committed on main.
# README.md, scripts/ and other repository files are never published.
set -euo pipefail
TAG="${1:-}"
[[ "$TAG" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "usage: $0 vX.Y.Z" >&2; exit 1; }
cd "$(dirname "$0")/.."
[[ "$(git branch --show-current)" == main ]] || { echo "release from main only" >&2; exit 1; }
[[ -z "$(git status --porcelain)" ]] || { echo "commit or stash your changes first" >&2; exit 1; }
git fetch -q origin
[[ "$(git rev-parse HEAD)" == "$(git rev-parse origin/main)" ]] || { echo "main is not the same as origin/main: push or pull first" >&2; exit 1; }
git rev-parse -q --verify "refs/tags/$TAG" >/dev/null && { echo "tag $TAG exists already" >&2; exit 1; }
PUBLIC=(index.html favicon.ico favicon.svg apple-touch-icon.png)
for d in assets research; do [[ -d "$d" ]] && PUBLIC+=("$d"); done
OUT="$(mktemp -d)"; trap 'rm -rf "$OUT"' EXIT
git archive --format=tar.gz -o "$OUT/endurer-site.tar.gz" HEAD -- "${PUBLIC[@]}"
echo "archive: $(tar -tzf "$OUT/endurer-site.tar.gz" | wc -l) entries ($(du -h "$OUT/endurer-site.tar.gz" | cut -f1))"
git tag -a "$TAG" -m "Website $TAG"
git push -q origin "$TAG"
gh release create "$TAG" "$OUT/endurer-site.tar.gz" -R EndurerTech/EndurerTech --title "Website $TAG" --notes "Website release $TAG (from main $(git rev-parse --short HEAD)). Restart the hosting server to publish it."
echo "released $TAG; restart the server in the panel to publish it"
