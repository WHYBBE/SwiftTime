import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.dismiss) private var dismiss

    /// Hidden in the standard Settings scene (⌘,), shown when presented as a sheet.
    var showsDoneButton = true

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                Text("Settings")
                    .font(.system(size: 28, weight: .bold))
                Text("设置会保存在本机，并立即应用到主窗口与菜单栏面板。")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 8)

            GlassCard(cornerRadius: 18) {
                VStack(spacing: 18) {
                    DatePicker(
                        "Birth Date",
                        selection: $settings.birthDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)

                    Divider()

                    Stepper(value: $settings.expectedLifespan, in: 1...120) {
                        HStack {
                            Text("Expected Lifespan")
                            Spacer()
                            Text("\(settings.expectedLifespan) years")
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if showsDoneButton {
                Button("Done") {
                    dismiss()
                }
                .glassButton(prominent: true)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 420)
    }
}
