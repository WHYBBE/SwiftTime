import SwiftUI

struct LifeYearsGridView: View {
    let totalYears: Int
    let yearsLived: Int

    private let columns = 20
    private var rows: Int {
        return (totalYears + columns - 1) / columns
    }

    var body: some View {
        VStack(alignment: .center, spacing: 20) {
            Text("Life in Years")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.white)

            Text("Each square represents one year of your life")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.6))

            LazyVGrid(columns: Array(repeating: GridItem(.fixed(24), spacing: 6), count: columns), spacing: 6) {
                ForEach(0..<totalYears, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(index < yearsLived ? Color.purple : Color.gray.opacity(0.2))
                        .frame(width: 24, height: 24)
                }
            }
            .padding(.vertical, 16)

            HStack(spacing: 40) {
                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.purple)
                        .frame(width: 20, height: 20)
                    Text("Lived: \(yearsLived) years")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.8))
                }

                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 20, height: 20)
                    Text("Remaining: \(totalYears - yearsLived) years")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
        .padding(30)
    }
}
