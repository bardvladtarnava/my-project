# Task 7 report — dedicated native demo Menu and themed local routes

## Status

Task 7 is implemented in the shared Windows workspace. The demo Menu now uses a dedicated code-built `NativeDemoMenuViewController`; `MenuViewController` is again legacy-only. The demo Menu, settings, stubs, and already-existing document-order route explicitly use the light pastel visual system. Existing presenter behavior remains the action authority.

No Git commit or worktree was created because this workspace has no Git root and the task explicitly forbids worktrees. Xcode, XCTest, an iOS Simulator, and the Swift toolchain are unavailable on this host, so this report makes no build, XCTest, simulator, snapshot, or pixel-diff success claim.

## Changed files

- `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoMenuViewController.swift` — new dedicated UIKit Menu surface implementing `NativeDemoMenuView`; owns gradient/header/version, grouped sections, footer controls, action presentation, and accessibility.
- `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoMenuSectionView.swift` — new translucent card section with ordered accessible row buttons and one-physical-pixel separators.
- `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoMenuModule.swift` — now constructs and attaches the presenter to `NativeDemoMenuViewController`; no storyboard instantiation remains in the demo module.
- `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoSettingsViewController.swift` — explicit light style, gradient, transparent navigation styling, pastel table cells, stable accessibility IDs, local biometric switch, and light full-screen order route.
- `DiiaOpenSource/Modules/NativeDemo/Menu/NativeDemoStubViewController.swift` — explicit light style, gradient, transparent navigation styling, accessible close control, and an optional translucent local-message card.
- `DiiaOpenSource/Modules/Menu/Main/MenuViewController.swift` — removed only demo refresh/render/action/version/logout branches; retained storyboard outlets, legacy lists, version, logout, and policy behavior.
- `DiiaOpenSourceTests/NativeDemoMenuTests.swift` — dedicated-controller/light-gradient/exact-row/dispatch/section/accessibility/child-theme/policy tests; demo controller helper now exercises the new surface; existing presenter/action tests remain.
- `DiiaOpenSourceTests/NativeDemoModuleFactoryTests.swift` — factory/routed Menu expectations now require `NativeDemoMenuViewController`; added legacy `MenuModule` isolation assertion.
- `DiiaOpenSource.xcodeproj/project.pbxproj` — exact application group and Sources membership for the two new Swift files.
- `.superpowers/sdd/2026-08-12-native-demo-pixel-perfect-plan/task-7-report.md` — this report.

`NativeDemoMenuPresenter.swift`, `NativeDemoRepository.swift`, `MenuModule.swift`, and `MenuPresenter.swift` were inspected but not changed. Their behavior/data remains the source of truth.

## Demo composition and visual contract

The new controller is native UIKit only. It explicitly sets `overrideUserInterfaceStyle` to `NativeDemoVisualStyle.interfaceStyle` (`.light`) and places `NativeDemoGradientView` behind a vertically scrolling composition. At the 390-point reference width it uses 24-point side margins, a compact 32-point `Меню` header, exact `Версія Дії: 4.25.4.3` detail, 12-point gaps between sections, 20-point card radii, 50-point minimum row targets, one-physical-pixel inset separators, a 52-point minimum logout action, and an underlined policy action.

Every row is a real `UIButton` with an exact title, `.button` accessibility trait, and stable `nativeDemo.menu.row.<id>` identifier. Section, scroll, title, version, logout, and policy identifiers are also stable. A secret-mode selection travels through `NativeDemoMenuPresenter.select(routeString:)`; its `.reloadMenu` callback is followed by the presenter's existing re-render, so the visible label refreshes from `вимкнено` to `увімкнено` without duplicating state logic in the view.

## Exact Menu row and action mapping

