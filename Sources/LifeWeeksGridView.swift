import SwiftUI

struct LifeWeeksGridView: View {
    @EnvironmentObject private var settings: AppSettings

    let totalWeeks: Int
    let weeksLived: Int

    private let columns = 80
    private let maxSquareSize: CGFloat = 9
    private let spacing: CGFloat = 2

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

                Text(settings.t(.lifeWeeksSubtitle))
                    .font(.system(size: 13))
                    .foregroundColor(.primary.opacity(0.6))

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
                }
                .frame(height: CGFloat(rows) * (cell + spacing) - spacing)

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
}
