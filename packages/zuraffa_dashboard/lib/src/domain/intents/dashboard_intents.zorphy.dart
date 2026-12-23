// dart format width=80
part of 'dashboard_intents.dart';

// ignore_for_file: type=lint
String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

T? _boundaryAs<T>(Object? value, String path, List<FieldViolation> violations) {
  if (value is T) {
    return value;
  }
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
  if (value is Map<String, Object?>) {
    return value;
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'Map<String, Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [CreateDashboardIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `CreateDashboardIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class CreateDashboardIntentLenses {
  const CreateDashboardIntentLenses();

  ZorphyLens<CreateDashboardIntent, String> get id =>
      const ZorphyLens<CreateDashboardIntent, String>(
        path: CreateDashboardIntent.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(CreateDashboardIntent root) => root.id;

  static CreateDashboardIntent _setId(
    CreateDashboardIntent root,
    String value,
  ) => root.copyWith(id: value);

  ZorphyLens<CreateDashboardIntent, String> get title =>
      const ZorphyLens<CreateDashboardIntent, String>(
        path: CreateDashboardIntent.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String _getTitle(CreateDashboardIntent root) => root.title;

  static CreateDashboardIntent _setTitle(
    CreateDashboardIntent root,
    String value,
  ) => root.copyWith(title: value);

  ZorphyLens<CreateDashboardIntent, String> get owner =>
      const ZorphyLens<CreateDashboardIntent, String>(
        path: CreateDashboardIntent.ownerPointer,
        get: _getOwner,
        set: _setOwner,
      );

  static String _getOwner(CreateDashboardIntent root) => root.owner;

  static CreateDashboardIntent _setOwner(
    CreateDashboardIntent root,
    String value,
  ) => root.copyWith(owner: value);
}

/// Typed lenses over [ListDashboardsIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ListDashboardsIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ListDashboardsIntentLenses {
  const ListDashboardsIntentLenses();

  ZorphyLens<ListDashboardsIntent, String> get owner =>
      const ZorphyLens<ListDashboardsIntent, String>(
        path: ListDashboardsIntent.ownerPointer,
        get: _getOwner,
        set: _setOwner,
      );

  static String _getOwner(ListDashboardsIntent root) => root.owner;

  static ListDashboardsIntent _setOwner(
    ListDashboardsIntent root,
    String value,
  ) => root.copyWith(owner: value);
}

/// Typed lenses over [GetDashboardIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `GetDashboardIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class GetDashboardIntentLenses {
  const GetDashboardIntentLenses();

  ZorphyLens<GetDashboardIntent, String> get id =>
      const ZorphyLens<GetDashboardIntent, String>(
        path: GetDashboardIntent.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(GetDashboardIntent root) => root.id;

  static GetDashboardIntent _setId(GetDashboardIntent root, String value) =>
      root.copyWith(id: value);
}

/// Typed lenses over [SaveDashboardIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `SaveDashboardIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class SaveDashboardIntentLenses {
  const SaveDashboardIntentLenses();

  ZorphyLens<SaveDashboardIntent, Map<String, Object?>> get dashboard =>
      const ZorphyLens<SaveDashboardIntent, Map<String, Object?>>(
        path: SaveDashboardIntent.dashboardPointer,
        get: _getDashboard,
        set: _setDashboard,
      );

  static Map<String, Object?> _getDashboard(SaveDashboardIntent root) =>
      root.dashboard;

  static SaveDashboardIntent _setDashboard(
    SaveDashboardIntent root,
    Map<String, Object?> value,
  ) => root.copyWith(dashboard: value);
}

/// Typed lenses over [AddTileIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `AddTileIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class AddTileIntentLenses {
  const AddTileIntentLenses();

  ZorphyLens<AddTileIntent, String> get dashboardId =>
      const ZorphyLens<AddTileIntent, String>(
        path: AddTileIntent.dashboardIdPointer,
        get: _getDashboardId,
        set: _setDashboardId,
      );

  static String _getDashboardId(AddTileIntent root) => root.dashboardId;

  static AddTileIntent _setDashboardId(AddTileIntent root, String value) =>
      root.copyWith(dashboardId: value);

  ZorphyLens<AddTileIntent, Map<String, Object?>> get tile =>
      const ZorphyLens<AddTileIntent, Map<String, Object?>>(
        path: AddTileIntent.tilePointer,
        get: _getTile,
        set: _setTile,
      );

  static Map<String, Object?> _getTile(AddTileIntent root) => root.tile;

  static AddTileIntent _setTile(
    AddTileIntent root,
    Map<String, Object?> value,
  ) => root.copyWith(tile: value);
}

