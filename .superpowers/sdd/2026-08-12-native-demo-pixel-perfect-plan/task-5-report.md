# Task 5 report — Native demo Documents

## Status and changed files

Task 5 is implemented in the shared workspace. No commit or worktree was created because this directory is not a Git root and the task explicitly forbids both.

- `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentVisualLayout.swift` — new single width-scaled geometry source for carousel, face, QR, management, document-action sheet, and order surfaces.
- `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentsViewController.swift` — pastel gradient canvas, full-canvas carousel, reference page control, scaled card layout, management/action presentation.
- `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentCell.swift` — distributes the shared layout to the real face and QR views; flip behavior remains intact.
- `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentFaceView.swift` — recomposed the existing editable text/photo and movable group instances into the reference face; added ticker gradient and a 32-point menu visual inside the required 44-point target.
- `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentCodeView.swift` — scaled 224-point QR geometry, explicit pale card styling, and preserved retry state/action.
- `DiiaOpenSource/Modules/NativeDemo/Documents/NativeDemoDocumentManagementCell.swift` — two real full-card buttons with the required icons/text/callbacks.
- `DiiaOpenSource/Modules/NativeDemo/Documents/Order/NativeDemoDocumentOrderViewController.swift` — demo gradient/card language while retaining custom grip-gated movement and deferred save lifecycle.
- `DiiaOpenSource/Modules/NativeDemo/Documents/Order/NativeDemoDocumentOrderCell.swift` — reference 88-point card row, 24-point grip, and existing VoiceOver actions.
- `DiiaOpenSource/Modules/NativeDemo/Core/NativeDemoRepository.swift` — only the visible default ID-card birth fixture changed to `23.06.2009`.
- `DiiaOpenSourceTests/NativeDemoDocumentsTests.swift` — explicit 390-point carousel/card/face/QR/management/callback/gradient geometry tests.
- `DiiaOpenSourceTests/NativeDemoDocumentOrderTests.swift` — gradient, card, row, and exact grip geometry coverage in addition to the existing reorder regressions.
- `DiiaOpenSourceTests/NativeDemoSecretModeTests.swift` — verifies the recomposed face still hosts the real editable views and applies stored transforms/borders.
- `DiiaOpenSourceTests/NativeDemoRepositoryTests.swift` — exact ID-card fixture assertion updated to `23.06.2009`.
- `DiiaOpenSource.xcodeproj/project.pbxproj` — added the new layout file to the Documents group and application Sources phase.

## Reference geometry and consumption evidence

Every named document metric is produced by `NativeDemoDocumentVisualLayout`; its only scaling path is `NativeDemoVisualStyle.scale(value, for: canvasWidth)`, with a safe 390-point fallback for zero-width pre-layout cells.

| 390-point metric | Value | Production consumer / assertion |
| --- | ---: | --- |
| card | 326×464, radius 20 | compositional group; face/QR surfaces; first frame `(32,119,326,464)` |
| carousel | margin 32, gap 14, top 119 | section insets/spacing; second origin x=372 and 18-point visible peek |
| page control | y=595, height 32 | controller constraints; it follows the card bottom at y=583 |
| face title | x=18, y=26, height 58 | existing editable title inside the existing heading offset group |
| portrait | x=18, y=96, 139×185 | existing `NativeDemoEditablePhotoView` |
| details | x=181, y=96, 127×185 | existing editable birth/number/category fields inside the existing table group |
| ticker | full width, y=305, height 32 | existing ticker group/label with mint-to-cyan layer |
| holder | x=18, y=363, height 77 | existing owner, stack, and menu controls in the existing button offset group |
| menu | 44×44 target; centered 32×32 visual | existing button remains the hit target; exact frames asserted |
| QR | 224×224, centered at `(51,106)` | QR constraints and renderer request size; real image-view frame asserted |
| management | 326×206 and 326×228; y=10/226; gap 10 | two actual `UIButton` cards and callback tests |
| order | horizontal 16, top 8, bottom 24, gap 8, row 88, grip 24 | flow layout and cell constraints; exact grip hit testing asserted |

The arithmetic scan returned exit 0 and confirmed `firstX=32; secondX=372; peek=18; cardBottom=583; managementBottomY=226; qrOrigin=(51,106)`.

## Exhaustive behavior-preservation mapping

