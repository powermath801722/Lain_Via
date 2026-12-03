//
//  Lain_Via_Catholic_App_Design_2026UITests.swift
//  Lain_Via_Catholic_App_Design_2026UITests
//
//  Created by Jacob Ignatius Lain on 10/14/26.
//
//  A single launch smoke test. The template's launch-performance test was
//  removed because it relaunches the app repeatedly and made every test run
//  slow without checking anything about Via itself.
//

import XCTest
import XCUIAutomation

final class Lain_Via_Catholic_App_Design_2026UITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// Launches once, confirms each tab can be reached, that every tab but
    /// Home has a back button to Home and no gear in its navigation bar, that More holds the account,
    /// the calendar, Quiet Mode, Mass Mode, and Settings, that Settings holds
    /// Prototype testing, and that the product charter can be found in More ›
    /// Settings › About Via. `-ViaUITesting` starts past onboarding.
    @MainActor
    func testEveryTabOpensAndCharterIsReachable() throws {
        // If an earlier run left a seasonal icon in place, iOS confirms the
        // change back with a system notice; dismiss it rather than stall on it.
        addUIInterruptionMonitor(withDescription: "App icon changed") { alert in
            let ok = alert.buttons["OK"]
            guard ok.exists else { return false }
            ok.tap()
            return true
        }

        let app = XCUIApplication()
        // No animations: XCTest need not wait for the tab bar's spring or the
        // glass morphs to settle, which keeps the run fast and steady.
        app.launchArguments.append("-ViaUITesting")
        app.launch()

        for identifier in ["home", "practice", "parish", "give", "learn", "more"] {
            let tab = app.buttons["tab.\(identifier)"]
            XCTAssertTrue(tab.waitForExistence(timeout: 5), "Missing tab: \(identifier)")
            tab.tap()
            XCTAssertTrue(tab.isSelected, "Tab did not select: \(identifier)")
            XCTAssertFalse(app.navigationBars.buttons["Settings"].exists,
                           "The \(identifier) tab still has a Settings button in its navigation bar")
            // A tab's first screen has no system back button (that would
            // mean a second navigation controller around it). Every tab but
            // Home has one way back: the Home button.
            XCTAssertFalse(app.navigationBars.buttons["BackButton"].exists,
                           "The \(identifier) tab opens with a system back button")
            XCTAssertEqual(app.buttons["tab.backToHome"].exists, identifier != "home",
                           "The \(identifier) tab's back button to Home is missing or misplaced")
        }

        // More: the account first, then every other destination and the modes.
        XCTAssertTrue(app.descendants(matching: .any)["Account"].firstMatch.waitForExistence(timeout: 5),
                      "Missing Account in More")
        for row in ["Calendar", "Quiet Mode", "Mass Mode", "Settings"] {
            let element = startingWith(row, in: app)
            XCTAssertTrue(scrollIntoClearView(element, in: app), "Missing \(row) in More")
        }

        let settings = startingWith("Settings", in: app)
        XCTAssertTrue(scrollIntoClearView(settings, in: app))
        settings.tap()

        // Observers reach the usability tools from Settings.
        let testingPane = startingWith("Test with users", in: app)
        XCTAssertTrue(scrollIntoClearView(testingPane, in: app), "Test with users not found in Settings")
        testingPane.tap()
        XCTAssertTrue(app.navigationBars["Test with users"].waitForExistence(timeout: 5),
                      "Prototype testing did not open")
        let back = app.navigationBars["Test with users"].buttons["BackButton"]
        XCTAssertTrue(back.waitForExistence(timeout: 5), "No way back from Prototype testing")
        back.tap()

        // The pane row's label combines its title and subtitle, so match the start.
        let aboutPane = startingWith("About Via", in: app)
        XCTAssertTrue(scrollIntoClearView(aboutPane, in: app), "About Via not found in Settings")
        aboutPane.tap()

        let charterLink = app.buttons["Why Via works the way it does"].firstMatch
        XCTAssertTrue(charterLink.waitForExistence(timeout: 5), "Charter link not found in About Via")
        charterLink.tap()
        XCTAssertTrue(app.navigationBars["Charter"].waitForExistence(timeout: 5),
                      "Charter did not open")
    }

    /// The first control whose label starts with `text` — list rows combine a
    /// title and its subtitle into one label.
    private func startingWith(_ text: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH %@ AND (elementType == %d OR elementType == %d OR elementType == %d)",
                                  text, XCUIElement.ElementType.button.rawValue,
                                  XCUIElement.ElementType.switch.rawValue, XCUIElement.ElementType.cell.rawValue))
            .firstMatch
    }

    /// Scrolls until the element is on screen and above the floating tab bar,
    /// which `isHittable` alone does not account for. A handful of swipes is
    /// enough for any list in Via; more would only mean the element is missing.
    private func scrollIntoClearView(_ element: XCUIElement, in app: XCUIApplication) -> Bool {
        let window = app.windows.firstMatch
        let clearBottom = window.frame.maxY - 110
        for _ in 0..<8 {
            if element.exists, element.isHittable, element.frame.maxY < clearBottom { return true }
            app.swipeUp()
        }
        return element.exists && element.isHittable && element.frame.maxY < clearBottom
    }
}
