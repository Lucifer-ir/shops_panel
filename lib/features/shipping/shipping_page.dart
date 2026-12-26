import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/widgets.dart';
import '../../../core/models/shop_models.dart';
import '../../../core/state/shop_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class ShippingPage extends StatefulWidget {
  const ShippingPage({super.key});

  @override
  State<ShippingPage> createState() => _ShippingPageState();
}

class _ShippingPageState extends State<ShippingPage> {
  final _searchController = TextEditingController();
  String _filter = 'همه';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopState>();
    final methods = state.shipping;
    final activeCount = methods.where((m) => m.enabled).length;
    final inactiveCount = methods.length - activeCount;
    final averageCost = methods.isEmpty
        ? 0
        : methods.fold<int>(0, (sum, method) => sum + method.cost) ~/ methods.length;
    final visible = methods.asMap().entries.where((entry) {
      final method = entry.value;
      final matchesFilter = _filter == 'همه' ||
          (_filter == 'فعال' && method.enabled) ||
          (_filter == 'غیرفعال' && !method.enabled);
      final q = _query.toLowerCase();
      final matchesQuery = q.isEmpty ||
          method.name.toLowerCase().contains(q) ||
          method.description.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();

    return PageBody(
      children: [
        PageHeading(
          title: 'روش‌های ارسال',
          subtitle: 'مدیریت سرویس‌های ارسال، هزینه و زمان تحویل',
          action: _AddButton(onTap: () => _editMethod(context)),
        ),
        Row(
          children: [
            Expanded(child: _SummaryCard(label: 'کل روش‌ها', value: methods.length, icon: Icons.local_shipping_outlined, color: AppTheme.primary)),
            const SizedBox(width: 8),
            Expanded(child: _SummaryCard(label: 'فعال', value: activeCount, icon: Icons.check_circle_outline_rounded, color: AppTheme.green)),
            const SizedBox(width: 8),
            Expanded(child: _SummaryCard(label: 'غیرفعال', value: inactiveCount, icon: Icons.pause_circle_outline_rounded, color: AppTheme.orange)),
          ],
        ),
        const SizedBox(height: 9),
        _GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: .09), borderRadius: BorderRadius.circular(11)),
                child: const Icon(Icons.payments_outlined, color: AppTheme.primary, size: 18),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('میانگین هزینه ارسال', style: TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted)),
                    SizedBox(height: 3),
                    Text('بر اساس روش‌های ثبت‌شده', style: TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
                  ],
                ),
              ),
              Text(moneyLabel(averageCost), style: const TextStyle(fontFamily: 'Dana', fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.ink)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              hintText: 'جستجوی نام یا توضیحات روش ارسال',
              hintStyle: const TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted),
              prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary, size: 20),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded, size: 17),
                    ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            style: const TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.ink),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(child: Text('سرویس‌های ارسال', style: TextStyle(fontFamily: 'Dana', fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.ink))),
            Text('${persianDigits(visible.length)} مورد', style: const TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted)),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChip(label: 'همه', selected: _filter == 'همه', onTap: () => setState(() => _filter = 'همه')),
              const SizedBox(width: 7),
              _FilterChip(label: 'فعال', selected: _filter == 'فعال', onTap: () => setState(() => _filter = 'فعال'), color: AppTheme.green),
              const SizedBox(width: 7),
              _FilterChip(label: 'غیرفعال', selected: _filter == 'غیرفعال', onTap: () => setState(() => _filter = 'غیرفعال'), color: AppTheme.orange),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _GlassPanel(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('فهرست روش‌ها', style: TextStyle(fontFamily: 'Dana', fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.ink))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: .08), borderRadius: BorderRadius.circular(8)),
                    child: const Text('بیموکالا', style: TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.primary, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: visible.isEmpty
                    ? const _EmptyState(key: ValueKey('empty'))
                    : Column(
                        key: ValueKey('${_filter}_${_query}_${visible.length}'),
                        children: [
                          for (var i = 0; i < visible.length; i++) ...[
                            _ShippingMethodCard(
                              method: visible[i].value,
                              onToggle: (value) => state.toggleShipping(visible[i].key, value),
                              onEdit: () => _editMethod(context, index: visible[i].key, method: visible[i].value),
                              onDelete: () => _deleteMethod(context, visible[i].key, visible[i].value),
                            ),
                            if (i != visible.length - 1) Divider(height: 1, color: AppTheme.ink.withValues(alpha: .055)),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _InfoBanner(),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => _GlassPanel(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(persianDigits(value), style: const TextStyle(fontFamily: 'Dana', fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.ink, height: 1.1)),
                  const SizedBox(height: 3),
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.add_rounded, size: 17),
        label: const Text('روش جدید', style: TextStyle(fontFamily: 'Dana', fontSize: 9, fontWeight: FontWeight.w700)),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          elevation: 0,
        ),
      );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap, this.color = AppTheme.primary});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 190),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: .12) : Colors.white.withValues(alpha: .58),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: selected ? color.withValues(alpha: .28) : Colors.white.withValues(alpha: .9)),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(11),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[Icon(Icons.check_rounded, size: 12, color: color), const SizedBox(width: 4)],
                  Text(label, style: TextStyle(fontFamily: 'Dana', fontSize: 9, fontWeight: selected ? FontWeight.w800 : FontWeight.w500, color: selected ? color : AppTheme.muted)),
                ],
              ),
            ),
          ),
        ),
      );
}

