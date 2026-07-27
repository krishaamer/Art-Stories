import Foundation

/// Loads and queries the bundled story content. This is the single source of
/// truth shared with the web app — `Resources/projects.json` is a copy of
/// `web/content/projects.json`, kept in sync by `ios/scripts/sync-content.sh`.
public struct ProjectStore: Sendable {
    public let projects: [Project]

    /// Default host the poster/painting images are served from.
    public static let defaultContentBase = URL(string: "https://www.artstories.gallery")!

    public init(projects: [Project]) {
        self.projects = projects
    }

    /// Decode the given JSON data (line-independent — a single JSON array).
    public init(data: Data) throws {
        self.projects = try JSONDecoder().decode([Project].self, from: data)
    }

    /// Load from a bundle (defaults to the package's resource bundle).
    public init(bundle: Bundle = .module) throws {
        guard let url = bundle.url(forResource: "projects", withExtension: "json") else {
            throw LoadError.resourceNotFound
        }
        try self.init(data: Data(contentsOf: url))
    }

    public enum LoadError: Error { case resourceNotFound }

    /// Stories for a locale, oldest first (same ordering as the web grid).
    public func stories(for locale: ContentLocale) -> [Project] {
        projects
            .filter { $0.lang == locale.rawValue }
            .sorted { ($0.createdAt ?? "") < ($1.createdAt ?? "") }
    }

    public func story(locale: ContentLocale, slug: String) -> Project? {
        projects.first { $0.lang == locale.rawValue && $0.slug == slug }
    }

    /// Locales that actually have at least one story.
    public var availableLocales: [ContentLocale] {
        ContentLocale.allCases.filter { locale in
            projects.contains { $0.lang == locale.rawValue }
        }
    }
}
