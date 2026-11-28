# iOS/CLAUDE.md

Guidance for agents working inside the `iOS/` directory.

## What this component does

Native iOS app (Swift + SwiftUI, iOS 16+). Embeds a WKWebView browser; users long-press to enter selection mode, tap a price element, and set a target. `ElementPicker.js` is injected into the page to handle element highlighting and selection. Price history is shown via the Charts framework. Authentication via Apple Sign In and Google Sign In. Push notifications delivered through APNs / FCM.

## Stack

| Layer | Technology |
|---|---|
| UI | SwiftUI (iOS 16+) |
| State management | TCA (The Composable Architecture) |
| Package structure | Swift Package Manager (`Features/` local package) |
| Project generation | XcodeGen (`project.yml`) |
| Linting | SwiftLint (`iOS/.swiftlint.yml`) |
| Formatting | SwiftFormat (`iOS/.swiftformat`) |
| Auth | Apple Sign In + Google Sign In |
| Push | APNs / FCM |

## Directory Layout

```
iOS/
├── TrackPriceApp/           # Xcode app target (thin shell)
│   └── App/                 # Entry point, AppDelegate/scene config
├── Features/                # Local Swift Package (all product code lives here)
│   ├── Sources/Features/
│   │   ├── App/             # Root AppFeature + AppView
│   │   ├── Components/      # Reusable UI components
│   │   ├── Design/          # Design tokens (RipeLayout, RipeTypography, …)
│   │   ├── Features/        # One sub-folder per screen/feature
│   │   │   ├── Home/
│   │   │   ├── TrackerList/
│   │   │   ├── TrackerDetail/
│   │   │   ├── AddTracker/
│   │   │   ├── Items/
│   │   │   ├── Settings/
│   │   │   └── Auth/
│   │   ├── Models/          # Shared data models (Tracker, Item, …)
│   │   ├── Services/        # APIClient, dependencies
│   │   └── Resources/       # Asset catalogs, fonts
│   └── Tests/FeaturesTests/
├── project.yml              # XcodeGen config
├── .swiftlint.yml           # SwiftLint rules (active)
├── .swiftlint-fix.yml       # SwiftLint auto-fix rules
└── .swiftformat             # SwiftFormat options
```

## Commands

```bash
# Open project in Xcode
open iOS/TrackPriceApp.xcodeproj

# Regenerate .xcodeproj from project.yml (if XcodeGen installed)
xcodegen generate --spec iOS/project.yml

# Lint
swiftlint lint --config iOS/.swiftlint.yml

# Auto-fix lint
swiftlint lint --fix --config iOS/.swiftlint-fix.yml

# Format
swiftformat iOS/ --config iOS/.swiftformat
```

Build and run: `Cmd+R` in Xcode. Tests: `Cmd+U`.

## TCA Conventions

Every screen follows the `@Reducer` pattern:

```
Features/<ScreenName>/
├── <ScreenName>Feature.swift   # @Reducer: State, Action, body
└── <ScreenName>View.swift      # SwiftUI view, store: StoreOf<ScreenNameFeature>
```

- `State` and `Action` are nested types inside the `@Reducer` struct — this is intentional and expected by TCA.
- Use `@Presents` for child features presented as sheet/navigation; use `PresentationAction<ChildFeature.Action>` in the parent `Action`.
- Side effects go in `Effect.run { send in … }` blocks inside `body`. Never perform async work directly in `State`.
- `@Dependency(\.apiClient) var apiClient` — inject all external dependencies via TCA's dependency system, never instantiate them directly.

## SwiftUI Coding Rules

### Body must stay clean
`body` may only contain named subview references. Never put inline layout, `.font()`, `.padding()`, `.foregroundStyle()`, or any styling directly in `body`. Extract every visual chunk into a named `private var` or `private func`.

```swift
// WRONG
var body: some View {
    VStack(spacing: 16) {
        Text(title).font(.headline).foregroundStyle(.primary)
        Button("Tap") { store.send(.buttonTapped) }
            .padding(.horizontal, 24)
    }
}

// RIGHT
var body: some View {
    mainContent
}

private var mainContent: some View {
    VStack(spacing: 16) {
        titleLabel
        actionButton
    }
}
```

### Color assets
Never write manual `Color` extension wrappers. Use Xcode 15 auto-generated asset symbols directly:

```swift
// WRONG
extension Color {
    static let ripeGreen = Color("RipeGreen")
}

// RIGHT
Color(.ripeGreen)   // auto-generated from asset catalog
```

### No static workarounds in extensions
If a stored property is needed on a View, add it to the **main struct body**, not as a `static` in an extension. Making a property `static` purely to bypass the "stored property in extension" compiler error is a code smell — it turns instance state into global state.

