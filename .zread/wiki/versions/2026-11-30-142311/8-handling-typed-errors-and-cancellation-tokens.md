Every dashboard operation is a `UseCase` that can fail in two distinct, predictable ways: it can **throw a typed exception** drawn from a small, stable taxonomy, or it can **abort cooperatively** through a `CancelToken`. This page is a practical, intermediate-level guide to both mechanisms — how the four dashboard exceptions are raised and caught, how cancellation tokens flow into the use cases, and why the `DashboardService` facade behaves differently from a direct use-case call. By the end you will be able to write `try`/`catch` blocks that branch on precise error types (or their wire codes) and to wire a `CancelToken` into any dashboard mutation so a user-navigated screen change can abandon in-flight work cleanly.

## Two Failure Surfaces You Must Keep Distinct
The dashboard stack inherits its async contract from the Zuraffa framework's `UseCase<T, Params>` base class, whose `execute(params, CancelToken?)` is the single method every dashboard use case overrides. That base class offers two invocation paths with **different error semantics**, and the dashboard package deliberately uses the rawer of the two. When you call `execute(...)` directly — which is exactly what `DashboardService` and the test-suite do — the typed exceptions and any `CancelledException` propagate to your `await` as ordinary Dart throws. When instead you invoke the use case through its callable `call(...)` wrapper, the base class catches everything and returns a `Result<T, AppFailure>`, converting a `CancelledException` into a `CancellationFailure` and routing all other errors through `AppFailure.from`. The dashboard's public surface is built on the first path, so this page documents raw throws as the real contract and treats `call(...)` as an inherited alternative.

```mermaid
flowchart TD
    A["await useCase.execute(params, token)"] --> B{"token?.throwIfCancelled()"}
    B -- "cancelled" --> C["throw CancelledException"]
    B -- "not cancelled" --> D["run business logic + repository.get"]
    D --> E{"guard checks"}
    E -- "unknown dashboard id" --> F["throw DashboardNotFoundException"]
    E -- "unknown tile id" --> G["throw TileNotFoundException"]
    E -- "tile id already present" --> H["throw DuplicateTileException"]
    E -- "dashboard id already present" --> I["throw DuplicateDashboardException"]
    E -- "empty field / bad span" --> J["throw ArgumentError"]
    E -- "all checks pass" --> K["persist + return Dashboard"]
```

