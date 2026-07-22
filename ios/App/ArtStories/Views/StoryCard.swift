import SwiftUI
import ArtStoriesKit

/// Poster card used in the grid — mirrors the web `ProjectCard`.
struct StoryCard: View {
    let project: Project
    let base: URL

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            PosterImage(url: project.imageURL(base: base),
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

/// Remote image with a colored placeholder taken from the artwork's dominant
/// color, matching the web app's card background behavior.
struct PosterImage: View {
    let url: URL?
    var placeholderColor: String?

    var body: some View {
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
        .clipped()
    }

    private var placeholder: some View {
        (Color(hex: placeholderColor) ?? Color.gray.opacity(0.2))
    }
}
