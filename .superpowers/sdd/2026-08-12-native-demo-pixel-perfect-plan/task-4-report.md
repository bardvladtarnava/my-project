# Task 4 report — Native demo Feed

## Changed files

- `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedModule.swift` — demo-only native Feed module.
- `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedViewController.swift` — offline `UIScrollView` composition, section geometry, inert action routing.
- `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedViews.swift` — purpose-built UIKit views for greeting, cards, quick actions, banner, news, services, notifications, and local image resolution.
- `DiiaOpenSource/Modules/NativeDemo/NativeDemoModuleFactory.swift` — demo factory now returns `NativeDemoFeedModule(feed: repository.feed).viewController()`.
- `DiiaOpenSourceTests/NativeDemoFeedVisualTests.swift` — 390-point order/geometry, local-image, and nil-action tests.
- `DiiaOpenSourceTests/NativeDemoFeedTests.swift` — retains legacy provider coverage and adds native no-op coverage.
- `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift` — expects the native Feed controller from the demo factory and selected Feed tab.
- `DiiaOpenSource.xcodeproj/project.pbxproj` — adds the three implementation files and visual test to their appropriate source phases/groups.

## Geometry and hierarchy evidence

`NativeDemoFeedViewController` builds a UIKit-only `UIScrollView` with a vertical stack. At 390 points the stack has 24-point content margins and 24-point section gaps. It uses: a 30-point greeting; a 342×158 invincibility card with a 20-point radius; 3 equal quick-action columns with 53×53 black tiles; a 342×204, 20-point-radius drone banner; then the `Що нового?` heading and horizontal news cards. Popular services and notifications follow the reference-critical content. `NativeDemoFeedVisualTests` asserts the required first-viewport ordering, fixed sizes, margins, and gaps.

## Bundled images, inert actions, and factory isolation

The image resolver only queries `Bundle(for: NativeDemoFeedViewController.self)` under `NativeDemoFeed`; it passes only file URLs to image views. The three available JPG files are present. Quick-action images use local application/component assets; a deterministic local `photo` placeholder is used when unavailable. The Feed contains no `URLSession`, HTTP URL, API factory, `FeedModule`, or legacy-renderer use. Fixture items with `action == nil` are omitted from the route map, so callbacks return `false` without routing or network work; tests assert the route list remains empty. The legacy `NativeDemoFeedContentProvider` and old Feed behavior are left in place for the legacy flow.

## Commands and results

1. `xcodebuild test -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoFeedVisualTests` — exit 1. Windows has no `xcodebuild` executable; no Apple test, simulator, or snapshot claim is made.
2. `if (Get-Command swiftc ...) ...; if (Get-Command xcodebuild ...) ...` — exit 0; both `swiftc` and `xcodebuild` are unavailable on this Windows host.
3. PowerShell source/PBX/resource integrity script — exit 0: `PASS: source is local-only; PBX source/test entries and feed JPG resources exist.` It verified all new source/test file paths, every new PBX identifier, absence of `URLSession`, `http(s)://`, and `FeedModule(` in the native Feed implementation, and the three local JPG files.

## PBX integrity

`A190…01/02/03` are app-source build entries for the module, controller, and views; `A190…07` is the test-source entry; `A190…04/05/06/08` are their file references. Each was found in the PBX object graph and correct source phase/group by the integrity script.

## Self-review and concerns

The implementation is isolated to the demo factory and does not alter legacy Feed networking or rendering. The visual hierarchy is purpose-built UIKit and forces light appearance. The remaining limitation is platform verification: this Windows host cannot compile UIKit or execute the required Apple test/snapshot suite. An Xcode/macOS run is still needed for compilation and the masked ≤1% Feed comparison.

## Fix round 1

- Replaced the unavailable quick-action image names for the three known fixture IDs with deterministic local SF Symbol mappings: `scanner` → `viewfinder`, `military-bonds` → `banknote.fill`, and `offline` → `wifi.slash`. Unknown future IDs still resolve a local named/component image when present, otherwise use the single local `photo` placeholder; no remote URL is used.
- Added tests that assert all three semantic symbols are exact, distinct, and non-placeholder, and that a future unknown ID returns `photo`.
- Corrected the compile-risk access from `feed.invincibility` to `feed.invincibilityCard`; added a custom-fixture test through the controller's item-ID seam.
- Removed the duplicate `addSubview(rows)` calls in the services and notifications containers; `addPinned(rows)` performs the single attachment.
- Renamed/wired `NativeDemoSnapshotTests.testFeedSnapshotAt390x844` to render `NativeDemoFeedModule(feed: repository.feed).viewController()` with its existing `feed-390x844` attachment/reference ID. The unrelated hosted-acceptance expectation was not changed.

Commands/results:

1. `xcodebuild test -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoFeedTests -only-testing:DiiaOpenSourceTests/NativeDemoFeedVisualTests -only-testing:DiiaOpenSourceTests/NativeDemoSnapshotTests` — exit 1 because `xcodebuild` is not installed on this Windows host. No XCTest, simulator, or snapshot success is claimed.
2. Scoped PowerShell source/PBX check — exit 0: verified the three exact semantic mappings, `feed.invincibilityCard` construction, native Feed snapshot subject, no duplicate rows attachment, no remote/feed-session marker, and visual-test PBX entries.

Self-review: the mappings are internal and deterministic at iOS 15+, use no network/runtime web path, and preserve the generic fallback only for unknown future data. The remaining concern is unchanged: macOS/Xcode must compile and run the focused Feed, visual, and snapshot tests.
