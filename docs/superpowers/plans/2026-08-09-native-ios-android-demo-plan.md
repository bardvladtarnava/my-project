# Native iOS Android Demo Mode Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a completely native UIKit demo mode that bypasses authorization and reproduces the current Android demo fixtures, stubs, document behavior, and secret mode while retaining the existing iOS design.

**Architecture:** `AppRouter` opens the existing `MainTabBarModule` directly in demo mode. A `NativeDemoModuleFactory` supplies native feed, documents, services, and menu controllers backed by an offline `NativeDemoRepository` and a serialized `NativeDemoStateStore`; the legacy network/authentication composition remains available behind `-UseLegacyIOSFlow`.

**Tech Stack:** Swift 5, UIKit, existing Diia design-system packages, CoreImage QR generation, PhotosUI, UserDefaults, XCTest, iOS 15.0.

## Global Constraints

- Runtime demo screens must not instantiate or contain `WKWebView`.
- Keep the existing iOS visual design and native `MainTabBarViewController`.
- Copy functional truth and fixture values from the current `android-diia-main` working tree.
- Default launch bypasses authorization and PIN; `-UseLegacyIOSFlow` preserves the current flow.
- Demo mode performs no application-data network requests.
- Secret-mode labels are exactly `Секретний режим: увімкнено` and `Секретний режим: вимкнено`.
- Minimum application target remains iOS 15.0.
- The current workspace has no root `.git`; replace commit steps with a recorded file checkpoint unless the repository is initialized before execution.

---

### Task 1: Add a native XCTest target and demo launch configuration

**Files:**
- Create: `DiiaOpenSourceTests/NativeDemoLaunchTests.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Core/NativeDemoConfiguration.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`
- Modify: `DiiaOpenSource.xcodeproj/xcshareddata/xcschemes/DiiaOpenSource.xcscheme`
- Modify: `DiiaOpenSource/AppRouter.swift`
- Modify: `DiiaOpenSource/AppDelegate.swift`

**Interfaces:**
- Produces: `enum NativeDemoConfiguration { static var isEnabled: Bool }`
- Produces: `AppRouter.routeStart()` opening the native `MainTabBarModule()` when enabled.

- [ ] **Step 1: Create the unit-test target and failing launch tests**

```swift
import XCTest
@testable import DiiaOpenSource

final class NativeDemoLaunchTests: XCTestCase {
    func testDemoModeIsEnabledWithoutLegacyArgument() {
        XCTAssertTrue(NativeDemoConfiguration.isEnabled(arguments: ["DiiaOpenSource"]))
    }

    func testLegacyArgumentDisablesDemoMode() {
        XCTAssertFalse(NativeDemoConfiguration.isEnabled(arguments: ["DiiaOpenSource", "-UseLegacyIOSFlow"]))
    }
}
```

- [ ] **Step 2: Run the focused test and verify RED**

Run on macOS:

```bash
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  -only-testing:DiiaOpenSourceTests/NativeDemoLaunchTests test
```

Expected: compilation fails because `NativeDemoConfiguration` does not exist.

- [ ] **Step 3: Implement the configuration and native launch branch**

```swift
enum NativeDemoConfiguration {
    static var isEnabled: Bool { isEnabled(arguments: ProcessInfo.processInfo.arguments) }

    static func isEnabled(arguments: [String]) -> Bool {
        !arguments.contains("-UseLegacyIOSFlow")
    }
}
```

In demo mode, skip remote-notification registration, PIN-date updates, and foreground PIN display.
Route directly to `MainTabBarModule()` with `needPincode: false`; Task 3 injects the demo tab
composition without changing this routing contract.

- [ ] **Step 4: Run the focused test and static PBX validation**

Expected: two XCTest cases pass; the PBX file has no duplicate or unresolved object IDs.

- [ ] **Step 5: Record checkpoint**

Record the exact changed files and test output in `docs/superpowers/checkpoints/native-demo-task-1.md` because this workspace has no root Git repository.

---

