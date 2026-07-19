# Archive: original Art Stories app (2016)

This directory preserves the original Art Stories website exactly as it last ran in production.

- **Stack:** Meteor 1.4.1.2, Blaze templates, FlowRouter, Orion CMS, Semantic UI (LESS), tap:i18n
- **Location:** [`meteor-app/`](meteor-app/)
- **Status:** archived, not maintained, not expected to build on modern tooling

The current version of the site lives at the repository root and is a modern rewrite
(Next.js App Router + React + TypeScript + Tailwind CSS). The project content that used to
live in the Orion/Mongo collections was exported to `meteor-app/public/projects.json` and is
migrated into the new app's `content/projects.json` by `scripts/migrate-projects.mjs`.

Nothing in this directory is imported by the new app at runtime — it is kept for reference
and historical record only.
