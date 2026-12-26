import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLogin});

  final Future<void> Function() onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _loading = false;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_phone.text.trim().isEmpty || _password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('شماره موبایل و رمز عبور را وارد کنید.')),
      );
      return;
    }
    setState(() => _loading = true);
    await widget.onLogin();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppTheme.canvas,
        body: Stack(
          children: [
            Positioned(top: -100, right: -75, child: _Glow(color: AppTheme.primary.withValues(alpha: .13), size: 260)),
            Positioned(bottom: -110, left: -85, child: _Glow(color: const Color(0xFF8ABFD9).withValues(alpha: .16), size: 280)),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(28),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                              child: Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .72),
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(color: Colors.white, width: 1.5),
                                  boxShadow: [BoxShadow(color: AppTheme.primary.withValues(alpha: .10), blurRadius: 28, offset: const Offset(0, 9))],
                                ),
                                child: const Icon(Icons.storefront_rounded, color: AppTheme.primary, size: 43),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text('بیموکالا', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Dana', fontSize: 25, fontWeight: FontWeight.w900, color: AppTheme.ink)),
                        const SizedBox(height: 5),
                        const Text('به پنل مدیریت فروشگاه خوش آمدید', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Dana', fontSize: 12, color: AppTheme.muted)),
                        const SizedBox(height: 34),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                            child: Container(
                              padding: const EdgeInsets.all(21),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .69),
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(color: Colors.white.withValues(alpha: .95)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text('ورود به حساب کاربری', style: TextStyle(fontFamily: 'Dana', fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                                  const SizedBox(height: 7),
                                  const Text('برای ادامه، اطلاعات حساب خود را وارد کنید.', style: TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted)),
                                  const SizedBox(height: 22),
                                  const _FieldLabel('شماره موبایل'),
                                  const SizedBox(height: 7),
                                  TextField(
                                    controller: _phone,
                                    keyboardType: TextInputType.phone,
                                    textDirection: TextDirection.ltr,
                                    textAlign: TextAlign.right,
                                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹+]'))],
                                    decoration: const InputDecoration(
                                      hintText: '۰۹۱۲۱۲۳۴۵۶۷',
                                      prefixIcon: Icon(Icons.phone_iphone_rounded, size: 19),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const _FieldLabel('رمز عبور'),
                                  const SizedBox(height: 7),
                                  TextField(
                                    controller: _password,
                                    obscureText: _hidePassword,
                                    decoration: InputDecoration(
                                      hintText: 'رمز عبور خود را وارد کنید',
                                      prefixIcon: const Icon(Icons.lock_outline_rounded, size: 19),
                                      suffixIcon: IconButton(
                                        onPressed: () => setState(() => _hidePassword = !_hidePassword),
                                        icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 19),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  SizedBox(
                                    height: 50,
                                    child: FilledButton(
                                      onPressed: _loading ? null : _submit,
                                      style: FilledButton.styleFrom(
                                        elevation: 0,
                                        backgroundColor: AppTheme.primary,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                      ),
                                      child: _loading
                                          ? const SizedBox(width: 21, height: 21, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                          : const Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text('ورود به پنل', style: TextStyle(fontFamily: 'Dana', fontSize: 12, fontWeight: FontWeight.w800)),
                                                SizedBox(width: 8),
                                                Icon(Icons.arrow_back_rounded, size: 18),
                                              ],
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 17),
                        const Text('BIMOKALA • SELLER PANEL', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Dana', fontSize: 9, letterSpacing: 1.2, color: AppTheme.muted)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Text(label, style: const TextStyle(fontFamily: 'Dana', fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.ink));
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 90, spreadRadius: 25)]),
        ),
      );
}
