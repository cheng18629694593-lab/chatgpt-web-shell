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
    @State private var dragTranslation = CGSize.zero
    @AppStorage("webShellControlOffsetX") private var controlOffsetX: Double = 0
    @AppStorage("webShellControlOffsetY") private var controlOffsetY: Double = 0

    var body: some View {
        ZStack(alignment: .topTrailing) {
            WebShellView(webView: shell.webView)

            if shell.sessionState == .recoveryRequired {
                RecoveryView(reload: shell.loadHome)
                    .padding(24)
            }

            GeometryReader { geometry in
                controlMenu(in: geometry.size)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            }

            if shell.isShowingLaunchAnimation {
                LaunchLoadingView()
                    .transition(.opacity)
                    .zIndex(2)
            }
        }
        .animation(.easeOut(duration: 0.28), value: shell.isShowingLaunchAnimation)
        .alert("清理 ChatGPT 网站数据？", isPresented: $showingClearConfirmation) {
            Button("取消", role: .cancel) {}
            Button("清理", role: .destructive) {
                shell.clearWebsiteData {}
            }
        } message: {
            Text("这会移除本应用中的 ChatGPT 网页登录状态和缓存。")
        }
    }

    private func controlMenu(in containerSize: CGSize) -> some View {
        let position = storedControlPosition
            .applying(translation: dragTranslation)
            .clamped(in: containerSize)

        return Menu {
            Button("返回", action: shell.goBack)
                .disabled(!shell.canGoBack)
            Button("重新加载", action: shell.reload)
            Toggle("隐藏 ChatGPT App 推广横幅", isOn: $settings.hidePromotionBanner)
            Button("重置控制位置", action: resetControlPosition)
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
        .padding(.top, FloatingControlPosition.verticalInset)
        .padding(.trailing, FloatingControlPosition.horizontalInset)
        .offset(x: position.x, y: position.y)
        .simultaneousGesture(
            DragGesture(minimumDistance: 8)
                .onChanged { value in
                    dragTranslation = value.translation
                }
                .onEnded { value in
                    let finalPosition = storedControlPosition
                        .applying(translation: value.translation)
                        .clamped(in: containerSize)
                    controlOffsetX = Double(finalPosition.x)
                    controlOffsetY = Double(finalPosition.y)
                    dragTranslation = .zero
                }
        )
        .accessibilityLabel("网页控制。可拖动以避开网页按钮")
    }

    private var storedControlPosition: FloatingControlPosition {
        FloatingControlPosition(x: CGFloat(controlOffsetX), y: CGFloat(controlOffsetY))
    }

    private func resetControlPosition() {
        controlOffsetX = 0
        controlOffsetY = 0
    }
}

private struct LaunchLoadingView: View {
    @State private var isPulsing = false

    var body: some View {
        ZStack {
            Color(red: 0.03, green: 0.06, blue: 0.06)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .stroke(.green.opacity(isPulsing ? 0.08 : 0.5), lineWidth: 2)
                        .frame(width: isPulsing ? 126 : 74, height: isPulsing ? 126 : 74)
                    Circle()
                        .fill(.green.opacity(0.16))
                        .frame(width: 72, height: 72)
                    Image(systemName: "sparkles")
                        .font(.system(size: 30, weight: .medium))
                        .foregroundStyle(.green)
                }
                .animation(.easeOut(duration: 1.25).repeatForever(autoreverses: false), value: isPulsing)

                VStack(spacing: 6) {
                    Text("ChatGPT")
                        .font(.title3.weight(.semibold))
                    Text("正在准备网页会话…")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                ProgressView()
                    .tint(.green)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("正在加载 ChatGPT 网页")
        .onAppear {
            isPulsing = true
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

