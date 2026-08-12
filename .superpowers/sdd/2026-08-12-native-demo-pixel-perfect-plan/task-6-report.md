# Task 6 report — Native demo Services and search

## Status and recovered partial state

Task 6 is implemented in the shared workspace. No commit or worktree was created because the task explicitly forbids Git/worktrees here.

The recovery audit found no prior Task 6 report, no `NativeDemoServiceIconRenderer.swift`, no `DiiaOpenSource/Resources/NativeDemoServices` directory, and 0/27 service PDFs. The existing controllers and tests dated 2026-08-09 were preserved where their behavior was correct, but they still used the pre-reference UI: system backgrounds, a 16-point/52-point search control, 16-point side margins, 12-point gaps, 132-point grid groups, and six generic design-system assets shared among the 27 categories. The existing 2026-08-12 snapshot harness/reference assets were retained and extended. The existing PBX entries for the Services module, grid, search controller, and tests were also retained; only the new renderer/resource membership was added.

## Changed and generated files

- `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServiceIconRenderer.swift` — new explicit 27-ID resource catalog and local CGPDF-to-template-`UIImage` renderer; unknown IDs return `nil`, and known IDs have no fallback path.
- `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServicesViewController.swift` — native reference-shaped light Services canvas, visual-layout tokens, title, white search pill, two-column translucent grid, 33-point black icon chips, dedicated PDF glyphs, no-op category actions, and accessibility identifiers/labels.
- `DiiaOpenSource/Modules/NativeDemo/Services/NativeDemoServiceSearchViewController.swift` — separate full-screen native search surface using the same title/pill/card language; automatic focus, localized matching, exact two-/three-character rules, inert result actions, close control, and result/empty accessibility.
- `DiiaOpenSource/Resources/NativeDemoServices/service_<categoryID>.pdf` — 27 deterministic monochrome, one-page, 24×24 vector PDFs. The first ten use bell, lightning, card, trident, drone, barcode, target, tools, registry, and dumbbell semantics; the remaining resources follow the repository category meaning.
- `DiiaOpenSourceTests/NativeDemoServicesTests.swift` — exact repository order, 27 unique resource names, PDF rendering/template behavior, distinct first-visible motifs, literal 390-point geometry, real controller/cell geometry, presentation/light mode, accessibility, threshold/focus, no-op, and repository-isolation contracts.
- `DiiaOpenSourceTests/NativeDemoSnapshotTests.swift` — Services/search snapshot coverage now requires the reference title/search/category/result text plus stable controller/card/result identifiers.
- `DiiaOpenSource.xcodeproj/project.pbxproj` — renderer file reference/group/application Sources entry and `NativeDemoServices` folder reference/application Resources entry.
- `Tools/generate_native_demo_service_icons.ps1` — deterministic source generator for all 27 PDF resources.
- `Tools/verify_native_demo_services.ps1` — bounded Windows verification of exact repository↔renderer↔PDF mapping, PDF signatures/hashes, geometry/search/offline invariants, PBX membership, and iOS 15 settings.

## Exact 27-category resource mapping

