import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/widgets.dart';
import '../../../core/models/shop_models.dart';
import '../../../core/state/shop_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final _searchController = TextEditingController();
  String _filter = 'همه';
  String _query = '';

  static const _filters = [
    'همه',
    'در انتظار تأیید',
    'در حال پردازش',
    'ارسال شده',
    'تحویل شده',
    'لغو شده',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopState>();
    final allOrders = state.orders;
    final orders = allOrders.where((order) {
      final matchesStatus = _filter == 'همه' || _statusLabel(order.status) == _filter;
      final normalizedQuery = _query.toLowerCase();
      final matchesSearch = normalizedQuery.isEmpty ||
          order.id.toLowerCase().contains(normalizedQuery) ||
          order.customer.toLowerCase().contains(normalizedQuery) ||
          order.shipping.toLowerCase().contains(normalizedQuery);
      return matchesStatus && matchesSearch;
    }).toList();

    final pending = allOrders.where((o) => o.status == OrderStatus.pending).length;
    final processing = allOrders.where((o) => o.status == OrderStatus.processing).length;
    final shipped = allOrders.where((o) => o.status == OrderStatus.shipped).length;
    final delivered = allOrders.where((o) => o.status == OrderStatus.delivered).length;

    return PageBody(
      children: [
        PageHeading(
          title: 'مدیریت سفارش‌ها',
          subtitle: 'پیگیری، آماده‌سازی و مدیریت ارسال سفارش‌ها',
          action: _HeaderCount(count: allOrders.length),
        ),
        Row(
          children: [
            Expanded(child: _SummaryCard(label: 'در انتظار تأیید', value: pending, icon: Icons.hourglass_top_rounded, color: AppTheme.orange)),
            const SizedBox(width: 8),
            Expanded(child: _SummaryCard(label: 'در حال پردازش', value: processing, icon: Icons.autorenew_rounded, color: AppTheme.primary)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _SummaryCard(label: 'ارسال شده', value: shipped, icon: Icons.local_shipping_outlined, color: const Color(0xFF8A6BE8))),
            const SizedBox(width: 8),
            Expanded(child: _SummaryCard(label: 'تحویل شده', value: delivered, icon: Icons.check_circle_outline_rounded, color: AppTheme.green)),
          ],
        ),
        const SizedBox(height: 13),
        _GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value.trim()),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'جستجوی شماره سفارش، نام مشتری یا ارسال',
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
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
            ),
            style: const TextStyle(fontFamily: 'Dana', fontSize: 11, color: AppTheme.ink),
          ),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            const Expanded(
              child: Text('وضعیت سفارش', style: TextStyle(fontFamily: 'Dana', fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.ink)),
            ),
            Text('${persianDigits(orders.length)} سفارش', style: const TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted)),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 37,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 7),
            itemBuilder: (context, index) {
              final label = _filters[index];
              return _StatusFilter(
                label: label,
                selected: _filter == label,
                onTap: () => setState(() => _filter = label),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        _GlassPanel(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('فهرست سفارش‌ها', style: TextStyle(fontFamily: 'Dana', fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: .08), borderRadius: BorderRadius.circular(9)),
                    child: Text('بیموکالا', style: const TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.primary, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: orders.isEmpty
                    ? const _EmptyOrders(key: ValueKey('empty'))
                    : Column(
                        key: ValueKey('${_filter}_${_query}_${orders.length}'),
                        children: [
                          for (var index = 0; index < orders.length; index++) ...[
                            _OrderCard(
                              order: orders[index],
                              onTap: () => _showOrderDetails(context, orders[index]),
                            ),
                            if (index != orders.length - 1)
                              Divider(height: 1, color: AppTheme.ink.withValues(alpha: .055)),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderCount extends StatelessWidget {
  const _HeaderCount({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.primary.withValues(alpha: .09),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: Colors.white.withValues(alpha: .9)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_rounded, color: AppTheme.primary, size: 16),
            const SizedBox(width: 5),
            Text(persianDigits(count), style: const TextStyle(fontFamily: 'Dana', color: AppTheme.primary, fontWeight: FontWeight.w800, fontSize: 12)),
          ],
        ),
      );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value, required this.icon, required this.color});

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => _GlassPanel(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, size: 17, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(persianDigits(value), style: const TextStyle(fontFamily: 'Dana', fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.ink, height: 1.1)),
                  const SizedBox(height: 3),
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withValues(alpha: .12) : Colors.white.withValues(alpha: .58),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppTheme.primary.withValues(alpha: .25) : Colors.white.withValues(alpha: .9)),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    const Icon(Icons.check_rounded, size: 13, color: AppTheme.primary),
                    const SizedBox(width: 4),
                  ],
                  Text(label, style: TextStyle(fontFamily: 'Dana', fontSize: 9, fontWeight: selected ? FontWeight.w800 : FontWeight.w500, color: selected ? AppTheme.primary : AppTheme.muted)),
                ],
              ),
            ),
          ),
        ),
      );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final ShopOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(order.status);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: .09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.receipt_long_outlined, color: AppTheme.primary, size: 20),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(order.id, style: const TextStyle(fontFamily: 'Dana', fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                        ),
                        StatusPill(label: _statusLabel(order.status), color: color),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(order.customer, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.ink)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 9,
                      runSpacing: 3,
                      children: [
                        _Meta(icon: Icons.shopping_bag_outlined, text: '${persianDigits(order.items)} قلم'),
                        _Meta(icon: Icons.local_shipping_outlined, text: order.shipping),
                        _Meta(icon: Icons.calendar_today_outlined, text: order.date),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(moneyLabel(order.total), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                        ),
                        const Icon(Icons.arrow_back_ios_new_rounded, size: 12, color: AppTheme.muted),
                      ],
                    ),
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

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: AppTheme.muted),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted)),
        ],
      );
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 36, color: AppTheme.primary.withValues(alpha: .65)),
            const SizedBox(height: 9),
            const Text('سفارشی پیدا نشد', style: TextStyle(fontFamily: 'Dana', fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.ink)),
            const SizedBox(height: 4),
            const Text('جستجو یا فیلتر انتخاب‌شده را تغییر دهید.', style: TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted)),
          ],
        ),
      );
}

