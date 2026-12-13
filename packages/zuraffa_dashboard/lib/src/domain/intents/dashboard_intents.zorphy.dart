// dart format width=80
part of 'dashboard_intents.dart';

// ignore_for_file: UNNECESSARY_CAST
// ignore_for_file: type=lint
String _boundaryDescribe(Object? value) {
  if (value == null) return 'null';
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) return value;
  violations.add(
    FieldViolation(
      path: path,
      expected: '$T',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

Map<String, Object?>? _boundaryObject(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is Map<String, Object?>) return value;
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

class CreateDashboardIntent implements ZorphyIntentBase {
  CreateDashboardIntent({
    required this.id,
    required this.title,
    required this.owner,
  });

  final String id;

  final String title;

  final String owner;

  static const ZorphyIntentDescriptor<CreateDashboardIntent> descriptor =
      _CreateDashboardIntentDescriptor._();

  static ZorphyBoundaryResult<CreateDashboardIntent> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<CreateDashboardIntent>(
        targetType: 'CreateDashboardIntent',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'id', 'title', 'owner', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, '/id', violations);
    final Object? raw_title = rawMap['title'];
    final String? _title = _boundaryAs<String>(raw_title, '/title', violations);
    final Object? raw_owner = rawMap['owner'];
    final String? _owner = _boundaryAs<String>(raw_owner, '/owner', violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<CreateDashboardIntent>(
        targetType: 'CreateDashboardIntent',
        violations: violations,
      );
    }
    return BoundaryOk<CreateDashboardIntent>(
      CreateDashboardIntent(id: _id!, title: _title!, owner: _owner!),
    );
  }

  String get intentName => r'CreateDashboardIntent';

  bool get replaySafe => false;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'create_dashboard_intent',
      'id': this.id,
      'title': this.title,
      'owner': this.owner,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'id': this.id,
    'title': this.title,
    'owner': this.owner,
  });
}

class ListDashboardsIntent implements ZorphyIntentBase {
  ListDashboardsIntent({required this.owner});

  final String owner;

  static const ZorphyIntentDescriptor<ListDashboardsIntent> descriptor =
      _ListDashboardsIntentDescriptor._();

  static ZorphyBoundaryResult<ListDashboardsIntent> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ListDashboardsIntent>(
        targetType: 'ListDashboardsIntent',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'owner', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_owner = rawMap['owner'];
    final String? _owner = _boundaryAs<String>(raw_owner, '/owner', violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<ListDashboardsIntent>(
        targetType: 'ListDashboardsIntent',
        violations: violations,
      );
    }
    return BoundaryOk<ListDashboardsIntent>(
      ListDashboardsIntent(owner: _owner!),
    );
  }

  String get intentName => r'ListDashboardsIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'list_dashboards_intent',
      'owner': this.owner,
    };
  }

  String intentDigest() =>
      ZorphyIntentDigest.compute(intentName, {'owner': this.owner});
}

class GetDashboardIntent implements ZorphyIntentBase {
  GetDashboardIntent({required this.id});

  final String id;

  static const ZorphyIntentDescriptor<GetDashboardIntent> descriptor =
      _GetDashboardIntentDescriptor._();

  static ZorphyBoundaryResult<GetDashboardIntent> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<GetDashboardIntent>(
        targetType: 'GetDashboardIntent',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'id', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, '/id', violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<GetDashboardIntent>(
        targetType: 'GetDashboardIntent',
        violations: violations,
      );
    }
    return BoundaryOk<GetDashboardIntent>(GetDashboardIntent(id: _id!));
  }

  String get intentName => r'GetDashboardIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{'kind': 'get_dashboard_intent', 'id': this.id};
  }

  String intentDigest() =>
      ZorphyIntentDigest.compute(intentName, {'id': this.id});
}

class SaveDashboardIntent implements ZorphyIntentBase {
  SaveDashboardIntent({required this.dashboard});

  final Map<String, Object?> dashboard;

  static const ZorphyIntentDescriptor<SaveDashboardIntent> descriptor =
      _SaveDashboardIntentDescriptor._();

