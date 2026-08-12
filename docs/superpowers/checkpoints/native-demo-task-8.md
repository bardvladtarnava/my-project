# Native demo task 8 checkpoint

## Scope

Replaced only the demo Services placeholder. Feed remains the native Feed
module, Documents remains the native documents module, and Menu remains its
placeholder.

## Implementation

- `NativeDemoServicesModule` creates a UIKit services controller from the
  offline `NativeDemoRepositoryProtocol` snapshot. It displays all 27 Android
  categories in their `sortOrder` with a single hidden `Усі послуги` tab model.
- The main screen uses a two-column native collection grid. Its search control
  is a button; category selections intentionally return no action.
- The button presents a full-screen native search controller titled `Сервіси`.
  It has a visible native back control, an initially focused
  `UISearchTextField` with placeholder `Що шукаєте?`, and a white rounded list.
- Search returns no rows below two characters, uses
  `localizedCaseInsensitiveContains` from two characters, and shows
  `Не знайдено жодної послуги` only for an empty result when the query has more
  than two characters. Result selection is intentionally a no-op.
- The services controllers accept no API, network, or action-routing client;
  tests use a repository that traps any access outside `serviceCategories`.

## Tests added first

`NativeDemoServicesTests` covers the complete 27-category Android order,
hidden one-tab model, button navigation, full-screen search title, placeholder,
two-character boundary (including exactly two), Ukrainian case-insensitive
matching, empty-state boundary, no-op category/result actions, offline-only
repository access, and first-responder intent. `NativeDemoModuleFactoryTests`
now asserts the concrete services controller while retaining recursive WebKit
and Android-parity rejection.

## Verification

Focused XCTest was attempted before implementation and after implementation:

```powershell
xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 16 Pro' -only-testing:DiiaOpenSourceTests/NativeDemoServicesTests -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests test
```

Both attempts exited `1` before test discovery because this Windows host does
not provide `xcodebuild`:

```text
xcodebuild : The term 'xcodebuild' is not recognized as the name of a cmdlet,
function, script file, or operable program.
```

Static PBX/source validation exited `0`:

```text
PBXDefinitions            : 662
DuplicatePBXDefinitions   : 0
UnresolvedPBXReferences   : 0
RequiredFilesPresent      : 4/4
AppSourceMembership       : True
TestSourceMembership      : True
FactoryUsesNativeServices : True
UsesLocalizedSearch       : True
UsesNoNetworkClient       : True
SearchHasFocusIntent      : True
```

## Remaining verification

Run the focused XCTest command and inspect the Services flow on macOS/Xcode.
No simulator screenshots were produced on this Windows host.

## Fix round 1

The category-card root cause was a shared `square.grid.2x2` symbol that ignored
each category's iOS image code. `NativeDemoServiceIconCatalog` now contains an
explicit offline mapping for all 27 category IDs. The real card receives the
mapped code and resolves it with the existing `DSImageNameResolver`, matching
the established `PublicServiceCategoryViewModel` / `PublicServiceShortCollectionCell`
path; unknown IDs fall back to the existing `DS_placeholder` asset.

`NativeDemoServicesTests.testCategoryCardsUseTheirMappedDesignSystemAssets`
verifies a real card's `armyHelp` code and `DS_armyHelp` resolved asset name,
then asserts that every repository category has its mapped code. The focused
XCTest command was reattempted and exited `1` before discovery because
`xcodebuild` is unavailable on this Windows host (the exact output is recorded
in the Task 8 report). Static validation exited `0`: 662 PBX definitions, zero
duplicate/unresolved references, 27 mapping entries, resolver-backed card
configuration, no shared grid symbol, mapped-card test coverage, and no network
client.

## Fix round 2

The prior code mapping used category IDs such as `armyHelp`, but the iOS
resolver constructs `DS_<code>` and no `DS_armyHelp` asset exists. Those cards
would all have used `DS_placeholder`. The correction maps every category to one
of the six actual bundled non-placeholder DS assets: `stack` (army,
invincibility, veteran sport, residence, IDP, eHouse), `copy` (Diia.Card,
cashback, registry, state help, business, deposits, insurance), `certificates`
(bonds, marriage, court, certificates, veteran registry, voucher), `drag`
(drone line/restoration), `ellipseArrowRight` (driver/unemployment), or
`ellipseKebab` (enemy bot/survey/enforcement/entertainment).

Cards now call the resolver with a nil placeholder, so a missing asset is
visible as a missing image rather than silently changing to `DS_placeholder`.
The focused test iterates all 27 mappings and requires a non-placeholder,
non-nil resolver image and a non-nil real-card image, plus the six-code variety
set. The focused `xcodebuild` attempt again exited `1` before discovery because
Windows has no `xcodebuild`; the report records exact output. Static
PBX/source/asset validation exited `0` with all six asset files present,
27 mapping entries, no fallback, and zero duplicate/unresolved PBX references.
