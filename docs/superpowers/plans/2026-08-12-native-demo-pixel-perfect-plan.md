# Native Demo Pixel-Perfect Visual Parity Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the native UIKit demo visually match `photo/what should be` within a 1% masked application-content pixel difference while preserving every existing demo and legacy-flow behavior.

**Architecture:** Keep repositories, state stores, presenters, and native behavior intact, but introduce a demo-only visual system and purpose-built demo controllers. A dedicated native demo tab controller isolates pixel-perfect styling from the legacy iOS flow. Deterministic reference-image tooling and hosted UIKit tests guard both appearance and behavior.

**Tech Stack:** Swift 5, UIKit, XCTest, Core Graphics/Core Image, PhotosUI, Xcode project resources, PowerShell static/reference tooling.

## Global Constraints

- Visual authority is `photo/what should be`; `photo/now` is the incorrect current result.
- Preserve the real iOS status bar and home indicator; do not draw Android system chrome.
- Privacy-redaction marks in reference images are not UI and must be masked from comparison.
- Native UIKit only; do not reintroduce AndroidParity HTML/CSS/JS or `WKWebView` runtime.
- Default launch remains the offline native demo with auth and PIN bypass.
- Exact `-UseLegacyIOSFlow` continues to restore the original iOS flow and styling.
- The demo remains light regardless of system dark mode; legacy appearance is unchanged.
- Preserve QR/flip/retry, secret text/photo/offset behavior, reorder, search, Menu actions, safe logout, and accessibility.
- Demo app-data paths remain network-free and authentication-free.
- Application and test deployment targets remain iOS 15.0.
- Primary visual canvas is 390×844 points; masked application-content diff must be at most 1%.
- Windows evidence must not be described as Xcode, XCTest, simulator, or snapshot success.

---

### Task 1: Repair the two known interaction/test blockers

**Files:**
- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentCell.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoQRServiceTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoSecretModeTests.swift`
- Modify: `docs/superpowers/checkpoints/native-demo-final-verification.md`

**Interfaces:**
- Consumes: `NativeDemoDocumentCell.cardFlipShouldReceiveTouch(in:)` and the QR retry `UIButton`.
- Produces: flip gesture exclusion for any `UIControl` inside the card and recursive secret-view test lookup.

- [ ] **Step 1: Strengthen failing interaction tests**

Add assertions that pass the real QR retry button to the production flip-decision method and recursively locate grouped editable text:

```swift
XCTAssertFalse(cell.cardFlipShouldReceiveTouch(in: codeView.retryButton))
let editable = try XCTUnwrap(face.subviews.recursiveFirst(of: NativeDemoEditableTextView.self))
```

Expose `retryButton` internally to `@testable` tests if it is currently private; do not add a test-only duplicate button.

- [ ] **Step 2: Attempt the focused RED test**

Run:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoQRServiceTests -only-testing:DiiaOpenSourceTests/NativeDemoSecretModeTests test
```

Expected on macOS before the fix: QR gesture assertion and grouped-view lookup fail. On Windows, record the real `xcodebuild` command-not-found result.

- [ ] **Step 3: Reject controls throughout the card hierarchy**

Implement the production decision as an ancestor walk bounded by `contentView`:

```swift
func cardFlipShouldReceiveTouch(in touchedView: UIView) -> Bool {
    if touchedView.hasAncestor(of: UIControl.self, stoppingAt: contentView) { return false }
    return !faceView.consumesCardInteraction(from: touchedView)
}
```

The helper must treat the touched view itself as an ancestor candidate, so a direct `UIButton` touch is rejected.

- [ ] **Step 4: Run focused tests and static checks**

Re-run the command from Step 2. Also use `rg` to confirm the old direct-only secret lookup is gone and the card decision contains the bounded `UIControl` walk.

- [ ] **Step 5: Record checkpoint**

Append the exact commands, exit codes, and static evidence to `native-demo-final-verification.md`. Do not claim XCTest passed without macOS output.

