import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/widgets.dart';
import '../../../core/models/shop_models.dart';
import '../../../core/state/shop_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final _search = TextEditingController();
  String _query = '';
  String _stockFilter = 'همه';
  String _category = 'همه';
  String _section = 'کالاها';

  static const _stockFilters = ['همه', 'موجود', 'کم‌موجود', 'ناموجود'];
  static const _categories = ['همه', 'دیجیتال', 'مد و پوشاک', 'خانه', 'ورزش', 'زیبایی', 'سایر'];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopState>();
    final products = state.products.where((product) {
      final query = _query.toLowerCase();
      final matchesSearch = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.sku.toLowerCase().contains(query);
      final matchesCategory = _category == 'همه' || product.category == _category;
      final matchesStock = switch (_stockFilter) {
        'موجود' => product.stock > 5,
        'کم‌موجود' => product.stock > 0 && product.stock <= 5,
        'ناموجود' => product.stock == 0,
        _ => true,
      };
      return matchesSearch && matchesCategory && matchesStock;
    }).toList();

    final totalUnits = state.totalStock;
    final low = state.lowStock;
    final empty = state.outOfStock;
    final stockValue = state.products.fold<int>(0, (sum, p) => sum + p.price * p.stock);
    final incoming = state.movements.where((m) => m.type == 'ورود').fold<int>(0, (sum, m) => sum + m.quantity);
    final outgoing = state.movements.where((m) => m.type == 'خروج').fold<int>(0, (sum, m) => sum + m.quantity);

    return PageBody(
      children: [
        PageHeading(
          title: 'مدیریت موجودی انبار',
          subtitle: 'کنترل دقیق کالاها، گردش و تأمین موجودی',
          action: _HeaderAction(
            label: 'ثبت گردش',
            icon: Icons.add_rounded,
            onTap: () => _chooseMovementProduct(context, state.products),
          ),
        ),
        Row(
          children: [
            Expanded(child: _Metric(label: 'تعداد واحدها', value: totalUnits, icon: Icons.inventory_2_outlined, color: AppTheme.primary)),
            const SizedBox(width: 8),
            Expanded(child: _Metric(label: 'کم‌موجود', value: low, icon: Icons.warning_amber_rounded, color: AppTheme.orange)),
            const SizedBox(width: 8),
            Expanded(child: _Metric(label: 'ناموجود', value: empty, icon: Icons.remove_shopping_cart_outlined, color: AppTheme.red)),
          ],
        ),
        const SizedBox(height: 8),
        _GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: AppTheme.green.withValues(alpha: .10), borderRadius: BorderRadius.circular(11)),
                child: const Icon(Icons.account_balance_wallet_outlined, color: AppTheme.green, size: 18),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ارزش تقریبی موجودی', style: TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted)),
                    const SizedBox(height: 3),
                    Text(moneyLabel(stockValue), style: const TextStyle(fontFamily: 'Dana', fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                  ],
                ),
              ),
              _TinyStat(label: 'ورودی', value: incoming, color: AppTheme.green, icon: Icons.south_west_rounded),
              const SizedBox(width: 12),
              _TinyStat(label: 'خروجی', value: outgoing, color: AppTheme.orange, icon: Icons.north_east_rounded),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          child: TextField(
            controller: _search,
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              hintText: 'جستجوی نام کالا یا کد محصول',
              hintStyle: const TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted),
              prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary, size: 20),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded, size: 17),
                    ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            style: const TextStyle(fontFamily: 'Dana', fontSize: 11, color: AppTheme.ink),
          ),
        ),
        const SizedBox(height: 12),
        _SectionSwitch(
          value: _section,
          onChanged: (value) => setState(() => _section = value),
        ),
        const SizedBox(height: 11),
        if (_section == 'کالاها') ...[
          Row(
            children: [
              const Expanded(child: Text('وضعیت موجودی', style: TextStyle(fontFamily: 'Dana', fontSize: 11, fontWeight: FontWeight.w800, color: AppTheme.ink))),
              Text('${persianDigits(products.length)} کالا', style: const TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted)),
            ],
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 35,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _stockFilters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final label = _stockFilters[index];
                return _FilterChip(label: label, selected: _stockFilter == label, onTap: () => setState(() => _stockFilter = label));
              },
            ),
          ),
          const SizedBox(height: 9),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final label = _categories[index];
                return _FilterChip(label: label, selected: _category == label, onTap: () => setState(() => _category = label), compact: true);
              },
            ),
          ),
          const SizedBox(height: 11),
          _GlassPanel(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('وضعیت کالاها', style: TextStyle(fontFamily: 'Dana', fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.ink))),
                    Text('نمایش ${persianDigits(products.length)} مورد', style: const TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted)),
                  ],
                ),
                const SizedBox(height: 6),
                if (products.isEmpty)
                  const _EmptyState()
                else
                  ...products.map((product) => _InventoryProductTile(
                        product: product,
                        onAdjust: () => _adjust(context, product),
                      )),
              ],
            ),
          ),
        ] else ...[
          Row(
            children: [
              const Expanded(child: Text('آخرین گردش‌های انبار', style: TextStyle(fontFamily: 'Dana', fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.ink))),
              Text('${persianDigits(state.movements.length)} رویداد', style: const TextStyle(fontFamily: 'Dana', fontSize: 9, color: AppTheme.muted)),
            ],
          ),
          const SizedBox(height: 8),
          _GlassPanel(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: state.movements.isEmpty
                ? const _EmptyState()
                : Column(
                    children: state.movements.map((movement) => _MovementTile(movement: movement)).toList(),
                  ),
          ),
        ],
      ],
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.label, required this.icon, required this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 17),
        label: Text(label, style: const TextStyle(fontFamily: 'Dana', fontSize: 9, fontWeight: FontWeight.w700)),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          elevation: 0,
        ),
      );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon, required this.color});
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
              width: 31,
              height: 31,
              decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 16),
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

