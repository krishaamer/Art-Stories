export const locales = ["en", "et", "pt"] as const;
export type Locale = (typeof locales)[number];

export const defaultLocale: Locale = "en";

export function isLocale(value: string): value is Locale {
  return (locales as readonly string[]).includes(value);
}

const messages = {
  en: {
    siteTitle: "Art Stories",
    tagline: "Be more creative",
    painting: "Painting",
    film: "Film",
    moreArt: "More art",
    views: "views",
    notFound: "Page not found",
    backHome: "Back to all stories",
  },
  et: {
    siteTitle: "Kunstilood",
    tagline: "Püüa loovust",
    painting: "Maal",
    film: "Film",
    moreArt: "Rohkem kunsti",
    views: "vaatamist",
    notFound: "Lehte ei leitud",
    backHome: "Tagasi lugude juurde",
  },
  pt: {
    siteTitle: "Histórias de Arte",
    tagline: "Tornar-se mais criativo",
    painting: "Pintura",
    film: "Filme",
    moreArt: "Mais arte",
    views: "visualizações",
    notFound: "Página não encontrada",
    backHome: "Voltar às histórias",
  },
} satisfies Record<Locale, Record<string, string>>;

export const localeNames: Record<Locale, string> = {
  en: "English",
  et: "Eesti",
  pt: "Português",
};

export function t(locale: Locale) {
  return messages[locale];
}
