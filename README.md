# SwiftTime

macOS 人生时间 / 进度可视化应用（SwiftUI，Swift 6，macOS 15+）。当前版本 **1.0**。

上游仓库：<https://github.com/whynbnb/SwiftTime> · 开源协议：MIT

功能：年/月/周/日进度、人生周网格、统计卡片（人生年表与周表可按中国古代年龄称谓——三十而立、四十不惑、五十知天命、六十耳顺、七十古稀、八十耄耋、百岁期颐——着色，设置中可关闭；鼠标悬停格子会高亮该格，并在标题下方显示对应的日期范围）；Forebruary 风格的万年历（月份窗口可自由拖动，松手自动校准到最近的月份位置；自动识别月份，识别不出显示“-”；同一位置对应的多个月份会直接列出，点击即可切换；支持年/月直接切换，带实时时钟）；界面支持中英文切换（跟随系统 / 中文 / English）与主题切换（跟随系统 / 浅色 / 深色），并可设置一周从周日或周一开始；设置可从窗口工具栏右上角齿轮（Liquid Glass）或 `⌘,` 打开，修改即时生效并持久化。应用会记住上次所在的标签页；万年历也会记住上次浏览的年份、月份和窗口位置，下次打开自动恢复。应用菜单 `SwiftTime ▸ 关于 SwiftTime` 可查看版本、开源协议、上游仓库与致谢。

## 用 Xcode 打开

```bash
open SwiftTime.xcodeproj
```

选择 `SwiftTime` scheme → Run 即可。

## 命令行构建

Xcode 工程由 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 根据 `project.yml` 生成：

```bash
brew install xcodegen   # 首次
xcodegen generate
xcodebuild -project SwiftTime.xcodeproj -scheme SwiftTime \
  -destination 'platform=macOS' -configuration Debug build
```

修改 `project.yml`（新增文件/目标/签名设置）后重新执行 `xcodegen generate` 即可。
`Sources/` 目录下的源码和 `Resources/` 下的资源（如 `Assets.xcassets` 应用图标）会被自动纳入 target，无需手动改工程。

## Swift Package 方式

项目同时保留 `Package.swift`，可继续使用：

```bash
swift build
swift run SwiftTime
```

## 签名 / 沙盒

- Bundle ID：`me.whynbnb.SwiftTime`
- 开发团队：`N92PMG7782`（Personal Team）
- 主应用**未开启沙盒**（`SwiftTime.entitlements`），方便与后续小组件共享文件。

## 版本

当前版本 **1.0**（Build 1），在 `project.yml` 的 `MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` 中维护，关于窗口会读取应用包内的版本号。

## 开源协议

本项目以 [MIT License](LICENSE) 开源，Copyright © 2026 0x574859。

上游仓库：<https://github.com/whynbnb/SwiftTime>

Forebruary 万年历的原创概念来自 Ilya Birman，本项目在其基础上重新实现，并非原版复刻。

## 目录

| 路径 | 说明 |
|------|------|
| `Sources/` | 应用源码 |
| `Resources/Assets.xcassets` | 应用图标（macOS 标准圆角方形，含 16–1024 全尺寸） |
| `project.yml` | XcodeGen 工程描述（工程配置的唯一来源） |
| `SwiftTime.xcodeproj` | 生成产物，可直接打开 |
| `SwiftTime.entitlements` | 主应用权限 |
| `LICENSE` | MIT 开源协议 |
