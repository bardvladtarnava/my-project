# Task 9 report — final static audit, smoke gate, and handoff

## Status

**NOT COMPLETE — PENDING REQUIRED MACOS VERIFICATION.** The comprehensive Windows-safe static audit passes after two bounded final-audit fixes. Required macOS dependency resolution, Swift compilation, XCTest, iOS Simulator smoke QA, rendered pixel fractions, and manual screenshot review were unavailable and remain unexecuted.

**One-line audit summary:** 713 PBX objects, 239 target-membered Swift sources, 129 rasters, 29 PDFs, 18 SVGs, 49 XML files, 60 JSON documents, the schema-2 reference set, 27 Services mappings, launch/light/offline bans, and 121 XCTest methods passed their Windows-safe gates; Apple execution and visual acceptance remain pending.

No commit, branch, worktree, or SHA was created. The shared workspace has no `.git` metadata, and `git rev-parse --show-toplevel` reports that it is not a Git repository.

## Files changed by Task 9

- `README.md` — native pixel-perfect demo, reference paths, 390×728 selected-content comparator, 1% threshold, native/system chrome boundary, Apple snapshot/full commands, exact legacy flag, and pending-macOS notice.
- `docs/superpowers/checkpoints/native-demo-final-verification.md` — final audit evidence, command outcomes, fixes, and residual gates.
- `DiiaOpenSourceTests/NativeDemoMenuTests.swift` — one delimiter-order correction in an existing assertion; no test semantics changed.
- `DiiaOpenSource/Modules/NativeDemo/TabBar/NativeDemoTabBarController.swift` — fixed top-blue root background replaces a dynamic system background.
- `DiiaOpenSource/Modules/NativeDemo/NativeDemoPlaceholderViewController.swift` — fixed top-blue placeholder background replaces a dynamic system background.
- `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedViews.swift` — fixed black-at-0.6 news-date color replaces `.secondaryLabel`.
- `.superpowers/sdd/2026-08-12-native-demo-pixel-perfect-plan/progress.md` — Task 9 handoff status.
- `.superpowers/sdd/2026-08-12-native-demo-pixel-perfect-plan/task-9-report.md` — this report.

`Tools/build-native-demo-reference-baselines.ps1` was run. It rewrote the generated reference files deterministically, but before/after SHA-256 output matched for all eight PNGs.

## Findings and corrections

### Test-source compile blocker

A stack-aware lexical scan reproduced one malformed delimiter sequence at `NativeDemoMenuTests.swift:214`. The assertion opened `XCTAssertEqual`, `.message`, `.init`, and an array, but `)))])` closed the outer call before the array. The minimal correction is `))])`. The focused eight-file Task 7 lexical scan and the subsequent all-255-Swift scan exited `0`.

The focused `NativeDemoMenuTests` Xcode command was attempted after the fix and exited `1` before compilation/discovery because `xcodebuild` is unavailable. The correction is therefore static evidence, not a compiler or XCTest result.

### Dynamic-color violations

The NativeDemo semantic-color scan initially found `.systemBackground` twice and `.secondaryLabel` once. These were replaced only with fixed demo colors: `NativeDemoVisualStyle.topBlue` for both backgrounds and `UIColor.black.withAlphaComponent(0.6)` for the Feed news date. The post-fix scan exited `0` with zero prohibited dynamic-color assignments, and the all-Swift lexical scan remained clean.

The focused TabBar/FeedVisual/VisualStyle Xcode command was attempted and exited `1` before discovery for the same missing-tool reason.

## Windows-safe audit evidence

### PBX, paths, memberships, and iOS 15

- 713 top-level PBX definitions; zero duplicate and zero unresolved IDs.
- 281 file references; 279 filesystem-backed references resolved; zero missing; two product/SDK references intentionally skipped.
- All 222 `DiiaOpenSource` Swift filenames exactly match the app Sources phase; all 17 `DiiaOpenSourceTests` Swift filenames exactly match the test Sources phase; no duplicate basenames or set differences.
- NativeDemo Feed/Documents/Services folders and `Assets.xcassets` are app Resources; `ReferenceImages/NativeDemoPixelPerfect` is a test Resource.
- App Debug/Release and test Debug/Release deployment settings are all `15.0`.

### Source, structured files, and merge safety

