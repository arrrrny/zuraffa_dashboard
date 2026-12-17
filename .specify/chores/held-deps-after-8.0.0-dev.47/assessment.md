# Chore Assessment: Held dependency upgrades after the 8.0.0-dev.47 fleet release

- **Slug**: held-deps-after-8.0.0-dev.47
- **Created**: 2026-12-17
- **Source**: https://github.com/arrrrny/zuraffa_dashboard/issues/7 (host: github.com — allowlisted; content was already ingested with the task brief, no re-fetch needed)
- **Verdict**: in scope
- **Size**: small

## Report (verbatim or summarized)

The pre-release survey (`dart pub outdated` in this checkout, fleet publish
task c78b2c06) found 13 package(s) whose declared constraint (or a transitive
pin) refuses an available upgrade. The release continued; this chore tracks
the upgrades it did not take:

`_fe_analyzer_shared` 111.0.0 → 112.0.0 (Resolvable), `analyzer` 14.7.0 →
14.8.0 (Resolvable), `ansi_escape_codes` 2.2.1 → 4.0.1 (Latest-only),
`build_runner` 2.17.1 → 2.17.2 (Resolvable), `equatable` 2.1.0 → 3.0.0
(Latest-only), `material_color_utilities` 0.13.0 → 0.13.1 (Latest-only),
`nocterm` 0.8.0 → 0.9.0 (Latest-only), `pub_updater` 0.5.0 → 0.6.0
(Latest-only), `scoped_deps` 0.1.0+2 → 0.2.1 (Latest-only), `test` 1.32.0 →
1.34.0 (Latest-only), `test_api` 0.7.14 → 0.7.16 (Latest-only), `test_core`
0.6.20 → 0.6.22 (Latest-only), `xml` 7.1.0 → 7.2.0 (Latest-only).

## Summary

Refresh the workspace lockfile to take every held upgrade the resolver can
actually reach, and record per package why the rest stay held. It is a chore
(maintenance), not a bug or feature: no user-facing behavior is added.

## Constitution Check

`.specify/memory/constitution.md` is still the unfilled template, so it binds
nothing. The governing rules are the fleet `dependency-bump-chore` rule and
this repo's AGENTS.md dependency-bump section: resolve the lockfile, never
delete a committed `pubspec.lock`, file/keep a chore for what a constraint or
transitive pin still holds, and keep the fleet-wide `xml` override as policy.

Issue creation was **skipped**: `chore-config.yml` has `auto_create_issue:
true`, but this chore is already tracked by issue #7 (a second issue would be
a duplicate).

## Affected Paths

- `pubspec.lock` — workspace resolution; takes the in-constraint upgrades and
  applies the committed `xml: 7.1.0` override (the committed lock still held
  the pre-override `xml 7.2.0`).
- `packages/zuraffa_dashboard/example/pubspec.lock` — the example resolves
  separately; its lock still pinned `zuraffa_core 8.0.0-dev.41` and path
  packages at `8.0.0-dev.45`.
- No `pubspec.yaml` changes: every taken upgrade fits its declared caret.

## Proposed Approach

**Preferred**: run `flutter pub upgrade` on the workspace (never
`--major-versions`), let the resolver take what it can, and keep the
documented test/analyze/format gate green. For each package the resolver
refuses, cite the refusing edge (`dart pub add <pkg>:<latest> --dry-run`)
instead of editing a constraint that cannot resolve:

| Package | Latest | Held by | Action |
|---|---|---|---|
| `_fe_analyzer_shared` | 112.0.0 | analyzable within constraints | taken (111.0.0 → 112.0.0) |
| `analyzer` | 14.8.0 | analyzable within constraints | taken (14.7.0 → 14.8.0) |
| `build_runner` | 2.17.2 | within `^2.17.1` | taken (2.17.1 → 2.17.2) |
| `ansi_escape_codes` | 4.0.1 | `hooksman 3.3.1 → nocterm 0.8.0 → ^2.0.3` | upstream hold |
| `equatable` | 3.0.0 | `hooksman 3.3.1 → ^2.0.7` | upstream hold |
| `nocterm` | 0.9.0 | `hooksman 3.3.1 → ^0.8.0` | upstream hold |
| `pub_updater` | 0.6.0 | `sip_cli 0.20.1 → ^0.5.0` | upstream hold |
| `scoped_deps` | 0.2.1 | `sip_cli 0.20.1 → ^0.1.0+2` | upstream hold |
| `material_color_utilities` | 0.13.1 | pinned by `flutter` from the SDK | SDK hold |
| `test_api` | 0.7.16 | pinned by `flutter_test` from the SDK | SDK hold |
| `test_core` | 0.6.22 | needs `test_api 0.7.16`, pinned by `flutter_test` | SDK hold |
| `test` | 1.34.0 | `test 1.34.0` needs `test_api 0.7.16`, pinned by `flutter_test` | SDK hold |
| `xml` | 7.2.0 | fleet `dependency_overrides: xml: 7.1.0` | policy, not drift |
| `zuraffa_mutation_gate` | 0.12.0 | root `zuraffa_mutation_gate: ^0.11.1` | constraint hold |

The same `flutter pub upgrade` also refreshed stale lock entries that were not
in the survey (all within existing constraints): `zorphy 3.9.5 → 3.9.6`,
`zorphy_annotation 3.9.5 → 3.9.6`,
`zuraffa_core 8.0.0-dev.41 → 8.0.0-dev.47`. `zuraffa_ci` stays pinned at
1.0.0: 1.1.0's `manifest-check` rejects this repo's intentional
`dependency_overrides` (the fleet `xml` policy and the example's path
overrides), and `.github/workflows/ci.yml` runs that check.

**Paths likely to change**:
- `pubspec.lock`
- `packages/zuraffa_dashboard/example/pubspec.lock`

**Verification to run**:
- `dart format --output=none --set-exit-if-changed .`
- `dart analyze --fatal-infos`
- `flutter test --concurrency=2 packages/zuraffa_dashboard/test packages/zuraffa_dashboard_platform_interface/test`

## Risks & Considerations

- The transitive `analyzer`/`_fe_analyzer_shared` bump changes the codegen
  toolchain; committed generated files are not regenerated here, so no
  generated output churns in this PR.
- `zuraffa_core 8.0.0-dev.41 → dev.47` is a framework lock refresh beyond the
  survey list; the workspace tests cover it.
- The example is a separate resolution; its lock refresh is included so the
  checkout is consistent.

## Open Questions

- None blocking. The upstream holds clear when `hooksman`/`sip_cli` release
  wider constraints; the SDK holds clear with a Flutter upgrade.
