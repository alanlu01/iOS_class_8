import XCTest

final class ClockRowsTests: XCTestCase {
    func testScrollAndEdit() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.navigationBars["世界時鐘"].waitForExistence(timeout: 10))
        let berlin = app.staticTexts.containing(NSPredicate(format: "label CONTAINS '柏林'")).firstMatch
        XCTAssertFalse(berlin.isHittable)
        app.swipeUp()
        XCTAssertTrue(berlin.isHittable)
        app.swipeDown()
        app.buttons["加入城市"].tap()
        app.buttons["曼谷"].tap()
        app.buttons["編輯"].tap()
        XCTAssertTrue(app.buttons["移除曼谷"].exists)
        app.buttons["移除台北"].tap()
        XCTAssertTrue(app.buttons["移除台北"].waitForNonExistence(timeout: 3))
        app.buttons["完成"].tap()
    }
}
