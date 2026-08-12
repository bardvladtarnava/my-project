# Task 8 report — masked pixel comparison and production-routed acceptance

## Status

Implementation is complete in the shared Windows workspace. The native demo now has a deterministic masked pixel comparator, four real production-root ≤1% snapshot gates backed only by the approved resources, broader hosted functional acceptance, exact legacy opt-out coverage, and complete test-target/PBX wiring.

macOS visual acceptance is **not complete**. `xcodebuild`, Swift, XCTest, and an iOS Simulator are unavailable here, so no compilation, XCTest pass, simulator runtime, rendered attachment, or per-screen pixel fraction is claimed.

## Changed files

- `DiiaOpenSourceTests/Support/NativeDemoPixelDiff.swift` — new sRGB RGBA8 comparator, typed failures, counts/fraction, and heatmap.
- `DiiaOpenSourceTests/NativeDemoSnapshotTests.swift` — comparator contract tests and four production-routed masked snapshot assertions.
- `DiiaOpenSourceTests/NativeDemoHostedAcceptanceTests.swift` — native-root hosted flows using real UIKit controls/actions.
- `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift` — exact legacy opt-out and near-match coverage.
- `DiiaOpenSource.xcodeproj/project.pbxproj` — comparator Support group, file reference, test build file, and test Sources membership.
- `docs/superpowers/checkpoints/native-demo-final-verification.md` — Task 8 command, resource, contract, and pending-macOS evidence.
- `.superpowers/sdd/2026-08-12-native-demo-pixel-perfect-plan/task-8-report.md` — this report.

The baseline generator regenerated the eight already-approved PNG resources. Their post-generation SHA-256 values are:

| Resource | SHA-256 |
| --- | --- |
| `feed.png` | `69cf7a50e691cd4a819089fb639b5e9c8a7978e69153bbe696f7caa0ee205630` |
| `feed-mask.png` | `963b1942aa3aaefb47bf11249582ca669a017e386cd0030131255cd84bb30154` |
| `document-face.png` | `d24c2fdb8407a7329b63810d38479a42850183977f525f9a916088f692521e48` |
| `document-face-mask.png` | `225b0c8c112e55032b268be852f2f938adf3f31feb0382f269c043e314ea671b` |
| `services.png` | `30420caba7e251a41a71487c17f79f2ebde72d77fa1df7913f38c8473016b6d8` |
| `services-mask.png` | `d27b6e468ae524e840e770ffbd2bf53418ad210d6f66513ac2f87a1bff3a6588` |
| `document-management.png` | `7473fa33fd25456f4dff4576d93156d843fa6b56a86e57628b868a7d82b32617` |
| `document-management-mask.png` | `d27b6e468ae524e840e770ffbd2bf53418ad210d6f66513ac2f87a1bff3a6588` |

## Comparator contract

`NativeDemoPixelDiff.compare(actual:reference:mask:)` converts each image through a fixed sRGB `CGContext` into 8-bit, four-channel, premultiplied-last RGBA storage with a fixed byte order. It never compares provider-native bytes, so differing source formats/color spaces do not alter channel interpretation.

- Default tolerance: a pixel changes when **any** RGBA channel differs by more than `3` (`3/255`).
- Mask: alpha ≥128 and integer sRGB luminance ≥128 participates; transparent/dark pixels are excluded. This implements the manifest's white-compares / black-excludes meaning while remaining deterministic if mask encoding changes between RGB and RGBA.
- Fraction: `changedPixelCount / comparedPixelCount`; excluded pixels never enter either count.
- Errors: actual/reference/mask normalization failure, all three dimensions in a mismatch, and an all-excluded mask. Error results use zero counts, fraction `1`, no heatmap.
- Heatmap: same pixel dimensions as the comparison, changed pixels opaque red, unchanged compared pixels dimmed grayscale reference context, excluded pixels black.

Contract tests independently cover identical input, one unmasked change, a masked change, dimension mismatch, and exactly one changed of 100 compared pixels (`0.01`).

## Snapshot state and routing map

All tests host the actual `MainTabBarModule()` default root in a real 390×844 `UIWindow`, require it to be `NativeDemoTabBarController`, render its complete application-content view, load required test-bundle PNGs, and assert a nonzero comparison plus `changedFraction <= 0.01`.

