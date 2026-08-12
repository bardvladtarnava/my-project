# Native demo final verification

## Status

NOT COMPLETE — PENDING REQUIRED MACOS VERIFICATION. The final Windows-safe static audit passes after correcting one test-source delimiter blocker and three demo dynamic-color violations. macOS-only dependency resolution, compilation, XCTest, simulator smoke, rendered pixel fractions, and manual screenshot review remain unexecuted and are not claimed.

## TDD/test evidence

`NativeDemoModuleFactoryTests.testDemoRootAndFactoryTabsContainNoWebParityRuntime` constructs the real `MainTabBarModule` root and all four `NativeDemoModuleFactory` tabs, force-loads their hierarchies, checks every controller class name for `AndroidParity`, checks every view recursively for a real `WKWebView` when WebKit is available, and requires the former bundle index to be absent.

The pre-removal focused command was attempted after adding the assertion:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests/testDemoRootAndFactoryTabsContainNoWebParityRuntime test
```

It exited `1` before discovery: `xcodebuild` is not recognized on this Windows host. Therefore the expected RED assertion against `AndroidParityWeb/index.html` could not be observed.

## Post-removal commands

All three commands exited `1` before build or test discovery for the same reason (`xcodebuild` is unavailable):

```powershell
xcodebuild -resolvePackageDependencies -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests/testDemoRootAndFactoryTabsContainNoWebParityRuntime test
```

No macOS build, simulator, device version, screenshots, or smoke QA is claimed.

## Windows static validation

The final static validation exited `0` with:

- 669 PBX object definitions; 0 duplicate and 0 unresolved IDs.
- 222 referenced Swift files and 1 asset catalog; 0 missing.
- 22 plist/storyboard/xib XML files and 55 asset `Contents.json` files; 0 parse failures.
- 0 remaining Task 10 deleted paths or PBX `AndroidParity` references.
- 0 `AndroidParity` or `WKWebView` references and 0 network/auth API references in `DiiaOpenSource/Modules/NativeDemo` production sources.
- All three `NativeDemoFeed` image assets present; four factory methods, legacy `-UseLegacyIOSFlow` handling, main-tab demo configuration, and the factory-test source membership confirmed.

The repo-wide iOS audit found WebKit only in the conditional hierarchy test. There was no explicit WebKit framework PBX linkage to remove, and the conditional test import is retained so it can perform the required concrete `WKWebView` check on an Apple SDK.

## Residual macOS verification

On macOS with Xcode, run the three commands above and perform the specified simulator smoke flow: default auth/PIN bypass; four tabs; five documents; two fresh QR tokens; shared text and photo reset; offset/order persistence; service search boundaries; menu stubs; and safe logout.

## Fix round 1

The README now reports the app target's actual iOS 15.0 deployment target. The final hierarchy XCTest now strictly unwraps the `MainTabRoutingProtocol` demo root, routes each of the four actions, requires one attached child, verifies the expected Feed/Documents/Services/Menu controller type and visible attachment after each action, then recursively checks the selected and root hierarchies.

The focused XCTest, package-resolution command, and full XCTest command were re-attempted after this change. Each exited `1` before discovery because `xcodebuild` is not recognized on this Windows host. Static validation exited `0`: 669 PBX definitions, 0 duplicate/unresolved IDs, 222 Swift references and 1 asset catalog present, 22 XML and 55 asset JSON parses clean, deleted paths absent, NativeDemo bans absent, and strict routing/selection/README iOS 15.0 checks present.

## Final fix wave — 2026-08-09

All seven Important findings from `.superpowers/sdd/2026-08-09-native-ios-android-demo-plan/final-fix-wave-brief.md` are addressed:

- Three Android fixture portraits are bundled as exact JPEG bytes under `Resources/NativeDemoDocuments`, PBX-membered, loaded from the app bundle, and used as reset fallbacks.
- The foreign stack badge and document menu are real controls, excluded from card flipping; stack dispatch is an immediate no-op and the menu presents a native empty-action sheet.
- Documents reloads shared normalized ordering on appearance while preserving/clamping the current page.
- Driver-license heading, table, ticker, and bottom-button content use all four exact Android group keys with persistent transforms and mode-only borders.
- Repository-owned settings use the exact Android copy/order, and only the demo menu header uses version `4.25.4.3`.
- QR rendering exposes visible retry feedback through an injected renderer; confirmed App Store opening uses completion-handler injection and native failure feedback.
- Hosted-window interaction tests and deterministic 390×844 attachment/render assertions cover launch, secret alerts/picker, controls, reorder, search, update/logout, Documents, Services/search, Feed, Menu, and secret borders.

The new focused suite was attempted with eight `-only-testing` class selectors. Package resolution and the full suite were also re-attempted. Every command exited `1` before compilation/discovery with Windows `CommandNotFoundException` for `xcodebuild`; no XCTest or snapshot execution is claimed.

Fresh final static results:

- 675 PBX top-level objects, 0 duplicate IDs, 0 unresolved IDs.
- 262 group-backed source/resource references checked, 0 missing.
- Hosted and snapshot tests have complete PBX file/group/build/Sources membership; the photo folder has complete group/build/Resources membership.
- All three JPEGs decode, have valid `FFD8...FFD9` signatures, and are byte-for-byte equal to the Android embedded constants (`210x280`, `210x286`, `210x288`).
- 24 iOS XML files and 58 iOS JSON files parse with 0 failures.
- 42 native-demo/test Swift files have balanced delimiters and 0 merge markers; no Swift compiler is available locally.
- 0 production NativeDemo hits for AndroidParity, WebKit/WKWebView, URLSession/Alamofire/Moya, or auth/PIN API paths; 0 iOS HTML/JS/CSS parity resources.
- Exact settings order/version, four driver keys, three photo names, default demo routing, exact legacy flag, and target-level iOS 15.0 settings are statically present.

The detailed changed-file, per-finding, test-source, command/output, hash, and residual report is `.superpowers/sdd/2026-08-09-native-ios-android-demo-plan/final-fix-wave-report.md`.

## Task 1 interaction/test blockers — 2026-08-12

`NativeDemoQRServiceTests` now configures a real `NativeDemoDocumentCell` and asserts that its live QR retry `UIButton` is rejected by `cardFlipShouldReceiveTouch(in:)`. `NativeDemoSecretModeTests` now recursively finds the editable text view, covering grouped content rather than relying on a direct child.

The focused command was attempted both after adding the RED assertions and after the production change:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoQRServiceTests -only-testing:DiiaOpenSourceTests/NativeDemoSecretModeTests test
```

