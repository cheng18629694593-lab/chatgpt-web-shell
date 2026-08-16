## Purpose

在不调用 OpenAI API 的前提下，为 iOS 16.5 用户提供一个全屏、持久登录的 ChatGPT 网页承载客户端，并在网页进程恢复时保持可预测的使用体验。

## ADDED Requirements

### Requirement: 全屏 ChatGPT 网页会话
系统 SHALL 在 iOS 16.5 及以上版本中以全屏工作区打开 `https://chatgpt.com`，且 SHALL 不显示 Safari 的地址栏、标签栏或分享栏。系统 SHALL 使用持久化网站数据，以便由网页自身完成的登录能够在后续启动时继续可用。系统 MUST 尊重设备顶部和底部安全区，不得将网页可交互内容或原生控制放在状态栏、灵动岛或 Home 指示器下方。

#### Scenario: 首次启动并登录
- **WHEN** 用户在没有现有网页会话的设备上启动应用
- **THEN** 系统显示 ChatGPT 的正常网页登录流程，且不要求用户输入 API Key

#### Scenario: 再次启动
- **WHEN** 用户此前已在网页中成功登录且未清理网站数据
- **THEN** 系统使用已保存的网站会话加载 ChatGPT，而不主动清除该会话

#### Scenario: iPhone 14 Pro Max 顶部交互
- **WHEN** 用户在 iPhone 14 Pro Max 上打开网页
- **THEN** 网页顶部内容从传感器区域下方开始布局，且右上角网页控制入口可点击

### Requirement: 网页会话加载与恢复
系统 SHALL 在应用启动时开始加载网页会话，并 SHALL 在应用从后台返回时优先恢复已有网页实例而非无条件重新导航。若网页内容进程不可恢复，系统 MUST 呈现重新加载入口，并使用保留的网站数据重新打开 ChatGPT。

#### Scenario: 从后台返回
- **WHEN** 用户在网页会话仍可用时从后台回到应用
- **THEN** 系统继续显示既有网页会话且不强制重新加载首页

#### Scenario: 网页进程终止
- **WHEN** 操作系统终止网页内容进程
- **THEN** 系统显示可操作的重新加载入口，且用户触发后可重新打开 ChatGPT

### Requirement: 本地网页控制
系统 SHALL 提供返回、重新加载和清理网站数据的本地控制入口。控制入口 MUST 可被用户移动以避开网页内容，且其位置 SHALL 在后续启动中保持。返回操作 MUST 仅在网页存在可返回历史时生效；清理网站数据 MUST 在执行前要求确认，且完成后 MUST 重新打开未登录的 ChatGPT 网页。

#### Scenario: 有历史记录时返回
- **WHEN** 用户打开 ChatGPT 内的另一网页页面后请求返回
- **THEN** 系统返回到上一网页历史项

#### Scenario: 清理网站数据
- **WHEN** 用户确认清理网站数据
- **THEN** 系统删除该应用保存的 ChatGPT 网站数据并加载新的登录状态网页

#### Scenario: 移动控制入口
- **WHEN** 用户拖动原生网页控制入口
- **THEN** 系统将其保持在可交互的安全区域内并保存位置

### Requirement: 独立应用图标
系统 SHALL 提供一个随 IPA 打包的独立应用图标。图标 MUST 用于标识此个人网页壳，且 MUST NOT 复制或伪装为官方 ChatGPT 应用图标。

#### Scenario: 安装后显示图标
- **WHEN** 用户通过 TrollStore 安装 IPA
- **THEN** iOS 主屏幕显示该网页壳的独立应用图标

### Requirement: 订阅账号与数据边界
系统 MUST 不要求、存储、导出或向第三方发送 OpenAI API Key、ChatGPT 登录密码、网页 Cookie 或聊天内容。网页登录和会话处理 MUST 仅在应用内嵌网页与 ChatGPT 的正常网页流程中进行。

#### Scenario: 网页登录
- **WHEN** 用户在应用内完成 ChatGPT 网页登录
- **THEN** 系统不在原生界面中读取或展示登录凭据、Cookie 或聊天内容

