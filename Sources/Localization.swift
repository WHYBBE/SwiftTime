import Foundation
import SwiftUI

// MARK: - Language

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case chinese
    case english

    var id: String { rawValue }

    /// The concrete language used for strings and date formatting.
    var resolved: ResolvedLanguage {
        switch self {
        case .chinese:
            return .chinese
        case .english:
            return .english
        case .system:
            let preferred = Locale.preferredLanguages.first ?? "en"
            return preferred.hasPrefix("zh") ? .chinese : .english
        }
    }

    var locale: Locale {
        switch resolved {
        case .chinese:
            return Locale(identifier: "zh-Hans")
        case .english:
            return Locale(identifier: "en")
        }
    }
}

enum ResolvedLanguage {
    case chinese
    case english
}

// MARK: - Theme

enum AppTheme: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - Week start

enum WeekStart: String, CaseIterable, Identifiable {
    case sunday
    case monday

    var id: String { rawValue }

    /// `Calendar.Component.weekday` value: Sunday = 1 ... Saturday = 7.
    var firstWeekday: Int {
        switch self {
        case .sunday: return 1
        case .monday: return 2
        }
    }
}

// MARK: - Strings

enum LocalizedKey: String {
    // Tabs
    case overview
    case lifeInYears
    case lifeInWeeks
    case forebruary

    // Overview
    case today
    case thisWeek
    case thisMonth
    case thisYear
    case lifeProgress
    case statistics
    case weeksLived
    case weeksRemaining
    case daysLived
    case daysRemaining
    case settingsHelp

    // Shared
    case livedYears
    case remainingYears
    case livedWeeks
    case remainingWeeks

    // Grid subtitles
    case lifeYearsSubtitle
    case lifeWeeksSubtitle

    // Settings
    case settings
    case settingsNote
    case birthDate
    case expectedLifespan
    case yearsValue
    case done
    case language
    case languageSystem
    case theme
    case themeSystem
    case themeLight
    case themeDark

    // Forebruary
    case forebruarySubtitle
    case dragHint
    case previousMonth
    case nextMonth
    case previousYear
    case nextYear
    case goToToday

    // Calendar settings
    case weekStart
    case weekStartSunday
    case weekStartMonday

    // Life milestones
    case lifeMilestones
    case lifeMilestonesNote
    case milestoneLegend
    case milestoneThirty
    case milestoneForty
    case milestoneFifty
    case milestoneSixty
    case milestoneSeventy
    case milestoneEighty
    case milestoneHundred

    // Grid tooltips
    case ageTooltip
    case weekTooltip

    // About
    case aboutApp
    case aboutTagline
    case versionLabel
    case licenseLabel
    case upstreamLabel
    case forebruaryCredit
    case viewOnGitHub
    case close
}

enum L10n {
    static func string(_ key: LocalizedKey, for language: AppLanguage) -> String {
        let table = language.resolved == .chinese ? chinese : english
        return table[key] ?? english[key] ?? key.rawValue
    }

