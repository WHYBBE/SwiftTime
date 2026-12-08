import SwiftUI

// MARK: - Liquid Glass helpers (macOS 26+), material fallback on older systems

extension View {
    /// Frosted "liquid glass" card. Uses the real Liquid Glass material on macOS 26+,
    /// and an ultra-thin material card on earlier systems.
    @ViewBuilder
    func glassCard(
        cornerRadius: CGFloat = 16,
        tint: Color? = nil,
        interactive: Bool = true
    ) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        if #available(macOS 26.0, *) {
            self.glassEffect(
                .regular.tint(tint).interactive(interactive),
                in: shape
            )
        } else {
            self
                .background(.ultraThinMaterial, in: shape)
                .overlay(
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [.white.opacity(0.30), .white.opacity(0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                )
                .clipShape(shape)
        }
    }

    /// Glass button style on macOS 26+, bordered button on earlier systems.
    @ViewBuilder
    func glassButton(prominent: Bool = false) -> some View {
        if #available(macOS 26.0, *) {
            if prominent {
                self.buttonStyle(.glassProminent)
            } else {
                self.buttonStyle(.glass)
            }
        } else {
            if prominent {
                self.buttonStyle(.borderedProminent)
            } else {
                self.buttonStyle(.bordered)
            }
        }
    }
}

/// A padded card that groups controls on a Liquid Glass surface.
struct GlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 16
    var tint: Color? = nil
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(14)
            .glassCard(cornerRadius: cornerRadius, tint: tint)
    }
}
