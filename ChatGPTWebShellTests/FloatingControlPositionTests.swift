import CoreGraphics
import XCTest
@testable import ChatGPTWebShell

final class FloatingControlPositionTests: XCTestCase {
    func testPositionStaysWithinInteractiveContainer() {
        let position = FloatingControlPosition(x: -999, y: 999)
            .clamped(in: CGSize(width: 430, height: 900))

        XCTAssertEqual(position.x, -354)
        XCTAssertEqual(position.y, 832)
    }

    func testPositionAllowsMovingAwayFromTopRightCorner() {
        let position = FloatingControlPosition(x: -120, y: 250)
            .clamped(in: CGSize(width: 430, height: 900))

        XCTAssertEqual(position, FloatingControlPosition(x: -120, y: 250))
    }

    func testPositionRemainsAtOriginWhenContainerIsTooSmall() {
        let position = FloatingControlPosition(x: -20, y: 20)
            .clamped(in: CGSize(width: 40, height: 40))

        XCTAssertEqual(position, FloatingControlPosition())
    }
}
