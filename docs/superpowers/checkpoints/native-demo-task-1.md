# Native Demo Task 1 Checkpoint

## Changed files

- `DiiaOpenSourceTests/NativeDemoLaunchTests.swift` (new)
- `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift` (new)
- `DiiaOpenSource/Modules/NativeDemo/Core/NativeDemoConfiguration.swift` (new)
- `DiiaOpenSource/Modules/NativeDemo/NativeDemoModuleFactory.swift` (new)
- `DiiaOpenSource/Modules/NativeDemo/NativeDemoPlaceholderViewController.swift` (new)
- `DiiaOpenSource/AppRouter.swift`
- `DiiaOpenSource/AppDelegate.swift`
- `DiiaOpenSource/Modules/MainTabBar/MainTabBarModule.swift`
- `DiiaOpenSource/Modules/MainTabBar/MainTabBarPresenter.swift`
- `DiiaOpenSource.xcodeproj/project.pbxproj`
- `DiiaOpenSource.xcodeproj/xcshareddata/xcschemes/DiiaOpenSource.xcscheme`
- `docs/superpowers/specs/2026-08-09-native-ios-android-demo-design.md`
- `docs/superpowers/plans/2026-08-09-native-ios-android-demo-plan.md`
- `docs/superpowers/checkpoints/native-demo-task-1.md`
- `.superpowers/sdd/2026-08-09-native-ios-android-demo-plan/task-1-report.md`

## Validation

The mandated focused XCTest command was attempted:

```bash
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -only-testing:DiiaOpenSourceTests/NativeDemoLaunchTests test
```

It could not run on this Windows workspace because `xcodebuild` is not installed:

```text
xcodebuild : The term 'xcodebuild' is not recognized as the name of a cmdlet,
function, script file, or operable program. Check the spelling of the name, or
if a path was included, verify that the path is correct and try again.
```

Static validation passed:

```text
PBX IDs: 592 declared, 592 unique references, no duplicates or unresolved IDs.
Scheme XML: parsed; DiiaOpenSourceTests is registered for TestAction.
Native launch: MainTabBarModule uses needPincode: false; AppDelegate uses NativeDemoConfiguration.
```
