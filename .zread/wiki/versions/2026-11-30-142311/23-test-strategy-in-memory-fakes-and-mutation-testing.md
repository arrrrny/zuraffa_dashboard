Quality assurance in `zuraffa_dashboard` is architected around a strict constraint: the core domain and business logic must remain **pure Dart** with zero platform or I/O dependencies, while still guaranteeing end-to-end correctness across federated native plugins. Rather than relying on heavyweight mocking frameworks or runtime bytecode manipulation, the testing architecture combines **production-grade in-memory fakes**, **binary messenger contract mocks** at the Flutter platform boundary, **fresh dependency injection containers per test**, and **scoped mutation testing** backed by deliberate mutant verification. This page examines the structural pillars of the test strategy, the design of the in-memory test doubles, and the empirical mutation testing methodology used to prove test strength.

## Multi-Layer Test Architecture and Runner Topology

The federated monorepo structure dictates a segmented test execution topology where each package runs its own isolated suite using the runner appropriate to its SDK target. The inner loop operates in `packages/zuraffa_dashboard` using `package:test` (`test: ^1.24.0`) and the Dart VM (`dart test`), completing in approximately 27–30 seconds without requiring `build_runner` because generated `*.zorphy.dart` and `*.g.dart` companions are committed to the repository. Conversely, the platform interface package (`packages/zuraffa_dashboard_platform_interface`) and the example host application (`packages/zuraffa_dashboard/example`) depend on the Flutter SDK and execute via `flutter test` using `flutter_test`, while the three native wrapper packages (`_android`, `_ios`, `_macos`) carry no Dart test directories and rely on channel contract verification plus example host integration tests.

The diagram below illustrates the dependency flow and test runner boundaries across the monorepo. Because `zuraffa_dashboard_platform_interface` depends *down* on `zuraffa_dashboard` for its contract types (`DashboardPort`, `Dashboard`, `DashboardTile`), the core package remains free of Flutter bindings and can be tested at maximum speed on the pure Dart VM.

```mermaid
graph TD
    subgraph CorePureDart["Core Package (packages/zuraffa_dashboard)"]
        Entities["Entities & Zorphy Companions"]
        UseCases["9 Use Cases & DashboardService"]
        Repo["DataDashboardRepository"]
        InMemStore["InMemoryDashboardStore & DataSource"]
        InMemAdapter["InMemoryDashboardAdapter (Default DashboardPort)"]
        CoreTests["test/dashboard_test.dart (15 tests)\ntest/usecases_test.dart (9 tests)\nRunner: dart test (~27-30s)"]
    end

    subgraph PlatformInterface["Platform Interface (packages/zuraffa_dashboard_platform_interface)"]
        MethodChannel["MethodChannelZuraffaDashboard"]
        DefaultPlatform["DefaultZuraffaDashboardPlatform"]
        ChannelAdapter["MethodChannelDashboardAdapter"]
        PITests["test/platform_interface_test.dart (5 tests)\ntest/adapter_test.dart (2 tests)\nRunner: flutter test"]
    end

    subgraph NativeAndExample["Native Wrappers & Example Host"]
        Native["Android / iOS / macOS Packages\n(No Dart test suites; flutter analyze only)"]
        ExampleApp["Example App (packages/zuraffa_dashboard/example)"]
        ExampleTest["test/dashboard_flow_test.dart (1 testWidgets)\nRunner: flutter test"]
    end

    CoreTests -->|Exercises| Entities
    CoreTests -->|Exercises| UseCases
    CoreTests -->|Exercises| InMemStore
    CoreTests -->|Exercises| InMemAdapter
    PITests -->|Mocks BinaryMessenger| MethodChannel
    PITests -->|Exercises| ChannelAdapter
    ChannelAdapter -->|Implements| InMemAdapter
    ExampleTest -->|Drives Public API| UseCases
    Native -->|Calls registerWith| DefaultPlatform
```

Execution commands are standardized in the stack profile and must always be run from the respective package working directory. A critical operational caveat governs `dart test` filtering: when `dart test -n "{name}"` is invoked with a non-matching test name string, the Dart test runner prints `"No tests ran."` and exits with code `0`. Consequently, the TDD loop treats `"No tests ran."` as a non-green (red/blocked) signal rather than a passing state to prevent mistyped test names from producing false positives.

