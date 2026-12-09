import SwiftUI

struct LifeWeeksGridView: View {
    @EnvironmentObject private var settings: AppSettings

    let totalWeeks: Int
    let weeksLived: Int

    private let columns = 80
    private let squareSize: CGFloat = 9
    private let spacing: CGFloat = 2

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 16) {
                Text(settings.t(.lifeInWeeks))
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.primary)

                Text(settings.t(.lifeWeeksSubtitle))
                    .font(.system(size: 13))
                    .foregroundColor(.primary.opacity(0.6))

                Canvas { context, size in
                    let totalWidth = CGFloat(columns) * (squareSize + spacing) - spacing
                    let startX = (size.width - totalWidth) / 2
                    let startY: CGFloat = 0

                    for index in 0..<totalWeeks {
                        let row = index / columns
                        let col = index % columns
                        let x = startX + CGFloat(col) * (squareSize + spacing)
                        let y = startY + CGFloat(row) * (squareSize + spacing)

                        let rect = CGRect(x: x, y: y, width: squareSize, height: squareSize)
                        let color = index < weeksLived ? Color.purple : Color.gray.opacity(0.2)

                        context.fill(
                            RoundedRectangle(cornerRadius: 1).path(in: rect),
                            with: .color(color)
                        )
                    }
                }
                .frame(height: CGFloat((totalWeeks + columns - 1) / columns) * (squareSize + spacing))

                HStack(spacing: 40) {
                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.purple)
                            .frame(width: 16, height: 16)
                        Text(settings.t(.livedWeeks, weeksLived))
                            .font(.system(size: 13))
                            .foregroundColor(.primary.opacity(0.8))
                    }

                    HStack(spacing: 10) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 16, height: 16)
                        Text(settings.t(.remainingWeeks, totalWeeks - weeksLived))
                            .font(.system(size: 13))
                            .foregroundColor(.primary.opacity(0.8))
                    }
                }
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(30)
        }
    }
}
