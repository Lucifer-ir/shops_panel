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
        builder: (context, child) {
          final inheritedTheme = Theme.of(context);
          final appTheme = inheritedTheme.copyWith(
            textTheme: inheritedTheme.textTheme.apply(fontFamily: 'Dana'),
            primaryTextTheme:
                inheritedTheme.primaryTextTheme.apply(fontFamily: 'Dana'),
          );
          return Theme(
            data: appTheme,
            child: DefaultTextStyle(
              style: const TextStyle(
                fontFamily: 'Dana',
                package: null,
              ),
              child: child ?? const SizedBox.shrink(),
            ),
          );
        },
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: AppShell(),
        ),
      );
}
