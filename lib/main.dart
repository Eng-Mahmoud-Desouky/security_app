import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/cipher_workspace/presentation/cubit/cipher_workspace_cubit.dart';
import 'features/cipher_workspace/presentation/pages/cipher_workspace_page.dart';
import 'features/cipher_workspace/presentation/theme/crypto_vault_theme.dart';

typedef CryptoVaultApp = MultiDomainCipherApp;

void main() {
  runApp(const MultiDomainCipherApp());
}

class MultiDomainCipherApp extends StatelessWidget {
  const MultiDomainCipherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CipherWorkspaceCubit>(
      create: (_) => CipherWorkspaceCubit(),
      child: MaterialApp(
        title: 'CryptoVault Studio',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        theme: CryptoVaultTheme.darkTheme,
        darkTheme: CryptoVaultTheme.darkTheme,
        home: const CipherWorkspacePage(),
      ),
    );
  }
}