class _TinyStat extends StatelessWidget {
  const _TinyStat({required this.label, required this.value, required this.color, required this.icon});
  final String label;
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 11, color: color),
              const SizedBox(width: 3),
              Text(label, style: const TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
            ],
          ),
          const SizedBox(height: 3),
          Text(persianDigits(value), style: TextStyle(fontFamily: 'Dana', fontSize: 12, fontWeight: FontWeight.w800, color: color)),
        ],
      );
}

class _SectionSwitch extends StatelessWidget {
  const _SectionSwitch({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => _GlassPanel(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            _Segment(label: 'کالاها', icon: Icons.inventory_2_outlined, selected: value == 'کالاها', onTap: () => onChanged('کالاها')),
            _Segment(label: 'گردش انبار', icon: Icons.swap_vert_rounded, selected: value == 'گردش انبار', onTap: () => onChanged('گردش انبار')),
          ],
        ),
      );
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.icon, required this.selected, required this.onTap});
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: selected ? Colors.white.withValues(alpha: .9) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? Colors.white : Colors.transparent),
            boxShadow: selected ? [BoxShadow(color: AppTheme.ink.withValues(alpha: .04), blurRadius: 9, offset: const Offset(0, 2))] : [],
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 15, color: selected ? AppTheme.primary : AppTheme.muted),
                  const SizedBox(width: 6),
                  Text(label, style: TextStyle(fontFamily: 'Dana', fontSize: 10, fontWeight: selected ? FontWeight.w800 : FontWeight.w500, color: selected ? AppTheme.primary : AppTheme.muted)),
                ],
              ),
            ),
          ),
        ),
      );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap, this.compact = false});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 190),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withValues(alpha: .11) : Colors.white.withValues(alpha: .58),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: selected ? AppTheme.primary.withValues(alpha: .25) : Colors.white.withValues(alpha: .9)),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(11),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 12, vertical: 7),
              child: Text(label, style: TextStyle(fontFamily: 'Dana', fontSize: compact ? 9 : 9, color: selected ? AppTheme.primary : AppTheme.muted, fontWeight: selected ? FontWeight.w800 : FontWeight.w500)),
            ),
          ),
        ),
      );
}

