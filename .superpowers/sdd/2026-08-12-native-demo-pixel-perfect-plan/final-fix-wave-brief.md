# Final whole-feature fix wave

## Binding constraints

- Preserve every approved native demo behavior and legacy isolation.
- Do not fabricate baselines for screens not supplied by the user. The approved pixel comparator has exactly four source-backed states: Feed, document face, Services, document management. Services search, Menu, and secret borders require hosted functional assertions plus attachments/manual macOS review.
- Keep the 1% threshold and 3/255 tolerance unchanged.
- Native UIKit/local resources only; no network/web/auth runtime.
- No Xcode success claims on Windows.

## Findings to fix

### 1. Comparator actual/reference coordinate transform (Critical)

The selected controller's view is 390×728, but reference normalization crops from the full 390×844 coordinate space starting at y=59. Rendering the entire selected-controller bounds preserves its safe-area top inside the pixels and does not share the same transform. Define and test one explicit transform:

- Actual: crop the selected controller from its real safe-area/status top to its bottom/tab boundary, then normalize to 390×728.
- Reference/mask: retain each manifest `referenceContentRect` from the corresponding safe/status top to its source bottom/tab boundary, normalize to 390×728.
- Use actual safe-area geometry from the hosted selected controller after layout, not a hidden mismatch or threshold increase.
- Add mutation-sensitive tests for actual crop math, reference crop math, exclusive max, and different input/output sizes.

### 2. Exact search placeholder (Important)

Restore the preserved approved Services search placeholder to `Що шукаєте?` and update exact tests.

### 3. Fresh QR token on every new QR presentation (Important)

Store the configured document/service in `NativeDemoDocumentCodeView`. Add a method that generates a new payload and renders it whenever the card transitions from face to QR. Retry after a render failure must reuse that current payload. Add a renderer-capture test proving two separate QR presentations have different lowercase 64-hex tokens and a retry retains its payload.

### 4. Feed reference icons/artwork (Important)

Replace the three known quick-action SF Symbol substitutions and the literal `● ⚡ ♜`/dynamic-blue invincibility row with deterministic native local vector/CoreGraphics views matching scanner, trident/bond, offline, and the colored invincibility motifs from the approved reference. Known IDs must have explicit distinct renderers; no generic known-ID fallback. Add tests for mapping/distinctness/fixed palette and no dynamic semantic colors. Keep all actions inert/offline.

### 5. Minimum hit targets (Important)

Preserve reference visual dimensions while ensuring at least 44×44 interaction/accessibility targets:

- Foreign-stack visual may remain 32×32, but its button/hit target must be ≥44×44.
- Services search visual pill remains 342×42 at 390pt, but touch/accessibility hit testing must be at least 44pt tall and must not shrink below 44 on narrower supported widths.
- Add tests at 390pt and a smaller supported width.

## Acceptance-contract clarification

Ensure README/checkpoint/tests explicitly state:

- strict ≤1% masked assertions: Feed, document face, Services, document management only (the four supplied references);
- Services search, Menu, and secret-border states: hosted functional checks, deterministic attachments, and required manual macOS inspection because no approved baselines exist.

## Verification

- Attempt focused affected XCTest and full command; record unavailable `xcodebuild` honestly.
- Run bounded static delimiter/PBX/resource/dynamic-color/network checks.
- Append a final-fix-wave section to `task-9-report.md`, checkpoint, and progress ledger.
