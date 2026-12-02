import 'package:flutter/material.dart';
import '../../../../core/alphabets/predefined_domains.dart';
import '../theme/crypto_vault_theme.dart';

/// Controlled In-App Emoji Grid Picker (5x4 Modal Bottom Sheet) displaying the
/// exact 20 emojis from `DOM_EMOJI` with their strict domain index `0..19` underneath.
class EmojiGridSheet extends StatelessWidget {
  final ValueChanged<String> onEmojiSelected;

  const EmojiGridSheet({
    super.key,
    required this.onEmojiSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<String> onEmojiSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: CryptoVaultColors.surfaceCharcoal,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: CryptoVaultColors.borderSubtle),
      ),
      builder: (_) => EmojiGridSheet(onEmojiSelected: onEmojiSelected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<String> emojis = PredefinedDomains.domEmoji.symbols;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.emoji_emotions_outlined,
                  color: CryptoVaultColors.accentEmerald,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Controlled Emoji Matrix (DOM_EMOJI, N = 20)',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: CryptoVaultColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Tap an emoji to insert its exact grapheme cluster (Indices 0..19)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: CryptoVaultColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close,
                    color: CryptoVaultColors.textSecondary,
                  ),
                  tooltip: 'Close',
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: emojis.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, index) {
                final String emoji = emojis[index];
                return Material(
                  color: CryptoVaultColors.surfaceTerminal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(
                      color: CryptoVaultColors.borderSubtle,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      onEmojiSelected(emoji);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: CryptoVaultColors.accentAmber.withValues(
                              alpha: 0.14,
                            ),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: CryptoVaultColors.accentAmber.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                          child: Text(
                            '$index',
                            style: CryptoVaultTheme.mono(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: CryptoVaultColors.accentAmber,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
