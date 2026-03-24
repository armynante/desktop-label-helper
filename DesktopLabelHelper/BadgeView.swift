import SwiftUI

private enum DesktopLabelTokens {
    static let outerPadding: CGFloat = 18
    static let horizontalSpacing: CGFloat = 18
    static let cornerRadius: CGFloat = 20
    static let numberSize: CGFloat = 42
    static let labelSize: CGFloat = 28
    static let titleSize: CGFloat = 28
    static let subtitleSize: CGFloat = 12
}

struct BadgeView: View {
    @ObservedObject var viewModel: BadgeViewModel

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: DesktopLabelTokens.cornerRadius, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay {
                    RoundedRectangle(cornerRadius: DesktopLabelTokens.cornerRadius, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.14), lineWidth: 1)
                }

            content
                .padding(DesktopLabelTokens.outerPadding)
        }
        .frame(width: 288, height: 96)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            statusView(title: "Detecting", subtitle: "Current desktop")
        case .desktop(let index, let label, let isFallback):
            HStack(alignment: .center, spacing: DesktopLabelTokens.horizontalSpacing) {
                Text("\(index)")
                    .font(.system(size: DesktopLabelTokens.numberSize, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
                    .monospacedDigit()

                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(.system(size: DesktopLabelTokens.labelSize, weight: .medium))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Text(isFallback ? "Unmapped desktop" : "Primary display")
                        .font(.system(size: DesktopLabelTokens.subtitleSize, weight: .medium))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                }

                Spacer(minLength: 0)
            }
        case .status(let title, let subtitle):
            statusView(title: title, subtitle: subtitle)
        }
    }

    private func statusView(title: String, subtitle: String?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: DesktopLabelTokens.titleSize, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)

            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(.system(size: DesktopLabelTokens.subtitleSize, weight: .medium))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
