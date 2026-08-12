# Native iOS Android Demo Mode Design

## Objective

Turn the existing UIKit application into a native, offline demo that keeps the iOS visual design
while reproducing the behavior and fixtures of the current `android-diia-main` demo. The default
launch bypasses authorization and opens the existing native `MainTabBarViewController`. No product
screen is implemented with `WKWebView`.

## Product boundaries

- UIKit and the existing iOS design system remain the presentation layer.
- `android-diia-main` is authoritative for demo values, available actions, no-op behavior, menu
  copy, QR link construction, document order, and secret-mode persistence semantics.
- All demo content is bundled and network-free.
- The existing authorization/backend flow remains available only through the
  `-UseLegacyIOSFlow` launch argument for comparison.
- The demo contains the four native tabs: feed, documents, services, and menu.
- The native demo must support iOS 15.0, matching the application target.

## Architecture

### Launch and composition

`AppRouter.routeStart()` checks a renamed native demo configuration. Demo mode opens
`MainTabBarModule` directly with `needPincode: false` and marks startup with PIN as finished. The
legacy flag runs the current authorization state machine unchanged.

`MainTabBarPresenter` receives a `DemoModuleFactory` when demo mode is enabled. The factory builds
native tab controllers and repositories. Normal mode continues to construct the existing networked
modules. The current tab bar, background views, icons, and iOS layout remain unchanged.

### Demo data layer

`DemoRepository` owns immutable Android fixtures for:

- the five documents: ID card, foreign passport, taxpayer card, eDocument, and driver licence;
- two feed messages, the invincibility card, three quick actions, the drone banner, six news cards,
  and popular services;
- 27 public-service categories with one demo service each;
- Android menu rows, settings rows, version text, and local stub destinations.

The values are copied from Android `demo_config.json`, `FakeApiDocs`, `FakeApiFeed`,
`FakeApiPublicServices`, and `MenuContentController`. Image and font assets are bundled in the iOS
target. Repositories do not create `URLSession` requests.

### Persistent demo state

`DemoStateStore` uses `UserDefaults` and four independent payloads:

- document order;
- secret-mode enabled state;
- text overrides;
- photo overrides and element offsets.

Secret-mode keys match Android semantics. Full name and birth date use shared keys across all five
documents; other repeated original strings share an override key. Photo overrides are per document
slot. Disabling secret mode does not erase overrides or offsets. Writes are serialized and applied
immediately for edits; document order is saved when leaving the reorder screen.

## Native screens

### Feed

The current native feed visual structure is retained. In demo mode `FeedPresenter` receives a local
provider and never subscribes to reachability or performs refresh requests. Cards whose Android
action is `null` remain no-op. Page indicators follow the current carousel page.

### Documents

A project-local `DemoDocumentsModule` replaces the external network-backed document collection in
demo mode. It is UIKit-only and contains:

- a horizontally paged collection with five documents and one management card;
- native document cards using existing iOS fonts, colors, animations, and controls;
- front/code flip for handled card taps;
- QR generation with the Android document type, document ID, and a new 64-character lowercase hex
  token for every request;
- empty document action sheets where Android fake responses contain no actions;
- an empty add-document sheet;
- a full-screen reorder controller with native drag handling and persistent order.

The foreign-passport badge displays `2`, while tapping its one-item stack immediately returns and
does not leave a sheet visible, matching Android behavior.

### Secret mode

The menu row toggles secret mode using the exact labels
`Секретний режим: увімкнено` and `Секретний режим: вимкнено`.

While enabled:

- tapping any Android-editable label or value opens a native alert titled `Редагувати текст` with
  `Зберегти` and `Скинути` actions;
- tapping an editable photo opens the system image picker;
- long-pressing an editable photo removes only that photo override;
- dragging a registered element stores its cumulative pixel offset;
- editable elements display the Android red edit border.

Stored offsets remain visible after secret mode is disabled. Normal card flipping remains available
outside the editable control that consumed the gesture. There is no global secret-data reset row.

### Services

The native services tab displays all 27 Android categories. The tab search control is a button that
opens a native full-screen search controller titled `Сервіси`. Its field uses the placeholder
`Що шукаєте?`, starts focused, returns no rows for fewer than two characters, filters case
insensitively from two characters, and shows `Не знайдено жодної послуги` for an empty result after
more than two characters. Service actions remain no-op where Android exposes no action.

### Menu and local stubs

The existing native iOS menu styling remains. Demo mode supplies Android rows and behavior:

- notifications and FAQ open empty native screens;
- Diia.Sign, connected devices, and support open local network-free stub screens;
- signing history shows a local unavailable message;
- settings contains document order, PIN, biometric, and notification rows;
- copy device ID writes to `UIPasteboard` and shows native success feedback;
- update requires confirmation before opening the official store page;
- logout uses Android copy but never clears demo state or exits the demo session.

Feed cards, quick actions, popular services, and service cards with absent Android actions remain
safe no-ops.

## Error handling

- Missing bundled demo assets produce a visible native placeholder without a network fallback.
- Invalid persisted payloads are discarded per payload and replaced with defaults; unrelated demo
  state remains intact.
- Image-picker cancellation changes nothing. Unreadable images show a native error message.
- Clipboard and external-URL failures show a native error message.
- QR generation failure keeps the card usable and offers a local retry action.

## Migration from the web prototype

The `AndroidParityModule` route is removed from default launch as soon as the native tab composition
is functional. After all native acceptance tests pass, `AndroidParityModule.swift`, the
`AndroidParityWeb` resource build phase, and the web-only browser verifier are removed from the iOS
target. Android fixture evidence may remain in developer documentation, but no runtime path loads
HTML or JavaScript.

## Testing strategy

- Unit tests cover fixture equality, launch routing, QR URL/token rules, search boundaries,
  document ordering, and every `DemoStateStore` persistence rule.
- Presenter tests assert that demo providers never invoke network clients and that no-op Android
  actions do not navigate.
- View-controller tests cover tab composition, secret text alerts, photo reset, drag persistence,
  reorder, menu stubs, and logout safety.
- Snapshot tests cover the five document fronts, QR backs, management card, reorder screen,
  services/search, feed, menu, and secret-mode borders at a 390-by-844 reference size.
- A final simulator smoke test launches without authentication, traverses all four tabs, edits and
  restores a shared field, replaces and removes a photo, reorders documents, and verifies state
  after relaunch.

## Acceptance criteria

1. Default launch displays the native iOS tab bar without authorization or PIN.
2. Runtime view hierarchy contains no `WKWebView`.
3. All Android demo fixtures and declared native stubs are present and work offline.
4. Five native documents, QR behavior, management card, and reorder behavior match this spec.
5. Secret mode follows the Android key-sharing, reset, photo, drag, and persistence semantics.
6. The legacy iOS authorization/backend route still works with `-UseLegacyIOSFlow`.
7. Unit and view tests pass on macOS/Xcode, and the simulator smoke flow passes on iOS 15.0 or
   newer.
