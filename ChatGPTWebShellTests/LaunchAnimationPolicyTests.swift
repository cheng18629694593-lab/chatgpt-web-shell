import XCTest
@testable import ChatGPTWebShell

final class LaunchAnimationPolicyTests: XCTestCase {
    func testShowsAnimationBeforeInitialPageLoadCompletes() {
        XCTAssertTrue(LaunchAnimationPolicy.shouldShowLaunchAnimation(hasCompletedInitialLoad: false))
    }

    func testDoesNotShowAnimationAfterInitialPageLoadCompletes() {
        XCTAssertFalse(LaunchAnimationPolicy.shouldShowLaunchAnimation(hasCompletedInitialLoad: true))
    }
}
