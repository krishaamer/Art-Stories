import Foundation

/// Artwork shipped inside the app bundle.
///
/// `scripts/sync-content.sh` copies every image the content references out of
/// `web/public/files` into `Resources/Posters`. Looking the file up here means
/// the app renders its artwork offline, instead of relying on the content host
/// in `projects.json` being reachable.
public enum BundledArtwork {
    /// Local file URL for a site-relative asset path like `/files/poster.jpg`,
    /// or `nil` when that image was not synced into the package resources.
    public static func url(for path: String?) -> URL? {
        guard let name = fileName(for: path) else { return nil }
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        guard !base.isEmpty, !ext.isEmpty else { return nil }

        return Bundle.module.url(
            forResource: base, withExtension: ext, subdirectory: "Posters"
        )
    }

    /// The bare file name of a site-relative path. Absolute URLs are not
    /// bundled, so they resolve to `nil` and fall back to loading remotely.
    static func fileName(for path: String?) -> String? {
        guard let path, !path.isEmpty else { return nil }
        guard !path.hasPrefix("http://"), !path.hasPrefix("https://") else { return nil }

        let name = path.split(separator: "/").last.map(String.init)
        return name?.isEmpty == false ? name : nil
    }
}
