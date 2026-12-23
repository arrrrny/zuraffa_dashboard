// dart format width=80
part of 'dashboard.dart';

// ignore_for_file: type=lint
final class Dashboard
    implements ZorphyEntityBase<String>, ZorphyBoundedWireEncodable {
  Dashboard.fromTrusted({
    required this.id,
    required this.title,
    required this.owner,
    required List<DashboardTile> tiles,
    required this.isDefault,
  }) : tiles = List<DashboardTile>.unmodifiable(tiles);

  final String id;

  final String title;

  final String owner;

  final List<DashboardTile> tiles;

  final bool isDefault;

  static const DashboardLenses lenses = DashboardLenses();

  static const ZorphySingleKeyDescriptor<Dashboard> descriptor =
      _DashboardDescriptor._();

  static const String idPointer = '/id';

  static const String titlePointer = '/title';

  static const String ownerPointer = '/owner';

  static const String tilesPointer = '/tiles';

  static const String isDefaultPointer = '/isDefault';

  DashboardCopyWith get copyWith => _DashboardCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Dashboard &&
        this.id == other.id &&
        this.title == other.title &&
        this.owner == other.owner &&
        ZorphyCollections.equals(this.tiles, other.tiles) &&
        this.isDefault == other.isDefault;
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    owner,
    ZorphyCollections.hash(tiles),
    isDefault,
  ]);

  @override
  String toString() =>
      'Dashboard(id: ${id}, title: ${title}, owner: ${owner}, tiles: ${tiles}, isDefault: ${isDefault})';

  String get principalKey => id;

  static ZorphyBoundaryResult<Dashboard> fromWire(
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
      return BoundaryErr<Dashboard>(
        targetType: 'Dashboard',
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
          'title',
          'owner',
          'tiles',
          'isDefault',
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
    final Object? raw_title = rawMap['title'];
    final String? _title = _boundaryAs<String>(
      raw_title,
      titlePointer,
      violations,
    );
    final Object? raw_owner = rawMap['owner'];
    final String? _owner = _boundaryAs<String>(
      raw_owner,
      ownerPointer,
      violations,
    );
    final Object? raw_tiles = rawMap['tiles'];
    List<DashboardTile>? _tiles;
    final list_tiles = _boundaryList(raw_tiles, tilesPointer, violations);
    if (list_tiles != null) {
      final decoded_tiles = <DashboardTile>[];
      for (var i = 0; i < list_tiles.length; i++) {
        final path_tiles = tilesPointer + '[$i]';
        final element_tiles = _boundaryObject(
          list_tiles[i],
          path_tiles,
          violations,
        );
        if (element_tiles != null) {
          DashboardTile.fromWire(
            element_tiles,
            mode: mode,
            depth: depth + 1,
            maxDepth: maxDepth,
          ).fold(
            (value) => decoded_tiles.add(value),
            (error) => violations.addAll(
              _boundaryPrefix(error.violations, path_tiles),
            ),
          );
        }
      }
      _tiles = decoded_tiles;
    }
    final Object? raw_isDefault = rawMap['isDefault'];
    final bool? _isDefault = _boundaryAs<bool>(
      raw_isDefault,
      isDefaultPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<Dashboard>(
        targetType: 'Dashboard',
        violations: violations,
      );
    }
    return BoundaryOk<Dashboard>(
      Dashboard.fromTrusted(
        id: _id!,
        title: _title!,
        owner: _owner!,
        tiles: _tiles!,
        isDefault: _isDefault!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding Dashboard',
      );
    }
    final map = <String, Object?>{};
    map['id'] = this.id;
    map['title'] = this.title;
    map['owner'] = this.owner;
    map['tiles'] = this.tiles
        .map((e) => e.toWire(depth: depth + 1, maxDepth: maxDepth))
        .toList();
    map['isDefault'] = this.isDefault;
    return map;
  }

  static ZorphyBoundaryResult<Dashboard> fromJson(Map<String, dynamic> json) {
    return Dashboard.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [Dashboard].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<Dashboard, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      idPointer => ZorphyLens<Dashboard, Object?>(
        path: idPointer,
        get: (root) => root.id,
        set: (root, value) => root.copyWith(id: value as String),
      ),
      titlePointer => ZorphyLens<Dashboard, Object?>(
        path: titlePointer,
        get: (root) => root.title,
        set: (root, value) => root.copyWith(title: value as String),
      ),
      ownerPointer => ZorphyLens<Dashboard, Object?>(
        path: ownerPointer,
        get: (root) => root.owner,
        set: (root, value) => root.copyWith(owner: value as String),
      ),
      tilesPointer => ZorphyLens<Dashboard, Object?>(
        path: tilesPointer,
        get: (root) => root.tiles,
        set: (root, value) =>
            root.copyWith(tiles: value as List<DashboardTile>),
      ),
      isDefaultPointer => ZorphyLens<Dashboard, Object?>(
        path: isDefaultPointer,
        get: (root) => root.isDefault,
        set: (root, value) => root.copyWith(isDefault: value as bool),
      ),
      _ => null,
    };
  }
}

