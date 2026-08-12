# Task 1: Repair the two known interaction/test blockers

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

- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentCell.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoQRServiceTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoSecretModeTests.swift`
- Modify: `docs/superpowers/checkpoints/native-demo-final-verification.md`

## Interfaces

- Consumes: `NativeDemoDocumentCell.cardFlipShouldReceiveTouch(in:)` and the QR retry `UIButton`.
- Produces: flip gesture exclusion for any `UIControl` inside the card and recursive secret-view test lookup.

## Step 1: Strengthen failing interaction tests

Add assertions that pass the real QR retry button to the production flip-decision method and recursively locate grouped editable text:

```swift
XCTAssertFalse(cell.cardFlipShouldReceiveTouch(in: codeView.retryButton))
let editable = try XCTUnwrap(face.subviews.recursiveFirst(of: NativeDemoEditableTextView.self))
```

Expose `retryButton` internally to `@testable` tests if it is currently private; do not add a test-only duplicate button.

## Step 2: Attempt the focused RED test

Run:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoQRServiceTests -only-testing:DiiaOpenSourceTests/NativeDemoSecretModeTests test
```

Expected on macOS before the fix: QR gesture assertion and grouped-view lookup fail. On Windows, record the real `xcodebuild` command-not-found result.

## Step 3: Reject controls throughout the card hierarchy

Implement the production decision as an ancestor walk bounded by `contentView`:

```swift
func cardFlipShouldReceiveTouch(in touchedView: UIView) -> Bool {
    if touchedView.hasAncestor(of: UIControl.self, stoppingAt: contentView) { return false }
    return !faceView.consumesCardInteraction(from: touchedView)
}
```

The helper must treat the touched view itself as an ancestor candidate, so a direct `UIButton` touch is rejected.

## Step 4: Run focused tests and static checks

Re-run the command from Step 2. Also use `rg` to confirm the old direct-only secret lookup is gone and the card decision contains the bounded `UIControl` walk.

## Step 5: Record checkpoint

Append the exact commands, exit codes, and static evidence to `native-demo-final-verification.md`. Do not claim XCTest passed without macOS output.
