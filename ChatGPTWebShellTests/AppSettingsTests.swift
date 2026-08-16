import XCTest
@testable import ChatGPTWebShell

final class AppSettingsTests: XCTestCase {
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: "AppSettingsTests")!
        defaults.removePersistentDomain(forName: "AppSettingsTests")
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: "AppSettingsTests")
        defaults = nil
        super.tearDown()
    }

    func testPromotionSuppressionDefaultsToEnabled() {
        XCTAssertTrue(AppSettings(defaults: defaults).hidePromotionBanner)
    }

    func testPromotionSuppressionPreferencePersists() {
        let settings = AppSettings(defaults: defaults)
        settings.hidePromotionBanner = false

        XCTAssertFalse(AppSettings(defaults: defaults).hidePromotionBanner)
    }
}

