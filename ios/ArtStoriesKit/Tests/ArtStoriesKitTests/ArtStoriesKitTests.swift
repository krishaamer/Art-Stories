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
        for locale in Locale.allCases {
            let s = Strings.of(locale)
            XCTAssertFalse(s.siteTitle.isEmpty)
            XCTAssertFalse(s.painting.isEmpty)
            XCTAssertFalse(s.film.isEmpty)
        }
    }
}
