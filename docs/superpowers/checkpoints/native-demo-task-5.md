# Native demo task 5 checkpoint

## Scope

Implemented the native UIKit document-order screen and connected the Documents management card's Reorder action to it. The screen starts with the normalized five-document carousel order and saves a changed order only when it disappears or the app resigns active.

## Changed files

- `DiiaOpenSource/Modules/NativeDemo/Documents/Order/NativeDemoDocumentOrderViewController.swift`
- `DiiaOpenSource/Modules/NativeDemo/Documents/Order/NativeDemoDocumentOrderCell.swift`
- `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentsViewController.swift`
- `DiiaOpenSourceTests/NativeDemoDocumentOrderTests.swift`
- `DiiaOpenSource.xcodeproj/project.pbxproj`

## Behavior and source evidence

- Android's `StackOrderFCompose.kt` saves during `onPause`; `StackOrderVMCompose.kt` creates the persisted order only when saving.
- Android's `ListItemDragMlc.kt` uses 16pt side margins, 8pt top spacing, a 24pt grip, translucent-white 24pt-corner rows, and no numeric position controls. `ListItemDragOrg.kt` exposes bounded TalkBack move-up/down actions.
- The iOS order controller begins interactive movement only when a long press starts inside the cell's 24pt grip. Moves only mutate in-memory documents.
- `onSave` is deduplicated against the last saved IDs and runs only on view dismissal, explicit close, or active-to-inactive notification.
- The Documents controller writes through `NativeDemoStateStore.setDocumentOrder(_:)` and calls `refreshPages()` after save.
- VoiceOver label and custom actions belong to the cell. The content view is not an accessibility element; the first row offers Move down and the last offers Move up.

## Tests added first

`NativeDemoDocumentOrderTests` covers index 0 to 1 movement without eager persistence, lifecycle-save deduplication, restored order after a new Documents controller is created, five rows and title, grip hit bounds, bounded VoiceOver actions, and Documents controller integration.

## Verification

Focused XCTest was attempted after adding tests and after implementation:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoDocumentOrderTests -only-testing:DiiaOpenSourceTests/NativeDemoDocumentsTests test
```

The Windows host failed before test discovery or compilation:

```text
xcodebuild : The term 'xcodebuild' is not recognized as the name of a cmdlet, function, script file, or operable program.
CategoryInfo          : ObjectNotFound: (xcodebuild:String) [], CommandNotFoundException
FullyQualifiedErrorId : CommandNotFoundException
```

Static PBX/source validation exited 0:

```text
PBX definitions: 633
Duplicate PBX definitions: 0
Unresolved PBX fileRef/variant references: 0
Task 5 files and records present: True
Task 5 source memberships: True, True, True
Task 5 reorder/accessibility/integration invariants: True
```

## Remaining verification

Run the focused XCTest command on macOS/Xcode and visually verify grip-only drag initiation, full-screen presentation, row styling, and VoiceOver action announcements on an iOS 15+ simulator.

## Fix round 1

- The reorder test now drives the controller's gesture-decision seam: outside-grip begin rejects, inside-grip begin attempts interactive movement, and the real collection move callback produces the 0-to-1 in-memory order without saving.
- The VoiceOver test obtains an actual cell configured by the controller, dispatches its custom action target/selector, and verifies updated first/middle/last action bounds.
- PBX validation was rerun with 633 definitions, zero duplicates, zero unresolved fileRef/variant references, and all three Task 5 source memberships present.

Focused XCTest was reattempted and remains unavailable on this Windows host:

```text
Exit code: 1
xcodebuild : The term 'xcodebuild' is not recognized as the name of a cmdlet, function, script file, or operable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
At line:2 char:1
+ xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource - ...
+ ~~~~~~~~~~
    + CategoryInfo          : ObjectNotFound: (xcodebuild:String) [], CommandNotFoundException
    + FullyQualifiedErrorId : CommandNotFoundException
```

Static PBX/source validation exited 0:

```text
PBX definitions: 633
Duplicate PBX definitions: 0
Unresolved PBX fileRef/variant references: 0
Task 5 files and records present: True
Task 5 source memberships: True, True, True
```