- All 255 repository Swift files are strict UTF-8, nonempty, and stack-delimiter balanced.
- Parsed as XML: 8 plist, 8 storyboard, 13 xib, 1 xcscheme, 1 workspace XML, and 18 SVG files; zero failures.
- Parsed as JSON: 59 `.json` files and `Package.resolved`; zero failures.
- Zero merge-marker files.
- Local tool inventory: `xcodebuild`, `swift`, `swiftc`, and `swiftlint` are all missing, so source scans cannot be represented as Swift compilation or lint success.

### Raster/vector/reference integrity

- All 119 PNG and 10 JPEG files have valid signatures, decode through System.Drawing, and have positive dimensions; PNG IHDR dimensions match decoded dimensions.
- All 29 PDFs have `%PDF-` headers, EOF markers, and positive MediaBoxes. Twenty-eight are 24×24, including the 27 service glyphs; the existing tryzub asset is 48.375×48.375.
- All 18 SVG files parse and declare a viewBox or explicit dimensions.
- All 55 asset-catalog `Contents.json` documents resolve exactly 115 declared media files; no declared asset is missing and no asset media file is orphaned.
- The three demo document JPEGs are `210×280`, `210×286`, and `210×288`; the Feed JPEGs are `940×556`, `940×306`, and `40×306`.
- Manifest schema 2 has exactly Feed, document face, Services, and document management. Its reference canvas is 390×844 and comparison output is 390×728. Source hashes/dimensions match; crops are in bounds; all eight outputs are valid 390×728 PNGs.
- Binary-mask inventory: Feed `279,418` compared / `4,502` excluded; document face `248,244` / `35,676`; Services and management each `283,920` / `0`. All-white masks are valid for the latter two because system chrome was removed by the content crop and no privacy rectangle remains in those states.
- A fresh generator run exited `0`, and every before/after baseline/mask SHA-256 was identical.

### Native-only, offline, launch, appearance, and Services contracts

- Zero iOS HTML/CSS/JavaScript parity files; zero production/PBX `AndroidParity` or `WKWebView` references.
- Zero `URLSession`, WebKit, known network-client, API-client, or authentication-service primitives in NativeDemo production sources.
- The three URL literals are bounded exceptions rather than demo app-data networking: QR payload text, locally handled policy metadata, and a confirmation-gated App Store route. Feed and Services fixture actions remain inert and repository-backed.
- The exact production `-UseLegacyIOSFlow` string occurs once in `arguments.contains`; only it restores the original storyboard root. Three near-match cases are covered as demo-preserving.
- Tab enum, module construction, and routing order are Feed → Documents → Services → Menu, with all eight paired active/inactive assets.
- Default `AppRouter` enters `MainTabBarModule` with `needPincode: false`; legacy code remains in the opposite branch.
- `NativeDemoVisualStyle.interfaceStyle` is `.light`; 13 production assignments force it across the root and local routes; the post-fix dynamic-color ban has zero hits.
- `Tools/verify_native_demo_services.ps1` exited `0`: 27 repository IDs, 27 literal renderer mappings, 27 present 24×24 PDFs, and 27 unique hashes, plus passing geometry/search/offline/PBX/iOS-15 checks.

### Tests and static acceptance coverage

The test target contains 121 test methods in 16 XCTestCase classes. Source review covers default/legacy launch; tab routing/containment; Feed order, assets, and no-ops; all five documents, QR flip/retry, management, secret text/photo/offset behavior, accessibility, reorder, persistence, and reload; all 27 Services plus two-/three-character search boundaries; Menu routes/update/logout; and comparator normalization, tolerance, masks, errors, heatmap, source crops, resize boundaries, and four production-routed snapshot states.

The comparator contract renders the production-selected application controller, normalizes it to 390×728 sRGB RGBA8, accepts per-channel differences through 3/255, excludes mask pixels, and asserts `changedFraction <= 0.01`. This audit verified the source contract and resources only; it did not execute UIKit or XCTest.

## Apple commands and exact results

The required commands were attempted:

```powershell
xcodebuild -resolvePackageDependencies -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoSnapshotTests -only-testing:DiiaOpenSourceTests/NativeDemoHostedAcceptanceTests -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests test
```

Each exited `1` immediately with `CommandNotFoundException`: `xcodebuild` is not recognized. Focused Menu and TabBar/FeedVisual/VisualStyle commands failed the same way. No package, compilation, test-discovery, XCTest, simulator, screenshot, attachment, or fraction result exists from this host.

