import XCTest

final class RootFugueUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
    func testCreateObserveRelaunch() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-rf-ui-test", "-rf-ui-reset", "-rf-reset-welcome"]
        app.launch()
        XCTAssertTrue(app.buttons["welcomeContinue"].waitForExistence(timeout: 10))
        app.buttons["welcomeContinue"].tap()
        app.buttons["welcomeFinish"].tap()
        XCTAssertTrue(app.buttons["newTrial"].waitForExistence(timeout: 6))
        app.buttons["newTrial"].tap()
        let name = app.textFields["trialName"]
        XCTAssertTrue(name.waitForExistence(timeout: 4))
        let save = app.buttons["saveTrial"]
        if !save.isHittable { app.swipeUp() }
        save.tap()
        XCTAssertTrue(app.staticTexts["validationError"].exists)
        name.tap(); name.typeText("QA cutting")
        let plant = app.textFields["trialSpecies"]
        plant.tap(); plant.typeText("Pothos")
        XCTAssertTrue(app.buttons["saveTrialNavigation"].isHittable)
        app.buttons["saveTrialNavigation"].tap()
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "QA cutting")).firstMatch.waitForExistence(timeout: 5))
        app.terminate()
        app.launchArguments = ["-rf-ui-test"]
        app.launch()
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "QA cutting")).firstMatch.waitForExistence(timeout: 8))
        app.tabBars.buttons["Trials"].tap()
        let row = app.buttons.containing(NSPredicate(format: "label CONTAINS %@", "QA cutting")).firstMatch
        if row.exists { row.tap() } else { app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "QA cutting")).firstMatch.tap() }
        let add = app.buttons["addObservation"]
        if !add.isHittable { app.swipeUp() }
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        add.tap()
        let note = app.textFields["observationNote"].exists ? app.textFields["observationNote"] : app.textViews["observationNote"]
        XCTAssertTrue(note.waitForExistence(timeout: 5)); note.tap(); note.typeText("New root tips")
        XCTAssertTrue(app.buttons["saveObservationNavigation"].isHittable)
        app.buttons["saveObservationNavigation"].tap()
        app.swipeUp()
        XCTAssertTrue(app.staticTexts["New root tips"].waitForExistence(timeout: 5))
        app.tabBars.buttons["Compare"].tap()
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "0/1 rooted")).firstMatch.exists || app.staticTexts["No rooted trials yet"].exists)
        app.tabBars.buttons["Awards"].tap()
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "First Cutting")).firstMatch.waitForExistence(timeout: 4))
        app.tabBars.buttons["Settings"].tap()
        XCTAssertTrue(app.switches["inchUnits"].waitForExistence(timeout: 4))
    }
    #if !DEBUG
    func testReleaseWelcomeStartsEmpty() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["welcomeContinue"].waitForExistence(timeout: 10))
        app.buttons["welcomeContinue"].tap()
        XCTAssertFalse(app.buttons["Explore with sample data"].exists)
        let welcome = XCTAttachment(screenshot: app.screenshot()); welcome.name = "Release onboarding"; welcome.lifetime = .keepAlways; add(welcome)
        app.buttons["welcomeFinish"].tap()
        XCTAssertTrue(app.staticTexts["Your fieldbook is blank."].waitForExistence(timeout: 8))
        let empty = XCTAttachment(screenshot: app.screenshot()); empty.name = "Release fieldbook empty"; empty.lifetime = .keepAlways; add(empty)
    }
    #endif

}