---

### Task 2: Add the demo visual foundation and reference tooling

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Visual/NativeDemoVisualStyle.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Visual/NativeDemoGradientView.swift`
- Create: `DiiaOpenSourceTests/NativeDemoVisualStyleTests.swift`
- Create: `Tools/build-native-demo-reference-baselines.ps1`
- Create: `DiiaOpenSourceTests/ReferenceImages/NativeDemoPixelPerfect/manifest.json`
- Create: generated PNG baselines and masks under `DiiaOpenSourceTests/ReferenceImages/NativeDemoPixelPerfect/`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Produces: `NativeDemoVisualStyle`, `NativeDemoGradientView`, `NativeDemoReferenceManifest` resources.
- Consumes: source screenshots under `photo/what should be`.

- [ ] **Step 1: Write failing visual-token tests**

Create tests for reference scaling, explicit light colors, gradient stops, radii, and target canvas:

```swift
XCTAssertEqual(NativeDemoVisualStyle.referenceCanvas, CGSize(width: 390, height: 844))
XCTAssertEqual(NativeDemoVisualStyle.scale(24, for: 390), 24, accuracy: 0.001)
XCTAssertEqual(NativeDemoVisualStyle.cardCornerRadius, 20)
XCTAssertEqual(NativeDemoVisualStyle.tabBarHeight, 82)
XCTAssertEqual(NativeDemoVisualStyle.interfaceStyle, .light)
```

- [ ] **Step 2: Add deterministic token and gradient types**

Define a non-dynamic demo palette and scaling API:

```swift
enum NativeDemoVisualStyle {
    static let referenceCanvas = CGSize(width: 390, height: 844)
    static let interfaceStyle: UIUserInterfaceStyle = .light
    static let cardCornerRadius: CGFloat = 20
    static let tabBarHeight: CGFloat = 82
    static func scale(_ value: CGFloat, for width: CGFloat) -> CGFloat {
        value * width / referenceCanvas.width
    }
}
```

Define these fixed sRGB anchor values measured from the approved references: top blue `#B3D3EA`, mid blue `#BDDBE6`, bottom mint `#D7EDD8`, top lilac `#C1B1E2`, bottom yellow `#F7F5CF`, cyan `#95E0E6`, pale card `#F7F7FF`, and Feed card `#DBE9F4`. Store colors as `UIColor(red:green:blue:alpha:)`, with card opacity as a separate token tested at `0.78`. Do not use `.systemBackground`, `.secondarySystemBackground`, `.label`, or other appearance-varying colors in demo visual components.

- [ ] **Step 3: Implement the reusable gradient view**

Use a `CAGradientLayer` subclass with explicit color locations and update its frame in `layoutSubviews`. Configure the approved pastel blue/mint/yellow/lilac diagonal composition and expose a stable accessibility identifier.

- [ ] **Step 4: Generate normalized baseline images and masks**

The PowerShell script must:

1. validate the four source dimensions;
2. crop Android status/navigation chrome with per-file rectangles stored in the manifest;
3. resize into the 390×844 application coordinate system;
4. create masks for red privacy redactions and excluded system-chrome pixels using HSV thresholds plus explicit rectangles;
5. write deterministic PNGs and JSON containing source SHA-256, crop, output size, and mask path;
6. fail if a source hash or dimension changes unexpectedly.

- [ ] **Step 5: Wire sources and test resources into PBX**

Add the two Swift sources to the app Sources phase, the visual test to the test Sources phase, and the reference folder to the test Resources phase. Validate zero duplicate/unresolved PBX IDs and exact target memberships.

- [ ] **Step 6: Run focused validation**

Run `NativeDemoVisualStyleTests` on macOS. On Windows, run the baseline script, PNG signature/dimension checks, JSON parsing, and PBX integrity audit.

---

