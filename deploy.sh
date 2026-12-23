#!/bin/sh
# Publish the built site in ~/gems-hero/dist to GitHub Pages.
#
# Until 23 Dec 2026 this copied one index.html and patched two hosting-only tags
# into it by hand. The build is a tree now, and everything that depends on where
# the site is hosted, the base path and the noindex among them, is decided by
# ~/gems-hero/site.preview.json instead of being bolted on afterwards.
#
#   cd ~/gems-hero
#   python3 build_app.py site.preview.json && python3 prerender.py
#   ~/gems-hero-pages/deploy.sh
set -e
cd "$(dirname "$0")"
SRC=~/gems-hero/dist

[ -f "$SRC/index.html" ] || { echo "no build in $SRC: run build_app.py then prerender.py"; exit 1; }
grep -q "Disallow: /" "$SRC/robots.txt" || {
  echo "refusing to publish: this build invites indexing, which a preview must not."
  echo "it was probably built from site.config.json instead of site.preview.json."
  exit 1; }

# Clear the old tree but keep git, the icons and the Pages marker
find . -mindepth 1 -maxdepth 1 \
  ! -name .git ! -name .nojekyll ! -name deploy.sh ! -name README.md \
  ! -name favicon.png ! -name icon-180.png -exec rm -rf {} +
cp -R "$SRC"/. .
rm -f _build.json

git add -A
git commit -q -m "${1:-Update the preview from the latest build}

Co-Authored-By: Claude Opus 5 <noreply@anthropic.com>" || { echo "nothing changed"; exit 0; }
git push -q origin main
echo "pushed, https://asifmulani1.github.io/gems-india-preview/"
echo "  $(find . -name index.html -not -path './.git/*' | wc -l | tr -d ' ') pages"