  static ZorphyBoundaryResult<SaveDashboardIntent> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<SaveDashboardIntent>(
        targetType: 'SaveDashboardIntent',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'dashboard', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_dashboard = rawMap['dashboard'];
    Map<String, Object?>? _dashboard;
    final map_dashboard = _boundaryObject(
      raw_dashboard,
      '/dashboard',
      violations,
    );
    if (map_dashboard != null) {
      final decoded_dashboard = <String, Object?>{};
      for (final entry in map_dashboard.entries) {
        final path_dashboard =
            '/dashboard' + '/' + ZorphyPatchWire.pointerToken(entry.key);
        if (map_dashboard[entry.key] == null) {
          decoded_dashboard[entry.key] = null;
        } else {
          final element_dashboard = _boundaryAs<Object?>(
            map_dashboard[entry.key],
            path_dashboard,
            violations,
          );
          if (element_dashboard != null) {
            decoded_dashboard[entry.key] = element_dashboard;
          }
        }
      }
      _dashboard = decoded_dashboard;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<SaveDashboardIntent>(
        targetType: 'SaveDashboardIntent',
        violations: violations,
      );
    }
    return BoundaryOk<SaveDashboardIntent>(
      SaveDashboardIntent(dashboard: _dashboard!),
    );
  }

  String get intentName => r'SaveDashboardIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'save_dashboard_intent',
      'dashboard': this.dashboard,
    };
  }

  String intentDigest() =>
      ZorphyIntentDigest.compute(intentName, {'dashboard': this.dashboard});
}

class AddTileIntent implements ZorphyIntentBase {
  AddTileIntent({required this.dashboardId, required this.tile});

  final String dashboardId;

  final Map<String, Object?> tile;

  static const ZorphyIntentDescriptor<AddTileIntent> descriptor =
      _AddTileIntentDescriptor._();

  static ZorphyBoundaryResult<AddTileIntent> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<AddTileIntent>(
        targetType: 'AddTileIntent',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'dashboardId', 'tile', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_dashboardId = rawMap['dashboardId'];
    final String? _dashboardId = _boundaryAs<String>(
      raw_dashboardId,
      '/dashboardId',
      violations,
    );
    final Object? raw_tile = rawMap['tile'];
    Map<String, Object?>? _tile;
    final map_tile = _boundaryObject(raw_tile, '/tile', violations);
    if (map_tile != null) {
      final decoded_tile = <String, Object?>{};
      for (final entry in map_tile.entries) {
        final path_tile =
            '/tile' + '/' + ZorphyPatchWire.pointerToken(entry.key);
        if (map_tile[entry.key] == null) {
          decoded_tile[entry.key] = null;
        } else {
          final element_tile = _boundaryAs<Object?>(
            map_tile[entry.key],
            path_tile,
            violations,
          );
          if (element_tile != null) {
            decoded_tile[entry.key] = element_tile;
          }
        }
      }
      _tile = decoded_tile;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<AddTileIntent>(
        targetType: 'AddTileIntent',
        violations: violations,
      );
    }
    return BoundaryOk<AddTileIntent>(
      AddTileIntent(dashboardId: _dashboardId!, tile: _tile!),
    );
  }

  String get intentName => r'AddTileIntent';

  bool get replaySafe => false;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'add_tile_intent',
      'dashboardId': this.dashboardId,
      'tile': this.tile,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'dashboardId': this.dashboardId,
    'tile': this.tile,
  });
}

class RemoveTileIntent implements ZorphyIntentBase {
  RemoveTileIntent({required this.dashboardId, required this.tileId});

  final String dashboardId;

  final String tileId;

  static const ZorphyIntentDescriptor<RemoveTileIntent> descriptor =
      _RemoveTileIntentDescriptor._();

  static ZorphyBoundaryResult<RemoveTileIntent> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<RemoveTileIntent>(
        targetType: 'RemoveTileIntent',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'dashboardId', 'tileId', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_dashboardId = rawMap['dashboardId'];
    final String? _dashboardId = _boundaryAs<String>(
      raw_dashboardId,
      '/dashboardId',
      violations,
    );
    final Object? raw_tileId = rawMap['tileId'];
    final String? _tileId = _boundaryAs<String>(
      raw_tileId,
      '/tileId',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<RemoveTileIntent>(
        targetType: 'RemoveTileIntent',
        violations: violations,
      );
    }
    return BoundaryOk<RemoveTileIntent>(
      RemoveTileIntent(dashboardId: _dashboardId!, tileId: _tileId!),
    );
  }

  String get intentName => r'RemoveTileIntent';

