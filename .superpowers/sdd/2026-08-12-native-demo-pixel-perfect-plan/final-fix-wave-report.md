# Final whole-feature fix wave report — 2026-08-12

## Status

**IMPLEMENTED AND WINDOWS-STATIC CLEAN; REQUIRED MACOS VERIFICATION REMAINS PENDING.** All five findings in `final-fix-wave-brief.md` are addressed in production and test source without changing the masked `0.01` threshold, the `3/255` per-channel tolerance, offline behavior, or legacy isolation. No Git commit, branch, worktree, or SHA exists because the shared workspace has no Git root.

No approved image was invented. The strict comparator still has exactly four source-backed states: Feed, document face, Services, and document management. Services search, Menu, and secret borders are explicitly hosted/manual-only and emit deterministic always-kept attachments for macOS inspection.

## Finding-by-finding changes

1. **Actual/reference coordinate transform.** `NativeDemoSnapshotTransform` now expresses the two transforms explicitly. The actual path reads the laid-out selected controller's `safeAreaInsets`, crops from its safe/status top through the exclusive bottom/tab boundary, and normalizes to `390x728`. The reference path validates and retains each manifest `referenceContentRect`, including exclusive maxima at the source edge. Tests pin actual math (`390x728`, top `59` -> `(0,59,390,669)`), reference math, an exact exclusive maximum, an out-of-bounds maximum, crop semantics, and resize to a different output size.
2. **Services placeholder.** The live search field and exact assertion now use `Що шукаєте?`.
3. **QR presentation semantics.** Configuration stores the document/service but spends no token. Each face-to-QR transition calls `presentQRCode()`, generates a fresh lowercase 64-hex token, and renders. Retry calls the renderer with the current payload. The capture test proves no configuration render, retry equality, and separate-presentation inequality.
4. **Feed artwork.** Scanner, military-bond/trident, offline, invincibility motifs, and the generic local placeholder use deterministic CoreGraphics/UIKit artwork. The three known IDs have explicit distinct mappings with no known-ID fallback to SF Symbols. The motif uses fixed white/blue/yellow/green RGBA colors and no literal glyph row or dynamic blue. Tests cover mapping, distinct PNG output, exact fixed RGBA values, light/dark equality, and expected motif pixels. Feed actions remain inert.
5. **Minimum targets.** The foreign-stack control is at least `44x44` while its black badge remains reference-sized (`32x32` at 390). Services main/search fields retain `342x42` visuals at 390 while their touch and accessibility bounds expand to at least 44 points. Tests cover 390 and 320 widths, visual dimensions, expanded point inclusion, and accessibility frames.

## Files changed in this wave

- Production: `NativeDemoFeedViews.swift`, `NativeDemoDocumentVisualLayout.swift`, `NativeDemoDocumentFaceView.swift`, `NativeDemoDocumentCodeView.swift`, `NativeDemoDocumentCell.swift`, `NativeDemoServicesViewController.swift`, and `NativeDemoServiceSearchViewController.swift`.
- Tests/support: `NativeDemoPixelDiff.swift`, `NativeDemoSnapshotTests.swift`, `NativeDemoFeedTests.swift`, `NativeDemoDocumentsTests.swift`, `NativeDemoQRServiceTests.swift`, and `NativeDemoServicesTests.swift`.
- Contract/evidence: `README.md`, this report, the Task 9 report, Task 9 checkpoint, final-verification checkpoint, and progress ledger.
- PBX/resources: no new source or resource file was required, so `project.pbxproj` was intentionally not edited. The baseline generator rewrote its outputs deterministically; all eight before/after SHA-256 values were identical.

## Test-first and Apple command evidence

The focused assertions were added before the production fixes. The RED source preflight found the missing transform/presentation/hit-area/artwork APIs and the old placeholder. The focused Apple command could not progress to compilation or discovery because this Windows host has no `xcodebuild`; this is host-blocker evidence, not an XCTest RED result.

The final focused command selected `NativeDemoSnapshotTests`, `NativeDemoServicesTests`, `NativeDemoQRServiceTests`, `NativeDemoFeedTests`, and `NativeDemoDocumentsTests`. The full `DiiaOpenSource` test command was also attempted. Both exited `1` at the explicit tool lookup with `xcodebuild unavailable`; package resolution, Swift compilation, XCTest discovery/execution, Simulator rendering, and pixel fractions did not occur. `swift`, `swiftc`, and `swiftlint` are also absent.

## Windows-safe verification

- All 255 Swift files are nonempty strict UTF-8 and pass a comment/string-aware delimiter stack; zero merge markers.
- PBX: 713 top-level objects, zero duplicate IDs, zero unresolved 24-hex references, balanced delimiters, and zero membership-occurrence mismatches across all 13 changed Swift/test files.
- Reference generator exited `0`; manifest schema 2 remains exactly `feed`, `document-face`, `services`, `document-management`; canvas `390x844`, output `390x728`; eight valid `390x728` PNGs; zero changed hashes and zero resource errors.
- NativeDemo dynamic semantic color assignment scan: zero hits. Feed known-artwork scan: zero `quickActionSymbolName`, literal `●`/`⚡`/`♜`, or `.systemBlue` hits.
- NativeDemo network/web/auth/Android-parity scan: zero runtime primitive hits and zero HTML/CSS/JavaScript files.
- Final-fix source contract audit: 27/27 required implementation/test/doc seams found. Test source now contains 127 XCTest methods.

## Acceptance contract and residual concerns

The unchanged strict `changedFraction <= 0.01` gate applies only to Feed, document face, Services, and document management. Services search, Menu, and secret-border states are covered by hosted functional assertions plus `services-search-manual.png`, `menu-manual.png`, and `secret-borders-manual.png`; they require manual macOS inspection because the user supplied no approved baselines.

Remaining concerns are entirely Apple-runtime evidence: compile the Swift/UIKit changes, run focused and full XCTest on the selected Xcode/iOS Simulator runtime, capture the four fractions (each must be at most 1%), inspect any failure attachments, and inspect the three manual-only attachments. In particular, actual safe-area values, CoreGraphics/UIKit rendering, accessibility-frame screen conversion, font/runtime layout, and QR flip timing cannot be executed on Windows.

## Foreign-stack ancestor hit-test correction — 2026-08-12

The initial 44-point stack frame still crossed 12 points above `bottomButtonGroup.bounds`, so normal ancestor hit-test traversal could discard that upper strip. The correction expands the holder group upward by `stackHitTarget - stackButtonSize` and increases its height by the same amount. The button is now top-pinned wholly inside the holder; the owner and 32-point badge receive the matching inset, preserving all absolute visual geometry. At 390 points the group is `y=351...440`, the live target is `y=351...395`, and the visual remains exactly `y=363...395` (`32x32`).

`NativeDemoDocumentsTests` now hosts the cell in a real window, confirms the button frame is contained by its superview, probes a point six points into the formerly clipped strip through `faceView.hitTest`, and asserts the returned view is `stackButton`. It also asserts button/accessibility dimensions are at least `44x44`, tests both 390 and 320 widths, and retains the exact 390-point visual/frame assertions.

The focused Documents XCTest command was attempted after the correction and exited `1` before compilation/discovery because `xcodebuild` is unavailable on Windows. The three changed files passed scoped UTF-8/delimiter, merge-marker, PBX-membership, source-contract, and exact 390-point layout-math checks. No PBX edit, commit, branch, or worktree was made. macOS compilation and the runtime hit-test assertion remain pending.
