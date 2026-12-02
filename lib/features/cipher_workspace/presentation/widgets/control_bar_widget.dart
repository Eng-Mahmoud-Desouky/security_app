import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/ciphers/rail_fence_cipher_engine.dart';
import '../../../../domain/ciphers/vigenere_cipher_engine.dart';
import '../cubit/cipher_workspace_cubit.dart';
import '../cubit/cipher_workspace_state.dart';
import '../theme/crypto_vault_theme.dart';
import 'emoji_grid_sheet.dart';

/// Compact command deck providing Operation Mode ChoiceChips (`Encrypt`, `Decrypt`, `Crack`),
/// Integer Key Counter Card (Caesar Shift / Rail Fence Rails) or Keyword Input (Vigenère),
/// and `"Preserve Spaces & Unknowns"` toggle switch.
class ControlBarWidget extends StatefulWidget {
  const ControlBarWidget({super.key});

  @override
  State<ControlBarWidget> createState() => _ControlBarWidgetState();
}

class _ControlBarWidgetState extends State<ControlBarWidget> {
  static const VigenereCipherEngine _vigenereEngine = VigenereCipherEngine();

  late final TextEditingController _keyController;
  late final TextEditingController _vigenereKeyController;

  @override
  void initState() {
    super.initState();
    final CipherWorkspaceState initialState =
        context.read<CipherWorkspaceCubit>().state;
    final int initialIntKey = initialState.cipherType == CipherType.railFence
        ? initialState.railFenceKey
        : initialState.key;
    _keyController = TextEditingController(text: initialIntKey.toString());
    _vigenereKeyController = TextEditingController(
      text: initialState.vigenereKey,
    );
  }

  @override
  void dispose() {
    _keyController.dispose();
    _vigenereKeyController.dispose();
    super.dispose();
  }

