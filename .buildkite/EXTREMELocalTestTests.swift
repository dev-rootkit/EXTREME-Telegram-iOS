import XCTest
import EXTREME

final class EXTREMELocalTestTests: XCTestCase {
    func testIndependentRuns() throws {
        for phrase in ["Привет, EXTREME!", "Test 🔁"] {
            let checks = try EXTREMELocalTest.run(text: phrase)
            XCTAssertEqual(checks.count, 5)
            XCTAssertFalse(checks.joined().contains(phrase))
        }
    }

    func testInvalidInput() {
        XCTAssertThrowsError(try EXTREMELocalTest.run(text: "   "))
        XCTAssertThrowsError(try EXTREMELocalTest.run(text: String(repeating: "я", count: 49)))
    }
}
