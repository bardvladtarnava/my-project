# SDD ledger — plan: docs/superpowers/plans/2026-08-12-native-demo-pixel-perfect-plan.md

Execution environment: shared workspace, no root Git repository, no commit SHA or git worktree available.
Verification environment: Windows PowerShell; xcodebuild/XCTest/iOS Simulator are unavailable and must not be claimed as passing.

Task 1: in progress
Task 1: minor (deferred): checkpoint negative grep is narrower than the intended old direct editable-text lookup.
Task 1: fix round 1/5 in progress — QR failure/retry test configures the code view twice and invalidates its own assertions.
Task 1: fix round 1/5 (1 addressed, 0 open; no commits — workspace is not a Git repository)
Task 1: complete (no commits available, scoped re-review clean)
Task 2: in progress
Task 2: minor (deferred): manifest stores output size globally in referenceCanvas rather than per reference.
Task 2: fix round 1/5 in progress — PBX test resource fileRef resolves to the wrong relative folder.
Task 2: fix round 1/5 (1 addressed, 0 open; no commits — workspace is not a Git repository)
Task 2: complete (no commits available, scoped re-review clean)
Task 3: in progress
Task 3: minor (deferred to integration Task 8): hosted acceptance still expects the pre-Task-3 MainTabBarViewController default root.
Task 3: fix round 1/5 in progress — legacy branch is source-preserved but not constructed/asserted by a regression test.
Task 3: fix round 1/5 (1 addressed, 0 open; no commits — workspace is not a Git repository)
Task 3: complete (no commits available, scoped re-review clean)
Task 4: in progress
Task 4: minor (deferred): two Feed container views redundantly call addSubview before addPinned.
Task 4: fix round 1/5 in progress — quick-action icons fall back generically; native Feed snapshot is not wired; correct invincibility model property and remove redundant subview calls.
Task 4: fix round 1/5 (4 addressed, 0 open; no commits — workspace is not a Git repository)
Task 4: complete (no commits available, scoped re-review clean)
Task 5: in progress
Task 5: fix round 1/5 in progress — preserve child VoiceOver accessibility instead of collapsing the whole card; add missing UIKit import to order tests.
Task 5: fix round 1/5 (2 addressed, 0 open; no commits — workspace is not a Git repository)
Task 5: complete (no commits available, definitive full review clean)
Task 6: in progress
Task 6: cross-task dependency (resolved): reviewer requested masked ≤1% assertion, but the approved plan explicitly produces NativeDemoPixelDiff and replaces attachment-only snapshots in Task 8; Task 6 correctly wires Services/search snapshot subjects and resources for that downstream assertion.
Task 6: complete (no commits available; renderer/UI/search/PBX review found no task-local Critical/Important/Minor defects)
Task 7: in progress
Task 7: complete (no commits available, independent review clean)
Task 8: in progress
Task 8: fix round 1/5 in progress — full-root snapshot includes incompatible tab-bar geometry; hosted flows bypass alert/photo UI actions; failure attachments and comparator boundary coverage incomplete.
Task 8: fix round 1/5 (3 addressed, 1 open — crop test does not exercise resizing; no commits)
Task 8: fix round 2/5 in progress — add crop-to-different-output-size normalization coverage.
Task 8: fix round 2/5 (1 addressed, 0 open; no commits)
Task 8: complete (no commits available, scoped re-review clean)
Task 9: in progress
Task 7: final-audit fix round 1/5 in progress — NativeDemoMenuTests.swift has mismatched delimiter ordering at line 214 and cannot compile.
Task 8: implemented (Windows static/reference/algorithm validation clean; macOS XCTest/simulator pixel fractions pending)
Task 8: fix round 1/5 addressed — selected application-content crop replaces full-root comparison; live alert/photo actions, complete diagnostics, and comparator boundary coverage added; generator/resource/static/PBX checks clean; macOS XCTest/simulator fractions still pending.
Task 9: Windows-safe final audit and handoff complete; corrected one test delimiter blocker and three NativeDemo dynamic-color violations; comprehensive PBX/source/resource/schema/offline/launch/light/test static gates pass; no commits available.
Task 9: NOT COMPLETE — required macOS dependency resolution, compilation, XCTest, simulator smoke, four ≤1% rendered fractions, and manual visual evidence remain pending and are not claimed.
Task 9: final whole-feature fix wave implemented — all five review findings addressed together; no PBX edit and no commits/worktrees.
Task 9: final whole-feature Windows verification clean — 255 Swift lexical, 713 PBX, deterministic four-reference resources, dynamic-color, Feed-artwork, offline, and 27/27 contract audits pass.
Task 9: final whole-feature status remains NOT COMPLETE — focused/full xcodebuild unavailable on Windows; macOS compile/XCTest/simulator, four ≤1% fractions, and three manual-only attachment inspections pending.
Task 9: final whole-feature correction — foreign-stack 44pt target moved wholly inside an expanded hittable holder while exact 32pt visual position is preserved; real ancestor hitTest regression added for 390/320 widths.
Task 9: correction verification — scoped source math/delimiters/PBX membership pass; focused Documents xcodebuild exits 1 before discovery because unavailable; no commit/PBX edit; macOS execution pending.
