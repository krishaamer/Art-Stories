import XCTest

/// Smoke test that runs the real app on a simulator: the story grid renders,
/// and tapping a story opens its detail screen. Screenshots are attached so a
/// run doubles as a visual check.
final class ArtStoriesUITests: XCTestCase {
    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testOpeningAStoryFromTheGrid() {
        let app = XCUIApplication()
        app.launch()

        let masthead = app.staticTexts["Soia Atxi"]
        XCTAssertTrue(masthead.waitForExistence(timeout: 10), "story list did not appear")

        attach(app.screenshot(), named: "story-list")

        // The grid cards are buttons wrapping each poster; the first one is the
        // oldest English story.
        let firstStory = app.buttons.containing(
            NSPredicate(format: "label CONTAINS[c] %@", "Slingshot")
        ).firstMatch
        XCTAssertTrue(firstStory.waitForExistence(timeout: 5), "no story card found")
        firstStory.tap()

        // The detail screen shows the painting section heading.
        let painting = app.staticTexts["Painting"]
        XCTAssertTrue(painting.waitForExistence(timeout: 10), "story detail did not open")

        attach(app.screenshot(), named: "story-detail")

        // Scroll to the artwork so the screenshot also covers image loading on
        // the detail screen, not just the prose.
        while !painting.isHittable {
            app.swipeUp()
        }
        app.swipeUp()
        attach(app.screenshot(), named: "story-detail-artwork")
    }

    private func attach(_ screenshot: XCUIScreenshot, named name: String) {
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
