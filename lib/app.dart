import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/login_page.dart';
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
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: const TextScaler.linear(1.08)),
          child: Theme(
            data: theme,
            child: DefaultTextStyle(
              style: theme.textTheme.bodyMedium!.copyWith(fontFamily: 'Dana'),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: _AppEntryFlow(),
      ),
    );
  }
}

class _AppEntryFlow extends StatefulWidget {
  const _AppEntryFlow();

  @override
  State<_AppEntryFlow> createState() => _AppEntryFlowState();
}

class _AppEntryFlowState extends State<_AppEntryFlow> {
  bool _checking = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    // The splash is now rendered inside MaterialApp, so theme, fonts,
    // Directionality and MediaQuery are ready from the very first frame.
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _loggedIn = prefs.getBool('bimokala_logged_in') ?? false;
      _checking = false;
    });
  }

  Future<void> _login() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('bimokala_logged_in', true);
    if (mounted) setState(() => _loggedIn = true);
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: _checking
            ? const _BrandSplash(key: ValueKey('splash'))
            : _loggedIn
                ? const AppShell(key: ValueKey('shell'))
                : LoginPage(key: const ValueKey('login'), onLogin: _login),
      );
}

class _BrandSplash extends StatefulWidget {
  const _BrandSplash({super.key});

  @override
  State<_BrandSplash> createState() => _BrandSplashState();
}

class _BrandSplashState extends State<_BrandSplash> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        key: const ValueKey('brand-splash-scaffold'),
        backgroundColor: AppTheme.canvas,
        body: Stack(
          children: [
            Positioned(top: -100, right: -80, child: _SplashGlow(color: AppTheme.primary.withValues(alpha: .10))),
            Positioned(bottom: -110, left: -80, child: _SplashGlow(color: const Color(0xFF8ABFD9).withValues(alpha: .13))),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RotationTransition(
                    turns: Tween<double>(begin: -.035, end: .035).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine)),
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .78),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: Colors.white, width: 1.6),
                        boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: .11), blurRadius: 28, offset: const Offset(0, 9))],
                      ),
                      child: const Icon(Icons.storefront_rounded, color: AppTheme.primary, size: 40),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('بیموکالا', style: TextStyle(fontFamily: 'Dana', fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.ink)),
                  const SizedBox(height: 6),
                  const Text('پنل مدیریت فروشگاه', style: TextStyle(fontFamily: 'Dana', fontSize: 12, color: AppTheme.muted)),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 104,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) => ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: .25 + (_controller.value * .7),
                          minHeight: 3,
                          backgroundColor: const Color(0xFFDCE8F0),
                          color: AppTheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _SplashGlow extends StatelessWidget {
  const _SplashGlow({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: 250,
          height: 250,
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 90, spreadRadius: 24)]),
        ),
      );
}
