<p align="center">
  <img src="Resources/Assets.xcassets/AppIcon.appiconset/icon_512x512@2x.png" width="120" alt="SwiftTime 应用图标">
</p>

<h1 align="center">SwiftTime</h1>

<p align="center">在 macOS 上看见你的人生年与周。</p>

<p align="center"><a href="README.md">English</a> · <b>简体中文</b></p>

> Vibe Coding而成（DeepSeek V4.1 Flash 1017 / OpenCode）

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/whynbnb/SwiftTime" alt="MIT 开源协议"></a>
  <img src="https://img.shields.io/badge/macOS-15%2B-black?logo=apple" alt="macOS 15+">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/SwiftUI-0A84FF" alt="SwiftUI">
</p>

## 截图

| 总览 | 人生年表 |
|:---:|:---:|
| ![总览](docs/screenshots/overview-zh.png) | ![人生年表](docs/screenshots/years-zh.png) |
| **人生周表** | **万年历** |
| ![人生周表](docs/screenshots/weeks-zh.png) | ![万年历](docs/screenshots/forebruary-zh.png) |

## 功能

- 年 / 月 / 周 / 日进度一览
- **人生年表**与**人生周表**，悬停格子会高亮并显示对应日期
- 可选中国古代年龄称谓着色（三十而立 … 百岁期颐），图例按预期寿命过滤
- **Forebruary** 风格万年历：月份窗口自由拖动，松手校准到最近的月份；实时识别月份；同一位置的多个月份以可点击标签列出；支持年 / 月直接切换
- 语言：跟随系统 / 中文 / English；主题：跟随系统 / 浅色 / 深色；一周可从周日或周一开始
- 记住上次所在的标签页，以及万年历的年份、月份和窗口位置

## 构建

用 Xcode 打开，选择 `SwiftTime` scheme 运行：

```bash
open SwiftTime.xcodeproj
```

或在命令行构建（工程由 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 根据 `project.yml` 生成）：

```bash
brew install xcodegen   # 仅首次
xcodegen generate
xcodebuild -project SwiftTime.xcodeproj -scheme SwiftTime \
  -destination 'platform=macOS' -configuration Debug build
```

也支持 Swift Package：

```bash
swift build
swift run SwiftTime
```

修改 `project.yml` 后重新执行 `xcodegen generate`。`Sources/` 与 `Resources/` 下的文件会被自动纳入。

## 开源协议

本项目以 [MIT License](LICENSE) 开源，Copyright © 2026 0x574859。

Forebruary 万年历的原创概念来自 Ilya Birman，本项目为独立重新实现，并非原版复刻。

## 目录

| 路径 | 说明 |
|------|------|
| `Sources/` | 应用源码 |
| `Resources/Assets.xcassets` | 应用图标（macOS 标准圆角方形，16–1024 px） |
| `docs/` | README 中使用的截图 |
| `project.yml` | XcodeGen 工程描述，工程配置的唯一来源 |
| `SwiftTime.xcodeproj` | 生成的 Xcode 工程 |
| `SwiftTime.entitlements` | 主应用权限 |
| `LICENSE` | MIT 开源协议 |