Each attempt exited `1` before compilation or test discovery because this Windows host reports `xcodebuild` as an unrecognized command (`CommandNotFoundException`). No XCTest, simulator, snapshot, or macOS build success is claimed.

Windows static checks:

```powershell
rg -n "XCTAssertFalse\(cell\.cardFlipShouldReceiveTouch\(in: codeView\.retryButton\)\)|let editable = try XCTUnwrap\(cell\.faceView\.subviews\.recursiveFirst\(of: NativeDemoEditableTextView\.self\)\)" DiiaOpenSourceTests\NativeDemoQRServiceTests.swift DiiaOpenSourceTests\NativeDemoSecretModeTests.swift
rg -n -U "func cardFlipShouldReceiveTouch\(in touchedView: UIView\) -> Bool[\s\S]*hasAncestor\(of: UIControl\.self, stoppingAt: contentView\)" DiiaOpenSource\Modules\NativeDemo\Documents\NativeDemoDocumentCell.swift
rg -n "let text = try XCTUnwrap\(cell\.faceView\.subviews\.first \{ \$0 is NativeDemoEditableTextView \}\)" DiiaOpenSourceTests\NativeDemoSecretModeTests.swift
rg -n -U "func hasAncestor<View: UIView>\(of type: View\.Type, stoppingAt stopView: UIView\) -> Bool[\s\S]*var current: UIView\? = self" DiiaOpenSource\Modules\NativeDemo\Documents\NativeDemoDocumentFaceView.swift
```

The first, second, and fourth checks exited `0`: both new assertions are present; the card decision contains the `contentView`-bounded `UIControl` walk; and the existing helper starts its walk at `self`, so a direct `UIButton` is included. The third check exited `1` with no output, which is the expected evidence that the old direct-only lookup is gone.

## Task 8 masked pixel and hosted acceptance gate — 2026-08-12

`NativeDemoPixelDiff` now normalizes all inputs into deterministic sRGB, premultiplied RGBA8 bytes. A pixel participates only when its mask has alpha and integer sRGB luminance at least 128 (the bundled contract is white = compare, black = exclude). Any RGBA channel difference greater than 3/255 marks the pixel changed. The result reports exact changed/compared counts and fraction, explicit normalization/dimension/empty-mask errors, and a same-size red-on-gray heatmap.

