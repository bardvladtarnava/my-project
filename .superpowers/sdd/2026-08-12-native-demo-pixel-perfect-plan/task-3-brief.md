# Task 3: Introduce a demo-only pixel-perfect tab root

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

- Create: `DiiaOpenSource/Modules/NativeDemo/TabBar/NativeDemoTabBarController.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/TabBar/NativeDemoTabBarItemView.swift`
- Create: `DiiaOpenSourceTests/NativeDemoTabBarTests.swift`
- Modify: `DiiaOpenSource/Modules/MainTabBar/MainTabBarModule.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

## Interfaces

- Consumes: `MainTabModuleProviding` and `MainTabAction`.
- Produces: `NativeDemoTabBarController: UIViewController, MainTabRoutingProtocol`.

## Step 1: Write failing tab-root tests

Assert four items in exact order, black bar, fixed demo height, Ukrainian labels, light override, routing, and legacy separation.

Use a `MainTabModuleProviding` test spy whose four methods return distinct marker controllers, then assert production selection without depending on a later task's concrete Feed type:

```swift
XCTAssertEqual(controller.itemTitles, ["Стрічка", "Документи", "Сервіси", "Меню"])
XCTAssertEqual(controller.overrideUserInterfaceStyle, .light)
XCTAssertTrue(controller.selectedController === provider.feedController)
controller.processAction(action: .documents(type: nil))
XCTAssertTrue(controller.selectedController === provider.documentsController)
```

## Step 2: Implement the isolated tab controller

Create all four modules once, keep their state alive, switch them with proper child-controller containment, and position a black bar above the safe-area bottom. `processAction` must map Feed/Documents/Services/Menu exactly and forward document child actions when supported.

## Step 3: Implement item appearance

Use the exact existing paired assets `menuFeedInactive/menuFeedActive`, `menuDocumentsInactive/menuDocumentsActive`, `menuServicesInactive/menuServicesActive`, and `menuSettingsInactive/menuSettingsActive`. Render them at the fixed demo icon size and pair them with the compact Ukrainian labels from Step 1; do not reuse the legacy nib constraints that produced the `photo/now` proportions.

## Step 4: Branch only the demo module

In `MainTabBarModule.viewController()`, return `NativeDemoTabBarController` only when `NativeDemoConfiguration.isEnabled`; keep the original storyboard presenter/controller path byte-for-byte behaviorally unchanged for legacy mode.

## Step 5: Run tab and launch tests

Run `NativeDemoTabBarTests`, `NativeDemoLaunchTests`, and `NativeDemoModuleFactoryTests`. Confirm default routing uses the new native root and `-UseLegacyIOSFlow` still builds the original root.
