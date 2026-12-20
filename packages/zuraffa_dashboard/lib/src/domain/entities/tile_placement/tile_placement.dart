import 'package:zorphy_annotation/zorphy_annotation.dart';

part 'tile_placement.zorphy.dart';

/// TilePlacement value object (FR-001): grid position + span of one tile.
/// Rows and columns are zero-based; spans are at least one.
///
/// Boundary validity is enforced by the tile use cases (they reject a
/// negative position or a sub-one span before mutating a board), so this
/// layer never needs a trusted-construction path of its own.
@ZorphyValue()
abstract class $TilePlacement {
  int get row;
  int get column;
  int get rowSpan;
  int get colSpan;
}