| Required behavior | Preservation evidence |
| --- | --- |
| card flip / QR reverse | the original content-view recognizer, 0.45-second native flip, face/code state, and `showCode()` path remain; the cell now only forwards layout |
| Task 1 control exclusion / QR retry | `cardFlipShouldReceiveTouch` still rejects every `UIControl` ancestor before editable handling; the cross-file helper has module visibility; retry remains a real button target and its existing fail-then-retry test still asserts it cannot flip the card |
| QR payload and failure state | the same `NativeDemoQRService.makePayload` and injected renderer are used; only requested size now comes from the shared layout; error, retry, EAN-off, and timer-off states remain |
| text edit/save/reset/cancel | all eight original `NativeDemoEditableTextView` instances are moved, not replaced; controller/store APIs and exact storage-key construction are unchanged |
| shared and label persistence keys | owner remains `text/shared/document/holder_full_name`; birth remains `text/shared/document/holder_birth_date`; duplicate labels still use `text/<originalText>` |
| photos | the existing `NativeDemoEditablePhotoView` remains; exactly the three pre-existing editable document photo keys remain; reset, cancellation, unreadable-result error, sampling, and base64 paths are unchanged and retained in focused tests |
| offsets | existing views are reused as targets; persisted transforms stay applied while secret mode is off, while border/pan activation remains secret-only |
| driver groups | the same four populated containers and exact keys remain: `heading`, `table2col`, `ticker`, and `button`; the ticker subclass still derives from the same offset-group type |
| stack and document menu | existing UIControls and callbacks remain; stack is intentionally wired to the existing no-op closure and does not present a persistent sheet; menu still presents the native empty action sheet |
| management Add/Reorder | both surfaces are actual buttons; Add invokes the existing empty page-sheet route and Reorder invokes the real native order controller |
| reorder drag | system collection dragging remains disabled; the custom long press can begin interactive movement only when `isGripHit` is true, and hit testing remains exact to the 24-point grip frame |
| reorder accessibility | cells remain accessible buttons with the same conditional move-up/move-down `UIAccessibilityCustomAction` callbacks and post-move focus refresh |
| deferred persistence / return refresh | movement only mutates the controller array; `onSave` remains guarded by changed IDs and is invoked on close, disappearance, or resign-active; the Documents controller refreshes the stored order on appearance without replacing its current page |
| visual/runtime constraints | Documents and order explicitly force light appearance, use `NativeDemoGradientView`, translucent explicit card colors, and clear collection backgrounds; no `WKWebView`, AndroidParity, `URLSession`, or data-task marker exists in the scoped implementation; legacy routing was not edited |

## Fixture change

`NativeDemoRepository` now exposes `23.06.2009` only for the `id-card` default, matching the visible reference. The exact repository test was updated accordingly. Other document dates were not changed, and `NativeDemoStateStore.textKey(document:field:)` still maps every birth edit to `text/shared/document/holder_birth_date`, so an existing shared override continues to win without migration.

## Commands and exact results

1. RED focused attempt before production changes:
   `xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoDocumentsTests -only-testing:DiiaOpenSourceTests/NativeDemoDocumentOrderTests -only-testing:DiiaOpenSourceTests/NativeDemoSecretModeTests -only-testing:DiiaOpenSourceTests/NativeDemoRepositoryTests test`
   — exit 1, PowerShell `CommandNotFoundException`: `xcodebuild` is unavailable.
2. Final complete focused attempt:
   `xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoDocumentsTests -only-testing:DiiaOpenSourceTests/NativeDemoQRServiceTests -only-testing:DiiaOpenSourceTests/NativeDemoSecretModeTests -only-testing:DiiaOpenSourceTests/NativeDemoDocumentOrderTests -only-testing:DiiaOpenSourceTests/NativeDemoStateStoreTests -only-testing:DiiaOpenSourceTests/NativeDemoRepositoryTests -only-testing:DiiaOpenSourceTests/NativeDemoHostedAcceptanceTests -only-testing:DiiaOpenSourceTests/NativeDemoSnapshotTests -only-testing:DiiaOpenSourceTests/NativeDemoMenuTests test`
   — exit 1, PowerShell `CommandNotFoundException`: `xcodebuild` is unavailable.
3. Toolchain availability scan for `xcodebuild`, `swift`, `swiftc`, `plutil`, and `ruby` — exit 0; all five are unavailable on this Windows host.
4. Scoped source/behavior invariant script — exit 0; 19/19 checks passed for metric scaling/values, gradients/light mode, UIControl flip exclusion, retry, stack/menu/management wiring, persistence keys, three photo keys, four driver groups, secret regressions, grip gating, VoiceOver actions, deferred persistence, fixture, and native/network-free scope.
5. Geometry arithmetic script — first draft exit 1 because Windows PowerShell lacked `System.Drawing.RectangleF`; corrected scalar-only script exit 0 with all five relationships true.
6. Modified Swift delimiter-balance scan — exit 0; `{}`, `()`, and `[]` counts balance in all 12 implementation/test files checked.
7. PBX object/reference integrity script — exit 0; all 702 unique 24-character IDs resolve, top-level object definitions are unique, each new object is defined once, the file appears once in Documents and once in application Sources, and its disk path exists.
8. Application/test deployment-target scan — exit 0; Debug/Release configurations for `DiiaOpenSource` and `DiiaOpenSourceTests` remain exactly iOS 15.0.
9. Screen-specific numeric-constraint scan — exit 0; no geometry literals remain in document templates/controllers/order cells; only pre-existing secret-edit border radii and the flip duration remain outside the layout unit.
10. Layout-consumption scan — exit 0; all 67 named metrics are consumed by production, except the three intentionally derived frame/peek evidence properties consumed by tests.