class _ShippingMethodCard extends StatelessWidget {
  const _ShippingMethodCard({required this.method, required this.onToggle, required this.onEdit, required this.onDelete});
  final ShippingMethod method;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final activeColor = method.enabled ? AppTheme.green : AppTheme.muted;
    final icon = _shippingIcon(method.name);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: AppTheme.primary, size: 21),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(method.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                    const SizedBox(height: 4),
                    Text(method.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 8, height: 1.5, color: AppTheme.muted)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _StatusTag(label: method.enabled ? 'فعال' : 'غیرفعال', color: activeColor),
                        const SizedBox(width: 6),
                        Icon(Icons.schedule_rounded, size: 11, color: AppTheme.muted),
                        const SizedBox(width: 3),
                        Text('${persianDigits(method.days)} روز کاری', style: const TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              PopupMenuButton<String>(
                tooltip: 'عملیات روش ارسال',
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.more_horiz_rounded, color: AppTheme.muted),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 17), SizedBox(width: 8), Text('ویرایش')])),
                  PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline_rounded, size: 17, color: AppTheme.red), SizedBox(width: 8), Text('حذف', style: TextStyle(color: AppTheme.red))])),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _CostBox(
                  label: 'هزینه ارسال',
                  value: moneyLabel(method.cost),
                  icon: Icons.payments_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CostBox(
                  label: 'زمان تحویل',
                  value: '${persianDigits(method.days)} روز',
                  icon: Icons.local_shipping_outlined,
                ),
              ),
              const SizedBox(width: 7),
              Transform.scale(
                scale: .82,
                child: Switch.adaptive(
                  value: method.enabled,
                  onChanged: onToggle,
                  activeTrackColor: AppTheme.green.withValues(alpha: .45),
                  activeThumbColor: AppTheme.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CostBox extends StatelessWidget {
  const _CostBox({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .52), borderRadius: BorderRadius.circular(11), border: Border.all(color: Colors.white.withValues(alpha: .85))),
        child: Row(
          children: [
            Icon(icon, size: 13, color: AppTheme.primary),
            const SizedBox(width: 5),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 7, color: AppTheme.muted)),
                  const SizedBox(height: 2),
                  Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 9, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _StatusTag extends StatelessWidget {
  const _StatusTag({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(7)),
        child: Text(label, style: TextStyle(fontFamily: 'Dana', fontSize: 8, fontWeight: FontWeight.w700, color: color)),
      );
}

class _InfoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _GlassPanel(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, size: 16, color: AppTheme.primary),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                'با غیرفعال کردن یک روش، آن روش از انتخاب‌های جدید خارج می‌شود. سفارش‌های قبلی بدون تغییر باقی می‌مانند.',
                style: TextStyle(fontFamily: 'Dana', fontSize: 8, height: 1.6, color: AppTheme.muted),
              ),
            ),
          ],
        ),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Column(
          children: [
            Icon(Icons.local_shipping_outlined, size: 34, color: AppTheme.muted),
            SizedBox(height: 8),
            Text('روش ارسالی پیدا نشد', style: TextStyle(fontFamily: 'Dana', fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.ink)),
            SizedBox(height: 4),
            Text('فیلتر یا عبارت جستجو را تغییر دهید.', style: TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted)),
          ],
        ),
      );
}

IconData _shippingIcon(String name) {
  final value = name.toLowerCase();
  if (value.contains('پیک')) return Icons.delivery_dining_outlined;
  if (value.contains('تیپاکس')) return Icons.local_shipping_outlined;
  if (value.contains('پست')) return Icons.markunread_mailbox_outlined;
  return Icons.local_shipping_rounded;
}

