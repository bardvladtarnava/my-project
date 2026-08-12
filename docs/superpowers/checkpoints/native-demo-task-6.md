# Native demo task 6 checkpoint

## Scope

Implemented native secret-mode editing for document cards. `NativeDemoSecretModeController` is the sole alert and `PHPickerViewController` presenter; editable views request work from it instead of presenting independently.

## Changed files

- `DiiaOpenSource/Modules/NativeDemo/Core/NativeDemoStateStore.swift`
- `DiiaOpenSource/Modules/NativeDemo/Documents/Secret/NativeDemoSecretModeController.swift`
- `DiiaOpenSource/Modules/NativeDemo/Documents/Secret/NativeDemoEditableTextView.swift`
- `DiiaOpenSource/Modules/NativeDemo/Documents/Secret/NativeDemoEditablePhotoView.swift`
- `DiiaOpenSource/Modules/NativeDemo/Documents/Secret/NativeDemoEditableOffsetBehavior.swift`
- `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentFaceView.swift`
- `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentCell.swift`
- `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentsViewController.swift`
- `DiiaOpenSourceTests/NativeDemoSecretModeTests.swift`
- `DiiaOpenSource.xcodeproj/project.pbxproj`

## Behavior and source evidence

- Android edit-mode sources used: `EditModeController.kt`, `EditableText.kt`, `EditablePhoto.kt`, `EditableOffsetModifier.kt`, `DocPhotoOrg.kt`, `DocumentComposeMapperImpl.kt`, `DocCodeOrg.kt`, and `DocCardFlip.kt`.
- Text dialogs use `Редагувати текст`, `Зберегти`, and `Скинути`, have no length cap, and include `Скасувати` as an explicit no-change dismissal route. Reset removes only the selected key.
- Name and birth continue to use the two shared keys. `textKey(originalText:)` supplies general `text/<original>` keys, so repeated originals share an override.
- PHPicker is image-only and only the existing three card photo keys are reachable. The encoder applies Android's power-of-two 1024-pixel sampling rule, renders at scale 1 from source pixels, encodes JPEG at 0.80, and uses no-wrap Base64.
- Stored offsets always reapply. While secret mode is enabled, registered elements show a 1-point `#FF5A5A` border at 70% alpha, radius 6, and persist cumulative pan offsets on end/cancel.
- Card-cell gesture delegation excludes editable child interactions from flipping; background/code taps still flip. eDocument status remains hidden. Taxpayer and driver have no editable photo.

## Tests added first

`NativeDemoSecretModeTests` covers exact strings/actions, save/reset/cancel, long text, shared field refresh, duplicate-original key protocol, reachable photo slots, photo reset/cancel, sampling/no-wrap encoding and decoded JPEG dimensions, offset border/drag persistence, editable field lists, hidden eDocument status, and child-flip exclusion.

## Verification

Focused XCTest was attempted before and after implementation:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoSecretModeTests -only-testing:DiiaOpenSourceTests/NativeDemoDocumentsTests -only-testing:DiiaOpenSourceTests/NativeDemoStateStoreTests test
```

The Windows host has no Xcode, so the command failed before discovery or compilation:

```text
xcodebuild : The term 'xcodebuild' is not recognized as the name of a cmdlet, function, script file, or operable program.
```

Static PBX/source audit exited 0:

```text
PBX definitions: 644
Duplicate PBX definitions: 0
Task 6 build memberships: True, True, True, True, True
All five Task 6 source/test files exist and are referenced by PBX.
Secret source invariants: picker=True, images=True, jpeg80=True, sample1024=True, cancel=True
Face invariants: sharedRefresh=True, hiddenNoPhoto=True, templateKeys=True, driverKeys=True
```

## Remaining verification

Run the focused XCTest command on macOS/Xcode. Simulator screenshots were unavailable on this Windows host and were not fabricated. Visually validate text alert actions, PHPicker replacement/cancellation, long-press reset, both-card flip exclusion, and drag persistence across a mode toggle.

## Fix round 1

- `NativeDemoDocumentsViewController.viewWillAppear(_:)` now calls `refreshSecretModeAppearance()`, which refreshes registered and currently visible card faces from the shared state store. This covers return from a future menu toggle without implementing that Task 9 menu row here.
- Edit text/photo recognizers and offset pans are now enabled only while secret mode is on. Off-mode elements retain their stored transforms but no longer consume the cell flip recognizer; the production cell gesture decision is mode-aware.
- Nonempty unreadable picker results and JPEG encode failures now use the controller-owned native error alert model (`Не вдалося додати фото`); an empty picker result remains a no-op cancellation.
- Added focused coverage for appearance refresh after an external state change, the actual cell flip decision in both modes, recognizer enablement, pan enablement, unreadable picker errors, and cancellation no-op behavior.

Focused XCTest was reattempted after the changes and remains blocked before discovery on Windows because `xcodebuild` is not installed. Static PBX/source audit exited 0:

```text
PBX definitions: 644
Duplicate PBX definitions: 0
Task 6 files present: True, True, True, True, True
Fix1 invariants: lifecycle=True, appearanceRefresh=True, modeAwareFlip=True, pickerError=True, pickerCancellation=True
```