## PBX integrity

`A1D500000000000000000001` is the unique `PBXBuildFile`; `A1D500000000000000000002` is the unique `PBXFileReference`. The reference is in the existing Documents group, the build file is in the existing application `PBXSourcesBuildPhase`, the path resolves, and the exhaustive object scan found no unresolved or duplicate top-level IDs. No test-file PBX additions were necessary because the modified tests were already members of the test target.

## Self-review and concerns

- Review found and fixed one compile-risk issue before handoff: the pre-existing `UIView.hasAncestor` helper was file-private while `NativeDemoDocumentCell` calls it from another file; it is now module-internal, preserving the Task 1 UIControl exclusion.
- Review also moved management title fonts into `UIButton.Configuration.titleTextAttributesTransformer`, avoiding configuration-driven title styling overriding `titleLabel.font`.
- Existing editable instances, exact persistence keys, action closures, state transitions, and lifecycle save gates were preserved; changes are visual composition and the one explicitly authorized fixture value.
- This Windows host cannot compile UIKit or execute Apple tests. Therefore this report does **not** claim Xcode build, XCTest, simulator, snapshot, masked-diff, or ≤1% pixel success. A macOS/Xcode run of the exact final command plus the 390×844 masked comparison remains required.

## Fix round 1

### Accessibility and compile-risk changes

- `NativeDemoDocumentCell` no longer marks either the cell or `contentView` as a single accessibility element. `contentView` remains a non-grouping accessibility container, so VoiceOver can traverse the real editable text/photo views, stack/menu buttons, and visible QR retry button independently.
- A dedicated, clear, full-card sibling accessibility element (`nativeDemo.document.flip`) sits behind the real face/QR views. It has the `.button` trait, the normalized document title as its label, the visible side as its value, a side-specific action hint, and invokes the same native `flip()` path from `accessibilityActivate()`. It is not an ancestor of the nested controls and therefore does not collapse them.
- Three regression tests cover: reachable face editables/stack/menu; card flip label/value/hint and real activation; and independent flip/retry reachability on a failing QR reverse face. The visible-element helper models UIKit container traversal by stopping at accessibility elements and excluding hidden branches.
- `NativeDemoDocumentOrderTests.swift` now explicitly imports UIKit before using `UIWindow`, `CGRect`, `UICollectionView`, `UIApplication`, and related UIKit types.

### Commands and exact results

1. RED focused attempt after adding the accessibility contracts and UIKit import, before changing `NativeDemoDocumentCell`:
   `xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoDocumentsTests -only-testing:DiiaOpenSourceTests/NativeDemoQRServiceTests -only-testing:DiiaOpenSourceTests/NativeDemoSecretModeTests -only-testing:DiiaOpenSourceTests/NativeDemoDocumentOrderTests test`
   — exit 1, PowerShell `CommandNotFoundException`: `xcodebuild` is unavailable, so the new XCTest contracts could not be executed on this host.
2. Final focused attempt after the implementation, using the same command — exit 1, PowerShell `CommandNotFoundException` for the same absent `xcodebuild` executable. No build, XCTest, or simulator success is claimed.
3. Scoped accessibility/test-source script — exit 0; 14/14 checks passed for the two non-element containers, non-grouping children, stable full-card flip element, activation callback, normalized label, dynamic side value/hint, face and QR regression assertions, explicit UIKit import before its first UIKit type, and both test files' Sources membership.
4. PBX reference/source-phase script — exit 0; all 702 unique IDs resolve, top-level IDs are unique, the shared layout remains in application Sources, and Documents/Order tests remain in test Sources.
5. Changed-file delimiter scan — exit 0; `{}`, `()`, and `[]` balance in `NativeDemoDocumentCell.swift`, `NativeDemoDocumentsTests.swift`, and `NativeDemoDocumentOrderTests.swift`.

### Fix-round self-review and concerns

- The dedicated flip element preserves a card-wide accessible activation without becoming an ancestor or parent accessibility element; the existing touch recognizer and Task 1 `UIControl` exclusion were not changed.
- Hidden face/QR branches are excluded while the always-available flip element and controls from the visible branch remain separate. QR retry remains a real `UIButton` and uses its unchanged renderer retry callback.
- No PBX edit was needed for this round because all three modified Swift files were already in their correct source phases. No commit or worktree was created.
- The remaining concern is environmental: actual VoiceOver traversal, UIKit compilation, focused XCTest execution, simulator behavior, and visual comparison require macOS/Xcode and are not claimed from these Windows static checks.
