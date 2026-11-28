import Perception
import SwiftUI

extension View {
    /// Pins `content` (one button, or a stack of buttons) to the bottom of the
    /// screen as a Ripe action bar.
    ///
    /// The content stays inside the safe area with `RipeSpacing.s4` padding on
    /// every side. An opaque app-background panel with a hairline top divider
    /// sits behind it and runs edge-to-edge horizontally and down past the home
    /// indicator. Because it is a `safeAreaInset`, the bar rides above the
    /// keyboard and scroll content can scroll clear of it.
    ///
    /// - Parameters:
    ///   - isVisible: Pass `false` to hide the whole bar, background included.
    ///   - content: The bar's buttons.
    func ripeBottomBar<BarContent: View>(
        isVisible: Bool = true,
        @ViewBuilder content: @escaping () -> BarContent
    ) -> some View {
        modifier(RipeBottomBar(isVisible: isVisible, barContent: content))
    }
}

/// Stores `barContent` as an escaping closure evaluated lazily by
/// `safeAreaInset` (an untracked scope), so the bar wraps it in
/// `WithPerceptionTracking` to keep store reads inside it tracked.
private struct RipeBottomBar<BarContent: View>: ViewModifier {
    let isVisible: Bool
    let barContent: () -> BarContent

    // MARK: - Body

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                barSlotView
            }
    }
}

// MARK: - Subviews

extension RipeBottomBar {
    @ViewBuilder
    private var barSlotView: some View {
        if isVisible {
            barContainerView
        }
    }

    private var barContainerView: some View {
        WithPerceptionTracking {
            barContent()
        }
        .padding(RipeSpacing.s4)
        .frame(maxWidth: .infinity)
        .background { barBackgroundView }
        .overlay(alignment: .top) { topDividerView }
    }

    private var barBackgroundView: some View {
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

#Preview("RipeBottomBar") {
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
        .ripeBottomBar {
            RipeButton(title: "Continue", variant: .primary, size: .lg, fullWidth: true, action: {})
        }
        .navigationTitle("Bottom bar")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("RipeBottomBar Dark") {
    NavigationStack {
        VStack {
            Spacer()
            Text("Two-button stack")
                .customFont(.semibold15)
                .foregroundStyle(Color(.ripeInk2))
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(Color(.ripeBg).ignoresSafeArea())
        .ripeBottomBar {
            VStack(spacing: RipeSpacing.s3) {
                RipeButton(title: "View item", variant: .primary, size: .lg, fullWidth: true, action: {})
                RipeButton(title: "Add another", variant: .ghost, size: .lg, fullWidth: true, action: {})
            }
        }
        .navigationTitle("Bottom bar")
        .navigationBarTitleDisplayMode(.inline)
    }
    .preferredColorScheme(.dark)
}
