import XCTest
@testable import ChatGPTWebShell

final class PromotionCandidatePolicyTests: XCTestCase {
    func testSuppressesOnlyCompleteTopPromotionCandidate() {
        let candidate = PromotionCandidate(
            isOnChatGPTHost: true,
            isNearPageTop: true,
            containsPromotionPhrase: true,
            hasOpenControl: true,
            isInsideConversation: false
        )

        XCTAssertTrue(PromotionCandidatePolicy.shouldSuppress(candidate))
    }

    func testDoesNotSuppressSimilarTextInConversation() {
        let candidate = PromotionCandidate(
            isOnChatGPTHost: true,
            isNearPageTop: true,
            containsPromotionPhrase: true,
            hasOpenControl: true,
            isInsideConversation: true
        )

        XCTAssertFalse(PromotionCandidatePolicy.shouldSuppress(candidate))
    }

    func testDoesNotSuppressIncompleteOrOffHostCandidate() {
        let missingButton = PromotionCandidate(
            isOnChatGPTHost: true,
            isNearPageTop: true,
            containsPromotionPhrase: true,
            hasOpenControl: false,
            isInsideConversation: false
        )
        let offHost = PromotionCandidate(
            isOnChatGPTHost: false,
            isNearPageTop: true,
            containsPromotionPhrase: true,
            hasOpenControl: true,
            isInsideConversation: false
        )

        XCTAssertFalse(PromotionCandidatePolicy.shouldSuppress(missingButton))
        XCTAssertFalse(PromotionCandidatePolicy.shouldSuppress(offHost))
    }
}
