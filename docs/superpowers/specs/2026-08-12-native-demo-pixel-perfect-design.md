# Native Demo Pixel-Perfect Visual Parity Design

Date: 2026-08-12

## Goal

Transform the existing native UIKit demo so its application content is visually indistinguishable from the reference screenshots in `photo/what should be`, while preserving every native demo behavior already implemented.

The screenshots in `photo/now` document the current incorrect rendering. The reference screenshots are:

- `photo/what should be/IMG_5579.jpg` — Feed
- `photo/what should be/IMG_5580.jpg` — document face
- `photo/what should be/IMG_5581.jpg` — Services
- `photo/what should be/IMG_5585.jpg` — document management page

The red marks covering names, numbers, and photographs are external privacy redactions and are not UI elements.

## Scope boundary

Visual parity applies to the application content between the iOS system bars. The app keeps the real iOS status bar and home indicator; it does not draw fake Android system chrome.

The native demo remains the default launch path. The exact `-UseLegacyIOSFlow` argument continues to restore the original iOS authorization flow. The legacy flow must not inherit demo-only appearance changes.

The removed AndroidParity web runtime remains removed. All work stays in native UIKit and local resources.

## Chosen architecture

Create a dedicated native demo visual layer rather than trying to force the existing general-purpose iOS design-system components into the reference geometry.

The visual layer will provide:

- a single `NativeDemoVisualStyle` source for colors, gradients, fonts, radii, spacing, sizes, and reference-width scaling;
- reusable demo background, card, icon-chip, and tab-bar presentation components;
- deterministic layout rules based on the available width and safe-area bounds;
- demo-only light appearance independent of the device dark-mode setting.

Existing repositories, state stores, presenters, routes, and controllers remain the behavioral source of truth. Visual views receive state and callbacks; they do not duplicate persistence, QR, navigation, editing, or authorization logic.

## Visual coordinate system

The primary acceptance canvas is an iPhone content area at 390×844 points. Geometry is derived from the reference screenshots and expressed as reference constants scaled from the available width.

On other supported iPhone sizes:

- horizontal geometry scales proportionally;
- safe-area insets are respected;
- minimum hit targets remain accessible;
- text may wrap only where the reference allows wrapping;
- cards retain their intended aspect ratios and carousel peeking behavior;
- tab-bar content remains fixed above the home indicator.

The demo uses its bundled e-Ukraine fonts when available and deterministic system-font fallbacks otherwise. Dynamic Type must not silently change the reference screenshot geometry in demo snapshot mode, while accessibility labels and actions remain available.

## Global appearance

- Force light appearance only for the native demo hierarchy.
- Use the pastel blue, mint, yellow, and lilac gradient family visible in the references.
- Use black primary text and reference-appropriate subdued secondary text.
- Replace `.systemBackground` and `.secondarySystemBackground` in demo screens with explicit demo colors so device dark mode cannot produce black screens.
- Use translucent pale cards with the reference opacity and corner radii.
- Keep the bottom tab bar black with four equal items, compact Ukrainian labels, white outline icons, and a visually distinct active state.
- Preserve the real iOS status bar and home indicator.

## Feed

The initial Feed viewport matches `IMG_5579.jpg`:

1. Compact greeting near the top safe area.
2. The `Незламність` card immediately below the greeting.
3. Three compact quick-action tiles.
4. The `ЛІНІЯ ДРОНІВ` banner.
5. The `Що нового?` heading and news content below.

The notification carousel and remaining existing feed sections are not deleted. They move below the reference-critical initial composition so they remain reachable by scrolling without changing the first screenshot.

All items whose Android actions are absent remain no-op. Existing offline and lifecycle protections remain intact.

## Documents

The Documents screen uses the full pastel gradient instead of a black background. It retains horizontal carousel peeking and the native tab bar.

The reference document card matches `IMG_5580.jpg`:

- pale translucent card with the reference width, height, and radius;
- title at the top;
- portrait on the left;
- birth and number blocks on the right;
- ticker band across the card;
- full holder name at the bottom;
- explicit `•••` document action control;
- reference pagination placement below the card.