  bool get replaySafe => false;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'remove_tile_intent',
      'dashboardId': this.dashboardId,
      'tileId': this.tileId,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'dashboardId': this.dashboardId,
    'tileId': this.tileId,
  });
}

class MoveTileIntent implements ZorphyIntentBase {
  MoveTileIntent({
    required this.dashboardId,
    required this.tileId,
    required this.row,
    required this.column,
  });

  final String dashboardId;

  final String tileId;

  final int row;

  final int column;

  static const ZorphyIntentDescriptor<MoveTileIntent> descriptor =
      _MoveTileIntentDescriptor._();

  static ZorphyBoundaryResult<MoveTileIntent> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<MoveTileIntent>(
        targetType: 'MoveTileIntent',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'dashboardId',
          'tileId',
          'row',
          'column',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_dashboardId = rawMap['dashboardId'];
    final String? _dashboardId = _boundaryAs<String>(
      raw_dashboardId,
      '/dashboardId',
      violations,
    );
    final Object? raw_tileId = rawMap['tileId'];
    final String? _tileId = _boundaryAs<String>(
      raw_tileId,
      '/tileId',
      violations,
    );
    final Object? raw_row = rawMap['row'];
    final int? _row = _boundaryAs<int>(raw_row, '/row', violations);
    final Object? raw_column = rawMap['column'];
    final int? _column = _boundaryAs<int>(raw_column, '/column', violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<MoveTileIntent>(
        targetType: 'MoveTileIntent',
        violations: violations,
      );
    }
    return BoundaryOk<MoveTileIntent>(
      MoveTileIntent(
        dashboardId: _dashboardId!,
        tileId: _tileId!,
        row: _row!,
        column: _column!,
      ),
    );
  }

  String get intentName => r'MoveTileIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'move_tile_intent',
      'dashboardId': this.dashboardId,
      'tileId': this.tileId,
      'row': this.row,
      'column': this.column,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'dashboardId': this.dashboardId,
    'tileId': this.tileId,
    'row': this.row,
    'column': this.column,
  });
}

class ResizeTileIntent implements ZorphyIntentBase {
  ResizeTileIntent({
    required this.dashboardId,
    required this.tileId,
    required this.rowSpan,
    required this.colSpan,
  });

  final String dashboardId;

  final String tileId;

  final int rowSpan;

  final int colSpan;

  static const ZorphyIntentDescriptor<ResizeTileIntent> descriptor =
      _ResizeTileIntentDescriptor._();

  static ZorphyBoundaryResult<ResizeTileIntent> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ResizeTileIntent>(
        targetType: 'ResizeTileIntent',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{
          'dashboardId',
          'tileId',
          'rowSpan',
          'colSpan',
          'kind',
        }.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_dashboardId = rawMap['dashboardId'];
    final String? _dashboardId = _boundaryAs<String>(
      raw_dashboardId,
      '/dashboardId',
      violations,
    );
    final Object? raw_tileId = rawMap['tileId'];
    final String? _tileId = _boundaryAs<String>(
      raw_tileId,
      '/tileId',
      violations,
    );
    final Object? raw_rowSpan = rawMap['rowSpan'];
    final int? _rowSpan = _boundaryAs<int>(raw_rowSpan, '/rowSpan', violations);
    final Object? raw_colSpan = rawMap['colSpan'];
    final int? _colSpan = _boundaryAs<int>(raw_colSpan, '/colSpan', violations);
    if (violations.isNotEmpty) {
      return BoundaryErr<ResizeTileIntent>(
        targetType: 'ResizeTileIntent',
        violations: violations,
      );
    }
    return BoundaryOk<ResizeTileIntent>(
      ResizeTileIntent(
        dashboardId: _dashboardId!,
        tileId: _tileId!,
        rowSpan: _rowSpan!,
        colSpan: _colSpan!,
      ),
    );
  }

  String get intentName => r'ResizeTileIntent';

  bool get replaySafe => true;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'resize_tile_intent',
      'dashboardId': this.dashboardId,
      'tileId': this.tileId,
      'rowSpan': this.rowSpan,
      'colSpan': this.colSpan,
    };
  }

  String intentDigest() => ZorphyIntentDigest.compute(intentName, {
    'dashboardId': this.dashboardId,
    'tileId': this.tileId,
    'rowSpan': this.rowSpan,
    'colSpan': this.colSpan,
  });
}

class ResetDashboardIntent implements ZorphyIntentBase {
  ResetDashboardIntent({required this.dashboardId});

