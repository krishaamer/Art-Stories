import SwiftUI
import UIKit
import ArtStoriesKit

/// Full story: body text, the painting, and the film — the iOS counterpart of
/// the web `/[locale]/[slug]` page.
struct StoryDetailView: View {
    @EnvironmentObject private var model: AppModel
    let project: Project

    var body: some View {
        let strings = Strings.of(model.locale)

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("“\(project.title)”")
                    .font(.system(size: 32, weight: .heavy, design: .serif))

                if let author = project.author {
                    Text(author).font(.subheadline).foregroundStyle(.secondary)
                }

                // Legacy bodies contain HTML; render as an attributed string,
                // falling back to plain text if parsing fails.
                StoryBodyText(html: project.body)

                if let link = project.link, let url = URL(string: link) {
                    Link(displayHost(url), destination: url)
                        .font(.system(.body, design: .serif))
                        .foregroundStyle(Color.brand)
                }

                Divider().padding(.vertical, 4)

                Text(strings.painting).font(.system(.title2, design: .serif))
                PosterImage(url: project.paintingURL(base: model.contentBase),
                            placeholderColor: project.image?.primaryColor)
                    .aspectRatio(3.0 / 4.0, contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                if let video = project.videoURL {
                    Text(strings.film).font(.system(.title2, design: .serif))
                    Link(destination: video) {
                        Label("Watch the film", systemImage: "play.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.brand.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .tint(Color.brand)
                }
            }
            .padding()
        }
        .navigationTitle(project.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func displayHost(_ url: URL) -> String {
        url.host()?.replacingOccurrences(of: "www.", with: "") ?? url.absoluteString
    }
}

/// Renders the legacy HTML story body. Uses `NSAttributedString`'s HTML
/// importer; if that fails (or on stripping), shows the tags removed.
struct StoryBodyText: View {
    let html: String

    var body: some View {
        Text(rendered)
            .font(.system(.body, design: .serif))
            .lineSpacing(6)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var rendered: AttributedString {
        if let data = html.data(using: .utf8),
           let ns = try? NSAttributedString(
                data: data,
                options: [.documentType: NSAttributedString.DocumentType.html,
                          .characterEncoding: String.Encoding.utf8.rawValue],
                documentAttributes: nil),
           let attributed = try? AttributedString(ns, including: \.uiKit) {
            return attributed
        }
        // Fallback: strip tags for a plain-text approximation.
        let stripped = html.replacingOccurrences(
            of: "<[^>]+>", with: "", options: .regularExpression)
        return AttributedString(stripped)
    }
}
