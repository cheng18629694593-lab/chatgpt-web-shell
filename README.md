# ChatGPT Web Shell

一个仅供个人使用的 iOS 16+ ChatGPT 网页壳。它使用 WebKit 的正常网页登录流程，**不使用 OpenAI API、API Key、代理、Cookie 导出或私有接口**。

## 行为

- 全屏、持久化 `WKWebView` 打开 `https://chatgpt.com`。
- 缓存和网页登录由 WebKit 的应用内网站数据存储管理。
- 顶部菜单提供返回、重新加载、清理网站数据和“隐藏 ChatGPT App 推广横幅”开关。
- 横幅处理仅在 `chatgpt.com` 中运行；根据顶部位置、推广文案与“打开”控件组合判断，不以聊天消息文字作为唯一条件。

## 在 macOS 上构建

Windows 可用于编辑代码；iOS 编译与 IPA 打包必须在 macOS/Xcode 环境或 GitHub Actions 的 macOS runner 上进行。

1. 安装 Xcode 和 XcodeGen：`brew install xcodegen`
2. 在仓库根目录运行：`xcodegen generate`
3. 运行模拟器测试：

   ```bash
   xcodebuild test -project ChatGPTWebShell.xcodeproj -scheme ChatGPTWebShell -destination 'platform=iOS Simulator,name=iPhone 16 Pro'
   ```

4. 构建未签名设备 `.app`：

   ```bash
   xcodebuild build -project ChatGPTWebShell.xcodeproj -scheme ChatGPTWebShell -configuration Release -sdk iphoneos -derivedDataPath DerivedData CODE_SIGNING_ALLOWED=NO
   ```

5. 打包 IPA：

   ```bash
   bash Scripts/package-ipa.sh DerivedData/Build/Products/Release-iphoneos/ChatGPTWebShell.app dist/ChatGPTWebShell.ipa
   ```

GitHub Actions 工作流会执行相同流程并上传 IPA 工件。安装和签名适配请在自己的 TrollStore 设备上完成；本项目不伪装官方 ChatGPT App。

## 真机横幅诊断

Debug 构建可调用 `WebShellStore.logPromotionDiagnostics()`，它只记录屏幕顶部、已匹配 App 推广文案的候选元素结构。它不会记录 Cookie、凭据或聊天内容。首次真机测试后，用诊断结果细化 `PromotionBannerScript` 的规则。