### Task 3: Introduce a demo-only pixel-perfect tab root

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/TabBar/NativeDemoTabBarController.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/TabBar/NativeDemoTabBarItemView.swift`
- Create: `DiiaOpenSourceTests/NativeDemoTabBarTests.swift`
- Modify: `DiiaOpenSource/Modules/MainTabBar/MainTabBarModule.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Consumes: `MainTabModuleProviding` and `MainTabAction`.
- Produces: `NativeDemoTabBarController: UIViewController, MainTabRoutingProtocol`.

- [ ] **Step 1: Write failing tab-root tests**

Assert four items in exact order, black bar, fixed demo height, Ukrainian labels, light override, routing, and legacy separation:

Use a `MainTabModuleProviding` test spy whose four methods return distinct marker controllers, then assert production selection without depending on a later task's concrete Feed type:

```swift
XCTAssertEqual(controller.itemTitles, ["Стрічка", "Документи", "Сервіси", "Меню"])
XCTAssertEqual(controller.overrideUserInterfaceStyle, .light)
XCTAssertTrue(controller.selectedController === provider.feedController)
controller.processAction(action: .documents(type: nil))
XCTAssertTrue(controller.selectedController === provider.documentsController)
```

- [ ] **Step 2: Implement the isolated tab controller**

Create all four modules once, keep their state alive, switch them with proper child-controller containment, and position a black bar above the safe-area bottom. `processAction` must map Feed/Documents/Services/Menu exactly and forward document child actions when supported.

- [ ] **Step 3: Implement item appearance**

Use the exact existing paired assets `menuFeedInactive/menuFeedActive`, `menuDocumentsInactive/menuDocumentsActive`, `menuServicesInactive/menuServicesActive`, and `menuSettingsInactive/menuSettingsActive`. Render them at the fixed demo icon size and pair them with the compact Ukrainian labels from Step 1; do not reuse the legacy nib constraints that produced the `photo/now` proportions.

- [ ] **Step 4: Branch only the demo module**

In `MainTabBarModule.viewController()`, return `NativeDemoTabBarController` only when `NativeDemoConfiguration.isEnabled`; keep the original storyboard presenter/controller path byte-for-byte behaviorally unchanged for legacy mode.

- [ ] **Step 5: Run tab and launch tests**

Run `NativeDemoTabBarTests`, `NativeDemoLaunchTests`, and `NativeDemoModuleFactoryTests`. Confirm default routing uses the new native root and `-UseLegacyIOSFlow` still builds the original root.

---

### Task 4: Replace the demo Feed renderer with a reference-shaped native composition

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedModule.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedViewController.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedViews.swift`
- Create: `DiiaOpenSourceTests/NativeDemoFeedVisualTests.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/NativeDemoModuleFactory.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoFeedTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Consumes: `NativeDemoFeed` and local `NativeDemoFeed` image resources.
- Produces: `NativeDemoFeedViewController` with an offline vertically scrolling reference composition.

- [ ] **Step 1: Write failing hierarchy/geometry tests**

At a 390-point width assert the first viewport order is greeting → invincibility → quick actions → drone banner → news heading, with notification content below the reference-critical content:

```swift
XCTAssertLessThan(controller.frame(of: .greeting).minY, controller.frame(of: .invincibility).minY)
XCTAssertLessThan(controller.frame(of: .invincibility).minY, controller.frame(of: .quickActions).minY)
XCTAssertLessThan(controller.frame(of: .droneBanner).minY, controller.frame(of: .newsHeading).minY)
XCTAssertGreaterThan(controller.frame(of: .notifications).minY, controller.frame(of: .newsHeading).minY)
```

- [ ] **Step 2: Implement explicit native Feed views**

Build a `UIScrollView`/vertical stack composition with:

- compact greeting;
- translucent invincibility card;
- three equal quick-action columns with black rounded-square icon tiles;
- aspect-filled drone banner with bottom action strip;
- horizontally scrolling news cards;
- popular services and preserved notifications below.

All callbacks for items with `action == nil` must return without routing or network work.