| Order | Section | ID / route | Exact visible title | Preserved result |
| ---: | --- | --- | --- | --- |
| 1 | `personal` | `notifications` | `Повідомлення` | Full-screen local empty stub |
| 2 | `signing` | `diia-sign` | `Дія.Підпис` | Full-screen local unavailable stub |
| 3 | `signing` | `signing-history` | `Історія підписань` | Local informational alert |
| 4 | `settings` | `settings` | `Налаштування` | Full-screen themed settings navigation controller |
| 5 | `settings` | `update` | `Оновити застосунок` | Accessible cancel/confirm alert; confirm uses the injected opener; failure reports a local alert |
| 6 | `settings` | `devices` | `Підключені пристрої` | Full-screen local unavailable stub |
| 7 | `settings` | `secret-mode` | `Секретний режим: вимкнено/увімкнено` | Toggles only `NativeDemoStateStore`, returns `.reloadMenu`, and refreshes the row label |
| 8 | `support` | `support` | `Служба підтримки` | Full-screen local unavailable stub |
| 9 | `support` | `copy-device-id` | `Копіювати номер пристрою` | Uses the injected pasteboard writer and reports exact success or failure text |
| 10 | `support` | `faq` | `Питання та відповіді` | Full-screen local empty stub |
| Footer | — | `logout` | `Вийти` | Exact two-action destructive confirmation; confirm calls the deliberate demo no-op and preserves state |
| Footer | — | `app-policy` | `Повідомлення про обробку персональних даних` | Local offline policy message; no network navigation |

The repository section order is exactly `personal`, `signing`, `settings`, `support`. The static action-map audit found all 10 rows, all 11 `NativeDemoMenuRoute` switch cases, version `4.25.4.3`, logout, and policy in their required order.

## Settings and local-route behavior

Settings retains the exact Android order:

1. `Змінити порядок документів` — presents the existing full-screen `NativeDemoDocumentOrderViewController`, which shares and saves the same state-store order.
2. `Змінити код для входу` — safe local unavailable message.
3. `Налаштувати сповіщення` — safe local unavailable message.
4. `Біометрична авторизація` — local in-memory switch only.

Settings and stub controllers both force light appearance, consume `NativeDemoGradientView`, use black-on-pastel content, and retain the existing `Закрити` accessibility label and callback-or-dismiss behavior. Their modal navigation controllers also force light full-screen presentation. The document-order controller already forced `NativeDemoVisualStyle.interfaceStyle` and used the shared gradient; the settings route now also forces its navigation container light.

The scoped demo Menu directory contains no `URLSession`, `WKWebView`, `ServicesProvider`, `authService`, or `CommunicationHelper` dependency. The only external opening behavior is the existing explicit App Store update confirmation in the presenter.

## Legacy isolation

`MenuModule` still calls `MenuViewController.storyboardInstantiate()`. `MenuViewController` has zero `NativeDemo` references and continues to:

- configure the storyboard `TopNavigationBigView` with `AppConstants.App.appVersion`;
- render the lists supplied by the unchanged `MenuPresenter`;
- show the original `CustomAlertModule` logout dialog and call `presenter.logout()`;
- invoke `presenter.showPersonalDataMessage()` from the original privacy label gesture.

The unchanged legacy presenter still routes logout through `ServicesProvider.shared.authService.logout()` and policy through `CommunicationHelper.url`. The removed code was limited to the demo-only `viewWillAppear` refresh, demo logout branch, `NativeDemoMenuView` conformance/action presentation, and demo-specific version override.

## PBX integrity

The two new files have one file reference, one Menu-group membership, one application build-file object, and one application Sources-phase membership each:

| File | Build-file ID / occurrences | File-reference ID / occurrences |
| --- | --- | --- |
| `NativeDemoMenuViewController.swift` | `A1500000000000000000000C` / 2 | `A1500000000000000000000E` / 3 |
| `NativeDemoMenuSectionView.swift` | `A1500000000000000000000D` / 2 | `A1500000000000000000000F` / 3 |