  final String dashboardId;

  static const ZorphyIntentDescriptor<ResetDashboardIntent> descriptor =
      _ResetDashboardIntentDescriptor._();

  static ZorphyBoundaryResult<ResetDashboardIntent> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
    int depth = 0,
    int maxDepth = 64,
  }) {
    final violations = <FieldViolation>[];
    var rawMap = raw;
    final persistedVersion = rawMap['schemaVersion'] ?? 1;
    if (persistedVersion is! int) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion > 1) {
      violations.add(
        FieldViolation(
          path: '/schemaVersion',
          expected: 'int <= 1',
          actual: _boundaryDescribe(persistedVersion),
        ),
      );
    } else if (persistedVersion < 1) {
      rawMap = rawMap;
    }
    if (rawMap.containsKey('schemaVersion')) {
      rawMap = Map<String, Object?>.of(rawMap)..remove('schemaVersion');
    }
    if (depth > maxDepth) {
      return BoundaryErr<ResetDashboardIntent>(
        targetType: 'ResetDashboardIntent',
        violations: <FieldViolation>[
          FieldViolation(
            path: '',
            expected: 'depth <= $maxDepth',
            actual: 'depth $depth',
            code: 'max_depth_exceeded',
          ),
        ],
      );
    }
    if (mode == ZorphyWireMode.strict) {
      for (final key in rawMap.keys) {
        if (!<String>{'dashboardId', 'kind'}.contains(key)) {
          violations.add(
            FieldViolation(
              path: '/${ZorphyPatchWire.pointerToken(key)}',
              expected: 'a declared field',
              actual: 'unknown key',
              code: 'unknown_field',
            ),
          );
        }
      }
    }
    final Object? raw_dashboardId = rawMap['dashboardId'];
    final String? _dashboardId = _boundaryAs<String>(
      raw_dashboardId,
      '/dashboardId',
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<ResetDashboardIntent>(
        targetType: 'ResetDashboardIntent',
        violations: violations,
      );
    }
    return BoundaryOk<ResetDashboardIntent>(
      ResetDashboardIntent(dashboardId: _dashboardId!),
    );
  }

  String get intentName => r'ResetDashboardIntent';

  bool get replaySafe => false;

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding $intentName',
      );
    }
    return <String, Object?>{
      'kind': 'reset_dashboard_intent',
      'dashboardId': this.dashboardId,
    };
  }

  String intentDigest() =>
      ZorphyIntentDigest.compute(intentName, {'dashboardId': this.dashboardId});
}

class _CreateDashboardIntentDescriptor
    implements ZorphyIntentDescriptor<CreateDashboardIntent> {
  const _CreateDashboardIntentDescriptor._();

  String get intentName => r'CreateDashboardIntent';

  bool get replaySafe => false;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<CreateDashboardIntent> fromWire(
    Map<String, Object?> raw,
  ) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<CreateDashboardIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return CreateDashboardIntent.fromWire(raw);
  }
}

class _ListDashboardsIntentDescriptor
    implements ZorphyIntentDescriptor<ListDashboardsIntent> {
  const _ListDashboardsIntentDescriptor._();

  String get intentName => r'ListDashboardsIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<ListDashboardsIntent> fromWire(
    Map<String, Object?> raw,
  ) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<ListDashboardsIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return ListDashboardsIntent.fromWire(raw);
  }
}

class _GetDashboardIntentDescriptor
    implements ZorphyIntentDescriptor<GetDashboardIntent> {
  const _GetDashboardIntentDescriptor._();

  String get intentName => r'GetDashboardIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<GetDashboardIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<GetDashboardIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return GetDashboardIntent.fromWire(raw);
  }
}

class _SaveDashboardIntentDescriptor
    implements ZorphyIntentDescriptor<SaveDashboardIntent> {
  const _SaveDashboardIntentDescriptor._();

  String get intentName => r'SaveDashboardIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<SaveDashboardIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<SaveDashboardIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return SaveDashboardIntent.fromWire(raw);
  }
}

class _AddTileIntentDescriptor
    implements ZorphyIntentDescriptor<AddTileIntent> {
  const _AddTileIntentDescriptor._();

  String get intentName => r'AddTileIntent';

  bool get replaySafe => false;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<AddTileIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<AddTileIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return AddTileIntent.fromWire(raw);
  }
}