The QR remains the reverse face of the same card and retains retry/error behavior. The foreign stack control remains a consumed no-op where Android has one actual document. The management page matches `IMG_5585.jpg` with two vertically stacked pale cards for add and reorder actions.

All secret-mode behavior survives the visual rewrite:

- exact shared and original-text override keys;
- exact three editable photo keys and reset behavior;
- stored offsets applied while secret mode is off;
- red edit borders and pan gestures only while it is on;
- all four driver offset groups;
- normal card flipping outside consumed editable controls;
- photo picker, unreadable-image feedback, and QR retry.

## Services and search

The Services screen matches `IMG_5581.jpg`:

- `Сервіси` heading;
- white rounded search pill;
- two-column translucent card grid;
- compact black circular icon chips;
- reference card spacing, height, and text placement;
- pastel gradient visible through cards.

Category icons use matching local Android/native vector resources rather than generic repeated symbols. All 27 categories retain repository order and no-op actions.

The separate search screen uses the same visual language and preserves the current rules:

- focused field;
- no results below two characters;
- case-insensitive results from two characters;
- exact empty message after more than two characters;
- no network access.

## Menu and unreferenced screens

No target screenshot exists for Menu or its child routes. These screens keep their complete current functionality and exact Android-derived copy, routes, confirmations, and state behavior, while adopting the same visual system:

- pastel demo background;
- pale translucent grouped cards;
- compact reference-aligned typography;
- light-only demo appearance;
- consistent icon chips and spacing.

The exact secret labels, Android demo version, settings order/copy, pasteboard feedback, App Store confirmation/failure feedback, safe logout no-op, local stubs, and shared document-order behavior remain unchanged.

## Functional preservation

The visual rewrite must preserve:

- default authentication and PIN bypass;
- exact legacy launch opt-out;
- four native tabs in existing order;
- five documents and management page;
- document flip and fresh QR generation;
- secret-mode text, photo, offset, and persistence semantics;
- document reorder and return refresh;
- Feed and Services offline/no-op semantics;
- Services search thresholds;
- Menu routes, settings, copy, confirmation, feedback, and safe logout;
- accessibility labels, controls, and minimum target sizes;
- zero app-data networking in demo mode;
- absence of `WKWebView` and AndroidParity runtime/resources.

## Error handling

- Missing visual resources use an intentional local placeholder that matches the visual language and is reported by tests.
- QR rendering failure retains its visible retry state without triggering card flip.
- App Store open failure retains native visible feedback.
- Photo picker cancellation changes nothing; unreadable data presents the existing native error.
- Layout must not crash or silently hide controls on smaller supported screens.

## Acceptance and testing

### Visual acceptance

Add deterministic 390×844 snapshot coverage for:

- initial Feed viewport;
- document face;
- document management page;
- Services grid;
- Services search;
- Menu;
- secret-mode document borders.

Snapshots compare only the application content area, excluding real iOS system chrome. The target image difference is at most 1% after matching scale, crop, and color space. Differences in privacy-redacted pixels are excluded from comparison masks.

### Functional regression

Retain and strengthen tests for:

- native default launch and exact legacy argument;
- all four tab routes;
- document face/QR flip and retry gesture exclusion;
- shared secret text and reset alert actions;
- photo selection, cancellation, unreadable-image feedback, and reset;
- persisted offsets while secret mode is off;
- driver offset groups;
- reorder through Documents and Menu settings;
- Services search navigation/focus/boundaries;
- Feed and service no-op actions;
- update success/failure feedback;
- exact logout confirmation and unchanged state;
- recursive absence of AndroidParity and `WKWebView`.

### Verification environments

Windows static validation covers PBX graph integrity, resource presence, XML/JSON parsing, banned references, and screenshot/resource dimensions. Actual compilation, XCTest execution, simulator interaction, and pixel comparison require macOS with Xcode and must not be claimed from Windows evidence.

## Non-goals

- Recreating Android system status/navigation bars.
- Reintroducing the removed web implementation.
- Changing Android source files.
- Removing or weakening demo functionality for visual convenience.
- Redesigning the legacy iOS flow.
- Treating privacy redactions as application visuals.
