import SwiftUI

@main
struct ChatGPTWebShellApp: App {
    @StateObject private var settings: AppSettings
    @StateObject private var shell: WebShellStore

    init() {
        let settings = AppSettings()
        _settings = StateObject(wrappedValue: settings)
        _shell = StateObject(wrappedValue: WebShellStore(settings: settings))
    }

    var body: some Scene {
        WindowGroup {
            WebShellScreen(settings: settings, shell: shell)
        }
    }
}

