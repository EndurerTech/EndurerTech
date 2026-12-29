#!/usr/bin/env bash
# Make the link preview image of a page (WhatsApp, LinkedIn, Discord, X): 1200x630 PNG.
#   scripts/og-card.sh OUT.png "KICKER" "TITLE" "SUBTITLE" "url shown" [title size in px, default 84]
# CHROME: a Chrome or Chromium binary (default: the newest one Playwright installed).
set -euo pipefail
[[ $# -ge 5 ]] || { sed -n '2,4p' "$0" >&2; exit 1; }
cd "$(dirname "$0")/.."
CHROME="${CHROME:-$(ls -d ~/.cache/ms-playwright/chromium_headless_shell-*/*/chrome-headless-shell 2>/dev/null | tail -1)}"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
OUT="$(realpath -m "$1")" K="$2" H="$3" S="$4" U="$5" Z="${6:-84}" python3 - "$T/card.html" <<'PY'
import html, os, sys
t = open('scripts/og-card.html').read()
for k, v in (('KICKER', 'K'), ('TITLE', 'H'), ('SUB', 'S'), ('URL', 'U'), ('SIZE', 'Z')): t = t.replace(f'>{k}<', f'>{html.escape(os.environ[v])}<').replace(f'{k}px', f'{os.environ[v]}px')
open(sys.argv[1], 'w').write(t)
PY
"$CHROME" --headless --disable-gpu --hide-scrollbars --window-size=1200,630 --screenshot="$(realpath -m "$1")" "file://$T/card.html" >/dev/null 2>&1
echo "$1: $(du -h "$1" | cut -f1)"
