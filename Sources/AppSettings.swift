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

    private let defaults: UserDefaults

    private enum Keys {
        static let birthDate = "swifttime.birthDate"
        static let expectedLifespan = "swifttime.expectedLifespan"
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

        let savedLifespan = defaults.object(forKey: Keys.expectedLifespan) as? Int ?? 80
        expectedLifespan = min(max(savedLifespan, 1), 120)
    }

    var timeData: TimeData {
        TimeData(birthDate: birthDate, expectedLifespan: expectedLifespan)
    }
}
