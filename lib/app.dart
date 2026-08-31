/// Cotton Trader — MaterialApp configuration.
///
/// Sets up Material 3 theme, router, and global app settings.
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/routing/app_router.dart';

/// Root widget of the Cotton Trader application.
class CottonTraderApp extends StatelessWidget {
  const CottonTraderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Cotton Trader',
      debugShowCheckedModeBanner: false,

      // Theme
      theme: lightTheme(),
      darkTheme: darkTheme(),
      themeMode: ThemeMode.system,

      // Routing
      routerConfig: appRouter,
    );
  }
}
