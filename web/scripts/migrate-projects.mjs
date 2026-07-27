/**
 * One-time migration of the legacy Orion/Mongo export
 * (archive/meteor-app/public/projects.json, line-delimited JSON)
 * into content/projects.json consumed by the Next.js app.
 *
 * Cleans up artifacts of the 2016 CMS:
 *  - rewrites http://localhost:3000/files/* asset URLs to /files/*
 *  - strips <script> tags and dead Facebook SDK iframes/widgets
 *    (replacing fb-post/fb-video widgets with plain links)
 */
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const webRoot = join(dirname(fileURLToPath(import.meta.url)), "..");
const repoRoot = join(webRoot, "..");
const source = join(repoRoot, "archive/meteor-app/public/projects.json");
const target = join(webRoot, "content/projects.json");

// Some file-collection ids in the export were never re-uploaded after a CMS
// migration; point them at surviving copies of the same artwork.
const missingFileRemap = {
  "/files/files-ypx9eL55K7aei4mxR-we-poster-1-1.jpg":
    "/files/files-NXyQWnNxCyodYS9xF-we-poster-1-1.jpg",
  "/files/files-hNdxnuSH7ZiqxtmaT-FISCA.jpg":
    "/files/files-NXyQWnNxCyodYS9xF-we-poster-1-1.jpg",
};

const rewriteAssetUrl = (url) => {
  if (!url) return url;
  const rewritten = url.replace(/^https?:\/\/localhost:3000\//, "/");
  return missingFileRemap[rewritten] ?? rewritten;
};

function cleanBody(body) {
  if (!body) return "";
  let out = body;

  // Dead scripts (Facebook SDK bootstrap etc.)
  out = out.replace(/<script[\s\S]*?<\/script>/gi, "");

  // Facebook SDK cross-domain iframes and rendered plugin iframes — dead endpoints.
  out = out.replace(
    /<iframe[^>]*(?:staticxx\.facebook\.com|facebook\.com\/v2\.3\/plugins)[^>]*>\s*<\/iframe>/gi,
    ""
  );

  // fb-post / fb-video widgets: keep the referenced video as a plain link.
  out = out.replace(
    /<div[^>]*class="fb-(?:post|video)[^"]*"[^>]*data-href="([^"]+)"[^>]*>([\s\S]*?)<\/div>/gi,
    (_m, href) => {
      const url = href.startsWith("http")
        ? href
        : `https://www.facebook.com${href}`;
      return `<p><a href="${url}">${url}</a></p>`;
    }
  );

  // Leftover invisible positioning wrappers from the FB SDK (now empty).
  out = out.replace(
    /<div style="position: absolute; top: -10000px;[^"]*">\s*(?:<div>\s*<\/div>\s*)*<\/div>/gi,
    ""
  );
  out = out.replace(/<div id="fb-root"[^>]*>\s*(?:<div>\s*<\/div>\s*)*<\/div>/gi, "");
  out = out.replace(/<span style="vertical-align: top;[^"]*">\s*<\/span>/gi, "");

  // Legacy asset hosts inside content.
  out = out.replace(/https?:\/\/localhost:3000\//g, "/");

  // Images that lived on the old Ghost blog (/content/images/*) were never
  // migrated into this repo — drop the dead references.
  out = out.replace(/!\[[^\]]*\]\(\/content\/images\/[^)]*\)/g, "");
  out = out.replace(/<img[^>]*src="\/content\/images\/[^"]*"[^>]*>/gi, "");

  // Protocol-relative Instagram embeds from 2016; use the canonical host.
  out = out.replace(
    /src="\/\/instagram\.com\//g,
    'src="https://www.instagram.com/'
  );

  return out.trim();
}

const lines = readFileSync(source, "utf8")
  .split("\n")
  .map((l) => l.trim())
  .filter(Boolean);

const projects = lines.map((line) => {
  const doc = JSON.parse(line);
  return {
    id: doc._id,
    slug: doc.slug,
    lang: doc.lang ?? "en",
    title: doc.title ?? doc.name ?? "",
    subtitle: cleanBody(doc.subtitle ?? "").replace(/<[^>]+>/g, "").trim(),
    author: doc.author ?? null,
    body: cleanBody(doc.body),
    image: doc.image
      ? {
          url: rewriteAssetUrl(doc.image.url),
          width: doc.image.info?.width ?? null,
          height: doc.image.info?.height ?? null,
          primaryColor: doc.image.info?.primaryColor ?? null,
        }
      : null,
    painting: doc.painting
      ? { url: rewriteAssetUrl(doc.painting.url) }
      : null,
    video: doc.video ?? null,
    link: doc.link ?? null,
    createdAt: doc.createdAt?.$date ?? null,
    updatedAt: doc.updatedAt?.$date ?? null,
  };
});

mkdirSync(dirname(target), { recursive: true });
writeFileSync(target, JSON.stringify(projects, null, 2) + "\n");
console.log(`Migrated ${projects.length} projects -> ${target}`);