### Task 2: Add Android fixtures and serialized native state

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Core/NativeDemoModels.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Core/NativeDemoRepository.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Core/NativeDemoStateStore.swift`
- Create: `DiiaOpenSourceTests/NativeDemoRepositoryTests.swift`
- Create: `DiiaOpenSourceTests/NativeDemoStateStoreTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Produces: `NativeDemoDocument`, `NativeDemoFeed`, `NativeDemoServiceCategory`, `NativeDemoMenuItem`.
- Produces: `NativeDemoRepositoryProtocol` with `documents`, `feed`, `serviceCategories`, and `menuSections`.
- Produces: `NativeDemoStateStoreProtocol` with `snapshot`, `textKey(document:field:)`,
  `setSecretMode`, `setText`, `setPhoto`, `setOffset`, and `setDocumentOrder`.

- [ ] **Step 1: Write fixture and state-store tests**

Tests assert exactly five document IDs, 27 services, taxpayer values `4015002570` and `04.12.2009`, foreign number `FH123456`, driver category `B`, shared name/birth override keys, per-slot photo keys, preserved offsets while secret mode is off, and invalid-payload fallback.

```swift
XCTAssertEqual(repository.documents.map(\.id), [
    "id-card", "foreign-passport", "taxpayer", "e-document", "driver-license"
])
XCTAssertEqual(repository.serviceCategories.count, 27)
XCTAssertEqual(store.textKey(document: foreign, field: .owner),
               "text/shared/document/holder_full_name")
```

- [ ] **Step 2: Run focused tests and verify RED**

Expected: types and fixtures are missing.

- [ ] **Step 3: Implement Codable models, exact fixtures, and a serial store**

Use a private serial `DispatchQueue`, independent UserDefaults keys
`nativeDemo.enabled`, `nativeDemo.order`, `nativeDemo.texts`, `nativeDemo.photos`, and
`nativeDemo.offsets`, and dependency-injected `UserDefaults` for tests.

- [ ] **Step 4: Run both test classes**

Expected: fixture equality, key-sharing, persistence, and corruption fallback pass.

- [ ] **Step 5: Record checkpoint**

Write `docs/superpowers/checkpoints/native-demo-task-2.md` with source references and test output.

---

### Task 3: Compose native demo tabs in the existing iOS tab bar

**Files:**
- Modify: `DiiaOpenSource/Modules/NativeDemo/NativeDemoModuleFactory.swift` (placeholder composition was introduced early in Task 1 to keep default launch offline)
- Modify: `DiiaOpenSource/Modules/NativeDemo/NativeDemoPlaceholderViewController.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource/Modules/MainTabBar/MainTabBarModule.swift`
- Modify: `DiiaOpenSource/Modules/MainTabBar/MainTabBarPresenter.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Produces: `protocol MainTabModuleProviding` with four `UIViewController` factory methods.
- Produces: `NativeDemoModuleFactory(repository:stateStore:)`.
- Consumes: repository and state store from Task 2.

- [ ] **Step 1: Extend the composition test so dependency injection fails first**

Instantiate the module factory with a repository and state store, then assert that all four controllers are native, none is
`AndroidParityViewController`, and a recursive view-tree walk contains no `WKWebView` after loading.

- [ ] **Step 2: Run the test and verify RED**

Expected: the repository/state-store initializer is missing.

- [ ] **Step 3: Inject the module provider into `MainTabBarPresenter`**

Keep the existing tab order, icons, background selection, and `MainTabAction` routing. The normal
initializer constructs the current modules; demo composition receives `NativeDemoModuleFactory`
initialized with one shared repository and one shared state store.
At this checkpoint the factory returns four clearly labelled native placeholder controllers; Tasks
4, 7, 8, and 9 replace them through the same factory interface.

- [ ] **Step 4: Run the composition and launch tests**

Expected: native controllers fill all four tabs and legacy composition is unchanged.

- [ ] **Step 5: Record checkpoint**

Write `docs/superpowers/checkpoints/native-demo-task-3.md`.

---

### Task 4: Build the native documents carousel and Android QR behavior

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentsModule.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentsViewController.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentCell.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentFaceView.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentCodeView.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoQRService.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentManagementCell.swift`
- Create: `DiiaOpenSourceTests/NativeDemoQRServiceTests.swift`
- Create: `DiiaOpenSourceTests/NativeDemoDocumentsTests.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/NativeDemoModuleFactory.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Produces: `NativeDemoDocumentsModule(repository:stateStore:)`.
- Produces: `NativeDemoQRService.makePayload(for:) -> String` and `makeImage(payload:size:) -> UIImage?`.
- Consumes: ordered documents from Tasks 2–3.

- [ ] **Step 1: Write failing model/controller tests**

Assert six pages including management, exact QR patterns, a new 64-character lowercase hexadecimal
token per call, double slash for the first four type mappings, `driver-license` for the driver, no
EAN toggle/timer, hidden eDocument status, foreign badge `2`, and no persistent stack sheet.

- [ ] **Step 2: Run focused tests and verify RED**

Expected: documents module and QR service are missing.

- [ ] **Step 3: Implement the collection/paging shell and card views**

Use `UICollectionViewCompositionalLayout` with `.groupPagingCentered`, native page indicators,
`UIView.transition(..., options: .transitionFlipFromRight)`, and the existing e-Ukraine fonts. Add
the management page with native add/reorder controls.
Replace only the Documents placeholder in `NativeDemoModuleFactory`; Feed, Services, and Menu stay
native placeholders until their scheduled tasks.

- [ ] **Step 4: Implement QR payloads with `CIFilter.qrCodeGenerator()`**

Document IDs are `demo-id-card-1`, `demo-foreign-passport-1`, `demo-taxpayer-card-1`,
`demo-edocument-1`, and `demo-dl-1`. Build
`https://diia.app/documents/<type>/<id>/share/<token>` with the Android empty type segment rules.