| State | Production transition | Baseline / mask |
| --- | --- | --- |
| Feed | default selected controller | `feed.png` / `feed-mask.png` |
| Document face | `.documents(type: nil)` | `document-face.png` / `document-face-mask.png` |
| Services | `.publicService` | `services.png` / `services-mask.png` |
| Document management | `.documents(type: nil)`, then real collection scroll to last page | `document-management.png` / `document-management-mask.png` |

Missing or undecodable resources fail by exact relative name. A comparator error fails with its typed description. Threshold failures retain `*-actual.png`, `*-reference.png`, and `*-diff.png`; successful comparisons do not create attachment noise. No Menu or Services-search reference was fabricated because the approved set contains only four baselines.

## Hosted functional flows

- Feed: `AppRouter.start()` produces the native demo root without auth/PIN and a real Feed control remains an offline no-op.
- Documents: routes through the native tab root; the accessibility flip element reveals QR, live retry changes failed rendering to success, and the second flip returns to the face.
- Secret mode: a real editable element activates the hosted text alert; reset preserves the state contract; PHPicker's actual delegate cancellation path preserves an existing image; success saves; nil input presents error feedback.
- Management/reorder: routes through the tab root; live Add and Reorder buttons present their production controllers; the actual VoiceOver move action reorders; the close bar item's target/action persists and refreshes the already-existing Documents carousel.
- Services: routes through the tab root; the real search button presents full screen, appearance requests first responder, `.editingChanged` filters to Diia.Card, and the back control dismisses.
- Menu: routes through the tab root to the dedicated native Menu; real update/logout buttons present confirmations; update remains gated and opens the exact URL only after confirmation; failed opening displays feedback; logout leaves saved demo state unchanged.
- Legacy: only exact `-UseLegacyIOSFlow` builds `MainTabBarViewController`; `--UseLegacyIOSFlow`, `-UseLegacyIOSFlow=true`, and case variants keep `NativeDemoTabBarController`.

## Commands and exact results

### RED evidence