/// Typed lenses over [RemoveTileIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `RemoveTileIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class RemoveTileIntentLenses {
  const RemoveTileIntentLenses();

  ZorphyLens<RemoveTileIntent, String> get dashboardId =>
      const ZorphyLens<RemoveTileIntent, String>(
        path: RemoveTileIntent.dashboardIdPointer,
        get: _getDashboardId,
        set: _setDashboardId,
      );

  static String _getDashboardId(RemoveTileIntent root) => root.dashboardId;

  static RemoveTileIntent _setDashboardId(
    RemoveTileIntent root,
    String value,
  ) => root.copyWith(dashboardId: value);

  ZorphyLens<RemoveTileIntent, String> get tileId =>
      const ZorphyLens<RemoveTileIntent, String>(
        path: RemoveTileIntent.tileIdPointer,
        get: _getTileId,
        set: _setTileId,
      );

  static String _getTileId(RemoveTileIntent root) => root.tileId;

  static RemoveTileIntent _setTileId(RemoveTileIntent root, String value) =>
      root.copyWith(tileId: value);
}

/// Typed lenses over [MoveTileIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `MoveTileIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class MoveTileIntentLenses {
  const MoveTileIntentLenses();

  ZorphyLens<MoveTileIntent, String> get dashboardId =>
      const ZorphyLens<MoveTileIntent, String>(
        path: MoveTileIntent.dashboardIdPointer,
        get: _getDashboardId,
        set: _setDashboardId,
      );

  static String _getDashboardId(MoveTileIntent root) => root.dashboardId;

  static MoveTileIntent _setDashboardId(MoveTileIntent root, String value) =>
      root.copyWith(dashboardId: value);

  ZorphyLens<MoveTileIntent, String> get tileId =>
      const ZorphyLens<MoveTileIntent, String>(
        path: MoveTileIntent.tileIdPointer,
        get: _getTileId,
        set: _setTileId,
      );

  static String _getTileId(MoveTileIntent root) => root.tileId;

  static MoveTileIntent _setTileId(MoveTileIntent root, String value) =>
      root.copyWith(tileId: value);

  ZorphyLens<MoveTileIntent, int> get row =>
      const ZorphyLens<MoveTileIntent, int>(
        path: MoveTileIntent.rowPointer,
        get: _getRow,
        set: _setRow,
      );

  static int _getRow(MoveTileIntent root) => root.row;

  static MoveTileIntent _setRow(MoveTileIntent root, int value) =>
      root.copyWith(row: value);

  ZorphyLens<MoveTileIntent, int> get column =>
      const ZorphyLens<MoveTileIntent, int>(
        path: MoveTileIntent.columnPointer,
        get: _getColumn,
        set: _setColumn,
      );

  static int _getColumn(MoveTileIntent root) => root.column;

  static MoveTileIntent _setColumn(MoveTileIntent root, int value) =>
      root.copyWith(column: value);
}

