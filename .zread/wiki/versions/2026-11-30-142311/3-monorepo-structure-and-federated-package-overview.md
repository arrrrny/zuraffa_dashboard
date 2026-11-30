This page is the map before the territory. Before you install anything or write a single widget, you need to know that `zuraffa_dashboard` is not one package but **five coordinated packages** living in one repository, and that the way they fit together is what gives you a free upgrade from in-memory layouts to real on-device persistence. By the end of this page you will be able to look at the repository tree, name each package's job, and predict what happens at app startup depending on which packages you depend on.

## What "Monorepo" Means Here

A **monorepo** is a single Git repository that holds several independently publishable packages. This repository has no root `pubspec.yaml` and no workspace tool such as Melos; instead each package under `packages/` is a self-contained Dart or Flutter package with its own `pubspec.yaml`, its own tests, and its own `CHANGELOG.md`. The repository root carries only the shared, cross-cutting files: the ecosystem-facing `README.md`, the fleet-wide `CHANGELOG.md`, the release workflow in `PUBLISH.md`, the agent governance rules in `AGENTS.md`, the publish automation in `scripts/`, and the spec-kit feature specifications in `specs/`. The README summarizes this layout in four lines, and the original implementation plan records the deliberate decision to copy the ecosystem's approved sibling layout rather than invent a new one.

