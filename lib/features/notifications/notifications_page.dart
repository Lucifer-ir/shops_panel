import 'dart:ui';

import 'package:flutter/material.dart';

import '../../shared/widgets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  String _filter = 'همه';
  late final List<_Notice> _items = [
    _Notice(title: 'سفارش جدید ثبت شد', body: 'سفارش SH-2058 توسط نگار محمدی ثبت شده و در انتظار تأیید شماست.', time: '۱۰ دقیقه پیش', type: _NoticeType.order),
    _Notice(title: 'موجودی رو به اتمام', body: 'موجودی قمقمه استیل به ۴ عدد رسیده است.', time: '۱ ساعت پیش', type: _NoticeType.inventory),
    _Notice(title: 'سفارش تحویل داده شد', body: 'سفارش SH-2055 با موفقیت به مشتری تحویل داده شد.', time: 'امروز، ۰۹:۲۰', type: _NoticeType.success, read: true),
    _Notice(title: 'به پنل بیموکالا خوش آمدید', body: 'از این بخش می‌توانید رویدادها و تغییرات مهم فروشگاه را دنبال کنید.', time: 'دیروز', type: _NoticeType.info, read: true),
  ];

  int get _unread => _items.where((item) => !item.read).length;

  @override
  Widget build(BuildContext context) {
    final visible = _items.where((item) => _filter == 'همه' || (_filter == 'خوانده نشده' && !item.read) || (_filter == 'خوانده شده' && item.read)).toList();
    return PageBody(
      children: [
        PageHeading(
          title: 'اعلان‌ها',
          subtitle: 'رویدادها و اتفاق‌های مهم فروشگاه',
          action: TextButton.icon(
            onPressed: _unread == 0 ? null : () => setState(() { for (final item in _items) { item.read = true; } }),
            icon: const Icon(Icons.done_all_rounded, size: 16),
            label: const Text('خواندن همه', style: TextStyle(fontFamily: 'Dana', fontSize: 9)),
          ),
        ),
        Row(
          children: [
            Expanded(child: _Metric(label: 'همه اعلان‌ها', value: _items.length, icon: Icons.notifications_active_outlined, color: AppTheme.primary)),
            const SizedBox(width: 8),
            Expanded(child: _Metric(label: 'خوانده نشده', value: _unread, icon: Icons.mark_email_unread_outlined, color: AppTheme.orange)),
          ],
        ),
        const SizedBox(height: 13),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final label in ['همه', 'خوانده نشده', 'خوانده شده']) ...[
                _Filter(label: label, selected: _filter == label, onTap: () => setState(() => _filter = label)),
                const SizedBox(width: 7),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        SectionCard(
          title: 'آخرین اعلان‌ها',
          trailing: Text('${persianDigits(visible.length)} مورد', style: const TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted)),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: visible.isEmpty
                ? const _Empty(key: ValueKey('empty'))
                : Column(
                    key: ValueKey('$_filter-${visible.length}-$_unread'),
                    children: [
                      for (var i = 0; i < visible.length; i++) ...[
                        _NoticeTile(
                          notice: visible[i],
                          onTap: () => setState(() => visible[i].read = true),
                        ),
                        if (i != visible.length - 1) Divider(height: 1, color: AppTheme.ink.withValues(alpha: .06)),
                      ],
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 10),
        const _Hint(),
      ],
    );
  }
}

enum _NoticeType { order, inventory, success, info }

class _Notice {
  _Notice({required this.title, required this.body, required this.time, required this.type, this.read = false});
  final String title;
  final String body;
  final String time;
  final _NoticeType type;
  bool read;
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({required this.notice, required this.onTap});
  final _Notice notice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (notice.type) {
      _NoticeType.order => AppTheme.primary,
      _NoticeType.inventory => AppTheme.orange,
      _NoticeType.success => AppTheme.green,
      _NoticeType.info => const Color(0xFF8A6BE8),
    };
    final icon = switch (notice.type) {
      _NoticeType.order => Icons.shopping_bag_outlined,
      _NoticeType.inventory => Icons.inventory_2_outlined,
      _NoticeType.success => Icons.task_alt_rounded,
      _NoticeType.info => Icons.campaign_outlined,
    };
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(notice.title, style: TextStyle(fontFamily: 'Dana', fontSize: 10, fontWeight: notice.read ? FontWeight.w600 : FontWeight.w800, color: AppTheme.ink))),
                        if (!notice.read) Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(notice.body, style: const TextStyle(fontFamily: 'Dana', fontSize: 9, height: 1.65, color: AppTheme.muted)),
                    const SizedBox(height: 6),
                    Text(notice.time, style: const TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => SectionCard(
        child: Row(
          children: [
            Icon(icon, color: color, size: 19),
            const SizedBox(width: 8),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(persianDigits(value), style: const TextStyle(fontFamily: 'Dana', fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.ink)),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
            ])),
          ],
        ),
      );
}

class _Filter extends StatelessWidget {
  const _Filter({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(color: selected ? AppTheme.primary.withValues(alpha: .12) : Colors.white.withValues(alpha: .6), borderRadius: BorderRadius.circular(11), border: Border.all(color: selected ? AppTheme.primary.withValues(alpha: .25) : Colors.white)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            child: Text(label, style: TextStyle(fontFamily: 'Dana', fontSize: 9, color: selected ? AppTheme.primary : AppTheme.muted, fontWeight: selected ? FontWeight.w800 : FontWeight.w500)),
          ),
        ),
      );
}

class _Empty extends StatelessWidget {
  const _Empty({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Column(children: [
          Icon(Icons.notifications_off_outlined, size: 34, color: AppTheme.muted),
          SizedBox(height: 8),
          Text('اعلانی در این بخش وجود ندارد', style: TextStyle(fontFamily: 'Dana', fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.ink)),
        ]),
      );
}

class _Hint extends StatelessWidget {
  const _Hint();
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .58), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white.withValues(alpha: .9))),
            child: const Row(children: [
              Icon(Icons.info_outline_rounded, color: AppTheme.primary, size: 16),
              SizedBox(width: 7),
              Expanded(child: Text('اعلان‌های این نسخه نمایشی هستند و هنوز از سرور دریافت نمی‌شوند.', style: TextStyle(fontFamily: 'Dana', fontSize: 8, height: 1.6, color: AppTheme.muted))),
            ]),
          ),
        ),
      );
}