```swift
// WRONG — static used only to make the extension compile
extension MyView {
    static let itemHeight: CGFloat = 60   // now shared globally
}

// RIGHT — belongs in the struct
struct MyView: View {
    private let itemHeight: CGFloat = 60
    …
}
```

Layout constants that are genuinely shared / semantic (e.g. design tokens from `RipeLayout`) belong in the `Design/` module, not as ad-hoc statics on a View.

### Access control
- Mark everything `private` unless it must be `public` (cross-module) or `internal` (same-module consumption).
- `public` is required for all types and members in the `Features` SPM package that the `TrackPriceApp` target must see.

## Formatting & Linting

- **SwiftFormat**: indent 4 spaces, max width 120, wrap arguments `before-first`.
- **SwiftLint** (`.swiftlint.yml`): see inline comments in the file for TCA-specific threshold rationale.
- `Features/.build/` is excluded from linting — never lint third-party SPM checkouts.

## Lint Warnings: Fix the Code, Not the Linter

A SwiftLint warning is a signal that the code shape is wrong. Change the code so the rule is satisfied; never silence the rule.

**Forbidden workarounds** (a reviewer must reject these):
- `// swiftlint:disable`, `disable:next`, `disable:this` comments
- Adding a rule to `disabled_rules` / `excluded`, or loosening a threshold, to get one file green
- Restructuring code only to dodge a rule's detection (e.g. nesting a tuple in a tuple to stay "≤ 2 members", `static` to bypass the extension error, see above)

If you believe a rule is genuinely wrong for the whole project, say so in the PR description and propose the `.swiftlint.yml` change as its own reviewed decision. Do not slip it into a feature PR.

**Write it right the first time.** The rules agents trip on most:

| Rule | Wrong | Right |
|---|---|---|
| `large_tuple` (> 2 members) | `[(CGPoint, CGPoint, CGPoint)]` | A small named `private struct` with labelled properties (e.g. `CornerArc { start, tangent, end }`) |
| `comma` | `("MM/dd/yy",    "pattern")` aligned with extra spaces | `("MM/dd/yy", "pattern")`. No space before a comma, exactly one after; no column alignment |
| `statement_position` | `do { … }` newline `catch { … }`, or `}` newline `else` | `} catch {` / `} else {` on the same line as the closing brace |
| `identifier_name` spirit | `let r: CGFloat = 6`, `via`, `thick` | Descriptive names: `cornerRadius`, `tangent`, `lineWidth` |

Before handing work back, run `swiftlint lint --config iOS/.swiftlint.yml` (or build in Xcode) and make sure the files you touched add **zero** new warnings.

## Compiler & Concurrency Warnings: Same Rule

Compiler warnings count too, especially Swift 6 concurrency warnings ("…is an error in the Swift 6 language mode"). Fix the isolation design; never silence the checker.

**Forbidden escape hatches** (reviewer must reject): `nonisolated(unsafe)`, `@preconcurrency import`, `@unchecked Sendable`, `MainActor.assumeIsolated`, wrapping calls in `Task { @MainActor in … }` or `DispatchQueue.main.async` just to quiet a warning, or sprinkling `await` on main-actor UIKit calls from a nonisolated function.

**Do this instead:**
- Code that touches UIKit, `UIApplication`, windows/scenes, `ASAuthorizationController`, or SDK delegates annotated `@MainActor` (e.g. `ASAuthorizationControllerDelegate`, `GIDSignIn`) belongs on the main actor: mark the helper type `@MainActor`, and mark delegate classes `@MainActor` explicitly. Non-`@Sendable` closures such as the body of `withCheckedThrowingContinuation` then inherit that isolation.
- Values returned across an actor boundary (e.g. from a `@MainActor` helper into `Effect.run`) must be `Sendable`. Prefer value types and declare the conformance.
- Calling a `@MainActor` async helper from `Effect.run` with `try await` is the correct hop; no extra wrappers needed.

| Warning | Wrong | Right |
|---|---|---|
| "Call to main actor-isolated initializer … in a synchronous nonisolated context" | `MainActor.assumeIsolated { Delegate(…) }` | `@MainActor enum AppleSignInHelper` + `@MainActor final class AppleSignInDelegate` |
| "Expression is 'async' but is not marked with 'await'" on `UIApplication.shared…` | `await UIApplication.shared.connectedScenes` scattered in a nonisolated func | `@MainActor enum GoogleSignInHelper`, then the UIKit calls are plain synchronous calls |
| "Left side of nil coalescing operator '??' has non-optional type" | keep `?? ""` "just in case" | Delete the `??`. If the model type changed, the call site follows the type |

