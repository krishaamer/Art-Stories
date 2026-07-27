import SwiftUI
import ArtStoriesKit

/// Home screen: the masthead, a language switcher, and the grid of stories —
/// the iOS counterpart of the web app's `/[locale]` page.
struct StoryListView: View {
    @EnvironmentObject private var model: AppModel

    private let columns = [GridItem(.adaptive(minimum: 160), spacing: 16)]

    var body: some View {
        let strings = Strings.of(model.locale)

        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Text("Soia Atxi")
                        .font(.system(size: 44, weight: .heavy, design: .serif))
                        .foregroundStyle(Color.brand)
                        .padding(.top, 8)

                    let stories = model.store.stories(for: model.locale)

                    if stories.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "paintpalette")
                                .font(.largeTitle)
                                .foregroundStyle(.secondary)
                            Text(strings.notFound).foregroundStyle(.secondary)
                        }
                        .padding(.top, 48)
                    } else {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(stories) { project in
                                NavigationLink(value: project) {
                                    StoryCard(project: project, base: model.contentBase)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.bottom, 32)
            }
            .navigationTitle(strings.siteTitle)
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Project.self) { project in
                StoryDetailView(project: project)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    // A bare Picker stretches across the whole bar here; a Menu
                    // wrapping it keeps the control compact.
                    Menu {
                        Picker("Language", selection: $model.locale) {
                            ForEach(model.store.availableLocales) { locale in
                                Text(locale.displayName).tag(locale)
                            }
                        }
                    } label: {
                        Label(model.locale.displayName, systemImage: "globe")
                            .labelStyle(.titleAndIcon)
                    }
                }
            }
        }
        .tint(Color.brand)
    }
}
