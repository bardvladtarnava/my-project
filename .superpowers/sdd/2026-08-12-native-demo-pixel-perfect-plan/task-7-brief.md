# Task 7: Create a demo-only Menu surface and theme every local route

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

- Create: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoMenuViewController.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoMenuSectionView.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoMenuModule.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoSettingsViewController.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoStubViewController.swift`
- Modify: `DiiaOpenSource/Modules/Menu/Main/MenuViewController.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoMenuTests.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

## Interfaces

- Consumes: `NativeDemoMenuPresenter` and `NativeDemoMenuView` callbacks.
- Produces: a code-built demo Menu controller; legacy `MenuViewController` returns to legacy-only responsibility.

## Step 1: Write failing demo/legacy isolation tests

Assert demo Menu is `NativeDemoMenuViewController`, uses explicit light/pastel style, renders exact Android rows/version, and dispatches through the real presenter. Assert the legacy factory/module still returns the storyboard `MenuViewController` with its original version behavior.

## Step 2: Build the demo Menu composition

Create a scroll view with compact title/version, translucent grouped sections, exact row separators, footer actions, logout, and policy. Implement `NativeDemoMenuView` and preserve all existing presenter actions/alerts/stubs.

## Step 3: Theme settings and local stubs

Use the same gradient/card tokens, explicit light appearance, accessible close controls, exact Android settings order, local biometric toggle, order route, and safe messages.

## Step 4: Remove demo-specific branching from the legacy controller

After the new demo Menu tests pass, remove only demo rendering/presentation branches from `MenuViewController`; retain the existing legacy presenter, logout, version, and policy behavior unchanged.

## Step 5: Run Menu and factory tests

Cover secret-label refresh, copy success/failure, update confirm/open failure, stub dismissal, settings/order, exact logout no-op, policy behavior, and legacy isolation.
