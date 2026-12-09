import SwiftUI
import Combine

struct ContentView: View {
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.colorScheme) private var colorScheme
    @State private var currentTime = Date()
    @State private var showSettings = false
    @State private var selectedTab = 0

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var timeData: TimeData {
        settings.timeData
    }

    var body: some View {
        ZStack {
            background

            TabView(selection: $selectedTab) {
                overviewTab
                    .tabItem {
                        Label(settings.t(.overview), systemImage: "chart.bar.fill")
                    }
                    .tag(0)

                lifeYearsTab
                    .tabItem {
                        Label(settings.t(.lifeInYears), systemImage: "calendar")
                    }
                    .tag(1)

                lifeWeeksTab
                    .tabItem {
                        Label(settings.t(.lifeInWeeks), systemImage: "square.grid.3x3.fill")
                    }
                    .tag(2)

                ForebruaryView()
                    .tabItem {
                        Label(settings.t(.forebruary), systemImage: "calendar.badge.clock")
                    }
                    .tag(3)
            }
            .id(settings.language)
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: { showSettings.toggle() }) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(width: 30, height: 30)
                        .contentShape(Circle())
                }
                .help(settings.t(.settingsHelp))
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .onReceive(timer) { _ in
            currentTime = Date()
        }
    }

    private var background: some View {
        LinearGradient(
            colors: colorScheme == .dark
                ? [Color(red: 0.06, green: 0.06, blue: 0.08), Color.black]
                : [Color(red: 0.97, green: 0.97, blue: 0.99), Color(red: 0.90, green: 0.91, blue: 0.95)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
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
                .font(.system(size: 38, weight: .bold, design: .rounded))
                .tracking(-0.6)
                .foregroundStyle(.primary)

            Capsule()
                .fill(
                    LinearGradient(
                        colors: [.blue, .purple, .pink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 48, height: 3)
                .opacity(0.85)
        }
        .padding(.bottom, 12)
    }

    private var progressSection: some View {
        VStack(spacing: 24) {
            ProgressBarView(
                title: settings.t(.today),
                progress: timeData.dayProgress,
                color: .cyan
            )

            ProgressBarView(
                title: settings.t(.thisWeek),
                progress: timeData.weekProgress,
                color: .green
            )

            ProgressBarView(
                title: settings.t(.thisMonth),
                progress: timeData.monthProgress,
                color: .yellow
            )

            ProgressBarView(
                title: settings.t(.thisYear),
                progress: timeData.yearProgress,
                color: .orange
            )

            ProgressBarView(
                title: settings.t(.lifeProgress, timeData.age, settings.expectedLifespan),
                progress: timeData.lifeProgress,
                color: .pink
            )
        }
    }

    private var statsSection: some View {
        VStack(spacing: 16) {
            Text(settings.t(.statistics))
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatCard(
                    title: settings.t(.weeksLived),
                    value: "\(timeData.weeksLived)",
                    color: .purple
                )

                StatCard(
                    title: settings.t(.weeksRemaining),
                    value: "\(timeData.remainingWeeks)",
                    color: .blue
                )

                StatCard(
                    title: settings.t(.daysLived),
                    value: "\(Int(timeData.age * 365.25))",
                    color: .green
                )

                StatCard(
                    title: settings.t(.daysRemaining),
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
                .foregroundColor(.primary.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.primary.opacity(0.05))
        .cornerRadius(12)
    }
}
