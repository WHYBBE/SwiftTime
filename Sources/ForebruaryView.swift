import SwiftUI
import Combine
import AppKit

/// A perpetual calendar inspired by Ilya Birman's Forebruary.
///
/// The surface always contains the same diagonal arrangement of the numbers
/// 1–31. A seven-column window selects a month shape: its left column is
/// decided by the weekday of the 1st. The window can rest anywhere on the
/// surface; the app reads it like a physical card and tries to recognise the
/// month from where it was left. If it cannot, it reports an unknown month.
struct ForebruaryView: View {
    @EnvironmentObject private var settings: AppSettings

    /// Fractional 1-based column where the window's left edge sits.
    @State private var windowLeft: CGFloat = ForebruaryView.initialWindowLeft()
    @State private var now = Date()
    @State private var year = ForebruaryCalendar.calendar.component(.year, from: Date())
    @State private var anchorMonth = ForebruaryCalendar.calendar.component(.month, from: Date())
    @State private var isDragging = false
    @State private var dragStartLeft: CGFloat?
    @State private var didInitialize = false

    private let columns = 13
    private let rows = 6
    private let windowColumns = 7
    private let refreshTimer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    private let accent = Color(red: 0.96, green: 0.30, blue: 0.26)

    private enum StoredKeys {
        static let year = "swifttime.forebruary.year"
        static let month = "swifttime.forebruary.month"
        static let windowLeft = "swifttime.forebruary.windowLeft"
        static let hasState = "swifttime.forebruary.hasState"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                header

                calendarCard
                    .frame(maxWidth: 1040)