    private static let english: [LocalizedKey: String] = [
        .overview: "Overview",
        .lifeInYears: "Life in Years",
        .lifeInWeeks: "Life in Weeks",
        .forebruary: "Forebruary",

        .today: "Today",
        .thisWeek: "This Week",
        .thisMonth: "This Month",
        .thisYear: "This Year",
        .lifeProgress: "Life (%.1f / %d years)",
        .statistics: "Statistics",
        .weeksLived: "Weeks Lived",
        .weeksRemaining: "Weeks Remaining",
        .daysLived: "Days Lived",
        .daysRemaining: "Days Remaining",
        .settingsHelp: "Settings",

        .livedYears: "Lived: %d years",
        .remainingYears: "Remaining: %d years",
        .livedWeeks: "Lived: %d weeks",
        .remainingWeeks: "Remaining: %d weeks",

        .lifeYearsSubtitle: "Each square represents one year of your life",
        .lifeWeeksSubtitle: "Each square represents one week of your life",

        .settings: "Settings",
        .settingsNote: "Settings are saved on this Mac and applied immediately.",
        .birthDate: "Birth Date",
        .expectedLifespan: "Expected Lifespan",
        .yearsValue: "%d years",
        .done: "Done",
        .language: "Language",
        .languageSystem: "System",
        .theme: "Theme",
        .themeSystem: "System",
        .themeLight: "Light",
        .themeDark: "Dark",
        .weekStart: "Week Starts On",
        .weekStartSunday: "Sunday",
        .weekStartMonday: "Monday",

        .lifeMilestones: "Life Milestones",
        .lifeMilestonesNote: "Show the traditional Chinese age names and their color bands on the life grids.",
        .milestoneLegend: "Traditional age milestones",
        .milestoneThirty: "Standing Firm",
        .milestoneForty: "Beyond Doubt",
        .milestoneFifty: "Knowing Destiny",
        .milestoneSixty: "Receptive Ear",
        .milestoneSeventy: "Rare Longevity",
        .milestoneEighty: "Venerable Age",
        .milestoneHundred: "A Century",

        .ageTooltip: "Age %d–%d · %@",
        .weekTooltip: "Week %d · %@",

        .aboutApp: "About SwiftTime",
        .aboutTagline: "Life progress and a perpetual calendar, in one place.",
        .versionLabel: "Version",
        .licenseLabel: "License",
        .upstreamLabel: "Upstream",
        .forebruaryCredit: "The Forebruary calendar concept is by Ilya Birman.",
        .viewOnGitHub: "View on GitHub",
        .close: "Close",

        .forebruarySubtitle: "Every month is already here — drag to find it",
        .dragHint: "Drag the window onto a month · Click the months on the card to switch shared positions · Inspired by Ilya Birman's Forebruary",
        .previousMonth: "Previous month",
        .nextMonth: "Next month",
        .previousYear: "Previous year",
        .nextYear: "Next year",
        .goToToday: "Go to today",
    ]

    private static let chinese: [LocalizedKey: String] = [
        .overview: "总览",
        .lifeInYears: "人生年表",
        .lifeInWeeks: "人生周表",
        .forebruary: "万年历",

        .today: "今天",
        .thisWeek: "本周",
        .thisMonth: "本月",
        .thisYear: "今年",
        .lifeProgress: "人生（%.1f / %d 年）",
        .statistics: "统计",
        .weeksLived: "已过周数",
        .weeksRemaining: "剩余周数",
        .daysLived: "已过天数",
        .daysRemaining: "剩余天数",
        .settingsHelp: "设置",

        .livedYears: "已过：%d 年",
        .remainingYears: "剩余：%d 年",
        .livedWeeks: "已过：%d 周",
        .remainingWeeks: "剩余：%d 周",

        .lifeYearsSubtitle: "每个方块代表人生中的一年",
        .lifeWeeksSubtitle: "每个方块代表人生中的一周",

        .settings: "设置",
        .settingsNote: "设置会保存在本机，并立即应用到主窗口。",
        .birthDate: "出生日期",
        .expectedLifespan: "预期寿命",
        .yearsValue: "%d 年",
        .done: "完成",
        .language: "语言",
        .languageSystem: "跟随系统",
        .theme: "主题",
        .themeSystem: "跟随系统",
        .themeLight: "浅色",
        .themeDark: "深色",
        .weekStart: "一周开始",
        .weekStartSunday: "周日",
        .weekStartMonday: "周一",

        .lifeMilestones: "人生阶段里程碑",
        .lifeMilestonesNote: "在人生年表和周表中显示中国古代年龄称谓及对应色带。",
        .milestoneLegend: "古代年龄称谓",
        .milestoneThirty: "而立",
        .milestoneForty: "不惑",
        .milestoneFifty: "知天命",
        .milestoneSixty: "耳顺",
        .milestoneSeventy: "古稀",
        .milestoneEighty: "耄耋",
        .milestoneHundred: "期颐",

        .ageTooltip: "%d–%d 岁 · %@",
        .weekTooltip: "第 %d 周 · %@",

        .aboutApp: "关于 SwiftTime",
        .aboutTagline: "人生进度与万年历，一处查看。",
        .versionLabel: "版本",
        .licenseLabel: "开源协议",
        .upstreamLabel: "上游仓库",
        .forebruaryCredit: "万年历（Forebruary）概念来自 Ilya Birman。",
        .viewOnGitHub: "在 GitHub 上查看",
        .close: "关闭",

        .forebruarySubtitle: "每个月份都已在这里 —— 拖动去寻找它",
        .dragHint: "拖动窗口对准月份 · 点击卡片上的月份可切换共享位置 · 灵感来自 Ilya Birman 的 Forebruary",
        .previousMonth: "上个月",
        .nextMonth: "下个月",
        .previousYear: "上一年",
        .nextYear: "下一年",
        .goToToday: "回到今天",
    ]
}
