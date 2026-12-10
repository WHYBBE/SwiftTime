import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    /// Hidden in the standard Settings scene (⌘,), shown when presented as a sheet.
    var showsDoneButton = true

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                Text(settings.t(.settings))
                    .font(.system(size: 28, weight: .bold))
                Text(settings.t(.settingsNote))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 8)

            GlassCard(cornerRadius: 18) {
                VStack(spacing: 18) {
                    DatePicker(
                        settings.t(.birthDate),
                        selection: $settings.birthDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)

                    Divider()

                    Stepper(value: $settings.expectedLifespan, in: 1...120) {
                        HStack {
                            Text(settings.t(.expectedLifespan))
                            Spacer()
                            Text(settings.t(.yearsValue, settings.expectedLifespan))
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            GlassCard(cornerRadius: 18) {
                VStack(spacing: 16) {
                    HStack {
                        Text(settings.t(.language))
                        Spacer()
                        Picker("", selection: $settings.language) {
                            Text(settings.t(.languageSystem))
                                .tag(AppLanguage.system)
                            Text("中文")
                                .tag(AppLanguage.chinese)
                            Text("English")
                                .tag(AppLanguage.english)
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .frame(width: 150)
                    }

                    Divider()

                    HStack {
                        Text(settings.t(.theme))
                        Spacer()
                        Picker("", selection: $settings.theme) {
                            Text(settings.t(.themeSystem))
                                .tag(AppTheme.system)
                            Text(settings.t(.themeLight))
                                .tag(AppTheme.light)
                            Text(settings.t(.themeDark))
                                .tag(AppTheme.dark)
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                        .frame(width: 220)
                    }

                    Divider()

                    HStack {
                        Text(settings.t(.weekStart))
                        Spacer()
                        Picker("", selection: $settings.weekStart) {
                            Text(settings.t(.weekStartSunday))
                                .tag(WeekStart.sunday)
                            Text(settings.t(.weekStartMonday))
                                .tag(WeekStart.monday)
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                        .frame(width: 220)
                    }

                    Divider()

                    Toggle(isOn: $settings.showLifeMilestones) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(settings.t(.lifeMilestones))
                            Text(settings.t(.lifeMilestonesNote))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .toggleStyle(.switch)
                }
            }

            if showsDoneButton {
                Button(settings.t(.done)) {
                    dismiss()
                }
                .glassButton(prominent: true)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 440)
        .environment(\.locale, settings.locale)
    }
}
