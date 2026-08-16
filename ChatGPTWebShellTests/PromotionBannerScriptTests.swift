import XCTest
@testable import ChatGPTWebShell

final class PromotionBannerScriptTests: XCTestCase {
    func testScriptIsLimitedToChatGPTHosts() {
        XCTAssertTrue(PromotionBannerScript.source.contains("chatgpt\\\\.com"))
        XCTAssertTrue(PromotionBannerScript.source.contains("location.hostname"))
    }

    func testScriptUsesMultiplePromotionSignals() {
        XCTAssertTrue(PromotionBannerScript.source.contains("promotionPhrase"))
        XCTAssertTrue(PromotionBannerScript.source.contains("hasOpenControl"))
        XCTAssertTrue(PromotionBannerScript.source.contains("isInConversation"))
    }

    func testScriptObservesDynamicPageChanges() {
        XCTAssertTrue(PromotionBannerScript.source.contains("MutationObserver"))
        XCTAssertTrue(PromotionBannerScript.source.contains("data-chatgpt-web-shell-promotion-hidden"))
    }
}