Future<void> _editMethod(BuildContext context, {int? index, ShippingMethod? method}) async {
  final name = TextEditingController(text: method?.name ?? '');
  final description = TextEditingController(text: method?.description ?? '');
  final cost = TextEditingController(text: method == null ? '' : persianDigits(method.cost));
  final days = TextEditingController(text: method == null ? '۲' : persianDigits(method.days));
  var enabled = method?.enabled ?? true;
  var error = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppTheme.ink.withValues(alpha: .30),
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
              decoration: BoxDecoration(
                color: const Color(0xF5F7FBFF),
                border: Border.all(color: Colors.white.withValues(alpha: .95)),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(4)))),
                      const SizedBox(height: 15),
                      Text(method == null ? 'افزودن روش ارسال' : 'ویرایش روش ارسال', style: const TextStyle(fontFamily: 'Dana', fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                      const SizedBox(height: 12),
                      TextField(controller: name, textDirection: TextDirection.rtl, decoration: const InputDecoration(labelText: 'نام روش ارسال', prefixIcon: Icon(Icons.local_shipping_outlined))),
                      const SizedBox(height: 9),
                      TextField(controller: description, textDirection: TextDirection.rtl, decoration: const InputDecoration(labelText: 'توضیحات و محدوده سرویس', prefixIcon: Icon(Icons.notes_rounded))),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: cost,
                              keyboardType: TextInputType.number,
                              textDirection: TextDirection.ltr,
                              decoration: InputDecoration(labelText: 'هزینه (تومان)', prefixIcon: const Icon(Icons.payments_outlined), errorText: error && _parseNumber(cost.text) == null ? 'مبلغ معتبر نیست' : null),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: TextField(
                              controller: days,
                              keyboardType: TextInputType.number,
                              textDirection: TextDirection.ltr,
                              decoration: InputDecoration(labelText: 'زمان (روز کاری)', prefixIcon: const Icon(Icons.schedule_rounded), errorText: error && _parseNumber(days.text) == null ? 'زمان معتبر نیست' : null),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        value: enabled,
                        onChanged: (value) => setSheetState(() => enabled = value),
                        title: const Text('فعال‌سازی روش ارسال', style: TextStyle(fontFamily: 'Dana', fontSize: 10, fontWeight: FontWeight.w700)),
                        subtitle: const Text('روش فعال در فرایندهای جدید قابل انتخاب خواهد بود.', style: TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('انصراف', style: TextStyle(fontFamily: 'Dana')))),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () {
                                final parsedCost = _parseNumber(cost.text);
                                final parsedDays = _parseNumber(days.text);
                                if (name.text.trim().isEmpty || parsedCost == null || parsedCost < 0 || parsedDays == null || parsedDays < 1) {
                                  setSheetState(() => error = true);
                                  return;
                                }
                                final shipping = ShippingMethod(
                                  name: name.text.trim(),
                                  description: description.text.trim(),
                                  cost: parsedCost,
                                  days: parsedDays,
                                  enabled: enabled,
                                );
                                final shop = context.read<ShopState>();
                                if (index == null) {
                                  shop.addShipping(shipping);
                                } else {
                                  shop.updateShipping(index, shipping);
                                }
                                Navigator.pop(sheetContext);
                              },
                              icon: const Icon(Icons.check_rounded, size: 17),
                              label: Text(method == null ? 'ذخیره روش' : 'ثبت تغییرات', style: const TextStyle(fontFamily: 'Dana', fontSize: 10)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  name.dispose();
  description.dispose();
  cost.dispose();
  days.dispose();
}

Future<void> _deleteMethod(BuildContext context, int index, ShippingMethod method) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('حذف روش ارسال', style: TextStyle(fontFamily: 'Dana', fontWeight: FontWeight.w800, fontSize: 15)),
      content: Text('روش «${method.name}» حذف شود؟', style: const TextStyle(fontFamily: 'Dana', fontSize: 11)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('انصراف', style: TextStyle(fontFamily: 'Dana'))),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppTheme.red),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('حذف', style: TextStyle(fontFamily: 'Dana')),
        ),
      ],
    ),
  );
  if (confirmed == true && context.mounted) {
    context.read<ShopState>().deleteShipping(index);
  }
}

int? _parseNumber(String value) {
  final normalized = value
      .replaceAll('۰', '0').replaceAll('۱', '1').replaceAll('۲', '2')
      .replaceAll('۳', '3').replaceAll('۴', '4').replaceAll('۵', '5')
      .replaceAll('۶', '6').replaceAll('۷', '7').replaceAll('۸', '8')
      .replaceAll('۹', '9').replaceAll(',', '').replaceAll('٬', '').trim();
  return int.tryParse(normalized);
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child, this.padding = const EdgeInsets.all(12)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .66),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white.withValues(alpha: .84), const Color(0xFFEAF4FA).withValues(alpha: .58)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: .94)),
              boxShadow: [BoxShadow(color: AppTheme.ink.withValues(alpha: .03), blurRadius: 16, offset: const Offset(0, 4))],
            ),
            child: child,
          ),
        ),
      );
}
