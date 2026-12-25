import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/shell/app_shell.dart';

class ShopsPanelApp extends StatelessWidget {
  const ShopsPanelApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'پنل مدیریت فروشگاه',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: const Directionality(textDirection: TextDirection.rtl, child: AppShell()),
  );
}
