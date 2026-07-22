#!/usr/bin/env bash
# Copy the canonical story content from the web app into the iOS app's bundled
# resources, so both platforms render the exact same data.
#
# Run from anywhere; paths are resolved relative to this script.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src="$here/../../web/content/projects.json"
dst="$here/../ArtStoriesKit/Sources/ArtStoriesKit/Resources/projects.json"

if [[ ! -f "$src" ]]; then
  echo "error: source content not found at $src" >&2
  exit 1
fi

cp "$src" "$dst"
echo "Synced $(basename "$src") -> ${dst#"$here"/../}"
