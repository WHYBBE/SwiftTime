import SwiftUI

struct SettingsView: View {
    @Binding var birthDate: Date
    @Binding var expectedLifespan: Int
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Text("Settings")
                .font(.system(size: 28, weight: .bold))
                .padding(.top, 20)

            Form {
                DatePicker(
                    "Birth Date",
                    selection: $birthDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)

                Stepper(
                    "Expected Lifespan: \(expectedLifespan) years",
                    value: $expectedLifespan,
                    in: 1...120
                )
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)

            Button("Done") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            .padding(.bottom, 20)
        }
        .frame(width: 400, height: 500)
    }
}