class _RemoveTileIntentDescriptor
    implements ZorphyIntentDescriptor<RemoveTileIntent> {
  const _RemoveTileIntentDescriptor._();

  String get intentName => r'RemoveTileIntent';

  bool get replaySafe => false;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<RemoveTileIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<RemoveTileIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return RemoveTileIntent.fromWire(raw);
  }
}

class _MoveTileIntentDescriptor
    implements ZorphyIntentDescriptor<MoveTileIntent> {
  const _MoveTileIntentDescriptor._();

  String get intentName => r'MoveTileIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<MoveTileIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<MoveTileIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return MoveTileIntent.fromWire(raw);
  }
}

class _ResizeTileIntentDescriptor
    implements ZorphyIntentDescriptor<ResizeTileIntent> {
  const _ResizeTileIntentDescriptor._();

  String get intentName => r'ResizeTileIntent';

  bool get replaySafe => true;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<ResizeTileIntent> fromWire(Map<String, Object?> raw) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<ResizeTileIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return ResizeTileIntent.fromWire(raw);
  }
}

class _ResetDashboardIntentDescriptor
    implements ZorphyIntentDescriptor<ResetDashboardIntent> {
  const _ResetDashboardIntentDescriptor._();

  String get intentName => r'ResetDashboardIntent';

  bool get replaySafe => false;

  String get discriminator => r'kind';

  ZorphyBoundaryResult<ResetDashboardIntent> fromWire(
    Map<String, Object?> raw,
  ) {
    return fromWireWith(raw, const <Type, Object? Function(Object?)>{});
  }

  ZorphyBoundaryResult<ResetDashboardIntent> fromWireWith(
    Map<String, Object?> raw,
    Map<Type, Object? Function(Object?)> decoders,
  ) {
    return ResetDashboardIntent.fromWire(raw);
  }
}

class CreateDashboardIntentMockData {
  CreateDashboardIntentMockData._();

  static CreateDashboardIntent single({int seed = 0, int depth = 0}) {
    return CreateDashboardIntent(
      id: 'id-${seed}',
      title: 'title-${seed}',
      owner: 'owner-${seed}',
    );
  }

  static CreateDashboardIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<CreateDashboardIntent> list({int count = 10}) {
    return List<CreateDashboardIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class CreateDashboardIntentWireFixtures {
  CreateDashboardIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return CreateDashboardIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('title'));
    maps.add(Map<String, Object?>.of(base)..['title'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('owner'));
    maps.add(Map<String, Object?>.of(base)..['owner'] = 12345);
    return maps;
  }
}

class ListDashboardsIntentMockData {
  ListDashboardsIntentMockData._();

  static ListDashboardsIntent single({int seed = 0, int depth = 0}) {
    return ListDashboardsIntent(owner: 'owner-${seed}');
  }

  static ListDashboardsIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ListDashboardsIntent> list({int count = 10}) {
    return List<ListDashboardsIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ListDashboardsIntentWireFixtures {
  ListDashboardsIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ListDashboardsIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('owner'));
    maps.add(Map<String, Object?>.of(base)..['owner'] = 12345);
    return maps;
  }
}

class GetDashboardIntentMockData {
  GetDashboardIntentMockData._();

  static GetDashboardIntent single({int seed = 0, int depth = 0}) {
    return GetDashboardIntent(id: 'id-${seed}');
  }

  static GetDashboardIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<GetDashboardIntent> list({int count = 10}) {
    return List<GetDashboardIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class GetDashboardIntentWireFixtures {
  GetDashboardIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return GetDashboardIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('id'));
    maps.add(Map<String, Object?>.of(base)..['id'] = 12345);
    return maps;
  }
}

class SaveDashboardIntentMockData {
  SaveDashboardIntentMockData._();

  static SaveDashboardIntent single({int seed = 0, int depth = 0}) {
    return SaveDashboardIntent(dashboard: {});
  }

  static SaveDashboardIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<SaveDashboardIntent> list({int count = 10}) {
    return List<SaveDashboardIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class SaveDashboardIntentWireFixtures {
  SaveDashboardIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return SaveDashboardIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('dashboard'));
    maps.add(Map<String, Object?>.of(base)..['dashboard'] = 'not-a-map');
    return maps;
  }
}

class AddTileIntentMockData {
  AddTileIntentMockData._();

