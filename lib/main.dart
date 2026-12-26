import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/state/shop_state.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _StartupGate());
}

class _StartupGate extends StatefulWidget {
  const _StartupGate();

  @override
  State<_StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<_StartupGate> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _prepareApp();
  }

  Future<void> _prepareApp() async {
    // Keep the branded first frame visible while Flutter lays out the app.
    await Future<void>.delayed(const Duration(milliseconds: 850));
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: _ready
            ? ChangeNotifierProvider(
                key: const ValueKey('main-app'),
                create: (_) => ShopState(),
                child: const ShopsPanelApp(),
              )
            : const _BrandLoading(key: ValueKey('startup')),
      );
}

class _BrandLoading extends StatelessWidget {
  const _BrandLoading({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: AppTheme.canvas,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LoadingMark(),
              SizedBox(height: 17),
              Text('بیموکالا', style: TextStyle(fontFamily: 'Dana', fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.ink)),
              SizedBox(height: 5),
              Text('پنل مدیریت فروشگاه', style: TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted)),
              SizedBox(height: 22),
              SizedBox(width: 92, child: LinearProgressIndicator(minHeight: 3, borderRadius: BorderRadius.all(Radius.circular(5)), backgroundColor: Color(0xFFDCE8F0), color: AppTheme.primary)),
            ],
          ),
        ),
      );
}

class _LoadingMark extends StatefulWidget {
  const _LoadingMark();

  @override
  State<_LoadingMark> createState() => _LoadingMarkState();
}

class _LoadingMarkState extends State<_LoadingMark> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
        turns: _controller,
        child: Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .8),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: .10), blurRadius: 24, offset: const Offset(0, 7))],
          ),
          child: const Icon(Icons.storefront_rounded, color: AppTheme.primary, size: 34),
        ),
      );
}