At a 390-point width use these reference metrics: 24-point horizontal content margins; 30-point greeting; 342×158 invincibility card with 20-point radius; three equal quick-action columns with 53×53 black tiles; 342×204 drone banner with 20-point radius; and 24-point vertical section gaps. Additional sections begin below the `Що нового?` heading and do not displace the reference-critical initial order.

- [ ] **Step 3: Resolve only bundled images and icons**

Load `NativeDemoFeed` JPGs from their existing folder reference. Use intended local quick-action assets; missing assets show one consistent local placeholder and never a remote URL.

- [ ] **Step 4: Switch only the demo factory Feed**

Return `NativeDemoFeedModule(feed: repository.feed).viewController()` from `NativeDemoModuleFactory`. Keep the existing Feed module/provider implementation available to legacy code and avoid changing its network behavior.

- [ ] **Step 5: Run Feed behavior and visual tests**

Run `NativeDemoFeedTests`, `NativeDemoFeedVisualTests`, factory tests, and the Feed snapshot comparison. Require no-op action counts and zero API-factory invocation.

---

### Task 5: Rebuild Documents and management geometry without losing editing

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentVisualLayout.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentsViewController.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentCell.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentFaceView.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentCodeView.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentManagementCell.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/Order/NativeDemoDocumentOrderViewController.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/Order/NativeDemoDocumentOrderCell.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoDocumentsTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoDocumentOrderTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoSecretModeTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Consumes: all existing document/state/secret/QR callbacks.
- Produces: `NativeDemoDocumentVisualLayout` frames and constraints scaled from a 390-point reference width.

- [ ] **Step 1: Write failing reference-layout tests**

Assert explicit card/page geometry and visible subview relationships at 390×844. Include management-page two-card geometry, carousel peeking, ticker position, portrait/name/menu placement, and QR reverse-face dimensions.

- [ ] **Step 2: Define layout constants in one unit**

Create named metrics for a 390-point canvas: 326-point card width, 464-point card height, 20-point radius, 32-point horizontal carousel margin, 14-point inter-card peek gap, 139×185 portrait, 32-point ticker height, 44-point menu hit target, and management cards sized 326×206 and 326×228 with a 10-point gap. Scale through `NativeDemoVisualStyle.scale`. Every document template consumes these metrics; no screen-specific magic numbers remain scattered across views.

- [ ] **Step 3: Apply the pastel background and card surface**

Replace system dynamic backgrounds with `NativeDemoGradientView` and explicit translucent card colors. Keep child hit testing and accessibility intact.

- [ ] **Step 4: Recompose the document face**

Move existing editable views into the reference layout without replacing them with plain labels. Preserve:

- shared owner/birth keys;
- original-text label/value keys;
- three photo slots;
- four driver group containers;
- stack/menu controls;
- ticker and holder content;
- secret borders and offset transforms.

Update the default ID-card birth value from `23.06.2008` to the approved visible reference value `23.06.2009`, update its exact repository test, and preserve the existing shared birth override key and persistence APIs.

- [ ] **Step 5: Recompose QR and management pages**

Keep the QR retry button outside the flip recognizer. Build two vertically stacked management cards with real Add and Reorder callbacks and the reference icons/text. The order screen adopts the demo background/card language while preserving grip-only drag, VoiceOver actions, and deferred persistence.

- [ ] **Step 6: Run complete document regression tests**

Run Documents, QR, secret mode, order, hosted acceptance, and snapshot tests. Explicitly exercise flip, retry, menu, stack no-op, text reset, photo reset, picker cancellation/error, offsets while off, driver groups, and reorder return refresh.

---

### Task 6: Rebuild Services and search with reference icon chips

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServiceIconRenderer.swift`
- Create: `DiiaOpenSource/Resources/NativeDemoServices/` vector/PDF icon resources required by visible reference categories
- Modify: `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServicesViewController.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServiceSearchViewController.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoServicesTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoSnapshotTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Produces: `NativeDemoServiceIconRenderer.image(for categoryID: String) -> UIImage?` and reference-shaped Services/search controllers.
- Consumes: 27 repository categories in existing order.

