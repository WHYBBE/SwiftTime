import SwiftUI

struct LifeYearsGridView: View {
    @EnvironmentObject private var settings: AppSettings

    let totalYears: Int
    let yearsLived: Int

    private let columns = 20
    private var rows: Int {
        return (totalYears + columns - 1) / columns
    }

    var body: some View {
        VStack(alignment: .center, spacing: 20) {
            Text(settings.t(.lifeInYears))
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.primary)

            Text(settings.t(.lifeYearsSubtitle))
                .font(.system(size: 13))
                .foregroundColor(.primary.opacity(0.6))

            LazyVGrid(columns: Array(repeating: GridItem(.fixed(24), spacing: 6), count: columns), spacing: 6) {
                ForEach(0..<totalYears, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LifeMilestonePalette.color(
                                forAge: index,
                                lived: index < yearsLived,
                                milestonesEnabled: settings.showLifeMilestones
                            )
                        )
                        .frame(width: 24, height: 24)
                }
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
}
