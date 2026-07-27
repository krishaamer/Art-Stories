# Art Stories — iOS

A native SwiftUI app for browsing the Art Stories collection, sharing the exact
same content as the web app.

## Layout

| Path | Purpose |
| --- | --- |
| `App/` | SwiftUI app target — `@main` entry, list/detail views, theme |
| `ArtStoriesKit/` | Swift package: `Project` model, `ProjectStore`, localization — pure Foundation, unit-tested |
| `ArtStoriesKit/Sources/ArtStoriesKit/Resources/projects.json` | Bundled content (a copy of `web/content/projects.json`) |
| `project.yml` | [XcodeGen](https://github.com/yonaskolb/XcodeGen) spec — the source of truth for the Xcode project |
| `scripts/sync-content.sh` | Copies the canonical content from `web/` into the app bundle |
| `scripts/make-icon.py` | Regenerates the app icon from the brand font + red (`pip install Pillow`) |

The story content is the single source of truth in `web/content/projects.json`.
Re-run `scripts/sync-content.sh` whenever it changes. Poster and painting images
are loaded over the network from the deployed site
(`https://www.artstories.gallery`) via `AsyncImage`.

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

## Shipping to TestFlight

Not yet set up. The app is configured for it — bundle id `gallery.artstories.app`,
automatic signing, and `ITSAppUsesNonExemptEncryption` set so uploads skip the
export-compliance prompt — but distribution still needs, one time:

1. An App Store Connect app record for `gallery.artstories.app`.
2. A signing team selected in Xcode (or `DEVELOPMENT_TEAM` passed to the build).
3. `Product ▸ Archive`, then **Distribute App ▸ TestFlight** — or `xcodebuild
   archive` + `xcrun altool --upload-app` with an App Store Connect API key.

Unlike the Expo-based HAAM apps (which ship via `eas build` / `eas submit`), this
is a native target, so archiving happens locally in Xcode or on a macOS CI runner.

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
