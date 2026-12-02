import 'package:flutter/material.dart';
import '../../../../domain/entities/rail_fence_matrix.dart';
import '../theme/crypto_vault_theme.dart';

/// Displays an explicit LTR, horizontally scrollable Visual Zig-Zag Rail Matrix
/// in dark cyber-minimalist style with glowing rail badges and high-contrast grid cells.
class RailFenceMatrixWidget extends StatelessWidget {
  static const double _labelColumnWidth = 54;
  static const double _cellWidth = 48;
  static const double _headerHeight = 28;
  static const double _rowHeight = 50;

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

  Color _railAccent(int railIndex) {
    switch (railIndex % 3) {
      case 0:
        return CryptoVaultColors.accentEmerald;
      case 1:
        return CryptoVaultColors.accentCyan;
      default:
        return CryptoVaultColors.accentAmber;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double gridHeight = _headerHeight + (matrix.railCount * _rowHeight);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: CryptoVaultColors.surfaceTerminal,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CryptoVaultColors.borderSubtle),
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
                    const Icon(
                      Icons.show_chart_rounded,
                      size: 18,
                      color: CryptoVaultColors.accentCyan,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      matrix.isEncrypt
                          ? 'Visual Zig-Zag Matrix (Encryption)'
                          : 'Visual Zig-Zag Matrix (Reconstructed)',
                      style: CryptoVaultTheme.mono(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: CryptoVaultColors.textPrimary,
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
                    color: CryptoVaultColors.accentEmerald.withValues(
                      alpha: 0.14,
                    ),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: CryptoVaultColors.accentEmerald.withValues(
                        alpha: 0.55,
                      ),
                    ),
                  ),
                  child: Text(
                    '${matrix.railCount} rails × ${matrix.columnCount} cols',
                    style: CryptoVaultTheme.mono(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: CryptoVaultColors.accentEmerald,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Row-by-row cipher read order shown as #n  •  ␣ = space  •  ↵ = newline  •  ⇥ = tab',
              style: CryptoVaultTheme.mono(
                fontSize: 10.5,
                fontWeight: FontWeight.w400,
                color: CryptoVaultColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: CryptoVaultColors.bgObsidian,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: CryptoVaultColors.borderSubtle),
              ),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                height: gridHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPinnedRailLabels(),
                    Expanded(
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: matrix.columnCount,
                        itemBuilder: (BuildContext context, int col) {
                          return _buildColumn(col);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (matrix.anchoredWhitespaceIndices.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildAnchoredFooter(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPinnedRailLabels() {
    return Container(
      width: _labelColumnWidth,
      decoration: const BoxDecoration(
        color: CryptoVaultColors.surfaceCharcoal,
        border: Border(
          right: BorderSide(color: CryptoVaultColors.borderSubtle),
        ),
      ),
      child: Column(
        children: [
          Container(
            height: _headerHeight,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: CryptoVaultColors.surfaceElevated,
              border: Border(
                bottom: BorderSide(color: CryptoVaultColors.borderSubtle),
              ),
            ),
            child: Text(
              'Rail',
              style: CryptoVaultTheme.mono(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: CryptoVaultColors.textSecondary,
              ),
            ),
          ),
          for (int r = 0; r < matrix.railCount; r++)
            Container(
              height: _rowHeight,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: r < matrix.railCount - 1
                    ? const Border(
                        bottom: BorderSide(
                          color: CryptoVaultColors.borderSubtle,
                        ),
                      )
                    : null,
              ),
              child: Builder(
                builder: (BuildContext context) {
                  final Color accent = _railAccent(r);
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.75),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.28),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Text(
                      'R$r',
                      style: CryptoVaultTheme.mono(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: accent,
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

  Widget _buildColumn(int col) {
    final RailFenceCell cell = matrix.cells[col];

    return Container(
      width: _cellWidth,
      decoration: BoxDecoration(
        border: col < matrix.columnCount - 1
            ? Border(
                right: BorderSide(
                  color: CryptoVaultColors.borderSubtle.withValues(alpha: 0.65),
                ),
              )
            : null,
      ),
      child: Column(
        children: [
          Container(
            height: _headerHeight,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: CryptoVaultColors.surfaceElevated,
              border: Border(
                bottom: BorderSide(color: CryptoVaultColors.borderSubtle),
              ),
            ),
            child: Text(
              '$col',
              style: CryptoVaultTheme.mono(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: CryptoVaultColors.textSecondary,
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
                          color: CryptoVaultColors.borderSubtle
                              .withValues(alpha: 0.65),
                        ),
                      )
                    : null,
              ),
              child: cell.rail == r
                  ? _buildOccupiedCell(cell)
                  : Text(
                      '·',
                      style: CryptoVaultTheme.mono(
                        fontSize: 14,
                        color: CryptoVaultColors.borderBright,
                      ),
                    ),
            ),
        ],
      ),
    );
  }

  Widget _buildOccupiedCell(RailFenceCell cell) {
    final Color accent = _railAccent(cell.rail);
    final String visible = formatVisibleGrapheme(cell.grapheme);

    return Tooltip(
      message:
          'Col ${cell.column} • Rail ${cell.rail} • Cipher #${cell.cipherOrder}',
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: accent.withValues(alpha: 0.65)),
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
              style: CryptoVaultTheme.mono(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: CryptoVaultColors.textPrimary,
                height: 1.1,
              ),
            ),
            Text(
              '#${cell.cipherOrder}',
              maxLines: 1,
              softWrap: false,
              style: CryptoVaultTheme.mono(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: accent,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnchoredFooter() {
    const int maxShown = 12;
    final List<int> indices = matrix.anchoredWhitespaceIndices;
    final Iterable<int> shown = indices.take(maxShown);
    final int remaining = indices.length - maxShown;
    final String suffix = remaining > 0 ? ', … (+$remaining more)' : '';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.push_pin_outlined,
          size: 14,
          color: CryptoVaultColors.accentCyan,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'Anchored whitespace at input indices: ${shown.join(', ')}$suffix',
            style: CryptoVaultTheme.mono(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: CryptoVaultColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
