# Task 9: Final static audit, smoke QA, and handoff

## Global constraints

- Visual authority is `photo/what should be`; `photo/now` is the incorrect current result.
- Preserve the real iOS status bar and home indicator; do not draw Android system chrome.
- Privacy-redaction marks in reference images are not UI and must be masked from comparison.
- Native UIKit only; do not reintroduce AndroidParity HTML/CSS/JS or `WKWebView` runtime.
- Default launch remains the offline native demo with auth and PIN bypass.
- Exact `-UseLegacyIOSFlow` continues to restore the original iOS flow and styling.
- The demo remains light regardless of system dark mode; legacy appearance is unchanged.
- Preserve QR/flip/retry, secret text/photo/offset behavior, reorder, search, Menu actions, safe logout, and accessibility.
- Demo app-data paths remain network-free and authentication-free.
- Application and test deployment targets remain iOS 15.0.
- Primary visual canvas is 390×844 points; masked application-content diff must be at most 1%.
- Windows evidence must not be described as Xcode, XCTest, simulator, or snapshot success.

## Files

- Modify: `README.md`
- Modify: `docs/superpowers/checkpoints/native-demo-final-verification.md`

## Step 1: Run Windows-safe static validation

Validate:

- PBX duplicate/unresolved IDs and app/test/resource membership;
- existence and signatures of every referenced Swift/image/vector/baseline/mask;
- plist/storyboard/xib/xcscheme XML and all JSON;
- app/test target iOS 15.0;
- no merge markers;
- no AndroidParity web files/references;
- no `WKWebView`, `URLSession`, API, or auth references in NativeDemo production sources;
- exact legacy flag and four-tab order;
- explicit demo light appearance and absence of system dynamic background colors in demo visual files.

## Step 2: Run simulator smoke QA on macOS

Verify default bypass, all four tabs, initial Feed composition, all five document faces and QR sides, management Add/Reorder, secret text/photo/offset behavior, service search boundaries, Menu routes, safe logout, relaunch persistence, dark-mode resistance, and `-UseLegacyIOSFlow`.

## Step 3: Compare screenshots manually

Inspect actual/reference/diff attachments for Feed, document face, management, Services, search, Menu, and secret borders. Confirm privacy redactions and system chrome are excluded rather than painted into the app.

## Step 4: Update documentation

Document the native pixel-perfect demo, reference screenshot location, snapshot command, 1% threshold, real iOS system-chrome boundary, and legacy argument in `README.md` and the final checkpoint.

## Step 5: Final review gate

Request a whole-feature code review covering plan alignment, visual evidence, functional preservation, legacy isolation, offline guarantees, PBX/resources, and test quality. Do not declare completion while any Critical/Important issue or unexecuted required macOS gate remains.
