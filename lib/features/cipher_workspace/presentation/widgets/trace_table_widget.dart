import 'package:flutter/material.dart';
import '../../../../domain/entities/char_trace_step.dart';
import '../cubit/cipher_workspace_state.dart';
import '../theme/crypto_vault_theme.dart';

/// Dark monospace Paper-Trace Inspector rendering every character's transformation:
/// `Char | Domain (N) | Index P | Formula | New Index C | Result`
class TraceTableWidget extends StatelessWidget {
  final List<CharTraceStep> traceSteps;
  final CipherOperationMode operationMode;
  final int effectiveKey;
  final CipherType cipherType;

  const TraceTableWidget({
    super.key,
    required this.traceSteps,
    required this.operationMode,
    required this.effectiveKey,
    this.cipherType = CipherType.caesar,
  });

  String _formatVisibleChar(String char) {
    if (char == ' ') return '␣';
    if (char == '\n' || char == '\r' || char == '\r\n') return '↵';
    if (char == '\t') return '⇥';
    return char;
  }

  @override
  Widget build(BuildContext context) {
    if (traceSteps.isEmpty) {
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
              Icons.functions_rounded,
              size: 34,
              color: CryptoVaultColors.accentCyan,
            ),
            const SizedBox(height: 8),
            Text(
              'Enter text above to inspect the step-by-step mathematical paper trace.',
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (operationMode == CipherOperationMode.crack) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: CryptoVaultColors.accentAmber.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: CryptoVaultColors.accentAmber.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.science_outlined,
                  size: 18,
                  color: CryptoVaultColors.accentAmber,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    cipherType == CipherType.railFence
                        ? 'Tracing Candidate Rails K = $effectiveKey (Zig-Zag Reconstruction)'
                        : 'Tracing Candidate Key K = $effectiveKey (Decryption Formula)',
                    style: CryptoVaultTheme.mono(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: CryptoVaultColors.accentAmber,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        Container(
          decoration: BoxDecoration(
            color: CryptoVaultColors.surfaceTerminal,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: CryptoVaultColors.borderSubtle),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: const WidgetStatePropertyAll<Color>(
                CryptoVaultColors.surfaceElevated,
              ),
              dataRowColor: const WidgetStatePropertyAll<Color>(
                CryptoVaultColors.surfaceTerminal,
              ),
              dividerThickness: 1,
              columnSpacing: 20,
              horizontalMargin: 14,
              headingTextStyle: CryptoVaultTheme.mono(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: CryptoVaultColors.textSecondary,
              ),
              columns: cipherType == CipherType.railFence
                  ? const <DataColumn>[
                      DataColumn(label: Text('#')),
                      DataColumn(label: Text('Char')),
                      DataColumn(label: Text('Rail (K)')),
                      DataColumn(label: Text('In Pos')),
                      DataColumn(label: Text('Mapping Formula')),
                      DataColumn(label: Text('Out Pos')),
                      DataColumn(label: Text('Result')),
                    ]
                  : const <DataColumn>[
                      DataColumn(label: Text('#')),
                      DataColumn(label: Text('Char')),
                      DataColumn(label: Text('Domain (N)')),
                      DataColumn(label: Text('Index P')),
                      DataColumn(label: Text('Formula')),
                      DataColumn(label: Text('New Index C')),
                      DataColumn(label: Text('Result')),
                    ],
              rows: traceSteps.map((step) {
                return DataRow(
                  color: step.isBypassed
                      ? WidgetStatePropertyAll<Color>(
                          CryptoVaultColors.surfaceCharcoal
                              .withValues(alpha: 0.55),
                        )
                      : null,
                  cells: <DataCell>[
                    DataCell(
                      Text(
                        '${step.stepIndex}',
                        style: CryptoVaultTheme.mono(
                          fontSize: 12,
                          color: CryptoVaultColors.textMuted,
                        ),
                      ),
                    ),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: CryptoVaultColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: CryptoVaultColors.borderSubtle,
                          ),
                        ),
                        child: Text(
                          _formatVisibleChar(step.inputChar),
                          style: CryptoVaultTheme.mono(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: CryptoVaultColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        step.domainLabel,
                        style: CryptoVaultTheme.mono(
                          fontSize: 12,
                          fontWeight: step.isBypassed
                              ? FontWeight.w400
                              : FontWeight.w600,
                          color: step.isBypassed
                              ? CryptoVaultColors.textMuted
                              : CryptoVaultColors.accentCyan,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        step.originalIndex?.toString() ?? '—',
                        style: CryptoVaultTheme.mono(
                          fontSize: 12.5,
                          color: CryptoVaultColors.textPrimary,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        step.formula,
                        style: CryptoVaultTheme.mono(
                          fontSize: 12,
                          color: step.isBypassed
                              ? CryptoVaultColors.textMuted
                              : CryptoVaultColors.textPrimary,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        step.newIndex?.toString() ?? '—',
                        style: CryptoVaultTheme.mono(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: step.isBypassed
                              ? CryptoVaultColors.textMuted
                              : CryptoVaultColors.accentAmber,
                        ),
                      ),
                    ),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: step.isBypassed
                              ? CryptoVaultColors.surfaceElevated
                              : CryptoVaultColors.accentEmerald
                                  .withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: step.isBypassed
                                ? CryptoVaultColors.borderSubtle
                                : CryptoVaultColors.accentEmerald
                                    .withValues(alpha: 0.65),
                          ),
                        ),
                        child: Text(
                          _formatVisibleChar(step.outputChar),
                          style: CryptoVaultTheme.mono(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: step.isBypassed
                                ? CryptoVaultColors.textSecondary
                                : CryptoVaultColors.accentEmerald,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