The critical takeaway is that the four typed errors are **not** `AppFailure` subclasses. They extend `ZuraffaPlatformException`, which itself only `implements Exception`, so they sit on the exception path — not the `Result.failure` path — whenever you call `execute` directly.
Sources: [usecase.dart](../../.pub-cache/hosted/pub.dev/zuraffa-7.6.1/lib/src/domain/usecase.dart#L57-L200), [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L42-L99), [failure_handler.dart](../../.pub-cache/hosted/pub.dev/zuraffa-7.6.1/lib/src/core/failure_handler.dart#L339-L352)

## The Four Typed Errors and Their Wire Codes
The entire dashboard error taxonomy lives in one file: four thin subclasses of `ZuraffaPlatformException`, each carrying a **stable wire `code`** and a human-readable `message`. Because they subclass a common platform exception, you can catch either the concrete type (for exhaustive, refactor-safe handling) or match on `error.code` (for a stable, string-keyed contract that survives across the wire). The constructor of each takes the offending identifiers and interpolates them into the message, so logs are self-describing without extra context.

| Exception | Wire `code` | Raised when | Message shape |
|---|---|---|---|
| `DashboardNotFoundException` | `dashboard_not_found` | A get/mutation targets a dashboard id that does not exist | `No dashboard with id "<id>" exists.` |
| `TileNotFoundException` | `tile_not_found` | A remove/move/resize targets a tile id absent from the board | `Dashboard "<dash>" has no tile with id "<tile>".` |
| `DuplicateTileException` | `duplicate_tile` | An add supplies a tile id already on the board | `Dashboard "<dash>" already has a tile "<tile>".` |
| `DuplicateDashboardException` | `duplicate_dashboard` | A create supplies a dashboard id already stored | `A dashboard with id "<id>" already exists.` |

All four are `const` constructors, so they are cheap to throw and can be instantiated in tests without side effects. The taxonomy is intentionally small: it covers only the *expected* domain conflicts, while malformed input (empty `id`/`title`/`owner`, a span below 1) is signalled with a standard `ArgumentError` rather than a bespoke type.
Sources: [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L1-L42), [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L34-L49)

## Which Use Case Throws Which Error
Before writing a `catch` block you need to know the failure surface of the specific operation you are calling. The table below is the verified map across all nine use cases; note that the tile mutators first `get` the dashboard, so they surface `DashboardNotFoundException` from the repository *in addition to* their tile-specific error.

| Use case | Typed errors it can throw | Other throws |
|---|---|---|
| `CreateDashboardUseCase` | `DuplicateDashboardException` | `ArgumentError` (empty id/title/owner) |
| `GetDashboardUseCase` | `DashboardNotFoundException` | — |
| `ListDashboardsUseCase` | — (unknown owner ⇒ empty list) | — |
| `SaveDashboardUseCase` | — (propagates repository/port errors) | — |
| `AddTileUseCase` | `DashboardNotFoundException`, `DuplicateTileException` | — |
| `RemoveTileUseCase` | `DashboardNotFoundException`, `TileNotFoundException` | — |
| `MoveTileUseCase` | `DashboardNotFoundException`, `TileNotFoundException` | `ArgumentError` (bad placement) |
| `ResizeTileUseCase` | `DashboardNotFoundException`, `TileNotFoundException` | `ArgumentError` (span < 1) |
| `ResetDashboardUseCase` | `DashboardNotFoundException` | — |

`ListDashboardsUseCase` is the only read that never throws a typed error — an unknown owner is a valid query that yields an empty list — which makes it safe to call without a `try` block. `SaveDashboardUseCase` and `ResetDashboardUseCase` additionally touch the `DashboardPort`, so any platform-channel failure surfaces from the port layer rather than the dashboard taxonomy.
Sources: [list_dashboards_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/list_dashboards_usecase.dart#L21-L31), [remove_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/remove_tile_usecase.dart#L23-L39), [resize_tile_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/resize_tile_usecase.dart#L32-L58), [reset_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/reset_dashboard_usecase.dart#L23-L44)

## Catching Typed Errors in Practice
The idiomatic pattern is a scoped `try`/`catch` around the single call that can fail, catching the concrete type and recovering locally. The bundled example demonstrates this exactly: it attempts to load a board, and on `DashboardNotFoundException` it seeds a fresh board, then adds each template tile while swallowing `DuplicateTileException` so re-seeding is idempotent. This "catch the specific type, recover, continue" shape is the model to copy — it keeps the happy path linear and confines each recovery to the operation that needs it.

```dart
// From the example bootstrap: typed recovery, one catch per concern.
try {
  return await dashboards.get(kBoardId);
} on DashboardNotFoundException {
  final board = await dashboards.create(
    id: kBoardId, title: 'Sales Dashboard', owner: kOwner,
  );
  var current = board;
  for (final tile in layouts[kBoardId] ?? defaultTemplateTiles) {
    try {
      current = await dashboards.addTile(board.id, tile);
    } on DuplicateTileException {
      // tile already on the board — nothing to do.
    }
  }
  await dashboards.save(current);
  return current;
}
```

When you need a single handler that spans several operations, or you are crossing a process/wire boundary where the concrete type is not available, branch on the stable `code` instead. Because every error is a `ZuraffaPlatformException`, one `catch` can read `error.code` and switch on the four wire constants — a pattern that is resilient to the message text changing.
Sources: [main.dart](packages/zuraffa_dashboard/example/lib/main.dart#L83-L105), [dashboard_errors.dart](packages/zuraffa_dashboard/lib/src/domain/errors/dashboard_errors.dart#L3-L14)

| Goal | Catch by type (preferred in-process) | Match by `code` (stable / cross-wire) |
|---|---|---|
| Missing board | `on DashboardNotFoundException` | `if (e.code == 'dashboard_not_found')` |
| Missing tile | `on TileNotFoundException` | `if (e.code == 'tile_not_found')` |
| Duplicate tile | `on DuplicateTileException` | `if (e.code == 'duplicate_tile')` |
| Duplicate board | `on DuplicateDashboardException` | `if (e.code == 'duplicate_dashboard')` |

The test-suite encodes this contract as assertions, which is the fastest way to confirm your handler matches reality: `throwsA(isA<DashboardNotFoundException>())` for an unknown id, `throwsA(isA<DuplicateDashboardException>())` for a repeat create, and `throwsA(isA<TileNotFoundException>())` for removing or moving an absent tile.
Sources: [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L34-L41), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L118-L122), [usecases_test.dart](packages/zuraffa_dashboard/test/usecases_test.dart#L209-L216), [dashboard_test.dart](packages/zuraffa_dashboard/test/dashboard_test.dart#L219-L223)

## How Cancellation Tokens Flow
Cancellation is **cooperative**: nothing is interrupted by force. A `CancelToken` is a small object you create and pass into `execute`; the use case checks it at its entry point and throws a `CancelledException` if the token has already been cancelled. Every one of the nine dashboard use cases opens with the identical guard as its very first statement — `cancelToken?.throwIfCancelled();` — before any `await`, so a token that is cancelled *before* the call runs short-circuits the operation immediately and no repository or port work is performed.

```mermaid
sequenceDiagram
    participant App
    participant GetIt
    participant UC as GetDashboardUseCase
    participant Repo as DashboardRepository
    App->>GetIt: getIt<GetDashboardUseCase>()
    GetIt-->>App: use case instance
    App->>UC: execute(params, token)
    UC->>UC: token?.throwIfCancelled()
    alt token already cancelled
        UC-->>App: throws CancelledException
    else token live
        UC->>Repo: get(QueryParams{id})
        Repo-->>UC: Dashboard (or DashboardNotFoundException)
        UC-->>App: Dashboard
    end
```

The `CancelToken` API is intentionally minimal. You call `cancel([reason])` to trip it (which also cancels any linked children and closes the notification stream), you read `isCancelled` or `cancelReason` to inspect state, and you call `throwIfCancelled()` at each cooperative checkpoint. Two factory helpers cover common cases: `CancelToken.timeout(Duration)` self-cancels after a deadline, and `CancelToken.fromFuture(future)` cancels when a future completes. Hierarchical cancellation is available through `createChild()` / `linkTo(parent)`, so a screen-scoped parent token can cancel a whole fan-out of child operations at once.
Sources: [cancel_token.dart](../../.pub-cache/hosted/pub.dev/zuraffa-7.6.1/lib/src/core/cancel_token.dart#L34-L141), [get_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/get_dashboard_usecase.dart#L21-L30), [create_dashboard_usecase.dart](packages/zuraffa_dashboard/lib/src/domain/usecases/dashboard/create_dashboard_usecase.dart#L28-L33)

| `CancelToken` member | Purpose |
|---|---|
| `cancel([reason])` | Trip the token; cancels children and notifies listeners |
| `isCancelled` | Whether this token (or its parent) is cancelled |
| `cancelReason` | The reason string supplied at cancellation |
| `throwIfCancelled()` | Throw `CancelledException` if cancelled — the checkpoint call |
| `createChild()` / `linkTo(parent)` | Build a cancellation hierarchy |
| `CancelToken.timeout(d)` | Factory: auto-cancel after a duration |
| `CancelToken.fromFuture(f)` | Factory: cancel when a future completes |

## Using Cancellation Through the Use Cases, Not the Facade
Here is the subtlety that trips up most first-time integrators: **`DashboardService` does not expose cancellation.** Every facade method forwards `null` as the cancel token when it delegates to a use case, so a call like `service.get(id)` can never be cancelled — it is a fire-and-forget convenience wrapper. To actually cancel work you must resolve the concrete use case from the DI container (all nine are registered as lazy singletons) and invoke `execute(params, token)` yourself. Because the use cases are stateless — they hold only a repository and, for save/reset, a port — the singleton registration is safe, and the per-call `CancelToken` is passed as an argument rather than stored on the instance.

```dart
final getIt = GetIt.instance;
registerDashboardDependencies(getIt);

final token = CancelToken();
final useCase = getIt<GetDashboardUseCase>();

// Cancel a still-pending load when the user navigates away.
token.cancel('screen disposed');
try {
  final board = await useCase.execute(
    const GetDashboardParams(id: 'main'),
    token,
  );
} on CancelledException catch (e) {
  // e.message == 'screen disposed'
}
```

If you cannot switch off the facade, you can still bound a call in time by wrapping the future with the framework's `withCancellation(token)` extension, which completes the returned future early with a `CancelledException` when the token trips. Note the documented caveat: this does not stop the underlying operation, it only makes the awaited future complete with an error — the cooperative `throwIfCancelled()` checkpoints inside `execute` remain the mechanism that actually prevents further work.
Sources: [dashboard_service.dart](packages/zuraffa_dashboard/lib/src/dashboard_service.dart#L42-L59), [dashboard_di.dart](packages/zuraffa_dashboard/lib/src/di/dashboard_di.dart#L56-L98), [cancel_token.dart](../../.pub-cache/hosted/pub.dev/zuraffa-7.6.1/lib/src/core/cancel_token.dart#L157-L204)

| Invocation | Cancellation available? | Error surface |
|---|---|---|
| `service.get(id)` (facade) | No — token is hard-coded `null` | Raw typed exceptions |
| `getIt<GetDashboardUseCase>().execute(params, token)` | Yes — you pass the token | Raw typed exceptions **and** `CancelledException` |
| `useCase.call(params, cancelToken: token)` | Yes | `Result<T, AppFailure>` (`CancellationFailure` on cancel) |

## Handling Cancellation Cleanly
Catching cancellation is deliberately separate from catching domain errors: a `CancelledException` is not a `ZuraffaPlatformException`, so a `catch (DashboardNotFoundException)` will not accidentally swallow it. Treat cancellation as a control-flow signal — usually you exit silently or restore UI state — and keep it distinct from genuine failures that warrant a user-facing message. Because the guard runs before any mutation, a cancelled dashboard call leaves persisted state untouched, which means you can safely retry the same operation with a fresh token.

| Situation | What is thrown | Recommended handling |
|---|---|---|
| Token cancelled before/at entry | `CancelledException` | Catch separately; abort quietly, do not show an error |
| Unknown dashboard or tile | `DashboardNotFoundException` / `TileNotFoundException` | Recover or surface a "not found" state |
| Duplicate create or add | `DuplicateDashboardException` / `DuplicateTileException` | Treat as idempotent no-op or refresh |
| Empty field / invalid span | `ArgumentError` | Fix the caller; this is a programming error |

## Troubleshooting Quick Reference

| Symptom | Likely cause | Fix |
|---|---|---|
| `catch (DashboardNotFoundException)` never fires | You are calling through `call()`, which returns `Result.failure`, not a throw | Use `execute()` for raw throws, or inspect the returned `Result` |
| Token seems ignored, operation always completes | You called the `DashboardService` facade, which passes `null` | Resolve the use case from GetIt and pass your token to `execute` |
| Cancellation not honored mid-operation | The dashboard use cases only checkpoint at entry | Cancel before the call, or wrap with `withCancellation(token)` |
| `CancelledException` shows an error toast | It is being caught by a broad `catch (e)` | Catch `CancelledException` first and handle it as control flow |
| Duplicate error on re-seed | `addTile` rejects an id already present | Catch `DuplicateTileException` and continue (idempotent) |

## Where to Go Next
To understand the full failure model behind these four exceptions — including how `ZuraffaPlatformException` relates to the framework's `AppFailure` hierarchy and how `call()` classifies errors — read [Typed Error Taxonomy and Exception Handling](19-typed-error-taxonomy-and-exception-handling). For the mechanics of each operation that raises these errors, see [Dashboard Lifecycle Use Cases](16-dashboard-lifecycle-use-cases) and [Grid Tile Mutation Use Cases: Add, Remove, Move, and Resize](17-grid-tile-mutation-use-cases-add-remove-move-and-resize). To see how the use cases you resolve here are registered and wired, continue with [Dependency Injection and Platform Factory Registration](15-dependency-injection-and-platform-factory-registration).