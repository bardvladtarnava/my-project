# Native demo Task 2 checkpoint

## Scope

Added the offline fixture and persistent-state core only:

- `NativeDemoModels.swift`
- `NativeDemoRepository.swift`
- `NativeDemoStateStore.swift`
- focused repository and state-store XCTest sources
- Xcode project file references and source-target membership

## Android source references

- `android-diia-main/opensource/src/main/assets/demo_docs/demo_config.json` supplies the five document values and photo asset names.
- `android-diia-main/opensource/src/main/java/ua/gov/diia/opensource/data/data_source/network/api/FakeApiDocs.kt` supplies document IDs, types, visual-template keys, order, stack count, and document presentation fields.
- `android-diia-main/publicservice/src/main/java/ua/gov/diia/publicservice/network/FakeApiPublicServices.kt` supplies the 27 categories and their actionless local services.
- `android-diia-main/feed/src/main/java/ua/gov/diia/feed/network/FakeApiFeed.kt` supplies the feed fixture values.
- `android-diia-main/menu/src/main/java/ua/gov/diia/menu/MenuContentController.kt` and `menu/src/main/res/values/strings.xml` supply menu sections and labels.
- `android-diia-main/ui_base/src/main/java/ua/gov/diia/ui_base/components/infrastructure/editmode/{EditableText.kt, EditablePhoto.kt, EditableOffsetModifier.kt, EditModeController.kt}` supplies shared owner/birth keys, original-text fallback, photo/offset semantics, and serialized writes.

## Test and static-validation evidence

Focused XCTest command attempted before and after implementation:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoRepositoryTests -only-testing:DiiaOpenSourceTests/NativeDemoStateStoreTests test
```

Both attempts exited `1` because this Windows host has no Xcode:

```text
xcodebuild : The term 'xcodebuild' is not recognized as the name of a cmdlet, function, script file, or operable program.
CategoryInfo          : ObjectNotFound: (xcodebuild:String) [], CommandNotFoundException
FullyQualifiedErrorId : CommandNotFoundException
```

Static PBX validation after implementation exited `0`:

```text
PBX definitions: 608
Duplicate PBX definitions: 0
Unresolved PBX references: 0
Task 2 test memberships: True, True
Task 2 app memberships: True, True, True
Task 2 files present: 5/5
```

XCTest compilation/execution remains pending a macOS/Xcode environment.

## Fix round 1 evidence

- Android photo edit keys were traced through `DocCardFlip.kt` (`flip/<docType>`) and `DocPhotoOrg.kt` (`/tmpl/<DocVisualTemplate>/photo`), with template names confirmed in `DocumentComposeMapperImpl.kt`. The only reachable fixture keys are:
  - `flip/internal-passport/tmpl/PassportCitizen/photo`
  - `flip/foreign-passport/tmpl/ForeignPassport/photo`
  - `flip/e-document/tmpl/EDocument/photo`
- Android `FakeApiDocs.demoDriverLicense()` supplies no photo. Native driver and taxpayer metadata now have neither a display asset nor an editable photo key.
- The state store now repairs each malformed/wrong-type persisted payload to only that payload's default while retaining valid other payloads unchanged. This includes `nativeDemo.enabled` repairing to `false`.
- Menu fixture data now includes footer logout `Вийти` and policy `Повідомлення про обробку персональних даних` with `https://diia.gov.ua/app_policy`.

Focused XCTest command re-attempted during this round:

```text
Exit code: 1
xcodebuild : The term 'xcodebuild' is not recognized as the name of a cmdlet, function, script file, or operable program.
CategoryInfo          : ObjectNotFound: (xcodebuild:String) [], CommandNotFoundException
FullyQualifiedErrorId : CommandNotFoundException
```

Final PBX validation exited `0` with 608 definitions, 0 duplicate definitions, 0 unresolved references, all Task 2 memberships true, and exactly 3 reachable fixture photo keys.