abstract interface class DashboardCopyWith {
  Dashboard call({
    String? id,
    String? title,
    String? owner,
    List<DashboardTile>? tiles,
    bool? isDefault,
  });
}

final class _DashboardCopyWith implements DashboardCopyWith {
  const _DashboardCopyWith(this._value);

  final Dashboard _value;

  @override
  Dashboard call({
    Object? id,
    Object? title,
    Object? owner,
    Object? tiles,
    Object? isDefault,
  }) {
    _value;
    return Dashboard.fromTrusted(
      id: id == null ? _value.id : id as String,
      title: title == null ? _value.title : title as String,
      owner: owner == null ? _value.owner : owner as String,
      tiles: tiles == null ? _value.tiles : tiles as List<DashboardTile>,
      isDefault: isDefault == null ? _value.isDefault : isDefault as bool,
    );
  }
}

final class DashboardPatch implements ZorphyPatch<Dashboard> {
  DashboardPatch({
    PatchValue<String> id = const PatchValue.unchanged(),
    PatchValue<String> title = const PatchValue.unchanged(),
    PatchValue<String> owner = const PatchValue.unchanged(),
    PatchValue<List<DashboardTile>> tiles = const PatchValue.unchanged(),
    PatchValue<bool> isDefault = const PatchValue.unchanged(),
  }) : id = id,
       title = title,
       owner = owner,
       tiles = tiles,
       isDefault = isDefault;

  final PatchValue<String> id;

  final PatchValue<String> title;

  final PatchValue<String> owner;

  final PatchValue<List<DashboardTile>> tiles;

  final PatchValue<bool> isDefault;

  DashboardPatch withId(String value) {
    return DashboardPatch(
      id: PatchValue.set(value),
      title: this.title,
      owner: this.owner,
      tiles: this.tiles,
      isDefault: this.isDefault,
    );
  }

  DashboardPatch withTitle(String value) {
    return DashboardPatch(
      id: this.id,
      title: PatchValue.set(value),
      owner: this.owner,
      tiles: this.tiles,
      isDefault: this.isDefault,
    );
  }

  DashboardPatch withOwner(String value) {
    return DashboardPatch(
      id: this.id,
      title: this.title,
      owner: PatchValue.set(value),
      tiles: this.tiles,
      isDefault: this.isDefault,
    );
  }

  DashboardPatch withTiles(List<DashboardTile> value) {
    return DashboardPatch(
      id: this.id,
      title: this.title,
      owner: this.owner,
      tiles: PatchValue.set(value),
      isDefault: this.isDefault,
    );
  }

  DashboardPatch withIsDefault(bool value) {
    return DashboardPatch(
      id: this.id,
      title: this.title,
      owner: this.owner,
      tiles: this.tiles,
      isDefault: PatchValue.set(value),
    );
  }

  @override
  bool get isEmpty {
    return id.isUnchanged &&
        title.isUnchanged &&
        owner.isUnchanged &&
        tiles.isUnchanged &&
        isDefault.isUnchanged;
  }

  @override
  bool get isNotEmpty {
    return !isEmpty;
  }

