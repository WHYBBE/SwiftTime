import SwiftUI

struct LifeYearsGridView: View {
    @EnvironmentObject private var settings: AppSettings

    let totalYears: Int
    let yearsLived: Int

    private let columns = 20
    private let cellSize: CGFloat = 24
    private let cellSpacing: CGFloat = 6

    @State private var hoveredYear: Int?

    private var rows: Int {
        return (totalYears + columns - 1) / columns
    }

    private var gridWidth: CGFloat {
        CGFloat(columns) * cellSize + CGFloat(columns - 1) * cellSpacing
    }

    var body: some View {
        VStack(alignment: .center, spacing: 20) {
            Text(settings.t(.lifeInYears))
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.primary)

            Text(hoveredYear.flatMap(yearTooltip) ?? settings.t(.lifeYearsSubtitle))
                .font(.system(size: 13))
                .foregroundColor(hoveredYear == nil ? .primary.opacity(0.6) : .primary.opacity(0.9))
                .lineLimit(1)
                .animation(.easeInOut(duration: 0.12), value: hoveredYear)

            LazyVGrid(
                columns: Array(repeating: GridItem(.fixed(cellSize), spacing: cellSpacing), count: columns),
                spacing: cellSpacing
            ) {
                ForEach(0..<totalYears, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LifeMilestonePalette.color(
                                forAge: index,
                                lived: index < yearsLived,
                                milestonesEnabled: settings.showLifeMilestones
                            )
                        )
                        .frame(width: cellSize, height: cellSize)
                        .overlay {
                            if hoveredYear == index {
                                RoundedRectangle(cornerRadius: 4)
                                    .strokeBorder(Color.primary.opacity(0.85), lineWidth: 1.5)
                            }
                        }
                        .scaleEffect(hoveredYear == index ? 1.18 : 1)
                        .zIndex(hoveredYear == index ? 1 : 0)
                        .animation(.easeOut(duration: 0.1), value: hoveredYear)
                }
            }
            .frame(width: gridWidth)
            .onContinuousHover { phase in
                updateHover(phase)
            }
            .padding(.vertical, 16)

            VStack(spacing: 12) {
                HStack(spacing: 40) {
                    HStack(spacing: 10) {
                        LifeLegendSwatch(
                            gradient: settings.showLifeMilestones,
                            size: 20,
                            cornerRadius: 3
                        )
                        Text(settings.t(.livedYears, yearsLived))
                            .font(.system(size: 13))
                            .foregroundColor(.primary.opacity(0.8))
                    }

                    HStack(spacing: 10) {
                        LifeLegendSwatch(
                            color: .gray,
                            gradient: settings.showLifeMilestones,
                            opacity: settings.showLifeMilestones ? 0.12 : 0.2,
                            size: 20,
                            cornerRadius: 3
                        )
                        Text(settings.t(.remainingYears, totalYears - yearsLived))
                            .font(.system(size: 13))
                            .foregroundColor(.primary.opacity(0.8))
                    }
                }

                if settings.showLifeMilestones {
                    LifeMilestoneLegend()
                }
            }
        }
        .padding(30)
    }

    // MARK: - Hover

    private func updateHover(_ phase: HoverPhase) {
        switch phase {
        case .active(let location):
            let stride = cellSize + cellSpacing
            let col = Int(location.x / stride)
            let row = Int(location.y / stride)
            guard (0..<columns).contains(col), row >= 0 else {
                hoveredYear = nil
                return
            }
            let index = row * columns + col
            guard index < totalYears else {
                hoveredYear = nil
                return
            }
            hoveredYear = index
        case .ended:
            hoveredYear = nil
        }
    }

    /// The calendar time covered by one square: one year of life.
    private func yearTooltip(_ index: Int) -> String? {
        let calendar = Calendar.current
        guard
            let start = calendar.date(byAdding: .year, value: index, to: settings.birthDate),
            let next = calendar.date(byAdding: .year, value: 1, to: start),
            let end = calendar.date(byAdding: .day, value: -1, to: next)
        else { return nil }

        let style = Date.FormatStyle.dateTime.year().month().day().locale(settings.locale)
        let range = "\(start.formatted(style)) – \(end.formatted(style))"
        return settings.t(.ageTooltip, index, index + 1, range)
    }
}
