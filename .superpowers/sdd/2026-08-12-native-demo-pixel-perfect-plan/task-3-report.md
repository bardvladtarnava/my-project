# Task 3 report: demo-only UIKit tab root

## Status

Implemented the isolated UIKit `NativeDemoTabBarController` root. No commit was created because this workspace has no Git repository/root.

## Changed files

- `DiiaOpenSource/Modules/NativeDemo/TabBar/NativeDemoTabBarController.swift` (new)
- `DiiaOpenSource/Modules/NativeDemo/TabBar/NativeDemoTabBarItemView.swift` (new)
- `DiiaOpenSourceTests/NativeDemoTabBarTests.swift` (new)
- `DiiaOpenSource/Modules/MainTabBar/MainTabBarModule.swift`
- `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- `DiiaOpenSource.xcodeproj/project.pbxproj`

## Interface, containment, and routing evidence

- `NativeDemoTabBarController` is a `UIViewController` conforming to `MainTabRoutingProtocol` and accepts `MainTabModuleProviding`.
- Its initializer creates Feed, Documents, Services, and Menu exactly once and retains them in `modules`; selection switches the retained instances rather than rebuilding modules.
- `viewDidLoad` attaches the Feed controller. Each switch uses `willMove(toParent: nil)`, removes the old view/controller, calls `addChild`, pins the selected child to the content view, then calls `didMove(toParent: self)`. Thus only the selected module is a child while all module state remains retained.
- `MainTabAction` maps Feed, Documents, public Service, and Settings to tabs 0 through 3. A non-nil Documents child action is forwarded to `MainEmbeddable` when supported.
- `NativeDemoTabBarTests` uses a `MainTabModuleProviding` spy with distinct marker controllers. It checks the Feed initial selection, Documents routing, all four routed states, correct containment, one-time module creation, light override, black bar, fixed height, and document child-action forwarding.

## Appearance and accessibility evidence

- The root forces `NativeDemoVisualStyle.interfaceStyle` (`.light`) and uses `NativeDemoVisualStyle.tabBarHeight` (82).
- The black UIKit bar is pinned to the safe-area bottom, keeping the home-indicator area system-owned.
- The exact Ukrainian item titles are `Стрічка`, `Документи`, `Сервіси`, and `Меню`; they are written as valid UTF-8 Swift literals.
- `NativeDemoTabBarItemView` uses 24-point icons from the required active/inactive asset pairs, has compact labels, and exposes each item as an accessible button with selected state/value.
- No HTML, JavaScript, AndroidParity, or WKWebView runtime was introduced.

## Legacy separation evidence

- `MainTabBarModule` creates `NativeDemoTabBarController` only when `NativeDemoConfiguration.isEnabled` is true.
- The false branch keeps the original `MainTabBarViewController.storyboardInstantiate()` plus `MainTabBarPresenter(view: legacyView)` construction and does not inject `NativeDemoModuleFactory` into the legacy presenter.
- `NativeDemoTabBarTests` asserts default configuration is enabled and `-UseLegacyIOSFlow` disables it; the static source check confirms both isolated branches.

## PBX membership and integrity

- Added a `TabBar` NativeDemo group, both production file references/build-file entries in the app Sources phase, and `NativeDemoTabBarTests.swift` in the test group and test Sources phase.
- New object IDs `A18000000000000000000001` through `A18000000000000000000007` are uniquely defined and referenced.
- A brace-balance and required-membership scan of `project.pbxproj` completed successfully.

## Verification commands and exit codes

1. `xcodebuild test -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoTabBarTests`
   - Exit code: 1. PowerShell reported `xcodebuild` is not recognized (`CommandNotFoundException`).
2. `xcodebuild test -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoTabBarTests; xcodebuild test -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoLaunchTests; xcodebuild test -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests`
   - Exit code: 1. Each focused command failed with the same `CommandNotFoundException` because Xcode is unavailable on Windows.
3. UTF-8 PowerShell static integrity scan covering file existence, PBX references/brace balance, route mapping, containment calls, legacy branch, labels, visual tokens, asset pairs, test assertions, and absence of web-parity references.
   - Exit code: 0. Output: `PASS: 3 source files exist; PBX memberships and braces are valid; routing, containment, legacy separation, labels, light override, black bar, fixed height, and native-only source evidence are present.`
4. PBX uniqueness scan for all seven new object IDs.
   - Exit code: 0. Output: `PASS: all seven new PBX object IDs are uniquely defined and referenced.`

## Self-review

- Confirmed the root owns no legacy storyboard/nib constraints.
- Confirmed default AppRouter use remains through `MainTabBarModule`; it now receives the new root only in demo mode.
- Confirmed the bar is native UIKit and does not draw status-bar or home-indicator chrome.
- Confirmed persistent module ownership, selected-child containment, safe document action forwarding, required assets, and iOS 15-compatible UIKit APIs.

## Concerns

- Xcode, XCTest, Simulator, and snapshot execution could not be performed on this Windows machine; no such success is claimed.
- `NativeDemoHostedAcceptanceTests` currently asserts the old `MainTabBarViewController` root. It is outside Task 3's prescribed file list and will need its expected root updated by the integration task before a complete suite can pass after this intentional routing change.

## Fix round 1: legacy-flow regression coverage

### Change

- Added the smallest test seam to `MainTabBarModule`: `init(isNativeDemoEnabled: Bool = NativeDemoConfiguration.isEnabled)`. Calling `MainTabBarModule()` therefore retains the original production configuration decision exactly.
- Extended `NativeDemoTabBarTests` to construct both seams without altering global process arguments. The test asserts a `NativeDemoTabBarController` when enabled, a `MainTabBarViewController` when disabled, and a non-nil legacy `presenter` after construction.
- The disabled branch still constructs `MainTabBarViewController.storyboardInstantiate()`, makes `MainTabBarPresenter(view: legacyView)`, assigns `legacyView.presenter`, and retains that presenter in the module.

### Commands and exit codes

1. `xcodebuild test -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoTabBarTests`
   - Exit code: 1. `xcodebuild` is unavailable on Windows (`CommandNotFoundException`).
2. `xcodebuild test -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoTabBarTests; xcodebuild test -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoLaunchTests; xcodebuild test -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests`
   - Exit code: 1. All three focused commands hit the same unavailable `xcodebuild` executable; no XCTest, simulator, or snapshot success is claimed.
3. UTF-8 PowerShell static/PBX check of the constructor default, both branches, explicit legacy presenter attachment, direct root assertions, required PBX memberships, brace balance, and unique new PBX IDs.
   - Exit code: 0. Output: `PASS: configuration seam, demo/legacy root assertions, legacy presenter attachment, and PBX memberships/integrity are present.`

### Self-review

- The constructor argument is internal testable scope and defaulted to the original `NativeDemoConfiguration.isEnabled` expression; existing `MainTabBarModule()` call sites do not change.
- The legacy presenter assignment and strong retention remain explicit and branch-local.
- No global process arguments, app routing, PBX entries, or unrelated source files were changed in this fix round.