The snapshot gate now renders the production `MainTabBarModule()` native demo root at 390×844 and selects states through `NativeDemoTabBarController.processAction`. The four approved reference mappings are:

- default Feed → `feed.png` / `feed-mask.png`;
- routed Documents initial face → `document-face.png` / `document-face-mask.png`;
- routed Services → `services.png` / `services-mask.png`;
- routed Documents management page → `document-management.png` / `document-management-mask.png`.

Every mapping requires `changedFraction <= 0.01` and a nonzero compared-pixel count. Missing/undecodable resources and dimension mismatches fail explicitly. Actual, reference, and `*-diff.png` attachments are retained only on comparison failure. No Menu or Services-search baseline was invented; those remain behavior/layout acceptance surfaces.

Hosted 390×844 production flows now cover AppRouter's native Feed root and a live Feed control; document accessibility flip plus live QR retry; secret text alert and PHPicker cancel/success/error paths; management Add/Reorder buttons, VoiceOver reorder action, close target/action, persistence, and existing-carousel refresh; routed Services search, focus, editing event, result, and back control; and routed dedicated Menu update/logout controls with confirmation, exact URL failure feedback, and state-safe logout. Factory coverage proves only the exact `-UseLegacyIOSFlow` token builds `MainTabBarViewController`; near matches stay on `NativeDemoTabBarController`.

Apple command evidence (all exit `1` before dependency resolution, compilation, discovery, or rendering because PowerShell reports `xcodebuild` as not recognized):

```powershell
xcodebuild -resolvePackageDependencies -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoSnapshotTests -only-testing:DiiaOpenSourceTests/NativeDemoHostedAcceptanceTests -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests test
```

The focused RED snapshot command also exited `1` for the same host limitation. The source preflight before comparator creation exited `1` as expected because `DiiaOpenSourceTests/Support/NativeDemoPixelDiff.swift` did not exist. This is not XCTest or simulator RED evidence.

Windows validation evidence:

- baseline generator exit `0`: regenerated the four approved baseline/mask pairs;
- PNG/hash/manifest audit exit `0`: all eight PNGs have the PNG signature, are 390×844, source hashes match, and the manifest has exactly four references;
- mask inventory: Feed 288,388 compared / 40,772 excluded; document face 254,850 / 74,310; Services 292,890 / 36,270; management 292,890 / 36,270;
- PBX/resource audit exit `0`: 713 definitions, zero duplicates/unresolved IDs, balanced delimiters, comparator Support membership exact at build/file/group occurrences 2/3/2, all 13 required scoped files present, and application/test Debug/Release target settings at iOS 15.0;
- independent platform-neutral RGBA arithmetic audit exit `0`: one changed pixel of four, masked change zero of three, tolerance boundary 3 accepted/4 changed, and 1/100 equals exactly 0.01;
- scoped source audit exit `0`: all 12 comparator/snapshot/hosted/legacy contracts present; exactly the four approved snapshot IDs; five hosted root-route actions and nine live control actions.

Simulator model/runtime, actual snapshot attachments, XCTest results, and per-screen changed percentages are unavailable. Visual acceptance therefore remains pending: run the three Apple commands above on macOS with an installed `iPhone 16 Pro` simulator, then record its runtime and the four measured fractions (each must be at most 1%).

### Task 8 fix round 1 correction — 2026-08-12

The prior Task 8 statement that snapshots compare the full 390x844 root is superseded. The gate now renders only the production-routed selected application controller and normalizes it to 390x728, excluding the native tab/system chrome. Manifest schema 2 records reference content crops after the 59-point Android status region and before the reference bottom chrome: `(0,59,390,732)` for Feed/Services/management and `(0,59,390,777)` for document face. Generated reference and mask resources are 390x728; masks remain binary.

Comparator tests now cover tolerance 3/4, mask alpha/luminance 127/128, all-excluded failure, orientation, exact heatmap pixels, and crop boundaries. Resource/comparison failures retain the actual image and every decoded/produced diagnostic. Hosted acceptance now uses live accessible alert actions for text reset, update confirmation, and destructive logout, plus the live editable-photo activation and real picker cancellation callback; nonempty picker success remains a separate handler contract.

