// dart format width=80
part of 'tile_placement.dart';

// ignore_for_file: type=lint
final class TilePlacement
    implements ZorphyValueBase, ZorphyBoundedWireEncodable {
  const TilePlacement.fromTrusted({
    required this.row,
    required this.column,
    required this.rowSpan,
    required this.colSpan,
  });

  final int row;

  final int column;

  final int rowSpan;

  final int colSpan;

  static const TilePlacementLenses lenses = TilePlacementLenses();

  static const ZorphyValueDescriptor<TilePlacement> descriptor =
      _TilePlacementDescriptor._();

  static const String rowPointer = '/row';

  static const String columnPointer = '/column';

  static const String rowSpanPointer = '/rowSpan';

  static const String colSpanPointer = '/colSpan';

  TilePlacementCopyWith get copyWith => _TilePlacementCopyWith(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TilePlacement &&
        this.row == other.row &&
        this.column == other.column &&
        this.rowSpan == other.rowSpan &&
        this.colSpan == other.colSpan;
  }

  @override
  int get hashCode => Object.hashAll([row, column, rowSpan, colSpan]);

  @override
  String toString() =>
      'TilePlacement(row: ${row}, column: ${column}, rowSpan: ${rowSpan}, colSpan: ${colSpan})';

  static ZorphyBoundaryResult<TilePlacement> fromWire(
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
      return BoundaryErr<TilePlacement>(
        targetType: 'TilePlacement',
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
        if (!<String>{'row', 'column', 'rowSpan', 'colSpan'}.contains(key)) {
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
    final Object? raw_row = rawMap['row'];
    final int? _row = _boundaryAs<int>(raw_row, rowPointer, violations);
    final Object? raw_column = rawMap['column'];
    final int? _column = _boundaryAs<int>(
      raw_column,
      columnPointer,
      violations,
    );
    final Object? raw_rowSpan = rawMap['rowSpan'];
    final int? _rowSpan = _boundaryAs<int>(
      raw_rowSpan,
      rowSpanPointer,
      violations,
    );
    final Object? raw_colSpan = rawMap['colSpan'];
    final int? _colSpan = _boundaryAs<int>(
      raw_colSpan,
      colSpanPointer,
      violations,
    );
    if (violations.isNotEmpty) {
      return BoundaryErr<TilePlacement>(
        targetType: 'TilePlacement',
        violations: violations,
      );
    }
    return BoundaryOk<TilePlacement>(
      TilePlacement.fromTrusted(
        row: _row!,
        column: _column!,
        rowSpan: _rowSpan!,
        colSpan: _colSpan!,
      ),
    );
  }

  Map<String, Object?> toWire({int depth = 0, int maxDepth = 64}) {
    if (depth > maxDepth) {
      throw StateError(
        'max_depth_exceeded: depth $depth > maxDepth $maxDepth while encoding TilePlacement',
      );
    }
    final map = <String, Object?>{};
    map['row'] = this.row;
    map['column'] = this.column;
    map['rowSpan'] = this.rowSpan;
    map['colSpan'] = this.colSpan;
    return map;
  }

  static ZorphyBoundaryResult<TilePlacement> fromJson(
    Map<String, dynamic> json,
  ) {
    return TilePlacement.fromWire(json);
  }

  Map<String, dynamic> toJson() {
    return toWire();
  }

  /// Resolves a JSON Pointer into a [ZorphyLens] over [TilePlacement].
  ///
  /// One switch step per segment, so a pointer costs O(depth)
  /// — no regex, no mirrors, no reflective lookup.
  ///
  /// A pointer this node does not carry answers `null`.
  static ZorphyLens<TilePlacement, Object?>? resolvePath(String pointer) {
    return switch (pointer) {
      rowPointer => ZorphyLens<TilePlacement, Object?>(
        path: rowPointer,
        get: (root) => root.row,
        set: (root, value) => root.copyWith(row: value as int),
      ),
      columnPointer => ZorphyLens<TilePlacement, Object?>(
        path: columnPointer,
        get: (root) => root.column,
        set: (root, value) => root.copyWith(column: value as int),
      ),
      rowSpanPointer => ZorphyLens<TilePlacement, Object?>(
        path: rowSpanPointer,
        get: (root) => root.rowSpan,
        set: (root, value) => root.copyWith(rowSpan: value as int),
      ),
      colSpanPointer => ZorphyLens<TilePlacement, Object?>(
        path: colSpanPointer,
        get: (root) => root.colSpan,
        set: (root, value) => root.copyWith(colSpan: value as int),
      ),
      _ => null,
    };
  }
}

abstract interface class TilePlacementCopyWith {
  TilePlacement call({int? row, int? column, int? rowSpan, int? colSpan});
}

final class _TilePlacementCopyWith implements TilePlacementCopyWith {
  const _TilePlacementCopyWith(this._value);

  final TilePlacement _value;

  @override
  TilePlacement call({
    Object? row,
    Object? column,
    Object? rowSpan,
    Object? colSpan,
  }) {
    _value;
    return TilePlacement.fromTrusted(
      row: row == null ? _value.row : row as int,
      column: column == null ? _value.column : column as int,
      rowSpan: rowSpan == null ? _value.rowSpan : rowSpan as int,
      colSpan: colSpan == null ? _value.colSpan : colSpan as int,
    );
  }
}

class TilePlacementMockData {
  TilePlacementMockData._();

  static TilePlacement single({int seed = 0, int depth = 0}) {
    return TilePlacement.fromTrusted(
      row: seed % 97 + 114,
      column: seed % 97 + 134,
      rowSpan: seed % 97 + 796,
      colSpan: seed % 97 + 850,
    );
  }

  static TilePlacement? maybeSingle({int seed = 0, int depth = 0}) {
    try {
      return single(seed: seed, depth: depth);
    } on UnsupportedError {
      return null;
    }
  }

  static List<TilePlacement> list({int count = 10}) {
    return List<TilePlacement>.generate(count, (index) => single(seed: index));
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

/// Typed lenses over [TilePlacement] — one per writable field.
///
/// Compose with `then` to reach a nested value:
/// `TilePlacement.lenses.<field>.then(<Nested>.lenses.<leaf>)`.
final class TilePlacementLenses {
  const TilePlacementLenses();

  ZorphyLens<TilePlacement, int> get row =>
      const ZorphyLens<TilePlacement, int>(
        path: TilePlacement.rowPointer,
        get: _getRow,
        set: _setRow,
      );

  static int _getRow(TilePlacement root) => root.row;

  static TilePlacement _setRow(TilePlacement root, int value) =>
      root.copyWith(row: value);

  ZorphyLens<TilePlacement, int> get column =>
      const ZorphyLens<TilePlacement, int>(
        path: TilePlacement.columnPointer,
        get: _getColumn,
        set: _setColumn,
      );

  static int _getColumn(TilePlacement root) => root.column;

  static TilePlacement _setColumn(TilePlacement root, int value) =>
      root.copyWith(column: value);

  ZorphyLens<TilePlacement, int> get rowSpan =>
      const ZorphyLens<TilePlacement, int>(
        path: TilePlacement.rowSpanPointer,
        get: _getRowSpan,
        set: _setRowSpan,
      );

  static int _getRowSpan(TilePlacement root) => root.rowSpan;

  static TilePlacement _setRowSpan(TilePlacement root, int value) =>
      root.copyWith(rowSpan: value);

  ZorphyLens<TilePlacement, int> get colSpan =>
      const ZorphyLens<TilePlacement, int>(
        path: TilePlacement.colSpanPointer,
        get: _getColSpan,
        set: _setColSpan,
      );

  static int _getColSpan(TilePlacement root) => root.colSpan;

  static TilePlacement _setColSpan(TilePlacement root, int value) =>
      root.copyWith(colSpan: value);
}

/// Typed field descriptors over [TilePlacement] — one
/// `ZorphyField` per payload field, inherited fields
/// included (issue #247).
///
/// Query with the predicate methods, sort with `asc` /
/// `desc`, resolve wire pointers through
/// `TilePlacementFields.all`.
abstract final class TilePlacementFields {
  static const ZorphyField<TilePlacement, int> row =
      ZorphyField<TilePlacement, int>(
        name: 'row',
        jsonKey: 'row',
        pointer: TilePlacement.rowPointer,
        get: _getRow,
        set: _setRow,
      );

  static const ZorphyField<TilePlacement, int> column =
      ZorphyField<TilePlacement, int>(
        name: 'column',
        jsonKey: 'column',
        pointer: TilePlacement.columnPointer,
        get: _getColumn,
        set: _setColumn,
      );

  static const ZorphyField<TilePlacement, int> rowSpan =
      ZorphyField<TilePlacement, int>(
        name: 'rowSpan',
        jsonKey: 'rowSpan',
        pointer: TilePlacement.rowSpanPointer,
        get: _getRowSpan,
        set: _setRowSpan,
      );

  static const ZorphyField<TilePlacement, int> colSpan =
      ZorphyField<TilePlacement, int>(
        name: 'colSpan',
        jsonKey: 'colSpan',
        pointer: TilePlacement.colSpanPointer,
        get: _getColSpan,
        set: _setColSpan,
      );

  static final List<ZorphyField<TilePlacement, Object?>> all =
      List.unmodifiable([
        row.asObject,
        column.asObject,
        rowSpan.asObject,
        colSpan.asObject,
      ]);

  static int _getRow(TilePlacement root) => root.row;

  static TilePlacement _setRow(TilePlacement root, int value) =>
      root.copyWith(row: value);

  static int _getColumn(TilePlacement root) => root.column;

  static TilePlacement _setColumn(TilePlacement root, int value) =>
      root.copyWith(column: value);

  static int _getRowSpan(TilePlacement root) => root.rowSpan;

  static TilePlacement _setRowSpan(TilePlacement root, int value) =>
      root.copyWith(rowSpan: value);

  static int _getColSpan(TilePlacement root) => root.colSpan;

  static TilePlacement _setColSpan(TilePlacement root, int value) =>
      root.copyWith(colSpan: value);
}

/// The reflection-free value descriptor for [TilePlacement] (arrrrny/zorphy#1167).
final class _TilePlacementDescriptor
    implements ZorphyValueDescriptor<TilePlacement> {
  const _TilePlacementDescriptor._();

  String get typeName {
    return 'TilePlacement';
  }

  List<Field<TilePlacement, Object?>> get fields {
    return [
      Field<TilePlacement, Object?>(
        'row',
        (entity) => entity.row,
        (entity, value) => entity.copyWith(row: value as int),
      ),
      Field<TilePlacement, Object?>(
        'column',
        (entity) => entity.column,
        (entity, value) => entity.copyWith(column: value as int),
      ),
      Field<TilePlacement, Object?>(
        'rowSpan',
        (entity) => entity.rowSpan,
        (entity, value) => entity.copyWith(rowSpan: value as int),
      ),
      Field<TilePlacement, Object?>(
        'colSpan',
        (entity) => entity.colSpan,
        (entity, value) => entity.copyWith(colSpan: value as int),
      ),
    ];
  }

  Map<String, Object?> toWire(TilePlacement entity) {
    return entity.toWire();
  }

  ZorphyBoundaryResult<TilePlacement> fromWire(
    Map<String, Object?> raw, {
    ZorphyWireMode mode = ZorphyWireMode.tolerant,
  }) {
    return TilePlacement.fromWire(raw, mode: mode);
  }

  Field<TilePlacement, Object?>? fieldByPath(String jsonPointer) {
    final name = jsonPointer.startsWith('/')
        ? jsonPointer.substring(1)
        : jsonPointer;
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }
}