- [ ] **Step 5: Run document and QR tests**

Expected: all fixture, presentation-state, and token assertions pass.

- [ ] **Step 6: Record checkpoint**

Write `docs/superpowers/checkpoints/native-demo-task-4.md` and attach five reference screenshots.

---

### Task 5: Implement native document reorder

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/Order/NativeDemoDocumentOrderViewController.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/Order/NativeDemoDocumentOrderCell.swift`
- Create: `DiiaOpenSourceTests/NativeDemoDocumentOrderTests.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentsViewController.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Produces: full-screen order controller initialized with `[NativeDemoDocument]` and an `onSave` closure.
- Consumes: `NativeDemoStateStore.setDocumentOrder(_:)`.

- [ ] **Step 1: Write failing reorder tests**

Assert title `Змінити порядок`, five rows, interactive movement from index 0 to 1, persistence only
when leaving/pausing, and restored order after creating a new controller.

- [ ] **Step 2: Run tests and verify RED**

- [ ] **Step 3: Implement native interactive movement**

Use `UICollectionView` interactive movement beginning only from the 24-point grip gesture. Cells use
16-point horizontal margins, 8-point top spacing, translucent white background, radius 24, and no
numeric positions or arrow buttons.

- [ ] **Step 4: Run reorder tests and a VoiceOver action test**

Expose `accessibilityCustomActions` for move up/down, matching Android TalkBack behavior.

- [ ] **Step 5: Record checkpoint**

Write `docs/superpowers/checkpoints/native-demo-task-5.md`.

---

### Task 6: Implement native secret mode editing

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/Secret/NativeDemoSecretModeController.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/Secret/NativeDemoEditableTextView.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/Secret/NativeDemoEditablePhotoView.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Documents/Secret/NativeDemoEditableOffsetBehavior.swift`
- Create: `DiiaOpenSourceTests/NativeDemoSecretModeTests.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentFaceView.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentsViewController.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Produces: `NativeDemoSecretModeController` as the single owner of alert and image-picker presentation.
- Produces: `NativeDemoEditableOffsetBehavior` applying stored offsets whether mode is enabled or not.
- Consumes: shared/original text keys, photo keys, and offsets from Task 2.

- [ ] **Step 1: Write failing secret-mode tests**

