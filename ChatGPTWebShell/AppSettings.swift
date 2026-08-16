import Combine
import Foundation

final class AppSettings: ObservableObject {
    private enum Key {
        static let hidePromotionBanner = "hidePromotionBanner"
    }

    private let defaults: UserDefaults

    @Published var hidePromotionBanner: Bool {
        didSet {
            defaults.set(hidePromotionBanner, forKey: Key.hidePromotionBanner)
        }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if defaults.object(forKey: Key.hidePromotionBanner) == nil {
            self.hidePromotionBanner = true
        } else {
            self.hidePromotionBanner = defaults.bool(forKey: Key.hidePromotionBanner)
        }
    }
}

