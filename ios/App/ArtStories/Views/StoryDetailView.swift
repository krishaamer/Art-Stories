import SwiftUI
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

                if !related.isEmpty {
                    Divider().padding(.vertical, 4)
                    Text(strings.moreArt).font(.system(.title2, design: .serif))
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 140), spacing: 12)],
                        spacing: 12
                    ) {
                        ForEach(related) { other in
                            NavigationLink(value: other) {
                                StoryCard(project: other, base: model.contentBase)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(project.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    /// The other stories in this language, matching the web page's "More art".
    private var related: [Project] {
        model.store.stories(for: model.locale).filter { $0.id != project.id }
    }

    private func displayHost(_ url: URL) -> String {
        guard let host = url.host else { return url.absoluteString }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }
}

/// Renders a legacy HTML story body as readable prose.
///
/// The conversion is done once when the view appears (rather than in a computed
/// property) so scrolling a long story doesn't re-strip the markup each frame.
struct StoryBodyText: View {
    let html: String

    @State private var text: String = ""

    var body: some View {
        Text(text)
            .font(.system(.body, design: .serif))
            .lineSpacing(6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .task(id: html) {
                text = StoryText.plainText(from: html)
            }
    }
}
