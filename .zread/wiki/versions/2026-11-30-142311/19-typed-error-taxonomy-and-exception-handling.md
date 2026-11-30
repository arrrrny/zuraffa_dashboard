Every mutating and querying journey in `zuraffa_dashboard` fails in a **predictable, typed way**. Rather than surfacing opaque strings or generic `Exception` instances, the package defines a small taxonomy of error classes that extend Zuraffa's platform exception, each carrying a **stable wire code** so a host can react either by catching the concrete class or by matching on the code string. This page dissects that taxonomy from first principles: the shared base type, the four domain errors, the two orthogonal error channels (guard clauses and cancellation), the translation layer that adapts raw errors into structured failures, and the testing conventions that lock the contracts in place.

Sources: [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L1-L42), [public-api.md](specs/001-v6-dashboard-migration/contracts/public-api.md#L9-L10)

## The Foundation: ZuraffaPlatformException
The entire taxonomy rests on a single base type imported from the Zuraffa framework. `ZuraffaPlatformException` is a **pure-Dart reimagining of Flutter's `PlatformException`** — it implements `Exception` directly and carries three fields: a required `code` (the stable machine-readable identifier), an optional `message` (human-readable text), and optional `details` (a structured payload). Its `toString()` deliberately surfaces all three, which makes logs self-describing without extra formatting.

This design choice is what allows the dashboard errors to be "thin subclasses": because the base already models `code + message + details`, each domain error only needs to pin a constant `code` and format a contextual `message`. The `const` constructors on the base make every dashboard error a compile-time constant, so they can be allocated cheaply and compared structurally by callers that care to.

```mermaid
classDiagram
    Exception <|.. ZuraffaPlatformException
    ZuraffaPlatformException <|-- DashboardNotFoundException
    ZuraffaPlatformException <|-- TileNotFoundException
    ZuraffaPlatformException <|-- DuplicateTileException
    ZuraffaPlatformException <|-- DuplicateDashboardException
    class ZuraffaPlatformException {
      +String code
      +String? message
      +dynamic details
    }
```

Sources: [failure_handler.dart](/Users/arrrrny/.pub-cache/hosted/pub.dev/zuraffa-7.6.1/lib/src/core/failure_handler.dart#L339-L351)

## The Four Typed Domain Errors
The dashboard-specific taxonomy is intentionally minimal — four classes, each modeling one distinct failure mode of the domain. `DashboardNotFoundException` and `TileNotFoundException` cover the two "absent entity" cases; `DuplicateDashboardException` and `DuplicateTileException` cover the two "already present" cases. Every constructor takes the offending identifier(s) and interpolates them into both the code's contextual message and the human text, so an error is always traceable back to the exact id that triggered it.

The critical property is the **stable wire code** baked into each class. These strings are contracts: they never change with the message wording, so a host that switches on `error.code` is insulated from copy edits. The table below is the authoritative mapping.

| Typed Class | Wire `code` | Constructor Inputs | Meaning |
| --- | --- | --- | --- |
| `DashboardNotFoundException` | `dashboard_not_found` | `id` | No dashboard matches the queried id |
| `TileNotFoundException` | `tile_not_found` | `dashboardId`, `tileId` | No tile matches within the given dashboard |
| `DuplicateTileException` | `duplicate_tile` | `dashboardId`, `tileId` | The dashboard already holds a tile with that id |
| `DuplicateDashboardException` | `duplicate_dashboard` | `id` | A dashboard with that id already exists |

All four are exported from the package barrel, so a host importing `package:zuraffa_dashboard/zuraffa_dashboard.dart` sees them alongside the entities and use cases with no additional import.

Sources: [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L7-L41), [zuraffa_dashboard.dart](packages/zuraffa_dashboard/lib/zuraffa_dashboard.dart#L32-L32)

## Where Errors Originate: The Throw Map
The taxonomy is not decorative — each error is raised at a precise, verifiable site. Understanding the origin map is essential because it tells a host exactly which call can produce which error. The diagram below traces the flow from the public `DashboardService` facade down through the use cases and the in-memory datasource, showing where each typed error is thrown.

```mermaid
flowchart TD
    Service["DashboardService facade"] --> Create["CreateDashboardUseCase"]
    Service --> Add["AddTileUseCase"]
    Service --> Remove["RemoveTileUseCase"]
    Service --> Move["MoveTileUseCase"]
    Service --> Resize["ResizeTileUseCase"]
    Service --> Get["GetDashboardUseCase"]

    Create -->|duplicate id| DupDash["DuplicateDashboardException"]
    Create -->|empty id/title/owner| ArgErr["ArgumentError.value"]
    Add -->|tile id exists| DupTile["DuplicateTileException"]
    Remove -->|tile id absent| TileNF["TileNotFoundException"]
    Move -->|tile id absent| TileNF
    Resize -->|tile id absent| TileNF
    Move -->|bad placement| ArgErr
    Resize -->|bad span| ArgErr

    Create -.repository.get.-> Store["InMemoryDashboardDataSource"]
    Get -.repository.get.-> Store
    Store -->|id absent| DashNF["DashboardNotFoundException"]
    Store -->|create collision| DupDash
    Store -->|missing query key| InvalidQuery["ZuraffaPlatformException invalid_query"]
```

Two structural facts fall out of this map. First, the **"not found" errors for dashboards originate in the data layer**, not the use cases: `InMemoryDashboardDataSource.get` throws `DashboardNotFoundException` when the id is absent from the store, and this propagates unchanged up through `GetDashboardUseCase` and the create flow's existence probe. Second, the **tile-level errors originate in the use cases themselves**, because tile membership is a domain rule evaluated against the loaded board rather than a storage concern.

Sources: [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L50-L79), [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L44-L49), [add_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/add_tile_usecase.dart#L33-L36), [move_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/move_tile_usecase.dart#L41-L44)

### The Create Flow's Existence Probe
`CreateDashboardUseCase` is the most instructive example because it deliberately inverts an error to detect a free id. It calls the repository's `get` inside a `try` block and treats a `DashboardNotFoundException` as the *success* path — the id is free, so creation may proceed. Any other outcome (a returned dashboard) means the id is taken, and it throws `DuplicateDashboardException`. This "catch the not-found to confirm absence" idiom is a clean example of using the typed taxonomy as control flow rather than only as failure signalling.

Sources: [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L44-L56)

## The Second Channel: Guard-Clause ArgumentErrors
Not every failure is a domain error. **Input-shape violations** — empty required strings, out-of-range placement values — are reported through Dart's standard `ArgumentError.value`, deliberately *not* wrapped in the platform-exception taxonomy. This is a meaningful separation of concerns: `ArgumentError` signals a **programming/caller mistake** (you passed an empty title), whereas the typed platform exceptions signal **domain state conditions** (the board genuinely has no such tile).

The create use case guards all three required string fields up front, failing fast before any repository call. The placement value object `TilePlacement.create` guards the grid invariants — `row`/`column` must be `>= 0` and `rowSpan`/`colSpan` must be `>= 1` — and is the single choke point through which both `MoveTileUseCase` and `ResizeTileUseCase` build new placements. This means an invalid move or resize surfaces as an `ArgumentError` from the placement factory, *after* the tile-existence check has already passed.

| Channel | Type | Trigger | Example |
| --- | --- | --- | --- |
| Domain state | `ZuraffaPlatformException` subclass | Entity absent or duplicate | `TileNotFoundException`, `DuplicateDashboardException` |
| Caller input | `ArgumentError.value` | Empty field or out-of-range value | empty `title`, `rowSpan < 1` |
| Query contract | `ZuraffaPlatformException` (`invalid_query`) | Missing required query key | datasource `get` without `id` |
| Cancellation | `CancelledException` | Token cancelled before/during execution | long-running reset cancelled |

Sources: [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L34-L42), [tile_placement.dart](packages/zuraffa_dashboard/lib/src/domain/entities/tile_placement/tile_placement.dart#L18-L42), [in_memory_dashboard_store.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard_store/in_memory_dashboard_store.dart#L31-L38)

## The Third Channel: Cooperative Cancellation
Every use case accepts an optional `CancelToken` and calls `cancelToken?.throwIfCancelled()` as its **first statement**, before touching the repository. This is the cooperative-cancellation contract: the token's `throwIfCancelled` raises a `CancelledException` (a plain `Exception`, distinct from the platform taxonomy) carrying an optional reason. Because the check runs first, a cancelled operation fails before producing any side effect, which keeps mutations atomic with respect to cancellation.

The `DashboardService` facade always passes `null` for the token, so cancellation is opt-in for callers who invoke the use cases directly with a token. This keeps the facade simple while preserving the full cancellation surface for advanced hosts.

Sources: [cancel_token.dart](/Users/arrrrny/.pub-cache/hosted/pub.dev/zuraffa-7.6.1/lib/src/core/cancel_token.dart#L77-L81), [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L28-L31), [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L42-L48)

## The Translation Layer: FailureHandler
The datasources mix in Zuraffa's `FailureHandler`, which provides a `handleError` switch that classifies any raw error into a structured `AppFailure`. This is the bridge between the "throw typed errors" world of the domain and the "consume structured failures" world of application reporting. The mapping is exhaustive and type-driven: `ArgumentError` becomes a `validationFailure`, `CancelledException` becomes a `cancellationFailure`, and — most importantly for this taxonomy — any `ZuraffaPlatformException` becomes a `platformFailure` that **preserves the `code` and `details`** fields.

Because the dashboard's typed errors *are* `ZuraffaPlatformException` subclasses, they flow through this switch's platform branch automatically, carrying their wire codes into the failure object. A host that prefers the `AppFailure` abstraction over raw exceptions therefore still receives the stable `dashboard_not_found` / `tile_not_found` codes intact — the taxonomy survives the translation boundary.

```mermaid
flowchart LR
    Raw["Raw error thrown"] --> Switch{"FailureHandler.handleError"}
    Switch -->|ArgumentError| Val["validationFailure"]
    Switch -->|CancelledException| Canc["cancellationFailure"]
    Switch -->|ZuraffaPlatformException| Plat["platformFailure(code, details)"]
    Switch -->|StateError / TypeError| Other["stateFailure / typeFailure"]
    Plat --> Code["Wire code preserved"]
```

Sources: [failure_handler.dart](/Users/arrrrny/.pub-cache/hosted/pub.dev/zuraffa-7.6.1/lib/src/core/failure_handler.dart#L23-L104), [dashboard_datasource.dart](packages/zuraffa_dashboard/lib/src/data/datasources/dashboard/dashboard_datasource.dart#L7-L13)

## Handling Patterns for Hosts
The dual nature of the base type — a concrete class *and* a stable `code` — gives hosts two equally valid handling strategies. The class-based approach is compile-time safe and refactor-friendly; the code-based approach is resilient to the concrete type being wrapped or transported across a boundary (for example, after a `FailureHandler` round-trip). The table below contrasts them and shows the canonical catch shape for each.

| Strategy | Mechanism | Best For | Trade-off |
| --- | --- | --- | --- |
| Catch the typed class | `on TileNotFoundException catch (e)` | In-process domain logic | Tied to the concrete type |
| Match on `code` | `if (e.code == 'tile_not_found')` | Cross-boundary / transported errors | Stringly-typed, needs the base type |
| Catch the base | `on ZuraffaPlatformException catch (e)` | Uniform handling of all domain errors | Loses per-error specificity |

A representative host handler combines both: it catches the base `ZuraffaPlatformException` to cover the whole taxonomy uniformly, then switches on `e.code` to branch per failure mode. `ArgumentError` and `CancelledException` are caught separately because they live outside the platform taxonomy.

```dart
try {
  await service.moveTile(boardId, tileId, row: 0, column: 3);
} on ZuraffaPlatformException catch (e) {
  switch (e.code) {
    case 'dashboard_not_found': /* the board is gone */ break;
    case 'tile_not_found':      /* the tile is gone */    break;
    default:                    /* rethrow or log */      rethrow;
  }
} on ArgumentError catch (e) {
  /* invalid placement: e.message names the offending field */
} on CancelledException catch (_) {
  /* the caller cancelled; nothing was mutated */
}
```

Sources: [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L3-L14), [failure_handler.dart](/Users/arrrrny/.pub-cache/hosted/pub.dev/zuraffa-7.6.1/lib/src/core/failure_handler.dart#L339-L351)

## Locking the Contract with Tests
The taxonomy is verified by asserting on the **concrete typed class**, not on message text, which keeps the tests robust against copy changes while still guaranteeing the right error surfaces. The use-case suite uses `throwsA(isA<...>())` for domain errors and `throwsArgumentError` for guard-clause violations, and it explicitly documents each expectation with a `reason` string. This mirrors the taxonomy's own separation: typed platform exceptions are asserted by class, input errors by the standard `ArgumentError` matcher.

The create test is the clearest illustration — it confirms a duplicate id yields `DuplicateDashboardException` while each empty field yields `throwsArgumentError`, all within a single group. The tile suites confirm `TileNotFoundException` for absent tiles on remove/move/resize and `DuplicateTileException` on add, and the get suite confirms `DashboardNotFoundException` for an unknown id.

| Assertion | Verifies | Location |
| --- | --- | --- |
| `throwsA(isA<DuplicateDashboardException>())` | Duplicate id on create | create group |
| `throwsArgumentError` (×3) | Empty id / title / owner | create group |
| `throwsA(isA<DashboardNotFoundException>())` | Unknown id on get | get group |
| `throwsA(isA<DuplicateTileException>())` | Duplicate tile on add | add group |
| `throwsA(isA<TileNotFoundException>())` | Absent tile on remove/move/resize | tile groups |

Sources: [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L34-L65), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L159-L340), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L54-L221)

## Taxonomy at a Glance
Pulling the threads together, the error-handling model has a clean layered shape: a shared platform-exception base, four thin typed subclasses with immutable wire codes, two orthogonal non-platform channels (`ArgumentError` guards and `CancelledException`), and a `FailureHandler` translation layer that preserves codes across the boundary into `AppFailure`. The design goal throughout is **stable, machine-readable failure signalling** that never depends on human-readable message text.

Sources: [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L1-L42), [failure_handler.dart](/Users/arrrrny/.pub-cache/hosted/pub.dev/zuraffa-7.6.1/lib/src/core/failure_handler.dart#L63-L70)

## Where to Go Next
To see the taxonomy in action from a consumer's perspective — including cancellation tokens end to end — continue to [Handling Typed Errors and Cancellation Tokens](8-handling-typed-errors-and-cancellation-tokens). For the use cases that raise these errors, read [Dashboard Lifecycle Use Cases](16-dashboard-lifecycle-use-cases) and [Grid Tile Mutation Use Cases: Add, Remove, Move, and Resize](17-grid-tile-mutation-use-cases-add-remove-move-and-resize). To understand how the stable wire codes travel to native platforms, see [MethodChannel Protocol and Wire Format Specification](20-methodchannel-protocol-and-wire-format-specification). Finally, for the conventions that keep these contracts asserted, visit [Test Strategy, In-Memory Fakes, and Mutation Testing](23-test-strategy-in-memory-fakes-and-mutation-testing).