                HStack(spacing: 8) {
                    Image(systemName: "hand.draw")
                    Text(settings.t(.dragHint))
                }
                .font(.system(size: 11))
                .foregroundColor(.primary.opacity(0.35))
            }
            .padding(40)
            .frame(maxWidth: .infinity)
        }
        .onReceive(refreshTimer) { now = $0 }
        .onAppear {
            guard !didInitialize else { return }
            didInitialize = true
            now = Date()
            restoreState()
        }
        .onChange(of: settings.weekStart) { _, _ in
            // The week start changes the month shapes; keep the same month
            // and save the new window position.
            calibrateWindowToAnchor(animated: false)
            saveState()
        }
        .onChange(of: year) { _, _ in
            saveState()
        }
        .onChange(of: anchorMonth) { _, _ in
            saveState()
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center, spacing: 24) {
            VStack(alignment: .leading, spacing: 6) {
                Text(settings.t(.forebruary))
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.primary)

                Text(settings.t(.forebruarySubtitle))
                    .font(.system(size: 13))
                    .foregroundColor(.primary.opacity(0.55))
            }

            Spacer(minLength: 20)

            HStack(spacing: 8) {
                navButton("chevron.backward.2", label: settings.t(.previousYear)) { stepYear(-1) }

                navButton("chevron.left", label: settings.t(.previousMonth)) { stepMonth(-1) }
                    .disabled(!canStepMonth(-1))
                    .opacity(canStepMonth(-1) ? 1 : 0.3)

                monthTitleView

                navButton("chevron.right", label: settings.t(.nextMonth)) { stepMonth(1) }
                    .disabled(!canStepMonth(1))
                    .opacity(canStepMonth(1) ? 1 : 0.3)

                navButton("chevron.forward.2", label: settings.t(.nextYear)) { stepYear(1) }

                Button(action: goToToday) {
                    Text(settings.t(.today))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.primary.opacity(0.9))
                        .padding(.horizontal, 12)
                        .frame(height: 30)
                        .background(Color.primary.opacity(0.08), in: Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(settings.t(.goToToday))
            }
            .fixedSize(horizontal: true, vertical: false)

            Spacer(minLength: 20)

            LiveClock(locale: settings.locale)
        }
    }

    private var monthTitleView: some View {
        // The title sits on a fixed-size, transparent slot. Its width never
        // depends on the text, so the four arrow buttons cannot shift while
        // the month changes (including live updates during a drag).
        Color.clear
            .frame(width: 140, height: 30)
            .overlay {
                Menu {
                    ForEach(1...12, id: \.self) { month in
                        Button(monthName(month)) { jump(toMonth: month) }
                    }
                } label: {
                    Text(monthTitle)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(recognizedMonth == nil ? .secondary : .primary)
                        .lineLimit(1)
                        .contentShape(Rectangle())
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .fixedSize()
            }
            .accessibilityLabel(monthTitle)
    }

    private func navButton(_ systemName: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.primary.opacity(0.85))
                .frame(width: 30, height: 30)
                .background(Color.primary.opacity(0.08), in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }

    // MARK: - Calendar surface

    private var calendarCard: some View {
        GeometryReader { geo in
            let marginRatio: CGFloat = 0.55
            // Keep room above the grid for the shared-month chips so they
            // never overlap the highlighted window.
            let topReserve: CGFloat = 54
            let cell = min(
                geo.size.width / (CGFloat(columns) + marginRatio * 2),
                max(1, (geo.size.height - topReserve) / (CGFloat(rows) + marginRatio))
            )
            let gridCenterY = topReserve + cell * CGFloat(rows) / 2

            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.primary.opacity(0.065),
                                Color.primary.opacity(0.02)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [Color.primary.opacity(0.14), Color.primary.opacity(0.03)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )

                surface(cell: cell)
                    .frame(width: cell * CGFloat(columns), height: cell * CGFloat(rows))
                    .position(x: geo.size.width / 2, y: gridCenterY)
                    .contentShape(Rectangle())
                    .onHover { inside in
                        if inside {
                            NSCursor.openHand.set()
                        } else {
                            NSCursor.arrow.set()
                        }
                    }
                    .highPriorityGesture(dragGesture(cell: cell))

                cardMonthLabel
                    .padding(.top, 12)
            }
        }
        .aspectRatio(
            (CGFloat(columns) + 1.1) / (CGFloat(rows) + 1.1),
            contentMode: .fit
        )
    }

    private var cardMonthLabel: some View {
        let months = sharedMonths
        let canCycle = months.count > 1

        return Group {
            if canCycle {
                HStack(spacing: 2) {
                    ForEach(months, id: \.self) { month in
                        sharedMonthButton(month)
                    }
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
            } else {
                Text(monthTitle)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
            }
        }
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
        )
        .opacity(isDragging || recognizedMonth == nil || canCycle ? 1 : 0)
        .allowsHitTesting(!isDragging && canCycle)
        .animation(.easeInOut(duration: 0.15), value: isDragging)
        .animation(.easeInOut(duration: 0.15), value: recognizedMonth)
    }

    /// One clickable month in the group of months that share this window
    /// position. All of them are shown at once.
    private func sharedMonthButton(_ month: Int) -> some View {
        let isActive = month == recognizedMonth
        return Button {
            selectSharedMonth(month)
        } label: {
            Text(shortMonthName(month))
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(isActive ? .primary : .primary.opacity(0.45))
                .padding(.horizontal, 9)
                .frame(height: 22)
                .background(
                    isActive ? Color.primary.opacity(0.12) : Color.clear,
                    in: Capsule()
                )
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(monthName(month))
        .help(monthName(month))
    }

    private func surface(cell: CGFloat) -> some View {
        let windowStart = windowLeft - 1
        let windowEnd = windowStart + CGFloat(windowColumns)
        let hasMonth = recognizedMonth != nil
        let monthLength = recognizedMonthLength ?? 31
        let firstWeekday = recognizedDate.map { calendar.component(.weekday, from: $0) }

        return ZStack(alignment: .topLeading) {
            ForEach(0..<(columns * rows), id: \.self) { index in
                let row = index / columns
                let column = index % columns + 1
                let day = row * 7 + column - 6

                if (1...31).contains(day) {
                    let center = CGFloat(column) - 0.5
                    let inFrame = center > windowStart && center < windowEnd
                    let validDay = !hasMonth || day <= monthLength
                    let lit = inFrame && validDay
                    let weekend = lit && isWeekend(day: day, firstWeekday: firstWeekday)

                    Text("\(day)")
                        .font(.system(size: cell * 0.33, weight: lit ? .semibold : .regular))
                        .foregroundColor(numberColor(inWindow: lit, weekend: weekend))
                        .frame(width: cell, height: cell)
                        .offset(x: CGFloat(column - 1) * cell, y: CGFloat(row) * cell)
                }
            }

            if let today = todayCell {
                Circle()
                    .fill(accent)
                    .frame(width: cell * 0.09, height: cell * 0.09)
                    .offset(
                        x: CGFloat(today.column - 1) * cell + cell * 0.5 - cell * 0.045,
                        y: CGFloat(today.row) * cell + cell * 0.76
                    )
            }

            windowOverlay(cell: cell)
                .frame(width: cell * CGFloat(windowColumns), height: cell * CGFloat(rows), alignment: .topLeading)
                .offset(x: windowStart * cell)
        }
        .frame(width: cell * CGFloat(columns), height: cell * CGFloat(rows), alignment: .topLeading)
    }

    private func numberColor(inWindow: Bool, weekend: Bool) -> Color {
        guard inWindow else { return Color.primary.opacity(0.10) }
        return weekend ? accent : Color.primary.opacity(0.92)
    }

    private func isWeekend(day: Int, firstWeekday: Int?) -> Bool {
        guard let firstWeekday else { return false }
        let weekday = ((firstWeekday - 1 + day - 1) % 7) + 1
        return weekday == 1 || weekday == 7
    }

    /// Whether the given window column (0-based) is a Saturday or Sunday,
    /// relative to the configured first day of the week.
    private func isWeekendColumn(_ index: Int) -> Bool {
        let firstWeekdayIndex = settings.weekStart.firstWeekday - 1
        let weekdayIndex = (firstWeekdayIndex + index) % 7 // 0 = Sunday, 6 = Saturday
        return weekdayIndex == 0 || weekdayIndex == 6
    }

    /// The highlighted month: a glass outline with a soft red wash over the
    /// weekend columns.
    private func windowOverlay(cell: CGFloat) -> some View {
        let radius = cell * 0.24
        let windowWidth = cell * CGFloat(windowColumns)
        let windowHeight = cell * CGFloat(rows)

        return ZStack(alignment: .topLeading) {
            ForEach(0..<windowColumns, id: \.self) { index in
                if isWeekendColumn(index) {
                    Rectangle()
                        .fill(accent.opacity(0.07))
                        .frame(width: cell, height: windowHeight)
                        .offset(x: CGFloat(index) * cell)
                }
            }

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Color.primary.opacity(0.03))

            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.primary.opacity(0.55), Color.primary.opacity(0.10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        }
        .frame(width: windowWidth, height: windowHeight)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .shadow(color: .primary.opacity(0.06), radius: cell * 0.35)
    }

    // MARK: - Dragging

    private func dragGesture(cell: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 2, coordinateSpace: .global)
            .onChanged { value in
                guard cell > 0 else { return }

                if dragStartLeft == nil {
                    dragStartLeft = windowLeft
                    isDragging = true
                    NSCursor.closedHand.set()
                }

                let start = dragStartLeft ?? windowLeft
                let proposed = start + value.translation.width / cell
                let clamped = min(7, max(1, proposed))

                if clamped != windowLeft {
                    windowLeft = clamped
                    updateAnchorFromRecognition()
                }
            }
            .onEnded { _ in
                dragStartLeft = nil
                isDragging = false
                NSCursor.openHand.set()

                // Calibrate on release: settle the window on the nearest
                // column that represents a real month.
                if let target = nearestValidColumn(to: windowLeft) {
                    if windowLeft != CGFloat(target) {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                            windowLeft = CGFloat(target)
                        }
                    }
                    updateAnchor(for: target)
                }

                // Remember where the window was left.
                saveState()
            }
    }

    // MARK: - Persistence

    /// Restore the last year, month and window position. Falls back to
    /// today's month the first time, or when the saved position no longer
    /// maps to a month (for example after changing the week start).
    private func restoreState() {
        let defaults = UserDefaults.standard
        let savedYear = defaults.integer(forKey: StoredKeys.year)
        let savedMonth = defaults.integer(forKey: StoredKeys.month)
        let savedLeft = defaults.object(forKey: StoredKeys.windowLeft) as? Double

        if defaults.bool(forKey: StoredKeys.hasState),
           (1...9999).contains(savedYear),
           (1...12).contains(savedMonth),
           let savedLeft,
           (1.0...7.0).contains(savedLeft) {
            year = savedYear
            anchorMonth = savedMonth
            windowLeft = CGFloat(savedLeft)

            if alignedColumn == nil || recognizedMonth == nil {
                calibrateWindowToAnchor(animated: false)
            }
            saveState()
        } else {
            calibrateWindowToAnchor(animated: false)
        }
    }

    private func saveState() {
        let defaults = UserDefaults.standard
        defaults.set(year, forKey: StoredKeys.year)
        defaults.set(anchorMonth, forKey: StoredKeys.month)
        defaults.set(Double(windowLeft), forKey: StoredKeys.windowLeft)
        defaults.set(true, forKey: StoredKeys.hasState)
    }

    // MARK: - Recognition

    private var calendar: Calendar {
        ForebruaryCalendar.calendar
    }

    /// Nearest whole column if the card was left close enough to it.
    private var alignedColumn: Int? {
        let nearest = Int(windowLeft.rounded())
        guard (1...7).contains(nearest),
              abs(windowLeft - CGFloat(nearest)) <= 0.28
        else { return nil }
        return nearest
    }

    /// Best-effort month for the current window position, inside `year`.
    private var recognizedMonth: Int? {
        guard let column = alignedColumn else { return nil }
        let candidates = (1...12).filter { startColumn(month: $0, year: year) == column }
        guard !candidates.isEmpty else { return nil }
        return candidates.min {
            circularDistance($0, anchorMonth) < circularDistance($1, anchorMonth)
        }
    }

    private var recognizedDate: Date? {
        guard let month = recognizedMonth else { return nil }
        return date(year: year, month: month)
    }

    private var recognizedMonthLength: Int? {
        guard let date = recognizedDate else { return nil }
        return calendar.range(of: .day, in: .month, for: date)?.count
    }

    private var monthTitle: String {
        if let date = recognizedDate {
            return date.formatted(.dateTime.month(.wide).year().locale(settings.locale))
        }
        return "\(yearLabel) · -"
    }

    private var yearLabel: String {
        var components = DateComponents()
        components.year = year
        components.month = 1
        components.day = 1
        let date = calendar.date(from: components) ?? Date()
        return date.formatted(.dateTime.year().locale(settings.locale))
    }

    private func updateAnchorFromRecognition() {
        guard let column = alignedColumn else { return }
        updateAnchor(for: column)
    }

    private func updateAnchor(for column: Int) {
        let candidates = (1...12).filter { startColumn(month: $0, year: year) == column }
        guard let best = candidates.min(by: {
            circularDistance($0, anchorMonth) < circularDistance($1, anchorMonth)
        }) else { return }
        if best != anchorMonth {
            anchorMonth = best
        }
    }

    /// All months in the current year that share the window's current
    /// position. Several months can look identical on the Forebruary surface.
    private var sharedMonths: [Int] {
        guard let column = alignedColumn else { return [] }
        return (1...12).filter { startColumn(month: $0, year: year) == column }
    }

    /// Pick one of the months that share the same window position. The window
    /// stays where it is.
    private func selectSharedMonth(_ month: Int) {
        withAnimation(.easeInOut(duration: 0.15)) {
            anchorMonth = month
        }
    }

    private func shortMonthName(_ month: Int) -> String {
        guard let date = date(year: year, month: month) else { return "\(month)" }
        return date.formatted(.dateTime.month(.abbreviated).locale(settings.locale))
    }

    /// Nearest column (1...7) that actually represents at least one month in
    /// the current year. Used to settle the card when the drag ends.
    private func nearestValidColumn(to position: CGFloat) -> Int? {
        let valid = (1...7).filter { column in
            (1...12).contains { startColumn(month: $0, year: year) == column }
        }
        guard !valid.isEmpty else { return nil }
        return valid.min {
            abs(CGFloat($0) - position) < abs(CGFloat($1) - position)
        }
    }

    private func circularDistance(_ lhs: Int, _ rhs: Int) -> Int {
        let diff = abs(lhs - rhs)
        return min(diff, 12 - diff)
    }

    // MARK: - Calendar math

    private func canStepMonth(_ delta: Int) -> Bool {
        delta < 0 ? anchorMonth > 1 : anchorMonth < 12
    }

    private var todayCell: (row: Int, column: Int)? {
        guard let month = recognizedMonth,
              year == calendar.component(.year, from: now),
              month == calendar.component(.month, from: now),
              let start = startColumn(month: month, year: year)
        else { return nil }

        let day = calendar.component(.day, from: now)

        for row in 0..<rows {
            let column = day + 6 - 7 * row
            if column >= start, column < start + windowColumns, (1...columns).contains(column) {
                return (row, column)
            }
        }
        return nil
    }

    private func startColumn(month: Int, year: Int) -> Int? {
        guard let date = date(year: year, month: month) else { return nil }
        let weekday = calendar.component(.weekday, from: date) // Sunday = 1
        let firstWeekday = settings.weekStart.firstWeekday
        let offset = (weekday - firstWeekday + 7) % 7
        return 7 - offset
    }

    private func date(year: Int, month: Int) -> Date? {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1
        return calendar.date(from: components)
    }

    // MARK: - Navigation

    private func calibrateWindowToAnchor(animated: Bool) {
        guard let column = startColumn(month: anchorMonth, year: year) else { return }
        let target = CGFloat(column)
        if animated {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.86)) {
                windowLeft = target
            }
        } else {
            windowLeft = target
        }
    }

    private func stepMonth(_ delta: Int) {
        let target = min(12, max(1, anchorMonth + delta))
        guard target != anchorMonth else { return }
        anchorMonth = target
        calibrateWindowToAnchor(animated: true)
    }

    private func stepYear(_ delta: Int) {
        year += delta
        calibrateWindowToAnchor(animated: true)
    }

    private func jump(toMonth month: Int) {
        anchorMonth = month
        calibrateWindowToAnchor(animated: true)
    }

    private func goToToday() {
        now = Date()
        year = calendar.component(.year, from: now)
        anchorMonth = calendar.component(.month, from: now)
        calibrateWindowToAnchor(animated: true)
    }

    private func monthName(_ month: Int) -> String {
        guard let date = date(year: year, month: month) else { return "\(month)" }
        return date.formatted(.dateTime.month(.wide).locale(settings.locale))
    }

    private static func initialWindowLeft() -> CGFloat {
        let calendar = ForebruaryCalendar.calendar
        let now = Date()
        let first = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
        let weekday = calendar.component(.weekday, from: first) // Sunday = 1
        let offset = (weekday - WeekStart.sunday.firstWeekday + 7) % 7
        return CGFloat(7 - offset)
    }
}

// MARK: - Live clock

private struct LiveClock: View {
    let locale: Locale

    @State private var now = Date()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(formattedTime)
                .font(.system(size: 26, weight: .medium, design: .rounded))
                .monospacedDigit()
                .foregroundColor(.primary)

            Text(formattedDate)
                .font(.system(size: 11))
                .foregroundColor(.primary.opacity(0.5))
        }
        .onReceive(timer) { now = $0 }
    }

    private var formattedTime: String {
        now.formatted(.dateTime.hour().minute().second().locale(locale))
    }

    private var formattedDate: String {
        now.formatted(.dateTime.weekday(.wide).month(.wide).day().locale(locale))
    }
}

// MARK: - Calendar helper

enum ForebruaryCalendar {
    /// Locale-independent Gregorian calendar used for date math.
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1
        calendar.locale = Locale(identifier: "en_US_POSIX")
        return calendar
    }

    static func startOfMonth(for date: Date) -> Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: date)) ?? date
    }
}
