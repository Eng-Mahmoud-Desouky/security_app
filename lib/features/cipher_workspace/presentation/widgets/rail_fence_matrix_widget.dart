import 'package:flutter/material.dart';
import '../../../../domain/entities/rail_fence_matrix.dart';

/// Displays an explicit LTR, horizontally scrollable Visual Zig-Zag Rail Matrix
/// for verifying Rail Fence transposition against a manual paper solution.
class RailFenceMatrixWidget extends StatelessWidget {
  static const double _labelColumnWidth = 52;
  static const double _cellWidth = 46;
  static const double _headerHeight = 28;
  static const double _rowHeight = 48;

  final RailFenceMatrix matrix;

  const RailFenceMatrixWidget({
    super.key,
    required this.matrix,
  });

  /// Formats whitespace graphemes with visible symbols so matrix cells remain
  /// unambiguous and preserve consistent single-line height.
  static String formatVisibleGrapheme(String grapheme) {
    if (grapheme == ' ') return '␣';
    if (grapheme == '\n' || grapheme == '\r' || grapheme == '\r\n') return '↵';
    if (grapheme == '\t') return '⇥';
    return grapheme;
  }

  ({Color bg, Color fg, Color border}) _railColors(
    ThemeData theme,
    int railIndex,
  ) {
    final ColorScheme scheme = theme.colorScheme;
    switch (railIndex % 3) {
      case 0:
        return (
          bg: scheme.primaryContainer.withValues(alpha: 0.78),
          fg: scheme.onPrimaryContainer,
          border: scheme.primary.withValues(alpha: 0.45),
        );
      case 1:
        return (
          bg: scheme.secondaryContainer.withValues(alpha: 0.82),
          fg: scheme.onSecondaryContainer,
          border: scheme.secondary.withValues(alpha: 0.45),
        );
      default:
        return (
          bg: scheme.tertiaryContainer.withValues(alpha: 0.82),
          fg: scheme.onTertiaryContainer,
          border: scheme.tertiary.withValues(alpha: 0.45),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double gridHeight = _headerHeight + (matrix.railCount * _rowHeight);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.show_chart_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      matrix.isEncrypt
                          ? 'Visual Zig-Zag Matrix (Encryption)'
                          : 'Visual Zig-Zag Matrix (Reconstructed)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${matrix.railCount} rails × ${matrix.columnCount} cols',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Row-by-row cipher read order shown as #n  •  ␣ = space  •  ↵ = newline  •  ⇥ = tab',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                height: gridHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPinnedRailLabels(theme),
                    Expanded(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: matrix.columnCount,
                        itemBuilder: (BuildContext context, int col) {
                          return _buildColumn(theme, col);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (matrix.anchoredWhitespaceIndices.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildAnchoredFooter(theme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPinnedRailLabels(ThemeData theme) {
    return Container(
      width: _labelColumnWidth,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        children: [
          Container(
            height: _headerHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Text(
              'Rail',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (int r = 0; r < matrix.railCount; r++)
            Container(
              height: _rowHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: r < matrix.railCount - 1
                    ? Border(
                        bottom: BorderSide(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      )
                    : null,
              ),
              child: Builder(
                builder: (BuildContext context) {
                  final colors = _railColors(theme, r);
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.bg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      'R$r',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.fg,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildColumn(ThemeData theme, int col) {
    final RailFenceCell cell = matrix.cells[col];

    return Container(
      width: _cellWidth,
      decoration: BoxDecoration(
        border: col < matrix.columnCount - 1
            ? Border(
                right: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 0.35,
                  ),
                ),
              )
            : null,
      ),
      child: Column(
        children: [
          Container(
            height: _headerHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.45,
              ),
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Text(
              '$col',
              style: theme.textTheme.labelSmall?.copyWith(
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (int r = 0; r < matrix.railCount; r++)
            Container(
              height: _rowHeight,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 3),
              decoration: BoxDecoration(
                border: r < matrix.railCount - 1
                    ? Border(
                        bottom: BorderSide(
                          color: theme.colorScheme.outlineVariant.withValues(
                            alpha: 0.35,
                          ),
                        ),
                      )
                    : null,
              ),
              child: cell.rail == r
                  ? _buildOccupiedCell(theme, cell)
                  : Text(
                      '·',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.outlineVariant,
                        fontFamily: 'monospace',
                      ),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _buildOccupiedCell(ThemeData theme, RailFenceCell cell) {
    final colors = _railColors(theme, cell.rail);
    final String visible = formatVisibleGrapheme(cell.grapheme);

    return Tooltip(
      message:
          'Col ${cell.column} • Rail ${cell.rail} • Cipher #${cell.cipherOrder}',
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              visible,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.fg,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
                height: 1.1,
              ),
            ),
            Text(
              '#${cell.cipherOrder}',
              maxLines: 1,
              softWrap: false,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 9,
                color: colors.fg.withValues(alpha: 0.78),
                fontFamily: 'monospace',
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnchoredFooter(ThemeData theme) {
    const int maxShown = 12;
    final List<int> indices = matrix.anchoredWhitespaceIndices;
    final Iterable<int> shown = indices.take(maxShown);
    final int remaining = indices.length - maxShown;
    final String suffix = remaining > 0 ? ', … (+$remaining more)' : '';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.push_pin_outlined,
          size: 15,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'Anchored whitespace at input indices: ${shown.join(', ')}$suffix',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ],
    );
  }
}
