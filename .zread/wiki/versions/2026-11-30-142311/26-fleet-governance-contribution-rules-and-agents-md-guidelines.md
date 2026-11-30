This page explains how the `zuraffa_dashboard` repository is governed — the layered rules that every contributor (human or AI agent) must follow before writing a single line of code. Governance here is not a single document; it is a **stack of four cooperating layers**, each owning a different concern, with a strict precedence order that resolves conflicts deterministically. By the end of this page you will understand which rule wins when two disagree, how a pull request actually gets merged, and where the TDD and release discipline is enforced.

Sources: [AGENTS.md](AGENTS.md#L1-L16)

## The Four-Layer Governance Stack

Before diving into individual rules, you need the mental model. The repository sits at the bottom of a hierarchy: a **fleet-level** rules file that every machine carries, a **repository-level** `AGENTS.md` that adds repo-specific hard rules, a **Spec-Kit constitution** that governs the spec-driven workflow, and a **TDD extension** that governs how code is actually written. The precedence rule is explicit: where the fleet file and the repo file disagree, the fleet file wins — *unless* the repo file is more restrictive for this repo. This "most restrictive wins" principle is the single most important concept on this page.

```mermaid
flowchart TD
    A["Fleet Rules<br/>~/.agents/AGENTS.md<br/>(synced 3x/day)"] -->|wins on conflict| B["Repo Rules<br/>AGENTS.md"]
    B -->|more restrictive wins| C["Spec-Kit Constitution<br/>.specify/memory/constitution.md"]
    C -->|governs workflow| D["TDD Extension<br/>.specify/extensions/tdd"]
    D -->|enforces code discipline| E["Release Pipeline<br/>PUBLISH.md + scripts/"]
```

The fleet layer is not stored in this repository at all — it lives on every machine at `~/.agents/AGENTS.md` and is synced from the single source of truth `arrrrny/skills` three times per day. This design means a fleet-wide rule change is made **once**, in one file, rather than being copy-pasted into every repository. The repo's own `AGENTS.md` opens with a machine-readable pointer block (`fleet-agents-pointer:begin`/`end`) that instructs any agent to load the fleet file first.

Sources: [AGENTS.md](AGENTS.md#L1-L16)

## Fleet-Level Rules and the Pointer Contract

The fleet file owns the **HARD RULES** that apply everywhere: the skills-sync rule (every merge-PR task must check the repo's exposed skills and auto-PR behavior changes to `arrrrny/skills`), the English-only response rule, the exact GitHub account spelling (`arrrrny` = `a` + exactly four `r`'s + `ny`), and the machine bootstrap contract (`arrrrny/scripts` + `arrrrny/skills`). As a beginner, the practical takeaway is simple: **you never edit the fleet file from inside this repo**, and you never duplicate its rules — you read it, then apply it.

The pointer block is delimited by HTML comment markers so tooling can detect and sync it automatically. If you are an AI agent working in this repo, the very first action is to load `~/.agents/AGENTS.md`; only after that do the repo-local rules below apply. This ordering is non-negotiable and is enforced by the marker convention rather than by prose alone.

Sources: [AGENTS.md](AGENTS.md#L1-L16)

## Repository-Level Hard Rules in AGENTS.md

The repo's `AGENTS.md` is organized as a series of **marker-delimited rule blocks**, each with a `begin`/`end` HTML comment pair. This structure lets the fleet sync tooling and human reviewers locate, diff, and version each rule independently. There are six such blocks, and each addresses a distinct failure mode that the maintainers have actually hit. The table below summarizes them before we examine the two most consequential in detail.

| Rule Block | Marker | Concern | Enforcement |
| --- | --- | --- | --- |
| Zuraffa Misfire Rule | `misfire-rule` | Stop-and-report on any failure | Hardcoded top rule, takes precedence over all |
| Pool PR Ownership | `pool-pr` | Only the forklift pool merges PRs | Structural; hand-merge breaks the pipeline |
| Dependency Locking | `dependency-rule` | Declare `Depends on:` instead of busy-waiting | Pool status `locked` |
| Temporary Clone | `tmp-clone` | Work only in `/tmp` clones | Never clone into `~/Developer` |
| Test Concurrency | `test-concurrency` | Cap `flutter test` at 2 workers | Flag must be passed every time |
| Dependency Bump | `dependency-bump-rule` | File chore issues for held-back upgrades | Required before any release |

Sources: [AGENTS.md](AGENTS.md#L19-L215)

### The Zuraffa Misfire Rule (Top Priority)

This is the **hardcoded top rule** and it explicitly "takes precedence over all other rules." The rule distinguishes two cases. On any misfire *related to zuraffa* (a test failure, compilation error, runtime crash, or unexpected output), you must: (1) stop immediately on the first misfire, (2) report the issue to `arrrrny/zuraffa` with the failing command, expected vs. actual output, and root cause, (3) continue with a documented workaround, and (4) add a code comment explaining the workaround and linking the issue. The repo-itself variant follows the same four steps but reports to the repo's own GitHub instead. The rule's final sentence is absolute: "Never skip a misfire or rationalize it away."

Sources: [AGENTS.md](AGENTS.md#L19-L37)

### The Forklift Pool Owns the PR

This rule exists because a hand-merge is not a shortcut — it is a **race the pipeline cannot win**. Every PR is reviewed by the forklift pool (`arrrrny/forklift`), which mints exactly three tasks in order: `PR review <repo>#<n>`, then `Apply review fixes <repo>#<n>`, then `Merge PR <repo>#<n>`. The merge task refuses to run while reviewer findings are unaddressed. If a human merges by hand, the fixes task is killed by its closed-PR guard and every finding is dropped with nobody to own it.

The correct workflow is to **poll the pool's board** (loopback IPv4 only, never `localhost`) and read the task rows as the source of truth — not the PR page. The PR is done only when the `Merge PR <repo>#<n>` row reads `done`.

```mermaid
flowchart LR
    A["PR opened"] --> B["PR review<br/>(posts findings)"]
    B --> C["Apply review fixes<br/>(one fixes round)"]
    C --> D["Merge PR<br/>(refuses if findings open)"]
    D --> E["status: done"]
    style D fill:#cfe8cf
    style E fill:#cfe8cf
```

Sources: [AGENTS.md](AGENTS.md#L39-L81)

### Dependency Declaration, Temporary Clones, and Test Concurrency

Three further rules round out the repo-level contract. **Dependency locking** models waiting as a status (`locked`) rather than a retry loop: you declare `Depends on: owner/repo#123` in an issue body so the minted task is born locked, and only the pool's sweep or an explicit `POST /tasks/<id>/dependencies` with an empty list can release it. **Temporary clones** require every PR/issue task to run in its own `/tmp/<repo>-<pr-or-issue>` clone that dies with the task — never in `~/Developer` and never in the forklift checkout. **Test concurrency** caps workers at 2 (`flutter test --concurrency=2`, `dart test -j 2`) because one un-capped fan once drove the shared host to load 260; there is no config-file knob, so the flag must be passed every time.

Sources: [AGENTS.md](AGENTS.md#L83-L173)

### The "Fix It Once, at the Package Level" Principle

Because the maintainers own the whole `zuraffa_*` ecosystem, a defect in a shared package is fixed **in the package, once** — never patched around in each consumer. A fix that lands in only one app is explicitly called "an incomplete fix." When a change spans repos, you declare the dependency so the consumer's task stays `locked` until the package's PR merges. This is the orchestration mechanism that makes "solve it once, at the layer that owns it" enforceable rather than aspirational.

Sources: [AGENTS.md](AGENTS.md#L117-L133)

### The Dependency Bump Rule Before Release

Publishing without a dependency bump is treated as a **no-op release**. Before any release you must resolve the lockfile (`rm -f pubspec.lock && dart pub get`), align declared caret constraints to what actually resolved, then run `dart pub outdated` to find held-back upgrades. The rule is precise: a publish **continues as normal** even when upgrades are available — you do not block the release — but you **MUST file a GitHub chore issue** listing the package names, current and available versions, and whether a constraint or transitive pin holds it. A publish that silently leaves upgrades on the table "is not a smaller publish; it is a publish nobody knows is stale."

Sources: [AGENTS.md](AGENTS.md#L175-L215)

## Spec-Kit Constitution Governance

The `.specify/` directory is the operational heart of spec-driven governance. It was initialized with the **kimi** integration (skills mode enabled, sequential feature numbering, `sh` scripts, Spec-Kit v1.0.6). The constitution itself lives at `.specify/memory/constitution.md`, and a template scaffold plus a SHA-256 integrity record (`.constitution-template.json`) back it. In this repository the constitution is still in its **unfilled template state** — every `[PRINCIPLE_N_NAME]` and `[SECTION_N_NAME]` placeholder is intact — which means the project has adopted the Spec-Kit governance *structure* but has not yet ratified project-specific principles.

```mermaid
flowchart TD
    A[".specify/init-options.json<br/>kimi, skills, sh"] --> B["Templates<br/>.specify/templates/*.md"]
    B --> C["Constitution<br/>.specify/memory/constitution.md"]
    C --> D["Workflows<br/>.specify/workflows/speckit"]
    D --> E["Scripts<br/>.specify/scripts/bash/*.sh"]
    E --> F["Feature Specs<br/>specs/&lt;feature&gt;/"]
```

The `speckit-constitution` skill defines how the constitution is amended: it resolves the active template via `resolve-template.sh`, replaces every `[ALL_CAPS_IDENTIFIER]` placeholder, and — critically — **increments the version semantically**: MAJOR for backward-incompatible principle removals, MINOR for new principles, PATCH for clarifications. It also produces a temporary "Sync Impact Report" HTML comment for human review that must be removed before commit. The skill enforces a strict **scope guard**: it must not create, modify, or delete application source files, tests, or deployment files — only the constitution itself.

Sources: [.specify/init-options.json](.specify/init-options.json#L1-L10), [constitution.md](.specify/memory/constitution.md#L1-L51), [speckit-constitution SKILL.md](.kimi-code/skills/speckit-constitution/SKILL.md#L19-L145)

The workflow registry confirms a single installed workflow, `speckit` ("Full SDD Cycle", v1.0.1), whose `workflow.yml` defines the gated pipeline: `specify → review-spec (gate) → plan → review-plan (gate) → tasks → implement`. The two `type: gate` steps with `on_reject: abort` are the human approval checkpoints — a rejected spec or plan aborts the entire run. This is governance by construction: you cannot skip from spec to implementation without passing a review gate.

Sources: [workflow-registry.json](.specify/workflows/workflow-registry.json#L1-L13), [workflow.yml](.specify/workflows/speckit/workflow.yml#L39-L75)

## TDD Extension Governance

The TDD extension (`.specify/extensions/tdd`, v1.1.2) is the layer that governs *how code is written*, and it is wired into the Spec-Kit lifecycle through **hooks**. The `extension.yml` declares four commands (`speckit.tdd.setup`, `.plan`, `.run`, `.verify`) and three hooks. The most important is `before_implement`, which is **`optional: false` on purpose** — Spec-Kit only waits for a non-optional hook, and the comment in the file explains that an optional pre-hook would let `/speckit.implement` write the whole feature in one run, which is exactly the failure the hook exists to prevent.

| Hook | Command | Optional | Purpose |
| --- | --- | --- | --- |
| `after_tasks` | `speckit.tdd.plan` | true | Derive test list from spec/plan |
| `before_implement` | `speckit.tdd.run` | **false** | Drive red-green-refactor first |
| `after_implement` | `speckit.tdd.verify` | true | Audit TDD discipline + mutation |

Sources: [extension.yml](.specify/extensions/tdd/extension.yml#L20-L54)

The TDD playbook codifies two ideas that carry the whole discipline: **"the test list is the plan"** and **"a test only counts if it can fail."** The loop is double-loop (outer acceptance tests measured in hours, inner unit tests in minutes), and every cycle must record a *valid red* — a failure because the behavior is missing — before any green. The playbook includes an explicit table of invalid reds (syntax errors, first-run passes, suite-won't-start) with required responses, and a **deliberate mutant** check: break the implementation in the smallest way, confirm the test fails, then restore. A test that still passes with the mutant in place is worthless and must be rewritten.

Sources: [tdd-loop-playbook.md](.specify/extensions/tdd/templates/tdd-loop-playbook.md#L8-L126)

The TDD state is tracked in three append-only/rewritable artifacts per feature under `specs/<feature>/tdd/`: `test-list.md` (the plan, with behavior ids `A1`/`U1` and states `PENDING`/`RED`/`GREEN`/`DONE`/`BASELINE`/`BLOCKED`/`DROPPED`), `cycle-log.md` (append-only evidence, one entry per cycle), and `verification.md` (the audit report). The template is emphatic that "a list without a log is a wish, and a log without a list is a diary." The `tdd-profile.md` records the exact verified commands for this repo's Dart stack — single test `dart test -n "{name}"`, suite `dart test`, coverage `dart test --coverage=coverage`, mutation `dart run mutation_test` — and warns that `dart test` on an empty directory exits 0, so the loop must treat "No tests ran." as **red, never green**.

Sources: [tdd-test-list-template.md](.specify/extensions/tdd/templates/tdd-test-list-template.md#L1-L96), [tdd-profile.md](.specify/memory/tdd-profile.md#L1-L94)

The feature `001-v6-dashboard-migration` demonstrates the governance artifacts in practice: its `verification.md` records a `PASS_WITH_GAPS` verdict with 34 behaviors (5 acceptance, 29 unit), 14 proven by deliberate mutant, 0 test-after, 4/4 criteria covered, and a scoped mutation score of 12/30 (40%, rating D) with survivors triaged as equivalent mutants. This is the audit output that `/speckit.tdd.verify` produces — evidence, not assertion.

Sources: [verification.md](specs/001-v6-dashboard-migration/tdd/verification.md#L1-L109)

## Contribution and Release Workflow

Contribution to this repo is inseparable from its release pipeline, because the **mono-version policy** requires every package in the zuraffa fleet to share one version number. `PUBLISH.md` documents the five-package publish order (app package first, since the federated adapters declare it hosted) and the three-script flow: `prepare_for_publish.sh` (creates `publish-<version>` branch, bumps versions and in-family constraints, propagates the root CHANGELOG entry), `publish.sh` (dry-run + publish per package with propagation waits), and `push_to_master.sh -f` (merges to master, tags, pushes, deletes the branch).

```mermaid
flowchart LR
    A["Write CHANGELOG<br/>`## &lt;version&gt;` at top"] --> B["prepare_for_publish.sh<br/>&lt;version&gt;"]
    B --> C["git push<br/>publish-&lt;version&gt;"]
    C --> D["publish.sh<br/>(10-30 min)"]
    D --> E["push_to_master.sh -f<br/>merge + tag + push"]
```

Two contribution rules bind directly to this pipeline. First, the CHANGELOG follows **Keep a Changelog** + **Semantic Versioning**, and every release note is a `## <version>` entry at the *top* of the root `CHANGELOG.md` before `prepare_for_publish.sh` runs. Second, whenever a version is updated, the install guide in `README.md` **must** be updated to that release version in the same change — a rule stated explicitly at the bottom of `PUBLISH.md`. The pre-flight sanity gate is `dart test` in the core package, `flutter test` in the others, and `dart analyze` everywhere.

Sources: [PUBLISH.md](PUBLISH.md#L1-L40), [CHANGELOG.md](CHANGELOG.md#L42-L61), [push_to_master.sh](scripts/push_to_master.sh#L1-L24)

## Governance Artifacts Quick Reference

The table below maps every governance artifact to its role, so you can find the right file when a question arises. Artifacts marked "template state" are scaffolds that have not yet been filled with project-specific content.

| Artifact | Path | Role | State |
| --- | --- | --- | --- |
| Fleet pointer | `AGENTS.md` (top block) | Loads `~/.agents/AGENTS.md` first | Active |
| Repo hard rules | `AGENTS.md` | Six marker-delimited rule blocks | Active |
| Constitution | `.specify/memory/constitution.md` | Project principles + governance | Template state |
| Constitution template | `.specify/templates/constitution-template.md` | Scaffold for amendments | Template |
| Integration config | `.specify/init-options.json`, `integration.json` | kimi + skills + sh | Active |
| Workflow | `.specify/workflows/speckit/workflow.yml` | Gated SDD cycle | Active |
| TDD extension | `.specify/extensions/tdd/extension.yml` | Hooks + commands | Active |
| TDD profile | `.specify/memory/tdd-profile.md` | Verified Dart commands | Active |
| TDD playbook | `.specify/extensions/tdd/templates/tdd-loop-playbook.md` | Red-green-refactor discipline | Active |
| Release config | `PUBLISH.md` | Publish order + scripts | Active |
| Changelog | `CHANGELOG.md` | Keep a Changelog + SemVer | Active |

Sources: [AGENTS.md](AGENTS.md#L1-L215), [PUBLISH.md](PUBLISH.md#L1-L40), [extension.yml](.specify/extensions/tdd/extension.yml#L1-L69)

## Where to Go Next

You have now seen the full governance stack, from the fleet-level pointer down to the per-feature TDD audit. To see how these rules are applied to actual code, continue with the testing and release pages, then the architectural overview that ties the packages together.

- For the test discipline in action, read [Test Strategy, In-Memory Fakes, and Mutation Testing](23-test-strategy-in-memory-fakes-and-mutation-testing).
- For the spec-driven workflow that the constitution governs, read [Spec-Kit TDD Workflow and Feature Specifications](24-spec-kit-tdd-workflow-and-feature-specifications).
- For the release pipeline this page references, read [Automated Multi-Package Publishing Pipeline](25-automated-multi-package-publishing-pipeline).
- For the big-picture architecture these rules protect, read [Architectural Overview and Zuraffa v6 Ecosystem Integration](9-architectural-overview-and-zuraffa-v6-ecosystem-integration).