Cover exact alert strings, save/reset/dismiss behavior, shared owner/birth changes across five cards,
per-slot photo reset, stored offsets after disabling mode, red border only while enabled, editable
labels as well as values, and normal flip outside edited controls.

- [ ] **Step 2: Run tests and verify RED**

- [ ] **Step 3: Implement text alerts and key mapping**

Use `UIAlertController` with title `Редагувати текст`, actions `Зберегти` and `Скинути`, and no
length cap. Reset deletes only the selected override.

- [ ] **Step 4: Implement photo selection/reset**

Use `PHPickerViewController` for images. Downsample with a power-of-two scale until the longest side
is below 2048 but not below Android's 1024 threshold, then encode JPEG at quality `0.80`. A long
press deletes the selected slot override; cancellation is a no-op.

- [ ] **Step 5: Implement cumulative drag offsets**

Attach pan gestures only to Android-registered elements. Apply a 1-point `#FF5A5A` border at 70%
alpha and radius 6 while enabled. Persist offsets at gesture end/cancel and always reapply them.

- [ ] **Step 6: Run secret-mode tests**

Expected: all persistence and interaction tests pass.

- [ ] **Step 7: Record checkpoint**

Write `docs/superpowers/checkpoints/native-demo-task-6.md` with secret-mode screenshots.

---

### Task 7: Add the native demo feed

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedProvider.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Feed/NativeDemoFeedConstructor.swift`
- Create: `DiiaOpenSourceTests/NativeDemoFeedTests.swift`
- Modify: `DiiaOpenSource/Modules/Feed/FeedMain/FeedModule.swift`
- Modify: `DiiaOpenSource/Modules/Feed/FeedMain/FeedPresenter.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/NativeDemoModuleFactory.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Produces: `FeedContentProviding` with `initialModel` and `allowsNetworkRefresh`.
- Consumes: `NativeDemoRepository.feed`.

- [ ] **Step 1: Write failing feed-provider tests**

Assert two notifications, six news cards, three quick actions, greeting name `Микита`, and no action
parameters for Android `action=null` items. If the pinned DiiaUIComponents model makes an action
non-optional, keep the repository action `nil` and adapt only that constructor node to an explicit
`nativeDemoNoOp` action that the presenter always ignores; test zero navigation and network effects.

- [ ] **Step 2: Run tests and verify RED**

- [ ] **Step 3: Build the exact local `DSConstructorModel` and inject it**

Demo `FeedPresenter` configures the model synchronously, skips reachability observation and
`FeedAPIClient`, and keeps carousel indicator state native. Legacy initialization remains unchanged.
Replace only the Feed placeholder in `NativeDemoModuleFactory`; Documents remains the Task 4 module
and Services/Menu remain placeholders until Tasks 8 and 9.

- [ ] **Step 4: Run feed tests and assert zero fake network calls**

- [ ] **Step 5: Record checkpoint**

Write `docs/superpowers/checkpoints/native-demo-task-7.md`.

---

### Task 8: Add native services and separate search

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServicesModule.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServicesViewController.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServiceSearchViewController.swift`
- Create: `DiiaOpenSourceTests/NativeDemoServicesTests.swift`
- Modify: `DiiaOpenSource/Modules/NativeDemo/NativeDemoModuleFactory.swift`
- Modify: `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Produces: services grid controller and search controller.
- Consumes: 27 categories from `NativeDemoRepository`.

- [ ] **Step 1: Write failing service/search tests**

Assert 27 categories, one hidden single tab, search-button navigation, title `Сервіси`, placeholder
`Що шукаєте?`, zero results below two characters, case-insensitive results at two characters, and
the exact empty title after more than two characters.

- [ ] **Step 2: Run tests and verify RED**

- [ ] **Step 3: Implement native collection layouts**

Reuse the existing iOS service-card visual dimensions and assets. The main search control is a
button; the search screen uses `UISearchTextField`, a white rounded results list, and native back.
Result actions are no-op because every current fake category contains an actionless local service.
Replace only the Services placeholder in `NativeDemoModuleFactory`; Feed and Documents remain their
native modules and Menu remains a placeholder until Task 9.

