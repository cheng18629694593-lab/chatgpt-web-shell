## Context

本仓库当前没有 iOS 应用实现或既有 OpenSpec 能力。参见 `proposal.md` 中的动机与范围：目标设备为 iOS 16.5、开发环境为 Windows、最终由 TrollStore 安装 IPA，且用户只有 ChatGPT 订阅，不能采用 API 客户端方案。

## Goals / Non-Goals

**Goals:**

- 在一个最小原生容器中稳定承载 ChatGPT 的正常网页登录与会话。
- 优化重复启动、切回应用和网页进程恢复时的感知速度。
- 将帐号凭据、Cookie 与聊天内容限制在 WebKit 的网站数据存储内。

**Non-Goals:**

- 不重建 ChatGPT 的聊天界面或调用 OpenAI API。
- 不模拟官方 App、篡改 User-Agent、抓取 Cookie、调用私有端点或绕过网页的强制兼容性/升级拦截。
- 不为其他用户提供服务端代理、远程配置或账号同步。

## Decisions

### 使用 SwiftUI 外壳与单个持久化 WKWebView

应用以 SwiftUI 承担生命周期、设置与恢复界面，使用单一 `WKWebView` 承载网页。WebView 使用默认的持久化网站数据存储，并在启动界面显示期间尽早创建和导航；切入后台后保留实例，只有 WebKit 内容进程被系统终止时才重建。

这使 Cookie、缓存和网页登录可在应用重启后复用，且避免每次回到前台重新解析整个网页。纯 Safari/PWA 无法提供同等的本地恢复控制；完全原生的 API 客户端需要用户没有的 API 计费凭据。

### 保持原始网页网络和身份流程

应用仅导航至 ChatGPT 的正常网页入口，不添加 API Key、代理、网页鉴权注入、Cookie 导出或 User-Agent 伪装。原生层不观察网页表单值、Cookie 或消息正文。

这种选择牺牲了对网页内部行为的控制，但使订阅登录维持在现有网页机制内，也避免将帐号秘密复制到本地自定义存储或第三方服务。

### 用最小原生控制面替代浏览器工具栏，并尊重安全区

网页占据应用的可用工作区，原生层提供低干扰的控制入口，包含后退、重新加载、清理网站数据和可移动控制按钮。根视图不忽略 iOS 安全区，使 iPhone 14 Pro Max 的网页顶部内容和控制都位于传感器区域下方；网页有可返回历史时才启用后退。清理数据前明确确认，并清除应用所管理的 WebKit 网站数据后重建未登录网页。

这保留必要的恢复和隐私控制，同时不重复实现 Safari 的地址栏、分享或标签页功能。

### 使用独立的网页壳应用图标

应用使用随工程打包的自定义图标，以便在 TrollStore 安装后能在主屏幕中识别。图标采用抽象网页/对话视觉，不复用官方 ChatGPT 图标、名称或 Bundle Identifier。

### 构建与分发保持可替换

项目部署目标设为 iOS 16.0，以覆盖 iOS 16.5。源码可在 Windows 编辑，但归档与 IPA 打包交由 macOS/Xcode 或 macOS CI 完成；TrollStore 仅用于用户设备上的安装测试。使用独立 Bundle Identifier，不冒充官方 ChatGPT 应用。

## Risks / Trade-offs

- [WebView 与 Safari 使用同一 WebKit，首个网络请求/服务端响应仍慢] → 预热 WebView、复用持久缓存和现有实例；不承诺降低服务器或网络延迟。
- [iOS 内存压力终止 WebKit 进程] → 监听终止事件，显示原生重新加载界面，并复用已有网站数据恢复。
- [网页要求新版官方客户端或改变登录策略] → 保留正常网页错误页面；不规避限制，并将其视为当前客户端不可用状态。
- [旧系统与 TrollStore 带来设备安全风险] → 应用不扩大权限、不嵌入密钥、不安装额外动态组件；用户自行维护设备安全。
- [Windows 无法本地运行 Xcode] → 在任务中把 macOS 构建验证作为明确前置条件，避免在 Windows 上承诺本地 IPA 编译。

## Migration Plan

1. 创建最小 iOS 项目并在 macOS 环境构建可安装测试包。
2. 在 iOS 16.5 真机验证登录、热启动、后台恢复和网页进程终止恢复。
3. 以独立 Bundle Identifier 打包 IPA，并通过 TrollStore 在用户设备上安装测试。
4. 如需回滚，卸载该独立应用即可；它不会修改官方 ChatGPT App 或 Safari 数据。应用内“清理网站数据”提供本应用 WebView 会话的可逆清理路径。

## Open Questions

- 无。
