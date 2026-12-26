import 'dart:ui';

import 'package:flutter/material.dart';

import '../../shared/widgets.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _name = TextEditingController(text: 'مدیر فروشگاه');
  final _phone = TextEditingController(text: '۰۹۱۲۱۲۳۴۵۶۷');
  final _email = TextEditingController(text: 'admin@bimokala.com');
  final _store = TextEditingController(text: 'بیموکالا');
  final _sellerId = TextEditingController(text: 'SH-SELLER-001');
  final _address = TextEditingController(text: 'تهران، ایران');
  bool _editing = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _store.dispose();
    _sellerId.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageBody(
        children: [
          PageHeading(
            title: 'حساب کاربری و تنظیمات',
            subtitle: 'مدیریت پروفایل مدیر و اطلاعات فروشگاه',
            action: _EditAction(editing: _editing, onTap: () {
              if (_editing) {
                setState(() => _editing = false);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تغییرات در این نسخه نمایشی ذخیره شد.', style: TextStyle(fontFamily: 'Dana'))));
              } else {
                setState(() => _editing = true);
              }
            }),
          ),
          _ProfileHero(name: _name.text),
          const SizedBox(height: 12),
          SectionCard(
            title: 'اطلاعات حساب کاربری',
            trailing: _editing ? const _EditBadge() : null,
            child: Column(
              children: [
                _ProfileField(label: 'نام و نام خانوادگی', controller: _name, icon: Icons.person_outline_rounded, editing: _editing),
                _ProfileField(label: 'شماره موبایل', controller: _phone, icon: Icons.phone_iphone_rounded, editing: _editing, keyboard: TextInputType.phone),
                _ProfileField(label: 'ایمیل', controller: _email, icon: Icons.mail_outline_rounded, editing: _editing, keyboard: TextInputType.emailAddress),
                if (!_editing)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => _showPasswordDialog(context),
                        icon: const Icon(Icons.lock_reset_rounded, size: 16),
                        label: const Text('تغییر رمز عبور', style: TextStyle(fontFamily: 'Dana', fontSize: 9)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 11),
          SectionCard(
            title: 'اطلاعات فروشگاه',
            child: Column(
              children: [
                _ProfileField(label: 'نام فروشگاه', controller: _store, icon: Icons.storefront_outlined, editing: _editing),
                _ProfileField(label: 'شناسه فروشنده', controller: _sellerId, icon: Icons.badge_outlined, editing: false),
                _ProfileField(label: 'نشانی فروشگاه', controller: _address, icon: Icons.location_on_outlined, editing: _editing),
              ],
            ),
          ),
          const SizedBox(height: 11),
          SectionCard(
            title: 'امنیت و نشست‌ها',
            child: Column(
              children: const [
                _SettingRow(icon: Icons.verified_user_outlined, title: 'وضعیت حساب', subtitle: 'حساب فروشنده فعال است', trailing: _ActiveBadge()),
                Divider(height: 18, color: AppTheme.border),
                _SettingRow(icon: Icons.phonelink_lock_rounded, title: 'ورود دو مرحله‌ای', subtitle: 'برای افزایش امنیت حساب', trailing: Text('به‌زودی', style: TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted))),
              ],
            ),
          ),
          const SizedBox(height: 11),
          SectionCard(
            title: 'اتصال به سامانه',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(AppConfig.isApiConfigured ? Icons.cloud_done_rounded : Icons.cloud_off_rounded, color: AppConfig.isApiConfigured ? AppTheme.green : AppTheme.orange, size: 19),
                  const SizedBox(width: 8),
                  Expanded(child: Text(AppConfig.isApiConfigured ? 'آدرس API تنظیم شده' : 'API هنوز پیکربندی نشده', style: const TextStyle(fontFamily: 'Dana', fontWeight: FontWeight.w700, fontSize: 10, color: AppTheme.ink))),
                  _ActiveBadge(label: AppConfig.isApiConfigured ? 'متصل' : 'آفلاین', active: AppConfig.isApiConfigured),
                ]),
                const SizedBox(height: 8),
                SelectableText(AppConfig.isApiConfigured ? AppConfig.apiBaseUrl : 'برای اتصال داده‌های واقعی، مقدار API_BASE_URL را هنگام build تنظیم کنید.', style: const TextStyle(fontFamily: 'Dana', color: AppTheme.muted, fontSize: 8, height: 1.6)),
              ],
            ),
          ),
          const SizedBox(height: 11),
          SectionCard(
            title: 'درباره بیموکالا',
            child: Row(
              children: [
                const Icon(Icons.storefront_rounded, color: AppTheme.primary, size: 25),
                const SizedBox(width: 9),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('بیموکالا | Bimokala', style: TextStyle(fontFamily: 'Dana', fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                  const SizedBox(height: 3),
                  Text('پنل مدیریت فروشگاه • نسخه ${AppConfig.fullVersion}', style: const TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
                ])),
              ],
            ),
          ),
        ],
      );

  Future<void> _showPasswordDialog(BuildContext context) async {
    final oldPassword = TextEditingController();
    final newPassword = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('تغییر رمز عبور', style: TextStyle(fontFamily: 'Dana', fontSize: 15, fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: oldPassword, obscureText: _obscure, decoration: const InputDecoration(labelText: 'رمز فعلی')),
              const SizedBox(height: 9),
              TextField(controller: newPassword, obscureText: _obscure, decoration: const InputDecoration(labelText: 'رمز جدید')),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setDialogState(() => _obscure = !_obscure),
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 15),
                  label: Text(_obscure ? 'نمایش رمز' : 'مخفی کردن رمز', style: const TextStyle(fontFamily: 'Dana', fontSize: 8)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('انصراف', style: TextStyle(fontFamily: 'Dana'))),
            FilledButton(onPressed: () {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تغییر رمز در این نسخه به سرویس احراز هویت متصل نیست.', style: TextStyle(fontFamily: 'Dana'))));
            }, child: const Text('ثبت', style: TextStyle(fontFamily: 'Dana'))),
          ],
        ),
      ),
    );
    oldPassword.dispose();
    newPassword.dispose();
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: AlignmentDirectional.topStart, end: AlignmentDirectional.bottomEnd, colors: [AppTheme.primary.withValues(alpha: .13), Colors.white.withValues(alpha: .76)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: .95)),
            ),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .8), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                child: const Icon(Icons.person_rounded, color: AppTheme.primary, size: 29),
              ),
              const SizedBox(width: 11),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name.isEmpty ? 'مدیر فروشگاه' : name, style: const TextStyle(fontFamily: 'Dana', fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                const SizedBox(height: 3),
                const Text('مدیر اصلی • بیموکالا', style: TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted)),
                const SizedBox(height: 6),
                const _ActiveBadge(),
              ])),
              const Icon(Icons.verified_rounded, color: AppTheme.primary, size: 21),
            ]),
          ),
        ),
      );
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({required this.label, required this.controller, required this.icon, required this.editing, this.keyboard});
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final bool editing;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Icon(icon, size: 16, color: AppTheme.muted),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted))),
          const SizedBox(width: 8),
          if (editing)
            SizedBox(width: 175, child: TextField(controller: controller, keyboardType: keyboard, textAlign: TextAlign.end, style: const TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.ink), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8))))
          else
            Flexible(child: Text(controller.text, textAlign: TextAlign.end, style: const TextStyle(fontFamily: 'Dana', fontSize: 9, fontWeight: FontWeight.w700, color: AppTheme.ink))),
        ]),
      );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.icon, required this.title, required this.subtitle, required this.trailing});
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: AppTheme.primary, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontFamily: 'Dana', fontSize: 9, fontWeight: FontWeight.w700, color: AppTheme.ink)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
        ])),
        trailing,
      ]);
}

class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge({this.label = 'فعال', this.active = true});
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: (active ? AppTheme.green : AppTheme.orange).withValues(alpha: .10), borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: TextStyle(fontFamily: 'Dana', fontSize: 8, fontWeight: FontWeight.w700, color: active ? AppTheme.green : AppTheme.orange)),
      );
}

class _EditBadge extends StatelessWidget {
  const _EditBadge();
  @override
  Widget build(BuildContext context) => const Text('حالت ویرایش', style: TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.primary, fontWeight: FontWeight.w700));
}

class _EditAction extends StatelessWidget {
  const _EditAction({required this.editing, required this.onTap});
  final bool editing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onTap,
        icon: Icon(editing ? Icons.check_rounded : Icons.edit_outlined, size: 15),
        label: Text(editing ? 'ذخیره' : 'ویرایش', style: const TextStyle(fontFamily: 'Dana', fontSize: 9)),
        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      );
}
