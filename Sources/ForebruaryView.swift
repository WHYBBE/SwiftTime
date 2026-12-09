import SwiftUI
import Combine
import AppKit

/// A perpetual calendar inspired by Ilya Birman's Forebruary.
///
/// The surface always contains the same diagonal arrangement of the numbers
/// 1–31. A seven-column window selects a month shape: its left column is
/// decided by the weekday of the 1st. Instead of reproducing the paper frame,
/// the selected month is highlighted with a glass outline and the surrounding
/// dates fade into the background.
struct ForebruaryView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var displayedMonth: Date = ForebruaryCalendar.startOfMonth(for: Date())
    @State private var now = Date()
    @State private var isFollowingToday = true
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging = false

    private let columns = 13
    private let rows = 6
    private let windowColumns = 7
    private let refreshTimer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    private let accent = Color(red: 0.96, green: 0.30, blue: 0.26)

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
        .onReceive(refreshTimer) { date in
            now = date
            guard isFollowingToday else { return }
            let current = ForebruaryCalendar.startOfMonth(for: date)
            if current != displayedMonth {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                    displayedMonth = current
                }
            }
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

            Spacer(minLength: 20)

            LiveClock(locale: settings.locale)
        }
    }

    private var monthTitleView: some View {
        Menu {
            ForEach(1...12, id: \.self) { month in
                Button(monthName(month)) { jump(toMonth: month) }
            }
        } label: {
            Text(monthTitle)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.primary)
                .frame(width: 150)
                .contentShape(Rectangle())
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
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
            let cell = min(
                geo.size.width / (CGFloat(columns) + marginRatio * 2),
                geo.size.height / (CGFloat(rows) + marginRatio * 2)
            )

            ZStack {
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
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
                    .contentShape(Rectangle())
                    .onHover { inside in
                        if inside {
                            NSCursor.openHand.set()
                        } else {
                            NSCursor.arrow.set()
                        }
                    }
                    .highPriorityGesture(dragGesture)
            }
        }
        .aspectRatio(
            (CGFloat(columns) + 1.1) / (CGFloat(rows) + 1.1),
            contentMode: .fit
        )
    }

    private func surface(cell: CGFloat) -> some View {
        let baseStart = frameStartColumn
        let start = previewStartColumn(cell: cell, baseStart: baseStart)
        let monthLength = calendar.range(of: .day, in: .month, for: displayedMonth)?.count ?? 31

        return ZStack(alignment: .topLeading) {
            ForEach(0..<(columns * rows), id: \.self) { index in
                let row = index / columns
                let column = index % columns + 1
                let day = row * 7 + column - 6

                if (1...31).contains(day) {
                    let inWindow = column >= start
                        && column < start + windowColumns
                        && day <= monthLength
                    let isWeekend = inWindow && isWeekendColumn(column - start)

                    Text("\(day)")
                        .font(.system(size: cell * 0.33, weight: inWindow ? .semibold : .regular))
                        .foregroundColor(numberColor(inWindow: inWindow, weekend: isWeekend))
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
                .offset(x: CGFloat(start - 1) * cell)
        }
        .frame(width: cell * CGFloat(columns), height: cell * CGFloat(rows), alignment: .topLeading)
    }

    private func numberColor(inWindow: Bool, weekend: Bool) -> Color {
        guard inWindow else { return Color.primary.opacity(0.10) }
        return weekend ? accent : Color.primary.opacity(0.92)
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

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .global)
            .onChanged { value in
                if !isDragging {
                    isDragging = true
                    NSCursor.closedHand.set()
                }
                // Track the pointer exactly; the preview snaps to real
                // columns and is clamped to the fixed 13-column surface.
                dragOffset = value.translation.width
            }
            .onEnded { value in
                isDragging = false
                let steps = monthSteps(for: value)
                withAnimation(.spring(response: 0.3, dampingFraction: 0.88)) {
                    dragOffset = 0
                    if steps != 0 {
                        applyMonthDelta(steps)
                    }
                }
                NSCursor.openHand.set()
            }
    }

    /// One month per ~80pt dragged, capped so a fast swipe cannot jump
    /// across the whole year at once. Uses the real translation (not the
    /// predicted momentum) so the direction always matches the gesture.
    private func monthSteps(for value: DragGesture.Value) -> Int {
        let steps = Int((-value.translation.width / 80).rounded())
        return max(-6, min(6, steps))
    }

    // MARK: - Calendar math

    private var calendar: Calendar {
        ForebruaryCalendar.calendar
    }

    /// Column of the body grid (1...7) where the window starts, relative to
    /// the configured first day of the week.
    private var frameStartColumn: Int {
        let firstDay = ForebruaryCalendar.startOfMonth(for: displayedMonth)
        let weekday = calendar.component(.weekday, from: firstDay) // Sunday = 1
        let firstWeekday = settings.weekStart.firstWeekday
        let offset = (weekday - firstWeekday + 7) % 7
        return 7 - offset
    }

    /// Column of the preview window while dragging. It follows the pointer
    /// 1:1 but snaps to the nearest date column and never leaves the grid.
    private func previewStartColumn(cell: CGFloat, baseStart: Int) -> Int {
        guard dragOffset != 0 else { return baseStart }

        let leftRoom = CGFloat(baseStart - 1) * cell
        let rightRoom = CGFloat(7 - baseStart) * cell
        let clamped = min(rightRoom, max(-leftRoom, dragOffset))
        let shift = Int((clamped / cell).rounded())
        return min(7, max(1, baseStart + shift))
    }

    private var todayCell: (row: Int, column: Int)? {
        guard calendar.isDate(displayedMonth, equalTo: now, toGranularity: .month) else {
            return nil
        }

        let day = calendar.component(.day, from: now)
        let start = frameStartColumn

        for row in 0..<rows {
            let column = day + 6 - 7 * row
            if column >= start, column < start + windowColumns, (1...columns).contains(column) {
                return (row, column)
            }
        }
        return nil
    }

    private var monthTitle: String {
        displayedMonth.formatted(.dateTime.month(.wide).year().locale(settings.locale))
    }

    private var displayedMonthNumber: Int {
        calendar.component(.month, from: displayedMonth)
    }

    private func canStepMonth(_ delta: Int) -> Bool {
        delta < 0 ? displayedMonthNumber > 1 : displayedMonthNumber < 12
    }

    private func stepMonth(_ delta: Int) {
        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
            applyMonthDelta(delta)
        }
    }

    /// Changes the month but never leaves the displayed year. At the
    /// boundaries the move is clamped to January/December.
    private func applyMonthDelta(_ delta: Int) {
        let resolvedMonth = min(12, max(1, displayedMonthNumber + delta))
        guard resolvedMonth != displayedMonthNumber else { return }

        var components = calendar.dateComponents([.year], from: displayedMonth)
        components.month = resolvedMonth
        components.day = 1
        guard let target = calendar.date(from: components) else { return }

        isFollowingToday = false
        displayedMonth = target
    }

    private func stepYear(_ delta: Int) {
        guard let target = calendar.date(byAdding: .year, value: delta, to: displayedMonth) else { return }
        isFollowingToday = false
        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
            displayedMonth = ForebruaryCalendar.startOfMonth(for: target)
        }
    }

    private func jump(toMonth month: Int) {
        var components = calendar.dateComponents([.year], from: displayedMonth)
        components.month = month
        components.day = 1
        guard let target = calendar.date(from: components) else { return }
        isFollowingToday = false
        withAnimation(.spring(response: 0.42, dampingFraction: 0.86)) {
            displayedMonth = target
        }
    }

    private func monthName(_ month: Int) -> String {
        var components = DateComponents()
        components.year = calendar.component(.year, from: displayedMonth)
        components.month = month
        components.day = 1
        let date = calendar.date(from: components) ?? displayedMonth
        return date.formatted(.dateTime.month(.wide).locale(settings.locale))
    }

    private func goToToday() {
        isFollowingToday = true
        now = Date()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
            displayedMonth = ForebruaryCalendar.startOfMonth(for: now)
        }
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
