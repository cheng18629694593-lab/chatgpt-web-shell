import Foundation

enum WebSessionState: Equatable {
    case loading
    case ready
    case recoveryRequired
}

enum LaunchAnimationPolicy {
    static func shouldShowLaunchAnimation(hasCompletedInitialLoad: Bool) -> Bool {
        !hasCompletedInitialLoad
    }
}

