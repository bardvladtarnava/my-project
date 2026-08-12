# Task 4 fix round 1 review package

## Findings to verify

1. Three known quick-action IDs must resolve distinct semantic local icons rather than generic photo placeholder.
2. Native Feed snapshot must render `NativeDemoFeedModule`, not legacy `FeedModule`; final masked comparator remains Task 8.
3. `invincibilityCard` exact model property must be used.
4. Redundant rows `addSubview` calls must be removed.

## Inputs

- Brief: `.superpowers/sdd/2026-08-12-native-demo-pixel-perfect-plan/task-4-brief.md`
- Updated report: `.superpowers/sdd/2026-08-12-native-demo-pixel-perfect-plan/task-4-report.md`
- Current Feed sources/tests listed in `task-4-review-package.md`

No Git diff is available. Scope new findings to this fix only.
