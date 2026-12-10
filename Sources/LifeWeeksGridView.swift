import SwiftUI

struct LifeWeeksGridView: View {
    @EnvironmentObject private var settings: AppSettings

    let totalWeeks: Int
    let weeksLived: Int

    private let columns = 80
    private let maxSquareSize: CGFloat = 9
    private let spacing: CGFloat = 2

    @State private var hoveredWeek: Int?

    var body: some View {
        GeometryReader { geometry in
            let rows = (totalWeeks + columns - 1) / columns

            // Reserve room for the title, subtitle, legend and paddings, then
            // fit the grid into whatever is left so a 100-year lifespan still
            // fits in the default window.
            let legendReserve: CGFloat = settings.showLifeMilestones ? 92 : 26
            let chrome: CGFloat = 60 + 48 + 26 + 16 + legendReserve
            let heightCell = (geometry.size.height - chrome - CGFloat(rows - 1) * spacing) / CGFloat(rows)
            let widthCell = (geometry.size.width - 60 - CGFloat(columns - 1) * spacing) / CGFloat(columns)
            let cell = max(3, min(maxSquareSize, heightCell, widthCell))

            VStack(spacing: 16) {
                Text(settings.t(.lifeInWeeks))
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.primary)

                Text(hoveredWeek.flatMap(weekTooltip) ?? settings.t(.lifeWeeksSubtitle))
                    .font(.system(size: 13))
                    .foregroundColor(hoveredWeek == nil ? .primary.opacity(0.6) : .primary.opacity(0.9))
                    .lineLimit(1)
                    .animation(.easeInOut(duration: 0.12), value: hoveredWeek)

                Canvas { context, size in
                    let totalWidth = CGFloat(columns) * (cell + spacing) - spacing
                    let startX = (size.width - totalWidth) / 2
                    let startY: CGFloat = 0

                    for index in 0..<totalWeeks {
                        let row = index / columns
                        let col = index % columns
                        let x = startX + CGFloat(col) * (cell + spacing)
                        let y = startY + CGFloat(row) * (cell + spacing)

                        let rect = CGRect(x: x, y: y, width: cell, height: cell)
                        let color = LifeMilestonePalette.color(
                            forWeek: index,
                            lived: index < weeksLived,
                            milestonesEnabled: settings.showLifeMilestones
                        )

                        context.fill(
                            RoundedRectangle(cornerRadius: 1).path(in: rect),
                            with: .color(color)
                        )
                    }

                    // Highlight the hovered week so the readout above the grid
                    // clearly belongs to one square.
                    if let hoveredWeek {
                        let row = hoveredWeek / columns
                        let col = hoveredWeek % columns
                        let x = startX + CGFloat(col) * (cell + spacing)
                        let y = startY + CGFloat(row) * (cell + spacing)
                        let highlight = CGRect(x: x, y: y, width: cell, height: cell)

                        context.fill(
                            RoundedRectangle(cornerRadius: 1).path(in: highlight),
                            with: .color(Color.primary.opacity(0.22))
                        )
                        context.stroke(
                            RoundedRectangle(cornerRadius: 1.5).path(
                                in: highlight.insetBy(dx: -0.5, dy: -0.5)
                            ),
                            with: .color(Color.primary.opacity(0.95)),
                            lineWidth: 1.2
                        )
                    }
                }
                .frame(height: CGFloat(rows) * (cell + spacing) - spacing)
                .onContinuousHover { phase in
                    updateHover(phase, cell: cell, canvasWidth: geometry.size.width - 60)
                }

                VStack(spacing: 12) {
                    HStack(spacing: 40) {
                        HStack(spacing: 10) {
                            LifeLegendSwatch(
                                gradient: settings.showLifeMilestones,
                                size: 16,
                                cornerRadius: 2
                            )
                            Text(settings.t(.livedWeeks, weeksLived))
                                .font(.system(size: 13))
                                .foregroundColor(.primary.opacity(0.8))
                        }

                        HStack(spacing: 10) {
                            LifeLegendSwatch(
                                color: .gray,
                                gradient: settings.showLifeMilestones,
                                opacity: settings.showLifeMilestones ? 0.12 : 0.2,
                                size: 16,
                                cornerRadius: 2
                            )
                            Text(settings.t(.remainingWeeks, totalWeeks - weeksLived))
                                .font(.system(size: 13))
                                .foregroundColor(.primary.opacity(0.8))
                        }
                    }

                    if settings.showLifeMilestones {
                        LifeMilestoneLegend()
                    }
                }
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(30)
        }
    }

    // MARK: - Hover

    private func updateHover(_ phase: HoverPhase, cell: CGFloat, canvasWidth: CGFloat) {
        switch phase {
        case .active(let location):
            let stride = cell + spacing
            let totalWidth = CGFloat(columns) * stride - spacing
            let startX = (canvasWidth - totalWidth) / 2
            let localX = location.x - startX

            guard localX >= 0, location.y >= 0 else {
                hoveredWeek = nil
                return
            }

            let col = Int(localX / stride)
            let row = Int(location.y / stride)
            guard (0..<columns).contains(col) else {
                hoveredWeek = nil
                return
            }

            let index = row * columns + col
            guard index < totalWeeks else {
                hoveredWeek = nil
                return
            }

            hoveredWeek = index
        case .ended:
            hoveredWeek = nil
        }
    }

    /// The calendar time covered by one square: one week of life.
    private func weekTooltip(_ index: Int) -> String? {
        let calendar = Calendar.current
        guard
            let start = calendar.date(byAdding: .weekOfYear, value: index, to: settings.birthDate),
            let end = calendar.date(byAdding: .day, value: 6, to: start)
        else { return nil }

        let style = Date.FormatStyle.dateTime.year().month().day().locale(settings.locale)
        let range = "\(start.formatted(style)) – \(end.formatted(style))"
        return settings.t(.weekTooltip, index + 1, range)
    }
}
