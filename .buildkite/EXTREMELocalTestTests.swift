import XCTest
import EXTREME

final class EXTREMELocalTestTests: XCTestCase {
    func testIndependentRuns() throws {
        for phrase in ["Привет, EXTREME!", "Test 🔁"] {
            var progress: [Int] = []
            let checks = try EXTREMELocalTest.run(text: phrase) { progress.append($0) }
            XCTAssertEqual(progress, [1, 2, 3, 4, 5])
            XCTAssertEqual(checks.count, 5)
            XCTAssertFalse(checks.joined().contains(phrase))
        }
    }

    func testInvalidInput() {
        XCTAssertThrowsError(try EXTREMELocalTest.run(text: "   "))
        XCTAssertThrowsError(try EXTREMELocalTest.run(text: String(repeating: "я", count: 49)))
    }
}
