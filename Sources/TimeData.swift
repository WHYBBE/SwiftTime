import Foundation

struct TimeData {
    let birthDate: Date
    let expectedLifespan: Int

    var age: Double {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day], from: birthDate, to: Date())
        let years = Double(components.year ?? 0)
        let months = Double(components.month ?? 0)
        let days = Double(components.day ?? 0)
        return years + months / 12.0 + days / 365.25
    }

    var lifeProgress: Double {
        return age / Double(expectedLifespan)
    }

    var yearProgress: Double {
        let calendar = Calendar.current
        let now = Date()
        let startOfYear = calendar.date(from: calendar.dateComponents([.year], from: now))!
        let startOfNextYear = calendar.date(byAdding: .year, value: 1, to: startOfYear)!
        let totalSeconds = startOfNextYear.timeIntervalSince(startOfYear)
        let elapsedSeconds = now.timeIntervalSince(startOfYear)
        return elapsedSeconds / totalSeconds
    }

    var monthProgress: Double {
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
        let startOfNextMonth = calendar.date(byAdding: .month, value: 1, to: startOfMonth)!
        let totalSeconds = startOfNextMonth.timeIntervalSince(startOfMonth)
        let elapsedSeconds = now.timeIntervalSince(startOfMonth)
        return elapsedSeconds / totalSeconds
    }

    var weekProgress: Double {
        let calendar = Calendar.current
        let now = Date()
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))!
        let startOfNextWeek = calendar.date(byAdding: .weekOfYear, value: 1, to: startOfWeek)!
        let totalSeconds = startOfNextWeek.timeIntervalSince(startOfWeek)
        let elapsedSeconds = now.timeIntervalSince(startOfWeek)
        return elapsedSeconds / totalSeconds
    }

    var dayProgress: Double {
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        let startOfNextDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        let totalSeconds = startOfNextDay.timeIntervalSince(startOfDay)
        let elapsedSeconds = now.timeIntervalSince(startOfDay)
        return elapsedSeconds / totalSeconds
    }

    var totalWeeksInLife: Int {
        return expectedLifespan * 52
    }

    var weeksLived: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.weekOfYear], from: birthDate, to: Date())
        return components.weekOfYear ?? 0
    }

    var remainingWeeks: Int {
        return totalWeeksInLife - weeksLived
    }

    var yearsLived: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year], from: birthDate, to: Date())
        return components.year ?? 0
    }

    var remainingYears: Int {
        return expectedLifespan - yearsLived
    }
}
