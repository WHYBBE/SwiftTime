import SwiftUI
import Combine

struct ContentView: View {
    @EnvironmentObject private var settings: AppSettings
    @State private var currentTime = Date()
    @State private var showSettings = false
    @State private var selectedTab = 0

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var timeData: TimeData {
        settings.timeData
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

                lifeYearsTab
                    .tabItem {
                        Label("Life in Years", systemImage: "calendar")
                    }
                    .tag(1)

                lifeWeeksTab
                    .tabItem {
                        Label("Life in Weeks", systemImage: "square.grid.3x3.fill")
                    }
                    .tag(2)

                ForebruaryView()
                    .tabItem {
                        Label("Forebruary", systemImage: "calendar.badge.clock")
                    }
                    .tag(3)
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: { showSettings.toggle() }) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(width: 30, height: 30)
                        .contentShape(Circle())
                }
                .help("设置")
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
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

                statsSection
            }
            .padding(40)
        }
    }

    private var lifeYearsTab: some View {
        ScrollView {
            LifeYearsGridView(
                totalYears: settings.expectedLifespan,
                yearsLived: timeData.yearsLived
            )
            .frame(maxWidth: .infinity)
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
                title: "Life (\(String(format: "%.1f", timeData.age)) / \(settings.expectedLifespan) years)",
                progress: timeData.lifeProgress,
                color: .pink
            )
        }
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
                    value: "\(Int(Double(settings.expectedLifespan) * 365.25 - timeData.age * 365.25))",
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