  @override
  Set<String> get changedPaths {
    final paths = <String>{};
    for (final pointer in this.id.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Dashboard.idPointer
            : '${Dashboard.idPointer}$pointer',
      );
    }
    for (final pointer in this.title.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Dashboard.titlePointer
            : '${Dashboard.titlePointer}$pointer',
      );
    }
    for (final pointer in this.owner.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Dashboard.ownerPointer
            : '${Dashboard.ownerPointer}$pointer',
      );
    }
    for (final pointer in this.tiles.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Dashboard.tilesPointer
            : '${Dashboard.tilesPointer}$pointer',
      );
    }
    for (final pointer in this.isDefault.changedPaths) {
      paths.add(
        pointer.isEmpty
            ? Dashboard.isDefaultPointer
            : '${Dashboard.isDefaultPointer}$pointer',
      );
    }
    return paths;
  }

  @override
  Dashboard apply(covariant Dashboard target) {
    if (isEmpty) return target;
    return target.copyWith(
      id: this.id.isUnchanged ? target.id : this.id.valueOrNull,
      title: this.title.isUnchanged ? target.title : this.title.valueOrNull,
      owner: this.owner.isUnchanged ? target.owner : this.owner.valueOrNull,
      tiles: this.tiles.isUnchanged ? target.tiles : this.tiles.valueOrNull,
      isDefault: this.isDefault.isUnchanged
          ? target.isDefault
          : this.isDefault.valueOrNull,
    );
  }

  @override
  DashboardPatch compose(ZorphyPatch<Dashboard> next) {
    if (next.isEmpty) return this;
    if (next is! DashboardPatch) {
      throw ArgumentError.value(
        next,
        'next',
        'DashboardPatch cannot compose ${next.runtimeType}',
      );
    }
    if (isEmpty) return next;
    return DashboardPatch(
      id: next.id.isUnchanged ? this.id : next.id,
      title: next.title.isUnchanged ? this.title : next.title,
      owner: next.owner.isUnchanged ? this.owner : next.owner,
      tiles: next.tiles.isUnchanged ? this.tiles : next.tiles,
      isDefault: next.isDefault.isUnchanged ? this.isDefault : next.isDefault,
    );
  }

  @override
  DashboardPatch invert(Dashboard before) {
    return DashboardPatch(
      id: this.id.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.id),
      title: this.title.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.title),
      owner: this.owner.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.owner),
      tiles: this.tiles.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.tiles),
      isDefault: this.isDefault.isUnchanged
          ? const PatchValue.unchanged()
          : PatchValue.set(before.isDefault),
    );
  }

  @override
  Map<String, Object?> toWire() {
    final wire = <String, Object?>{};
    if (this.id.isSet) wire['id'] = this.id.valueOrNull;
    if (this.title.isSet) wire['title'] = this.title.valueOrNull;
    if (this.owner.isSet) wire['owner'] = this.owner.valueOrNull;
    if (this.tiles.isSet)
      wire['tiles'] = this.tiles.valueOrNull
          ?.map((element) => element.toWire())
          .toList();
    if (this.isDefault.isSet) wire['isDefault'] = this.isDefault.valueOrNull;
    return wire;
  }

  Map<String, Object?> toEnvelope({Object? principalKey}) {
    return <String, Object?>{
      'entityType': 'Dashboard',
      'patchKind': 'Dashboard',
      'principalKey': principalKey,
      'ops': toWire(),
    };
  }

  static DashboardPatch diff(Dashboard previous, Dashboard next) {
    if (identical(previous, next)) return DashboardPatch();
    final patch_id = previous.id != next.id
        ? PatchValue<String>.set(next.id)
        : const PatchValue<String>.unchanged();
    final patch_title = previous.title != next.title
        ? PatchValue<String>.set(next.title)
        : const PatchValue<String>.unchanged();
    final patch_owner = previous.owner != next.owner
        ? PatchValue<String>.set(next.owner)
        : const PatchValue<String>.unchanged();
    final patch_tiles = !zorphyCollectionEquals(previous.tiles, next.tiles)
        ? PatchValue<List<DashboardTile>>.set(next.tiles)
        : const PatchValue<List<DashboardTile>>.unchanged();
    final patch_isDefault = previous.isDefault != next.isDefault
        ? PatchValue<bool>.set(next.isDefault)
        : const PatchValue<bool>.unchanged();
    return DashboardPatch(
      id: patch_id,
      title: patch_title,
      owner: patch_owner,
      tiles: patch_tiles,
      isDefault: patch_isDefault,
    );
  }

  static ZorphyBoundaryResult<DashboardPatch> fromWire(
    Map<String, Object?> raw,
  ) {
    final violations = <FieldViolation>[];
    final ops = ZorphyPatchWire.opsOf(raw, '', violations);
    final prefix = ZorphyPatchWire.opsPathOf(raw);
    PatchValue<String>? idValue;
    if (ops != null && ops.containsKey('id')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['id'],
        '$prefix/id',
        violations,
      );
      idValue = (() {
        final idDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/id',
          violations,
        );
        return idDecoded == null ? null : PatchValue<String>.set(idDecoded);
      })();
    }
    PatchValue<String>? titleValue;
    if (ops != null && ops.containsKey('title')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['title'],
        '$prefix/title',
        violations,
      );
      titleValue = (() {
        final titleDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/title',
          violations,
        );
        return titleDecoded == null
            ? null
            : PatchValue<String>.set(titleDecoded);
      })();
    }
    PatchValue<String>? ownerValue;
    if (ops != null && ops.containsKey('owner')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['owner'],
        '$prefix/owner',
        violations,
      );
      ownerValue = (() {
        final ownerDecoded = ZorphyPatchWire.as<String>(
          rawValue,
          '$prefix/owner',
          violations,
        );
        return ownerDecoded == null
            ? null
            : PatchValue<String>.set(ownerDecoded);
      })();
    }
    PatchValue<List<DashboardTile>>? tilesValue;
    if (ops != null && ops.containsKey('tiles')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['tiles'],
        '$prefix/tiles',
        violations,
      );
      tilesValue = (() {
        final tilesDecoded = ZorphyPatchWire.listValue<DashboardTile>(
          rawValue,
          '$prefix/tiles',
          violations,
          (element, elementPath, violations) => (() {
            final map = ZorphyPatchWire.asObject(
              element,
              elementPath,
              violations,
            );
            return map == null
                ? null
                : DashboardTile.fromWire(map)
                      .fold<DashboardTile?>((decoded) => decoded, (error) {
                        violations.addAll(
                          ZorphyPatchWire.prefix(error.violations, elementPath),
                        );
                        return null;
                      });
          })(),
        );
        return tilesDecoded == null
            ? null
            : PatchValue<List<DashboardTile>>.set(tilesDecoded);
      })();
    }
    PatchValue<bool>? isDefaultValue;
    if (ops != null && ops.containsKey('isDefault')) {
      final Object? rawValue = ZorphyPatchWire.fieldValue(
        ops['isDefault'],
        '$prefix/isDefault',
        violations,
      );
      isDefaultValue = (() {
        final isDefaultDecoded = ZorphyPatchWire.as<bool>(
          rawValue,
          '$prefix/isDefault',
          violations,
        );
        return isDefaultDecoded == null
            ? null
            : PatchValue<bool>.set(isDefaultDecoded);
      })();
    }
    if (violations.isNotEmpty) {
      return BoundaryErr<DashboardPatch>(
        targetType: 'DashboardPatch',
        violations: violations,
      );
    }
    return BoundaryOk<DashboardPatch>(
      DashboardPatch(
        id: idValue ?? const PatchValue<String>.unchanged(),
        title: titleValue ?? const PatchValue<String>.unchanged(),
        owner: ownerValue ?? const PatchValue<String>.unchanged(),
        tiles: tilesValue ?? const PatchValue<List<DashboardTile>>.unchanged(),
        isDefault: isDefaultValue ?? const PatchValue<bool>.unchanged(),
      ),
    );
  }
}

