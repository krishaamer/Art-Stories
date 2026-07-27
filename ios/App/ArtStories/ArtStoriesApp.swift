import SwiftUI
import ArtStoriesKit

@main
struct ArtStoriesApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            StoryListView()
                .environmentObject(model)
        }
    }
}

/// App-wide state: the loaded content and the selected locale.
final class AppModel: ObservableObject {
    let store: ProjectStore
    @Published var locale: ContentLocale

    init() {
        // Content is bundled with ArtStoriesKit; if decoding ever fails we fall
        // back to an empty store so the UI degrades gracefully rather than crashing.
        let loaded = (try? ProjectStore()) ?? ProjectStore(projects: [])
        self.store = loaded
        self.locale = loaded.availableLocales.first ?? .default
    }

    var contentBase: URL { ProjectStore.defaultContentBase }
}