Generator and final resource/static/PBX audits exited `0`. Dependency resolution, full test, and focused test commands were reattempted and each exited `1` because `xcodebuild` is unavailable on Windows. No XCTest execution or pixel percentages are claimed; visual acceptance remains pending on macOS.

## Task 9 final Windows-safe audit and handoff — 2026-08-12

### Verification contract

The default path is the offline, native UIKit demo with authentication and PIN bypass. It keeps four tabs in the exact Feed → Documents → Services → Menu order and forces the demo hierarchy to light appearance. Only the exact `-UseLegacyIOSFlow` argument selects the original storyboard-backed iOS flow and styling; tested near matches stay in the demo.

The visual authority remains `photo/what should be/`. Manifest schema 2 keeps the 390×844 reference canvas and normalizes the production-selected application controller to 390×728. The real iOS status bar, home indicator, and native tab bar are outside the selected-content comparator; Android status/navigation chrome is cropped from the reference and is never painted by the app. White mask pixels participate, black pixels exclude privacy marks, and each of the four approved comparisons must have a changed fraction no greater than `0.01`.

### Final-audit fixes

The first lexical-stack audit deterministically failed at `DiiaOpenSourceTests/NativeDemoMenuTests.swift:214`: an `XCTAssertEqual` array assertion closed the outer call before its array. The only semantic-neutral correction changed `)))])` to `))])`. A focused stack audit over eight Task 7 files then exited `0`, and the full stack-aware audit over all 255 Swift files exited `0`.

The demo dynamic-color gate initially found three prohibited tokens. The tab root and unused placeholder now use fixed `NativeDemoVisualStyle.topBlue` instead of `.systemBackground`; the Feed news date now uses fixed `UIColor.black.withAlphaComponent(0.6)` instead of `.secondaryLabel`. The post-fix NativeDemo semantic-color scan exited `0` with zero hits. The focused Menu XCTest and the focused TabBar/FeedVisual/VisualStyle XCTest commands were attempted, but both exited `1` before compilation or discovery because `xcodebuild` is not installed on this Windows host.

### Windows-safe evidence

- PBX audit: 713 top-level object definitions, zero duplicate IDs, zero unresolved IDs, 281 file references, 279 filesystem-backed paths resolved, zero missing paths, and two product/SDK paths intentionally skipped. All 222 app Swift files and all 17 test Swift files exactly match their Sources phases with no duplicate basenames or membership differences. The three native app resource folders, asset catalog, and schema-2 reference folder are in the intended Resources phases. App and test Debug/Release target deployment values are all iOS 15.0.
- Reference generation: `Tools/build-native-demo-reference-baselines.ps1` exited `0`; all eight generated hashes exactly matched the immediately preceding set. The four source dimensions and pinned SHA-256 values match the manifest, all source/content crops are in bounds, and all eight baseline/mask files have valid PNG signatures and decode at 390×728.
- Mask inventory: Feed compares 279,418 pixels and excludes 4,502; document face compares 248,244 and excludes 35,676; Services and document management each compare all 283,920 pixels. The latter masks are valid all-white masks because those content crops contain no approved privacy exclusion; all mask pixels are binary.
- Service resources: `Tools/verify_native_demo_services.ps1` exited `0`; the repository, renderer, and resources contain the same 27 IDs, all 27 explicit mappings resolve to 27 one-page 24×24 PDFs, and all 27 PDF hashes are unique. Geometry, search boundaries, offline scan, PBX membership, and iOS 15 checks passed.
- File corpus: all 255 Swift files are strict UTF-8, nonempty, and stack-delimiter balanced; all 119 PNG and 10 JPEG files have valid signatures, decode, and report positive dimensions; all 29 PDFs have valid headers, EOF markers, and positive MediaBoxes; all 18 SVGs parse and declare dimensions. All 55 asset-catalog `Contents.json` files resolve exactly 115 declared media files. Eight plist, eight storyboard, thirteen xib, one xcscheme, one workspace XML, and all 18 SVG files parse as XML; 59 `.json` files plus `Package.resolved` parse as JSON. No merge markers remain.
- Runtime-policy scan: zero iOS HTML/CSS/JavaScript parity files; zero production/PBX `AndroidParity` or `WKWebView` references; and zero `URLSession`, WebKit, known network-client, API-client, or authentication-service primitives in `Modules/NativeDemo`. The three remaining URL literals are data or explicit user action: a displayed QR payload, policy metadata handled locally, and the confirmation-gated App Store route. Feed and Services app-data actions stay inert and repository-backed.
- Launch/appearance scan: one exact production legacy token, four exact tab cases/modules/routes, all eight paired tab assets, the default `needPincode: false` root branch, three legacy near-match tests, the fixed `.light` token, thirteen explicit force-light assignments, and zero prohibited dynamic color assignments in NativeDemo production visual sources.
- Test inventory: 121 `test…` methods across 16 XCTestCase classes. Static contracts cover default/legacy launch, all four tabs, Feed ordering and inert actions, five documents and management, QR flip/retry, secret text/photo/offset paths, reorder and persistence, 27 Services/search thresholds, Menu routes/update/logout, accessibility, selected-controller cropping, comparator errors/boundaries/heatmap, and the four approved masked snapshot states. This is coverage/source evidence, not an executed XCTest result.

