import SwiftUI
import ArtStoriesKit

/// Poster card used in the grid — mirrors the web `ProjectCard`.
struct StoryCard: View {
    let project: Project
    let base: URL

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            PosterImage(url: project.posterURL(base: base),
                        placeholderColor: project.image?.primaryColor)
                .aspectRatio(3.0 / 4.0, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Text("“\(project.title)”")
                .font(.system(.headline, design: .serif))
                .foregroundStyle(.primary)
                .lineLimit(2)

            if !project.subtitle.isEmpty {
                Text(project.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }
}

/// Artwork with a colored placeholder taken from the image's dominant color,
/// matching the web app's card background behavior.
///
/// Posters normally ship in the app bundle, so the common path is a local file
/// loaded directly; `AsyncImage` is only used for genuinely remote URLs.
struct PosterImage: View {
    let url: URL?
    var placeholderColor: String?

    var body: some View {
        // `Color.clear` takes whatever size the caller's aspect ratio proposes,
        // giving the overlaid artwork a bounded frame to fill and be clipped
        // against. Scaling the image directly leaves it unbounded, so it
        // spills out past the card.
        Color.clear
            .overlay {
                if let bundled {
                    bundled.resizable().scaledToFill()
                } else {
                    remote
                }
            }
            .clipped()
    }

    /// Bundled artwork, decoded straight off disk.
    private var bundled: Image? {
        guard let url, url.isFileURL,
              let image = UIImage(contentsOfFile: url.path) else { return nil }
        return Image(uiImage: image)
    }

    private var remote: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .success(let image):
                image.resizable().scaledToFill()
            case .failure:
                placeholder.overlay(Image(systemName: "photo").foregroundStyle(.white.opacity(0.6)))
            default:
                placeholder.overlay(ProgressView())
            }
        }
    }

    private var placeholder: some View {
        (Color(hex: placeholderColor) ?? Color.gray.opacity(0.2))
    }
}
