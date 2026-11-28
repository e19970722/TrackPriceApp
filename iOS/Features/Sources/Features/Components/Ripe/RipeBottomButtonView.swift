import SwiftUI

/// The primary call-to-action pinned to the bottom of a screen.
///
/// Wraps a large, full-width primary `RipeButton` with `RipeSpacing.s4` padding
/// on every side. An opaque app-background panel with a hairline top divider
/// sits behind it, running edge-to-edge horizontally and under the home
/// indicator, while the button itself stays inside the safe area.
///
/// Place it in `.safeAreaInset(edge: .bottom, spacing: 0)`. Disable it with the
/// caller's `.disabled(_:)`; `RipeButton` reads `isEnabled` from the environment.
struct RipeBottomButtonView: View {
    let title: String
    var systemImage: String?
    var trailingSystemImage: String?
    var cornerRadius: CGFloat?
    var action: () -> Void

    init(
        title: String,
        systemImage: String? = nil,
        trailingSystemImage: String? = nil,
        cornerRadius: CGFloat? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.trailingSystemImage = trailingSystemImage
        self.cornerRadius = cornerRadius
        self.action = action
    }

    // MARK: - Body

    var body: some View {
        primaryButton
            .padding(RipeSpacing.s4)
            .frame(maxWidth: .infinity)
            .background { panelBackgroundView }
            .overlay(alignment: .top) { topDividerView }
    }
}

// MARK: - Subviews

extension RipeBottomButtonView {
    private var primaryButton: some View {
        RipeButton(
            title: title,
            variant: .primary,
            size: .lg,
            systemImage: systemImage,
            trailingSystemImage: trailingSystemImage,
            fullWidth: true,
            cornerRadius: cornerRadius,
            action: action
        )
    }

    private var panelBackgroundView: some View {
        Color(.ripeBg)
            .ignoresSafeArea(edges: [.horizontal, .bottom])
    }

    private var topDividerView: some View {
        Rectangle()
            .fill(Color(.ripeLine))
            .frame(height: 1)
            .ignoresSafeArea(edges: .horizontal)
    }
}

// MARK: - Preview

@MainActor
private func ripeBottomButtonPreview(isDisabled: Bool = false) -> some View {
    NavigationStack {
        ScrollView {
            VStack(alignment: .leading, spacing: RipeSpacing.s3) {
                ForEach(1 ... 30, id: \.self) { row in
                    Text("Row \(row)")
                        .customFont(.medium15)
                        .foregroundStyle(Color(.ripeInk))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(RipeSpacing.s5)
        }
        .background(Color(.ripeBg).ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            RipeBottomButtonView(
                title: "Continue",
                trailingSystemImage: "arrow.right",
                action: {}
            )
            .disabled(isDisabled)
        }
        .navigationTitle("Bottom button")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("RipeBottomButtonView") {
    ripeBottomButtonPreview()
}

#Preview("RipeBottomButtonView Dark") {
    ripeBottomButtonPreview()
        .preferredColorScheme(.dark)
}

#Preview("RipeBottomButtonView Disabled") {
    ripeBottomButtonPreview(isDisabled: true)
}

#Preview("RipeBottomButtonView Disabled Dark") {
    ripeBottomButtonPreview(isDisabled: true)
        .preferredColorScheme(.dark)
}
