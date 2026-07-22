import Foundation

/// A single art story. Mirrors the shape of `content/projects.json`,
/// the same data the web app renders (see `web/lib/projects.ts`).
public struct Project: Codable, Identifiable, Hashable, Sendable {
    public struct Image: Codable, Hashable, Sendable {
        public let url: String
        public let width: Int?
        public let height: Int?
        public let primaryColor: String?
    }

    public struct Painting: Codable, Hashable, Sendable {
        public let url: String
    }

    public let id: String
    public let slug: String
    public let lang: String
    public let title: String
    public let subtitle: String
    public let author: String?
    public let body: String
    public let image: Image?
    public let painting: Painting?
    public let video: String?
    public let link: String?
    public let createdAt: String?
    public let updatedAt: String?
}

public extension Project {
    /// Poster image resolved to an absolute URL against the content host.
    /// The JSON stores site-relative paths ("/files/…"); the app serves them
    /// from the deployed site by default.
    func imageURL(base: URL) -> URL? {
        Self.resolve(image?.url, base: base)
    }

    /// The painting artwork if present, otherwise falls back to the poster.
    func paintingURL(base: URL) -> URL? {
        Self.resolve(painting?.url ?? image?.url, base: base)
    }

    var videoURL: URL? {
        guard let video, let url = URL(string: video) else { return nil }
        return url
    }

    static func resolve(_ path: String?, base: URL) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        if path.hasPrefix("http://") || path.hasPrefix("https://") {
            return URL(string: path)
        }
        return URL(string: path, relativeTo: base)?.absoluteURL
    }
}
