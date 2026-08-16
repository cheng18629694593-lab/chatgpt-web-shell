import Foundation

struct PromotionCandidate {
    let isOnChatGPTHost: Bool
    let isNearPageTop: Bool
    let containsPromotionPhrase: Bool
    let hasOpenControl: Bool
    let isInsideConversation: Bool
}

enum PromotionCandidatePolicy {
    static func shouldSuppress(_ candidate: PromotionCandidate) -> Bool {
        candidate.isOnChatGPTHost &&
            candidate.isNearPageTop &&
            candidate.containsPromotionPhrase &&
            candidate.hasOpenControl &&
            !candidate.isInsideConversation
    }
}