### Required Apple commands — attempted, not executed

Each command below exited `1` immediately with PowerShell `CommandNotFoundException` (`xcodebuild` is not recognized). There was no package resolution, Swift compilation, test discovery, XCTest execution, simulator launch, render, or pixel measurement.

```powershell
xcodebuild -resolvePackageDependencies -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoSnapshotTests -only-testing:DiiaOpenSourceTests/NativeDemoHostedAcceptanceTests -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests test
```

Tool discovery also reports `xcodebuild=MISSING`, `swift=MISSING`, `swiftc=MISSING`, and `swiftlint=MISSING`. No macOS smoke or manual screenshot claim is made.

### Pending macOS evidence and residual concerns

On macOS, record the installed iPhone 16 Pro simulator runtime and run the three commands above. Smoke the default auth/PIN bypass; all four tabs; initial Feed; all five document faces and QR sides; management Add/Reorder; secret text/photo/offset behavior; two-/three-character service search boundaries; Menu routes; confirmation-gated update; safe logout; relaunch persistence; forced-light behavior under system dark mode; and exact `-UseLegacyIOSFlow` restoration.

Record the four approved selected-content fractions for Feed, document face, Services, and document management; each must be at most 1%. Inspect any `actual`/`reference`/`diff` failure attachments and confirm privacy masks and the system-chrome boundary. Search, Menu, and secret-border behavior/layout have hosted and focused test coverage but no approved manifest baselines, so their requested visual review remains a manual macOS evidence gate rather than a 1% automated comparison.

One non-blocking static concern remains for simulator review: bundled `feed_news_2.jpg` is a valid but unusually narrow 40×306 JPEG and is reused by later horizontally scrolling news cards. The reference-critical first news item uses `feed_news_1.jpg`; the later asset's final aspect-fill appearance has not been observed on an iOS renderer.

This workspace has no `.git` metadata and `git rev-parse --show-toplevel` fails, so no commit, branch, worktree, or commit SHA exists for this handoff.

## Final whole-feature fix wave — 2026-08-12

All five final-review corrections are present in source and tests. The snapshot actual path now uses the laid-out selected controller's real safe-area top through its bottom/tab boundary; reference/mask paths retain validated manifest crops; both normalize to 390x728. Services search uses `Що шукаєте?`. QR configuration no longer spends a token, each new QR presentation generates one, and retry reuses it. Feed known icons/motifs are fixed-palette local CoreGraphics/UIKit drawings. Foreign-stack and Services search visuals retain their approved sizes inside >=44-point interaction/accessibility targets.

Exactly four supplied baselines remain strict masked <=1% comparisons: Feed, document face, Services, and document management. Tolerance remains 3/255. Services search, Menu, and secret borders are not comparator states; hosted flows retain deterministic `services-search-manual.png`, `menu-manual.png`, and `secret-borders-manual.png` attachments for required manual macOS inspection.

Fresh Windows evidence passed: 255/255 Swift lexical checks, 713 PBX objects with no duplicate/unresolved IDs and complete changed-file membership, deterministic four-baseline regeneration with 0/8 changed hashes, and zero prohibited NativeDemo dynamic colors, banned Feed artwork tokens, or network/web/auth/Android-parity primitives. Focused affected and full XCTest commands both exited 1 at explicit missing-`xcodebuild` checks before compilation/discovery. Therefore this checkpoint still requires macOS/Xcode compilation, XCTest, Simulator smoke, four measured fractions, and inspection of the three manual-only attachments; none is claimed here.