Focused command after comparator tests were written but before comparator creation:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoSnapshotTests test
```

Exit `1`: `xcodebuild` was not recognized. No test discovery occurred. A source preflight for `DiiaOpenSourceTests/Support/NativeDemoPixelDiff.swift` exited `1` with `RED: NativeDemoPixelDiff.swift is missing`, confirming only the pre-implementation file state.

### Required Apple commands

```powershell
xcodebuild -resolvePackageDependencies -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoSnapshotTests -only-testing:DiiaOpenSourceTests/NativeDemoHostedAcceptanceTests -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests test
```

Each exited `1` before package resolution/compilation/test discovery: PowerShell `CommandNotFoundException`, `xcodebuild` not recognized. Tool scan exited `0` and printed `xcodebuild=MISSING`, `swift=MISSING`, `swiftc=MISSING`.

### Windows/platform-neutral validation

1. `& '.\Tools\build-native-demo-reference-baselines.ps1'` — exit `0`; printed all four generated baseline/mask pairs.
2. Manifest/source-hash/PNG signature/dimension audit — exit `0`; schema 1, exactly four references, all source hashes match, all eight images decode with `89504E470D0A1A0A` and `390x844`.
3. Mask inventory — exit `0`: Feed 288,388 compared / 40,772 excluded; face 254,850 / 74,310; Services 292,890 / 36,270; management 292,890 / 36,270; no nonbinary mask pixels.
4. PBX/resource audit — exit `0`: 713 definitions, 0 duplicates, 0 unresolved IDs, braces 735/735, parentheses 148/148, comparator build/file/group ID occurrences 2/3/2, 13/13 scoped files present, application and test Debug/Release configurations at iOS 15.0.
5. Independent PowerShell masked-RGBA implementation — exit `0`: one unmasked change `1/4`, masked change `0/3`, tolerance case `1/2` (difference 3 accepted and 4 changed), threshold `0.01`.
6. Scoped Swift hygiene — exit `0`: comparator/snapshot/hosted/factory files have balanced braces/parentheses, zero replacement characters, and zero merge markers.
7. Source acceptance contract audit — exit `0`: 12/12 contracts, exactly `feed,document-face,services,document-management`, five hosted root routing calls, nine live control actions.

## PBX/resource evidence

`NativeDemoPixelDiff.swift` has exactly one file reference inside the new test `Support` group, exactly one test build-file object, and exactly one entry in the `DiiaOpenSourceTests` Sources phase. Its PBX IDs occur 3, 2, and 2 times respectively, matching definition/group/build-use structure. The existing `NativeDemoPixelPerfect` folder reference remains in the test Resources phase and all four baseline/mask pairs plus `manifest.json` are present beneath it. Application and test target deployment settings remain iOS 15.0.

## Self-review and concerns

- Comparator expectations are literal and mutation-sensitive: changing tolerance, mask direction, numerator/denominator, dimension handling, or channel comparison breaks focused tests.
- UIKit-generated images used by comparator tests are backed by hand-specified bytes; expected counts are not calculated through production helpers.
- Snapshot tests restore every touched standard-defaults key, avoiding persistent demo ordering/edit leakage between tests.
- Snapshot rendering intentionally includes the real native tab root and 390×844 application surface. System status/home regions remain mask-excluded per the approved manifest; no Android chrome is drawn.
- QR payloads are nondeterministic, but only the document face—not QR reverse—is one of the approved baselines.
- Hosted injected module providers exist only where an injected QR renderer or URL opener is required; production routing and the controller/action under acceptance remain real.
- The comparison normalizes premultiplied RGBA8. Fully/partially transparent color bytes are therefore compared in premultiplied form; production/reference screenshots are opaque, and mask alpha is handled explicitly.
- `layer.render(in:)` is deterministic for this native hierarchy but must still be verified on the target Xcode/iOS runtime. Fonts, SF Symbols, blur material, status-bar ownership, trait timing, and collection scrolling may reveal macOS-only failures.
- No per-screen fraction can be recorded from Windows. On macOS, record the installed iPhone 16 Pro simulator runtime, execute the three commands, and capture the four fractions plus any failure attachment names. Until then, the ≤1% visual checkpoint remains pending.

## Fix round 1 — application-content crop and live hosted actions

The snapshot gate no longer compares the 390x844 tab-root canvas. It settles the real `MainTabBarModule()` root, takes the production-routed selected controller, renders only that application-owned view, and normalizes it to 390x728. The native tab bar remains outside this comparison and is covered independently by Task 3.

Manifest schema 2 records the exact source content rectangle for every approved reference and the shared 390x728 comparison size. Android/system chrome is excluded from the reference and mask before normalization: Feed, Services, and document management crop `(x: 0, y: 59, width: 390, height: 732)`; document face crops `(x: 0, y: 59, width: 390, height: 777)`. Rectangles use inclusive origin and exclusive maximum bounds. The generator uses bicubic reference scaling and nearest-neighbor mask scaling, preserving binary mask membership. No Menu or search baseline was added.

Comparator coverage now pins the 3/255 accepted and 4/255 changed boundary; alpha and integer-sRGB-luminance mask thresholds at 127/128; the all-excluded error; oriented-image normalization; exact red/gray/black heatmap pixels; and crop boundary/output-size behavior. All comparison/resource failure paths attach the actual image, plus decoded reference and mask images when available and the diff whenever produced. Missing manifest/reference/mask files remain explicit failures.

Hosted secret acceptance now activates the live editable text, invokes the presented Reset alert action through its accessible button, activates the live editable photo, and cancels through the real `PHPickerViewControllerDelegate` callback. The nonconstructible nonempty `PHPickerResult` success contract remains a separately named handler test. Menu acceptance invokes the presented update confirmation and destructive logout actions through their live accessible buttons. `NativeDemoEditablePhotoView.accessibilityActivate()` routes through its existing production tap behavior only while editable; the alert helper relies on public accessibility label/traits rather than private UIKit class names.

Changed in this round: `DiiaOpenSourceTests/NativeDemoSnapshotTests.swift`, `DiiaOpenSourceTests/Support/NativeDemoPixelDiff.swift`, `DiiaOpenSourceTests/NativeDemoHostedAcceptanceTests.swift`, `DiiaOpenSource/Modules/NativeDemo/Documents/Secret/NativeDemoEditablePhotoView.swift`, the reference manifest, generator, and eight regenerated approved PNG resources, plus this report/checkpoint/progress entry.

Verification evidence:

- Reference generator: exit `0`, generated all four baseline/mask pairs at 390x728. A consecutive-generation SHA-256 comparison exited `0` with `deterministicHashMatches=8/8` before the final top-system-chrome crop correction; the final generator invocation also exited `0`. Final resource audit exited `0`: schema 2, four references, all eight resources decode at 390x728, and every mask sample is binary 0/255.
- Final baseline SHA-256 values: Feed `124CEDE650FDE7AA54372EE950FEBE242D6838BC8C2B4081592DEE6DFA6AC443`; document face `20D4CFFDE4759261361F549A012BC562004F8302F772DCBBA335AD9F12DDD272`; Services `1C3E33C1DB14B503662B8E852ADB308830D454AA391EB899CD3C9769CAE6FF16`; management `6B807611081EF632CDFE33ACDB0FE00A6DF1D6D88101375FDD1E76B8005BD129`.
- Final mask SHA-256 values: Feed `A9BD4D0146B9AFB8893DE14AC4656E8DD9649E2BECF5190D48C5528F42232770`; face `2B1B6ACDE717BD393D027FE8A42B35F44684B379D4C7EAC614918C43C9477210`; Services/management `9289020DBC22F00B7FEE8B6325B0718208B655597450BFBBC1F1A6090F84F07E`.
- Scoped source/resource/PBX audit: exit `0`; Swift braces balanced at comparator 46/46, snapshot 67/67, hosted 54/54, editable photo 16/16; no merge markers/replacement characters; comparator PBX filename has the expected four structural occurrences; `STATIC_AUDIT=PASS`.
- Reattempted dependency resolution, full XCTest, and focused snapshot/hosted/factory XCTest commands. Each exited `1` before resolution, compilation, discovery, rendering, or tests because PowerShell reports `xcodebuild` is not recognized. No simulator run, snapshot fraction, XCTest result, or Apple build result is claimed.

Self-review concern: UIKit's selected-controller geometry, alert accessibility elements, renderer output, fonts, and scale interpolation still require the recorded macOS/iPhone 16 Pro verification. The ≤1% gate is implemented but remains unexecuted on this Windows host.

## Fix round 2 — resize-sensitive crop coverage

The previous 1x4 fixture cropped 1x2 and requested a 1x2 output, so it pinned the inclusive-origin/exclusive-maximum crop but did not exercise normalization resizing. A new mutation-sensitive test calls `NativeDemoPixelDiff.prepareForComparison` directly with a 4x4 literal fixture, crops the center 2x2 pixels at `(1,1)` through exclusive maximum `(3,3)`, requests a 4x4 output, asserts the exact CGImage dimensions, and asserts the literal nearest-neighbor 2x2 color-block mapping. Removing resize yields the wrong dimensions; shifting or treating the maximum as inclusive introduces the black border or wrong colors and fails the byte assertion.

The preparation function was moved under the comparator API as `NativeDemoPixelDiff.prepareForComparison`; its crop/resize behavior is otherwise unchanged. Both crop tests now call that entry point. No application production behavior or reference resource changed.

Evidence:

- RED focused command: `xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoSnapshotTests test` exited `1` before compilation/discovery because PowerShell reports `xcodebuild` is not recognized. A source preflight then exited `1` with the expected evidence that `NativeDemoPixelDiff.prepareForComparison` was absent. This is not XCTest RED evidence.
- Final focused command: the same command exited `1` for the same unavailable-Xcode limitation. No test result is claimed.
- Bounded source audit exited `0`: direct comparator call, differing 2x2 crop/4x4 output, exact 4x4 dimension assertions, literal red/green/blue/white mapping, crop and output-size implementation were all present; snapshot braces were 70/70 and comparator support braces 45/45.

Remaining concern: the byte-level resize assertion must still execute under UIKit on the recorded macOS simulator; Windows can verify source structure but cannot execute the test.