class DashboardMockData {
  DashboardMockData._();

  static Dashboard single({int seed = 0, int depth = 0}) {
    if (depth > 8) {
      throw UnsupportedError(
        'DashboardMockData cannot seed a cyclic contract graph: the nested chain is deeper than 8 levels',
      );
    }
    return Dashboard.fromTrusted(
      id: 'id-${seed}',
      title: 'title-${seed}',
      owner: 'owner-${seed}',
      tiles: [?DashboardTileMockData.maybeSingle(seed: seed, depth: depth + 1)],
      isDefault: (seed + 399) % 2 == 0,
    );
  }

  static Dashboard? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<Dashboard> list({int count = 10}) {
    return List<Dashboard>.generate(count, (index) => single(seed: index));
  }

  static DashboardPatch samplePatch() {
    var patch = DashboardPatch();
    patch = patch.withId('id-${0}');
    patch = patch.withTitle('title-${0}');
    patch = patch.withOwner('owner-${0}');
    patch = patch.withTiles([
      ?DashboardTileMockData.maybeSingle(seed: 0, depth: 1),
    ]);
    patch = patch.withIsDefault((0 + 399) % 2 == 0);
    return patch;
  }
}

class DashboardWireFixtures {
  DashboardWireFixtures._();

  static Map<String, Object?> validMap({int seed = 0}) {
    return DashboardMockData.single(seed: seed).toWire();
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
    maps.add(Map<String, Object?>.of(base)..remove('tiles'));
    maps.add(Map<String, Object?>.of(base)..['tiles'] = 'not-a-list');
    maps.add(Map<String, Object?>.of(base)..remove('isDefault'));
    maps.add(Map<String, Object?>.of(base)..['isDefault'] = 'not-a-bool');
    return maps;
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

List<Object?>? _boundaryList(
  Object? value,
  String path,
  List<FieldViolation> violations,
) {
  if (value is List<Object?>) {
    return value;
  }
  if (value is List) {
    return List<Object?>.of(value);
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: 'List<Object?>',
      actual: _boundaryDescribe(value),
    ),
  );
  return null;
}

/// Typed lenses over [Dashboard] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `Dashboard.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class DashboardLenses {
  const DashboardLenses();

