import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/cipher_workspace_cubit.dart';
import '../cubit/cipher_workspace_state.dart';
import '../theme/crypto_vault_theme.dart';
import '../widgets/control_bar_widget.dart';
import '../widgets/input_card_widget.dart';
import '../widgets/output_section_widget.dart';

/// Main single-screen workspace for CryptoVault Studio.
class CipherWorkspacePage extends StatelessWidget {
  const CipherWorkspacePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 14,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: CryptoVaultColors.borderSubtle,
          ),
        ),
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: CryptoVaultColors.accentEmerald.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: CryptoVaultColors.accentEmerald.withValues(alpha: 0.45),
                ),
              ),
              child: const Icon(
                Icons.terminal_rounded,
                size: 18,
                color: CryptoVaultColors.accentEmerald,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'CryptoVault Studio',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: CryptoVaultColors.textPrimary,
                      letterSpacing: 0.2,
                    ),
                  ),
                  BlocBuilder<CipherWorkspaceCubit, CipherWorkspaceState>(
                    buildWhen: (prev, curr) =>
                        prev.activeEngine != curr.activeEngine,
                    builder: (context, state) {
                      return Text(
                        state.activeEngine.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CryptoVaultTheme.mono(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: CryptoVaultColors.accentCyan,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              onPressed: () {
                context.read<CipherWorkspaceCubit>().resetWorkspace();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Workspace reset to defaults'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              tooltip: 'Reset Workspace',
              style: IconButton.styleFrom(
                backgroundColor: CryptoVaultColors.surfaceCharcoal,
                side: const BorderSide(color: CryptoVaultColors.borderSubtle),
                shape: const CircleBorder(),
              ),
              icon: const Icon(
                Icons.restart_alt_rounded,
                size: 20,
                color: CryptoVaultColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ControlBarWidget(),
                  SizedBox(height: 12),
                  InputCardWidget(),
                  SizedBox(height: 12),
                  OutputSectionWidget(),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: BlocBuilder<CipherWorkspaceCubit, CipherWorkspaceState>(
        buildWhen: (prev, curr) => prev.cipherType != curr.cipherType,
        builder: (context, state) {
          return Container(
            decoration: const BoxDecoration(
              color: CryptoVaultColors.surfaceCharcoal,
              border: Border(
                top: BorderSide(color: CryptoVaultColors.borderSubtle),
              ),
            ),
            child: NavigationBar(
              selectedIndex: state.cipherType.index,
              onDestinationSelected: (int index) {
                context
                    .read<CipherWorkspaceCubit>()
                    .setCipherType(CipherType.values[index]);
              },
              destinations: const <NavigationDestination>[
                NavigationDestination(
                  icon: Icon(Icons.dialpad_outlined),
                  selectedIcon: Icon(Icons.dialpad_rounded),
                  label: 'Caesar',
                ),
                NavigationDestination(
                  icon: Icon(Icons.key_outlined),
                  selectedIcon: Icon(Icons.key_rounded),
                  label: 'Vigenère',
                ),
                NavigationDestination(
                  icon: Icon(Icons.stacked_line_chart_rounded),
                  selectedIcon: Icon(Icons.show_chart_rounded),
                  label: 'Rail Fence',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
