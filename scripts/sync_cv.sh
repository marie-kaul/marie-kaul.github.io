#!/usr/bin/env bash
# Copy the latest CV from the phd/admin/cv folder into files/mariekaul_cv.pdf,
# the stable file the /cv/ page embeds. The latest CV is the cvYYMM.pdf with
# the highest YYMM (e.g. cv2612.pdf = December 2026).
# Run before committing/pushing the site: ./scripts/sync_cv.sh
set -euo pipefail

repo_dir="$(cd "$(dirname "$0")/.." && pwd)"
cv_dir="$repo_dir/../admin/cv"
target="$repo_dir/files/mariekaul_cv.pdf"

latest="$(ls "$cv_dir" 2>/dev/null | grep -E '^cv[0-9]{4}\.pdf$' | sort | tail -n 1 || true)"
if [ -z "$latest" ]; then
  echo "sync_cv: no cvYYMM.pdf found in $cv_dir; CV left unchanged" >&2
  exit 0
fi

if cmp -s "$cv_dir/$latest" "$target"; then
  echo "sync_cv: files/mariekaul_cv.pdf already matches $latest"
else
  cp "$cv_dir/$latest" "$target"
  echo "sync_cv: copied $latest -> files/mariekaul_cv.pdf"
fi

# Version tag on the CV page links (?v=YYMM) so browsers fetch the new PDF
# instead of a cached copy of the old one.
version="${latest#cv}"; version="${version%.pdf}"
sed -i.bak -E "s#/files/mariekaul_cv\.pdf(\?v=[0-9]+)?\"#/files/mariekaul_cv.pdf?v=$version\"#g" \
  "$repo_dir/_pages/cv.md" && rm -f "$repo_dir/_pages/cv.md.bak"
echo "sync_cv: _pages/cv.md links to ?v=$version"
