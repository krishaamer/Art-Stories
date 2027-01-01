# Art Stories — iOS

A native SwiftUI app for browsing the Art Stories collection, sharing the exact
same content as the web app.

## Layout

| Path | Purpose |
| --- | --- |
| `App/` | SwiftUI app target — `@main` entry, list/detail views, theme |
| `ArtStoriesKit/` | Swift package: `Project` model, `ProjectStore`, localization — pure Foundation, unit-tested |
| `ArtStoriesKit/Sources/ArtStoriesKit/Resources/projects.json` | Bundled content (a copy of `web/content/projects.json`) |
| `ArtStoriesKit/Sources/ArtStoriesKit/Resources/Posters/` | Bundled artwork (copies of the images in `web/public/files`) |
| `UITests/` | Simulator smoke test: the grid renders and a story opens |
| `project.yml` | [XcodeGen](https://github.com/yonaskolb/XcodeGen) spec — the source of truth for the Xcode project |
| `scripts/sync-content.sh` | Copies the canonical content and artwork from `web/` into the app bundle |
| `scripts/make-icon.py` | Regenerates the app icon from the brand font + red (`pip install Pillow`) |
| `scripts/release-ios-testflight.sh` | One-command archive + upload to TestFlight (run on a Mac) |

The story content is the single source of truth in `web/content/projects.json`.
Re-run `scripts/sync-content.sh` whenever it changes.

Artwork ships inside the app. `projects.json` stores site-relative paths
(`/files/…`) that the web app serves from `web/public`, but that host
(`artstories.gallery`) does not currently resolve, so the sync script copies
every referenced image into the bundle. The app prefers the bundled copy and
falls back to loading `https://www.artstories.gallery` over the network if a
path was never synced — so it renders offline either way.

## Requirements

- macOS with Xcode 15+ (iOS 16 deployment target)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

## Getting started

```bash
cd ios
./scripts/sync-content.sh     # refresh bundled content from web/
xcodegen generate             # produces ArtStories.xcodeproj (gitignored)
open ArtStories.xcodeproj      # build & run the "ArtStories" scheme
```

## Running the tests

The shared logic in `ArtStoriesKit` is covered by unit tests that decode the
bundled content and exercise the store and URL resolution:

```bash
cd ios/ArtStoriesKit
swift test
```

> The `ArtStoriesKit` package is pure Foundation, so its tests run from the
> command line. The SwiftUI `App/` target requires Xcode to build.

The UI test drives the app on a simulator and attaches screenshots of the grid
and a story:

```bash
cd ios
xcodebuild test -project ArtStories.xcodeproj -scheme ArtStories \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## Shipping to TestFlight

Uploads run from your Mac with one command — no CI:

```bash
cd ios
./scripts/release-ios-testflight.sh
```

It syncs content and artwork, regenerates the project, runs the kit tests,
archives, exports a signed `.ipa`, validates it, and uploads to TestFlight. The
build number is a UTC timestamp (`date -u +%Y%m%d%H%M`), so every upload is
unique and increasing.

Re-upload an `.ipa` that was already exported, without rebuilding:

```bash
IPA_PATH=build/ios-testflight-<n>/export/ArtStories.ipa ./scripts/release-ios-testflight.sh
```

### One-time setup

1. **Tools:** Xcode and `brew install xcodegen`.
2. **App record:** create the app in App Store Connect with bundle id
   `co.gallery.artstories.app`.
3. **API key:** the shared HAAM App Store Connect key, at
   `~/.appstoreconnect/private_keys/ApiKey_S4QR30J5JUBM.p8`.

Team, key, and issuer default to the same values the other HAAM apps use, so
there is nothing to configure per-checkout. Override with `APPLE_TEAM_ID`,
`ASC_API_KEY_ID`, `ASC_API_ISSUER_ID`, or `ASC_API_KEY_PATH` if that changes.

`ITSAppUsesNonExemptEncryption` is already set, so uploads skip the
export-compliance questionnaire.

> Same shape as the Expo-based HAAM apps' `release-ios-testflight.sh`: archive
> locally with `xcodebuild`, upload with `altool`. This target is native SwiftUI,
> so it runs `xcodegen` instead of `expo prebuild` + `pod install`.

## Relationship to the web app

Both apps are thin presentation layers over the same data model:

| Concept | Web (`web/`) | iOS (`ios/`) |
| --- | --- | --- |
| Data model | `lib/projects.ts` | `ArtStoriesKit/Project.swift` |
| Content access | `lib/projects.ts` | `ArtStoriesKit/ProjectStore.swift` |
| Localization | `lib/i18n.ts` | `ArtStoriesKit/Localization.swift` |
| Story grid | `app/[locale]/page.tsx` | `App/ArtStories/Views/StoryListView.swift` |
| Story detail | `app/[locale]/[slug]/page.tsx` | `App/ArtStories/Views/StoryDetailView.swift` |
| Brand red `#DF0302` | `app/globals.css` | `App/ArtStories/Views/Theme.swift` |
