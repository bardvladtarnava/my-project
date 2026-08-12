# Task 8: Enforce masked pixel comparison and full functional acceptance

## Global constraints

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

## Files

- Create: `DiiaOpenSourceTests/Support/NativeDemoPixelDiff.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoSnapshotTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoHostedAcceptanceTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`
- Modify: `docs/superpowers/checkpoints/native-demo-final-verification.md`

## Interfaces

- Consumes: test-bundle baseline PNGs/masks and hosted demo controllers.
- Produces: `NativeDemoPixelDiff.compare(actual:reference:mask:) -> NativeDemoPixelDiffResult`.

## Step 1: Write failing pixel-diff unit tests

Cover identical images, one changed unmasked pixel, changed masked pixels, dimension mismatch, and threshold calculation:

```swift
let result = NativeDemoPixelDiff.compare(actual: actual, reference: reference, mask: mask)
XCTAssertLessThanOrEqual(result.changedFraction, 0.01)
XCTAssertEqual(result.comparedPixelCount, expectedUnmaskedPixels)
```

## Step 2: Implement deterministic RGBA comparison

Normalize both images to sRGB RGBA8, compare unmasked pixels using a small per-channel tolerance for rasterization, calculate the changed fraction, and produce a heatmap attachment on failure. Fail explicitly for missing resources or dimension mismatch.

## Step 3: Replace attachment-only snapshots with assertions

Render the real default tab root at 390×844, select each required tab/state through production routing, crop to the application-content rectangle, load its baseline/mask, and assert `changedFraction <= 0.01`. Keep actual/reference/diff attachments on failure.

## Step 4: Complete hosted functional regression

Use a real `UIWindow` and production target/action routes for Feed, document flip/QR retry, secret alerts/picker, management actions, reorder refresh, Services search/focus, Menu update/logout, and exact legacy opt-out. Avoid DTO-only or property-only assertions when a production UI action exists.

## Step 5: Run focused and full XCTest on macOS

Run:

```bash
xcodebuild -resolvePackageDependencies -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test
```

Expected: exit 0, zero failed tests, and all masked pixel fractions at or below 1%.

## Step 6: Record exact visual evidence

Write simulator model/runtime, commands, exit codes, per-screen diff percentage, and attachment names to the final checkpoint. If Xcode is unavailable, record that limitation and do not mark visual acceptance complete.