/// Typed lenses over [ResizeTileIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ResizeTileIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ResizeTileIntentLenses {
  const ResizeTileIntentLenses();

  ZorphyLens<ResizeTileIntent, String> get dashboardId =>
      const ZorphyLens<ResizeTileIntent, String>(
        path: ResizeTileIntent.dashboardIdPointer,
        get: _getDashboardId,
        set: _setDashboardId,
      );

  static String _getDashboardId(ResizeTileIntent root) => root.dashboardId;

  static ResizeTileIntent _setDashboardId(
    ResizeTileIntent root,
    String value,
  ) => root.copyWith(dashboardId: value);

  ZorphyLens<ResizeTileIntent, String> get tileId =>
      const ZorphyLens<ResizeTileIntent, String>(
        path: ResizeTileIntent.tileIdPointer,
        get: _getTileId,
        set: _setTileId,
      );

  static String _getTileId(ResizeTileIntent root) => root.tileId;

  static ResizeTileIntent _setTileId(ResizeTileIntent root, String value) =>
      root.copyWith(tileId: value);

  ZorphyLens<ResizeTileIntent, int> get rowSpan =>
      const ZorphyLens<ResizeTileIntent, int>(
        path: ResizeTileIntent.rowSpanPointer,
        get: _getRowSpan,
        set: _setRowSpan,
      );

  static int _getRowSpan(ResizeTileIntent root) => root.rowSpan;

  static ResizeTileIntent _setRowSpan(ResizeTileIntent root, int value) =>
      root.copyWith(rowSpan: value);

  ZorphyLens<ResizeTileIntent, int> get colSpan =>
      const ZorphyLens<ResizeTileIntent, int>(
        path: ResizeTileIntent.colSpanPointer,
        get: _getColSpan,
        set: _setColSpan,
      );

  static int _getColSpan(ResizeTileIntent root) => root.colSpan;

  static ResizeTileIntent _setColSpan(ResizeTileIntent root, int value) =>
      root.copyWith(colSpan: value);
}

/// Typed lenses over [ResetDashboardIntent] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `ResetDashboardIntent.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class ResetDashboardIntentLenses {
  const ResetDashboardIntentLenses();

  ZorphyLens<ResetDashboardIntent, String> get dashboardId =>
      const ZorphyLens<ResetDashboardIntent, String>(
        path: ResetDashboardIntent.dashboardIdPointer,
        get: _getDashboardId,
        set: _setDashboardId,
      );

  static String _getDashboardId(ResetDashboardIntent root) => root.dashboardId;

  static ResetDashboardIntent _setDashboardId(
    ResetDashboardIntent root,
    String value,
  ) => root.copyWith(dashboardId: value);
}

