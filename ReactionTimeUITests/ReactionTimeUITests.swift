import XCTest

final class ReactionTimeUITests: XCTestCase {
    private let app = XCUIApplication()
    /// How long to wait for something that must appear. A busy build machine can freeze
    /// a simulator for most of a minute, so this is far longer than the app ever needs.
    private let patience: TimeInterval = 90

    override func setUp() {
        continueAfterFailure = false
        // Launch arguments override user defaults, which keeps these rounds short.
        app.launchArguments = ["-goesPerRound", "2", "-maximumDelay", "2"]
    }

    @MainActor
    func testPracticeRoundIsScoredAndSaved() {
        app.launch()
        attachScreenshot("home")
        app.buttons["Practice"].firstMatch.tap()

        let surface = app.descendants(matching: .any)["surface"]
        XCTAssertTrue(surface.waitForExistence(timeout: patience))
        // The first tap starts the round. The second lands well inside the shortest wait,
        // so it has to be a false start. Two separate taps can be seconds apart on a slow machine.
        surface.doubleTap()
        attachScreenshot("false-start", whenShowing: "False start!")

        // Leaves the second go alone, so it times out.
        attachScreenshot("changed", whenShowing: "TAP!")
        XCTAssertTrue(app.staticTexts["Your average"].waitForExistence(timeout: patience))
        attachScreenshot("solo-result")
        XCTAssertTrue(app.staticTexts["Go 1, False start (+500 ms)"].exists)
        XCTAssertTrue(app.staticTexts["Go 2, Missed (+2000 ms)"].exists)
        // A false start counts as 500 ms and a miss as 2000 ms.
        XCTAssertTrue(app.staticTexts["1250.0 ms"].exists)

        // A second round, because the chart needs two.
        app.buttons["Play again"].tap()
        XCTAssertTrue(surface.waitForExistence(timeout: patience))
        surface.doubleTap()
        XCTAssertTrue(app.staticTexts["Your average"].waitForExistence(timeout: patience))

        app.buttons["Done"].tap()
        app.buttons["History"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Rounds"].waitForExistence(timeout: patience))
        XCTAssertTrue(app.staticTexts["Average per round, in milliseconds"].exists)
        attachScreenshot("history")

        app.buttons["League"].firstMatch.tap()
        XCTAssertTrue(app.switches["Share my league scores"].waitForExistence(timeout: patience))
        attachScreenshot("league")

        app.buttons["Settings"].firstMatch.tap()
        XCTAssertTrue(app.switches["Save my results"].waitForExistence(timeout: patience))
        attachScreenshot("settings")
    }

    @MainActor
    func testFourPlayersShareTheScreen() {
        app.launchArguments += ["-playerCount", "4", "-playerName2", "Ada"]
        app.launch()
        app.buttons["Multiplayer"].firstMatch.tap()
        attachScreenshot("multiplayer-setup")
        app.buttons["Start"].firstMatch.tap()

        let surface = app.descendants(matching: .any)["surface"]
        XCTAssertTrue(surface.waitForExistence(timeout: patience))
        // Bottom right is the fourth player. The first tap starts the round.
        surface.coordinate(withNormalizedOffset: CGVector(dx: 0.75, dy: 0.75)).doubleTap()
        attachScreenshot("four-players", whenShowing: "TAP!")
        XCTAssertTrue(app.staticTexts["Final table"].waitForExistence(timeout: patience))
        let falseStart = NSPredicate(format: "label CONTAINS 'Player 4' AND label CONTAINS 'false starts: 1'")
        XCTAssertTrue(app.descendants(matching: .any).matching(falseStart).firstMatch.exists)
        // Nobody reacted in time, so nobody scored.
        XCTAssertTrue(app.staticTexts["Nobody wins!"].exists)
        attachScreenshot("multiplayer-result")
    }

    /// Uses made-up results, so that every screen has something to show.
    @MainActor
    func testStoppingAndResumingALeagueRound() {
        app.launchArguments += ["-sampleData"]
        app.launch()
        app.buttons["History"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Average per round, in milliseconds"].waitForExistence(timeout: patience))
        attachScreenshot("sample-history")
        app.buttons["League"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["Days played, 12 of the last 30"].waitForExistence(timeout: patience))
        attachScreenshot("sample-league")

        app.buttons["Play"].firstMatch.tap()
        app.buttons["League round"].firstMatch.tap()
        let surface = app.descendants(matching: .any)["surface"]
        XCTAssertTrue(surface.waitForExistence(timeout: patience))
        surface.doubleTap()
        // Leaving the app pauses the round, and the unfinished go is played again.
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.buttons["Resume"].waitForExistence(timeout: patience))
        attachScreenshot("paused")
        app.buttons["Resume"].tap()

        // Taps until the round is over, mostly making false starts.
        for _ in 0..<60 where !app.staticTexts["Your average"].exists {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)).tap()
        }
        XCTAssertTrue(app.staticTexts["Your average"].waitForExistence(timeout: patience))
        XCTAssertTrue(app.staticTexts["Best round today"].exists)
        attachScreenshot("league-result")
    }

    /// Takes a screenshot of a message that shows for only a couple of seconds.
    /// A slow machine can miss it, so check the final results rather than these messages.
    @MainActor
    private func attachScreenshot(_ name: String, whenShowing message: String) {
        if app.staticTexts[message].waitForExistence(timeout: 5) {
            attachScreenshot(name)
        }
    }

    @MainActor
    private func attachScreenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
