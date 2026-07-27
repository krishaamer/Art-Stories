#!/usr/bin/env bash
# Copy the canonical story content from the web app into the iOS app's bundled
# resources, so both platforms render the exact same data.
#
# Run from anywhere; paths are resolved relative to this script.
#
# The poster artwork is copied too. The JSON stores site-relative paths
# ("/files/…") that the web app serves out of `web/public`; that host
# (artstories.gallery) is not currently resolvable, so the app ships the
# images it needs rather than depending on a live site.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
web="$here/../../web"
src="$web/content/projects.json"
resources="$here/../ArtStoriesKit/Sources/ArtStoriesKit/Resources"
dst="$resources/projects.json"
posters="$resources/Posters"

if [[ ! -f "$src" ]]; then
  echo "error: source content not found at $src" >&2
  exit 1
fi

cp "$src" "$dst"
echo "Synced $(basename "$src") -> ${dst#"$here"/../}"

# Copy every image the content actually references, keeping only those files
# so removed stories don't leave orphaned artwork in the app bundle.
rm -rf "$posters"
mkdir -p "$posters"

count=0
while IFS= read -r rel; do
  [[ -n "$rel" ]] || continue
  from="$web/public$rel"
  if [[ ! -f "$from" ]]; then
    echo "error: referenced image missing from web/public: $rel" >&2
    exit 1
  fi
  cp "$from" "$posters/$(basename "$rel")"
  count=$((count + 1))
done < <(python3 -c '
import json, sys

with open(sys.argv[1]) as handle:
    projects = json.load(handle)

paths = set()
for project in projects:
    for key in ("image", "painting"):
        url = (project.get(key) or {}).get("url")
        if url and url.startswith("/"):
            paths.add(url)

print("\n".join(sorted(paths)))
' "$src")

echo "Synced $count poster image(s) -> ${posters#"$here"/../}"