  static AddTileIntent single({int seed = 0, int depth = 0}) {
    return AddTileIntent(dashboardId: 'dashboardid-${seed}', tile: {});
  }

  static AddTileIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<AddTileIntent> list({int count = 10}) {
    return List<AddTileIntent>.generate(count, (index) => single(seed: index));
  }
}

class AddTileIntentWireFixtures {
  AddTileIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return AddTileIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('dashboardId'));
    maps.add(Map<String, Object?>.of(base)..['dashboardId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('tile'));
    maps.add(Map<String, Object?>.of(base)..['tile'] = 'not-a-map');
    return maps;
  }
}

class RemoveTileIntentMockData {
  RemoveTileIntentMockData._();

  static RemoveTileIntent single({int seed = 0, int depth = 0}) {
    return RemoveTileIntent(
      dashboardId: 'dashboardid-${seed}',
      tileId: 'tileid-${seed}',
    );
  }

  static RemoveTileIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<RemoveTileIntent> list({int count = 10}) {
    return List<RemoveTileIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class RemoveTileIntentWireFixtures {
  RemoveTileIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return RemoveTileIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('dashboardId'));
    maps.add(Map<String, Object?>.of(base)..['dashboardId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('tileId'));
    maps.add(Map<String, Object?>.of(base)..['tileId'] = 12345);
    return maps;
  }
}

class MoveTileIntentMockData {
  MoveTileIntentMockData._();

  static MoveTileIntent single({int seed = 0, int depth = 0}) {
    return MoveTileIntent(
      dashboardId: 'dashboardid-${seed}',
      tileId: 'tileid-${seed}',
      row: seed % 97 + 114,
      column: seed % 97 + 134,
    );
  }

  static MoveTileIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<MoveTileIntent> list({int count = 10}) {
    return List<MoveTileIntent>.generate(count, (index) => single(seed: index));
  }
}

class MoveTileIntentWireFixtures {
  MoveTileIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return MoveTileIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('dashboardId'));
    maps.add(Map<String, Object?>.of(base)..['dashboardId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('tileId'));
    maps.add(Map<String, Object?>.of(base)..['tileId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('row'));
    maps.add(Map<String, Object?>.of(base)..['row'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('column'));
    maps.add(Map<String, Object?>.of(base)..['column'] = 'not-an-int');
    return maps;
  }
}

class ResizeTileIntentMockData {
  ResizeTileIntentMockData._();

  static ResizeTileIntent single({int seed = 0, int depth = 0}) {
    return ResizeTileIntent(
      dashboardId: 'dashboardid-${seed}',
      tileId: 'tileid-${seed}',
      rowSpan: seed % 97 + 796,
      colSpan: seed % 97 + 850,
    );
  }

  static ResizeTileIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ResizeTileIntent> list({int count = 10}) {
    return List<ResizeTileIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ResizeTileIntentWireFixtures {
  ResizeTileIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ResizeTileIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('dashboardId'));
    maps.add(Map<String, Object?>.of(base)..['dashboardId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('tileId'));
    maps.add(Map<String, Object?>.of(base)..['tileId'] = 12345);
    maps.add(Map<String, Object?>.of(base)..remove('rowSpan'));
    maps.add(Map<String, Object?>.of(base)..['rowSpan'] = 'not-an-int');
    maps.add(Map<String, Object?>.of(base)..remove('colSpan'));
    maps.add(Map<String, Object?>.of(base)..['colSpan'] = 'not-an-int');
    return maps;
  }
}

class ResetDashboardIntentMockData {
  ResetDashboardIntentMockData._();

  static ResetDashboardIntent single({int seed = 0, int depth = 0}) {
    return ResetDashboardIntent(dashboardId: 'dashboardid-${seed}');
  }

  static ResetDashboardIntent? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<ResetDashboardIntent> list({int count = 10}) {
    return List<ResetDashboardIntent>.generate(
      count,
      (index) => single(seed: index),
    );
  }
}

class ResetDashboardIntentWireFixtures {
  ResetDashboardIntentWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return ResetDashboardIntentMockData.single(seed: seed).toWire();
  }

  static List<Map<String, Object?>> corruptMaps() {
    final base = validMap();
    final maps = <Map<String, Object?>>[];
    maps.add(Map<String, Object?>.of(base)..remove('dashboardId'));
    maps.add(Map<String, Object?>.of(base)..['dashboardId'] = 12345);
    return maps;
  }
}
