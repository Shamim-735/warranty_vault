import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'logic/vault_controller.dart';
import 'ui/app_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  runApp(const WarrantyVaultApp());
}

class WarrantyVaultApp extends StatefulWidget {
  const WarrantyVaultApp({super.key});

  @override
  State<WarrantyVaultApp> createState() => _WarrantyVaultAppState();
}

class _WarrantyVaultAppState extends State<WarrantyVaultApp> {
  final VaultController _controller = VaultController();

  @override
  void initState() {
    super.initState();
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final prefs = _controller.preferences;
        return MaterialApp(
          title: 'WarrantyVault',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(prefs.accentTheme),
          darkTheme: AppTheme.darkTheme(prefs.accentTheme),
          themeMode: prefs.themeMode.flutterThemeMode,
          themeAnimationDuration: const Duration(milliseconds: 300),
          themeAnimationCurve: Curves.easeOutCubic,
          home: AppShell(controller: _controller),
        );
      },
    );
  }
}
