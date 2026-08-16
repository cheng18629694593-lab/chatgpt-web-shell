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

## 从 Windows 一键发布到 GitHub

首次使用前，在仓库根目录设置一次 Git 身份（邮箱使用 GitHub 已验证邮箱）：

```powershell
git config user.name "你的 GitHub 显示名"
git config user.email "你的 GitHub 已验证邮箱"
```

如果你正停留在 Vim 的 Git 提交信息编辑器中，先按 `Esc`，输入 `:q!`，再按回车退出。之后双击 `Scripts\\push-to-github.cmd` 即可发布。

也可以从 PowerShell 运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\Scripts\push-to-github.ps1 -CommitMessage "描述本次修改"
```

脚本会自动恢复中断的 rebase、提交当前变更、保留远程 `main` 的历史并推送到 `cheng18629694593-lab/chatgpt-web-shell`。它不使用强制推送、不打开 Vim；对于 GitHub 自动生成的首次 README，它会保留项目版 README。远程存在其他文件或合并冲突时，脚本会停止而不覆盖它们。

## 真机横幅诊断

Debug 构建可调用 `WebShellStore.logPromotionDiagnostics()`，它只记录屏幕顶部、已匹配 App 推广文案的候选元素结构。它不会记录 Cookie、凭据或聊天内容。首次真机测试后，用诊断结果细化 `PromotionBannerScript` 的规则。
