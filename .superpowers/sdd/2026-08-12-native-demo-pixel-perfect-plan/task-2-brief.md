# Task 2: Add the demo visual foundation and reference tooling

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

- Create: `DiiaOpenSource/Modules/NativeDemo/Visual/NativeDemoVisualStyle.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Visual/NativeDemoGradientView.swift`
- Create: `DiiaOpenSourceTests/NativeDemoVisualStyleTests.swift`
- Create: `Tools/build-native-demo-reference-baselines.ps1`
- Create: `DiiaOpenSourceTests/ReferenceImages/NativeDemoPixelPerfect/manifest.json`
- Create: generated PNG baselines and masks under `DiiaOpenSourceTests/ReferenceImages/NativeDemoPixelPerfect/`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

## Interfaces

- Produces: `NativeDemoVisualStyle`, `NativeDemoGradientView`, `NativeDemoReferenceManifest` resources.
- Consumes: source screenshots under `photo/what should be`.

## Step 1: Write failing visual-token tests

Create tests for reference scaling, explicit light colors, gradient stops, radii, and target canvas:

```swift
XCTAssertEqual(NativeDemoVisualStyle.referenceCanvas, CGSize(width: 390, height: 844))
XCTAssertEqual(NativeDemoVisualStyle.scale(24, for: 390), 24, accuracy: 0.001)
XCTAssertEqual(NativeDemoVisualStyle.cardCornerRadius, 20)
XCTAssertEqual(NativeDemoVisualStyle.tabBarHeight, 82)
XCTAssertEqual(NativeDemoVisualStyle.interfaceStyle, .light)
```

## Step 2: Add deterministic token and gradient types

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

## Step 3: Implement the reusable gradient view

Use a `CAGradientLayer` subclass with explicit color locations and update its frame in `layoutSubviews`. Configure the approved pastel blue/mint/yellow/lilac diagonal composition and expose a stable accessibility identifier.

## Step 4: Generate normalized baseline images and masks

The PowerShell script must:

1. validate the four source dimensions;
2. crop Android status/navigation chrome with per-file rectangles stored in the manifest;
3. resize into the 390×844 application coordinate system;
4. create masks for red privacy redactions and excluded system-chrome pixels using HSV thresholds plus explicit rectangles;
5. write deterministic PNGs and JSON containing source SHA-256, crop, output size, and mask path;
6. fail if a source hash or dimension changes unexpectedly.

## Step 5: Wire sources and test resources into PBX

Add the two Swift sources to the app Sources phase, the visual test to the test Sources phase, and the reference folder to the test Resources phase. Validate zero duplicate/unresolved PBX IDs and exact target memberships.

## Step 6: Run focused validation

Run `NativeDemoVisualStyleTests` on macOS. On Windows, run the baseline script, PNG signature/dimension checks, JSON parsing, and PBX integrity audit.
