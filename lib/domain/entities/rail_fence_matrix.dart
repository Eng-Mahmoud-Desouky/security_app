import 'package:equatable/equatable.dart';

/// Represents a single occupied node inside the Rail Fence zig-zag matrix.
class RailFenceCell extends Equatable {
  final int rail;
  final int column;
  final String grapheme;
  final int cipherOrder;

  const RailFenceCell({
    required this.rail,
    required this.column,
    required this.grapheme,
    required this.cipherOrder,
  });

  @override
  List<Object?> get props => [rail, column, grapheme, cipherOrder];
}

/// Encapsulates the full zig-zag rail matrix structure for visual inspection.
class RailFenceMatrix extends Equatable {
  final int railCount;
  final int columnCount;
  final bool isEncrypt;
  final List<RailFenceCell> cells;
  final List<int> anchoredWhitespaceIndices;

  const RailFenceMatrix({
    required this.railCount,
    required this.columnCount,
    required this.isEncrypt,
    required this.cells,
    this.anchoredWhitespaceIndices = const [],
  });

  @override
  List<Object?> get props => [
        railCount,
        columnCount,
        isEncrypt,
        cells,
        anchoredWhitespaceIndices,
      ];
}
