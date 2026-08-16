import SwiftUI

@main
struct ChatGPTWebShellApp: App {
    @StateObject private var shell: WebShellStore

    init() {
        _shell = StateObject(wrappedValue: WebShellStore())
    }

    var body: some Scene {
        WindowGroup {
            WebShellScreen(shell: shell)
        }
    }
}

