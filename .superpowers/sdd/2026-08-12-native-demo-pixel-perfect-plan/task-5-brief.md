# Task 5: Rebuild Documents and management geometry without losing editing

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

## Interfaces

- Consumes: all existing document/state/secret/QR callbacks.
- Produces: `NativeDemoDocumentVisualLayout` frames and constraints scaled from a 390-point reference width.

## Step 1: Write failing reference-layout tests

Assert explicit card/page geometry and visible subview relationships at 390×844. Include management-page two-card geometry, carousel peeking, ticker position, portrait/name/menu placement, and QR reverse-face dimensions.

## Step 2: Define layout constants in one unit

Create named metrics for a 390-point canvas: 326-point card width, 464-point card height, 20-point radius, 32-point horizontal carousel margin, 14-point inter-card peek gap, 139×185 portrait, 32-point ticker height, 44-point menu hit target, and management cards sized 326×206 and 326×228 with a 10-point gap. Scale through `NativeDemoVisualStyle.scale`. Every document template consumes these metrics; no screen-specific magic numbers remain scattered across views.

## Step 3: Apply the pastel background and card surface

Replace system dynamic backgrounds with `NativeDemoGradientView` and explicit translucent card colors. Keep child hit testing and accessibility intact.

## Step 4: Recompose the document face

Move existing editable views into the reference layout without replacing them with plain labels. Preserve:

- shared owner/birth keys;
- original-text label/value keys;
- three photo slots;
- four driver group containers;
- stack/menu controls;
- ticker and holder content;
- secret borders and offset transforms.

Update the default ID-card birth value from `23.06.2008` to the approved visible reference value `23.06.2009`, update its exact repository test, and preserve the existing shared birth override key and persistence APIs.

## Step 5: Recompose QR and management pages

Keep the QR retry button outside the flip recognizer. Build two vertically stacked management cards with real Add and Reorder callbacks and the reference icons/text. The order screen adopts the demo background/card language while preserving grip-only drag, VoiceOver actions, and deferred persistence.

## Step 6: Run complete document regression tests

Run Documents, QR, secret mode, order, hosted acceptance, and snapshot tests. Explicitly exercise flip, retry, menu, stack no-op, text reset, photo reset, picker cancellation/error, offsets while off, driver groups, and reorder return refresh.
