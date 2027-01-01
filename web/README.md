# Art Stories

**Soia Atxi** — Wê: stories told through paintings and film, from São Tomé e Príncipe.

This is the modern rewrite of the original 2016 site. The original Meteor app is preserved
untouched in [`../archive/meteor-app/`](../archive/meteor-app/) — see [`../archive/README.md`](../archive/README.md).

## Stack

- [Next.js](https://nextjs.org) (App Router, static export) + React
- TypeScript
- Tailwind CSS v4
- Content as data: `content/projects.json`, rendered with `react-markdown` (+ `rehype-raw`
  for the legacy inline HTML embeds)

The whole site is statically generated (`output: "export"`) — `npm run build` emits plain
HTML/CSS/JS into `out/` that can be hosted on any static host. No database, no server.

## Structure

| Path | Purpose |
| --- | --- |
| `app/[locale]/` | Localized pages (`en`, `et`, `pt`) — story grid and story detail |
| `components/` | `ProjectCard`, `StoryBody`, `VideoEmbed` |
| `content/projects.json` | Migrated story content (generated — do not edit by hand) |
| `lib/` | Typed content access (`projects.ts`) and UI strings (`i18n.ts`) |
| `scripts/migrate-projects.mjs` | One-time migration from the legacy Orion/Mongo export |
| `public/files/` | Poster artwork carried over from the legacy file collection |
| `archive/` | The original Meteor 1.4 app, kept for historical record |

## Development

```bash
npm install
npm run dev      # local dev server
npm run build    # static export to out/
npm run migrate  # re-generate content/projects.json from the legacy export
```