- [ ] **Step 1: Write failing icon and geometry tests**

Assert the first visible categories use distinct semantic icons matching bell, lightning, card, trident, barcode, target, tools, and dumbbell motifs. Assert the search pill, title, two columns, card height, circular black chip, and text positions at 390 points.

The 390-point geometry is fixed at 24-point side margins, 342×42 search pill with 18-point radius, 8-point column/row gaps, two 167×113 cards, 20-point card radius, 33×33 black circular icon chips, and a 32-point title. Later rows repeat the same grid metrics.

- [ ] **Step 2: Add deterministic local icon resources**

Add one monochrome single-scale vector/PDF resource named `service_<categoryID>.pdf` for each of the 27 repository IDs. Trace the first ten visible glyphs from the approved reference into bell, lightning, card, trident, barcode, target, tools, dumbbell, registry, and housing motifs; use the repository title semantics for the remaining 17. Map all 27 IDs explicitly, tint every glyph white, and return no generic shared fallback for a known ID.

- [ ] **Step 3: Rebuild the Services grid**

Force light appearance, use the pastel gradient, add the `Сервіси` title, change the search control to the white reference pill, and render translucent two-column cards with black circular icon chips.

- [ ] **Step 4: Restyle the separate search controller**

Reuse the visual tokens for header, field, results, empty state, and close/back control. Preserve focus and exact two-character/three-character behavior.

- [ ] **Step 5: Run Services tests and snapshots**

Run search threshold/focus/presentation tests, icon-resource existence tests for all 27 IDs, no-op action tests, and Services/search pixel comparisons.

---

### Task 7: Create a demo-only Menu surface and theme every local route

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoMenuViewController.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoMenuSectionView.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoMenuModule.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoSettingsViewController.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoStubViewController.swift`
- Modify: `DiiaOpenSource/Modules/Menu/Main/MenuViewController.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoMenuTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Consumes: `NativeDemoMenuPresenter` and `NativeDemoMenuView` callbacks.
- Produces: a code-built demo Menu controller; legacy `MenuViewController` returns to legacy-only responsibility.

- [ ] **Step 1: Write failing demo/legacy isolation tests**

Assert demo Menu is `NativeDemoMenuViewController`, uses explicit light/pastel style, renders exact Android rows/version, and dispatches through the real presenter. Assert the legacy factory/module still returns the storyboard `MenuViewController` with its original version behavior.

- [ ] **Step 2: Build the demo Menu composition**

Create a scroll view with compact title/version, translucent grouped sections, exact row separators, footer actions, logout, and policy. Implement `NativeDemoMenuView` and preserve all existing presenter actions/alerts/stubs.

- [ ] **Step 3: Theme settings and local stubs**

Use the same gradient/card tokens, explicit light appearance, accessible close controls, exact Android settings order, local biometric toggle, order route, and safe messages.

- [ ] **Step 4: Remove demo-specific branching from the legacy controller**

After the new demo Menu tests pass, remove only demo rendering/presentation branches from `MenuViewController`; retain the existing legacy presenter, logout, version, and policy behavior unchanged.

- [ ] **Step 5: Run Menu and factory tests**

Cover secret-label refresh, copy success/failure, update confirm/open failure, stub dismissal, settings/order, exact logout no-op, policy behavior, and legacy isolation.

---

### Task 8: Enforce masked pixel comparison and full functional acceptance

**Files:**
- Create: `DiiaOpenSourceTests/Support/NativeDemoPixelDiff.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoSnapshotTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoHostedAcceptanceTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`
- Modify: `docs/superpowers/checkpoints/native-demo-final-verification.md`

