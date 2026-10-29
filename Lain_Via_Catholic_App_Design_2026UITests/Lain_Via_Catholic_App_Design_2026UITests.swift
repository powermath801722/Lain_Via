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

    /// Launches once and confirms each of the five destinations can be reached.
    @MainActor
    func testEveryTabOpens() throws {
        let app = XCUIApplication()
        app.launch()

        for title in ["Home", "Practice", "Parish", "Give", "Learn"] {
            let tab = app.tabBars.buttons[title]
            XCTAssertTrue(tab.waitForExistence(timeout: 5), "Missing tab: \(title)")
            tab.tap()
            XCTAssertTrue(tab.isSelected, "Tab did not select: \(title)")
        }
    }
}
