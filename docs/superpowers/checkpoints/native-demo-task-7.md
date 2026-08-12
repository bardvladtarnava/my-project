# Native demo task 7 checkpoint

## Scope

Replaced only the demo Feed placeholder with the existing native `FeedModule`,
`FeedViewController`, and `DSViewFabric` rendering path. Documents continue to
use the native documents module; Services and Menu remain placeholders.

## Implementation

- Introduced `FeedContentProviding` with `initialModel` and
  `allowsNetworkRefresh`.
- `NativeDemoFeedContentProvider` creates its complete local constructor model
  synchronously from `NativeDemoRepository.feed`: greeting, two notifications,
  invincibility card, three quick actions, drone banner, six news cards, and
  three popular services. The existing carousel models retain their dot counts
  of two and six.
- Demo presenters do not create an API client, install reachability or active
  notification observers, read ticker/network state, or refresh on lifecycle
  callbacks. Provider-less legacy feeds preserve the previous network-backed
  behavior. Legacy active-notification observers are removed in `deinit`.
- Feed image fields resolve only to bundle `file://` URLs. A missing bundled
  image uses the local `/dev/null` URL so the design-system image placeholder
  remains visible without any remote fallback.
- The repository remains the Android-source truth: every fixture action is
  `nil`. The currently resolved DiiaUIComponents version requires non-optional
  `DSActionParameter` values for white cards, image cards, and rounded buttons.
  The constructor adapter therefore emits `nativeDemoNoOp` only for the one
  white card, one banner, and three rounded buttons; components whose actions
  are optional omit them. `FeedPresenter` explicitly ignores this adapter type,
  so it cannot navigate, open the camera, make a request, or show feedback.

## Tests added first

`NativeDemoModuleFactoryTests` now verifies the complete native feed fixture,
source-action nils, exactly scoped inert actions, retained carousel counts,
the zero-API-factory demo presenter path, explicit inert-action no-op handling,
the factory's native Feed controller, and `WKWebView` detection by concrete
WebKit type when available.

## Verification

Focused XCTest was attempted before and after implementation:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests test
```

Both attempts stopped before test discovery because this Windows host has no
Xcode:

```text
xcodebuild : The term 'xcodebuild' is not recognized as the name of a cmdlet,
function, script file, or operable program.
```

Static PBX/source validation exited 0 with 644 definitions, no duplicate
definitions, no unresolved references, the test source in the test target, and
all Task 7 factory/provider/no-op/WebKit invariants true.

## Remaining verification

Run the focused XCTest command on macOS/Xcode, then inspect the native feed in
the simulator to confirm bundled-image handling and carousel paging. No
screenshots were produced on this Windows host.

## Fix round 1

- Moved the provider and constructor from the generic legacy offline builder
  into `Modules/NativeDemo/Feed/NativeDemoFeedProvider.swift` and
  `NativeDemoFeedConstructor.swift`. `FeedOfflineViewBuilder.swift` is back to
  its provider-free legacy content, and focused feed assertions now live in
  `NativeDemoFeedTests.swift`.
- Copied only `feed_banner_drone_line.jpg`, `feed_news_1.jpg`, and
  `feed_news_2.jpg` into permanent `Resources/NativeDemoFeed`. The Xcode
  project contains a folder reference and Resources build-phase entry, so the
  `NativeDemoFeed` subdirectory survives removal of AndroidParityWeb. The
  constructor resolves exact bundle URLs from that subdirectory; tests assert
  the filenames, paths, and absence of `/dev/null` for bundled content.
- Replaced `try!` constructor decoding with `NativeDemoFeedModelDecoding`.
  Serialization or decoding failures return a visible local constructor model
  headed by the demo greeting and the Ukrainian fallback message, with no
  network fallback. The focused invalid-decoder test proves this path does not
  crash.
- Added the observable `isObservingLegacyUpdates` presenter seam. Focused
  tests now assert that demo lifecycle calls leave it false, do not update the
  ticker, do not create the injected API client, and do not open a module for
  `nativeDemoNoOp`.

Focused XCTest was reattempted with `NativeDemoFeedTests` and
`NativeDemoModuleFactoryTests`; it again exited `1` before discovery because
Windows does not provide `xcodebuild`:

```text
xcodebuild : The term 'xcodebuild' is not recognized as the name of a cmdlet,
function, script file, or operable program.
```

Final static PBX/source validation exited 0: 653 definitions, zero duplicate
definitions, zero unresolved references, both required native files and their
source memberships present, test membership present, a permanent folder
reference/resources entry present, and exactly the three expected JPG assets.