  ZorphyLens<Dashboard, String> get id => const ZorphyLens<Dashboard, String>(
    path: Dashboard.idPointer,
    get: _getId,
    set: _setId,
  );

  static String _getId(Dashboard root) => root.id;

  static Dashboard _setId(Dashboard root, String value) =>
      root.copyWith(id: value);

  ZorphyLens<Dashboard, String> get title =>
      const ZorphyLens<Dashboard, String>(
        path: Dashboard.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static String _getTitle(Dashboard root) => root.title;

  static Dashboard _setTitle(Dashboard root, String value) =>
      root.copyWith(title: value);

  ZorphyLens<Dashboard, String> get owner =>
      const ZorphyLens<Dashboard, String>(
        path: Dashboard.ownerPointer,
        get: _getOwner,
        set: _setOwner,
      );

  static String _getOwner(Dashboard root) => root.owner;

  static Dashboard _setOwner(Dashboard root, String value) =>
      root.copyWith(owner: value);

  ZorphyLens<Dashboard, List<DashboardTile>> get tiles =>
      const ZorphyLens<Dashboard, List<DashboardTile>>(
        path: Dashboard.tilesPointer,
        get: _getTiles,
        set: _setTiles,
      );

  static List<DashboardTile> _getTiles(Dashboard root) => root.tiles;

  static Dashboard _setTiles(Dashboard root, List<DashboardTile> value) =>
      root.copyWith(tiles: value);

  ZorphyLens<Dashboard, bool> get isDefault =>
      const ZorphyLens<Dashboard, bool>(
        path: Dashboard.isDefaultPointer,
        get: _getIsDefault,
        set: _setIsDefault,
      );

  static bool _getIsDefault(Dashboard root) => root.isDefault;

  static Dashboard _setIsDefault(Dashboard root, bool value) =>
      root.copyWith(isDefault: value);
}

/// Typed field descriptors over [Dashboard] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `DashboardFields.all`.
abstract final class DashboardFields {
  static const ZorphyField<Dashboard, String> id =
      ZorphyField<Dashboard, String>(
        name: 'id',
        jsonKey: 'id',
        pointer: Dashboard.idPointer,
        get: _getId,
        set: _setId,
      );

