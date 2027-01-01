# Art Stories

**Soia Atxi** — Wê: stories told through paintings and film, from São Tomé e Príncipe.

This repository holds every version of the project, organized by platform.

## Repository map

| Directory | What it is | Stack |
| --- | --- | --- |
| [`web/`](web/) | The current website | Next.js (App Router, static export), React, TypeScript, Tailwind CSS v4 |
| [`ios/`](ios/) | Native iOS app | SwiftUI + a shared `ArtStoriesKit` Swift package |
| [`archive/`](archive/) | The original 2016 site, preserved untouched | Meteor 1.4, Blaze, Orion CMS, Semantic UI |

The **story content is a single source of truth**: [`web/content/projects.json`](web/content/projects.json).
The web app imports it directly; the iOS app bundles a synced copy
(`ios/scripts/sync-content.sh`). It was migrated out of the legacy Meteor/Mongo
export by [`web/scripts/migrate-projects.mjs`](web/scripts/migrate-projects.mjs).

## Quick start

**Web**
```bash
cd web
npm install
npm run dev      # http://localhost:3000
npm run build    # static export to web/out/
```

**iOS** (requires macOS + Xcode 15 + XcodeGen — see [`ios/README.md`](ios/README.md))
```bash
cd ios
./scripts/sync-content.sh
xcodegen generate
open ArtStories.xcodeproj
```

## Shared model across platforms

Both apps are thin presentation layers over the same data:

| Concept | Web | iOS |
| --- | --- | --- |
| Data model | `web/lib/projects.ts` | `ios/ArtStoriesKit/.../Project.swift` |
| Content store | `web/lib/projects.ts` | `ios/ArtStoriesKit/.../ProjectStore.swift` |
| Localization (en/et/pt) | `web/lib/i18n.ts` | `ios/ArtStoriesKit/.../Localization.swift` |

## History

The original Meteor application — including its deployment configuration — is
kept verbatim under [`archive/`](archive/) for historical record. It is not
maintained and is not expected to build on modern tooling. See
[`archive/README.md`](archive/README.md).
