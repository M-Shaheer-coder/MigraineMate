
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'screens/auth/auth_gate.dart';

class MigraineMateApp extends StatefulWidget {
  const MigraineMateApp({super.key});

  @override
  State<MigraineMateApp> createState() => _MigraineMateAppState();
}

class _MigraineMateAppState extends State<MigraineMateApp> {
  @override
  void initState() {
    super.initState();
    ThemeController.load();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeController.comfortMode,
      builder: (context, comfortMode, child) {
        return MaterialApp(
          title: 'MigraineMate',
          debugShowCheckedModeBanner: false,
          theme: comfortMode ? AppTheme.comfort : AppTheme.dark,
          home: const AuthGate(),
        );
      },
    );
  }
}
