import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/cipher_workspace_cubit.dart';
import '../cubit/cipher_workspace_state.dart';
import '../theme/crypto_vault_theme.dart';
import 'brute_force_list_widget.dart';
import 'rail_fence_matrix_widget.dart';
import 'trace_table_widget.dart';

/// Terminal OUTPUT STREAM and Inspector (Trace & Zig-Zag Matrix) panel driven by
/// a Material TabBar synced with [CipherWorkspaceState.activeOutputTab].
class OutputSectionWidget extends StatefulWidget {
  const OutputSectionWidget({super.key});

  @override
  State<OutputSectionWidget> createState() => _OutputSectionWidgetState();
}

class _OutputSectionWidgetState extends State<OutputSectionWidget>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    final WorkspaceOutputTab initialTab =
        context.read<CipherWorkspaceCubit>().state.activeOutputTab;
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: initialTab == WorkspaceOutputTab.paperTrace ? 1 : 0,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _copyOutput(BuildContext context, String output) async {
    if (output.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: output));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Output copied to clipboard'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CipherWorkspaceCubit, CipherWorkspaceState>(
      listenWhen: (previous, current) =>
          previous.activeOutputTab != current.activeOutputTab,
      listener: (context, state) {
        final int targetIndex =
            state.activeOutputTab == WorkspaceOutputTab.paperTrace ? 1 : 0;
        if (_tabController.index != targetIndex) {
          _tabController.animateTo(targetIndex);
        }
      },
      child: BlocBuilder<CipherWorkspaceCubit, CipherWorkspaceState>(
        builder: (context, state) {
          final CipherWorkspaceCubit cubit =
              context.read<CipherWorkspaceCubit>();
          final bool isCrackMode =
              state.operationMode == CipherOperationMode.crack;
          final bool isRailFence = state.cipherType == CipherType.railFence;
          final int stepCount = state.activeTraceSteps.length;
          final String? validationMessage =
              state.processResult.validationMessage;

          return Container(
            decoration: BoxDecoration(
              color: CryptoVaultColors.surfaceCharcoal,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: CryptoVaultColors.borderSubtle),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: CryptoVaultColors.surfaceElevated,
                  child: TabBar(
                    controller: _tabController,
                    onTap: (int index) {
                      cubit.setOutputTab(
                        index == 0
                            ? WorkspaceOutputTab.resultOrCrack
                            : WorkspaceOutputTab.paperTrace,
                      );
                    },
                    tabs: <Tab>[
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isCrackMode
                                  ? Icons.bolt_rounded
                                  : Icons.terminal_rounded,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                isCrackMode
                                    ? 'Crack (${state.bruteForceCandidates.length})'
                                    : 'Output Stream',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isRailFence
                                  ? Icons.grid_on_rounded
                                  : Icons.table_chart_outlined,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                isRailFence
                                    ? 'Trace & Matrix ($stepCount)'
                                    : 'Inspector ($stepCount)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: state.activeOutputTab ==
                          WorkspaceOutputTab.resultOrCrack
                      ? (isCrackMode
                          ? BruteForceListWidget(
                              candidates: state.bruteForceCandidates,
                              maxModulus: state.maxDetectedModulus,
                              inspectedCrackKey: state.inspectedCrackKey,
                              onTraceCandidate: cubit.inspectCrackCandidate,
                              cipherType: state.cipherType,
                              transposableLength: state.transposableLength,
                            )
                          : _TerminalOutputStreamView(
                              outputText: state.processResult.outputText,
                              cipherType: state.cipherType,
                              operationMode: state.operationMode,
                              keyUsed: isRailFence
                                  ? state.railFenceKey
                                  : state.key,
                              vigenereKey: state.vigenereKey,
                              validationMessage: validationMessage,
                              onCopy: () => _copyOutput(
                                context,
                                state.processResult.outputText,
                              ),
                              onUseAsInput: cubit.useOutputAsInput,
                            ))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (isRailFence && validationMessage != null) ...[
                              _ValidationBanner(message: validationMessage),
                              const SizedBox(height: 10),
                            ],
                            if (isRailFence &&
                                state.processResult.railFenceMatrix !=
                                    null) ...[
                              RailFenceMatrixWidget(
                                matrix: state.processResult.railFenceMatrix!,
                              ),
                              const SizedBox(height: 12),
                            ],
                            TraceTableWidget(
                              traceSteps: state.activeTraceSteps,
                              operationMode: state.operationMode,
                              effectiveKey: state.effectiveTraceKey,
                              cipherType: state.cipherType,
                            ),
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ValidationBanner extends StatelessWidget {
  final String message;

  const _ValidationBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: CryptoVaultColors.accentAmber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: CryptoVaultColors.accentAmber.withValues(alpha: 0.6),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: CryptoVaultColors.accentAmber,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: CryptoVaultTheme.mono(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: CryptoVaultColors.accentAmber,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TerminalOutputStreamView extends StatelessWidget {
  final String outputText;
  final CipherType cipherType;
  final CipherOperationMode operationMode;
  final int keyUsed;
  final String vigenereKey;
  final String? validationMessage;
  final VoidCallback onCopy;
  final VoidCallback onUseAsInput;

  const _TerminalOutputStreamView({
    required this.outputText,
    required this.cipherType,
    required this.operationMode,
    required this.keyUsed,
    required this.vigenereKey,
    required this.validationMessage,
    required this.onCopy,
    required this.onUseAsInput,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasOutput = outputText.isNotEmpty;
    final String keyPill;
    switch (cipherType) {
      case CipherType.vigenere:
        keyPill = 'KEY = "$vigenereKey"';
        break;
      case CipherType.railFence:
        keyPill = 'RAILS K = $keyUsed';
        break;
      case CipherType.caesar:
        keyPill = 'K = $keyUsed';
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (validationMessage != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ValidationBanner(message: validationMessage!),
          ),
        ],
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: CryptoVaultColors.accentCyan,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: CryptoVaultColors.accentCyan.withValues(
                          alpha: 0.65,
                        ),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                Text(
                  'OUTPUT STREAM',
                  style: CryptoVaultTheme.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: CryptoVaultColors.textPrimary,
                    letterSpacing: 1.1,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: CryptoVaultColors.accentAmber.withValues(
                      alpha: 0.14,
                    ),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: CryptoVaultColors.accentAmber.withValues(
                        alpha: 0.55,
                      ),
                    ),
                  ),
                  child: Text(
                    keyPill,
                    style: CryptoVaultTheme.mono(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: CryptoVaultColors.accentAmber,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: hasOutput ? onUseAsInput : null,
                  tooltip: 'Swap Output to Input',
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                  color: CryptoVaultColors.accentCyan,
                  disabledColor:
                      CryptoVaultColors.textMuted.withValues(alpha: 0.4),
                  icon: const Icon(Icons.swap_vert_rounded),
                ),
                IconButton(
                  onPressed: hasOutput ? onCopy : null,
                  tooltip: 'Copy Output',
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  padding: EdgeInsets.zero,
                  iconSize: 17,
                  color: CryptoVaultColors.accentEmerald,
                  disabledColor:
                      CryptoVaultColors.textMuted.withValues(alpha: 0.4),
                  icon: const Icon(Icons.copy_rounded),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: CryptoVaultColors.surfaceTerminal,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: CryptoVaultColors.borderSubtle),
          ),
          child: hasOutput
              ? SelectableText(
                  outputText,
                  style: CryptoVaultTheme.mono(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: CryptoVaultColors.textPrimary,
                    height: 1.45,
                  ),
                )
              : Text(
                  '// Output stream awaits input...',
                  style: CryptoVaultTheme.mono(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: CryptoVaultColors.textMuted,
                  ),
                ),
        ),
      ],
    );
  }
}
