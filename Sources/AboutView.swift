import SwiftUI
import AppKit

/// Custom About window: app icon, version, license, upstream repository and credits.
struct AboutView: View {
    @EnvironmentObject private var settings: AppSettings
    @Environment(\.dismissWindow) private var dismissWindow

    private let repositoryURL = URL(string: "https://github.com/whynbnb/SwiftTime")!
    private let licenseURL = URL(string: "https://github.com/whynbnb/SwiftTime/blob/main/LICENSE")!

    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    private var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    }

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 10) {
                Image(nsImage: appIcon)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 112, height: 112)
                    .accessibilityHidden(true)

                VStack(spacing: 4) {
                    Text("SwiftTime")
                        .font(.system(size: 26, weight: .bold))

                    Text(settings.t(.aboutTagline))
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            GlassCard(cornerRadius: 16) {
                VStack(spacing: 0) {
                    infoRow(
                        symbol: "number",
                        label: settings.t(.versionLabel),
                        value: "\(version) (\(build))"
                    )

                    rowDivider

                    infoRow(
                        symbol: "doc.text",
                        label: settings.t(.licenseLabel),
                        value: "MIT",
                        url: licenseURL
                    )

                    rowDivider

                    infoRow(
                        symbol: "link",
                        label: settings.t(.upstreamLabel),
                        value: "whynbnb/SwiftTime",
                        url: repositoryURL
                    )
                }
            }

            Text(settings.t(.forebruaryCredit))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 8)

            Link(destination: repositoryURL) {
                Label(settings.t(.viewOnGitHub), systemImage: "arrow.up.right.square")
                    .frame(maxWidth: .infinity)
            }
            .glassButton(prominent: true)
            .controlSize(.large)

            VStack(spacing: 8) {
                Text("© 2026 0x574859 · MIT License")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button(settings.t(.close)) {
                    dismissWindow(id: "about")
                }
                .keyboardShortcut(.cancelAction)
                .glassButton()
            }
        }
        .padding(28)
        .frame(width: 380)
        .environment(\.locale, settings.locale)
    }

    // MARK: - Pieces

    private var appIcon: NSImage {
        NSWorkspace.shared.icon(forFile: Bundle.main.bundlePath)
    }

    private func infoRow(
        symbol: String,
        label: String,
        value: String,
        url: URL? = nil
    ) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 18)

            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            Spacer(minLength: 12)

            if let url {
                Link(destination: url) {
                    HStack(spacing: 3) {
                        Text(value)
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .font(.system(size: 12, weight: .medium))
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.accentColor)
            } else {
                Text(value)
                    .font(.system(size: 12, weight: .medium))
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .contentShape(Rectangle())
    }

    private var rowDivider: some View {
        Divider()
            .opacity(0.5)
    }
}
