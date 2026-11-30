Releasing `zuraffa_dashboard` is not a single `pub publish` — it is a coordinated five-package release in which a pure-Dart core, a platform interface, and three native adapters must appear on pub.dev in a dependency-respecting order, all sharing one version number. This page documents the three shell scripts under `scripts/` that automate that choreography, the manifest invariants that keep the published archives clean, and the manual gates the automation deliberately leaves to a human. It is written for the release engineer who needs to know not just *how to run* the pipeline but *why each stage is shaped the way it is* — and where the automation is narrower than it appears.

Sources: [PUBLISH.md](PUBLISH.md#L5-L21), [publish.sh](scripts/publish.sh#L1-L9)

## The Release Graph and Why Order Is Forced

The five packages form a shallow DAG with the app-facing core at the root. The federated adapters declare both the core and the platform interface as ordinary **hosted** dependencies, which is the constraint that dictates publication order: a version of `zuraffa_dashboard` must already exist on pub.dev before `zuraffa_dashboard_android` can be resolved by a consumer, and pub.dev will reject a dependent whose declared dependency version is not yet published. The publish script therefore emits the core first and the adapters last, and the comment at the top of the script states exactly this rationale.

```mermaid
graph TD
  P1["1 · zuraffa_dashboard<br/>pure Dart core"]
  P2["2 · zuraffa_dashboard_platform_interface<br/>MethodChannel contract"]
  P3["3 · zuraffa_dashboard_android<br/>SharedPreferences"]
  P4["4 · zuraffa_dashboard_ios<br/>NSUserDefaults"]
  P5["5 · zuraffa_dashboard_macos<br/>NSUserDefaults"]
  EX["example app<br/>publish_to: none — never published"]

  P2 --> P1
  P3 --> P1
  P3 --> P2
  P4 --> P1
  P4 --> P2
  P5 --> P1
  P5 --> P2
  EX -.-> P1
  EX -.-> P2
  EX -.-> P3
  EX -.-> P4
  EX -.-> P5
```

Every package carries the identical version (`7.6.1` at the time of writing) and the same `homepage`, `repository`, and `issue_tracker` triad, and each is marked public — no package in the set uses `publish_to: none` except the example host app, which is structurally excluded from the release because it exists only as the integration proof for the plugin.

Sources: [publish.sh](scripts/publish.sh#L3-L9), [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L1-L12), [pubspec.yaml](packages/zuraffa_dashboard_android/pubspec.yaml#L12-L25), [pubspec.yaml](packages/zuraffa_dashboard/example/pubspec.yaml#L1-L2)

| Order | Package | SDK surface | Role in the graph |
| --- | --- | --- | --- |
| 1 | `zuraffa_dashboard` | `sdk: ^3.11.0` only | App-facing core: entities, repository, use cases, `DashboardService`, DI |
| 2 | `zuraffa_dashboard_platform_interface` | Flutter `>=3.41.0` | `DashboardPort` bridge + MethodChannel wire contract |
| 3 | `zuraffa_dashboard_android` | Flutter `>=3.41.0` | Plugin declaration `implements: zuraffa_dashboard` |
| 4 | `zuraffa_dashboard_ios` | Flutter `>=3.41.0` | Same, `dartPluginClass: ZuraffaDashboardIOS` |
| 5 | `zuraffa_dashboard_macos` | Flutter `>=3.41.0` | Same, `dartPluginClass: ZuraffaDashboardMacos` |

Because only the core is pure Dart, it is the only package whose resolution never needs the Flutter SDK; the publish script nonetheless invokes `dart pub publish` uniformly for all five and documents that both `flutter` and `dart` must be on `PATH`, since the Flutter-side packages need a Flutter-aware resolution during dry-run.

Sources: [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L6-L12), [pubspec.yaml](packages/zuraffa_dashboard_ios/pubspec.yaml#L12-L24), [PUBLISH.md](PUBLISH.md#L16-L21)

## Pipeline Topology: Three Scripts and Two Human Gates

The pipeline is a linear state machine over a dedicated git branch. `prepare_for_publish.sh` mutates the working tree and creates the branch, `publish.sh` performs the irreversible network side effects, and `push_to_master.sh` folds the branch back into `master` with a tag. Two steps are intentionally *not* scripted: writing the release notes, and pushing the prepared branch to the remote — the preparation script prints `Next: bash scripts/publish.sh` and stops, leaving the `git push origin publish-<version>` to the operator.

```mermaid
flowchart TD
  A["Human: write ## version entry at TOP of root CHANGELOG.md"] --> B["prepare_for_publish.sh version"]
  B --> B1{"git diff --quiet ?"}
  B1 -- "dirty" --> X1["Abort: commit or stash first"]
  B1 -- "clean" --> B2["git checkout -b publish-version"]
  B2 --> B3["Bump version: in 5 pubspecs"]
  B3 --> B4["Align zuraffa_dashboard: ^version"]
  B4 --> B5["Prepend CHANGELOG entry to 5 packages"]
  B5 --> B6["git add -A && commit"]
  B6 --> G1["Human: git push origin publish-version"]
  G1 --> C["publish.sh"]
  C --> C1{"version already on pub.dev ?"}
  C1 -- "yes" --> C2["skip package"]
  C1 -- "no" --> C3["dart pub publish --dry-run"]
  C3 --> C4{"dry-run clean ?"}
  C4 -- "no" --> X2["Abort release"]
  C4 -- "yes" --> C5["dart pub publish --force"]
  C5 --> C6["Poll pub.dev up to 30 x 10s"]
  C6 --> C1
  C2 --> D["push_to_master.sh -f"]
  C --> D
  D --> D1{"commits beyond master ?"}
  D1 -- "none" --> X3["Abort: nothing to merge"]
  D1 -- "yes" --> D2["checkout master · merge --no-ff · tag · push --tags"]
  D2 --> D3["delete local + remote publish branch"]
```

The design deliberately keeps each script independently re-runnable: preparation aborts rather than overwriting an existing `publish-<version>` branch, publication skips any package whose version is already visible on pub.dev, and the merge stage refuses to run when the branch has no commits beyond `master`. The failure surface is therefore idempotent in the direction that matters — a network failure mid-publish can be recovered by re-running `publish.sh`, which resumes at the first unpublished package.

Sources: [prepare_for_publish.sh](scripts/prepare_for_publish.sh#L17-L23), [publish.sh](scripts/publish.sh#L12-L22), [push_to_master.sh](scripts/push_to_master.sh#L14-L18), [PUBLISH.md](PUBLISH.md#L23-L29)

| Stage | Entrypoint | Preconditions | Irreversible side effect | Re-run behaviour |
| --- | --- | --- | --- | --- |
| Prepare | `prepare_for_publish.sh <version>` | Clean tracked tree; `X.Y.Z` version; branch name free | Local commit only | Aborts if branch exists |
| Publish | `publish.sh` | `flutter`/`dart` on `PATH`; pub credentials | pub.dev upload | Skips already-published versions |
| Merge | `push_to_master.sh [-f]` | A `publish-*` branch with unmerged commits | Tag push to `origin` | Aborts if nothing to merge |

Sources: [prepare_for_publish.sh](scripts/prepare_for_publish.sh#L7-L22), [publish.sh](scripts/publish.sh#L16-L22), [push_to_master.sh](scripts/push_to_master.sh#L6-L18)

## Stage 1 — `prepare_for_publish.sh`: Branch, Bump, Propagate, Commit

The preparation script accepts the version either as its single argument or, when invoked bare, by grepping `version:` out of the core package's `pubspec.yaml` — the core is treated as the authoritative version source for the whole set. It then applies a strict `^[0-9]+\.[0-9]+\.[0-9]+$` filter, which means prerelease and build-metadata identifiers (`7.6.2-rc.1`, `7.6.1+1`) are rejected outright; this is the mono-version policy enforced at the point of release rather than a general-purpose semver validator.

The clean-tree guard is `git diff --quiet`, which only inspects *tracked* modifications. Untracked files therefore pass the gate and are subsequently swept into the release commit by `git add -A` — a real edge worth knowing before you prepare a release in a tree with stray scratch files. Once the guard passes, the script creates `publish-<version>` and treats an existing branch of that name as a hard error, which is what makes a partially-completed release recoverable only by resuming at the publish stage rather than re-preparing.

Sources: [prepare_for_publish.sh](scripts/prepare_for_publish.sh#L7-L23)

The bump loop iterates a hardcoded five-package list and applies exactly two `sed` expressions per manifest: an unconditional `version:` rewrite, and a conditional rewrite of any line matching `^( *zuraffa_dashboard: \^)` to `  zuraffa_dashboard: ^<version>`. The second expression is narrower than the stated intent in its own comment ("align in-family constraints"), and the asymmetry is verifiable in the current manifests: the adapters also declare `zuraffa_dashboard_platform_interface: ^7.6.1`, and the core declares `zuraffa: ^7.6.1`, yet neither pattern matches the anchored regex. Those two constraints are moved by the fleet-level bump tool instead, not by this script.

Sources: [prepare_for_publish.sh](scripts/prepare_for_publish.sh#L25-L31), [pubspec.yaml](packages/zuraffa_dashboard_android/pubspec.yaml#L21-L25), [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L9-L12)

| Manifest field | Bumped by `prepare_for_publish.sh` | Bumped by fleet alignment (`update_fleet.sh`) |
| --- | --- | --- |
| `version:` (all five) | Yes | Yes |
| `zuraffa_dashboard: ^X` (interface + 3 adapters) | Yes | Yes |
| `zuraffa_dashboard_platform_interface: ^X` (3 adapters) | **No** | Yes |
| `zuraffa: ^X` (core + example) | **No** | Yes |
| README install snippets | **No** | Yes (mandated by policy) |

The CHANGELOG stage extracts the release entry from the root `CHANGELOG.md` with an `awk` range that starts at the line matching `^## <version>` and stops at the next `## ` heading, then prepends that block to each package CHANGELOG unless the version heading is already present. Two consequences follow. First, the root file must carry the new entry at the **top**, above the next version's heading — which is why the repository's root changelog shows release sections accumulating *above* its own `# Changelog` header, an artifact of the prepend workflow rather than a formatting mistake. Second, if no matching entry exists the script fabricates a minimal one from `git log -1 --pretty=%s`, so a forgotten changelog entry degrades silently into a one-line release note. Note also that the `awk` match is a regex, so the dots in the version are wildcards and a hypothetical `7.6.10` heading would satisfy a `7.6.1` query.

Sources: [prepare_for_publish.sh](scripts/prepare_for_publish.sh#L33-L48), [CHANGELOG.md](CHANGELOG.md#L1-L5), [CHANGELOG.md](CHANGELOG.md#L42-L48), [packages/zuraffa_dashboard/CHANGELOG.md](packages/zuraffa_dashboard/CHANGELOG.md#L1-L8)

The script targets BSD/macOS `sed` semantics (`sed -i '' -E`), consistent with the repository's `darwin` development environment; on GNU `sed` the in-place invocation differs and the command will not behave as written. It closes by staging everything and committing with a fixed subject, `Prepare for publishing version <version>`, then printing the next command — the commit is the handoff artifact that `push_to_master.sh` later detects.

Sources: [prepare_for_publish.sh](scripts/prepare_for_publish.sh#L1-L5), [prepare_for_publish.sh](scripts/prepare_for_publish.sh#L50-L54)

## Stage 2 — `publish.sh`: Dry-Run Gate, Forced Upload, Propagation Wait

Publication is where the pipeline touches the network, and the script front-loads two protections. It first queries `https://pub.dev/api/packages/<name>` and skips any package whose target version is already present, which converts the whole stage into a resumable operation. It then runs `dart pub publish --dry-run` and aborts the entire release on a non-zero exit before attempting the real upload with `--force`, so a metadata or archive defect in package *N* is caught before package *N* is published and before any dependent is attempted.

Between packages the script polls the same pub.dev API up to thirty times with a ten-second sleep, i.e. a five-minute ceiling per package, because dependents cannot be resolved until the index reflects the new version. The wait is best-effort: on timeout the loop simply falls through to the next package rather than failing, so a slow propagation surfaces as a dependent's resolution failure at dry-run time — which the `|| { … exit 1; }` guard then converts into a hard stop. That is the correct failure attribution, but it means the operator sees the error one package later than the root cause.

Sources: [publish.sh](scripts/publish.sh#L12-L29), [PUBLISH.md](PUBLISH.md#L19-L19)

| Mechanism | Implementation | Effect on the release |
| --- | --- | --- |
| Already-published short-circuit | `curl … \| grep -q "\"$version\""` | Re-running after a partial publish resumes, never double-publishes |
| Quality gate | `dart pub publish --dry-run` before `--force` | Blocks the chain at the first defective manifest |
| Index synchronisation | 30 × 10 s poll of the pub.dev API | Prevents dependent resolution races |
| Fail-fast | `set -e` plus explicit `exit 1` per package | Stops before publishing downstream packages of a failure |

Sources: [publish.sh](scripts/publish.sh#L1-L5), [publish.sh](scripts/publish.sh#L16-L28)

## Stage 3 — `push_to_master.sh`: Merge, Tag, Push, Prune

The final script discovers the release branch by listing `publish-*` refs and taking the first result, deriving the version by stripping the `publish-` prefix — the branch name *is* the version record. It requires at least one commit beyond `master` (`git rev-list master..<branch>`), then performs a `--no-ff` merge with a deterministic subject, tags the merge commit with the bare version, and pushes `master` together with tags in a single invocation. Branch cleanup, both local and remote, happens **only** under `-f`; without the flag the script prompts and, on confirmation, leaves the branch in place.

Because the tag is created on `master` after the merge rather than on the prepared branch, the tag always points at a commit that is reachable from the mainline — the property that makes `git tag` output a reliable release ledger. In this repository that ledger currently contains a single entry, `6.2.2`, while every `7.x` version arrived through `chore(fleet): mono-version alignment` commits; the publish pipeline has been exercised for the initial family release but not for the subsequent mono-version bumps.

Sources: [push_to_master.sh](scripts/push_to_master.sh#L6-L23), [PUBLISH.md](PUBLISH.md#L20-L20)

The `head -1` selection deserves explicit caution: with more than one leftover `publish-*` branch, the script picks the alphabetically first, not the newest, and there is no guard against merging a stale branch. Operators should ensure exactly one publish branch exists before invoking this stage — which is precisely the state the `-f` flag is designed to restore.

Sources: [push_to_master.sh](scripts/push_to_master.sh#L6-L8), [push_to_master.sh](scripts/push_to_master.sh#L19-L22)

## Manifest Invariants That Keep the Archive Publishable

The pipeline's dry-run gate only catches *structural* defects; the subtler risk is a manifest that publishes successfully but poisons consumers. The repository's answer is a strict rule, encoded as comments in all four Flutter-side manifests: `dependency_overrides` must contain nothing but the fleet-wide `xml: 7.1.0` pin, because **pub does not strip overrides from the published archive**, and a committed sibling `path:` stanza would ship a machine-specific absolute path to every consumer. Local development against sibling packages therefore rides a gitignored `pubspec_overrides.yaml` instead of committed path overrides — a pattern the history confirms was enforced by dedicated `build(fleet): strip sibling path overrides from the adapter pubspecs` commits.

This is also the one place where the documentation contradicts itself: `PUBLISH.md` states that overrides "are stripped by pub on publish" and that pub "ignores `dependency_overrides` when publishing", while the manifests assert the opposite. The manifests are the safer authority and match the observed fleet commits — treat every override as shipped, and keep the set publish-safe by construction.

Sources: [pubspec.yaml](packages/zuraffa_dashboard_platform_interface/pubspec.yaml#L19-L25), [pubspec.yaml](packages/zuraffa_dashboard_android/pubspec.yaml#L27-L33), [PUBLISH.md](PUBLISH.md#L21-L21), [PUBLISH.md](PUBLISH.md#L33-L33)

| Invariant | Where enforced | Verification |
| --- | --- | --- |
| One version across all five packages | `prepare_for_publish.sh` + fleet tool | `grep "^version:" packages/*/pubspec.yaml` |
| In-family constraints at `^<version>` | Fleet tool (partly publish script) | `grep -n "zuraffa_dashboard" packages/*/pubspec.yaml` |
| No sibling `path:` overrides in published manifests | Manifest comments + fleet strip commits | `grep -n "path:" packages/*/pubspec.yaml` |
| `xml: 7.1.0` override present fleet-wide | All five manifests | `grep -A1 dependency_overrides packages/*/pubspec.yaml` |
| Example never published | `publish_to: 'none'` | `head -2 packages/zuraffa_dashboard/example/pubspec.yaml` |
| Per-package metadata complete | Dry-run gate in `publish.sh` | `dart pub publish --dry-run` per package |

One stale comment is worth flagging during release review: the example's `pubspec.yaml` still claims siblings are "forced to path via `dependency_overrides` below", but the block at the bottom contains only the `xml` pin — the path stanzas were removed by the fleet strip commits and the comment was not updated. It has no functional effect, since the example is never published.

Sources: [pubspec.yaml](packages/zuraffa_dashboard/example/pubspec.yaml#L41-L47), [pubspec.yaml](packages/zuraffa_dashboard/example/pubspec.yaml#L102-L103)

## Pre-Flight, Post-Release, and Failure Recovery

No script runs tests or analysis; the quality gate is a documented manual pre-flight — `dart test` in the core, `flutter test` in the four Flutter packages, and `dart analyze` everywhere — plus the per-package dry-run acceptance criteria that the feature specification recorded as done. The fleet additionally requires a lockfile resolution pass before any release, so that declared caret constraints match what actually resolved, and obliges the releaser to file a chore issue for every upgrade `pub outdated` reports as available but untaken; the publish itself continues rather than blocking on it.

Sources: [PUBLISH.md](PUBLISH.md#L31-L35), [AGENTS.md](AGENTS.md#L176-L201), [tasks.md](specs/001-v6-dashboard-migration/tasks.md#L161-L169)

| Symptom | Cause | Recovery |
| --- | --- | --- |
| `Working tree is dirty` | Tracked modifications present | Commit or stash, then re-run |
| `Branch publish-X.Y.Z already exists` | Prior preparation attempt | Resume at `publish.sh`; do not re-prepare |
| `Version must be semver (X.Y.Z)` | Prerelease/build metadata supplied | Use a plain `X.Y.Z` mono-version |
| `Dry-run failed for <pkg>` | Metadata/archive defect | Fix manifest, commit, re-run `publish.sh` |
| `<pkg> <v> is already on pub.dev` | Partial prior publish | Expected; the package is skipped |
| Dependent dry-run fails after a wait | pub.dev propagation exceeded 5 min | Re-run `publish.sh` once the index catches up |
| `No publish-* branch found` | Merge attempted before preparation | Run the prepare and publish stages first |
| `has no commits beyond master` | Preparation commit missing | Verify the prepare commit exists on the branch |

Sources: [prepare_for_publish.sh](scripts/prepare_for_publish.sh#L10-L22), [publish.sh](scripts/publish.sh#L16-L22), [push_to_master.sh](scripts/push_to_master.sh#L6-L14)

## Release Runbook

The canonical sequence is short enough to hold in one place: write the `## <version>` entry at the top of the root `CHANGELOG.md`, run `./scripts/prepare_for_publish.sh <version>`, push the resulting `publish-<version>` branch, run `bash scripts/publish.sh` while allowing ten to thirty minutes for inter-package propagation, and finish with `bash scripts/push_to_master.sh -f`. The single version number chosen in step two is the same number that must appear in the README install guidance and in the `zuraffa` constraint, per the mono-version policy — a release that bumps packages but leaves stale constraints in documentation is, by policy, incomplete.

Sources: [PUBLISH.md](PUBLISH.md#L23-L29), [PUBLISH.md](PUBLISH.md#L39-L39), [README.md](README.md#L64-L80)

## Where to Go Next

The pipeline is the last mile of a chain that begins with the tests that gate it — see [Test Strategy, In-Memory Fakes, and Mutation Testing](23-test-strategy-in-memory-fakes-and-mutation-testing) for the suites the pre-flight runs, and [Spec-Kit TDD Workflow and Feature Specifications](24-spec-kit-tdd-workflow-and-feature-specifications) for the specification that produced the scripts and their acceptance criteria. For the governance rules that surround a release — fleet synchronisation, the lockfile dance, and the upgrade chore issue — continue to [Fleet Governance, Contribution Rules, and AGENTS.md Guidelines](26-fleet-governance-contribution-rules-and-agents-md-guidelines). To understand what exactly gets uploaded, the wire contract and platform manifests are covered in [MethodChannel Protocol and Wire Format Specification](20-methodchannel-protocol-and-wire-format-specification) and [Native Plugin Implementations: Android SharedPreferences and Apple NSUserDefaults](22-native-plugin-implementations-android-sharedpreferences-and-apple-nsuserdefaults).