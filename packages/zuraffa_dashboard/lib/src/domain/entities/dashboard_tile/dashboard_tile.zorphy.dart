// dart format width=80
part of 'dashboard_tile.dart';

// ignore_for_file: type=lint
final class DashboardTile
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  DashboardTile.fromTrusted({
    required this.id,
    required this.type,
    required this.title,
    required this.placement,
    required this.enabled,
    required Map<String, Object?> config,
  }) : config = Map<String, Object?>.unmodifiable(config);

  final String id;

  final String type;

  final String title;

  final TilePlacement placement;

  final bool enabled;

  final Map<String, Object?> config;

  static const DashboardTileLenses lenses = DashboardTileLenses();

  static const ZorphyValueDescriptor<DashboardTile> descriptor =
      _DashboardTileDescriptor._();

  static const String idPointer = '/id';

  static const String typePointer = '/type';

  static const String titlePointer = '/title';

  static const String placementPointer = '/placement';

  static const String enabledPointer = '/enabled';

  static const String configPointer = '/config';

  DashboardTileCopyWith get copyWith => _DashboardTileCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DashboardTile &&
        this.id == other.id &&
        this.type == other.type &&
        this.title == other.title &&
        this.placement == other.placement &&
        this.enabled == other.enabled &&
        ZorphyCollections.equals(this.config, other.config);
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    type,
    title,
    placement,
    enabled,
    ZorphyCollections.hash(config),
  ]);

  @override
  String toString() =>
      'DashboardTile(id: ${id}, type: ${type}, title: ${title}, placement: ${placement}, enabled: ${enabled}, config: ${config})';

  static ZorphyBoundaryResult<DashboardTile> fromWire(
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
      return BoundaryErr<DashboardTile>(
        targetType: 'DashboardTile',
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
          'id',
          'type',
          'title',
          'placement',
          'enabled',
          'config',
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
    final Object? raw_id = rawMap['id'];
    final String? _id = _boundaryAs<String>(raw_id, idPointer, violations);
    final Object? raw_type = rawMap['type'];
    final String? _type = _boundaryAs<String>(
      raw_type,
      typePointer,
      violations,
    );
    final Object? raw_title = rawMap['title'];
    final String? _title = _boundaryAs<String>(
      raw_title,
      titlePointer,
      violations,
    );
    final Object? raw_placement = rawMap['placement'];
    TilePlacement? _placement;
    final map_placement = _boundaryObject(
      raw_placement,
      placementPointer,
      violations,
    );
    if (map_placement != null) {
      TilePlacement.fromWire(
        map_placement,
        mode: mode,
        depth: depth + 1,
        maxDepth: maxDepth,
      ).fold(
        (value) {
          _placement = value;
        },
        (error) => violations.addAll(
          _boundaryPrefix(error.violations, placementPointer),
        ),
      );
    }
    final Object? raw_enabled = rawMap['enabled'];
    final bool? _enabled = _boundaryAs<bool>(
      raw_enabled,
      enabledPointer,
      violations,
    );
    final Object? raw_config = rawMap['config'];
    Map<String, Object?>? _config;
    final map_config = _boundaryObject(raw_config, configPointer, violations);
    if (map_config != null) {
      final decoded_config = <String, Object?>{};
      for (final entry in map_config.entries) {
        final path_config =
            configPointer + '/' + ZorphyPatchWire.pointerToken(entry.key);
        if (map_config[entry.key] == null) {
          decoded_config[entry.key] = null;
        } else {
          final element_config = _boundaryAs<Object?>(
            map_config[entry.key],
            path_config,
            violations,
          );
          if (element_config != null) {
            decoded_config[entry.key] = element_config;
          }
        }
      }
      _config = decoded_config;
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<DashboardTile>(
        targetType: 'DashboardTile',
        violations: violations,
      );
    }
    return BoundaryOk<DashboardTile>(
      DashboardTile.fromTrusted(
        id: _id!,
        type: _type!,
        title: _title!,
        placement: _placement!,
        enabled: _enabled!,
        config: _config!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding DashboardTile',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['type'] = this.type;
    map['title'] = this.title;
    map['placement'] = this.placement.toWire(
      depth: depth + 1,
      maxDepth: maxDepth,
    );
    map['enabled'] = this.enabled;
    map['config'] = this.config;
    return map;
  }

  static ZorphyBoundaryResult<DashboardTile> fromJson(
    Map<String, dynamic> json,
  ) {
    return DashboardTile.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [DashboardTile].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<DashboardTile, Object?>? resolvePath(String pointer) {
    final separator = pointer.indexOf('/', 1);
    if (separator > 0) {
      final remainder = pointer.substring(separator);
      if (pointer.startsWith('/placement/')) {
        final nested = TilePlacement.resolvePath(remainder);
        if (nested == null) return null;
        return ZorphyLens<DashboardTile, TilePlacement>(
          path: placementPointer,
          get: (root) => root.placement,
          set: (root, value) => root.copyWith(placement: value),
        ).then(nested);
      }
    }
    return switch (pointer) {
      idPointer => ZorphyLens<DashboardTile, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      typePointer => ZorphyLens<DashboardTile, Object?>(
        path: typePointer,
        get: (root) => root.type,
        set: (root, value) => root.copyWith(type: value as String),
      ),
      titlePointer => ZorphyLens<DashboardTile, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String),
      ),
      placementPointer => ZorphyLens<DashboardTile, Object?>(
        path: placementPointer,
        get: (root) => root.placement,
        set: (root, value) => root.copyWith(placement: value as TilePlacement),
      ),
      enabledPointer => ZorphyLens<DashboardTile, Object?>(
        path: enabledPointer,
        get: (root) => root.enabled,
        set: (root, value) => root.copyWith(enabled: value as bool),
      ),
      configPointer => ZorphyLens<DashboardTile, Object?>(
        path: configPointer,
        get: (root) => root.config,
        set: (root, value) =>
            root.copyWith(config: value as Map<String, Object?>),
      ),
      _ => null,
    };
  }
}

abstract interface class DashboardTileCopyWith {
  DashboardTile call({
    String? id,
    String? type,
    String? title,
    TilePlacement? placement,
    bool? enabled,
    Map<String, Object?>? config,
  });
}

final class _DashboardTileCopyWith implements DashboardTileCopyWith {
  const _DashboardTileCopyWith(this._value);

  final DashboardTile _value;

  @override
  DashboardTile call({
    Object? id,
    Object? type,
    Object? title,
    Object? placement,
    Object? enabled,
    Object? config,
  }) {
    _value;
    return DashboardTile.fromTrusted(
      id: id == null ? _value.id : id as String,
      type: type == null ? _value.type : type as String,
      title: title == null ? _value.title : title as String,
      placement: placement == null
          ? _value.placement
          : placement as TilePlacement,
      enabled: enabled == null ? _value.enabled : enabled as bool,
      config: config == null ? _value.config : config as Map<String, Object?>,
    );
  }
}

class DashboardTileMockData {
  DashboardTileMockData._();

  static DashboardTile single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'DashboardTileMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return DashboardTile.fromTrusted(
      id: 'id-${seed}',
      type: 'type-${seed}',
      title: 'title-${seed}',
      placement: TilePlacementMockData.single(seed: seed, depth: depth + 1),
      enabled: (seed + 465) % 2 == 0,
      config: {},
    );
  }

  static DashboardTile? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<DashboardTile> list({int count = 10}) {
    return List<DashboardTile>.generate(count, (index) => single(seed: index));
  }
}

