import Link from "next/link";
import { notFound } from "next/navigation";
import { isLocale, locales, localeNames, t } from "@/lib/i18n";

export function generateStaticParams() {
  return locales.map((locale) => ({ locale }));
}

export default async function LocaleLayout({
  children,
  params,
}: {
  children: React.ReactNode;
  params: Promise<{ locale: string }>;
}) {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();
  const msg = t(locale);

  return (
    <div className="mx-auto flex min-h-screen max-w-6xl flex-col px-4">
      <nav className="flex items-center justify-end gap-4 py-4 text-sm">
        {locales.map((l) => (
          <Link
            key={l}
            href={`/${l}/`}
            className={
              l === locale
                ? "font-bold text-brand"
                : "text-neutral-500 hover:text-brand"
            }
          >
            {localeNames[l]}
          </Link>
        ))}
      </nav>

      <header className="py-8 text-center">
        <p className="font-display text-3xl">
          <Link href={`/${locale}/`}>{msg.siteTitle}</Link>
        </p>
        <h1 className="mt-2 text-6xl font-medium text-brand sm:text-7xl">
          <Link href={`/${locale}/`}>Soia Atxi</Link>
        </h1>
      </header>

      <main className="flex-1">{children}</main>

      <footer className="py-10 text-center text-sm text-neutral-400">
        <p>
          Wê · {msg.tagline} · São Tomé e Príncipe
        </p>
      </footer>
    </div>
  );
}