The corrected exhaustive scan found 710 top-level PBX object definitions, 710 unique referenced IDs, zero duplicate definitions, zero unresolved IDs, balanced braces `732/732`, and balanced parentheses `147/147`. Debug/Release application and test configuration IDs remain at iOS 15.0.

The first PBX diagnostic used a deliberately broad indentation regex and exited 1 because it misclassified two nested `TargetAttributes` dictionary keys as duplicate top-level objects. No project defect was found. Restricting the definition regex to the PBX file's two-tab top-level object indentation produced the clean result above.

## Commands and exact results

1. RED focused Apple test attempt before production implementation:

   ```powershell
   xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoMenuTests -only-testing:DiiaOpenSourceTests/NativeDemoModuleFactoryTests test
   ```

   Exit 1. PowerShell reported that `xcodebuild` is not recognized. This established only the host limitation, not an XCTest failure.

2. RED production-file preflight before implementation:

   ```powershell
   $expected = @('DiiaOpenSource\Modules\NativeDemo\Menu\NativeDemoMenuViewController.swift','DiiaOpenSource\Modules\NativeDemo\Menu\NativeDemoMenuSectionView.swift'); $missing = @($expected | Where-Object { -not (Test-Path $_) }); if ($missing.Count -gt 0) { Write-Error ('RED missing production files: ' + ($missing -join ', ')); exit 1 }; exit 0
   ```

   Exit 1 as expected. Both production files were absent.

3. Final toolchain availability scan:

   ```powershell
   $commands = 'xcodebuild','swift','swiftc'; foreach ($name in $commands) { $resolved = Get-Command $name -ErrorAction SilentlyContinue; if ($null -eq $resolved) { Write-Output "$name=MISSING" } else { Write-Output "$name=$($resolved.Source)" } }
   ```

   Exit 0: `xcodebuild=MISSING`, `swift=MISSING`, `swiftc=MISSING`.

4. Final focused Apple test attempt: the exact command from item 1 was rerun after implementation. Exit 1 with the same missing-`xcodebuild` error. No compilation, XCTest, simulator, snapshot, or pixel result was produced.

5. Inline PowerShell source-contract audit over the eight scoped Swift/test files (`Test-Path`, literal constructor/style/gradient/dispatch checks, forbidden legacy branch check, and required behavior-test-name checks).

   Exit 0: `source_contracts=PASS dedicated=NativeDemoMenuViewController legacy_demo_references=0 light_gradient_routes=3 behavior_coverage=PASS`.

6. Inline PowerShell repository/presenter action-map audit (regex extraction of `menuSections` row IDs/titles, `perform(route:)` case order, version, footer, copy, secret, and update paths).

   Exit 0: `menu_rows=10/10 route_cases=11/11 version=4.25.4.3 footer=logout+policy action_map=PASS`.

7. Line-length inventory:

   ```powershell
   $files = @('DiiaOpenSource\Modules\NativeDemo\Menu\NativeDemoMenuViewController.swift','DiiaOpenSource\Modules\NativeDemo\Menu\NativeDemoMenuSectionView.swift','DiiaOpenSource\Modules\NativeDemo\Menu\NativeDemoMenuModule.swift','DiiaOpenSource\Modules\NativeDemo\Menu\NativeDemoSettingsViewController.swift','DiiaOpenSource\Modules\NativeDemo\Menu\NativeDemoStubViewController.swift','DiiaOpenSource\Modules\Menu\Main\MenuViewController.swift','DiiaOpenSourceTests\NativeDemoMenuTests.swift','DiiaOpenSourceTests\NativeDemoModuleFactoryTests.swift'); foreach ($file in $files) { $lines = Get-Content -Encoding UTF8 $file; $tooLong = @($lines | Where-Object { $_.Length -gt 140 }).Count; Write-Output "$file lines=$($lines.Count) over140=$tooLong" }
   ```

   Exit 0. Both new production files, all modified demo files, and `NativeDemoMenuTests.swift` report zero lines over 140; one legacy-controller line and two pre-existing factory-test lines remain over 140.