| # | Repository ID | Repository title | Dedicated PDF | Motif |
| ---: | --- | --- | --- | --- |
| 1 | `armyHelp` | Допомога армії | `service_armyHelp.pdf` | bell |
| 2 | `invincibility` | Незламність | `service_invincibility.pdf` | lightning |
| 3 | `diiaCard` | Дія.Картка | `service_diiaCard.pdf` | card |
| 4 | `militaryBonds` | Військові облігації | `service_militaryBonds.pdf` | trident |
| 5 | `droneLine` | Лінія дронів | `service_droneLine.pdf` | drone |
| 6 | `nationalCashback` | Національний кешбек | `service_nationalCashback.pdf` | barcode |
| 7 | `enemyBot` | Чатбот єВорог | `service_enemyBot.pdf` | target |
| 8 | `restoration` | єВідновлення | `service_restoration.pdf` | tools |
| 9 | `damageRegistry` | Міжнародний Реєстр збитків | `service_damageRegistry.pdf` | registry |
| 10 | `veteranSport` | Ветеранський спорт | `service_veteranSport.pdf` | dumbbell |
| 11 | `driver` | Водієві | `service_driver.pdf` | car/steering |
| 12 | `residence` | Місце проживання | `service_residence.pdf` | house/location |
| 13 | `survey` | Опитування | `service_survey.pdf` | checklist |
| 14 | `stateHelp` | Допомога від держави | `service_stateHelp.pdf` | heart/hand |
| 15 | `marriage` | Шлюб онлайн | `service_marriage.pdf` | linked rings |
| 16 | `idpServices` | Послуги для ВПО | `service_idpServices.pdf` | person/transfer |
| 17 | `business` | Підприємцю | `service_business.pdf` | briefcase |
| 18 | `unemployment` | Допомога по безробіттю | `service_unemployment.pdf` | person/search |
| 19 | `courtServices` | Судові послуги | `service_courtServices.pdf` | scales |
| 20 | `eHouse` | єОселя | `service_eHouse.pdf` | house/building |
| 21 | `enforcement` | Виконавчі провадження | `service_enforcement.pdf` | gavel |
| 22 | `certificates` | Довідки та витяги | `service_certificates.pdf` | certificate/ribbon |
| 23 | `entertainment` | Розваги | `service_entertainment.pdf` | ticket/star |
| 24 | `depositRefund` | Повернення вкладів | `service_depositRefund.pdf` | bank/return |
| 25 | `veteranRegistry` | Дані з реєстру ветеранів | `service_veteranRegistry.pdf` | registry/badge |
| 26 | `housingVoucher` | Заява на житловий ваучер | `service_housingVoucher.pdf` | housing ticket |
| 27 | `carInsuranceCompensation` | Компенсація автоцивілки | `service_carInsuranceCompensation.pdf` | car/shield |

Every mapping entry is literal in production. `resourceName(for:)` yields exactly `service_<knownID>` for these 27 IDs and `nil` for an unknown ID. All 27 PDF SHA-256 values are unique, so no known IDs share either a named resource or identical generic fallback bytes.

## Geometry, presentation, search, and behavior evidence

`NativeDemoServicesVisualLayout(canvasWidth: 390)` supplies the brief's fixed geometry: 24-point side margins; a 32-point title; 342×42 search pill with radius 18; 8-point column and row gaps; two 167×113 cards; radius 20; and 33×33 icon chips at card-local `(16,16)`. Card titles use 16-point leading and bottom offsets. The controller constraints place the title at y=50, the search pill at y=104, and the first card row at y=165 on the 390×844 canvas, matching the retained `services.png` reference crop. Later groups reuse the exact same 113-point height and 8-point gap.

Both controllers explicitly force `NativeDemoVisualStyle.interfaceStyle` (`.light`) and use `NativeDemoGradientView`. Services uses the Ukrainian title `Сервіси`, white `Пошук` pill, translucent pale cards, black circular chips, white template glyphs, and clear scrolling background. Search is a separate full-screen controller with the same title/pill/gradient/card tokens and a 44×44 native back target.

The existing functional contracts remain:

- queries shorter than two characters produce no results and no empty state;
- exactly two characters can produce matches but never show the empty message;
- only queries longer than two characters with zero matches show `Не знайдено жодної послуги`;
- matching remains `localizedCaseInsensitiveContains` over the repository services in category order;
- `viewDidAppear` still requests first-responder focus;
- Services creates and presents search full-screen;
- `selectCategory(at:)` and `selectResult(at:)` validate indices but intentionally return `false` because fixture actions are `nil`;
- the controller constructor reads only `repository.serviceCategories`; scoped production contains no `URLSession`, `WKWebView`, `http://`, or `https://` token;
- search, close, collection, each category card, result list, result cell, and empty state have stable accessibility metadata.

## PBX and resource integrity

The renderer uses PBX build-file ID `A1E600000000000000000001` and file-reference ID `A1E600000000000000000002`; it is listed once in the Services group and once in the application Sources phase. The folder resource uses build-file ID `A1E600000000000000000003` and file-reference ID `A1E600000000000000000004`; it is a `lastKnownFileType = folder` child of the application Resources group and is listed once in the application Resources phase. Existing test files were already in the test Sources phase and required no duplicate entries.

