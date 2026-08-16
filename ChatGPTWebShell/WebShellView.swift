import SwiftUI
import WebKit

struct WebShellView: UIViewRepresentable {
    let webView: WKWebView

    func makeUIView(context: Context) -> WKWebView {
        webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct WebShellScreen: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var shell: WebShellStore
    @State private var showingClearConfirmation = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            WebShellView(webView: shell.webView)
                .ignoresSafeArea()

            if shell.sessionState == .recoveryRequired {
                RecoveryView(reload: shell.loadHome)
                    .padding(24)
            }

            Menu {
                Button("返回", action: shell.goBack)
                    .disabled(!shell.canGoBack)
                Button("重新加载", action: shell.reload)
                Toggle("隐藏 ChatGPT App 推广横幅", isOn: $settings.hidePromotionBanner)
                Divider()
                Button("清理网站数据", role: .destructive) {
                    showingClearConfirmation = true
                }
            } label: {
                Image(systemName: "ellipsis.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                    .padding(12)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .padding(.top, 8)
            .padding(.trailing, 12)
            .accessibilityLabel("网页控制")
        }
        .alert("清理 ChatGPT 网站数据？", isPresented: $showingClearConfirmation) {
            Button("取消", role: .cancel) {}
            Button("清理", role: .destructive) {
                shell.clearWebsiteData {}
            }
        } message: {
            Text("这会移除本应用中的 ChatGPT 网页登录状态和缓存。")
        }
    }
}

private struct RecoveryView: View {
    let reload: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "arrow.clockwise.icloud")
                .font(.largeTitle)
            Text("网页需要重新加载")
                .font(.headline)
            Text("iOS 已释放网页内容。重新加载不会主动清除你的网页登录状态。")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("重新加载", action: reload)
                .buttonStyle(.borderedProminent)
        }
        .padding(24)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
        .shadow(radius: 12)
    }
}

