import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/shell/app_shell.dart';

class ShopsPanelApp extends StatelessWidget {
  const ShopsPanelApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.light;
    return MaterialApp(
      title: 'بیموکالا | Bimokala',
      debugShowCheckedModeBanner: false,
      theme: theme,
      builder: (context, child) => Theme(
        data: theme,
        child: DefaultTextStyle(
          style: theme.textTheme.bodyMedium!.copyWith(fontFamily: 'Dana'),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: AppShell(),
      ),
    );
  }
}