Sources: [README.md](README.md#L64-L71), [plan.md](specs/001-v6-dashboard-migration/plan.md#L134-L138)

The single most important consequence of the monorepo shape is the **mono version policy**: every package in the family ships at the same version number, currently `7.6.1`, and a release bumps all five together. That is why you will see the identical version string in all five manifests and in the example app, and why the publish scripts iterate over a hard-coded ordered list of package names rather than discovering them dynamically.

Sources: [PUBLISH.md](PUBLISH.md#L8-L14), [prepare_for_publish.sh](scripts/prepare_for_publish.sh#L25-L31)

## The Five Packages and Their Layers

The family is a textbook **federated plugin** layout: one app-facing core, one platform-interface contract, and three platform implementations. The table below is the whole system on one screen; each row is expanded in the sections that follow.

| Package | Layer | Depends on | Native backing | Default persistence |
| --- | --- | --- | --- | --- |
| `zuraffa_dashboard` | App-facing core (pure Dart) | `zuraffa`, `zorphy_annotation`, `json_annotation` | none | `InMemoryDashboardAdapter` |
| `zuraffa_dashboard_platform_interface` | Contract (Flutter) | `plugin_platform_interface`, `zuraffa_dashboard` | none (defines the channel) | `DefaultZuraffaDashboardPlatform` (no-op) |
| `zuraffa_dashboard_android` | Platform impl | both packages above | Kotlin, SharedPreferences | real, via MethodChannel |
| `zuraffa_dashboard_ios` | Platform impl | both packages above | Swift, NSUserDefaults | real, via MethodChannel |
| `zuraffa_dashboard_macos` | Platform impl | both packages above | Swift, NSUserDefaults | real, via MethodChannel |

Sources: [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L1-L33), [pubspec.yaml](packages/zuraffa_dashboard_platform_interface/pubspec.yaml#L1-L38), [pubspec.yaml](packages/zuraffa_dashboard_android/pubspec.yaml#L12-L25), [pubspec.yaml](packages/zuraffa_dashboard_ios/pubspec.yaml#L12-L24), [pubspec.yaml](packages/zuraffa_dashboard_macos/pubspec.yaml#L12-L24)

### The core package is pure Dart on purpose

`zuraffa_dashboard` declares only Dart dependencies — no `flutter` SDK stanza — and its environment is `sdk: ^3.11.0` alone. This is a hard architectural constraint, not an accident: because the core never imports Flutter, its entire test suite runs on `dart test` with no device, no emulator, and no platform channel. Everything you will read about in the tutorials — entities, repositories, the nine use cases, the `DashboardService` facade, and the GetIt registration — lives inside this one package, organized as `domain/`, `data/`, and `di/` under `lib/src/`, with a single export barrel at `lib/zuraffa_dashboard.dart`.

Sources: [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L6-L12), [plan.md](specs/001-v6-dashboard-migration/plan.md#L45-L47), [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L1-L46)

### The platform interface is the contract, not an implementation

`zuraffa_dashboard_platform_interface` is the first package that is allowed to depend on Flutter, and it adds `plugin_platform_interface: ^2.1.8`. It contains exactly three source files: the abstract `ZuraffaDashboardPlatform` contract with its safe `DefaultZuraffaDashboardPlatform` fallback, the `MethodChannelZuraffaDashboard` client that invokes the channel named `zuraffa_dashboard`, and `MethodChannelDashboardAdapter`, which translates between the native wire format and the core package's pure-Dart `DashboardPort`. Think of this package as a promise: four methods (`loadLayouts`, `saveLayout`, `removeLayout`, `removeAll`) that every platform must honour identically.

Sources: [zuraffa_dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/zuraffa_dashboard_platform_interface.dart#L1-L15), [dashboard_platform_interface.dart](packages/zuraffa_dashboard_platform_interface/lib/src/dashboard_platform_interface.dart#L4-L53), [method_channel_zuraffa_dashboard.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_zuraffa_dashboard.dart#L9-L39)

### The three platform packages are interchangeable siblings

The Android, iOS, and macOS packages are structurally identical twins. Each one is a Flutter plugin whose `pubspec.yaml` declares `implements: zuraffa_dashboard` plus a `dartPluginClass`, each one ships a single Dart file whose only job is a `registerWith()` method, and each one ships one native source file. Android uses Kotlin with SharedPreferences under the `zuraffa_dashboard.` key prefix; iOS and macOS use Swift with `UserDefaults` and the same prefix. The native side is deliberately "dumb" about the payload — it persists the JSON exactly as received and forwards unknown fields untouched, which is what makes the wire format forward-compatible.

Sources: [pubspec.yaml](packages/zuraffa_dashboard_android/pubspec.yaml#L12-L19), [zuraffa_dashboard_android.dart](packages/zuraffa_dashboard_android/lib/zuraffa_dashboard_android.dart#L1-L14), [ZuraffaDashboardPlugin.kt](packages/zuraffa_dashboard_android/android/src/main/kotlin/com/zuraffa/dashboard/ZuraffaDashboardPlugin.kt#L13-L34), [SwiftZuraffaDashboardPlugin.swift](packages/zuraffa_dashboard_ios/ios/Classes/SwiftZuraffaDashboardPlugin.swift#L4-L19)

## How the Pieces Depend on Each Other

The dependency arrows all point in one direction, which is what keeps the core testable and the platform packages swappable. Read the diagram from the bottom up: the framework `zuraffa` sits underneath the core, the platform interface sits on top of the core, and the three platform implementations sit on top of both.

```mermaid
graph TD
    Z["zuraffa<br/>(framework: GetIt, UseCase)"]
    CORE["zuraffa_dashboard<br/>pure Dart core"]
    PPI["plugin_platform_interface"]
    PI["zuraffa_dashboard_platform_interface<br/>MethodChannel contract"]
    AND["zuraffa_dashboard_android"]
    IOS["zuraffa_dashboard_ios"]
    MAC["zuraffa_dashboard_macos"]

    CORE --> Z
    PI --> CORE
    PI --> PPI
    AND --> CORE
    AND --> PI
    IOS --> CORE
    IOS --> PI
    MAC --> CORE
    MAC --> PI
```

Two rules fall out of this shape and are worth internalizing early. First, **dependencies never point back at the core from below** — the core knows nothing about Android, iOS, or macOS, and it never imports the platform interface. Second, **the platform interface depends on the core**, not the other way round, because its adapter must construct real `DashboardTile` objects when decoding the wire format. If you ever find yourself wanting to import a platform package from core code, that is the signal that the capability belongs in the core or the interface instead.

Sources: [pubspec.yaml](packages/zuraffa_dashboard_platform_interface/pubspec.yaml#L13-L17), [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L1-L24)

## Repository Layout at a Glance

```text
zuraffa_dashboard/                          # repo root — no pubspec.yaml
├── README.md  CHANGELOG.md  LICENSE  PUBLISH.md  AGENTS.md
├── packages/
│   ├── zuraffa_dashboard/                  # PURE DART core
│   │   ├── lib/zuraffa_dashboard.dart      # single export barrel
│   │   ├── lib/src/{domain,data,di}/       # entities, repos, use cases, DI
│   │   ├── build.yaml                      # zorphy + json_serializable
│   │   ├── test/                           # dart test
│   │   └── example/                        # Flutter host app (never published)
│   ├── zuraffa_dashboard_platform_interface/
│   │   └── lib/src/                        # contract + MethodChannel + adapter
│   ├── zuraffa_dashboard_android/
│   │   ├── lib/zuraffa_dashboard_android.dart
│   │   └── android/…/ZuraffaDashboardPlugin.kt
│   ├── zuraffa_dashboard_ios/
│   │   ├── lib/zuraffa_dashboard_ios.dart
│   │   └── ios/{Classes/SwiftZuraffaDashboardPlugin.swift, *.podspec}
│   └── zuraffa_dashboard_macos/
│       ├── lib/zuraffa_dashboard_macos.dart
│       └── macos/{Classes/SwiftZuraffaDashboardPlugin.swift, *.podspec}
├── scripts/                                # prepare → publish → push_to_master
└── specs/001-v6-dashboard-migration/       # spec-kit feature artifacts
```

Sources: [plan.md](specs/001-v6-dashboard-migration/plan.md#L84-L126), [README.md](README.md#L64-L71)

Notice what is **not** in the tree: there is no root `lib/`, no root `android/`, and no root `pubspec.yaml`. The plan explicitly records that the original `zfa setup` app scaffold at the root was removed and the example app was relocated under `packages/zuraffa_dashboard/example/`, so the repository root is purely organizational.

Sources: [plan.md](specs/001-v6-dashboard-migration/plan.md#L128-L132)

## The Registration Seam: How Persistence Switches Itself On

This is the mechanism that makes the federated layout worth the extra packages, and it is the single idea to take away from this page. The core package defines a module-level, nullable **factory variable** named `_platformDashboardPortFactory` together with a setter `setPlatformDashboardPortFactory`. When `registerDashboardDependencies` runs and the caller did not inject a `DashboardPort` explicitly, the core calls `_defaultDashboardPort()`, which returns the platform package's real adapter if one registered, and otherwise falls back to `InMemoryDashboardAdapter`.

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L20-L41), [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L56-L60)

Each platform package's `registerWith()` does exactly two things: it installs the MethodChannel client as the platform interface's singleton instance, and it installs the adapter factory. Flutter calls `registerWith()` automatically at app start because the package declares a `dartPluginClass`. The three implementations are line-for-line identical apart from the class name.

Sources: [zuraffa_dashboard_android.dart](packages/zuraffa_dashboard_android/lib/zuraffa_dashboard_android.dart#L8-L13), [zuraffa_dashboard_ios.dart](packages/zuraffa_dashboard_ios/lib/zuraffa_dashboard_ios.dart#L8-L13), [zuraffa_dashboard_macos.dart](packages/zuraffa_dashboard_macos/lib/zuraffa_dashboard_macos.dart#L8-L13)

```mermaid
flowchart TD
    A["App starts"] --> B{"Any federated package<br/>in the dependency tree?"}
    B -- "No" --> C["factory is null"]
    C --> D["InMemoryDashboardAdapter<br/>layouts live for the process lifetime"]
    B -- "Yes" --> E["Flutter calls registerWith()"]
    E --> F["ZuraffaDashboardPlatform.instance =<br/>MethodChannelZuraffaDashboard()"]
    E --> G["setPlatformDashboardPortFactory(<br/>() => MethodChannelDashboardAdapter())"]
    D --> H["registerDashboardDependencies(getIt)"]
    F --> H
    G --> H
    H --> I["getIt&lt;DashboardService&gt;()"]
```

The practical payoff is stated plainly in the README: depending only on the core keeps layouts in memory for the process lifetime, and adding **any** one of the three federated packages switches the default persistence to native platform preferences at app start with **no host code changes**. You do not choose a backend; you choose a dependency.

Sources: [README.md](README.md#L59-L62), [dashboard_port.dart](packages/zuraffa_dashboard/lib/src/domain/dashboard_port.dart#L3-L23)

## What Each Layer Gives You at Runtime

| If your app depends on… | `DashboardPort` resolves to | Layouts survive an app restart? | Host code changes needed |
| --- | --- | --- | --- |
| core only | `InMemoryDashboardAdapter` | No | none |
| core + `_android` | `MethodChannelDashboardAdapter` → Kotlin | Yes, SharedPreferences | none |
| core + `_ios` | `MethodChannelDashboardAdapter` → Swift | Yes, NSUserDefaults | none |
| core + `_macos` | `MethodChannelDashboardAdapter` → Swift | Yes, NSUserDefaults | none |
| core + any, with explicit `port:` | whatever you inject | your call | one constructor argument |

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L50-L57), [in_memory_dashboard_adapter.dart](packages/zuraffa_dashboard/lib/src/data/dashboard/in_memory_dashboard_adapter.dart#L4-L33), [method_channel_dashboard_adapter.dart](packages/zuraffa_dashboard_platform_interface/lib/src/method_channel_dashboard_adapter.dart#L18-L45)

The last row matters for tests: because `registerDashboardDependencies` accepts an optional `port`, a test can inject a fake without any platform package present. That is the same seam the platform packages use, which is why the production path and the test path are structurally identical.

Sources: [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L50-L55), [plan.md](specs/001-v6-dashboard-migration/plan.md#L136-L138)

## Local Development and the Publish Order

Because there is no workspace tool, local development against sibling packages rides a **gitignored `pubspec_overrides.yaml`** rather than committed `path:` stanzas — the manifests deliberately avoid sibling path overrides because pub does not strip `dependency_overrides` when publishing, and committed path stanzas would poison the published archive. The example app is the integration proof: it declares all five packages plus `get_it` and `zuraffa`, is marked `publish_to: 'none'`, and is never published.

Sources: [pubspec.yaml](packages/zuraffa_dashboard_platform_interface/pubspec.yaml#L19-L25), [PUBLISH.md](PUBLISH.md#L33-L34), [pubspec.yaml](packages/zuraffa_dashboard/example/pubspec.yaml#L1-L47)

Release order is dependency order, and the order is fixed: the core publishes first because the platform interface and the three adapters all declare it as a hosted dependency, then the interface, then the three platforms. `scripts/publish.sh` encodes that list explicitly, dry-runs each package, publishes it, and then polls pub.dev until the version propagates before moving to the next package.

Sources: [PUBLISH.md](PUBLISH.md#L8-L13), [publish.sh](scripts/publish.sh#L10-L13)

One more piece of local hygiene is worth knowing: the core's code generation is configured in `build.yaml`, which enables the `zorphy` entity builder and `json_serializable` over `lib/src/**` and `test/**`. Generated companions are produced artifacts, not source you edit by hand.

Sources: [build.yaml](packages/zuraffa_dashboard/build.yaml#L1-L20)

## Where to Go Next

Follow the catalog in order — each page assumes the vocabulary established here.

1. [Setting Up the Core Package and Running the Example App](4-setting-up-the-core-package-and-running-the-example-app) — turn this map into a running app.
2. [Enabling Native Persistence Across Android, iOS, and macOS](5-enabling-native-persistence-across-android-ios-and-macos) — add a federated sibling and watch the default port change.
3. [Architectural Overview and Zuraffa v6 Ecosystem Integration](9-architectural-overview-and-zuraffa-v6-ecosystem-integration) — the full layer-by-layer walkthrough of the core you just mapped.
4. [Automated Multi-Package Publishing Pipeline](25-automated-multi-package-publishing-pipeline) — the release mechanics behind the five-package order.