# Task 4: Replace the demo Feed renderer with a reference-shaped native composition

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

- Create: `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedModule.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedViewController.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedViews.swift`
- Create: `DiiaOpenSourceTests/NativeDemoFeedVisualTests.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/NativeDemoModuleFactory.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoFeedTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

## Interfaces

- Consumes: `NativeDemoFeed` and local `NativeDemoFeed` image resources.
- Produces: `NativeDemoFeedViewController` with an offline vertically scrolling reference composition.

## Step 1: Write failing hierarchy/geometry tests

At a 390-point width assert the first viewport order is greeting → invincibility → quick actions → drone banner → news heading, with notification content below the reference-critical content:

```swift
XCTAssertLessThan(controller.frame(of: .greeting).minY, controller.frame(of: .invincibility).minY)
XCTAssertLessThan(controller.frame(of: .invincibility).minY, controller.frame(of: .quickActions).minY)
XCTAssertLessThan(controller.frame(of: .droneBanner).minY, controller.frame(of: .newsHeading).minY)
XCTAssertGreaterThan(controller.frame(of: .notifications).minY, controller.frame(of: .newsHeading).minY)
```

## Step 2: Implement explicit native Feed views

Build a `UIScrollView`/vertical stack composition with:

- compact greeting;
- translucent invincibility card;
- three equal quick-action columns with black rounded-square icon tiles;
- aspect-filled drone banner with bottom action strip;
- horizontally scrolling news cards;
- popular services and preserved notifications below.

All callbacks for items with `action == nil` must return without routing or network work.

At a 390-point width use these reference metrics: 24-point horizontal content margins; 30-point greeting; 342×158 invincibility card with 20-point radius; three equal quick-action columns with 53×53 black tiles; 342×204 drone banner with 20-point radius; and 24-point vertical section gaps. Additional sections begin below the `Що нового?` heading and do not displace the reference-critical initial order.

## Step 3: Resolve only bundled images and icons

Load `NativeDemoFeed` JPGs from their existing folder reference. Use intended local quick-action assets; missing assets show one consistent local placeholder and never a remote URL.

## Step 4: Switch only the demo factory Feed

Return `NativeDemoFeedModule(feed: repository.feed).viewController()` from `NativeDemoModuleFactory`. Keep the existing Feed module/provider implementation available to legacy code and avoid changing its network behavior.

## Step 5: Run Feed behavior and visual tests

Run `NativeDemoFeedTests`, `NativeDemoFeedVisualTests`, factory tests, and the Feed snapshot comparison. Require no-op action counts and zero API-factory invocation.