String _statusLabel(OrderStatus status) => switch (status) {
      OrderStatus.pending => 'در انتظار تأیید',
      OrderStatus.processing => 'در حال پردازش',
      OrderStatus.shipped => 'ارسال شده',
      OrderStatus.delivered => 'تحویل شده',
      OrderStatus.cancelled => 'لغو شده',
    };

Color _statusColor(OrderStatus status) => switch (status) {
      OrderStatus.pending => AppTheme.orange,
      OrderStatus.processing => AppTheme.primary,
      OrderStatus.shipped => const Color(0xFF8A6BE8),
      OrderStatus.delivered => AppTheme.green,
      OrderStatus.cancelled => AppTheme.red,
    };

Future<void> _showOrderDetails(BuildContext context, ShopOrder order) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppTheme.ink.withValues(alpha: .32),
    builder: (sheetContext) => _OrderDetailsSheet(order: order),
  );
}

class _OrderDetailsSheet extends StatelessWidget {
  const _OrderDetailsSheet({required this.order});
  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final current = context.watch<ShopState>().orders.firstWhere(
          (item) => item.id == order.id,
          orElse: () => order,
        );
    return Padding(
      padding: EdgeInsets.only(top: 70, bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(27)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xF5F7FBFF),
              border: Border.all(color: Colors.white.withValues(alpha: .95)),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(27)),
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: Container(width: 38, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(4)))),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(child: Text('جزئیات سفارش', style: TextStyle(fontFamily: 'Dana', fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.ink))),
                        StatusPill(label: _statusLabel(current.status), color: _statusColor(current.status)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(current.id, style: const TextStyle(fontFamily: 'Dana', fontSize: 11, color: AppTheme.muted, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 15),
                    _DetailPanel(
                      children: [
                        _DetailRow(label: 'نام مشتری', value: current.customer, icon: Icons.person_outline_rounded),
                        _DetailRow(label: 'تاریخ ثبت', value: current.date, icon: Icons.calendar_today_outlined),
                        _DetailRow(label: 'تعداد اقلام', value: '${persianDigits(current.items)} قلم', icon: Icons.shopping_bag_outlined),
                        _DetailRow(label: 'روش ارسال', value: current.shipping, icon: Icons.local_shipping_outlined),
                        _DetailRow(label: 'مبلغ سفارش', value: moneyLabel(current.total), icon: Icons.payments_outlined, emphasize: true),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('به‌روزرسانی وضعیت', style: TextStyle(fontFamily: 'Dana', fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: OrderStatus.values.map((status) {
                        final selected = current.status == status;
                        final color = _statusColor(status);
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: selected ? color.withValues(alpha: .14) : Colors.white.withValues(alpha: .7),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: selected ? color.withValues(alpha: .4) : Colors.white),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: selected
                                ? null
                                : () {
                                    context.read<ShopState>().updateOrderStatus(current.id, status);
                                  },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined, size: 14, color: color),
                                  const SizedBox(width: 5),
                                  Text(_statusLabel(status), style: TextStyle(fontFamily: 'Dana', fontSize: 9, color: color, fontWeight: FontWeight.w700)),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('بستن جزئیات', style: TextStyle(fontFamily: 'Dana')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailPanel extends StatelessWidget {
  const _DetailPanel({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .68),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: Colors.white.withValues(alpha: .95)),
            ),
            child: Column(children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1) Divider(height: 1, color: AppTheme.ink.withValues(alpha: .06)),
              ],
            ]),
          ),
        ),
      );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, required this.icon, this.emphasize = false});
  final String label;
  final String value;
  final IconData icon;
  final bool emphasize;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 16, color: emphasize ? AppTheme.primary : AppTheme.muted),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: const TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted))),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: TextStyle(fontFamily: 'Dana', fontSize: emphasize ? 12 : 10, fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600, color: AppTheme.ink),
              ),
            ),
          ],
        ),
      );
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child, this.padding = const EdgeInsets.all(12)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .64),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white.withValues(alpha: .82), const Color(0xFFEAF4FA).withValues(alpha: .58)],
              ),
              borderRadius: BorderRadius.circular(19),
              border: Border.all(color: Colors.white.withValues(alpha: .94)),
              boxShadow: [BoxShadow(color: AppTheme.ink.withValues(alpha: .035), blurRadius: 18, offset: const Offset(0, 5))],
            ),
            child: child,
          ),
        ),
      );
}