  static const ZorphyField<Dashboard, String> title =
      ZorphyField<Dashboard, String>(
        name: 'title',
        jsonKey: 'title',
        pointer: Dashboard.titlePointer,
        get: _getTitle,
        set: _setTitle,
      );

  static const ZorphyField<Dashboard, String> owner =
      ZorphyField<Dashboard, String>(
        name: 'owner',
        jsonKey: 'owner',
        pointer: Dashboard.ownerPointer,
        get: _getOwner,
        set: _setOwner,
      );

  static const ZorphyField<Dashboard, List<DashboardTile>> tiles =
      ZorphyField<Dashboard, List<DashboardTile>>(
        name: 'tiles',
        jsonKey: 'tiles',
        pointer: Dashboard.tilesPointer,
        get: _getTiles,
        set: _setTiles,
      );

  static const ZorphyField<Dashboard, bool> isDefault =
      ZorphyField<Dashboard, bool>(
        name: 'isDefault',
        jsonKey: 'isDefault',
        pointer: Dashboard.isDefaultPointer,
        get: _getIsDefault,
        set: _setIsDefault,
      );

  static final List<ZorphyField<Dashboard, Object?>> all = List.unmodifiable([
    id.asObject,
    title.asObject,
    owner.asObject,
    tiles.asObject,
    isDefault.asObject,
  ]);

  static String _getId(Dashboard root) => root.id;

  static Dashboard _setId(Dashboard root, String value) =>
      root.copyWith(id: value);

  static String _getTitle(Dashboard root) => root.title;

  static Dashboard _setTitle(Dashboard root, String value) =>
      root.copyWith(title: value);

  static String _getOwner(Dashboard root) => root.owner;

  static Dashboard _setOwner(Dashboard root, String value) =>
      root.copyWith(owner: value);

  static List<DashboardTile> _getTiles(Dashboard root) => root.tiles;

  static Dashboard _setTiles(Dashboard root, List<DashboardTile> value) =>
      root.copyWith(tiles: value);

  static bool _getIsDefault(Dashboard root) => root.isDefault;

