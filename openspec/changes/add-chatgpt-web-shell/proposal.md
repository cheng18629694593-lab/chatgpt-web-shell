## Why

ChatGPT 官方 iOS 客户端已不再支持用户的 iOS 16.5 设备，而 Safari 上的 ChatGPT 网页启动较慢、可用区域也会被浏览器控件和网页内的“在 ChatGPT App 中打开”提示占用。用户仅有 ChatGPT 订阅而没有 API 凭据，因此需要一个不调用 API、只在本机承载已登录网页的轻量客户端。

## What Changes

- 新增一个面向 iOS 16.5 的全屏 ChatGPT 网页壳，使用持久化 `WKWebView` 打开 `https://chatgpt.com`，由用户在应用内完成正常网页登录。
- 增加启动预热、持久网站数据和前后台复用策略，改善重复启动与返回应用时的加载体感。
- 增加一个仅对 ChatGPT 页面生效、可由用户开关的顶部 App 推广横幅隐藏功能；它在横幅动态插入后仍会生效，并避免影响聊天正文。
- 提供最小的本地控制能力：重新加载、网页后退、清理网站数据及横幅隐藏设置。
- 适配 iPhone 14 Pro Max 等带顶部传感器区域的设备：网页和原生控制均尊重安全区，保证页面顶部可点击。
- 增加独立的网页壳应用图标，不使用官方 ChatGPT 标识或 Bundle Identifier。
- 不实现 OpenAI API 调用、帐号会话导出、私有接口模拟、模型能力重建或服务端代理。

## Capabilities

### New Capabilities

- `chatgpt-web-shell`: 在 iOS 16.5 上以持久化、全屏 WebView 展示 ChatGPT 网页，并提供安全的本地浏览控制与加载恢复。
- `chatgpt-promotion-suppression`: 在本地 WebView 中可选地隐藏 ChatGPT 网页顶部的 App 推广横幅，不修改或读取账号会话和聊天内容。

### Modified Capabilities

- 无。

## Impact

- 新增 iOS 原生项目、SwiftUI/UIKit 容器、WebKit 和本地设置存储。
- 新增 App Icon 资源及 iPhone 安全区布局验证。
- 构建需使用 macOS/Xcode 或 macOS CI；Windows 仍可用于编辑与版本控制。
- 产物为供 TrollStore 安装和设备测试的 IPA；不需要 OpenAI API Key，也不增加外部后端、第三方 SDK 或网络代理。
