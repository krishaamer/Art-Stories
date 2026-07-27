import Foundation

/// Supported content languages, matching the web app's locales.
public enum ContentLocale: String, CaseIterable, Identifiable, Sendable {
    case en
    case et
    case pt

    public var id: String { rawValue }

    public static let `default`: ContentLocale = .en

    /// Endonym shown in the language switcher.
    public var displayName: String {
        switch self {
        case .en: return "English"
        case .et: return "Eesti"
        case .pt: return "Português"
        }
    }
}

/// UI strings, mirroring `web/lib/i18n.ts`.
public struct Strings: Sendable {
    public let siteTitle: String
    public let tagline: String
    public let painting: String
    public let film: String
    public let moreArt: String
    public let notFound: String

    public static func of(_ locale: ContentLocale) -> Strings {
        switch locale {
        case .en:
            return Strings(siteTitle: "Art Stories", tagline: "Be more creative",
                           painting: "Painting", film: "Film",
                           moreArt: "More art", notFound: "Page not found")
        case .et:
            return Strings(siteTitle: "Kunstilood", tagline: "Püüa loovust",
                           painting: "Maal", film: "Film",
                           moreArt: "Rohkem kunsti", notFound: "Lehte ei leitud")
        case .pt:
            return Strings(siteTitle: "Histórias de Arte", tagline: "Tornar-se mais criativo",
                           painting: "Pintura", film: "Filme",
                           moreArt: "Mais arte", notFound: "Página não encontrada")
        }
    }
}
