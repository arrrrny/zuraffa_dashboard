This page explains how the `zuraffa_dashboard` repository turns a natural-language feature request into **verified, test-driven code** using GitHub's Spec-Kit (Spec-Driven Development) augmented by a language-agnostic **TDD extension**. It is an explanation-oriented tour: the artifacts a feature produces, the four `/speckit.tdd.*` commands that drive them, the double-loop discipline that keeps tests honest, and a worked reading of the real `001-v6-dashboard-migration` feature that migrated this package onto Zuraffa v6. By the end you will understand not just *which files exist* but *why each one exists* and *what evidence it carries*.

Sources: [extension.yml](.specify/extensions/tdd/extension.yml#L1-L33), [README.md](.specify/extensions/tdd/README.md#L1-L22)

## Where TDD Sits in the Spec-Kit Lifecycle

Spec-Kit is a **specification-first** pipeline: you describe *what* to build before any agent writes *how*. The bundled `speckit` workflow encodes the canonical sequence — `specify → plan → tasks → implement` — with human **review gates** that abort the run on rejection, so a spec or plan must be explicitly approved before the next stage begins. The workflow declares a minimum `speckit_version` and treats the four core commands as the contract every integration must provide.

```mermaid
flowchart LR
    A["/speckit.specify<br/>spec.md"] --> G1{review-spec<br/>gate}
    G1 -->|approve| B["/speckit.plan<br/>plan.md"]
    G1 -->|reject| X[abort]
    B --> G2{review-plan<br/>gate}
    G2 -->|approve| C["/speckit.tasks<br/>tasks.md"]
    G2 -->|reject| X
    C --> D["/speckit.implement<br/>source + tests"]
```

The TDD extension does not replace this pipeline; it **wraps the implementation phase** with a test-first loop and an audit. Its own README frames the problem precisely: spec-driven development produces a good specification and then hands it to an agent that "writes code and tests together," and that is exactly where the guarantee leaks — tests written alongside code tend to pass while proving very little. The extension closes that gap with **evidence rather than trust**. It contributes four commands (`setup`, `plan`, `run`, `verify`) and three lifecycle **hooks** that fire the right command at the right moment.

Sources: [workflow.yml](.specify/workflows/speckit/workflow.yml#L39-L75), [extension.yml](.specify/extensions/tdd/extension.yml#L20-L54), [README.md](.specify/extensions/tdd/README.md#L9-L22)

## Anatomy of the TDD Extension

The extension is a versioned, installable unit (`tdd` v1.1.2) registered in the extension registry alongside `git`, `bug`, `chore`, and others. Its manifest declares the four commands it provides and — critically — three hooks that wire those commands into the core lifecycle. The hooks are the mechanism that makes TDD *mandatory* rather than *optional*: `after_tasks` (optional) offers to derive the test list, `before_implement` (**not optional**, and it *waits*) drives the red-green loop before any implementation is written, and `after_implement` (optional) offers the audit. The manifest is explicit about why `before_implement` is non-optional: spec-kit only waits for a hook whose `optional` flag is `false`, and an optional pre-hook would print its offer while `/speckit.implement` wrote the whole feature in the same run — "the exact failure this hook exists to prevent."

| Command | Role | Primary writes |
| --- | --- | --- |
| `/speckit.tdd.setup` | Detect the test stack, **prove each command by running it** | `.specify/memory/tdd-profile.md`, constitution principle |
| `/speckit.tdd.plan` | Derive the test list from `spec.md`+`plan.md`; make test tasks mandatory & ordered | `tdd/test-list.md`, `tdd/cycle-log.md`, `tasks.md` |
| `/speckit.tdd.run` | Drive red-green-refactor one behavior at a time | tests, source, `tdd/cycle-log.md`, ticks `tasks.md` |
| `/speckit.tdd.verify` | Audit discipline & test strength from cold context | `tdd/verification.md`, remediation in `tasks.md` |

Sources: [extension.yml](.specify/extensions/tdd/extension.yml#L20-L54), [.registry](.specify/extensions/.registry#L74-L90), [README.md](.specify/extensions/tdd/README.md#L45-L59)

## The Feature Specification: `spec.md`

Every feature begins as a specification written in the shape the `spec-template.md` prescribes. The `001-v6-dashboard-migration` spec is a fully-realized example: YAML frontmatter carries the machine-readable status (`feature`, `issue`, `epic`, `status: implemented`), and the body is organized into **Summary → Motivation → User stories → Functional requirements → Hard constraints → Key entities → Success criteria → Assumptions**. The two sections that matter most downstream are the **functional requirements** (`FR-001`…`FR-010`) and the **success criteria** (`SC-001`…`SC-004`), because the TDD test list derives its behaviors *from these ids* — every behavior must trace back to an `FR` or `SC`, and a behavior that traces to nothing is either a spec gap or scope creep.

The spec is deliberately technology-agnostic in its requirements, but this feature is a **brownfield migration** where the technology *is* the deliverable, so names like Zuraffa and Zorphy appear only where they are the target. The companion `checklists/requirements.md` records that the spec passed its quality gate (no `[NEEDS CLARIFICATION]` markers, measurable success criteria, bounded scope) before `/speckit.plan` ran.

Sources: [spec.md](specs/001-v6-dashboard-migration/spec.md#L1-L139), [requirements.md](specs/001-v6-dashboard-migration/checklists/requirements.md#L1-L40)

## The Stack Profile: Staying Language-Agnostic

The extension's central design claim is that **nothing in the loop knows what ecosystem you are in**. It achieves this by reading exact commands from one file, `.specify/memory/tdd-profile.md`, which `/speckit.tdd.setup` writes once per repository after *running every command to prove it works*. The governing rule is blunt: "A wrong profile is worse than a missing one" — a single-test command that silently matches nothing turns every red into a false green.

The profile defines six capabilities in priority order. The first three are **required** (the loop cannot run without them); the last three raise the ceiling on what the loop can *prove*.

| Capability | Used for | Required |
| --- | --- | --- |
| Run one test by name | Proving the new behavior fails in isolation | Yes |
| Run the whole suite | Proving nothing else broke | Yes |
| Report failures usefully | Distinguishing an assertion failure from a broken file | Yes |
| Coverage | Finding behavior with no test | No |
| Mutation testing | Proving tests catch a bug, not just execute code | No |
| Property-based testing | Expressing invariants across all inputs | No |

For this repository the detected stack is **Dart** (`package:test`), running from `packages/zuraffa_dashboard` with `dart test -n "{name}"` for a single test and `dart test` for the suite. The profile honestly records absent capabilities as `null` rather than guessing: no acceptance/e2e runner, no property library (`glados` absent from the lock), no contract or approval tool. It also names the **exemplar** test file and the **helpers** a new test must reuse — here the production `InMemoryDashboardAdapter` doubles as the in-memory fake, and the profile explicitly forbids adding a mocking library.

Sources: [tdd-stack-profile.md](.specify/extensions/tdd/templates/tdd-stack-profile.md#L11-L31), [tdd-profile.md](.specify/memory/tdd-profile.md#L1-L56), [speckit.tdd.setup.md](.specify/extensions/tdd/commands/speckit.tdd.setup.md#L116-L139)

## The Test List and the Cycle Log: Plan-Phase Artifacts

`/speckit.tdd.plan` converts the specification into two companion artifacts that live under `specs/<feature>/tdd/`. They are **separate on purpose**: the *test list* is the plan (rewritten as understanding evolves), and the *cycle log* is the append-only evidence (what actually failed, what made it pass). The template's aphorism captures the relationship — "A list without a log is a wish, and a log without a list is a diary."

The test list is a **double loop**. The **outer loop** holds one acceptance behavior (`A1`, `A2`, …) per success criterion, each observable through the feature's *real entry point*. The **inner loop** holds unit behaviors (`U1`, `U2`, …) grouped by the `plan.md` component that owns them. Every row carries a stable id, a one-line observable behavior, a `traces` value (the `FR`/`SC` it serves), a `kind`, a `state`, and the test that satisfies it.

```mermaid
flowchart TB
    subgraph OUTER["Outer loop (hours) — acceptance behaviors A1..A5"]
        A0[pick next acceptance behavior] --> A1[write acceptance test → RED]
        A1 --> A5[acceptance test → GREEN]
    end
    subgraph INNER["Inner loop (minutes) — unit behaviors U1..U29"]
        U0[pick next unit behavior] --> U1[write one unit test → RED]
        U1 --> U2[smallest change → GREEN]
        U2 --> U3[refactor while green]
        U3 --> U0
    end
    A1 -. units beneath it .-> INNER
    INNER --> A5
```

The `state` column is a small state machine — `PENDING → RED → GREEN → DONE`, plus `BASELINE` (characterization), `BLOCKED`, and `DROPPED`. `RED` is explicitly a *working* state, not a resting one: a list left with a `RED` behavior at session end is reported as an unfinished cycle. The `kind` column (`example`, `property`, `contract`, `approval`, `characterization`) declares the test shape, and anything beyond `example` requires the matching tool to be present in the profile.

Sources: [tdd-test-list-template.md](.specify/extensions/tdd/templates/tdd-test-list-template.md#L1-L96), [tdd-loop-playbook.md](.specify/extensions/tdd/templates/tdd-loop-playbook.md#L19-L47), [test-list.md](specs/001-v6-dashboard-migration/tdd/test-list.md#L21-L96)

## The Red-Green-Refactor Loop: Run-Phase Discipline

`/speckit.tdd.run` is the **only** command that writes tests and source code, and it does so under a discipline that is the whole point: *the test is written first, observed failing, and the failure output recorded before the implementation exists.* The playbook reduces TDD to two ideas — "the test list is the plan" and "a test only counts if it can fail" — and then a five-step cycle: **write one test → prove red for the right reason → green by the smallest change → refactor while green → record and commit**.

The most important concept for an intermediate reader is the **"valid red."** A red only counts if it fails *because the behavior is missing*: an assertion failure with expected/actual values, a deliberate "not implemented" stub signal, or — only when the language forces it — an unresolved-symbol error that you resolve with a minimal stub before recording the *resulting* assertion failure. The playbook enumerates the invalid reds and their required responses in a table, and the single most important guard is the **deliberate-mutant check**: when a test passes on the first run, you break the implementation in the smallest way that should violate the behavior, confirm the test now fails, then restore exactly. If the test still passes with the mutant in place, the test is worthless and must be rewritten.

| Symptom | Meaning | Required response |
| --- | --- | --- |
| Test-file syntax error / wrong import | The test is broken, not the code | Fix the test, re-run for a real red |
| Test passes on first run | Behavior already exists, or asserts nothing | Deliberate-mutant check; if it exists, mark covered |
| Suite cannot start | Profile is wrong or stale | Fix the profile first |
| Unrelated failing test | Pre-existing breakage | Record baseline, do not blame this cycle |

The loop's hard rules forbid the shortcuts that make a green suite meaningless: never weaken/skip/delete a test to reach green, never commit on red, never install a dependency to make a test writable, and stay inside the feature's scope. When code and test disagree, `spec.md` decides which is wrong — not the author's convenience.

Sources: [speckit.tdd.run.md](.specify/extensions/tdd/commands/speckit.tdd.run.md#L53-L88), [tdd-loop-playbook.md](.specify/extensions/tdd/templates/tdd-loop-playbook.md#L94-L152), [speckit.tdd.run.md](.specify/extensions/tdd/commands/speckit.tdd.run.md#L193-L226)

## The Audit: Verify-Phase Grading

`/speckit.tdd.verify` exists because **a loop cannot grade itself** — the session that wrote the tests fills in every gap from memory, so the gaps that matter are invisible to it. The auditor reads the artifacts *cold* and **fails closed**: missing evidence is a gap, never an assumption of compliance. It answers five questions in order, and a failure in an earlier question makes the later ones less meaningful: Did the tests come first? Do they assert behavior? Would they catch a bug? Is every requirement covered? Are the tests worth keeping?

The audit triangulates **three independent evidence sources**, and disagreement between them is itself a finding. The git history wins over the self-reported cycle log about *ordering*, and the files as they stand win over both about *what is asserted today*.

| Evidence source | Answers | Can be wrong because |
| --- | --- | --- |
| `tdd/cycle-log.md` | What the loop claims happened, with red output | It is self-reported |
| Git history for the branch | The order test and source files actually changed | Squashed/amended commits lose order |
| Test and source files as they stand | What the tests actually assert today | Cannot show what came first |

Each behavior is classified as `PROVEN`, `LIKELY`, `TEST_AFTER`, `NO_TEST`, or `NOT_APPLICABLE`, and the feature receives one of four verdicts. Test strength is measured by **mutation testing** where a tool exists (scoped to changed files, survivors triaged, equivalent mutants judged rather than reported raw) and by **deliberate mutants** on the highest-risk behaviors where it does not. The verdict table is strict: any `HIGH` smell, any `TEST_AFTER`/`NO_TEST` behavior, any weakened existing test, any uncovered criterion, or any surviving mutant inside a `DONE` behavior forces a `FAIL`.

| Verdict | Conditions (abridged) |
| --- | --- |
| `PASS` | Every behavior PROVEN/LIKELY; no HIGH smells; every criterion has an end-to-end test; survivors triaged |
| `PASS_WITH_GAPS` | No HIGH smells, no untested criteria, but weak evidence (LIKELY, unmeasured mutation) |
| `FAIL` | Any HIGH smell, TEST_AFTER/NO_TEST, weakened test, uncovered criterion, or survivor in a DONE behavior |
| `BLOCKED` | Audit could not run (no runner, red baseline, no test list) |

Sources: [tdd-test-quality-rubric.md](.specify/extensions/tdd/templates/tdd-test-quality-rubric.md#L14-L57), [tdd-test-quality-rubric.md](.specify/extensions/tdd/templates/tdd-test-quality-rubric.md#L189-L200), [speckit.tdd.verify.md](.specify/extensions/tdd/commands/speckit.tdd.verify.md#L1-L16)

## Worked Reading: Feature `001-v6-dashboard-migration`

The repository ships one fully-executed feature, and its `tdd/` artifacts are the best possible documentation of the workflow because they are real, not illustrative. The **test list** contains 34 behaviors: 5 outer acceptance behaviors (`A1`–`A5`, one per success criterion) and 29 inner unit behaviors (`U1`–`U29`) grouped by component. It was planned `inside-out` — the correct classification for a *pure library* with no user-visible surface of its own — so the acceptance suites run *after* their units are `DONE`.

The **cycle log** is the evidence ledger: 33 numbered cycles plus a baseline, each recording the exact red command and its shortest decisive failure line, what made it green, and the refactor outcome. Reading it is a masterclass in honest TDD. Cycle 1 records a language-level red (`Error: Method not found: 'Dashboard'.`) resolved with a minimal stub; Cycle 4 records a **test-correction step taken before green** with a stated reason (the generated `==` compares collections by identity, so whole-object equality was replaced with field-wise assertions — "nothing weakened"); Cycles 2, 5, 7, 8, and others record **deliberate-mutant checks** where a first-run pass was validated by breaking the implementation and observing the failure.

The **verification report** grades the result `PASS_WITH_GAPS` with a transparent frontmatter of countable facts: 34 behaviors (14 PROVEN, 17 LIKELY, 3 NOT_APPLICABLE), 0 test-after, 0 high smells, 2 medium smells, all 4 criteria covered, and a scoped mutation score of 12/30 (40%, rating D) that the report *triages* rather than hides — explaining that the raw number is dominated by integer-equivalent boundary mutants. The two MEDIUM findings (unpinned error-message metadata, and mutation measured over only 2 of the behavior files) were converted into remediation tasks `T053`/`T054` appended to `tasks.md` as a dedicated phase.

| Metric | Value |
| --- | --- |
| Behaviors (acceptance / unit) | 34 (5 / 29) |
| Test-first evidence | 14 PROVEN · 17 LIKELY · 0 TEST_AFTER |
| Criteria covered | 4 / 4 |
| High / medium smells | 0 / 2 |
| Mutation (scoped, 2 files) | 12/30 (40%), triaged |
| Verdict | `PASS_WITH_GAPS` |

Sources: [test-list.md](specs/001-v6-dashboard-migration/tdd/test-list.md#L1-L46), [cycle-log.md](specs/001-v6-dashboard-migration/tdd/cycle-log.md#L1-L90), [verification.md](specs/001-v6-dashboard-migration/tdd/verification.md#L1-L57), [tasks.md](specs/001-v6-dashboard-migration/tasks.md#L225-L229)

## How Tasks Bind to Behaviors

The `tasks.md` file is where the specification's plan becomes ordered, executable work — and where the TDD extension exerts its structural influence. `/speckit.tdd.plan` **reorders** the tasks so that every behavior's test task is *mandatory* and precedes its implementation task; it does this without renumbering or rewording existing tasks, inserting `[U3]`-style **behavior-id markers** into task text. That marker is the *only* link between `tasks.md` and the test list: `/speckit.tdd.run` reads it to know which checkbox to tick when a behavior reaches `DONE`, and `/speckit.implement` reads the checkboxes alone to decide what remains. An unticked task the loop already drove would cause a second implementation to be written over freshly test-driven code — which is why ticking is described as "what makes the handoff safe."

In the real feature, the test tasks (`T014`–`T018`, `T027`–`T029`, `T032`–`T034`) each carry their behavior ids and appear in a dedicated "Tests for User Story N (TDD — write first, prove red)" subsection *before* the corresponding implementation tasks. The final acceptance gates (`T048`–`T052`) map one-to-one onto the outer behaviors `A1`–`A5`.

Sources: [tasks.md](specs/001-v6-dashboard-migration/tasks.md#L8-L18), [tasks.md](specs/001-v6-dashboard-migration/tasks.md#L86-L103), [speckit.tdd.run.md](.specify/extensions/tdd/commands/speckit.tdd.run.md#L259-L270)

## Artifact Map and Reading Path

The whole system is legible from one directory tree. Core spec-kit artifacts (`spec.md`, `plan.md`, `tasks.md`) sit beside a `tdd/` folder holding the three TDD artifacts, and the machine-readable stack profile lives centrally under `.specify/memory/`.

```text
specs/001-v6-dashboard-migration/
├── spec.md              # FR-001..FR-010, SC-001..SC-004 (the source of truth)
├── plan.md              # components & boundaries (where inner behaviors attach)
├── tasks.md             # ordered work, [U#] markers, TDD remediation phase
├── checklists/requirements.md   # spec quality gate
├── contracts/           # public-api.md, method-channel-protocol.md
└── tdd/
    ├── test-list.md     # the plan: A1..A5 + U1..U29, traces, states
    ├── cycle-log.md     # append-only evidence: 33 cycles, red→green
    └── verification.md  # the audit: PASS_WITH_GAPS + counts
```

To go deeper on the layers this feature actually built, follow the catalog: [Test Strategy, In-Memory Fakes, and Mutation Testing](23-test-strategy-in-memory-fakes-and-mutation-testing) covers the testing *practice* behind the profile, while [Zorphy Entities: Dashboard, DashboardTile, and TilePlacement](10-zorphy-entities-dashboard-dashboardtile-and-tileplacement) and [Grid Tile Mutation Use Cases: Add, Remove, Move, and Resize](17-grid-tile-mutation-use-cases-add-remove-move-and-resize) show the units that behaviors `U1`–`U22` drove into existence. For the release half of the same feature, see [Automated Multi-Package Publishing Pipeline](25-automated-multi-package-publishing-pipeline), and for the human-facing rules that sit above all of this, see [Fleet Governance, Contribution Rules, and AGENTS.md Guidelines](26-fleet-governance-contribution-rules-and-agents-md-guidelines).