  static Dashboard _setIsDefault(Dashboard root, bool value) =>
      root.copyWith(isDefault: value);
}

/// The reflection-free descriptor for [Dashboard] (issue #251).
final class _DashboardDescriptor
    implements
        ZorphySingleKeyDescriptor<Dashboard>,
        ZorphyPatchWireDecodable<Dashboard>,
        ZorphyKeyMapDigestible<Dashboard>,
        ZorphySingleKeyDigestible<Dashboard> {
  const _DashboardDescriptor._();

  String get typeName {
    return 'Dashboard';
  }

  int get schemaVersion {
    return 1;
  }

  Map<String, Object?> Function(Map<String, Object?> raw, int fromVersion)?
  get migrateWire {
    return null;
  }

  List<Field<Dashboard, Object?>> get principalKeyFields {
    return [
      Field<Dashboard, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
    ];
  }

  Field<Dashboard, Object?> get principalKeyField {
    return principalKeyFields.single;
  }

  Map<String, Object?> encodeKey(Dashboard entity) {
    return <String, Object?>{'id': entity.id};
  }

  ZorphyBoundaryResult<void> validateKey(Dashboard entity) {
    final violations = <FieldViolation>[];
    if (violations.isEmpty) return const BoundaryOk<void>(null);
    return BoundaryErr<void>(
      targetType: 'Dashboard',
      violations: List<FieldViolation>.unmodifiable(violations),
    );
  }

  String keyDigest(Dashboard entity) {
    return _keySegment('id', entity.id);
  }

  static String _keySegment(String field, Object? value) {
    final text = value == null ? '' : value.toString();
    final tag = value == null ? '~' : '=';
    return '${field.length}:$field^@$tag${text.length}:$text|';
  }

  String keyDigestOf(Object key) {
    if (key is! String) {
      throw ArgumentError.value(key, 'id', 'expected String');
    }
    return _keySegment('id', key);
  }

  Object? keyComponent(Dashboard entity, String field) {
    switch (field) {
      case 'id':
        return entity.id;
    }
    return null;
  }

  ZorphyBoundaryResult<String> decodeKey(Map<String, Object?> key) {
    final violations = <FieldViolation>[];
    final c0 = key['id'];
    if (c0 is! String) {
      violations.add(
        FieldViolation(
          path: Dashboard.idPointer,
          expected: 'String',
          actual: c0 == null ? 'null' : c0.runtimeType.toString(),
          code: c0 == null ? 'missing_principal_key' : 'invalid_principal_key',
        ),
      );
    }
    if (violations.isNotEmpty) {
      return BoundaryErr(
        targetType: 'Dashboard',
        violations: List<FieldViolation>.unmodifiable(violations),
      );
    }
    return BoundaryOk(c0 as String);
  }

  List<Field<Dashboard, Object?>> get fields {
    return [
      Field<Dashboard, Object?>(
        'id',
        (entity) => entity.id,
        (entity, value) => entity.copyWith(id: value as String),
      ),
      Field<Dashboard, Object?>(
        'title',
        (entity) => entity.title,
        (entity, value) => entity.copyWith(title: value as String),
      ),
      Field<Dashboard, Object?>(
        'owner',
        (entity) => entity.owner,
        (entity, value) => entity.copyWith(owner: value as String),
      ),
      Field<Dashboard, Object?>(
        'tiles',
        (entity) => entity.tiles,
        (entity, value) => entity.copyWith(tiles: value as List<DashboardTile>),
      ),
      Field<Dashboard, Object?>(
        'isDefault',
        (entity) => entity.isDefault,
        (entity, value) => entity.copyWith(isDefault: value as bool),
      ),
    ];
  }

  List<ZorphyIndex<Dashboard>> get indexes {
    return const <ZorphyIndex<Dashboard>>[];
  }

  ZorphyPatch<Dashboard> diff(Dashboard previous, Dashboard next) {
    return DashboardPatch.diff(previous, next);
  }

  Dashboard applyPatch(Dashboard entity, ZorphyPatch<Dashboard> patch) {
    return patch.apply(entity);
  }

  Map<String, Object?> toWire(Dashboard entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<Dashboard> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return Dashboard.fromWire(raw, mode: mode);
  }

  ZorphyBoundaryResult<ZorphyPatch<Dashboard>> patchFromWire(
    Map<String, Object?> raw,
  ) {
    return DashboardPatch.fromWire(raw)
        .fold<ZorphyBoundaryResult<ZorphyPatch<Dashboard>>>(
          (value) => BoundaryOk<ZorphyPatch<Dashboard>>(value),
          (error) => BoundaryErr<ZorphyPatch<Dashboard>>(
            targetType: error.targetType,
            violations: error.violations,
          ),
        );
  }

  ZorphyBoundaryResult<String> keyDigestFromMap(Map<String, Object?> key) {
    final decoded = decodeKey(key);
    return decoded.fold<ZorphyBoundaryResult<String>>(
      (value) => BoundaryOk<String>(_keySegment('id', value)),
      (error) => BoundaryErr<String>(
        targetType: error.targetType,
        violations: error.violations,
      ),
    );
  }

  Object principalKeyOf(Dashboard entity) {
    return entity.id;
  }

  Field<Dashboard, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  Set<String> conflictingPaths(
    ZorphyPatch<Dashboard> a,
    ZorphyPatch<Dashboard> b,
  ) {
    final mine = a.toWire().keys.toSet();
    final theirs = b.toWire().keys.toSet();
    return <String>{for (final key in mine.intersection(theirs)) '/$key'};
  }

  ZorphyPatch<Dashboard> composePatches(
    ZorphyPatch<Dashboard> base,
    ZorphyPatch<Dashboard> next,
  ) {
    return base.compose(next);
  }
}
