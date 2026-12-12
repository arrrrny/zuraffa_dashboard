import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'dashboard_intents.zorphy.dart';

/// Every command the dashboard use cases accept.
///
/// Each intent is standalone: a sealed `@ZorphyIntent` root makes zorphy 3.6.2
/// emit an unused local in its generated descriptor, and generated output is
/// never edited. Dispatch is by concrete type at the use case.
/// Creates a board; non-idempotent, so a replay is fenced.
@ZorphyIntent(replaySafe: false)
abstract class $CreateDashboardIntent {
  String get id;
  String get title;
  String get owner;
}

/// Read-only listing.
@ZorphyIntent(replaySafe: true)
abstract class $ListDashboardsIntent {
  String get owner;
}

/// Read-only lookup.
@ZorphyIntent(replaySafe: true)
abstract class $GetDashboardIntent {
  String get id;
}

/// Upserts the stored board; the same write twice is the same state.
@ZorphyIntent(replaySafe: true)
abstract class $SaveDashboardIntent {
  String get dashboardId;
}

/// Appends a tile; a replay would duplicate it, so it is fenced.
///
/// The tile travels as its wire map (a `@ZorphyValue` DTO of another library
/// is not a canonical intent payload, zorphy#600); the use case decodes it
/// through `DashboardTile.fromJson`.
@ZorphyIntent(replaySafe: false)
abstract class $AddTileIntent {
  String get dashboardId;
  Map<String, Object?> get tile;
}

/// Removes a tile; a replay is a no-op.
@ZorphyIntent(replaySafe: true)
abstract class $RemoveTileIntent {
  String get dashboardId;
  String get tileId;
}

/// Repositions a tile; idempotent for a fixed target.
@ZorphyIntent(replaySafe: true)
abstract class $MoveTileIntent {
  String get dashboardId;
  String get tileId;
  int get row;
  int get column;
}

/// Resizes a tile; idempotent for a fixed target.
@ZorphyIntent(replaySafe: true)
abstract class $ResizeTileIntent {
  String get dashboardId;
  String get tileId;
  int get rowSpan;
  int get colSpan;
}

/// Restores the default template; destructive, so it is fenced.
@ZorphyIntent(replaySafe: false)
abstract class $ResetDashboardIntent {
  String get dashboardId;
}
