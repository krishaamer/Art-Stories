#!/usr/bin/env bash
# Build, export, and upload Art Stories to TestFlight — one command, run
# locally on a Mac. No CI involved.
#
#   ./scripts/release-ios-testflight.sh
#
# Follows the same conventions as the other HAAM apps: the shared App Store
# Connect API key in ~/.appstoreconnect/private_keys, team QDKYG4BFAD, manual
# signing against an App Store profile, and a UTC timestamp for the build
# number. Override the defaults by exporting APPLE_TEAM_ID / ASC_API_KEY_ID /
# ASC_API_ISSUER_ID / ASC_API_KEY_PATH / MARKETING_VERSION / BUILD_NUMBER.
#
# Re-upload an already-exported build without rebuilding:
#   IPA_PATH=path/to/ArtStories.ipa ./scripts/release-ios-testflight.sh
set -euo pipefail

APP_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ -z "${DEVELOPER_DIR:-}" ]]; then
  if [[ -x /Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild ]]; then
    DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
  else
    DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer
  fi
fi
export DEVELOPER_DIR

SCHEME="ArtStories"
TEAM_ID="${APPLE_TEAM_ID:-QDKYG4BFAD}"
BUNDLE_ID="${IOS_BUNDLE_ID:-co.gallery.artstories.app}"
API_KEY_ID="${ASC_API_KEY_ID:-45TX469F25}"
API_ISSUER_ID="${ASC_API_ISSUER_ID:-69a6de7b-ed28-47e3-e053-5b8c7c11a4d1}"
API_KEY_PATH="${ASC_API_KEY_PATH:-$HOME/.appstoreconnect/private_keys/AuthKey_${API_KEY_ID}.p8}"
# Must match PROVISIONING_PROFILE_SPECIFIER in project.yml, which is where the
# signing settings live so they don't leak onto the SwiftPM targets.
PROFILE_NAME="${PROFILE_NAME:-ArtStoriesAppStore}"
export PROFILE_NAME
MARKETING_VERSION="${MARKETING_VERSION:-2.0.0}"
BUILD_NUMBER="${BUILD_NUMBER:-$(date -u +%Y%m%d%H%M)}"
UPLOAD_TO_TESTFLIGHT="${UPLOAD_TO_TESTFLIGHT:-1}"

require_file() {
  if [[ ! -f "$1" ]]; then
    echo "Required file not found: $1" >&2
    exit 1
  fi
}

upload_ipa() {
  local ipa_path="$1"
  require_file "$ipa_path"
  require_file "$API_KEY_PATH"

  echo "Validating $(basename "$ipa_path") with App Store Connect..."
  xcrun altool --validate-app "$ipa_path" \
    --type ios \
    --api-key "$API_KEY_ID" \
    --api-issuer "$API_ISSUER_ID" \
    --api-key-subject user \
    --p8-file-path "$API_KEY_PATH"

  echo "Uploading $(basename "$ipa_path") to TestFlight..."
  xcrun altool --upload-package "$ipa_path" \
    --type ios \
    --api-key "$API_KEY_ID" \
    --api-issuer "$API_ISSUER_ID" \
    --api-key-subject user \
    --p8-file-path "$API_KEY_PATH" \
    --wait
}

if [[ -n "${IPA_PATH:-}" ]]; then
  upload_ipa "$IPA_PATH"
  exit 0
fi

require_file "$API_KEY_PATH"
if [[ ! -x "$DEVELOPER_DIR/usr/bin/xcodebuild" ]]; then
  echo "Xcode was not found at $DEVELOPER_DIR." >&2
  echo "Set DEVELOPER_DIR to the full Xcode Developer directory and retry." >&2
  exit 1
fi

if [[ ! "$BUILD_NUMBER" =~ ^[0-9]+([.][0-9]+){0,2}$ ]]; then
  echo "BUILD_NUMBER must contain one to three dot-separated integers." >&2
  exit 1
fi

BUILD_ROOT="$APP_ROOT/build/ios-testflight-${BUILD_NUMBER}"
ARCHIVE_PATH="$BUILD_ROOT/$SCHEME.xcarchive"
EXPORT_PATH="$BUILD_ROOT/export"
EXPORT_OPTIONS="$BUILD_ROOT/ExportOptions.plist"

mkdir -p "$BUILD_ROOT" "$EXPORT_PATH"

cd "$APP_ROOT"

echo "Syncing content and artwork from web/..."
./scripts/sync-content.sh

echo "Generating the Xcode project for $BUNDLE_ID..."
xcodegen generate

echo "Testing the shared kit..."
(cd ArtStoriesKit && swift test)

# Signing is manual: there is no Apple ID signed into Xcode on the build machine,
# so the profile is fetched with the App Store Connect API key instead.
echo "Ensuring the App Store provisioning profile..."
INSTALLED_PROFILE="$(node "$APP_ROOT/scripts/ensure-appstore-profile.mjs")"
if [[ "$INSTALLED_PROFILE" != "$PROFILE_NAME" ]]; then
  echo "Profile mismatch: installed '$INSTALLED_PROFILE', expected '$PROFILE_NAME'." >&2
  exit 1
fi
echo "Using profile: $PROFILE_NAME"

cat > "$EXPORT_OPTIONS" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>destination</key>
	<string>export</string>
	<key>manageAppVersionAndBuildNumber</key>
	<false/>
	<key>method</key>
	<string>app-store-connect</string>
	<key>signingStyle</key>
	<string>manual</string>
	<key>stripSwiftSymbols</key>
	<true/>
	<key>teamID</key>
	<string>${TEAM_ID}</string>
	<key>uploadSymbols</key>
	<true/>
	<key>provisioningProfiles</key>
	<dict>
		<key>${BUNDLE_ID}</key>
		<string>${PROFILE_NAME}</string>
	</dict>
</dict>
</plist>
EOF

echo "Archiving Art Stories $MARKETING_VERSION ($BUILD_NUMBER) with local Xcode..."
xcodebuild \
  -quiet \
  -project "$APP_ROOT/$SCHEME.xcodeproj" \
  -scheme "$SCHEME" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE_PATH" \
  MARKETING_VERSION="$MARKETING_VERSION" \
  CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
  archive | tee "$BUILD_ROOT/archive.log"

echo "Exporting the App Store IPA..."
# Xcode's packaging step shells out to `rsync`, and Homebrew's rsync 3.x makes
# it fail with a bare "Copy failed". Force Apple's /usr/bin/rsync for this step.
PATH=/usr/bin:/bin:/usr/sbin:/sbin \
xcodebuild \
  -quiet \
  -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$EXPORT_PATH" \
  -exportOptionsPlist "$EXPORT_OPTIONS" | tee "$BUILD_ROOT/export.log"

IPA_PATH="$(find "$EXPORT_PATH" -maxdepth 1 -type f -name '*.ipa' -print -quit)"
if [[ -z "$IPA_PATH" ]]; then
  echo "The archive succeeded, but no IPA was exported to $EXPORT_PATH." >&2
  exit 1
fi

echo "IPA ready: $IPA_PATH"

if [[ "$UPLOAD_TO_TESTFLIGHT" == "1" ]]; then
  upload_ipa "$IPA_PATH"
  echo "Build $BUILD_NUMBER is processing in App Store Connect."
else
  echo "Upload skipped because UPLOAD_TO_TESTFLIGHT=$UPLOAD_TO_TESTFLIGHT."
  echo "Upload this IPA later with: IPA_PATH='$IPA_PATH' ./scripts/release-ios-testflight.sh"
fi
