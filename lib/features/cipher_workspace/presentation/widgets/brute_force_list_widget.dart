import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../domain/ciphers/rail_fence_cipher_engine.dart';
import '../../../../domain/entities/brute_force_candidate.dart';
import '../cubit/cipher_workspace_state.dart';

/// Displays the Smart Brute-Force candidate list for Caesar or Rail Fence.
/// Uses `shrinkWrap: true` and `NeverScrollableScrollPhysics()` so it embeds safely
/// inside the parent `SingleChildScrollView` without unbounded height exceptions.
class BruteForceListWidget extends StatelessWidget {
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

  bool get _isRailFence => cipherType == CipherType.railFence;

  Future<void> _copyCandidate(BuildContext context, BruteForceCandidate c) async {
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

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    if (candidates.isEmpty) {
      final String emptyMessage;
      if (_isRailFence) {
        emptyMessage = transposableLength == 0
            ? 'Enter ciphertext above to generate Rail Fence Brute-Force candidates '
                '(K = 2 .. min(L - 1, ${RailFenceCipherEngine.maxCrackRails})).'
            : 'At least 3 transposable graphemes are required for Rail Fence '
                'brute-force (current L = $transposableLength).';
      } else {
        emptyMessage =
            'Enter ciphertext above to generate Smart Brute-Force candidates '
            '(K = 1 .. ${maxModulus - 1}).';
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Column(
          children: [
            Icon(
              Icons.lock_clock_outlined,
              size: 36,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 8),
            Text(
              emptyMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final String summaryText = _isRailFence
        ? 'Generated ${candidates.length} candidates '
            '(Rails K = ${candidates.first.key} .. ${candidates.last.key}). '
            'Tap "Trace K" to inspect the Zig-Zag Matrix & Paper-Trace Table.'
        : 'Generated ${candidates.length} candidates (K = 1 .. ${maxModulus - 1}). '
            'Tap "Trace K" to verify any candidate in the Paper-Trace Table.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 18,
                color: theme.colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  summaryText,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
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
          itemCount: candidates.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final BruteForceCandidate candidate = candidates[index];
            final bool isInspected = inspectedCrackKey == candidate.key;
            final String badgeLabel = _isRailFence
                ? 'Rails K = ${candidate.key}'
                : 'K = ${candidate.key}';

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isInspected
                    ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
                    : theme.colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isInspected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outlineVariant,
                  width: isInspected ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badgeLabel,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => onTraceCandidate(candidate.key),
                        icon: const Icon(Icons.table_chart_outlined, size: 16),
                        label: Text('Trace K=${candidate.key}'),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _copyCandidate(context, candidate),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        tooltip: 'Copy Candidate $badgeLabel',
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    candidate.decryptedText,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontFamily: 'monospace',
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
