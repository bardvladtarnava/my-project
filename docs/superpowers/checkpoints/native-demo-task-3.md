# Native demo Task 3 checkpoint

## Composition

- `NativeDemoModuleFactory` accepts and retains one injected `NativeDemoRepositoryProtocol` and one injected `NativeDemoStateStoreProtocol`.
- `MainTabBarModule` creates exactly one `NativeDemoRepository` and one `NativeDemoStateStore` in demo mode, then supplies them to the factory.
- `MainTabBarPresenter` retains its provider-less default initializer and its legacy Feed, Documents, Services, Menu composition when demo mode is disabled.
- The existing factory continues to provide UIKit-only Feed, Documents, Services, and Menu placeholder controllers in that order. It does not construct legacy network modules.

## XCTest coverage

`NativeDemoModuleFactoryTests` injects a repository and isolated state store, loads each returned controller, asserts the four-tab order, checks native placeholder types, recursively rejects an `AndroidParityViewController` type name, and recursively rejects `WKWebView` instances in controller/view trees.

## Validation

Focused XCTest command attempted before and after implementation:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests test
```

```text
Exit code: 1
xcodebuild : The term 'xcodebuild' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
At line:2 char:1
+ xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource - ...
+ ~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (xcodebuild:String) [], CommandNotFoundException
    + FullyQualifiedErrorId : CommandNotFoundException
```

Static project validation output:

```text
PBX definitions: 608
Duplicate PBX definitions: 0
Unresolved PBX references: 0
Task 3 test membership: True
Task 3 app memberships: True, True
```

XCTest compilation and execution require macOS with Xcode; no passing XCTest result is claimed on this Windows host.
