<p align="center">
  <img src="Resources/Assets.xcassets/AppIcon.appiconset/icon_512x512@2x.png" width="120" alt="SwiftTime app icon">
</p>

<h1 align="center">SwiftTime</h1>

<p align="center">Your life in years and weeks — on macOS.</p>

<p align="center"><b>English</b> · <a href="README.zh-CN.md">简体中文</a></p>

> Vibe Coding而成（DeepSeek V4.1 Flash 1017 / OpenCode）

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/whynbnb/SwiftTime" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/macOS-15%2B-black?logo=apple" alt="macOS 15+">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/SwiftUI-0A84FF" alt="SwiftUI">
</p>

## Screenshots

| Overview | Life in Years |
|:---:|:---:|
| ![Overview](docs/screenshots/overview-en.png) | ![Life in Years](docs/screenshots/years-en.png) |
| **Life in Weeks** | **Forebruary** |
| ![Life in Weeks](docs/screenshots/weeks-en.png) | ![Forebruary](docs/screenshots/forebruary-en.png) |

## Features

- Year, month, week and day progress at a glance
- **Life in Years** and **Life in Weeks** grids; hover a square to highlight it and read its dates
- Optional Chinese age milestones (三十而立 … 百岁期颐) as colors; the legend respects your expected lifespan
- **Forebruary**-style perpetual calendar: drag the month window freely, release to snap to the nearest month, live month recognition, clickable chips for months sharing a position, and direct year/month switching
- Language: System / 中文 / English. Theme: System / Light / Dark. Week starts on Sunday or Monday
- Remembers the selected tab and the Forebruary year, month and window position

## Build

Open the project in Xcode, choose the `SwiftTime` scheme and run:

```bash
open SwiftTime.xcodeproj
```

Or build from the command line (the project is generated from `project.yml` by [XcodeGen](https://github.com/yonaskolb/XcodeGen)):

```bash
brew install xcodegen   # first time only
xcodegen generate
xcodebuild -project SwiftTime.xcodeproj -scheme SwiftTime \
  -destination 'platform=macOS' -configuration Debug build
```

Swift Package is also supported:

```bash
swift build
swift run SwiftTime
```

Re-run `xcodegen generate` after changing `project.yml`. Files in `Sources/` and `Resources/` are picked up automatically.

## License

Released under the [MIT License](LICENSE). Copyright © 2026 0x574859.

The Forebruary concept was created by Ilya Birman. This project is an independent reimplementation, not a copy.

## Repository

| Path | Description |
|------|-------------|
| `Sources/` | App source code |
| `Resources/Assets.xcassets` | App icon (macOS standard rounded square, 16–1024 px) |
| `docs/` | Screenshots used in this README |
| `project.yml` | XcodeGen spec — the source of truth for project settings |
| `SwiftTime.xcodeproj` | Generated Xcode project |
| `SwiftTime.entitlements` | App entitlements |
| `LICENSE` | MIT license |
