# Native demo task 9 checkpoint

## Scope

Replaced only the native-demo Menu placeholder. Feed, Documents, and Services
remain their existing native controllers; the legacy `MenuModule` and
`MenuPresenter` remain available for the `-UseLegacyIOSFlow` path.

## Implementation

- `NativeDemoMenuModule` instantiates the existing `MenuViewController` and
  injects `NativeDemoMenuPresenter`; it does not use network, authentication,
  or Android-parity runtime code.
- Menu sections and footer come from `NativeDemoRepositoryProtocol`. The shared
  state store controls the exact secret-mode labels and is not cleared when
  secret mode is turned off or logout is confirmed. The menu re-renders on
  return so the label remains current.
- Notifications and FAQ are empty UIKit screens. Diia.Sign, connected devices,
  and support are local UIKit stubs; signing history is a local unavailable
  message. Device-ID copy uses `UIPasteboard` and reports its result visibly.
- Update displays an accessible UIKit confirmation before, and only before,
  opening `https://apps.apple.com/ua/app/id1489717872`.
- Native settings use the required document-order, PIN, biometric,
  notification-settings order. Document order uses the existing
  `NativeDemoDocumentOrderViewController` and the shared state store; PIN and
  notification settings are safe demo messages and biometric state is local.
- The exact demo logout confirmation is a no-op on confirmation: it does not
  authenticate, route, clear state, or exit.

## Verification

Focused XCTest was attempted before and after implementation:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoMenuTests -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests test
```

Both attempts exited `1` before test discovery because this Windows host has
no `xcodebuild` executable. Static PBX/source validation exited `0`: 673 PBX
definitions, zero duplicate definitions, all 6 required files present, 4/4
app-source memberships, 1/1 test-source membership, zero banned demo-menu
references, 7/7 required strings/URL, shared document-order wiring, legacy
logout preservation, and native menu-factory replacement all confirmed.

## Remaining verification

Run the focused XCTest command and manually inspect the Menu flow in Xcode on
macOS. No simulator runtime is available on this host.

## Fix round 1

The full-screen navigation controllers used for menu stubs and settings had
modal roots without a return control. Both `NativeDemoStubViewController` and
`NativeDemoSettingsViewController` now add a visible close bar button with the
VoiceOver label `Закрити`; the normal action calls `dismiss(animated: true)`.

Focused tests now exercise the presenter-to-`NativeDemoMenuView` dispatch and
reload seam, invoke both close-item selectors through UIKit, and use the real
`MenuViewController` presentation method to inspect stub/settings navigation
modals and update/logout alerts. The focused xcodebuild command was attempted
before and after this fix but exited 1 before test discovery because Windows
does not provide xcodebuild. Static PBX/source validation exited 0: 673 PBX
definitions, no duplicates, both close controls and production dismissal
wiring, dispatch/UIkit/close-action test coverage, no network/auth/WebKit/
Android-parity menu references, and required strings confirmed.

## Final whole-feature fix wave — 2026-08-12

The final review's five findings are implemented: exact actual-safe-area/reference-manifest snapshot transforms and transform tests; `Що шукаєте?`; fresh QR payload per new QR presentation with retry reuse; explicit deterministic CoreGraphics/UIKit Feed icons and fixed-color motifs; and >=44-point stack/search touch plus accessibility areas with reference-sized visuals at 390 and 320 widths.

The automated <=1% masked contract applies to exactly Feed, document face, Services, and document management, with tolerance still 3/255. Services search, Menu, and secret borders have no approved baselines; their hosted checks emit `services-search-manual.png`, `menu-manual.png`, and `secret-borders-manual.png` for required manual macOS inspection.

Focused affected and full XCTest commands each exited 1 before compilation/discovery because `xcodebuild` is unavailable. Windows-safe results: 255 Swift files delimiter-clean, 713 PBX objects with zero duplicate/unresolved IDs and complete changed-file membership, four-reference regeneration with all eight hashes unchanged, and clean dynamic-color/Feed-artwork/offline scans. No PBX edit or Git commit/worktree was needed. Apple compilation, tests, four fractions, and manual attachment review remain pending.

### Foreign-stack ancestor hit-test correction

The stack target no longer extends outside `bottomButtonGroup.bounds`. The holder expands upward by the target/visual delta, the 44-point button is top-pinned inside it, and the owner plus 32-point visual are inset to preserve their exact absolute positions. A real hosted-window `hitTest` assertion covers a point in the formerly clipped 12-point strip and requires the stack button; it also checks superview containment and >=44-point button/accessibility frames at 390 and 320 widths. Exact 390 geometry remains target `(264,351,44,44)` and visual `(276,363,32,32)`. The focused Documents command could not pass tool discovery because Windows has no `xcodebuild`; scoped static/delimiter/PBX checks passed. No commit/PBX change.
