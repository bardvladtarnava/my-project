# Task 6: Rebuild Services and search with reference icon chips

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

- Create: `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServiceIconRenderer.swift`
- Create: `DiiaOpenSource/Resources/NativeDemoServices/` vector/PDF icon resources required by visible reference categories
- Modify: `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServicesViewController.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServiceSearchViewController.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoServicesTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoSnapshotTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

## Interfaces

- Produces: `NativeDemoServiceIconRenderer.image(for categoryID: String) -> UIImage?` and reference-shaped Services/search controllers.
- Consumes: 27 repository categories in existing order.

## Step 1: Write failing icon and geometry tests

Assert the first visible categories use distinct semantic icons matching bell, lightning, card, trident, barcode, target, tools, and dumbbell motifs. Assert the search pill, title, two columns, card height, circular black chip, and text positions at 390 points.

The 390-point geometry is fixed at 24-point side margins, 342×42 search pill with 18-point radius, 8-point column/row gaps, two 167×113 cards, 20-point card radius, 33×33 black circular icon chips, and a 32-point title. Later rows repeat the same grid metrics.

## Step 2: Add deterministic local icon resources

Add one monochrome single-scale vector/PDF resource named `service_<categoryID>.pdf` for each of the 27 repository IDs. Trace the first ten visible glyphs from the approved reference into bell, lightning, card, trident, barcode, target, tools, dumbbell, registry, and housing motifs; use the repository title semantics for the remaining 17. Map all 27 IDs explicitly, tint every glyph white, and return no generic shared fallback for a known ID.

## Step 3: Rebuild the Services grid

Force light appearance, use the pastel gradient, add the `Сервіси` title, change the search control to the white reference pill, and render translucent two-column cards with black circular icon chips.

## Step 4: Restyle the separate search controller

Reuse the visual tokens for header, field, results, empty state, and close/back control. Preserve focus and exact two-character/three-character behavior.

## Step 5: Run Services tests and snapshots

Run search threshold/focus/presentation tests, icon-resource existence tests for all 27 IDs, no-op action tests, and Services/search pixel comparisons.
