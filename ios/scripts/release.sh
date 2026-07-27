#!/usr/bin/env bash
# Build, export, and upload Art Stories to TestFlight — one command, run
# locally on a Mac. No CI involved.
#
#   ./scripts/release.sh
#
# Requirements (one-time):
#   * Xcode + XcodeGen               brew install xcodegen
#   * An App Store Connect API key (.p8) installed at
#       ~/.appstoreconnect/private_keys/AuthKey_<KEY_ID>.p8
#   * These environment variables (put them in ios/.env.release, gitignored):
#       ASC_KEY_ID      App Store Connect API key id
#       ASC_ISSUER_ID   App Store Connect issuer id
#       DEVELOPMENT_TEAM Apple Developer team id
#
# The build number is derived from the git commit count, so every upload gets
# a unique, monotonically increasing value without manual bookkeeping.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Load local credentials if present (never committed).
if [[ -f .env.release ]]; then
  # shellcheck disable=SC1091
  source .env.release
fi

: "${ASC_KEY_ID:?set ASC_KEY_ID (App Store Connect API key id)}"
: "${ASC_ISSUER_ID:?set ASC_ISSUER_ID (App Store Connect issuer id)}"
: "${DEVELOPMENT_TEAM:?set DEVELOPMENT_TEAM (Apple Developer team id)}"

SCHEME="ArtStories"
BUILD_DIR="build"
ARCHIVE="$BUILD_DIR/$SCHEME.xcarchive"
EXPORT_DIR="$BUILD_DIR/export"
BUILD_NUMBER="$(git rev-list --count HEAD)"

echo "==> Syncing content from web/"
./scripts/sync-content.sh

echo "==> Generating Xcode project"
xcodegen generate

echo "==> Testing shared kit"
(cd ArtStoriesKit && swift test)

echo "==> Archiving (build $BUILD_NUMBER)"
rm -rf "$ARCHIVE" "$EXPORT_DIR"
xcodebuild archive \
  -project "$SCHEME.xcodeproj" \
  -scheme "$SCHEME" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE" \
  CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
  DEVELOPMENT_TEAM="$DEVELOPMENT_TEAM" \
  -allowProvisioningUpdates

echo "==> Exporting .ipa"
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE" \
  -exportOptionsPlist scripts/ExportOptions.plist \
  -exportPath "$EXPORT_DIR" \
  -allowProvisioningUpdates

IPA="$(find "$EXPORT_DIR" -name '*.ipa' -maxdepth 1 | head -1)"
[[ -n "$IPA" ]] || { echo "error: no .ipa produced" >&2; exit 1; }

echo "==> Validating $IPA"
xcrun altool --validate-app \
  -f "$IPA" -t ios \
  --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID"

echo "==> Uploading to TestFlight"
xcrun altool --upload-app \
  -f "$IPA" -t ios \
  --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID"

echo "==> Done. Build $BUILD_NUMBER is processing in App Store Connect."
