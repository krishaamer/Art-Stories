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
| `scripts/release.sh` | One-command archive + upload to TestFlight (run on a Mac) |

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

Uploads run from your Mac with one command — no CI:

```bash
cd ios
./scripts/release.sh
```

It syncs content, regenerates the project, runs the kit tests, archives, exports
a signed `.ipa`, validates it, and uploads to TestFlight. The build number comes
from the git commit count, so each upload increments automatically.

### One-time setup

1. **Tools:** Xcode and `brew install xcodegen`.
2. **App record:** create the app in App Store Connect with bundle id
   `co.gallery.artstories.app`.
3. **API key:** create an App Store Connect API key and put the `.p8` at
   `~/.appstoreconnect/private_keys/AuthKey_<KEY_ID>.p8`.
4. **Credentials:** create `ios/.env.release` (gitignored):

   ```bash
   ASC_KEY_ID=XXXXXXXXXX
   ASC_ISSUER_ID=xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
   DEVELOPMENT_TEAM=XXXXXXXXXX
   ```

`ITSAppUsesNonExemptEncryption` is already set, so uploads skip the
export-compliance questionnaire.

> The Expo-based HAAM apps ship via `eas build` / `eas submit`. This is a native
> target, so it archives locally with `xcodebuild` and uploads with `altool`
> instead — same idea, one command, no CI.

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
