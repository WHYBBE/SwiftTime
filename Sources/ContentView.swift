import SwiftUI

struct ContentView: View {
    @State private var birthDate = Calendar.current.date(byAdding: .year, value: -30, to: Date()) ?? Date()
    @State private var expectedLifespan = 80
    @State private var currentTime = Date()
    @State private var showSettings = false
    @State private var selectedTab = 0

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var timeData: TimeData {
        TimeData(birthDate: birthDate, expectedLifespan: expectedLifespan)
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.95)
                .ignoresSafeArea()

            TabView(selection: $selectedTab) {
                overviewTab
                    .tabItem {
                        Label("Overview", systemImage: "chart.bar.fill")
                    }
                    .tag(0)

                lifeWeeksTab
                    .tabItem {
                        Label("Life in Weeks", systemImage: "square.grid.3x3.fill")
                    }
                    .tag(1)
            }

            VStack {
                HStack {
                    Spacer()
                    Button(action: { showSettings.toggle() }) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white.opacity(0.6))
                            .padding()
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(birthDate: $birthDate, expectedLifespan: $expectedLifespan)
        }
        .onReceive(timer) { _ in
            currentTime = Date()
        }
    }

    private var overviewTab: some View {
        ScrollView {
            VStack(spacing: 32) {
                headerView

                progressSection

                lifeYearsSection

                statsSection
            }
            .padding(40)
        }
    }

    private var lifeWeeksTab: some View {
        LifeWeeksGridView(
            totalWeeks: timeData.totalWeeksInLife,
            weeksLived: timeData.weeksLived
        )
    }

    private var headerView: some View {
        VStack(spacing: 12) {
            Text("SwiftTime")
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple, .pink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Text("Time is the most valuable thing you can spend")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
                .italic()
        }
        .padding(.bottom, 20)
    }

    private var progressSection: some View {
        VStack(spacing: 24) {
            ProgressBarView(
                title: "Today",
                progress: timeData.dayProgress,
                color: .cyan
            )

            ProgressBarView(
                title: "This Week",
                progress: timeData.weekProgress,
                color: .green
            )

            ProgressBarView(
                title: "This Month",
                progress: timeData.monthProgress,
                color: .yellow
            )

            ProgressBarView(
                title: "This Year",
                progress: timeData.yearProgress,
                color: .orange
            )

            ProgressBarView(
                title: "Life (\(String(format: "%.1f", timeData.age)) / \(expectedLifespan) years)",
                progress: timeData.lifeProgress,
                color: .pink
            )
        }
    }

    private var lifeYearsSection: some View {
        LifeYearsGridView(
            totalYears: expectedLifespan,
            yearsLived: timeData.yearsLived
        )
    }

    private var statsSection: some View {
        VStack(spacing: 16) {
            Text("Statistics")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    title: "Weeks Lived",
                    value: "\(timeData.weeksLived)",
                    color: .purple
                )

                StatCard(
                    title: "Weeks Remaining",
                    value: "\(timeData.remainingWeeks)",
                    color: .blue
                )

                StatCard(
                    title: "Days Lived",
                    value: "\(Int(timeData.age * 365.25))",
                    color: .green
                )

                StatCard(
                    title: "Days Remaining",
                    value: "\(Int(Double(expectedLifespan) * 365.25 - timeData.age * 365.25))",
                    color: .orange
                )
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(color)

            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}
