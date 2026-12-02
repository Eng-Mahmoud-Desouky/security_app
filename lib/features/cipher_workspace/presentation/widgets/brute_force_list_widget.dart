import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../domain/ciphers/rail_fence_cipher_engine.dart';
import '../../../../domain/entities/brute_force_candidate.dart';
import '../cubit/cipher_workspace_state.dart';
import '../theme/crypto_vault_theme.dart';

/// Displays compact expandable/selectable Smart Brute-Force candidate cards
/// with emerald key tags for Caesar or Rail Fence.
class BruteForceListWidget extends StatefulWidget {
  final List<BruteForceCandidate> candidates;
  final int maxModulus;
  final int? inspectedCrackKey;
  final ValueChanged<int> onTraceCandidate;
  final CipherType cipherType;
  final int transposableLength;

  const BruteForceListWidget({
    super.key,
    required this.candidates,
    required this.maxModulus,
    required this.inspectedCrackKey,
    required this.onTraceCandidate,
    this.cipherType = CipherType.caesar,
    this.transposableLength = 0,
  });

  @override
  State<BruteForceListWidget> createState() => _BruteForceListWidgetState();
}

class _BruteForceListWidgetState extends State<BruteForceListWidget> {
  final Set<int> _expandedKeys = <int>{};

  bool get _isRailFence => widget.cipherType == CipherType.railFence;

  Future<void> _copyCandidate(
    BuildContext context,
    BruteForceCandidate c,
  ) async {
    await Clipboard.setData(ClipboardData(text: c.decryptedText));
    if (!context.mounted) return;
    final String keyLabel = _isRailFence ? 'Rails K = ${c.key}' : 'K = ${c.key}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied candidate $keyLabel to clipboard'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _toggleExpanded(int key) {
    setState(() {
      if (!_expandedKeys.add(key)) {
        _expandedKeys.remove(key);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.candidates.isEmpty) {
      final String emptyMessage;
      if (_isRailFence) {
        emptyMessage = widget.transposableLength == 0
            ? 'Enter ciphertext above to generate Rail Fence Brute-Force candidates '
                '(K = 2 .. min(L - 1, ${RailFenceCipherEngine.maxCrackRails})).'
            : 'At least 3 transposable graphemes are required for Rail Fence '
                'brute-force (current L = ${widget.transposableLength}).';
      } else {
        emptyMessage =
            'Enter ciphertext above to generate Smart Brute-Force candidates '
            '(K = 1 .. ${widget.maxModulus - 1}).';
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: CryptoVaultColors.surfaceTerminal,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CryptoVaultColors.borderSubtle),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.lock_clock_outlined,
              size: 34,
              color: CryptoVaultColors.accentAmber,
            ),
            const SizedBox(height: 8),
            Text(
              emptyMessage,
              textAlign: TextAlign.center,
              style: CryptoVaultTheme.mono(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: CryptoVaultColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
      );
    }

    final String summaryText = _isRailFence
        ? 'Generated ${widget.candidates.length} candidates '
            '(Rails K = ${widget.candidates.first.key} .. ${widget.candidates.last.key}). '
            'Tap "Trace K" to inspect the Zig-Zag Matrix & Paper-Trace Table.'
        : 'Generated ${widget.candidates.length} candidates '
            '(K = 1 .. ${widget.maxModulus - 1}). '
            'Tap "Trace K" to verify any candidate in the Inspector.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: CryptoVaultColors.surfaceTerminal,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: CryptoVaultColors.accentCyan.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.analytics_outlined,
                size: 17,
                color: CryptoVaultColors.accentCyan,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  summaryText,
                  style: CryptoVaultTheme.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: CryptoVaultColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.candidates.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final BruteForceCandidate candidate = widget.candidates[index];
            final bool isInspected = widget.inspectedCrackKey == candidate.key;
            final bool isExpanded = _expandedKeys.contains(candidate.key);
            final String badgeLabel = _isRailFence
                ? 'Rails K = ${candidate.key}'
                : 'K = ${candidate.key}';

            return Container(
              decoration: BoxDecoration(
                color: isInspected
                    ? CryptoVaultColors.accentEmerald.withValues(alpha: 0.1)
                    : CryptoVaultColors.surfaceTerminal,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isInspected
                      ? CryptoVaultColors.accentEmerald
                      : CryptoVaultColors.borderSubtle,
                  width: isInspected ? 1.4 : 1.0,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    onTap: () => _toggleExpanded(candidate.key),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 8, 6),
                      child: Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: CryptoVaultColors.accentEmerald
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: CryptoVaultColors.accentEmerald
                                      .withValues(alpha: 0.65),
                                ),
                              ),
                              child: Text(
                                badgeLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: CryptoVaultTheme.mono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: CryptoVaultColors.accentEmerald,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () =>
                                widget.onTraceCandidate(candidate.key),
                            icon: const Icon(
                              Icons.table_chart_outlined,
                              size: 14,
                              color: CryptoVaultColors.accentEmerald,
                            ),
                            label: Text(
                              'Trace K=${candidate.key}',
                              style: CryptoVaultTheme.mono(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: CryptoVaultColors.accentEmerald,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          const SizedBox(width: 2),
                          IconButton(
                            onPressed: () =>
                                _copyCandidate(context, candidate),
                            icon: const Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: CryptoVaultColors.textSecondary,
                            ),
                            tooltip: 'Copy Candidate $badgeLabel',
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 30,
                              minHeight: 30,
                            ),
                            padding: EdgeInsets.zero,
                            style: IconButton.styleFrom(
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            isExpanded
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            size: 18,
                            color: CryptoVaultColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                    child: SelectableText(
                      candidate.decryptedText,
                      maxLines: isExpanded ? null : 2,
                      style: CryptoVaultTheme.mono(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: CryptoVaultColors.textPrimary,
                        height: 1.4,
                      ),
                    ),
                  ),
                  if (isExpanded)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: const BoxDecoration(
                        color: CryptoVaultColors.surfaceCharcoal,
                        border: Border(
                          top: BorderSide(color: CryptoVaultColors.borderSubtle),
                        ),
                      ),
                      child: Text(
                        '${candidate.traceSteps.length} trace steps • Tap Trace K=${candidate.key} to open Inspector',
                        style: CryptoVaultTheme.mono(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: CryptoVaultColors.accentCyan,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
