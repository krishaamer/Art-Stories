import XCTest
@testable import ArtStoriesKit

final class ArtStoriesKitTests: XCTestCase {
    private func makeStore() throws -> ProjectStore {
        try ProjectStore()
    }

    func testBundledContentDecodes() throws {
        let store = try makeStore()
        XCTAssertFalse(store.projects.isEmpty, "projects.json should decode into stories")
    }

    func testEveryStoryHasSlugAndTitle() throws {
        let store = try makeStore()
        for project in store.projects {
            XCTAssertFalse(project.slug.isEmpty, "\(project.id) missing slug")
            XCTAssertFalse(project.title.isEmpty, "\(project.id) missing title")
        }
    }

    func testStoriesAreFilteredByLocaleAndSortedByDate() throws {
        let store = try makeStore()
        let english = store.stories(for: .en)
        XCTAssertTrue(english.allSatisfy { $0.lang == "en" })
        let dates = english.compactMap { $0.createdAt }
        XCTAssertEqual(dates, dates.sorted(), "stories should be oldest-first")
    }

    func testLookupBySlugRoundTrips() throws {
        let store = try makeStore()
        guard let first = store.stories(for: .en).first else {
            return XCTFail("expected at least one English story")
        }
        let found = store.story(locale: .en, slug: first.slug)
        XCTAssertEqual(found?.id, first.id)
    }

    func testRelativeImagePathsResolveAgainstBase() {
        let base = ProjectStore.defaultContentBase
        let url = Project.resolve("/files/poster.jpg", base: base)
        XCTAssertEqual(url?.absoluteString, "https://www.artstories.gallery/files/poster.jpg")
    }

    func testAbsoluteImagePathsArePreserved() {
        let base = ProjectStore.defaultContentBase
        let url = Project.resolve("https://cdn.example.com/a.jpg", base: base)
        XCTAssertEqual(url?.absoluteString, "https://cdn.example.com/a.jpg")
    }

    func testAvailableLocalesAreNonEmpty() throws {
        let store = try makeStore()
        XCTAssertTrue(store.availableLocales.contains(.en))
    }

    func testAllStringsProvidedForEveryLocale() {
        for locale in ContentLocale.allCases {
            let s = Strings.of(locale)
            XCTAssertFalse(s.siteTitle.isEmpty)
            XCTAssertFalse(s.painting.isEmpty)
            XCTAssertFalse(s.film.isEmpty)
        }
    }

    // MARK: - Story body conversion

    func testPlainTextStripsTagsAndDecodesEntities() {
        let html = "<p>Me &amp; my friend</p><p>Second &ldquo;line&rdquo;</p>"
        let text = StoryText.plainText(from: html)
        XCTAssertEqual(text, "Me & my friend\n\nSecond “line”")
    }

    func testPlainTextDropsEmbedsEntirely() {
        let html = #"<p>Before</p><iframe src="//instagram.com/p/x/embed/"></iframe><p>After</p>"#
        let text = StoryText.plainText(from: html)
        XCTAssertFalse(text.lowercased().contains("iframe"))
        XCTAssertFalse(text.contains("instagram.com"))
        XCTAssertTrue(text.contains("Before"))
        XCTAssertTrue(text.contains("After"))
    }

    func testPlainTextTurnsLineBreaksIntoNewlines() {
        XCTAssertEqual(StoryText.plainText(from: "a<br>b"), "a\nb")
    }

    func testPlainTextCollapsesExcessBlankLines() {
        let text = StoryText.plainText(from: "<p>a</p><p></p><p></p><p>b</p>")
        XCTAssertFalse(text.contains("\n\n\n"))
    }

    func testEveryBundledBodyConvertsWithoutResidualMarkup() throws {
        let store = try makeStore()
        for project in store.projects {
            let text = StoryText.plainText(from: project.body)
            XCTAssertNil(
                text.range(of: "<[a-zA-Z/][^>]*>", options: .regularExpression),
                "residual markup in \(project.slug)"
            )
            XCTAssertNil(
                text.range(of: "&[a-z]+;", options: .regularExpression),
                "residual entity in \(project.slug)"
            )
        }
    }
}