final class CreateDashboardIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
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

  static const CreateDashboardIntentLenses lenses =
      CreateDashboardIntentLenses();

  static const String idPointer = '/id';

  static const String titlePointer = '/title';

  static const String ownerPointer = '/owner';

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
    final Object? tag = rawMap['kind'];
    if (tag != 'create_dashboard_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'create_dashboard_intent',
          actual: _boundaryDescribe(tag),
        ),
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

  CreateDashboardIntentCopyWith get copyWith =>
      _CreateDashboardIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is CreateDashboardIntent &&
        this.id == other.id &&
        this.title == other.title &&
        this.owner == other.owner;
  }

  @override
  int get hashCode => Object.hashAll([id, title, owner]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [CreateDashboardIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<CreateDashboardIntent, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      idPointer => ZorphyLens<CreateDashboardIntent, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      titlePointer => ZorphyLens<CreateDashboardIntent, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String),
      ),
      ownerPointer => ZorphyLens<CreateDashboardIntent, Object?>(
        path: ownerPointer,
        get: (root) => root.owner,
        set: (root, value) => root.copyWith(owner: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class CreateDashboardIntentCopyWith {
  CreateDashboardIntent call({String? id, String? title, String? owner});
}

final class _CreateDashboardIntentCopyWith
    implements CreateDashboardIntentCopyWith {
  const _CreateDashboardIntentCopyWith(this._value);

  final CreateDashboardIntent _value;

  @override
  CreateDashboardIntent call({Object? id, Object? title, Object? owner}) {
    _value;
    return CreateDashboardIntent(
      id: id == null ? _value.id : id as String,
      title: title == null ? _value.title : title as String,
      owner: owner == null ? _value.owner : owner as String,
    );
  }
}

final class ListDashboardsIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  ListDashboardsIntent({required this.owner});

  final String owner;

  static const ZorphyIntentDescriptor<ListDashboardsIntent> descriptor =
      _ListDashboardsIntentDescriptor._();

  static const ListDashboardsIntentLenses lenses = ListDashboardsIntentLenses();

  static const String ownerPointer = '/owner';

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
    final Object? tag = rawMap['kind'];
    if (tag != 'list_dashboards_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'list_dashboards_intent',
          actual: _boundaryDescribe(tag),
        ),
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

  ListDashboardsIntentCopyWith get copyWith =>
      _ListDashboardsIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is ListDashboardsIntent && this.owner == other.owner;
  }

  @override
  int get hashCode => Object.hashAll([owner]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ListDashboardsIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ListDashboardsIntent, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      ownerPointer => ZorphyLens<ListDashboardsIntent, Object?>(
        path: ownerPointer,
        get: (root) => root.owner,
        set: (root, value) => root.copyWith(owner: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ListDashboardsIntentCopyWith {
  ListDashboardsIntent call({String? owner});
}

final class _ListDashboardsIntentCopyWith
    implements ListDashboardsIntentCopyWith {
  const _ListDashboardsIntentCopyWith(this._value);

  final ListDashboardsIntent _value;

  @override
  ListDashboardsIntent call({Object? owner}) {
    _value;
    return ListDashboardsIntent(
      owner: owner == null ? _value.owner : owner as String,
    );
  }
}

final class GetDashboardIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  GetDashboardIntent({required this.id});

  final String id;

  static const ZorphyIntentDescriptor<GetDashboardIntent> descriptor =
      _GetDashboardIntentDescriptor._();

  static const GetDashboardIntentLenses lenses = GetDashboardIntentLenses();

  static const String idPointer = '/id';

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
    final Object? tag = rawMap['kind'];
    if (tag != 'get_dashboard_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'get_dashboard_intent',
          actual: _boundaryDescribe(tag),
        ),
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

  GetDashboardIntentCopyWith get copyWith => _GetDashboardIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is GetDashboardIntent && this.id == other.id;
  }

  @override
  int get hashCode => Object.hashAll([id]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [GetDashboardIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<GetDashboardIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<GetDashboardIntent, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class GetDashboardIntentCopyWith {
  GetDashboardIntent call({String? id});
}

final class _GetDashboardIntentCopyWith implements GetDashboardIntentCopyWith {
  const _GetDashboardIntentCopyWith(this._value);

  final GetDashboardIntent _value;

  @override
  GetDashboardIntent call({Object? id}) {
    _value;
    return GetDashboardIntent(id: id == null ? _value.id : id as String);
  }
}

final class SaveDashboardIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  SaveDashboardIntent({required Map<String, Object?> dashboard})
    : dashboard = Map<String, Object?>.unmodifiable(dashboard);

  final Map<String, Object?> dashboard;

  static const ZorphyIntentDescriptor<SaveDashboardIntent> descriptor =
      _SaveDashboardIntentDescriptor._();

  static const SaveDashboardIntentLenses lenses = SaveDashboardIntentLenses();

  static const String dashboardPointer = '/dashboard';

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
    final Object? tag = rawMap['kind'];
    if (tag != 'save_dashboard_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'save_dashboard_intent',
          actual: _boundaryDescribe(tag),
        ),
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

  SaveDashboardIntentCopyWith get copyWith =>
      _SaveDashboardIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is SaveDashboardIntent &&
        ZorphyCollections.equals(this.dashboard, other.dashboard);
  }

  @override
  int get hashCode => Object.hashAll([ZorphyCollections.hash(dashboard)]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [SaveDashboardIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<SaveDashboardIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      dashboardPointer => ZorphyLens<SaveDashboardIntent, Object?>(
        path: dashboardPointer,
        get: (root) => root.dashboard,
        set: (root, value) =>
            root.copyWith(dashboard: value as Map<String, Object?>),
      ),
      _ => null,
    };
  }
}

abstract interface class SaveDashboardIntentCopyWith {
  SaveDashboardIntent call({Map<String, Object?>? dashboard});
}

final class _SaveDashboardIntentCopyWith
    implements SaveDashboardIntentCopyWith {
  const _SaveDashboardIntentCopyWith(this._value);

  final SaveDashboardIntent _value;

  @override
  SaveDashboardIntent call({Object? dashboard}) {
    _value;
    return SaveDashboardIntent(
      dashboard: dashboard == null
          ? _value.dashboard
          : dashboard as Map<String, Object?>,
    );
  }
}

final class AddTileIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  AddTileIntent({required this.dashboardId, required Map<String, Object?> tile})
    : tile = Map<String, Object?>.unmodifiable(tile);

  final String dashboardId;

  final Map<String, Object?> tile;

  static const ZorphyIntentDescriptor<AddTileIntent> descriptor =
      _AddTileIntentDescriptor._();

  static const AddTileIntentLenses lenses = AddTileIntentLenses();

  static const String dashboardIdPointer = '/dashboardId';

  static const String tilePointer = '/tile';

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
    final Object? tag = rawMap['kind'];
    if (tag != 'add_tile_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'add_tile_intent',
          actual: _boundaryDescribe(tag),
        ),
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

  AddTileIntentCopyWith get copyWith => _AddTileIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is AddTileIntent &&
        this.dashboardId == other.dashboardId &&
        ZorphyCollections.equals(this.tile, other.tile);
  }

  @override
  int get hashCode =>
      Object.hashAll([dashboardId, ZorphyCollections.hash(tile)]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [AddTileIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<AddTileIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      dashboardIdPointer => ZorphyLens<AddTileIntent, Object?>(
        path: dashboardIdPointer,
        get: (root) => root.dashboardId,
        set: (root, value) => root.copyWith(dashboardId: value as String),
      ),
      tilePointer => ZorphyLens<AddTileIntent, Object?>(
        path: tilePointer,
        get: (root) => root.tile,
        set: (root, value) =>
            root.copyWith(tile: value as Map<String, Object?>),
      ),
      _ => null,
    };
  }
}

abstract interface class AddTileIntentCopyWith {
  AddTileIntent call({String? dashboardId, Map<String, Object?>? tile});
}

final class _AddTileIntentCopyWith implements AddTileIntentCopyWith {
  const _AddTileIntentCopyWith(this._value);

  final AddTileIntent _value;

  @override
  AddTileIntent call({Object? dashboardId, Object? tile}) {
    _value;
    return AddTileIntent(
      dashboardId: dashboardId == null
          ? _value.dashboardId
          : dashboardId as String,
      tile: tile == null ? _value.tile : tile as Map<String, Object?>,
    );
  }
}

final class RemoveTileIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  RemoveTileIntent({required this.dashboardId, required this.tileId});

  final String dashboardId;

  final String tileId;

  static const ZorphyIntentDescriptor<RemoveTileIntent> descriptor =
      _RemoveTileIntentDescriptor._();

  static const RemoveTileIntentLenses lenses = RemoveTileIntentLenses();

  static const String dashboardIdPointer = '/dashboardId';

  static const String tileIdPointer = '/tileId';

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
    final Object? tag = rawMap['kind'];
    if (tag != 'remove_tile_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'remove_tile_intent',
          actual: _boundaryDescribe(tag),
        ),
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

  RemoveTileIntentCopyWith get copyWith => _RemoveTileIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is RemoveTileIntent &&
        this.dashboardId == other.dashboardId &&
        this.tileId == other.tileId;
  }

  @override
  int get hashCode => Object.hashAll([dashboardId, tileId]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [RemoveTileIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<RemoveTileIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      dashboardIdPointer => ZorphyLens<RemoveTileIntent, Object?>(
        path: dashboardIdPointer,
        get: (root) => root.dashboardId,
        set: (root, value) => root.copyWith(dashboardId: value as String),
      ),
      tileIdPointer => ZorphyLens<RemoveTileIntent, Object?>(
        path: tileIdPointer,
        get: (root) => root.tileId,
        set: (root, value) => root.copyWith(tileId: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class RemoveTileIntentCopyWith {
  RemoveTileIntent call({String? dashboardId, String? tileId});
}

final class _RemoveTileIntentCopyWith implements RemoveTileIntentCopyWith {
  const _RemoveTileIntentCopyWith(this._value);

  final RemoveTileIntent _value;

  @override
  RemoveTileIntent call({Object? dashboardId, Object? tileId}) {
    _value;
    return RemoveTileIntent(
      dashboardId: dashboardId == null
          ? _value.dashboardId
          : dashboardId as String,
      tileId: tileId == null ? _value.tileId : tileId as String,
    );
  }
}

final class MoveTileIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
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

  static const MoveTileIntentLenses lenses = MoveTileIntentLenses();

  static const String dashboardIdPointer = '/dashboardId';

  static const String tileIdPointer = '/tileId';

  static const String rowPointer = '/row';

  static const String columnPointer = '/column';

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
    final Object? tag = rawMap['kind'];
    if (tag != 'move_tile_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'move_tile_intent',
          actual: _boundaryDescribe(tag),
        ),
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

  MoveTileIntentCopyWith get copyWith => _MoveTileIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is MoveTileIntent &&
        this.dashboardId == other.dashboardId &&
        this.tileId == other.tileId &&
        this.row == other.row &&
        this.column == other.column;
  }

  @override
  int get hashCode => Object.hashAll([dashboardId, tileId, row, column]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [MoveTileIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<MoveTileIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      dashboardIdPointer => ZorphyLens<MoveTileIntent, Object?>(
        path: dashboardIdPointer,
        get: (root) => root.dashboardId,
        set: (root, value) => root.copyWith(dashboardId: value as String),
      ),
      tileIdPointer => ZorphyLens<MoveTileIntent, Object?>(
        path: tileIdPointer,
        get: (root) => root.tileId,
        set: (root, value) => root.copyWith(tileId: value as String),
      ),
      rowPointer => ZorphyLens<MoveTileIntent, Object?>(
        path: rowPointer,
        get: (root) => root.row,
        set: (root, value) => root.copyWith(row: value as int),
      ),
      columnPointer => ZorphyLens<MoveTileIntent, Object?>(
        path: columnPointer,
        get: (root) => root.column,
        set: (root, value) => root.copyWith(column: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class MoveTileIntentCopyWith {
  MoveTileIntent call({
    String? dashboardId,
    String? tileId,
    int? row,
    int? column,
  });
}

final class _MoveTileIntentCopyWith implements MoveTileIntentCopyWith {
  const _MoveTileIntentCopyWith(this._value);

  final MoveTileIntent _value;

  @override
  MoveTileIntent call({
    Object? dashboardId,
    Object? tileId,
    Object? row,
    Object? column,
  }) {
    _value;
    return MoveTileIntent(
      dashboardId: dashboardId == null
          ? _value.dashboardId
          : dashboardId as String,
      tileId: tileId == null ? _value.tileId : tileId as String,
      row: row == null ? _value.row : row as int,
      column: column == null ? _value.column : column as int,
    );
  }
}

final class ResizeTileIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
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

  static const ResizeTileIntentLenses lenses = ResizeTileIntentLenses();

  static const String dashboardIdPointer = '/dashboardId';

  static const String tileIdPointer = '/tileId';

  static const String rowSpanPointer = '/rowSpan';

  static const String colSpanPointer = '/colSpan';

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
    final Object? tag = rawMap['kind'];
    if (tag != 'resize_tile_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'resize_tile_intent',
          actual: _boundaryDescribe(tag),
        ),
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

  ResizeTileIntentCopyWith get copyWith => _ResizeTileIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is ResizeTileIntent &&
        this.dashboardId == other.dashboardId &&
        this.tileId == other.tileId &&
        this.rowSpan == other.rowSpan &&
        this.colSpan == other.colSpan;
  }

  @override
  int get hashCode => Object.hashAll([dashboardId, tileId, rowSpan, colSpan]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ResizeTileIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ResizeTileIntent, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      dashboardIdPointer => ZorphyLens<ResizeTileIntent, Object?>(
        path: dashboardIdPointer,
        get: (root) => root.dashboardId,
        set: (root, value) => root.copyWith(dashboardId: value as String),
      ),
      tileIdPointer => ZorphyLens<ResizeTileIntent, Object?>(
        path: tileIdPointer,
        get: (root) => root.tileId,
        set: (root, value) => root.copyWith(tileId: value as String),
      ),
      rowSpanPointer => ZorphyLens<ResizeTileIntent, Object?>(
        path: rowSpanPointer,
        get: (root) => root.rowSpan,
        set: (root, value) => root.copyWith(rowSpan: value as int),
      ),
      colSpanPointer => ZorphyLens<ResizeTileIntent, Object?>(
        path: colSpanPointer,
        get: (root) => root.colSpan,
        set: (root, value) => root.copyWith(colSpan: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class ResizeTileIntentCopyWith {
  ResizeTileIntent call({
    String? dashboardId,
    String? tileId,
    int? rowSpan,
    int? colSpan,
  });
}

final class _ResizeTileIntentCopyWith implements ResizeTileIntentCopyWith {
  const _ResizeTileIntentCopyWith(this._value);

  final ResizeTileIntent _value;

  @override
  ResizeTileIntent call({
    Object? dashboardId,
    Object? tileId,
    Object? rowSpan,
    Object? colSpan,
  }) {
    _value;
    return ResizeTileIntent(
      dashboardId: dashboardId == null
          ? _value.dashboardId
          : dashboardId as String,
      tileId: tileId == null ? _value.tileId : tileId as String,
      rowSpan: rowSpan == null ? _value.rowSpan : rowSpan as int,
      colSpan: colSpan == null ? _value.colSpan : colSpan as int,
    );
  }
}

final class ResetDashboardIntent
    implements
        ZorphyIntentBase,
        ZorphyBoundedWireEncodable,
        ZorphyIntentDigestible {
  ResetDashboardIntent({required this.dashboardId});

  final String dashboardId;

  static const ZorphyIntentDescriptor<ResetDashboardIntent> descriptor =
      _ResetDashboardIntentDescriptor._();

  static const ResetDashboardIntentLenses lenses = ResetDashboardIntentLenses();

  static const String dashboardIdPointer = '/dashboardId';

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
    final Object? tag = rawMap['kind'];
    if (tag != 'reset_dashboard_intent') {
      violations.add(
        FieldViolation(
          path: '/kind',
          expected: 'reset_dashboard_intent',
          actual: _boundaryDescribe(tag),
        ),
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

  ResetDashboardIntentCopyWith get copyWith =>
      _ResetDashboardIntentCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (_zorphyIntentIdentical(this, other)) return true;
    return other is ResetDashboardIntent &&
        this.dashboardId == other.dashboardId;
  }

  @override
  int get hashCode => Object.hashAll([dashboardId]);

  /// Resolves a JSON Pointer into a [ZorphyLens] over [ResetDashboardIntent].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<ResetDashboardIntent, Object?>? resolvePath(
    String pointer,
  ) {
    return switch (pointer) {
      dashboardIdPointer => ZorphyLens<ResetDashboardIntent, Object?>(
        path: dashboardIdPointer,
        get: (root) => root.dashboardId,
        set: (root, value) => root.copyWith(dashboardId: value as String),
      ),
      _ => null,
    };
  }
}

abstract interface class ResetDashboardIntentCopyWith {
  ResetDashboardIntent call({String? dashboardId});
}

final class _ResetDashboardIntentCopyWith
    implements ResetDashboardIntentCopyWith {
  const _ResetDashboardIntentCopyWith(this._value);

  final ResetDashboardIntent _value;

  @override
  ResetDashboardIntent call({Object? dashboardId}) {
    _value;
    return ResetDashboardIntent(
      dashboardId: dashboardId == null
          ? _value.dashboardId
          : dashboardId as String,
    );
  }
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

bool _zorphyIntentIdentical(Object? a, Object? b) {
  return identical(a, b);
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

final class CreateDashboardIntentWireCodecs {
  CreateDashboardIntentWireCodecs._();

  static final ZorphyWireCodecTable<CreateDashboardIntent> table =
      ZorphyWireCodecTable<CreateDashboardIntent>(
        <ZorphyWireCodecEntry<CreateDashboardIntent>>[
          ZorphyWireCodecEntry<CreateDashboardIntent>(
            typeName: 'create_dashboard_intent',
            matches: (Object? value) => value is CreateDashboardIntent,
            encode: (CreateDashboardIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                CreateDashboardIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}

final class ListDashboardsIntentWireCodecs {
  ListDashboardsIntentWireCodecs._();

  static final ZorphyWireCodecTable<ListDashboardsIntent> table =
      ZorphyWireCodecTable<ListDashboardsIntent>(
        <ZorphyWireCodecEntry<ListDashboardsIntent>>[
          ZorphyWireCodecEntry<ListDashboardsIntent>(
            typeName: 'list_dashboards_intent',
            matches: (Object? value) => value is ListDashboardsIntent,
            encode: (ListDashboardsIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                ListDashboardsIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}

final class GetDashboardIntentWireCodecs {
  GetDashboardIntentWireCodecs._();

  static final ZorphyWireCodecTable<GetDashboardIntent> table =
      ZorphyWireCodecTable<GetDashboardIntent>(
        <ZorphyWireCodecEntry<GetDashboardIntent>>[
          ZorphyWireCodecEntry<GetDashboardIntent>(
            typeName: 'get_dashboard_intent',
            matches: (Object? value) => value is GetDashboardIntent,
            encode: (GetDashboardIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                GetDashboardIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}

final class SaveDashboardIntentWireCodecs {
  SaveDashboardIntentWireCodecs._();

  static final ZorphyWireCodecTable<SaveDashboardIntent> table =
      ZorphyWireCodecTable<SaveDashboardIntent>(
        <ZorphyWireCodecEntry<SaveDashboardIntent>>[
          ZorphyWireCodecEntry<SaveDashboardIntent>(
            typeName: 'save_dashboard_intent',
            matches: (Object? value) => value is SaveDashboardIntent,
            encode: (SaveDashboardIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                SaveDashboardIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}

final class AddTileIntentWireCodecs {
  AddTileIntentWireCodecs._();

  static final ZorphyWireCodecTable<AddTileIntent> table =
      ZorphyWireCodecTable<AddTileIntent>(<ZorphyWireCodecEntry<AddTileIntent>>[
        ZorphyWireCodecEntry<AddTileIntent>(
          typeName: 'add_tile_intent',
          matches: (Object? value) => value is AddTileIntent,
          encode: (AddTileIntent value) => value.toWire(),
          decode: (Map<String, Object?> wire) =>
              AddTileIntent.fromWire(wire).valueOrNull,
        ),
      ]);
}

final class RemoveTileIntentWireCodecs {
  RemoveTileIntentWireCodecs._();

  static final ZorphyWireCodecTable<RemoveTileIntent> table =
      ZorphyWireCodecTable<RemoveTileIntent>(
        <ZorphyWireCodecEntry<RemoveTileIntent>>[
          ZorphyWireCodecEntry<RemoveTileIntent>(
            typeName: 'remove_tile_intent',
            matches: (Object? value) => value is RemoveTileIntent,
            encode: (RemoveTileIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                RemoveTileIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}

final class MoveTileIntentWireCodecs {
  MoveTileIntentWireCodecs._();

  static final ZorphyWireCodecTable<MoveTileIntent> table =
      ZorphyWireCodecTable<MoveTileIntent>(
        <ZorphyWireCodecEntry<MoveTileIntent>>[
          ZorphyWireCodecEntry<MoveTileIntent>(
            typeName: 'move_tile_intent',
            matches: (Object? value) => value is MoveTileIntent,
            encode: (MoveTileIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                MoveTileIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}

final class ResizeTileIntentWireCodecs {
  ResizeTileIntentWireCodecs._();

  static final ZorphyWireCodecTable<ResizeTileIntent> table =
      ZorphyWireCodecTable<ResizeTileIntent>(
        <ZorphyWireCodecEntry<ResizeTileIntent>>[
          ZorphyWireCodecEntry<ResizeTileIntent>(
            typeName: 'resize_tile_intent',
            matches: (Object? value) => value is ResizeTileIntent,
            encode: (ResizeTileIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                ResizeTileIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}

final class ResetDashboardIntentWireCodecs {
  ResetDashboardIntentWireCodecs._();

  static final ZorphyWireCodecTable<ResetDashboardIntent> table =
      ZorphyWireCodecTable<ResetDashboardIntent>(
        <ZorphyWireCodecEntry<ResetDashboardIntent>>[
          ZorphyWireCodecEntry<ResetDashboardIntent>(
            typeName: 'reset_dashboard_intent',
            matches: (Object? value) => value is ResetDashboardIntent,
            encode: (ResetDashboardIntent value) => value.toWire(),
            decode: (Map<String, Object?> wire) =>
                ResetDashboardIntent.fromWire(wire).valueOrNull,
          ),
        ],
      );
}
