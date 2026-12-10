import SwiftUI

// MARK: - Traditional Chinese age milestones

/// The traditional Chinese names for turning points in a life:
/// 三十而立, 四十不惑, 五十知天命, 六十耳顺, 七十古稀, 八十耄耋, 百岁期颐.
enum LifeMilestone: Int, CaseIterable, Identifiable {
    case thirty = 30
    case forty = 40
    case fifty = 50
    case sixty = 60
    case seventy = 70
    case eighty = 80
    case hundred = 100

    var id: Int { rawValue }

    /// First age (in whole years) of the band this milestone opens.
    var startAge: Int { rawValue }

    var nameKey: LocalizedKey {
        switch self {
        case .thirty: return .milestoneThirty
        case .forty: return .milestoneForty
        case .fifty: return .milestoneFifty
        case .sixty: return .milestoneSixty
        case .seventy: return .milestoneSeventy
        case .eighty: return .milestoneEighty
        case .hundred: return .milestoneHundred
        }
    }

    var color: Color {
        switch self {
        case .thirty: return Color(red: 0.29, green: 0.53, blue: 0.94)
        case .forty: return Color(red: 0.11, green: 0.64, blue: 0.65)
        case .fifty: return Color(red: 0.24, green: 0.67, blue: 0.38)
        case .sixty: return Color(red: 0.76, green: 0.80, blue: 0.22)
        case .seventy: return Color(red: 0.93, green: 0.49, blue: 0.12)
        case .eighty: return Color(red: 0.86, green: 0.30, blue: 0.31)
        case .hundred: return Color(red: 0.85, green: 0.68, blue: 0.20)
        }
    }

    /// The latest milestone the given age has reached, if any.
    static func stage(forAge age: Int) -> LifeMilestone? {
        allCases.last { age >= $0.startAge }
    }
}

// MARK: - Grid colors

enum LifeMilestonePalette {
    static let beforeThirty = Color.purple

    /// Full-color spectrum used by the "lived" legend swatch.
    static var spectrum: [Color] {
        [beforeThirty] + LifeMilestone.allCases.map(\.color)
    }

    static func color(forAge age: Int, lived: Bool, milestonesEnabled: Bool) -> Color {
        guard milestonesEnabled else {
            return lived ? beforeThirty : Color.gray.opacity(0.2)
        }

        let base = LifeMilestone.stage(forAge: age)?.color ?? beforeThirty
        // Lived cells keep the full color; time not reached yet gets a very
        // faint hint of its future band.
        return lived ? base : base.opacity(0.12)
    }

    /// Weeks are counted from birth, 52 per year.
    static func color(forWeek week: Int, lived: Bool, milestonesEnabled: Bool) -> Color {
        color(forAge: week / 52, lived: lived, milestonesEnabled: milestonesEnabled)
    }
}

// MARK: - Legend

/// A legend swatch that can show a single color or the milestone spectrum.
struct LifeLegendSwatch: View {
    var color: Color = .purple
    var gradient = false
    var opacity: Double = 1
    var size: CGFloat = 16
    var cornerRadius: CGFloat = 2

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(style)
            .opacity(opacity)
            .frame(width: size, height: size)
    }

    private var style: AnyShapeStyle {
        if gradient {
            return AnyShapeStyle(
                LinearGradient(
                    colors: LifeMilestonePalette.spectrum,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        }
        return AnyShapeStyle(color)
    }
}

/// Chips for each milestone, wrapped onto two lines when space is tight.
struct LifeMilestoneLegend: View {
    @EnvironmentObject private var settings: AppSettings

    var showsCaption = true

    /// Only milestones that can still be reached with the configured lifespan.
    private var milestones: [LifeMilestone] {
        LifeMilestone.allCases.filter { $0.startAge <= settings.expectedLifespan }
    }

    var body: some View {
        if milestones.isEmpty {
            EmptyView()
        } else {
            VStack(spacing: 7) {
                if showsCaption {
                    Text(settings.t(.milestoneLegend))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                }

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 14) {
                        ForEach(milestones) { milestone in
                            chip(milestone)
                        }
                    }
                    .fixedSize(horizontal: true, vertical: false)

                    VStack(spacing: 7) {
                        HStack(spacing: 14) {
                            ForEach(Array(milestones.prefix(4))) { milestone in
                                chip(milestone)
                            }
                        }
                        .fixedSize(horizontal: true, vertical: false)

                        HStack(spacing: 14) {
                            ForEach(Array(milestones.dropFirst(4))) { milestone in
                                chip(milestone)
                            }
                        }
                        .fixedSize(horizontal: true, vertical: false)
                    }
                }
            }
        }
    }

    private func chip(_ milestone: LifeMilestone) -> some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                .fill(milestone.color)
                .frame(width: 11, height: 11)

            Text("\(milestone.startAge) \(settings.t(milestone.nameKey))")
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)
                .fixedSize()
        }
    }
}