8. Initial broad PBX delimiter/definition/reference/deployment audit — exit 1. Delimiters, references, memberships, and deployment checks were clean, but the broad definition regex reported two false duplicate IDs from nested target attributes.

9. Corrected PBX audit using `(?m)^\t\t([A-F0-9]{24})(?: /\*.*?\*/)? = \{` for top-level object definitions — exit 0:
   `pbx_definitions=710 duplicate_definitions=0 unique_ids=710 unresolved_ids=0 braces=732/732 parentheses=147/147 new_memberships=exact app_test_deployment=15.0`.

10. UTF-8 and scoped Swift hygiene audit over eight files (UTF-8 reads, U+FFFD scan, mojibake-marker scan, and brace counts) — exit 0:
    `utf8_files=8 replacement_characters=0 mojibake_markers=0 swift_braces=balanced`.

11. Legacy isolation audit:

    ```powershell
    $module = Get-Content -Raw -Encoding UTF8 'DiiaOpenSource\Modules\Menu\Main\MenuModule.swift'; $controller = Get-Content -Raw -Encoding UTF8 'DiiaOpenSource\Modules\Menu\Main\MenuViewController.swift'; $presenter = Get-Content -Raw -Encoding UTF8 'DiiaOpenSource\Modules\Menu\Main\MenuPresenter.swift'; $checks = @($module.Contains('MenuViewController.storyboardInstantiate()'), $controller -notmatch 'NativeDemo', $controller.Contains('CustomAlertModule'), $controller.Contains('presenter.showPersonalDataMessage()'), $controller.Contains('AppConstants.App.appVersion'), $presenter.Contains('ServicesProvider.shared.authService.logout()'), $presenter.Contains('CommunicationHelper.url(urlString: Constants.policyUrlString)')); if ($checks -contains $false) { Write-Error 'legacy isolation contract failed'; exit 1 }; Write-Output 'legacy_module=storyboard legacy_demo_references=0 legacy_logout=authService legacy_policy=CommunicationHelper legacy_version=AppConstants.App.appVersion'
    ```

    Exit 0 with the printed legacy contract.

12. Demo Menu dependency scan across `DiiaOpenSource/Modules/NativeDemo/Menu/*.swift` for `URLSession`, `WKWebView`, `authService`, `ServicesProvider`, and `CommunicationHelper` — exit 0:
    `demo_menu_runtime=UIKit presenter_only local_routes=no_URLSession_no_WebKit_no_auth_service`.

## Self-review and concerns

- The demo module owns the presenter/controller retention correctly: the controller strongly owns the presenter, while the presenter weakly references the view. Row closures weakly capture the controller.
- Secret-mode rendering remains presenter-driven. The view does not read or mutate the state store directly.
- Copy, update, settings, stub, logout, and policy UI all dispatch through existing presenter contracts. Exact presenter message strings and the update URL were not rewritten.
- Logout confirmation remains safe: the destructive action calls the presenter's deliberate no-op; it does not authenticate, route, clear storage, terminate, or reset demo edits.
- The policy footer intentionally calls the presenter's local offline message rather than opening the repository URL.
- Empty stubs now contain only their gradient plus navigation chrome; message stubs add one translucent centered card. Both preserve the existing close callback/dismiss logic.
- Legacy production files contain no demo types after the isolation edit. `MenuPresenter.swift` and `MenuModule.swift` were not modified.
- UIKit compilation and runtime layout could not be checked on Windows. In particular, navigation/table compositing, real Dynamic Type behavior, modal alert interaction, and the rendered 390×844 Menu snapshot still require macOS/Xcode verification.
- The approved reference set has no Menu baseline or mask. This task therefore validates Menu styling through explicit source geometry/theme contracts and the existing attachment snapshot harness only; it does not claim the global masked ≤1% pixel threshold.