  void _insertEmojiIntoKeyword(String emoji) {
    final CipherWorkspaceCubit cubit = context.read<CipherWorkspaceCubit>();
    final String text = _vigenereKeyController.text;
    final TextSelection selection = _vigenereKeyController.selection;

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

    _vigenereKeyController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursorOffset),
    );
    cubit.updateVigenereKey(newText);
  }

  String _engineTag(CipherType type) {
    switch (type) {
      case CipherType.caesar:
        return 'CAESAR';
      case CipherType.vigenere:
        return 'VIGENÈRE';
      case CipherType.railFence:
        return 'RAIL FENCE';
    }
  }

  String _crackBannerText(CipherWorkspaceState state) {
    if (state.cipherType == CipherType.railFence) {
      if (state.transposableLength <= 2) {
        return 'Rail Fence Brute-Force: Enter at least 3 transposable graphemes '
            '(current L = ${state.transposableLength}) to test '
            'K ∈ [2 .. min(L - 1, ${RailFenceCipherEngine.maxCrackRails})].';
      }
      final int maxRails = math.min(
        state.transposableLength - 1,
        RailFenceCipherEngine.maxCrackRails,
      );
      return 'Rail Fence Brute-Force Bound: L = ${state.transposableLength} '
          '• Testing Rails K ∈ [2 .. $maxRails]';
    }
    return 'Smart Brute-Force Bound: M = max(N_detected) = ${state.maxDetectedModulus} '
        '• Testing Keys K ∈ [1 .. ${state.maxDetectedModulus - 1}]';
  }

  String _preserveSpacesSubtitle(CipherWorkspaceState state) {
    if (state.cipherType == CipherType.railFence) {
      return state.preserveSpaces
          ? 'ON: Spaces & whitespace (␣ ↵ ⇥) stay anchored at original indices; all other graphemes transpose'
          : 'OFF: Spaces & whitespace (␣ ↵ ⇥) participate directly in the zig-zag rail matrix';
    }
    return state.preserveSpaces
        ? "ON: Space (' ') & unknown chars bypass shifting unchanged"
        : "OFF: Space (' ') routes to DOM_SYM (N=32) at Index 0";
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return BlocListener<CipherWorkspaceCubit, CipherWorkspaceState>(
      listenWhen: (previous, current) =>
          previous.cipherType != current.cipherType ||
          previous.key != current.key ||
          previous.railFenceKey != current.railFenceKey ||
          previous.vigenereKey != current.vigenereKey,
      listener: (context, state) {
        final int activeKey = state.cipherType == CipherType.railFence
            ? state.railFenceKey
            : state.key;
        final String keyStr = activeKey.toString();
        if (_keyController.text != keyStr &&
            (_keyController.text != '-' ||
                state.cipherType == CipherType.railFence)) {
          _keyController.value = TextEditingValue(
            text: keyStr,
            selection: TextSelection.collapsed(offset: keyStr.length),
          );
        }

        if (_vigenereKeyController.text != state.vigenereKey) {
          _vigenereKeyController.value = TextEditingValue(
            text: state.vigenereKey,
            selection: TextSelection.collapsed(
              offset: state.vigenereKey.length,
            ),
          );
        }
      },
      child: BlocBuilder<CipherWorkspaceCubit, CipherWorkspaceState>(
        builder: (context, state) {
          final CipherWorkspaceCubit cubit =
              context.read<CipherWorkspaceCubit>();
          final bool isVigenere = state.cipherType == CipherType.vigenere;
          final bool isRailFence = state.cipherType == CipherType.railFence;
          final bool isCrackMode =
              !isVigenere && state.operationMode == CipherOperationMode.crack;

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CryptoVaultColors.surfaceCharcoal,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: CryptoVaultColors.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: CryptoVaultColors.accentCyan,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'OPERATION MODE',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CryptoVaultTheme.mono(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: CryptoVaultColors.textSecondary,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: CryptoVaultColors.surfaceTerminal,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: CryptoVaultColors.borderSubtle,
                        ),
                      ),
                      child: Text(
                        _engineTag(state.cipherType),
                        style: CryptoVaultTheme.mono(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: CryptoVaultColors.accentCyan,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildModeChip(
                      label: 'Encrypt',
                      icon: Icons.lock_outline_rounded,
                      selected:
                          state.operationMode == CipherOperationMode.encrypt,
                      accent: CryptoVaultColors.accentEmerald,
                      onSelected: (_) =>
                          cubit.setOperationMode(CipherOperationMode.encrypt),
                    ),
                    _buildModeChip(
                      label: 'Decrypt',
                      icon: Icons.lock_open_rounded,
                      selected:
                          state.operationMode == CipherOperationMode.decrypt,
                      accent: CryptoVaultColors.accentCyan,
                      onSelected: (_) =>
                          cubit.setOperationMode(CipherOperationMode.decrypt),
                    ),
                    _buildModeChip(
                      label: 'Crack',
                      icon: Icons.bolt_rounded,
                      selected:
                          state.operationMode == CipherOperationMode.crack,
                      accent: CryptoVaultColors.accentAmber,
                      onSelected: isVigenere
                          ? null
                          : (_) => cubit
                              .setOperationMode(CipherOperationMode.crack),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(
                    height: 1,
                    color: CryptoVaultColors.borderSubtle,
                  ),
                ),
                if (isVigenere) ...[
                  _buildVigenereKeywordControls(
                    context,
                    theme: theme,
                    state: state,
                    cubit: cubit,
                  ),
                ] else if (!isCrackMode) ...[
                  _buildIntegerKeyCounterCard(
                    theme: theme,
                    title: isRailFence ? 'Rails (K)' : 'Shift Key (K)',
                    subtitle: isRailFence
                        ? 'Zig-zag rails (2 ≤ K < transposable length)'
                        : 'Per-domain positive modulo shift',
                    icon: isRailFence
                        ? Icons.show_chart_rounded
                        : Icons.vpn_key_outlined,
                    decrementTooltip: isRailFence
                        ? 'Decrement Rails (K - 1)'
                        : 'Decrement Key (K - 1)',
                    incrementTooltip: isRailFence
                        ? 'Increment Rails (K + 1)'
                        : 'Increment Key (K + 1)',
                    onDecrement: isRailFence
                        ? cubit.decrementRailFenceKey
                        : cubit.decrementKey,
                    onIncrement: isRailFence
                        ? cubit.incrementRailFenceKey
                        : cubit.incrementKey,
                    onChangedValue: isRailFence
                        ? cubit.updateRailFenceKey
                        : cubit.updateKey,
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: CryptoVaultColors.accentAmber.withValues(
                        alpha: 0.12,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: CryptoVaultColors.accentAmber.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.bolt_rounded,
                            size: 18,
                            color: CryptoVaultColors.accentAmber,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _crackBannerText(state),
                            style: CryptoVaultTheme.mono(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: CryptoVaultColors.accentAmber,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const Padding(
                  padding: EdgeInsets.only(top: 12, bottom: 4),
                  child: Divider(
                    height: 1,
                    color: CryptoVaultColors.borderSubtle,
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    'Preserve Spaces & Unknowns',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: CryptoVaultColors.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    _preserveSpacesSubtitle(state),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: CryptoVaultColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                  value: state.preserveSpaces,
                  onChanged: cubit.togglePreserveSpaces,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildModeChip({
    required String label,
    required IconData icon,
    required bool selected,
    required Color accent,
    required ValueChanged<bool>? onSelected,
  }) {
    final bool disabled = onSelected == null;
    final Color fg = disabled
        ? CryptoVaultColors.textMuted
        : (selected ? accent : CryptoVaultColors.textSecondary);

    return ChoiceChip(
      showCheckmark: false,
      selected: selected,
      onSelected: onSelected,
      backgroundColor: CryptoVaultColors.surfaceTerminal,
      disabledColor: CryptoVaultColors.surfaceTerminal.withValues(alpha: 0.45),
      selectedColor: accent.withValues(alpha: 0.18),
      side: BorderSide(
        color: disabled
            ? CryptoVaultColors.borderSubtle.withValues(alpha: 0.5)
            : (selected ? accent : CryptoVaultColors.borderSubtle),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      avatar: Icon(icon, size: 16, color: fg),
      label: Text(
        label,
        style: CryptoVaultTheme.mono(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildIntegerKeyCounterCard({
    required ThemeData theme,
    required String title,
    required String subtitle,
    required IconData icon,
    required String decrementTooltip,
    required String incrementTooltip,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
    required ValueChanged<int> onChangedValue,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: CryptoVaultColors.surfaceTerminal,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: CryptoVaultColors.borderSubtle),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: CryptoVaultColors.accentAmber,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: CryptoVaultColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: CryptoVaultColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildCircularStepperButton(
                icon: Icons.remove_rounded,
                tooltip: decrementTooltip,
                filled: false,
                onPressed: onDecrement,
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 62,
                child: TextField(
                  key: const Key('int_key_field'),
                  controller: _keyController,
                  textAlign: TextAlign.center,
                  keyboardType: const TextInputType.numberWithOptions(
                    signed: true,
                  ),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
                  ],
                  style: CryptoVaultTheme.mono(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: CryptoVaultColors.accentAmber,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: CryptoVaultColors.surfaceCharcoal,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 8,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: CryptoVaultColors.borderSubtle,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: CryptoVaultColors.accentEmerald,
                        width: 1.4,
                      ),
                    ),
                  ),
                  onChanged: (value) {
                    final int? parsed = int.tryParse(value);
                    if (parsed != null) {
                      onChangedValue(parsed);
                    }
                  },
                ),
              ),
              const SizedBox(width: 6),
              _buildCircularStepperButton(
                icon: Icons.add_rounded,
                tooltip: incrementTooltip,
                filled: true,
                onPressed: onIncrement,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircularStepperButton({
    required IconData icon,
    required String tooltip,
    required bool filled,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filled
            ? CryptoVaultColors.accentEmerald.withValues(alpha: 0.18)
            : CryptoVaultColors.surfaceCharcoal,
        shape: CircleBorder(
          side: BorderSide(
            color: CryptoVaultColors.accentEmerald.withValues(
              alpha: filled ? 0.7 : 0.45,
            ),
          ),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              icon,
              size: 18,
              color: CryptoVaultColors.accentEmerald,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVigenereKeywordControls(
    BuildContext context, {
    required ThemeData theme,
    required CipherWorkspaceState state,
    required CipherWorkspaceCubit cubit,
  }) {
    final List<VigenereKeyToken> parsedTokens = _vigenereEngine.parseKeyword(
      state.vigenereKey,
      preserveSpaces: state.preserveSpaces,
    );
    final bool hasEmptyValidKey = parsedTokens.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Icons.vpn_key_outlined,
              size: 18,
              color: CryptoVaultColors.accentAmber,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Polyalphabetic Keyword',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: CryptoVaultColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Multi-domain characters & controlled emojis supported',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: CryptoVaultColors.textSecondary,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          key: const Key('vigenere_key_field'),
          controller: _vigenereKeyController,
          onChanged: cubit.updateVigenereKey,
          style: CryptoVaultTheme.mono(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: CryptoVaultColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'Enter keyword (e.g. KEY, مفتاح, 🔥🚀)...',
            filled: true,
            fillColor: CryptoVaultColors.surfaceTerminal,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.emoji_emotions_outlined,
                    size: 20,
                    color: CryptoVaultColors.accentAmber,
                  ),
                  tooltip: 'Pick Emoji for Keyword (DOM_EMOJI 0..19)',
                  onPressed: () {
                    EmojiGridSheet.show(
                      context,
                      onEmojiSelected: _insertEmojiIntoKeyword,
                    );
                  },
                ),
                if (state.vigenereKey.isNotEmpty)
                  IconButton(
                    icon: const Icon(
                      Icons.clear_rounded,
                      size: 19,
                      color: CryptoVaultColors.textSecondary,
                    ),
                    tooltip: 'Clear Keyword',
                    onPressed: () {
                      _vigenereKeyController.clear();
                      cubit.updateVigenereKey('');
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (hasEmptyValidKey)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                    VigenereCipherEngine.emptyKeywordValidationMessage,
                    style: CryptoVaultTheme.mono(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: CryptoVaultColors.accentAmber,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Key Stream:',
                style: CryptoVaultTheme.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: CryptoVaultColors.textSecondary,
                ),
              ),
              ...parsedTokens.map(
                (token) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: CryptoVaultColors.accentAmber.withValues(
                      alpha: 0.14,
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: CryptoVaultColors.accentAmber.withValues(
                        alpha: 0.65,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: CryptoVaultColors.accentAmber.withValues(
                          alpha: 0.22,
                        ),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Text(
                    '[${token.grapheme}=${token.keyIndex}]',
                    style: CryptoVaultTheme.mono(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: CryptoVaultColors.accentAmber,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