## Whole-feature review gate

The Windows whole-feature review covered plan alignment, native/reference architecture, legacy isolation, offline guarantees, PBX/resources, fixed-light styling, comparator/test design, and functional test coverage. It found and corrected the delimiter blocker and three dynamic-color violations. No remaining Windows-static Critical or Important finding was identified.

The feature cannot be declared complete because the plan explicitly requires the unexecuted Apple gates below.

## Exact residual blockers and concerns

1. **Required macOS/Xcode gate:** package resolution, Swift compilation, focused tests, and full XCTest have not executed.
2. **Required simulator smoke:** default bypass, four tabs, initial Feed, five document faces/QR sides, Add/Reorder, secret text/photo/offset, Services search boundaries, Menu/update/logout, persistence/relaunch, dark-mode resistance, and exact legacy restoration have not been exercised on iOS.
3. **Required visual acceptance:** no actual UIKit render or per-screen fraction exists for Feed, document face, Services, or document management; all four must measure at most 1% on the target simulator. No actual/reference/diff failure attachment has been produced or inspected.
4. **Manual-only visual surfaces:** the approved manifest contains no Search, Menu, or secret-border baselines. Their behavior/layout is tested in source, but the Task 9 visual review for these surfaces remains manual macOS evidence rather than an automated 1% comparison.
5. **Successful-fraction capture:** snapshot tests retain images and include the fraction in failure diagnostics, but successful assertions do not persist per-screen percentages. The macOS verifier must capture/log the four results when completing the checkpoint.
6. **Renderer/runtime variance:** fonts, SF Symbols, blur, UIKit layout timing, PDF rendering, accessibility-driven alerts, collection scrolling, and interpolation can only be validated on the selected Xcode/iOS runtime.
7. **Non-blocking asset concern:** `feed_news_2.jpg` is a valid but unusually narrow `40×306` JPEG reused by later news cards. The first reference-critical card uses `feed_news_1.jpg`; the later cards' aspect-fill appearance still needs simulator inspection.

Until items 1–4 are recorded in `docs/superpowers/checkpoints/native-demo-final-verification.md`, status remains **NOT COMPLETE — PENDING REQUIRED MACOS VERIFICATION**.

## Final whole-feature fix wave — 2026-08-12

All five post-review findings are implemented in one bounded wave: laid-out actual safe-area/reference-manifest transforms with exact boundary/resize tests; exact Services placeholder `Що шукаєте?`; fresh QR payload per new presentation with retry reuse; deterministic local CoreGraphics/UIKit Feed artwork with a fixed palette; and >=44-point foreign-stack/Services search interaction and accessibility areas without enlarging their reference visuals.

The strict masked `<=1%`/`3/255` gate remains limited to exactly Feed, document face, Services, and document management. No baseline was fabricated for Services search, Menu, or secret borders. Those three states now have hosted functional coverage and deterministic always-kept `services-search-manual.png`, `menu-manual.png`, and `secret-borders-manual.png` attachments, with manual macOS inspection still required.

Focused affected and full XCTest commands both exited `1` before compilation/discovery at an explicit missing-`xcodebuild` check. Fresh Windows gates passed: 255/255 Swift lexical checks, 713 PBX objects with zero duplicate/unresolved IDs and complete changed-file membership, deterministic four-reference regeneration with 0/8 hash changes, zero prohibited NativeDemo dynamic-color assignments, zero Feed banned artwork tokens, zero network/web/auth/Android-parity primitives, and 27/27 final-fix source-contract checks. Full evidence is in `final-fix-wave-report.md`. No commit/worktree exists because the workspace has no Git root. Status remains pending required macOS/Xcode, Simulator, four pixel fractions, and manual-only attachment review.

### Foreign-stack ancestor hit-test correction

The 44-point stack frame is now wholly contained in an upward-expanded holder group rather than crossing 12 points above its parent's bounds. The owner and badge are inset by the same overflow, so the badge remains exactly `32x32` at `(276,363)` while the target remains `44x44` at `(264,351)` on the 390-point canvas. A hosted-window test routes a point in the formerly clipped upper strip through `faceView.hitTest` and requires `stackButton`, parent containment, and >=44-point button/accessibility dimensions at 390 and 320 widths. Focused Documents XCTest again exited 1 before discovery because `xcodebuild` is unavailable; scoped delimiter/PBX/static checks passed. No commit or PBX edit.