| Package / Scope | Test Runner & Command | Test Files | Suite Baseline & Count | Primary Focus |
| :--- | :--- | :--- | :--- | :--- |
| **Core (`zuraffa_dashboard`)** | `dart test` (or `dart test -n "{name}"`) | `test/dashboard_test.dart`<br>`test/usecases_test.dart` | Green · 24 passed (~27–30s) | Entities, Repository, Port, DI, 9 Use Cases, Host Journey |
| **Platform Interface (`_platform_interface`)** | `flutter test` | `test/platform_interface_test.dart`<br>`test/adapter_test.dart` | Green · 7 passed | Safe default platform fallback, `MethodChannel` wire protocol, Adapter bridge |
| **Example Host (`example`)** | `flutter test` | `test/dashboard_flow_test.dart` | Green · 1 passed | Widget rendering + full public API journey (`create` → `addTile` → `moveTile` → `save`) |
| **Native Wrappers (`_android`, `_ios`, `_macos`)** | `flutter analyze` / `dart analyze` | None | Static analysis clean | Native SharedPreferences / NSUserDefaults glue verified via channel contract tests |

Sources: [tdd-profile.md](.specify/memory/tdd-profile.md#L1-L27), [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L14-L19), [quickstart.md](specs/001-v6-dashboard-migration/quickstart.md#L14-L30), [verification.md](specs/001-v6-dashboard-migration/tdd/verification.md#L20-L24)

## Test Conventions, Traceability, and Isolation Guarantees

Every test across the repository adheres to a deterministic set of structural rules designed to prevent **mystery guests**, **non-deterministic execution**, and **assertion roulette**. Test files reside under `test/` with the `*_test.dart` suffix, import the package barrel (`package:zuraffa_dashboard/zuraffa_dashboard.dart`) rather than internal `src/` paths, and organize test cases inside `group` blocks tagged with their governing functional requirement or success criterion—for example, `group('entities (FR-001)')`, `group('repository (FR-002)')`, `group('create dashboard (FR-003)')`, `group('di (FR-004)')`, `group('port (FR-005)')`, and `group('method channel (FR-006)')`. Every assertion supplies an explicit `reason:` string explaining the invariant being verified, and shared identifiers (`kMain = 'main'`, `kOwner = 'user-1'`, `kTile = 'tile.sales'`) are declared as top-level constants so that identifier typos trigger compile-time failures rather than silent runtime mismatches.

Dependency injection isolation is enforced through **`GetIt.asNewInstance()`** in every test that exercises `registerDashboardDependencies`. Because the global `GetIt.instance` singleton is never touched during unit or widget tests, container state never bleeds across test cases. Furthermore, when a test exercises `setPlatformDashboardPortFactory`, it explicitly resets the global factory seam with `setPlatformDashboardPortFactory(null)` at the end of the test to restore the pure-Dart default state. To compensate for the absence of a property-based testing library (`glados` is not in the lockfile), invariants such as JSON serialization round-trips are verified via **sampled boundary example tests** that pin exact field values (`row: 2, column: 3, rowSpan: 1, colSpan: 2`) and assert each property individually—a necessary adjustment discovered in Cycle 4 when whole-object equality failed because Zorphy's generated `operator ==` compares nested collections by reference identity rather than deep structural equality.

Sources: [tdd-profile.md](.specify/memory/tdd-profile.md#L36-L57), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L1-L13), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L108-L159), [cycle-log.md](specs/001-v6-dashboard-migration/tdd/cycle-log.md#L60-L75)

## In-Memory Fakes: Production Defaults as Zero-Mock Test Doubles

The core package intentionally prohibits mocking libraries such as `mockito` or `mocktail`. Instead, it employs **production-grade in-memory fakes** that implement the exact same domain contracts (`DashboardDataSource`, `DashboardRepository`, `DashboardPort`) used in production. This architectural decision yields a dual benefit: in standalone Dart environments or test suites where no federated native plugin has registered via `setPlatformDashboardPortFactory`, `registerDashboardDependencies` wires these exact in-memory implementations as the default runtime stack (preserving FR-005); simultaneously, tests instantiate them directly to exercise real state transitions without tautological stubs.

Three collaborating in-memory components form the core fake infrastructure. First, **`InMemoryDashboardStore`** holds a plain `Map<String, Dashboard> dashboards` dictionary and exposes a synchronous `clear()` method specifically documented for resetting state between tests. Second, **`InMemoryDashboardDataSource`** wraps `InMemoryDashboardStore` using the Zuraffa sibling mixin idiom (`with Loggable, FailureHandler implements DashboardDataSource`), enforcing entity existence checks (`DashboardNotFoundException`), duplicate primary key prevention (`DuplicateDashboardException`), and owner-based list filtering (`getList`). Third, **`InMemoryDashboardAdapter`** implements `DashboardPort` by storing tile lists in a private map and returning **`List<DashboardTile>.unmodifiable(...)`** snapshots on both `saveLayout` and `loadLayouts`, ensuring that callers cannot mutate internal layout state by reference after saving.

In use case tests, a shared factory helper `repositoryForTest()` constructs a fresh repository stack over a new `InMemoryDashboardStore` on every invocation. For integration-style acceptance tests that simulate an application restart (such as Cycle 30's host journey test `A1`), a single `InMemoryDashboardStore` instance is shared across two separate `GetIt` containers and two distinct `DashboardService` lifetimes, proving that state persists across container teardowns and reconstructions.

```mermaid
classDiagram
    class DashboardDataSource {
        <<abstract mixin Loggable, FailureHandler>>
        +Future~Dashboard~ get(QueryParams~Dashboard~)
        +Future~List~Dashboard~~ getList(ListQueryParams~Dashboard~)
        +Future~Dashboard~ create(Dashboard)
        +Future~Dashboard~ update(Dashboard)
    }

    class InMemoryDashboardStore {
        +Map~String, Dashboard~ dashboards
        +void clear()
    }

    class InMemoryDashboardDataSource {
        +InMemoryDashboardStore store
    }

    class DashboardPort {
        <<abstract>>
        +Future~Map~String, List~DashboardTile~~~ loadLayouts()
        +Future~void~ saveLayout(String, List~DashboardTile~)
        +Future~void~ removeLayout(String)
        +Future~void~ removeAll()
    }

    class InMemoryDashboardAdapter {
        -Map~String, List~DashboardTile~~ _layouts
    }

    class DataDashboardRepository {
        +InMemoryDashboardDataSource _dataSource
    }

    DashboardDataSource <|.. InMemoryDashboardDataSource
    InMemoryDashboardDataSource *-- InMemoryDashboardStore
    DashboardPort <|.. InMemoryDashboardAdapter
    DataDashboardRepository ..> DashboardDataSource
```

At the federated boundary (`zuraffa_dashboard_platform_interface`), interaction-based testing is used where the observable behavior *is* the outbound channel invocation. Rather than mocking the platform interface class itself, tests register a mock handler on Flutter's `TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger` via `setMockMethodCallHandler(MethodChannelZuraffaDashboard.channel, ...)`, capturing the outgoing `MethodCall` arguments to verify wire format compliance and registering `addTearDown` to cleanly unregister the handler after each test.

| Mechanism | Layer / Package | Implementation Pattern | Role in Test Suite | Role in Production |
| :--- | :--- | :--- | :--- | :--- |
| **`InMemoryDashboardStore`** | Core Data Layer (`lib/src/data/datasources/dashboard_store/`) | Plain class holding `Map<String, Dashboard>` + `clear()` | Shared state container for repository & restart tests | Default backing store when no native persistence is wired |
| **`InMemoryDashboardDataSource`** | Core Data Layer (`lib/src/data/datasources/dashboard_store/`) | `with Loggable, FailureHandler implements DashboardDataSource` | Real datasource enforcing typed errors & owner filters | Default `DashboardDataSource` in `registerDashboardDependencies` |
| **`InMemoryDashboardAdapter`** | Core Port Layer (`lib/src/data/dashboard/`) | `implements DashboardPort` with unmodifiable list snapshots | Default `DashboardPort` fake for use cases & DI tests | Default fallback `DashboardPort` when no platform factory is set (FR-005) |
| **`setMockMethodCallHandler`** | Platform Interface (`_platform_interface/test/`) | Flutter `TestDefaultBinaryMessenger` handler | Verifies exact `MethodChannel` method names & `[id, tiles]` payloads | Not used in production (replaced by native Kotlin/Swift handlers) |

Sources: [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L7-L80), [in_memory_dashboard_adapter.dart](packages/zuraffa_dashboard/lib/src/data/dashboard/in_memory_dashboard_adapter.dart#L4-L33), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L9-L12), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L386-L435), [platform_interface_test.dart](packages/zuraffa_dashboard_platform_interface/test/platform_interface_test.dart#L32-L79)

## Mutation Testing and Deliberate Mutant Verification

Standard line or branch coverage only proves that code was executed; **mutation testing** proves that the test suite is sensitive to behavioral defects. The repository integrates `mutation_test: ^1.8.0` as a dev dependency in `packages/zuraffa_dashboard` and employs a two-pronged verification methodology: automated scoped mutation runs for core domain logic and **deliberate mutant checks** whenever a test passes on its first run or lacks an independent compile-time red.

### Scoped Automated Mutation Execution

Running `dart run mutation_test` without file arguments mutates every `.dart` file under `lib/`, including generated `*.zorphy.dart` and `*.g.dart` files, which introduces severe noise and wastes wall-clock time. Accordingly, mutation runs are strictly scoped to specific behavior-bearing source files. In the `001-v6-dashboard-migration` verification audit, `mutation_test 1.8.0` was executed against `lib/src/domain/entities/tile_placement/tile_placement.dart` and `lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart`, generating 30 mutants in 4 minutes 16 seconds with 0 timeouts and 0 uncovered mutants.

The raw mutation score was **12/30 (40%, Rating D)**, which initially appears low but was triaged into three distinct categories in `verification.md`:
1. **Equivalent Mutants (Low Severity)**: Boundary mutations such as rewriting `row < 0` to `row <= -1` in `TilePlacement.create` are mathematically equivalent for integer inputs and cannot be killed by any behavioral test.
2. **Unpinned Metadata Survivors (Medium Severity)**: Mutants altering the third argument of `ArgumentError.value(value, name, message)` (such as `builtin.function.arg3`) survived because boundary tests assert `throwsArgumentError` and `reason` strings rather than pinning the internal argument name or message metadata of the exception object.
3. **Demonstrably Caught Guards (Manual Corroboration)**: To verify that the test suite genuinely guards `TilePlacement.create` despite unmeasured files, a manual mutant deleting the `rowSpan < 1` guard was applied and confirmed to fail two distinct unit tests (`U3` and `U20`).

### Deliberate Mutant Protocol During First-Runs and Generated Code

Because Zorphy code generation (`copyWith`, `operator ==`, `toJson`, `fromJson`) and default platform no-ops exist prior to their corresponding test cycles, tests for those behaviors pass immediately upon execution. Under the TDD playbook, a first-run pass triggers a **deliberate mutant check**: the developer introduces a minimal behavioral defect into the implementation, verifies that the target test fails for the exact expected reason, and restores the original code via `git checkout --` followed by a full green suite run. Across the 33 TDD cycles, 10 deliberate mutants were executed and recorded in `cycle-log.md` and `verification.md`:

| Cycle / Behavior ID | Target File / Component | Injected Deliberate Mutant | Observed Test Failure & Outcome |
| :--- | :--- | :--- | :--- |
| **Cycle 2 (`U2`)** | `DashboardTile` (`dashboard_tile.dart`) | Replaced `required this.enabled` with `bool? enabled` + `: enabled = false` | Failed with `Expected: true / Actual: <false>`; restored via `git checkout` |
| **Cycle 5 (`U5`)** | `TilePlacement` (`tile_placement.zorphy.dart`) | Modified generated `operator ==` to `return false` after `identical()` check | Failed value equality assertion; restored via `git checkout` |
| **Cycle 7 (`U7`)** | `InMemoryDashboardDataSource.getList` | Replaced owner filter body with `return all` | Failed with `Expected: an object with length of <1>`; restored via `git checkout` |
| **Cycle 8 (`U8`)** | `InMemoryDashboardStore.clear` | Replaced `clear()` body with a no-op | Failed with `Expected: empty / Actual: {…}`; restored via `git checkout` |
| **Cycle 10 (`U10`)** | `InMemoryDashboardAdapter.loadLayouts` | Returned synthetic `{'nope': []}` entry on empty state | Failed with `Expected: empty / Actual: {'nope': []}`; restored via `git checkout` |
| **Cycle 11 (`U11`)** | `InMemoryDashboardAdapter.removeAll` | Replaced `removeAll()` body with a no-op | Failed `Expected: empty` assertion; restored via `git checkout` |
| **Cycle 22 (`U13`)** | `registerDashboardDependencies` | Mutated DI registration to ignore injected `port:` argument | Failed `identical(port, customPort)` check; restored via `git checkout` |
| **Cycle 23 (`U29`)** | `_defaultDashboardPort()` (`dashboard_di.dart`) | Mutated factory resolver to always return `InMemoryDashboardAdapter()` | Failed `identical(port, nativePort)` check; restored & re-verified green |
| **Cycle 25 (`U24`)** | `DefaultZuraffaDashboardPlatform.saveLayout` | Mutated default `saveLayout` to `throw UnimplementedError` | Failed platform interface test (`+1 -1`); restored via `git checkout` |
| **Cycles 27–29 (`U26`–`U28`)** | `MethodChannelZuraffaDashboard` & `Adapter` | Mutated channel method names (`'saveLayoutMutant'`, `'removeAllMutant'`) and skipped all tiles in decode loop | Caught by channel contract & adapter tests (`+3 -1`, `+4 -1`); restored via `git checkout` |

Sources: [pubspec.yaml](packages/zuraffa_dashboard/pubspec.yaml#L14-L19), [tdd-profile.md](.specify/memory/tdd-profile.md#L70-L81), [verification.md](specs/001-v6-dashboard-migration/tdd/verification.md#L1-L25), [verification.md](specs/001-v6-dashboard-migration/tdd/verification.md#L58-L87), [cycle-log.md](specs/001-v6-dashboard-migration/tdd/cycle-log.md#L32-L47), [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L18-L42), [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L28-L57)

## Quality Rubric, Test Smell Avoidance, and Next Steps

The TDD quality rubric (`tdd-test-quality-rubric.md`) grades the test suite against five sequential questions: whether tests came first (`PROVEN` vs. `LIKELY`), whether tests assert observable behavior rather than doubles, whether tests catch deliberate or automated mutants, whether every functional requirement (`FR-001` through `FR-010`) and success criterion (`SC-001` through `SC-004`) traces to a running test, and whether the suite remains deterministic and fast. In the verification audit for `001-v6-dashboard-migration`, all 34 behaviors achieved `0` `HIGH` smells and `0` `test_after` or `no_test` behaviors (14 `PROVEN` via recorded red or deliberate mutant failure, 17 `LIKELY` via language-level missing-symbol compile reds, and 3 `NOT_APPLICABLE` artifact contract checks), yielding an overall verdict of **`PASS_WITH_GAPS`**.

To deepen your understanding of how these testing rules and TDD cycles are orchestrated by the Spec-Kit extension, proceed to [Spec-Kit TDD Workflow and Feature Specifications](24-spec-kit-tdd-workflow-and-feature-specifications). For a detailed architectural breakdown of the production classes that double as test fakes, review [In-Memory Datasources, Stores, and Adapters](14-in-memory-datasources-stores-and-adapters) and [Dual Persistence Model: DashboardRepository and DashboardPort](13-dual-persistence-model-dashboardrepository-and-dashboardport). To see how the mocked `MethodChannel` interactions map to the actual native Kotlin and Swift implementations, continue with [MethodChannel Protocol and Wire Format Specification](20-methodchannel-protocol-and-wire-format-specification) and [Native Plugin Implementations: Android SharedPreferences and Apple NSUserDefaults](22-native-plugin-implementations-android-sharedpreferences-and-apple-nsuserdefaults).