String _boundaryDescribe(Object? value) {
  if (value == null) {
    return 'null';
  }
  final text = value.toString();
  final clipped = text.length > 60 ? '${text.substring(0, 60)}…' : text;
  return '${value.runtimeType} ("$clipped")';
}

List<FieldViolation> _boundaryPrefix(
  List<FieldViolation> violations,
  String path,
) {
  return violations
      .map(
        (violation) => FieldViolation(
          path: path + violation.path,
          expected: violation.expected,
          actual: violation.actual,
          code: violation.code,
        ),
      )
      .toList();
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

/// Typed lenses over [DashboardTile] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `DashboardTile.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DashboardTileLenses {
  const DashboardTileLenses();

  ZorphyLens<DashboardTile, String> get id =>
      const ZorphyLens<DashboardTile, String>(
        path: DashboardTile.idPointer,
        get: _getId,
        set: _setId,
      );

  static String _getId(DashboardTile root) => root.id;

  static DashboardTile _setId(DashboardTile root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<DashboardTile, String> get type =>
      const ZorphyLens<DashboardTile, String>(
        path: DashboardTile.typePointer,
        get: _getType,
        set: _setType,
      );

  static String _getType(DashboardTile root) => root.type;

  static DashboardTile _setType(DashboardTile root, String value) =>
      root.copyWith(type: value);

  ZorphyLens<DashboardTile, String> get title =>
      const ZorphyLens<DashboardTile, String>(
        path: DashboardTile.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String _getTitle(DashboardTile root) => root.title;

  static DashboardTile _setTitle(DashboardTile root, String value) =>
      root.copyWith(title: value);

  ZorphyLens<DashboardTile, TilePlacement> get placement =>
      const ZorphyLens<DashboardTile, TilePlacement>(
        path: DashboardTile.placementPointer,
        get: _getPlacement,
        set: _setPlacement,
      );

  static TilePlacement _getPlacement(DashboardTile root) => root.placement;

  static DashboardTile _setPlacement(DashboardTile root, TilePlacement value) =>
      root.copyWith(placement: value);

  ZorphyLens<DashboardTile, bool> get enabled =>
      const ZorphyLens<DashboardTile, bool>(
        path: DashboardTile.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static bool _getEnabled(DashboardTile root) => root.enabled;

  static DashboardTile _setEnabled(DashboardTile root, bool value) =>
      root.copyWith(enabled: value);

  ZorphyLens<DashboardTile, Map<String, Object?>> get config =>
      const ZorphyLens<DashboardTile, Map<String, Object?>>(
        path: DashboardTile.configPointer,
        get: _getConfig,
        set: _setConfig,
      );

  static Map<String, Object?> _getConfig(DashboardTile root) => root.config;

  static DashboardTile _setConfig(
    DashboardTile root,
    Map<String, Object?> value,
  ) => root.copyWith(config: value);
}

/// Typed field descriptors over [DashboardTile] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DashboardTileFields.all`.
abstract final class DashboardTileFields {
  static const ZorphyField<DashboardTile, String> id =
      ZorphyField<DashboardTile, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: DashboardTile.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<DashboardTile, String> type =
      ZorphyField<DashboardTile, String>(
        name: 'type',
        jsonKey: 'type',
        pointer: DashboardTile.typePointer,
        get: _getType,
        set: _setType,
      );

  static const ZorphyField<DashboardTile, String> title =
      ZorphyField<DashboardTile, String>(
        name: 'title',
        jsonKey: 'title',
        pointer: DashboardTile.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<DashboardTile, TilePlacement> placement =
      ZorphyField<DashboardTile, TilePlacement>(
        name: 'placement',
        jsonKey: 'placement',
        pointer: DashboardTile.placementPointer,
        get: _getPlacement,
        set: _setPlacement,
      );

  static const ZorphyField<DashboardTile, bool> enabled =
      ZorphyField<DashboardTile, bool>(
        name: 'enabled',
        jsonKey: 'enabled',
        pointer: DashboardTile.enabledPointer,
        get: _getEnabled,
        set: _setEnabled,
      );

  static const ZorphyField<DashboardTile, Map<String, Object?>> config =
      ZorphyField<DashboardTile, Map<String, Object?>>(
        name: 'config',
        jsonKey: 'config',
        pointer: DashboardTile.configPointer,
        get: _getConfig,
        set: _setConfig,
      );

  static final List<ZorphyField<DashboardTile, Object?>> all =
      List.unmodifiable([
        id.asObject,
        type.asObject,
        title.asObject,
        placement.asObject,
        enabled.asObject,
        config.asObject,
      ]);

  static String _getId(DashboardTile root) => root.id;

  static DashboardTile _setId(DashboardTile root, String value) =>
      root.copyWith(id: value);

  static String _getType(DashboardTile root) => root.type;

  static DashboardTile _setType(DashboardTile root, String value) =>
      root.copyWith(type: value);

  static String _getTitle(DashboardTile root) => root.title;

  static DashboardTile _setTitle(DashboardTile root, String value) =>
      root.copyWith(title: value);

  static TilePlacement _getPlacement(DashboardTile root) => root.placement;

  static DashboardTile _setPlacement(DashboardTile root, TilePlacement value) =>
      root.copyWith(placement: value);

  static bool _getEnabled(DashboardTile root) => root.enabled;

  static DashboardTile _setEnabled(DashboardTile root, bool value) =>
      root.copyWith(enabled: value);

  static Map<String, Object?> _getConfig(DashboardTile root) => root.config;

  static DashboardTile _setConfig(
    DashboardTile root,
    Map<String, Object?> value,
  ) => root.copyWith(config: value);
}

/// The reflection-free value descriptor for [DashboardTile] (arrrrny/zorphy#1167).
final class _DashboardTileDescriptor
    implements ZorphyValueDescriptor<DashboardTile> {
  const _DashboardTileDescriptor._();

  String get typeName {
    return 'DashboardTile';
  }

  List<Field<DashboardTile, Object?>> get fields {
    return [
      Field<DashboardTile, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<DashboardTile, Object?>(
        'type',
        (entity) => entity.type,
        (entity, value) => entity.copyWith(type: value as String),
      ),
      Field<DashboardTile, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String),
      ),
      Field<DashboardTile, Object?>(
        'placement',
        (entity) => entity.placement,
        (entity, value) => entity.copyWith(placement: value as TilePlacement),
      ),
      Field<DashboardTile, Object?>(
        'enabled',
        (entity) => entity.enabled,
        (entity, value) => entity.copyWith(enabled: value as bool),
      ),
      Field<DashboardTile, Object?>(
        'config',
        (entity) => entity.config,
        (entity, value) =>
            entity.copyWith(config: value as Map<String, Object?>),
      ),
    ];
  }

  Map<String, Object?> toWire(DashboardTile entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<DashboardTile> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return DashboardTile.fromWire(raw, mode: mode);
  }

  Field<DashboardTile, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