- [ ] **Step 4: Run service tests and zero-network assertion**

- [ ] **Step 5: Record checkpoint**

Write `docs/superpowers/checkpoints/native-demo-task-8.md`.

---

### Task 9: Add native menu stubs and secret toggle

**Files:**
- Create: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoMenuModule.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoMenuPresenter.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoStubViewController.swift`
- Create: `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoSettingsViewController.swift`
- Create: `DiiaOpenSourceTests/NativeDemoMenuTests.swift`
- Modify: `DiiaOpenSource/Modules/Menu/Main/MenuViewController.swift`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`

**Interfaces:**
- Produces: native menu composition and local route enum.
- Consumes: secret state and order route from Tasks 2, 5, and 6.

- [ ] **Step 1: Write failing menu tests**

Assert row grouping and order, both secret labels, empty notifications/FAQ screens, local
Diia.Sign/sessions/support screens, signing-history feedback, device-ID copy, update confirmation,
exact logout confirmation, and unchanged demo state after logout confirmation. The logout strings
are `Хочете вийти із застосунку?`, `Для входу буде потрібна повторна авторизація`, `Залишитися`, and
`Вийти`. The confirmed update URL is `https://apps.apple.com/ua/app/id1489717872`.

- [ ] **Step 2: Run tests and verify RED**

- [ ] **Step 3: Implement presenter and native routes**

Reuse `MenuViewController` and `DSWhiteColoredListView`. Inject callbacks rather than accessing the
network/auth service. PIN and notification settings show safe demo messages; biometric state is
local; document order presents Task 5.

- [ ] **Step 4: Run menu tests**

Expected: every local route works and logout never calls `authService.logout()`.

- [ ] **Step 5: Record checkpoint**

Write `docs/superpowers/checkpoints/native-demo-task-9.md`.

---

### Task 10: Remove the web runtime and perform final verification

**Files:**
- Delete: `DiiaOpenSource/Modules/AndroidParity/AndroidParityModule.swift`
- Delete: `DiiaOpenSource/Resources/AndroidParityWeb/`
- Delete: `Tools/verify-android-parity.js`
- Modify: `DiiaOpenSource.xcodeproj/project.pbxproj`
- Modify: `README.md`
- Create: `docs/superpowers/checkpoints/native-demo-final-verification.md`

**Interfaces:**
- Consumes: all native modules and test suites from Tasks 1–9.
- Produces: an iOS target with no web parity runtime.

- [ ] **Step 1: Add a failing runtime hierarchy assertion**

Launch the demo root, force-load all four tabs, recursively inspect child controllers/views, assert
that no class name contains `AndroidParity` and no view is `WKWebView`, then assert
`Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "AndroidParityWeb")`
is `nil`.

- [ ] **Step 2: Run it before deletion and verify RED**

Expected: the bundle-resource assertion fails because `AndroidParityWeb/index.html` still exists.

- [ ] **Step 3: Remove web files and PBX build references**

Keep `WebKit` only if another legacy native feature imports it; otherwise remove the framework
link. Update README to document native demo launch and `-UseLegacyIOSFlow`.

- [ ] **Step 4: Run the full macOS test suite**

```bash
xcodebuild -resolvePackageDependencies -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test
```

Expected: exit 0 and no failed tests.

- [ ] **Step 5: Run simulator smoke QA**

Verify default auth bypass, all four tabs, five documents, two fresh QR tokens, shared text reset,
photo replace/reset, offset persistence while mode is off, touch reorder after relaunch, service
search boundaries, menu stubs, and safe logout.

- [ ] **Step 6: Run static validation on the current Windows workspace**

Check PBX duplicate/unresolved IDs, existence of all referenced Swift/assets, plist/storyboard/xib
XML, asset JSON, and absence of `AndroidParityWeb`, `AndroidParityModule`, and `WKWebView` in native
demo paths.

- [ ] **Step 7: Record final evidence**

Write test commands, exit codes, simulator/device version, screenshots, and any macOS-only residual
risk in `docs/superpowers/checkpoints/native-demo-final-verification.md`.
