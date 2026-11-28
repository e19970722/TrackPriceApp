import SwiftUI

/// The visual style of a `RipeButton`.
public enum RipeButtonVariant {
    case primary
    case secondary
    case ghost
    case outline
    case danger
}

/// The size of a `RipeButton`, controlling height and font size.
public enum RipeButtonSize {
    case sm
    case md
    case lg
}

/// Press feedback for `RipeButton`.
///
/// A custom `ButtonStyle` (unlike `PlainButtonStyle`) does not apply SwiftUI's automatic
/// disabled dimming, so `RipeButton` can render opaque disabled colours instead of a
/// semi-transparent label. Pressed state uses a subtle scale rather than opacity.
private struct RipeButtonPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// A pill-shaped button following the Ripe design system.
///
/// By default the button uses a `Capsule` (full-pill) background. Pass a non-nil `cornerRadius`
/// to use a `RoundedRectangle` instead — useful when the design calls for a specific radius
/// (e.g. `RipeRadius.card` for large CTA blocks).
public struct RipeButton: View {
    let title: String
    var variant: RipeButtonVariant
    var size: RipeButtonSize
    var systemImage: String?
    var trailingSystemImage: String?
    var fullWidth: Bool
    var cornerRadius: CGFloat?
    var action: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.isEnabled) private var isEnabled

    public init(
        title: String,
        variant: RipeButtonVariant = .primary,
        size: RipeButtonSize = .md,
        systemImage: String? = nil,
        trailingSystemImage: String? = nil,
        fullWidth: Bool = false,
        cornerRadius: CGFloat? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.variant = variant
        self.size = size
        self.systemImage = systemImage
        self.trailingSystemImage = trailingSystemImage
        self.fullWidth = fullWidth
        self.cornerRadius = cornerRadius
        self.action = action
    }

    // MARK: - Body

    public var body: some View {
        Button(action: action) {
            buttonLabelView
        }
        .buttonStyle(ripeButtonStyle)
    }
}

// MARK: - Subviews

extension RipeButton {
    private var buttonLabelView: some View {
        HStack(spacing: RipeSpacing.s2) {
            if let systemImage {
                leadingIconView(systemImage)
            }
            buttonTitleText
            if let trailingSystemImage {
                trailingIconView(trailingSystemImage)
            }
        }
        .frame(maxWidth: fullWidth ? .infinity : nil)
        .frame(height: buttonHeight)
        .padding(.horizontal, horizontalPadding)
        .background(buttonBackgroundView)
        .foregroundStyle(foregroundColor)
        .overlay(outlineStrokeView)
    }

    private func leadingIconView(_ name: String) -> some View {
        Image(systemName: name)
            .iconFont(size: iconSize, weight: .semibold)
    }

    private var buttonTitleText: some View {
        Text(title)
            .customFont(labelFont)
            .fontWeight(.semibold)
    }

    private func trailingIconView(_ name: String) -> some View {
        Image(systemName: name)
            .iconFont(size: iconSize, weight: .semibold)
    }

    @ViewBuilder
    private var buttonBackgroundView: some View {
        if let r = cornerRadius {
            RoundedRectangle(cornerRadius: r, style: .continuous)
                .fill(backgroundColor)
                .ripeShadow(backgroundShadow)
        } else {
            Capsule()
                .fill(backgroundColor)
                .ripeShadow(backgroundShadow)
        }
    }

    @ViewBuilder
    private var outlineStrokeView: some View {
        if variant == .outline {
            if let r = cornerRadius {
                RoundedRectangle(cornerRadius: r, style: .continuous)
                    .strokeBorder(Color(.ripeLine), lineWidth: 1.5)
            } else {
                Capsule()
                    .strokeBorder(Color(.ripeLine), lineWidth: 1.5)
            }
        }
    }

    private var ripeButtonStyle: some ButtonStyle {
        RipeButtonPressStyle()
    }
}

// MARK: - Helpers

extension RipeButton {
    private var buttonHeight: CGFloat {
        switch size {
        case .sm: 38
        case .md: 46
        case .lg: 54
        }
    }

    private var horizontalPadding: CGFloat {
        switch size {
        case .sm: RipeSpacing.s3
        case .md: RipeSpacing.s4
        case .lg: RipeSpacing.s5
        }
    }

    private var iconSize: CGFloat {
        switch size {
        case .sm: 13
        case .md: 15
        case .lg: 17
        }
    }

    private var labelFont: CustomFont {
        switch size {
        case .sm: .semibold13
        case .md: .semibold15
        case .lg: .semibold17
        }
    }

    private var backgroundColor: Color {
        isEnabled ? enabledBackgroundColor : disabledBackgroundColor
    }

    private var enabledBackgroundColor: Color {
        switch variant {
        case .primary:   Color(.ripeAccent)
        case .secondary: Color(.ripeSurface2)
        case .ghost:     .clear
        case .outline:   .clear
        case .danger:    Color(red: 0.98, green: 0.89, blue: 0.87)
        }
    }

    private var foregroundColor: Color {
        isEnabled ? enabledForegroundColor : Color(.ripeInk3)
    }

    private var enabledForegroundColor: Color {
        switch variant {
        case .primary:   Color(.ripeAccentInk)
        case .secondary: Color(.ripeInk)
        case .ghost:     Color(.ripeAccent)
        case .outline:   Color(.ripeInk)
        case .danger:    Color(.ripeDanger)
        }
    }

    /// Opaque disabled fill, so content behind the button never shows through.
    private var disabledBackgroundColor: Color {
        switch variant {
        case .primary, .secondary, .danger: Color(.ripeSurface2)
        case .ghost, .outline:              .clear
        }
    }

    private var backgroundShadow: RipeShadow {
        guard isEnabled, variant == .primary, colorScheme == .light else {
            return RipeShadow(color: .clear, radius: 0, x: 0, y: 0)
        }
        return .soft
    }
}

// MARK: - Preview

#Preview("RipeButton") {
    VStack(spacing: RipeSpacing.s3) {
        RipeButton(title: "Primary", action: {})
        RipeButton(title: "Secondary", variant: .secondary, action: {})
        RipeButton(title: "Ghost", variant: .ghost, action: {})
        RipeButton(title: "Outline", variant: .outline, action: {})
        RipeButton(title: "Danger", variant: .danger, action: {})
        RipeButton(title: "Primary Small", size: .sm, action: {})
        RipeButton(title: "Primary Large", size: .lg, action: {})
        RipeButton(title: "With Icon", systemImage: "cart.fill", action: {})
        RipeButton(
            title: "Full Width",
            trailingSystemImage: "arrow.right",
            fullWidth: true,
            action: {}
        )
        RipeButton(title: "Disabled", action: {})
            .disabled(true)
        RipeButton(title: "Secondary Disabled", variant: .secondary, action: {})
            .disabled(true)
    }
    .padding(RipeSpacing.s5)
    .background(Color(.ripeBg))
}

#Preview("RipeButton Dark") {
    VStack(spacing: RipeSpacing.s3) {
        RipeButton(title: "Primary", action: {})
        RipeButton(title: "Secondary", variant: .secondary, action: {})
        RipeButton(title: "Ghost", variant: .ghost, action: {})
        RipeButton(title: "Outline", variant: .outline, action: {})
        RipeButton(title: "Disabled", action: {})
            .disabled(true)
        RipeButton(title: "Secondary Disabled", variant: .secondary, action: {})
            .disabled(true)
    }
    .padding(RipeSpacing.s5)
    .background(Color(.ripeBg))
    .preferredColorScheme(.dark)
}
