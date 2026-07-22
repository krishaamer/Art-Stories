import { defaultLocale, localeNames, locales } from "@/lib/i18n";

// output: "export" can't serve HTTP redirects, so the root page is a
// client-side redirect to the default locale with a fallback link list.
export default function Home() {
  const target = `/${defaultLocale}/`;
  return (
    <div className="flex min-h-screen flex-col items-center justify-center gap-4 text-center">
      <meta httpEquiv="refresh" content={`0; url=${target}`} />
      <h1 className="text-5xl">Art Stories</h1>
      <p>
        {locales.map((l) => (
          <a key={l} href={`/${l}/`} className="mx-2 text-brand">
            {localeNames[l]}
          </a>
        ))}
      </p>
    </div>
  );
}
