import Foundation
import Combine

/// Shared, persisted settings for the main window, menu bar panel and Settings scene.
@MainActor
final class AppSettings: ObservableObject {
    @Published var birthDate: Date {
        didSet {
            defaults.set(birthDate.timeIntervalSince1970, forKey: Keys.birthDate)
        }
    }

    @Published var expectedLifespan: Int {
        didSet {
            let clamped = min(max(expectedLifespan, 1), 120)
            if clamped != expectedLifespan {
                expectedLifespan = clamped
                return
            }
            defaults.set(clamped, forKey: Keys.expectedLifespan)
        }
    }

    @Published var language: AppLanguage {
        didSet {
            defaults.set(language.rawValue, forKey: Keys.language)
        }
    }

    @Published var theme: AppTheme {
        didSet {
            defaults.set(theme.rawValue, forKey: Keys.theme)
        }
    }

    @Published var weekStart: WeekStart {
        didSet {
            defaults.set(weekStart.rawValue, forKey: Keys.weekStart)
        }
    }

    /// Show the traditional Chinese age milestones and their color bands on
    /// the Life in Years / Life in Weeks grids.
    @Published var showLifeMilestones: Bool {
        didSet {
            defaults.set(showLifeMilestones, forKey: Keys.showLifeMilestones)
        }
    }

    /// Last selected main tab, restored on the next launch.
    @Published var selectedTab: Int {
        didSet {
            let clamped = min(max(selectedTab, 0), 3)
            if clamped != selectedTab {
                selectedTab = clamped
                return
            }
            defaults.set(clamped, forKey: Keys.selectedTab)
        }
    }

    private let defaults: UserDefaults

    private enum Keys {
        static let birthDate = "swifttime.birthDate"
        static let expectedLifespan = "swifttime.expectedLifespan"
        static let language = "swifttime.language"
        static let theme = "swifttime.theme"
        static let weekStart = "swifttime.weekStart"
        static let showLifeMilestones = "swifttime.showLifeMilestones"
        static let selectedTab = "swifttime.selectedTab"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if let stamp = defaults.object(forKey: Keys.birthDate) as? Double {
            birthDate = Date(timeIntervalSince1970: stamp)
        } else {
            let fallback = Calendar.current.date(byAdding: .year, value: -30, to: Date()) ?? Date()
            birthDate = fallback
            defaults.set(fallback.timeIntervalSince1970, forKey: Keys.birthDate)
        }

        let savedLifespan = defaults.object(forKey: Keys.expectedLifespan) as? Int ?? 100
        expectedLifespan = min(max(savedLifespan, 1), 120)

        language = AppLanguage(rawValue: defaults.string(forKey: Keys.language) ?? "") ?? .system
        theme = AppTheme(rawValue: defaults.string(forKey: Keys.theme) ?? "") ?? .system
        weekStart = WeekStart(rawValue: defaults.string(forKey: Keys.weekStart) ?? "") ?? .sunday
        showLifeMilestones = defaults.object(forKey: Keys.showLifeMilestones) as? Bool ?? true
        selectedTab = min(max(defaults.object(forKey: Keys.selectedTab) as? Int ?? 0, 0), 3)
    }

    var timeData: TimeData {
        TimeData(birthDate: birthDate, expectedLifespan: expectedLifespan)
    }

    /// Locale matching the selected language, used for dates and numbers.
    var locale: Locale {
        language.locale
    }

    /// Localized string for the key in the currently selected language.
    func t(_ key: LocalizedKey) -> String {
        L10n.string(key, for: language)
    }

    /// Localized, formatted string with positional arguments.
    func t(_ key: LocalizedKey, _ arguments: CVarArg...) -> String {
        let template = L10n.string(key, for: language)
        guard !arguments.isEmpty else { return template }
        return String(format: template, locale: language.locale, arguments: arguments)
    }
}
