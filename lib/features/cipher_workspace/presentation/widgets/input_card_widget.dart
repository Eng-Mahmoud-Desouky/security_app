import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/cipher_workspace_cubit.dart';
import '../cubit/cipher_workspace_state.dart';
import '../theme/crypto_vault_theme.dart';
import 'emoji_grid_sheet.dart';

/// Terminal-style INPUT BUFFER panel with inline Paste/Copy/Clear actions,
/// controlled Emoji Grid trigger, RTL/LTR-aware multiline field, and detected domain badges.
class InputCardWidget extends StatefulWidget {
  const InputCardWidget({super.key});

  @override
  State<InputCardWidget> createState() => _InputCardWidgetState();
}

class _InputCardWidgetState extends State<InputCardWidget> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final String initialText =
        context.read<CipherWorkspaceCubit>().state.inputText;
    _controller = TextEditingController(text: initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _insertEmojiAtCursor(String emoji) {
    final CipherWorkspaceCubit cubit = context.read<CipherWorkspaceCubit>();
    final String text = _controller.text;
    final TextSelection selection = _controller.selection;

    final String newText;
    final int newCursorOffset;

    if (selection.isValid &&
        selection.start >= 0 &&
        selection.end <= text.length) {
      newText = text.replaceRange(selection.start, selection.end, emoji);
      newCursorOffset = selection.start + emoji.length;
    } else {
      newText = '$text$emoji';
      newCursorOffset = newText.length;
    }

    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursorOffset),
    );
    cubit.updateInputText(newText);
  }

  Future<void> _handlePaste() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final String? pasted = data?.text;
    if (pasted != null && pasted.isNotEmpty) {
      context.read<CipherWorkspaceCubit>().updateInputText(pasted);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pasted text from clipboard'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _handleCopy(String text) async {
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Input copied to clipboard'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CipherWorkspaceCubit, CipherWorkspaceState>(
      listenWhen: (previous, current) =>
          previous.inputText != current.inputText,
      listener: (context, state) {
        if (_controller.text != state.inputText) {
          _controller.value = TextEditingValue(
            text: state.inputText,
            selection: TextSelection.collapsed(
              offset: state.inputText.length,
            ),
          );
        }
      },
      child: BlocBuilder<CipherWorkspaceCubit, CipherWorkspaceState>(
        builder: (context, state) {
          final int graphemeCount = state.inputText.characters.length;
          final bool isEncrypt =
              state.operationMode == CipherOperationMode.encrypt;
          final Color modeColor = isEncrypt
              ? CryptoVaultColors.accentEmerald
              : CryptoVaultColors.accentCyan;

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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: const BoxDecoration(
                    color: CryptoVaultColors.surfaceElevated,
                    border: Border(
                      bottom: BorderSide(color: CryptoVaultColors.borderSubtle),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: CryptoVaultColors.accentEmerald,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: CryptoVaultColors.accentEmerald
                                  .withValues(alpha: 0.65),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Text(
                              'INPUT BUFFER',
                              style: CryptoVaultTheme.mono(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: CryptoVaultColors.textPrimary,
                                letterSpacing: 1.1,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: modeColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: modeColor.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                isEncrypt ? 'PLAINTEXT' : 'CIPHERTEXT',
                                style: CryptoVaultTheme.mono(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: modeColor,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: CryptoVaultColors.surfaceTerminal,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: CryptoVaultColors.borderSubtle,
                                ),
                              ),
                              child: Text(
                                '$graphemeCount ch',
                                style: CryptoVaultTheme.mono(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: CryptoVaultColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      _buildHeaderAction(
                        icon: Icons.content_paste_rounded,
                        tooltip: 'Paste',
                        onPressed: _handlePaste,
                      ),
                      _buildHeaderAction(
                        icon: Icons.copy_rounded,
                        tooltip: 'Copy Input',
                        onPressed: state.inputText.isEmpty
                            ? null
                            : () => _handleCopy(state.inputText),
                      ),
                      _buildHeaderAction(
                        icon: Icons.clear_rounded,
                        tooltip: 'Clear Input',
                        onPressed: state.inputText.isEmpty
                            ? null
                            : () => context
                                .read<CipherWorkspaceCubit>()
                                .clearInput(),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    key: const Key('input_buffer_field'),
                    controller: _controller,
                    minLines: 3,
                    maxLines: 5,
                    onChanged: (value) {
                      context
                          .read<CipherWorkspaceCubit>()
                          .updateInputText(value);
                    },
                    style: CryptoVaultTheme.mono(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: CryptoVaultColors.textPrimary,
                      height: 1.45,
                    ),
                    decoration: const InputDecoration(
                      hintText:
                          '// Enter plaintext, RTL Arabic, symbols, or emojis...',
                      contentPadding: EdgeInsets.all(12),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Tooltip(
                        message: 'Open Controlled Emoji Grid (0..19)',
                        child: Material(
                          color: CryptoVaultColors.accentAmber
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () {
                              EmojiGridSheet.show(
                                context,
                                onEmojiSelected: _insertEmojiAtCursor,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: CryptoVaultColors.accentAmber
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.emoji_emotions_outlined,
                                    size: 15,
                                    color: CryptoVaultColors.accentAmber,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Emoji Grid',
                                    style: CryptoVaultTheme.mono(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: CryptoVaultColors.accentAmber,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (state.detectedDomains.isEmpty)
                        Text(
                          'Domains: Auto (N=${state.maxDetectedModulus})',
                          style: CryptoVaultTheme.mono(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: CryptoVaultColors.textMuted,
                          ),
                        )
                      else
                        ...state.detectedDomains.map((domain) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: CryptoVaultColors.accentCyan
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: CryptoVaultColors.accentCyan
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              domain.badgeLabel,
                              style: CryptoVaultTheme.mono(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: CryptoVaultColors.accentCyan,
                              ),
                            ),
                          );
                        }),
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

  Widget _buildHeaderAction({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      padding: EdgeInsets.zero,
      iconSize: 17,
      color: CryptoVaultColors.textSecondary,
      disabledColor: CryptoVaultColors.textMuted.withValues(alpha: 0.4),
      icon: Icon(icon),
    );
  }
}
