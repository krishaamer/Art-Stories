#!/usr/bin/env node
/**
 * Ensures an iOS App Store provisioning profile exists for Art Stories, and
 * installs it locally so `xcodebuild` can sign with it.
 *
 * The app archives with manual signing — the same approach the other HAAM apps
 * use — because there is no Apple ID signed into Xcode on this machine, and
 * automatic signing needs one. This script talks to the App Store Connect API
 * with the shared key instead, so a fresh checkout can sign without any GUI.
 *
 * Prints the profile name on stdout; the release script feeds that straight
 * into PROVISIONING_PROFILE_SPECIFIER.
 *
 *   node scripts/ensure-appstore-profile.mjs
 */
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import crypto from "node:crypto";

const BUNDLE_ID = process.env.IOS_BUNDLE_ID || "co.gallery.artstories.app";
const PROFILE_NAME = process.env.PROFILE_NAME || "ArtStoriesAppStore";
const KEY_ID = process.env.ASC_API_KEY_ID || "45TX469F25";
const ISSUER_ID =
  process.env.ASC_API_ISSUER_ID || "69a6de7b-ed28-47e3-e053-5b8c7c11a4d1";
const KEY_PATH =
  process.env.ASC_API_KEY_PATH ||
  path.join(
    os.homedir(),
    ".appstoreconnect/private_keys",
    KEY_ID === "45TX469F25" ? `AuthKey_${KEY_ID}.p8` : `ApiKey_${KEY_ID}.p8`,
  );

const base64url = (value) => Buffer.from(value).toString("base64url");

/** Short-lived ES256 JWT, as required by the App Store Connect API. */
function token() {
  const header = base64url(JSON.stringify({ alg: "ES256", kid: KEY_ID, typ: "JWT" }));
  const now = Math.floor(Date.now() / 1000);
  const payload = base64url(
    JSON.stringify({
      iss: ISSUER_ID,
      iat: now,
      exp: now + 1200,
      aud: "appstoreconnect-v1",
    }),
  );
  const signingInput = `${header}.${payload}`;
  const signature = crypto.sign("sha256", Buffer.from(signingInput), {
    key: fs.readFileSync(KEY_PATH, "utf8"),
    // JWS wants the raw r||s pair, not the DER encoding OpenSSL emits.
    dsaEncoding: "ieee-p1363",
  });
  return `${signingInput}.${base64url(signature)}`;
}

async function api(method, route, body) {
  const response = await fetch(`https://api.appstoreconnect.apple.com${route}`, {
    method,
    headers: {
      Authorization: `Bearer ${token()}`,
      "Content-Type": "application/json",
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await response.text();
  let json;
  try {
    json = JSON.parse(text);
  } catch {
    json = text;
  }
  if (response.status >= 400) {
    throw new Error(
      `${method} ${route} failed (${response.status}): ${JSON.stringify(json)}`,
    );
  }
  return json;
}

/** Write the profile where Xcode looks for it, keyed by UUID. */
function install(profile) {
  const dir = path.join(
    os.homedir(),
    "Library/MobileDevice/Provisioning Profiles",
  );
  fs.mkdirSync(dir, { recursive: true });
  const target = path.join(dir, `${profile.attributes.uuid}.mobileprovision`);
  fs.writeFileSync(
    target,
    Buffer.from(profile.attributes.profileContent, "base64"),
  );
  return target;
}

async function main() {
  if (!fs.existsSync(KEY_PATH)) {
    throw new Error(`App Store Connect key not found at ${KEY_PATH}`);
  }

  const existing = await api(
    "GET",
    `/v1/profiles?filter[name]=${encodeURIComponent(PROFILE_NAME)}&limit=200`,
  );
  let profile = existing.data?.find(
    (item) => item.attributes.profileState === "ACTIVE",
  );

  if (!profile) {
    process.stderr.write(`Creating profile ${PROFILE_NAME}...\n`);

    const bundles = await api(
      "GET",
      `/v1/bundleIds?filter[identifier]=${encodeURIComponent(BUNDLE_ID)}`,
    );
    const bundle = bundles.data?.[0];
    if (!bundle) {
      throw new Error(
        `Bundle ID ${BUNDLE_ID} is not registered on the developer portal.`,
      );
    }

    // The distribution certificate the local keychain signs with.
    const certificates = await api("GET", "/v1/certificates?limit=200");
    const certificate = certificates.data
      ?.filter((item) =>
        ["DISTRIBUTION", "IOS_DISTRIBUTION"].includes(
          item.attributes.certificateType,
        ),
      )
      .sort(
        (a, b) =>
          new Date(b.attributes.expirationDate) -
          new Date(a.attributes.expirationDate),
      )[0];
    if (!certificate) {
      throw new Error("No iOS distribution certificate found for this team.");
    }

    const created = await api("POST", "/v1/profiles", {
      data: {
        type: "profiles",
        attributes: {
          name: PROFILE_NAME,
          profileType: "IOS_APP_STORE",
        },
        relationships: {
          bundleId: { data: { type: "bundleIds", id: bundle.id } },
          certificates: {
            data: [{ type: "certificates", id: certificate.id }],
          },
        },
      },
    });
    profile = created.data;
  }

  const installed = install(profile);
  process.stderr.write(
    `Profile ready: ${profile.attributes.name} (${profile.attributes.uuid}) -> ${installed}\n`,
  );

  // stdout carries only the name, so the caller can capture it.
  process.stdout.write(`${profile.attributes.name}\n`);
}

main().catch((error) => {
  process.stderr.write(`${error.message}\n`);
  process.exit(1);
});