The exhaustive PBX scan found 706 unique IDs, 706 defined IDs, zero unresolved IDs, zero duplicate top-level object definitions, and balanced 728/728 braces plus 147/147 parentheses. The four new PBX objects occur only in their expected definition/reference memberships. Debug/Release application and test deployment settings remain iOS 15.0.

## Commands and exact results

1. Initial recovery audit (`rg --files`, scoped source/resource/PBX queries, and file metadata) — exit 0. It found 0/27 PDFs, no renderer, no Task 6 report, and no renderer/resource PBX membership.
2. RED resource preflight before production changes — exit 1 as expected: `expected=27 present=0 missing=27`, followed by all missing `service_<ID>.pdf` names. This was a Windows preflight, not XCTest.
3. `Tools/generate_native_demo_service_icons.ps1` — exit 0 in 0.2 seconds: generated 27 vector PDFs. A second bounded generation/hash comparison — exit 0: `deterministic_hashes=27/27`.
4. Focused Apple test command attempt:
   `xcodebuild -project DiiaOpenSource.xcodeproj -scheme DiiaOpenSource -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:DiiaOpenSourceTests/NativeDemoServicesTests -only-testing:DiiaOpenSourceTests/NativeDemoSnapshotTests test`
   — exit 127 in 0.2 seconds with the explicit error that `xcodebuild` is unavailable on Windows. No build, XCTest, simulator, snapshot, or pixel-diff result was produced.
5. Toolchain scan for `xcodebuild`, `swift`, and `swiftc` — exit 0; all three reported `MISSING`.
6. `Tools/verify_native_demo_services.ps1` first draft — exit 1 because PowerShell required `${index}` before `:` in one diagnostic interpolation. The script was corrected and rerun.
7. Final `Tools/verify_native_demo_services.ps1` — exit 0 in 0.3 seconds: `repository_ids=27 renderer_mappings=27 pdfs=27 unique_pdf_hashes=27`; geometry, search thresholds, offline scan, renderer Sources, resource phase, and iOS 15 settings all validated.
8. Independent Python/pdfplumber parse of all resources — exit 0: `pdf_parser_pages=27/27 media_boxes=27/27`.
9. PBX delimiter/duplicate-definition scan — exit 0: `pbx_definitions=705 duplicate_definition_ids=0 braces=728/728 parentheses=147/147`.
10. Exhaustive PBX ID resolution scan — exit 0: `pbx_unique_ids=706 defined_ids=706 unresolved_ids=0`.
11. UTF-8 replacement-character scan over the five modified Swift/test files — exit 0: `utf8_files=5 replacement_character_files=0`.
12. Scoped Swift brace scan and 140-column scan — exit 0: all five files balance braces and `tooLong=0`. This is source hygiene only, not Swift compilation.

## Self-review and concerns

- Review removed the old `NativeDemoServiceIconCatalog` and generic design-system resolver path completely. There is no shared known-ID fallback; an unknown ID returns `nil` before bundle lookup.
- Review made the renderer load resource bytes before creating the Core Graphics provider, avoiding an uncertain URL-provider bridge and keeping the file-backed data alive through rendering.
- Review confirmed all resources are monochrome vector drawing streams, the renderer returns `.alwaysTemplate`, and the card `UIImageView` tint is white.
- Review aligned the first-viewport vertical anchors to the retained approved `services.png`: title y=50, search y=104, cards y=165. The explicit brief geometry is represented in one layout struct and is directly asserted at 390 points.
- The icon motifs are purpose-built semantic approximations of the approved reference, not extracted copyrighted artwork. The first-visible resource bytes and rendered PNG test inputs are all distinct.
- The generator and verifier are retained so resource construction and Windows evidence are repeatable rather than opaque.
- This Windows host cannot compile UIKit, load the PDFs through `UIImage`/Core Graphics inside the app target, execute XCTest, launch an iOS simulator, render snapshots, or measure the masked ≤1% visual diff. This report therefore makes none of those claims. A macOS/Xcode run of the exact focused command and the project's 390×844 masked comparison remains required.