class _InventoryProductTile extends StatelessWidget {
  const _InventoryProductTile({required this.product, required this.onAdjust});
  final ShopProduct product;
  final VoidCallback onAdjust;

  @override
  Widget build(BuildContext context) {
    final color = product.stock == 0 ? AppTheme.red : product.stock <= 5 ? AppTheme.orange : AppTheme.green;
    final label = product.stock == 0 ? 'ناموجود' : product.stock <= 5 ? 'نیازمند تأمین' : 'موجود';
    final progress = (product.stock / 40).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 41,
            height: 41,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.inventory_2_outlined, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 10, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                const SizedBox(height: 3),
                Text('${product.sku}  •  ${product.category}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: AppTheme.ink.withValues(alpha: .06),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                const SizedBox(height: 4),
                Text(label, style: TextStyle(fontFamily: 'Dana', fontSize: 8, color: color, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(persianDigits(product.stock), style: const TextStyle(fontFamily: 'Dana', fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.ink, height: 1.1)),
              const Text('عدد', style: TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
              const SizedBox(height: 2),
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints.tightFor(width: 32, height: 30),
                padding: EdgeInsets.zero,
                tooltip: 'اصلاح موجودی',
                onPressed: onAdjust,
                icon: const Icon(Icons.tune_rounded, size: 17, color: AppTheme.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MovementTile extends StatelessWidget {
  const _MovementTile({required this.movement});
  final InventoryMovement movement;

  @override
  Widget build(BuildContext context) {
    final isIncoming = movement.type == 'ورود';
    final color = isIncoming ? AppTheme.green : AppTheme.orange;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(11)),
            child: Icon(isIncoming ? Icons.south_west_rounded : Icons.north_east_rounded, color: color, size: 17),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(movement.product, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 10, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                const SizedBox(height: 3),
                Text('${movement.date}  •  ${movement.note}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Dana', fontSize: 8, color: AppTheme.muted)),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${isIncoming ? '+' : '−'}${persianDigits(movement.quantity)}', style: TextStyle(fontFamily: 'Dana', fontSize: 13, fontWeight: FontWeight.w800, color: color)),
              Text(movement.type, style: TextStyle(fontFamily: 'Dana', fontSize: 8, color: color)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 26),
        child: Column(
          children: [
            Icon(Icons.inventory_2_outlined, size: 32, color: AppTheme.muted),
            SizedBox(height: 8),
            Text('موردی برای نمایش وجود ندارد', style: TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted)),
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

Future<void> _chooseMovementProduct(BuildContext context, List<ShopProduct> products) async {
  if (products.isEmpty) return;
  final product = await showModalBottomSheet<ShopProduct>(
    context: context,
    backgroundColor: Colors.transparent,
    useSafeArea: true,
    builder: (sheetContext) => _GlassSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _handle(),
          const SizedBox(height: 14),
          const Text('انتخاب کالا برای ثبت گردش', style: TextStyle(fontFamily: 'Dana', fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.ink)),
          const SizedBox(height: 10),
          ...products.map((p) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.inventory_2_outlined, color: AppTheme.primary),
                title: Text(p.name, style: const TextStyle(fontFamily: 'Dana', fontSize: 10, fontWeight: FontWeight.w700)),
                subtitle: Text('موجودی: ${persianDigits(p.stock)}', style: const TextStyle(fontFamily: 'Dana', fontSize: 9)),
                onTap: () => Navigator.pop(sheetContext, p),
              )),
        ],
      ),
    ),
  );
  if (product != null && context.mounted) _adjust(context, product);
}

Future<void> _adjust(BuildContext context, ShopProduct product) async {
  final quantityController = TextEditingController();
  final noteController = TextEditingController();
  var movementType = 'ورود';
  var validationError = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppTheme.ink.withValues(alpha: .32),
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) => _GlassSheet(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _handle(),
              const SizedBox(height: 14),
              const Text('ثبت گردش موجودی', style: TextStyle(fontFamily: 'Dana', fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.ink)),
              const SizedBox(height: 4),
              Text(product.name, style: const TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted)),
              const SizedBox(height: 12),
              _GlassPanel(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.warehouse_outlined, size: 18, color: AppTheme.primary),
                    const SizedBox(width: 7),
                    const Expanded(child: Text('موجودی فعلی', style: TextStyle(fontFamily: 'Dana', fontSize: 10, color: AppTheme.muted))),
                    Text('${persianDigits(product.stock)} عدد', style: const TextStyle(fontFamily: 'Dana', fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _MovementChoice(label: 'ورود کالا', icon: Icons.south_west_rounded, color: AppTheme.green, selected: movementType == 'ورود', onTap: () => setSheetState(() => movementType = 'ورود')),
                  const SizedBox(width: 8),
                  _MovementChoice(label: 'خروج کالا', icon: Icons.north_east_rounded, color: AppTheme.orange, selected: movementType == 'خروج', onTap: () => setSheetState(() => movementType = 'خروج')),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: quantityController,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                onChanged: (_) => setSheetState(() => validationError = false),
                decoration: InputDecoration(
                  labelText: 'تعداد',
                  prefixIcon: const Icon(Icons.numbers_rounded),
                  errorText: validationError ? 'تعداد معتبر وارد کنید' : null,
                ),
              ),
              const SizedBox(height: 9),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'توضیحات (اختیاری)', prefixIcon: Icon(Icons.notes_rounded)),
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(sheetContext), child: const Text('انصراف', style: TextStyle(fontFamily: 'Dana')))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        final quantity = _parseNumber(quantityController.text);
                        if (quantity == null || quantity <= 0 || (movementType == 'خروج' && quantity > product.stock)) {
                          setSheetState(() => validationError = true);
                          return;
                        }
                        final note = noteController.text.trim().isEmpty ? 'ثبت دستی انبار' : noteController.text.trim();
                        context.read<ShopState>().adjustStock(product, movementType == 'ورود' ? quantity : -quantity, note);
                        Navigator.pop(sheetContext);
                      },
                      icon: const Icon(Icons.check_rounded, size: 17),
                      label: const Text('ثبت گردش', style: TextStyle(fontFamily: 'Dana')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );

  quantityController.dispose();
  noteController.dispose();
}

int? _parseNumber(String value) {
  final normalized = value
      .replaceAll('۰', '0').replaceAll('۱', '1').replaceAll('۲', '2')
      .replaceAll('۳', '3').replaceAll('۴', '4').replaceAll('۵', '5')
      .replaceAll('۶', '6').replaceAll('۷', '7').replaceAll('۸', '8')
      .replaceAll('۹', '9').replaceAll(',', '').replaceAll('٬', '').trim();
  return int.tryParse(normalized);
}

Widget _handle() => Center(
      child: Container(width: 38, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(4))),
    );

class _MovementChoice extends StatelessWidget {
  const _MovementChoice({required this.label, required this.icon, required this.color, required this.selected, required this.onTap});
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 190),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: .12) : Colors.white.withValues(alpha: .65),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? color.withValues(alpha: .35) : Colors.white),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 15, color: color),
                  const SizedBox(width: 5),
                  Text(label, style: TextStyle(fontFamily: 'Dana', fontSize: 10, fontWeight: FontWeight.w700, color: color)),
                ],
              ),
            ),
          ),
        ),
      );
}

class _GlassSheet extends StatelessWidget {
  const _GlassSheet({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
              decoration: BoxDecoration(
                color: const Color(0xF5F7FBFF),
                border: Border.all(color: Colors.white.withValues(alpha: .95)),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: SafeArea(top: false, child: child),
            ),
          ),
        ),
      );
}