**Interfaces:**
- Consumes: test-bundle baseline PNGs/masks and hosted demo controllers.
- Produces: `NativeDemoPixelDiff.compare(actual:reference:mask:) -> NativeDemoPixelDiffResult`.

- [ ] **Step 1: Write failing pixel-diff unit tests**

Cover identical images, one changed unmasked pixel, changed masked pixels, dimension mismatch, and threshold calculation:

```swift
let result = NativeDemoPixelDiff.compare(actual: actual, reference: reference, mask: mask)
XCTAssertLessThanOrEqual(result.changedFraction, 0.01)
XCTAssertEqual(result.comparedPixelCount, expectedUnmaskedPixels)
```

- [ ] **Step 2: Implement deterministic RGBA comparison**

Normalize both images to sRGB RGBA8, compare unmasked pixels using a small per-channel tolerance for rasterization, calculate the changed fraction, and produce a heatmap attachment on failure. Fail explicitly for missing resources or dimension mismatch.

- [ ] **Step 3: Replace attachment-only snapshots with assertions**

Render the real default tab root at 390×844, select each required tab/state through production routing, crop to the application-content rectangle, load its baseline/mask, and assert `changedFraction <= 0.01`. Keep actual/reference/diff attachments on failure.

- [ ] **Step 4: Complete hosted functional regression**

Use a real `UIWindow` and production target/action routes for Feed, document flip/QR retry, secret alerts/picker, management actions, reorder refresh, Services search/focus, Menu update/logout, and exact legacy opt-out. Avoid DTO-only or property-only assertions when a production UI action exists.

- [ ] **Step 5: Run focused and full XCTest on macOS**

Run:

```bash
xcodebuild -resolvePackageDependencies -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test
```

Expected: exit 0, zero failed tests, and all masked pixel fractions at or below 1%.

- [ ] **Step 6: Record exact visual evidence**

Write simulator model/runtime, commands, exit codes, per-screen diff percentage, and attachment names to the final checkpoint. If Xcode is unavailable, record that limitation and do not mark visual acceptance complete.

---

### Task 9: Final static audit, smoke QA, and handoff

**Files:**
- Modify: `README.md`
- Modify: `docs/superpowers/checkpoints/native-demo-final-verification.md`

**Interfaces:**
- Consumes: every implementation and test from Tasks 1–8.
- Produces: verified native demo handoff with documented residual risks.

- [ ] **Step 1: Run Windows-safe static validation**

Validate:

- PBX duplicate/unresolved IDs and app/test/resource membership;
- existence and signatures of every referenced Swift/image/vector/baseline/mask;
- plist/storyboard/xib/xcscheme XML and all JSON;
- app/test target iOS 15.0;
- no merge markers;
- no AndroidParity web files/references;
- no `WKWebView`, `URLSession`, API, or auth references in NativeDemo production sources;
- exact legacy flag and four-tab order;
- explicit demo light appearance and absence of system dynamic background colors in demo visual files.

- [ ] **Step 2: Run simulator smoke QA on macOS**

Verify default bypass, all four tabs, initial Feed composition, all five document faces and QR sides, management Add/Reorder, secret text/photo/offset behavior, service search boundaries, Menu routes, safe logout, relaunch persistence, dark-mode resistance, and `-UseLegacyIOSFlow`.

- [ ] **Step 3: Compare screenshots manually**

Inspect actual/reference/diff attachments for Feed, document face, management, Services, search, Menu, and secret borders. Confirm privacy redactions and system chrome are excluded rather than painted into the app.

- [ ] **Step 4: Update documentation**

Document the native pixel-perfect demo, reference screenshot location, snapshot command, 1% threshold, real iOS system-chrome boundary, and legacy argument in `README.md` and the final checkpoint.

- [ ] **Step 5: Final review gate**

Request a whole-feature code review covering plan alignment, visual evidence, functional preservation, legacy isolation, offline guarantees, PBX/resources, and test quality. Do not declare completion while any Critical/Important issue or unexecuted required macOS gate remains.
